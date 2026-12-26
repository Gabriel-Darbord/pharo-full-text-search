"
I say in which documents of a `TextDiskSegment` a word is, and at which places. I read this from the postings file when somebody asks.

A document is written as in `TextPostings`: twice the difference to the document before, plus 1 when a count follows. Its numbers are never cut by the end of a page. When a page has fewer than `entrySize` bytes left, the next document is in the next page. The places come after the last document: the differences between those of each document.

The documents are cut into blocks of `TextDiskBlocks class>>maximumSize`. A word with as many documents or more has a table of its blocks after the places, which `TextDiskBlocks` reads.

A document here has its number in the segment, and it can be a removed one.

documentsPosition, placesPosition: where the two start.
blocksPosition: where the table of the blocks starts, or nil.
"
Class {
	#name : 'TextSegmentPostings',
	#superclass : 'Object',
	#instVars : [
		'file',
		'documentCount',
		'documentsPosition',
		'placesPosition',
		'blocksPosition'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextSegmentPostings class >> entrySize [
	"Answer how many bytes a document takes at most: 5 for the difference and 5 for the count."

	^ 10
]

{ #category : 'instance creation' }
TextSegmentPostings class >> file: aPageFile documentCount: anInteger documentsAt: aPosition placesAt: anotherPosition blocksAt: aThirdPosition [

	^ self new
		  setFile: aPageFile
		  documentCount: anInteger
		  documentsAt: aPosition
		  placesAt: anotherPosition
		  blocksAt: aThirdPosition
]

{ #category : 'accessing' }
TextSegmentPostings >> blocksReader [
	"Answer a reader at the table of the blocks, or nil."

	^ blocksPosition ifNotNil: [ file readerAt: blocksPosition ]
]

{ #category : 'accessing' }
TextSegmentPostings >> documentCount [
	"Answer how many documents have the word, those that were removed too."

	^ documentCount
]

{ #category : 'accessing' }
TextSegmentPostings >> documentLimit [

	^ documentCount
]

{ #category : 'enumerating' }
TextSegmentPostings >> documentsDo: aBlock [
	"Evaluate aBlock with each document, and how many times the word is in it. A page is not asked for again while I read it, and it stays as it is when the cache forgets it."

	| payloadSize lastStart left pageNumber page index byte value shift document |
	payloadSize := TextPageFile payloadSize.
	lastStart := payloadSize - self class entrySize.
	pageNumber := documentsPosition // payloadSize.
	index := documentsPosition \\ payloadSize.
	page := file page: pageNumber.
	document := 0.
	left := documentCount.
	[ left > 0 ] whileTrue: [
			left := left - 1.
			index > lastStart ifTrue: [
					pageNumber := pageNumber + 1.
					page := file page: pageNumber.
					index := 0 ].
			index := index + 1.
			value := page at: index.
			value > 127 ifTrue: [
					value := value bitAnd: 127.
					shift := 7.
					[
						index := index + 1.
						byte := page at: index.
						value := value + ((byte bitAnd: 127) bitShift: shift).
						shift := shift + 7.
						byte > 127 ] whileTrue ].
			document := document + (value bitShift: -1).
			(value bitAnd: 1) = 0
				ifTrue: [ aBlock value: document value: 1 ]
				ifFalse: [
						index := index + 1.
						value := page at: index.
						value > 127 ifTrue: [
								value := value bitAnd: 127.
								shift := 7.
								[
									index := index + 1.
									byte := page at: index.
									value := value + ((byte bitAnd: 127) bitShift: shift).
									shift := shift + 7.
									byte > 127 ] whileTrue ].
						aBlock value: document value: value ] ]
]

{ #category : 'accessing' }
TextSegmentPostings >> documentsPosition [

	^ documentsPosition
]

{ #category : 'accessing' }
TextSegmentPostings >> placesPosition [

	^ placesPosition
]

{ #category : 'accessing' }
TextSegmentPostings >> placesReader [

	^ file readerAt: placesPosition
]

{ #category : 'printing' }
TextSegmentPostings >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: documentCount;
		nextPutAll: ' documents)'
]

{ #category : 'enumerating' }
TextSegmentPostings >> read: anInteger from: aPosition after: aDocument into: documents counts: counts [
	"Put the next anInteger documents from aPosition into documents, and how many times the word is in each into counts. aDocument is the one before. All the numbers are that much higher than mine as aDocument is."

	| payloadSize lastStart pageNumber page index byte value shift document |
	payloadSize := TextPageFile payloadSize.
	lastStart := payloadSize - self class entrySize.
	pageNumber := aPosition // payloadSize.
	index := aPosition \\ payloadSize.
	page := file page: pageNumber.
	document := aDocument.
	1 to: anInteger do: [ :place |
			index > lastStart ifTrue: [
					pageNumber := pageNumber + 1.
					page := file page: pageNumber.
					index := 0 ].
			index := index + 1.
			value := page at: index.
			value > 127 ifTrue: [
					value := value bitAnd: 127.
					shift := 7.
					[
						index := index + 1.
						byte := page at: index.
						value := value + ((byte bitAnd: 127) bitShift: shift).
						shift := shift + 7.
						byte > 127 ] whileTrue ].
			document := document + (value bitShift: -1).
			documents at: place put: document.
			(value bitAnd: 1) = 0
				ifTrue: [ counts at: place put: 1 ]
				ifFalse: [
						index := index + 1.
						value := page at: index.
						value > 127 ifTrue: [
								value := value bitAnd: 127.
								shift := 7.
								[
									index := index + 1.
									byte := page at: index.
									value := value + ((byte bitAnd: 127) bitShift: shift).
									shift := shift + 7.
									byte > 127 ] whileTrue ].
						counts at: place put: value ] ]
]

{ #category : 'initialization' }
TextSegmentPostings >> setFile: aPageFile documentCount: anInteger documentsAt: aPosition placesAt: anotherPosition blocksAt: aThirdPosition [

	file := aPageFile.
	documentCount := anInteger.
	documentsPosition := aPosition.
	placesPosition := anotherPosition.
	blocksPosition := aThirdPosition
]

{ #category : 'storing' }
TextSegmentPostings >> writePlacesOn: aSegmentWriter numbers: numbers [
	"Copy the places of the documents that have a number in numbers. When this is nil, they all do."

	| reader pages |
	reader := self placesReader.
	pages := aSegmentWriter postings.
	self documentsDo: [ :document :count |
			(numbers isNil or: [ (numbers at: document) > 0 ])
				ifTrue: [
						aSegmentWriter startPlaces.
						reader copyNumbers: count to: pages ]
				ifFalse: [ reader skipNumbers: count ] ]
]
