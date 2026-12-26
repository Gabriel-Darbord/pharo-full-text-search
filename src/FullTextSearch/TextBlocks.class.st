"
I cut the documents of a common word into blocks, and know the best that each block can have. So a search for the best hits goes past the blocks that cannot help, without reading them.

```smalltalk
| documents postings lengths blocks |
documents := TextDocumentTable new.
lengths := WordArray new: 1000.
postings := TextPostings new term: 'font'.
1 to: 1000 do: [ :number |
	documents add: number; accept: number.
	lengths at: number put: (number even ifTrue: [ 1 ] ifFalse: [ 3 ]).
	postings addPlace: 1 in: number.
	number odd ifTrue: [ postings addPlace: 2 in: number ] ].
blocks := TextBlocks on: postings.
blocks updateWith: documents lengths: lengths during: (TextSearch fields: #() contents: #() documents: documents ranking: TextBM25 new).
blocks size. ""16""
blocks documentCount. ""1000""
(blocks pairsOf: 1). ""{2->3. 1->1}""
```

A document is good for a word when it has the word many times, and when its text is short. How much each of the two says depends on the ranking and on the mean length of the texts, and both can change. So I keep no score. I keep the pairs of a count and a length that no other pair of the block beats in both: for every ranking that is monotone, the best document of the block has one of these pairs. See `TextBM25>>isMonotone`.

A block has at least `minimumSize` documents, and ends where a range of `rangeSize` numbers ends. The last block can be smaller.

I am made when a question asks for the word the first time, and nothing of me is in a file. Postings only grow at their end. When there are new ones, I read again from the start of my last block. A document that is removed stays in its block, which can then promise more than it has, but never less.

lasts: the last document of each block.
ends: the last byte of each block, in the documents of the postings.
pairs, pairEnds: a count, a length, and so on, and where those of each block end.
size: how many blocks there are.
documentCount: how many documents are alive.
closedCount: the same for all the blocks but the last one.
bytesRead, lastDocument: how far the postings were read.
removedRead: how many of the removed documents are taken off the counts.
"
Class {
	#name : 'TextBlocks',
	#superclass : 'Object',
	#instVars : [
		'postings',
		'lasts',
		'ends',
		'pairEnds',
		'pairs',
		'size',
		'documentCount',
		'closedCount',
		'bytesRead',
		'lastDocument',
		'removedRead'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'computing' }
TextBlocks class >> addCount: aCount length: aLength to: counts and: lengths size: anInteger [
	"The first anInteger places of the arrays have the pairs of a block. Add a pair, unless another one has as many words in a text that is as short, and take away those that are not better than the new one. Answer how many pairs there are."

	| pairSize |
	1 to: anInteger do: [ :index | ((counts at: index) >= aCount and: [ (lengths at: index) <= aLength ]) ifTrue: [ ^ anInteger ] ].
	pairSize := 0.
	1 to: anInteger do: [ :index |
			((counts at: index) <= aCount and: [ (lengths at: index) >= aLength ]) ifFalse: [
					pairSize := pairSize + 1.
					counts at: pairSize put: (counts at: index).
					lengths at: pairSize put: (lengths at: index) ] ].
	pairSize := pairSize + 1.
	counts at: pairSize put: aCount.
	lengths at: pairSize put: aLength.
	^ pairSize
]

{ #category : 'accessing' }
TextBlocks class >> maximumSize [
	"A block with fewer documents than the minimum ends at the latest with the range where it gets them."

	^ self minimumSize - 1 + self rangeSize
]

{ #category : 'accessing' }
TextBlocks class >> minimumSize [
	"A small block has a lower bound, and it seldom goes over the end of a range. But there are more of them to look at and to keep."

	^ 16
]

{ #category : 'instance creation' }
TextBlocks class >> on: aPostings [
	"I know nothing before updateWith:lengths:during:."

	^ self new setPostings: aPostings
]

{ #category : 'accessing' }
TextBlocks class >> rangeSize [
	"A power of 2, and the smallest size of a range in TextRanges."

	^ 64
]

{ #category : 'accessing' }
TextBlocks >> blockOf: aDocument [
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
TextBlocks >> byteCount [
	"Answer how much memory the arrays use, in bytes."

	^ {
		  lasts.
		  ends.
		  pairEnds.
		  pairs } sum: [ :each | each sizeInMemory ]
]

{ #category : 'private' }
TextBlocks >> closedCountWith: aDocumentTable [
	"Answer how many documents of the closed blocks are alive now. To look for a removed document takes about as long as to read 200 documents."

	| last count news |
	size < 2 ifTrue: [ ^ 0 ].
	last := lasts at: size - 1.
	news := aDocumentTable removed size - removedRead.
	news * 200 > closedCount ifTrue: [
			count := 0.
			postings documentsDo: [ :document :times | document <= last ifTrue: [ count := count + (aDocumentTable alive at: document) ] ].
			^ count ].
	count := closedCount.
	aDocumentTable removed
		from: removedRead + 1
		to: removedRead + news
		do: [ :document | (document <= last and: [ self includes: document ]) ifTrue: [ count := count - 1 ] ].
	^ count
]

{ #category : 'accessing' }
TextBlocks >> documentCount [
	"Answer how many documents that are alive have the word."

	^ documentCount
]

{ #category : 'private' }
TextBlocks >> endOf: aBlock [

	^ aBlock = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ ends at: aBlock ]
]

{ #category : 'testing' }
TextBlocks >> includes: aDocument [
	"The document can be dead."

	| block documents count |
	block := self blockOf: aDocument.
	block > size ifTrue: [ ^ false ].
	documents := Array new: self class maximumSize.
	count := self read: block into: documents counts: (Array new: documents size).
	^ (1 to: count) anySatisfy: [ :index | (documents at: index) = aDocument ]
]

{ #category : 'accessing' }
TextBlocks >> lastOf: aBlock [
	"Answer the last document of a block, or 0 for the block 0."

	^ aBlock = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ lasts at: aBlock ]
]

{ #category : 'accessing' }
TextBlocks >> pairsDo: aBlock [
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

{ #category : 'accessing' }
TextBlocks >> pairsOf: aBlock [
	"Answer an array of associations from a count to a length."

	^ Array streamContents: [ :stream |
		  self pairsDo: [ :block :count :length | block = aBlock ifTrue: [ stream nextPut: count -> length ] ] ]
]

{ #category : 'printing' }
TextBlocks >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: size;
		nextPutAll: ' blocks for ';
		print: postings term;
		nextPut: $)
]

{ #category : 'reading' }
TextBlocks >> read: aBlock into: documents counts: counts [
	"Put the documents of a block and how many times each has the word into two arrays of maximumSize. Answer how many there are. The document that the postings have not written yet is in the last block."

	| read |
	read := postings
		        readFrom: (self endOf: aBlock - 1)
		        to: (self endOf: aBlock)
		        after: (self lastOf: aBlock - 1)
		        into: documents
		        counts: counts.
	aBlock < size ifTrue: [ ^ read ].
	documents at: read + 1 put: postings lastDocument.
	counts at: read + 1 put: postings lastCount.
	^ read + 1
]

{ #category : 'private' }
TextBlocks >> readFromBlock: aBlock count: anInteger alive: aByteArray lengths: aWordArray removed: removed during: aSearch [
	"Read aBlock again and what comes after it. anInteger documents are alive before it. The assignments at the end follow each other, so that a process that is stopped changes nothing."

	| newLasts newEnds newPairEnds newPairs pairStart closed count blockSize previous previousEnd counts lengths pairSize close newSize |
	newLasts := OrderedCollection new.
	newEnds := OrderedCollection new.
	newPairEnds := OrderedCollection new.
	newPairs := OrderedCollection new.
	pairStart := aBlock = 1
		             ifTrue: [ 0 ]
		             ifFalse: [ pairEnds at: aBlock - 1 ].
	count := closed := anInteger.
	previousEnd := self endOf: aBlock - 1.
	previous := self lastOf: aBlock - 1.
	counts := Array new: self class maximumSize.
	lengths := Array new: self class maximumSize.
	blockSize := pairSize := 0.
	close := [
		         newLasts add: previous.
		         newEnds add: previousEnd.
		         1 to: pairSize do: [ :each |
				         newPairs
					         add: (counts at: each);
					         add: (lengths at: each) ].
		         newPairEnds add: pairStart + newPairs size.
		         aSearch checkTime ].
	postings documentsFrom: previousEnd after: previous do: [ :document :times :end |
			(blockSize >= self class minimumSize and: [ (document - 1 bitXor: previous - 1) >= self class rangeSize ]) ifTrue: [
					close value.
					closed := count.
					blockSize := pairSize := 0 ].
			blockSize := blockSize + 1.
			count := count + (aByteArray at: document).
			pairSize := self class
				            addCount: times
				            length: (aWordArray at: document)
				            to: counts
				            and: lengths
				            size: pairSize.
			previous := document.
			previousEnd := end ].
	blockSize = 0 ifFalse: [ close value ].
	newLasts := (lasts first: aBlock - 1) , (WordArray withAll: newLasts).
	newEnds := (ends first: aBlock - 1) , (WordArray withAll: newEnds).
	newPairEnds := (pairEnds first: aBlock - 1) , (WordArray withAll: newPairEnds).
	newPairs := (pairs first: pairStart) , (WordArray withAll: newPairs).
	newSize := newLasts size.
	lasts := newLasts.
	ends := newEnds.
	pairEnds := newPairEnds.
	pairs := newPairs.
	size := newSize.
	documentCount := count.
	closedCount := closed.
	bytesRead := previousEnd.
	lastDocument := previous.
	removedRead := removed
]

{ #category : 'initialization' }
TextBlocks >> setPostings: aPostings [

	postings := aPostings.
	lasts := ends := pairEnds := pairs := WordArray new: 0.
	size := documentCount := closedCount := bytesRead := lastDocument := removedRead := 0
]

{ #category : 'accessing' }
TextBlocks >> size [
	"Answer how many blocks there are."

	^ size
]

{ #category : 'accessing' }
TextBlocks >> startOf: aBlock [
	"Answer a number that is before all the documents of a block. A block begins with a new range of documents."

	| rangeSize |
	rangeSize := self class rangeSize.
	^ (self lastOf: aBlock - 1) + rangeSize - 1 // rangeSize * rangeSize
]

{ #category : 'updating' }
TextBlocks >> updateWith: aDocumentTable lengths: aWordArray during: aSearch [
	"Read what has changed. aSearch can end this at any time, and I am then as before."

	| removed |
	removed := aDocumentTable removed size.
	(bytesRead = postings documentsSize and: [ lastDocument = postings lastDocument and: [ removedRead = removed ] ]) ifTrue: [
		^ self ].
	self
		readFromBlock: (size max: 1)
		count: (self closedCountWith: aDocumentTable)
		alive: aDocumentTable alive
		lengths: aWordArray
		removed: removed
		during: aSearch
]
