"
I read the postings of one word in one field, a range of documents at a time and in any order of the ranges. `addBoundsTo:in:` says what a range can have at most, and `add:in:to:of:` reads it.

For a common word I use its `TextBlocks`, and read only the blocks where a range is. I read a rare word at once.

What a document has for me is a number of times, with the length of the text and the weight of the field in it. It is made by the same steps as in `TextSearch>>accumulate:in:`, so it is the same to the last bit.

postings, blocks: those of the word. blocks is nil for a rare one.
lengths, average, weight: of the field.
factor: how much the word counts for the question, from 0 to 1.
documentCount: how many documents that are alive have the word.
documents, counts, size: the block that was read last, or all the documents of a rare word.
block: the number of that block.
readBlocks: a byte for each block, 1 when I have read it.
readBlockCount: how many times I read a block. When a block has documents of two ranges, it can be read twice.
"
Class {
	#name : 'TextWordReader',
	#superclass : 'Object',
	#instVars : [
		'postings',
		'blocks',
		'lengths',
		'average',
		'weight',
		'factor',
		'ranking',
		'documentCount',
		'documents',
		'counts',
		'size',
		'block',
		'readBlockCount',
		'readBlocks'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextWordReader class >> on: aPostings blocks: aTextBlocks factor: aNumber [
	"aTextBlocks is nil for a rare word."

	^ self new setPostings: aPostings blocks: aTextBlocks factor: aNumber
]

{ #category : 'reading' }
TextWordReader >> add: aRange in: ranges to: sums of: candidates [
	"Add what the documents of a range have to their places in sums. When candidates is not nil, a document counts only if its place there is not nil."

	| start end |
	start := ranges startOf: aRange.
	end := start + ranges size.
	blocks ifNil: [
			^ self
				  addFrom: (self firstIndexAfter: start)
				  start: start
				  size: ranges size
				  alive: ranges alive
				  to: sums
				  of: candidates ].
	(self hasReadAfter: start) ifFalse: [ self readBlock: (blocks blockOf: start + 1) ].
	[ block = 0 ] whileFalse: [
			self
				addFrom: 1
				start: start
				size: ranges size
				alive: ranges alive
				to: sums
				of: candidates.
			(blocks lastOf: block) >= end ifTrue: [ ^ self ].
			self readBlock: block + 1 ]
]

{ #category : 'private' }
TextWordReader >> add: aNumber to: sums at: anIndex [
	"The index 0 is no range and no document."

	| sum |
	anIndex = 0 ifTrue: [ ^ self ].
	sum := sums at: anIndex.
	sums at: anIndex put: (sum ifNil: [ aNumber ] ifNotNil: [ sum + aNumber ])
]

{ #category : 'private' }
TextWordReader >> addBlockBoundsTo: sums in: ranges [
	"A block can have several ranges, and in a large index a range can have several blocks."

	| range highest values |
	values := self blockBounds.
	range := 0.
	1 to: values size do: [ :index |
			| value |
			value := values at: index.
			(ranges rangeOf: (blocks startOf: index) + 1) to: (ranges rangeOf: (blocks lastOf: index)) do: [ :here |
					here = range
						ifTrue: [ highest := highest max: value ]
						ifFalse: [
								self add: highest to: sums at: range.
								range := here.
								highest := value ] ] ].
	self add: highest to: sums at: range
]

{ #category : 'reading' }
TextWordReader >> addBoundsTo: sums in: ranges [
	"Add to each range the most that one of its documents can have. A range that is nil, and has nothing for me, stays so."

	blocks ifNil: [ self addValuesTo: sums in: ranges ] ifNotNil: [ self addBlockBoundsTo: sums in: ranges ]
]

{ #category : 'private' }
TextWordReader >> addFrom: anIndex start: start size: rangeSize alive: alive to: sums of: candidates [

	anIndex to: size do: [ :index |
			| document place |
			document := documents at: index.
			place := document - start.
			place > rangeSize ifTrue: [ ^ self ].
			(place > 0 and: [ (candidates isNil or: [ (candidates at: place) isNotNil ]) and: [ (alive at: document) = 1 ] ]) ifTrue: [
					| value sum |
					value := (weight * ((counts at: index) * factor)) asFloat / (ranking lengthFactorOf: (lengths at: document) average: average).
					sum := sums at: place.
					sums at: place put: (sum ifNil: [ value ] ifNotNil: [ sum + value ]) ] ]
]

{ #category : 'private' }
TextWordReader >> addValuesTo: sums in: ranges [

	| range highest |
	range := 0.
	1 to: size do: [ :index |
			| document value here |
			document := documents at: index.
			value := self valueOf: (counts at: index) in: (lengths at: document).
			here := ranges rangeOf: document.
			here = range
				ifTrue: [ highest := highest max: value ]
				ifFalse: [
						self add: highest to: sums at: range.
						range := here.
						highest := value ] ].
	self add: highest to: sums at: range
]

{ #category : 'private' }
TextWordReader >> blockBounds [

	| values |
	values := Array new: blocks size withAll: 0.0.
	blocks pairsDo: [ :index :count :length |
			| value |
			value := self valueOf: count in: length.
			value > (values at: index) ifTrue: [ values at: index put: value ] ].
	^ values
]

{ #category : 'accessing' }
TextWordReader >> blockCount [
	"Answer how many blocks the word has. A rare one has none."

	^ blocks ifNil: [ 0 ] ifNotNil: [ blocks size ]
]

{ #category : 'accessing' }
TextWordReader >> documentCount [

	^ documentCount
]

{ #category : 'enumerating' }
TextWordReader >> documentsDo: aBlock [
	"Evaluate aBlock with each document. Some can be dead."

	postings documentsDo: [ :document :count | aBlock value: document ]
]

{ #category : 'private' }
TextWordReader >> firstIndexAfter: aDocument [

	| low high |
	low := 1.
	high := size + 1.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(documents at: middle) <= aDocument
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'accessing' }
TextWordReader >> hasBlocks [

	^ blocks isNotNil
]

{ #category : 'private' }
TextWordReader >> hasReadAfter: aDocument [
	"Tell whether the block that was read last is the first one with a document after aDocument."

	^ block > 0 and: [ aDocument >= (blocks lastOf: block - 1) and: [ aDocument < (blocks lastOf: block) ] ]
]

{ #category : 'testing' }
TextWordReader >> includes: aDocument [
	"Tell whether a document has the word. It can be a dead one. Only for a word with blocks."

	^ blocks includes: aDocument
]

{ #category : 'initialization' }
TextWordReader >> ranking: aRanking weight: aNumber lengths: aWordArray average: anotherNumber [

	ranking := aRanking.
	weight := aNumber.
	lengths := aWordArray.
	average := anotherNumber
]

{ #category : 'initialization' }
TextWordReader >> readAlive: aByteArray [
	"Count the documents that are alive. Those of a rare word are kept."

	blocks ifNotNil: [
			documents := Array new: blocks class maximumSize.
			counts := Array new: documents size.
			^ documentCount := blocks documentCount ].
	documents := OrderedCollection new.
	counts := OrderedCollection new.
	postings documentsDo: [ :document :count |
			(aByteArray at: document) = 1 ifTrue: [
					documents add: document.
					counts add: count ] ].
	documents := documents asArray.
	counts := counts asArray.
	documentCount := size := documents size
]

{ #category : 'private' }
TextWordReader >> readBlock: anInteger [
	"After the last block there is none, which is the number 0."

	anInteger > blocks size ifTrue: [
			block := 0.
			^ self ].
	block := anInteger.
	readBlockCount := readBlockCount + 1.
	readBlocks at: block put: 1.
	size := blocks read: block into: documents counts: counts
]

{ #category : 'accessing' }
TextWordReader >> readBlockCount [

	^ readBlockCount
]

{ #category : 'initialization' }
TextWordReader >> setPostings: aPostings blocks: aTextBlocks factor: aNumber [

	postings := aPostings.
	blocks := aTextBlocks.
	factor := aNumber.
	block := readBlockCount := 0.
	readBlocks := ByteArray new: self blockCount
]

{ #category : 'accessing' }
TextWordReader >> skippedBlockCount [
	"Answer how many blocks were never read."

	^ readBlocks occurrencesOf: 0
]

{ #category : 'private' }
TextWordReader >> valueOf: aCount in: aLength [
	"This is monotone: it does not go down when the count goes up, or when the text is shorter."

	^ (weight * (aCount * factor)) asFloat / (ranking lengthFactorOf: aLength average: average)
]
