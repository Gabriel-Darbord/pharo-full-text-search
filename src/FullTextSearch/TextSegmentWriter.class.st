"
I write the two files of a `TextDiskSegment`, each from its start to its end. I put together one or more `TextSegmentSource`s: the documents that wait in memory, or the segments of a merge. So there is one way only to write a segment.

I never have a whole source in memory. For a merge I need the lengths of the texts in one field, 1, 2 or 4 bytes for each document, the first word of each page of words, and what is said about the blocks of one word.

segment: what I write.
sources: where it comes from, in the order of the documents.
pause: a block that I evaluate before each word and each group of keys. A merge that has to stop leaves me there.
index, postings: a `TextPageWriter` for each file.
documentCount: how many documents the segment gets.
lengths: the lengths of the texts in the field that I write now.
fieldNumbers: for each field, the six numbers that `TextSegmentField>>of:readFrom:` reads.
keyPlacesPage, hashPage: see `TextDiskSegment`.
count, last: how many documents of the word are written, and the last one.
placeCount: for how many of them the places are written.
hasBlocks: true when the word can have enough documents for a table of blocks.
lasts, documentPlaces, placePlaces, pairEnds, pairs: this table, as `TextDiskBlocks` has it.
blockCounts, blockLengths, blockSize: the pairs of the block that is being written.
"
Class {
	#name : 'TextSegmentWriter',
	#superclass : 'Object',
	#instVars : [
		'segment',
		'sources',
		'index',
		'postings',
		'documentCount',
		'lengths',
		'fieldNumbers',
		'keyPlacesPage',
		'hashPage',
		'count',
		'last',
		'placeCount',
		'hasBlocks',
		'lasts',
		'documentPlaces',
		'placePlaces',
		'pairEnds',
		'pairs',
		'blockCounts',
		'blockLengths',
		'blockSize',
		'pause'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextSegmentWriter class >> write: aCollection fieldCount: anInteger in: aFolder number: aNumber [
	"Write the TextSegmentSources to a new segment, and close them. Answer a TextDiskPart, which is not open, or nil when no document is left. When something goes wrong, its files are gone."

	^ self
		  write: aCollection
		  fieldCount: anInteger
		  in: aFolder
		  number: aNumber
		  during: [ ]
]

{ #category : 'instance creation' }
TextSegmentWriter class >> write: aCollection fieldCount: anInteger in: aFolder number: aNumber during: aBlock [
	"Evaluate aBlock from time to time. It can leave with a return."

	^ self new
		  setSources: aCollection segment: (TextDiskSegment in: aFolder number: aNumber) during: aBlock;
		  writeFields: anInteger
]

{ #category : 'private' }
TextSegmentWriter >> abandon [

	{
		index.
		postings } do: [ :each |
			each ifNotNil: [
					each abandon.
					segment folder delete: each file ] ]
]

{ #category : 'private' }
TextSegmentWriter >> finishBlock [

	count = 0 ifTrue: [ ^ self ].
	lasts add: last.
	1 to: blockSize do: [ :each |
			pairs
				add: (blockCounts at: each);
				add: (blockLengths at: each) ].
	pairEnds add: pairs size.
	blockSize := 0
]

{ #category : 'private' }
TextSegmentWriter >> firstOf: words [
	"Answer the index of the word that comes first, or nil when all are nil."

	| found |
	words doWithIndex: [ :word :number |
		(word isNotNil and: [ found isNil or: [ TextTermBytes is: word before: (words at: found) ] ]) ifTrue: [ found := number ] ].
	^ found
]

{ #category : 'private' }
TextSegmentWriter >> openFiles [

	index := TextPageWriter on: segment indexReference id: TextPageWriter newId.
	postings := TextPageWriter on: segment postingsReference id: TextPageWriter newId
]

{ #category : 'accessing' }
TextSegmentWriter >> postings [
	"Answer the TextPageWriter of the postings file."

	^ postings
]

{ #category : 'initialization' }
TextSegmentWriter >> setSources: aCollection segment: aDiskSegment during: aBlock [

	sources := aCollection asArray.
	segment := aDiskSegment.
	pause := aBlock.
	documentCount := 0.
	sources do: [ :each |
			each start: documentCount.
			documentCount := documentCount + each size ]
]

{ #category : 'writing' }
TextSegmentWriter >> startPlaces [
	"The places of the next document follow."

	(hasBlocks and: [ placeCount \\ TextDiskBlocks maximumSize = 0 ]) ifTrue: [ placePlaces add: postings position ].
	placeCount := placeCount + 1
]

{ #category : 'private' }
TextSegmentWriter >> startWord: aLimit [
	"aLimit is not smaller than how many documents the word has."

	postings startPageUnlessLeft: TextSegmentPostings entrySize.
	count := last := placeCount := blockSize := 0.
	hasBlocks := aLimit >= TextDiskBlocks maximumSize.
	hasBlocks ifFalse: [ ^ self ].
	lasts := OrderedCollection new.
	documentPlaces := OrderedCollection new.
	placePlaces := OrderedCollection new.
	pairEnds := OrderedCollection new.
	pairs := OrderedCollection new.
	blockCounts := Array new: TextDiskBlocks maximumSize.
	blockLengths := Array new: TextDiskBlocks maximumSize
]

{ #category : 'writing' }
TextSegmentWriter >> writeAllFields: anInteger [

	| rootPage totals |
	index nextPutAll: (TextPageFile headerOf: 1).
	postings nextPutAll: (TextPageFile headerOf: 2).
	totals := Array new: anInteger.
	fieldNumbers := (1 to: anInteger) collect: [ :each |
			                | numbers |
			                numbers := self writeLengthsOf: each.
			                totals at: each put: lengths sum.
			                numbers , (self writeTermsOf: each) ].
	self
		writeKeys;
		writeHashes.
	rootPage := self writeRoot.
	index close.
	postings close.
	segment
		setDocumentCount: documentCount
		rootPage: rootPage
		index: index
		postings: postings.
	^ TextDiskPart segment: segment totals: totals
]

{ #category : 'writing' }
TextSegmentWriter >> writeBlocksFrom: documentsPosition and: placesPosition [
	"Write the table that TextDiskBlocks reads, when there are enough documents. Answer an array with its place after placesPosition, or an empty one."

	| position lastBefore documentsBefore placesBefore pairIndex |
	count < TextDiskBlocks maximumSize ifTrue: [ ^ #(  ) ].
	self finishBlock.
	position := postings position.
	lastBefore := pairIndex := 0.
	documentsBefore := documentsPosition.
	placesBefore := placesPosition.
	1 to: lasts size do: [ :block |
			postings
				nextNumber: (lasts at: block) - lastBefore;
				nextNumber: (documentPlaces at: block) - documentsBefore;
				nextNumber: (placePlaces at: block) - placesBefore;
				nextNumber: (pairEnds at: block) - pairIndex // 2.
			pairIndex + 1 to: (pairEnds at: block) do: [ :each | postings nextNumber: (pairs at: each) ].
			lastBefore := lasts at: block.
			documentsBefore := documentPlaces at: block.
			placesBefore := placePlaces at: block.
			pairIndex := pairEnds at: block ].
	^ { (position - placesPosition) }
]

{ #category : 'private' }
TextSegmentWriter >> writeDocument: aNumber count: aCount [

	| step |
	postings startPageUnlessLeft: TextSegmentPostings entrySize.
	hasBlocks ifTrue: [
			count \\ TextDiskBlocks maximumSize = 0 ifTrue: [
					self finishBlock.
					documentPlaces add: postings position ].
			blockSize := TextBlocks
				             addCount: aCount
				             length: (lengths at: aNumber)
				             to: blockCounts
				             and: blockLengths
				             size: blockSize ].
	count := count + 1.
	step := aNumber - last * 2.
	aCount = 1
		ifTrue: [ postings nextNumber: step ]
		ifFalse: [
				postings
					nextNumber: step + 1;
					nextNumber: aCount ].
	last := aNumber
]

{ #category : 'private' }
TextSegmentWriter >> writeDocumentsOf: somePostings from: aSource [

	| numbers start |
	numbers := aSource numbers.
	start := aSource start.
	somePostings documentsDo: [ :document :times |
			| number |
			number := numbers ifNil: [ start + document ] ifNotNil: [ numbers at: document ].
			number = 0 ifFalse: [ self writeDocument: number count: times ] ]
]

{ #category : 'writing' }
TextSegmentWriter >> writeFields: anInteger [

	| part |
	^ [
		  documentCount > 0 ifTrue: [
				  self openFiles.
				  part := self writeAllFields: anInteger ].
		  part ] ensure: [
			  sources do: [ :each | each close ].
			  part ifNil: [ self abandon ] ]
]

{ #category : 'writing' }
TextSegmentWriter >> writeHashes [
	"Each source answers its hashes in their order."

	hashPage := index startPage.
	sources do: [ :each | each goToFirstHash ].
	documentCount timesRepeat: [
			| first hash |
			sources do: [ :each |
				(each nextHash isNotNil and: [ first isNil or: [ each nextHash < first nextHash ] ]) ifTrue: [ first := each ] ].
			hash := first nextHash.
			index
				startPageUnlessLeft: 8;
				nextNumber: (hash bitShift: -32) size: 4;
				nextNumber: (hash bitAnd: 16rFFFFFFFF) size: 4.
			first goToNextHash ]
]

{ #category : 'writing' }
TextSegmentWriter >> writeKeys [
	"Write the keys, then the place of the first one of each group."

	| places number |
	places := OrderedCollection new.
	number := 0.
	index startPage.
	sources do: [ :source |
			source keyBytesDo: [ :bytes |
					number \\ TextDiskSegment keyGroupSize = 0 ifTrue: [
							pause value.
							places add: index position ].
					number := number + 1.
					index
						nextNumber: bytes size;
						nextPutAll: bytes ] ].
	keyPlacesPage := index startPage.
	places do: [ :each | index nextNumber: each size: TextDiskSegment keyPlaceSize ]
]

{ #category : 'writing' }
TextSegmentWriter >> writeLengthsOf: aFieldNumber [
	"Answer the first page of the lengths, and their size."

	| lengthPage size |
	size := sources inject: 1 into: [ :highest :each | highest max: (each lengthSizeOf: aFieldNumber) ].
	lengths := (size = 1
		            ifTrue: [ ByteArray ]
		            ifFalse: [
				            size = 2
					            ifTrue: [ DoubleByteArray ]
					            ifFalse: [ WordArray ] ]) new: documentCount.
	sources do: [ :each |
			pause value.
			each putLengthsOf: aFieldNumber into: lengths ].
	lengthPage := index startPage.
	lengths do: [ :each | index nextNumber: each size: size ].
	^ {
		  lengthPage.
		  size }
]

{ #category : 'writing' }
TextSegmentWriter >> writePostings: found of: word to: aTreeWriter [
	"found has associations from a source to the postings that it has for the word. When all the documents of the word are left out, there is no word."

	| longPosition documentsPosition placesPosition |
	word size > TextTermCursor maximumSize ifTrue: [
			longPosition := postings position.
			postings
				nextNumber: word size;
				nextPutAll: word ].
	self startWord: (found inject: 0 into: [ :sum :each | sum + each value documentLimit ]).
	documentsPosition := postings position.
	found do: [ :each | self writeDocumentsOf: each value from: each key ].
	count = 0 ifTrue: [ ^ self ].
	placesPosition := postings position.
	found do: [ :each | each value writePlacesOn: self numbers: each key numbers ].
	aTreeWriter add: word longAt: longPosition numbers: {
			count.
			documentsPosition.
			(placesPosition - documentsPosition) } , (self writeBlocksFrom: documentsPosition and: placesPosition)
]

{ #category : 'writing' }
TextSegmentWriter >> writeRoot [
	"Answer the number of the page."

	| page |
	page := index startPage.
	index nextNumber: fieldNumbers size.
	fieldNumbers do: [ :numbers | numbers do: [ :each | index nextNumber: each ] ].
	index
		nextNumber: keyPlacesPage;
		nextNumber: hashPage.
	^ page
]

{ #category : 'writing' }
TextSegmentWriter >> writeTermsOf: aFieldNumber [
	"The cursors all go through their words in the same order. The word that comes first is written with the postings of all the cursors that are at it."

	| cursors words tree first |
	tree := TextTermTreeWriter on: index.
	cursors := sources collect: [ :each | each termsOf: aFieldNumber ].
	words := cursors collect: [ :each | each bytes ].
	[ (first := self firstOf: words) isNotNil ] whileTrue: [
			| found word |
			pause value.
			word := words at: first.
			found := OrderedCollection new.
			cursors doWithIndex: [ :cursor :number |
				(words at: number) = word ifTrue: [ found add: (sources at: number) -> cursor postings ] ].
			self writePostings: found of: word to: tree.
			cursors doWithIndex: [ :cursor :number |
					(words at: number) = word ifTrue: [
							cursor next.
							words at: number put: cursor bytes ] ] ].
	tree finish.
	^ tree numbers
]
