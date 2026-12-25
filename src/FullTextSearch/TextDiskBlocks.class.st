"
I know the blocks of a word in an index on disk, and the best that each block can have. A search reads only those that can help. I answer what `TextBlocks` answer for an index in memory, and their comment says what the pairs of a count and a length are.

A block has `maximumSize` documents of one segment, and the last one of a segment has the rest. The table of the blocks is in the file. A segment where the word is in fewer documents has no table: then I read these documents, and make the pairs myself.

size: how many blocks there are.
lasts, befores: the last document of each block, and the number that its first difference is added to.
documentPlaces, placePlaces: where the documents and the places of each block start in the postings file.
partNumbers, sizes: which of the segments each block belongs to, and how many documents it has.
pairs, pairEnds: a count, a length, and so on, and where those of each block end.
"
Class {
	#name : 'TextDiskBlocks',
	#superclass : 'Object',
	#instVars : [
		'postings',
		'size',
		'lasts',
		'befores',
		'documentPlaces',
		'placePlaces',
		'partNumbers',
		'sizes',
		'pairs',
		'pairEnds'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextDiskBlocks class >> maximumSize [
	"The number of documents of a block is part of the format of the files."

	^ 128
]

{ #category : 'instance creation' }
TextDiskBlocks class >> on: aDiskPostings lengths: aDiskLengths during: aSearch [
	"aDiskLengths is nil when nobody wants the pairs."

	^ self new
		  setPostings: aDiskPostings;
		  readWith: aDiskLengths during: aSearch;
		  yourself
]

{ #category : 'private' }
TextDiskBlocks >> addPart: aSegmentPostings number: aNumber lengths: aDiskLengths [
	"The documents are fewer than a block can have."

	| documents counts pairCounts pairLengths pairSize |
	size := size + 1.
	befores at: size put: (postings startOf: aNumber).
	documentPlaces at: size put: aSegmentPostings documentsPosition.
	placePlaces at: size put: aSegmentPostings placesPosition.
	partNumbers at: size put: aNumber.
	sizes at: size put: aSegmentPostings documentCount.
	documents := Array new: aSegmentPostings documentCount.
	counts := Array new: documents size.
	self read: size into: documents counts: counts.
	lasts at: size put: documents last.
	aDiskLengths ifNotNil: [
			pairCounts := Array new: documents size.
			pairLengths := Array new: documents size.
			pairSize := 0.
			documents with: counts do: [ :document :count |
					pairSize := TextBlocks
						            addCount: count
						            length: (aDiskLengths at: document)
						            to: pairCounts
						            and: pairLengths
						            size: pairSize ].
			1 to: pairSize do: [ :each |
					pairs
						nextPut: (pairCounts at: each);
						nextPut: (pairLengths at: each) ] ].
	pairEnds at: size put: pairs position
]

{ #category : 'accessing' }
TextDiskBlocks >> blockOf: aDocument [
	"Answer the first block whose last document is not before aDocument. It is one more than there are blocks when all are before."

	| low high |
	low := 1.
	high := size + 1.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(lasts at: middle) < aDocument
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'accessing' }
TextDiskBlocks >> documentCount [

	^ postings documentCount
]

{ #category : 'testing' }
TextDiskBlocks >> includes: aDocument [
	"The document can be a removed one."

	| block documents count |
	block := self blockOf: aDocument.
	block > size ifTrue: [ ^ false ].
	documents := Array new: self class maximumSize.
	count := self read: block into: documents counts: (Array new: documents size).
	^ (1 to: count) anySatisfy: [ :index | (documents at: index) = aDocument ]
]

{ #category : 'accessing' }
TextDiskBlocks >> lastOf: aBlock [
	"Answer the last document of a block, or 0 for the block 0."

	^ aBlock = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ lasts at: aBlock ]
]

{ #category : 'accessing' }
TextDiskBlocks >> pairsDo: aBlock [
	"Evaluate aBlock with a block, a count and a length, for each pair of each block."

	| index |
	index := 0.
	1 to: size do: [ :block |
			| end |
			end := pairEnds at: block.
			[ index < end ] whileTrue: [
					aBlock value: block value: (pairs at: index + 1) value: (pairs at: index + 2).
					index := index + 2 ] ]
]

{ #category : 'reading' }
TextDiskBlocks >> placesOf: aBlock [
	"Answer a reader at the places of the first document of a block."

	^ (postings parts at: (partNumbers at: aBlock)) placesReader
		  position: (placePlaces at: aBlock);
		  yourself
]

{ #category : 'printing' }
TextDiskBlocks >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: size;
		nextPutAll: ' blocks for ';
		print: postings term;
		nextPut: $)
]

{ #category : 'reading' }
TextDiskBlocks >> read: aBlock into: documents counts: counts [
	"Put the documents of a block and how many times each has the word into two arrays of maximumSize. Answer how many there are."

	| count |
	count := sizes at: aBlock.
	(postings parts at: (partNumbers at: aBlock))
		read: count
		from: (documentPlaces at: aBlock)
		after: (befores at: aBlock)
		into: documents
		counts: counts.
	^ count
]

{ #category : 'private' }
TextDiskBlocks >> readPart: aSegmentPostings number: aNumber from: aPageReader [
	"Read the table of the blocks."

	| last documentPlace placePlace left |
	last := postings startOf: aNumber.
	documentPlace := aSegmentPostings documentsPosition.
	placePlace := aSegmentPostings placesPosition.
	left := aSegmentPostings documentCount.
	[ left > 0 ] whileTrue: [
			size := size + 1.
			befores at: size put: last.
			lasts at: size put: (last := last + aPageReader nextNumber).
			documentPlaces at: size put: (documentPlace := documentPlace + aPageReader nextNumber).
			placePlaces at: size put: (placePlace := placePlace + aPageReader nextNumber).
			partNumbers at: size put: aNumber.
			sizes at: size put: (left min: self class maximumSize).
			aPageReader nextNumber timesRepeat: [
					pairs
						nextPut: aPageReader nextNumber;
						nextPut: aPageReader nextNumber ].
			pairEnds at: size put: pairs position.
			left := left - self class maximumSize ]
]

{ #category : 'reading' }
TextDiskBlocks >> readWith: aDiskLengths during: aSearch [
	"aSearch is nil when nobody waits."

	postings parts doWithIndex: [ :part :number |
			aSearch ifNotNil: [ aSearch checkTime ].
			part blocksReader
				ifNil: [ self addPart: part number: number lengths: aDiskLengths ]
				ifNotNil: [ :reader | self readPart: part number: number from: reader ] ].
	pairs := pairs contents
]

{ #category : 'initialization' }
TextDiskBlocks >> setPostings: aDiskPostings [

	| count |
	postings := aDiskPostings.
	count := postings parts inject: 0 into: [ :sum :each | sum + (each documentCount - 1 // self class maximumSize) + 1 ].
	lasts := Array new: count.
	befores := Array new: count.
	documentPlaces := Array new: count.
	placePlaces := Array new: count.
	partNumbers := Array new: count.
	sizes := Array new: count.
	pairEnds := Array new: count.
	pairs := WriteStream on: (Array new: count * 4).
	size := 0
]

{ #category : 'accessing' }
TextDiskBlocks >> size [

	^ size
]

{ #category : 'accessing' }
TextDiskBlocks >> startOf: aBlock [
	"Answer a number that is before all the documents of a block."

	^ befores at: aBlock
]
