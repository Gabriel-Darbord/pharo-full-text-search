"
I am a `TextDiskSegment` with what was removed from it. A commit has one of me for each of its segments.

The part of a commit never changes. A writer that removes documents makes a new one with `asChangeable`, and the next commit writes its file.

alive: a byte for each document, 1 when it counts and 0 when it is removed. It is nil when none is removed. When the index is opened, the file is read as soon as somebody asks.
size: how many documents count.
totals: for each field, the sum of the lengths of the texts that count.
removedNumber, removedId: the number and the id of the file that says which documents are removed, or 0 and 0 when there is none. The number is that of the commit that wrote the file.
isChanged: true when documents were removed since the last commit.
"
Class {
	#name : 'TextDiskPart',
	#superclass : 'Object',
	#instVars : [
		'segment',
		'alive',
		'size',
		'totals',
		'removedNumber',
		'removedId',
		'isChanged'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskPart class >> in: aFolder readFrom: aReader fieldCount: anInteger [

	^ self new
		  setSegment: (TextDiskSegment in: aFolder readFrom: aReader) totals: #(  );
		  readFrom: aReader fieldCount: anInteger;
		  yourself
]

{ #category : 'instance creation' }
TextDiskPart class >> segment: aDiskSegment totals: anArray [
	"Answer a part where all the documents count."

	^ self new setSegment: aDiskSegment totals: anArray
]

{ #category : 'accessing' }
TextDiskPart >> alive [
	"Answer a byte for each document, 1 when it counts, or nil when all do. Two processes can read the file at the same time, and get the same bytes."

	self hasRemoved ifFalse: [ ^ nil ].
	^ alive ifNil: [ alive := self readAlive ]
]

{ #category : 'removing' }
TextDiskPart >> asChangeable [
	"Answer a part that can remove documents. Those who search in me see nothing of it."

	| copy |
	isChanged ifTrue: [ ^ self ].
	copy := self copy.
	copy
		setAlive: (self alive ifNil: [ ByteArray new: segment documentCount withAll: 1 ] ifNotNil: [ :bytes | bytes copy ])
		totals: totals copy.
	^ copy
]

{ #category : 'storing' }
TextDiskPart >> basenames [
	"Answer the names of my files."

	^ removedNumber > 0
		  ifTrue: [ segment basenames copyWith: self removedReference basename ]
		  ifFalse: [ segment basenames ]
]

{ #category : 'accessing' }
TextDiskPart >> documentCount [

	^ segment documentCount
]

{ #category : 'accessing' }
TextDiskPart >> documentWithKey: aKey hash: aHash [
	"Answer the document with that key when it counts, or 0."

	segment documentsWithKey: aKey hash: aHash do: [ :document | (self isAlive: document) ifTrue: [ ^ document ] ].
	^ 0
]

{ #category : 'testing' }
TextDiskPart >> hasRemoved [

	^ size < segment documentCount
]

{ #category : 'testing' }
TextDiskPart >> isAlive: aDocument [

	^ self hasRemoved not or: [ (self alive at: aDocument) = 1 ]
]

{ #category : 'testing' }
TextDiskPart >> isChanged [

	^ isChanged
]

{ #category : 'printing' }
TextDiskPart >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: size;
		nextPutAll: ' documents in ';
		print: segment;
		nextPut: $)
]

{ #category : 'storing' }
TextDiskPart >> readAlive [
	"A document has a bit, the low one of a byte first. It is 1 when the document is removed."

	| file reader bytes byte |
	file := TextPageFile
		        on: self removedReference
		        id: removedId
		        pageCount: self removedPageCount
		        cache: (TextPageCache size: 0).
	^ [
		  reader := file readerAt: (TextPageFile headerOf: 3) size.
		  bytes := ByteArray new: segment documentCount.
		  1 to: bytes size do: [ :document |
				  document - 1 \\ 8 = 0 ifTrue: [ byte := reader next ].
				  bytes at: document put: 1 - (byte bitAnd: 1).
				  byte := byte bitShift: -1 ].
		  bytes ] ensure: [ file close ]
]

{ #category : 'storing' }
TextDiskPart >> readFrom: aReader fieldCount: anInteger [
	"My segment is read already."

	size := aReader readNumber.
	removedNumber := aReader readNumber.
	removedId := aReader readNumber.
	totals := (1 to: anInteger) collect: [ :each | aReader readNumber ]
]

{ #category : 'removing' }
TextDiskPart >> remove: aDocument [
	"I am changeable, and the document counts."

	alive at: aDocument put: 0.
	size := size - 1.
	totals keysAndValuesDo: [ :field :total |
		totals at: field put: total - ((TextDiskLengths of: { segment } starts: #( 0 ) field: field) at: aDocument) ]
]

{ #category : 'storing' }
TextDiskPart >> removedPageCount [

	| byteCount |
	byteCount := (TextPageFile headerOf: 3) size + (segment documentCount + 7 // 8).
	^ byteCount - 1 // TextPageFile payloadSize + 1
]

{ #category : 'storing' }
TextDiskPart >> removedReference [

	^ segment folder removedFile: removedNumber of: segment number
]

{ #category : 'accessing' }
TextDiskPart >> segment [

	^ segment
]

{ #category : 'accessing' }
TextDiskPart >> segment: aDiskSegment [
	"Take the same segment, which is open already."

	segment := aDiskSegment
]

{ #category : 'removing' }
TextDiskPart >> setAlive: aByteArray totals: anArray [

	alive := aByteArray.
	totals := anArray.
	isChanged := true
]

{ #category : 'initialization' }
TextDiskPart >> setSegment: aDiskSegment totals: anArray [

	segment := aDiskSegment.
	totals := anArray.
	size := segment documentCount.
	removedNumber := removedId := 0.
	isChanged := false
]

{ #category : 'accessing' }
TextDiskPart >> size [
	"Answer how many documents count."

	^ size
]

{ #category : 'accessing' }
TextDiskPart >> totalLengthOf: aFieldNumber [

	^ totals at: aFieldNumber
]

{ #category : 'verifying' }
TextDiskPart >> verify [
	"Read each page of my files. One that is damaged gives a TextIndexFileError."

	segment verify.
	self hasRemoved ifTrue: [ self readAlive ]
]

{ #category : 'storing' }
TextDiskPart >> writeOn: aWriter [

	segment writeOn: aWriter.
	aWriter
		writeNumber: size;
		writeNumber: removedNumber;
		writeNumber: removedId.
	totals do: [ :each | aWriter writeNumber: each ]
]

{ #category : 'storing' }
TextDiskPart >> writeRemoved: aCommitNumber [
	"Write which documents are removed to a new file, for the commit with that number. The last commit keeps its own. A merge can make two parts of one segment, one for the last commit and one for the next, so the name has the number of the commit: two commits never write the same file."

	| writer byte |
	isChanged ifFalse: [ ^ self ].
	removedNumber := aCommitNumber.
	removedId := TextPageWriter newId.
	writer := TextPageWriter on: self removedReference id: removedId.
	[
		writer nextPutAll: (TextPageFile headerOf: 3).
		byte := 0.
		alive doWithIndex: [ :each :document |
				| bit |
				bit := document - 1 \\ 8.
				byte := byte + (1 - each bitShift: bit).
				bit = 7 ifTrue: [
						writer nextPut: byte.
						byte := 0 ] ].
		alive size \\ 8 = 0 ifFalse: [ writer nextPut: byte ].
		writer close ] ifCurtailed: [ writer abandon ].
	isChanged := false
]
