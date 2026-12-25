"
I say in which documents a word is, and at which places. A field of an index has one of me for each of its words.

```smalltalk
| postings |
postings := TextPostings new term: 'font'.
postings addPlace: 3 in: 1; addPlace: 8 in: 1; addPlace: 5 in: 4.
postings reader next; document. ""1""
postings reader next; places. ""#(3 8)""
postings documentCount. ""2""
```

The documents are numbers, and I am filled in their order. Most words are rare, and a common one is in most of the documents, so I must be small. All is in one byte array. The documents are written from its left, and the places from its right, until the two meet. Every number is the difference from the one before it. It takes one byte for each 7 bits, and the highest bit says that another byte follows.

A document is written as twice the difference, plus 1 when a count follows. Without it the word is there once. The document that is being filled is not written yet: its count can still grow.

term: the word.
bytes: the documents and the places.
documentsSize, placesSize: how many bytes are used on each side.
previousDocument: the last document that is written.
lastDocument, lastCount, lastPlace: the document that is being filled, how many places it has, and the last of them.
"
Class {
	#name : 'TextPostings',
	#superclass : 'Object',
	#instVars : [
		'term',
		'bytes',
		'documentsSize',
		'placesSize',
		'previousDocument',
		'lastDocument',
		'lastCount',
		'lastPlace'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'adding' }
TextPostings >> addPlace: aPlace in: aDocument [
	"The documents come in their order, and the places of each document too."

	lastDocument = aDocument
		ifTrue: [ lastCount := lastCount + 1 ]
		ifFalse: [
				self writeLastDocument.
				lastDocument := aDocument.
				lastCount := 1.
				lastPlace := 0 ].
	self writePlace: aPlace - lastPlace.
	lastPlace := aPlace
]

{ #category : 'accessing' }
TextPostings >> bytes [

	^ bytes
]

{ #category : 'accessing' }
TextPostings >> documentCount [

	| count |
	count := 0.
	self documentsDo: [ :document :times | count := count + 1 ].
	^ count
]

{ #category : 'accessing' }
TextPostings >> documentLimit [
	"Answer a number that is not smaller than how many documents have the word. A document takes a byte at least, and the last one is not written yet."

	^ documentsSize + 1
]

{ #category : 'enumerating' }
TextPostings >> documentsDo: aBlock [
	"Evaluate aBlock with each document, and how many times the word is in it."

	| index byte value shift document count |
	index := 0.
	document := 0.
	[ index < documentsSize ] whileTrue: [
			index := index + 1.
			value := bytes at: index.
			value > 127 ifTrue: [
					value := value bitAnd: 127.
					shift := 7.
					[
						index := index + 1.
						byte := bytes at: index.
						value := value + ((byte bitAnd: 127) bitShift: shift).
						shift := shift + 7.
						byte > 127 ] whileTrue ].
			document := document + (value bitShift: -1).
			(value bitAnd: 1) = 0
				ifTrue: [ aBlock value: document value: 1 ]
				ifFalse: [
						index := index + 1.
						count := bytes at: index.
						count > 127 ifTrue: [
								count := count bitAnd: 127.
								shift := 7.
								[
									index := index + 1.
									byte := bytes at: index.
									count := count + ((byte bitAnd: 127) bitShift: shift).
									shift := shift + 7.
									byte > 127 ] whileTrue ].
						aBlock value: document value: count ] ].
	lastDocument = 0 ifFalse: [ aBlock value: lastDocument value: lastCount ]
]

{ #category : 'enumerating' }
TextPostings >> documentsFrom: aByteIndex after: aDocument do: aBlock [
	"Evaluate aBlock with each document that is written after aByteIndex, how many times the word is in it, and the last byte that says so. aDocument is the one written before, or 0. The document that is being filled comes last."

	| index byte value shift document count |
	index := aByteIndex.
	document := aDocument.
	[ index < documentsSize ] whileTrue: [
			index := index + 1.
			value := bytes at: index.
			value > 127 ifTrue: [
					value := value bitAnd: 127.
					shift := 7.
					[
						index := index + 1.
						byte := bytes at: index.
						value := value + ((byte bitAnd: 127) bitShift: shift).
						shift := shift + 7.
						byte > 127 ] whileTrue ].
			document := document + (value bitShift: -1).
			count := 1.
			(value bitAnd: 1) = 0 ifFalse: [
					index := index + 1.
					count := bytes at: index.
					count > 127 ifTrue: [
							count := count bitAnd: 127.
							shift := 7.
							[
								index := index + 1.
								byte := bytes at: index.
								count := count + ((byte bitAnd: 127) bitShift: shift).
								shift := shift + 7.
								byte > 127 ] whileTrue ] ].
			aBlock value: document value: count value: index ].
	lastDocument = 0 ifFalse: [ aBlock value: lastDocument value: lastCount value: documentsSize ]
]

{ #category : 'accessing' }
TextPostings >> documentsSize [

	^ documentsSize
]

{ #category : 'initialization' }
TextPostings >> initialize [

	super initialize.
	bytes := #[  ].
	documentsSize := 0.
	placesSize := 0.
	previousDocument := 0.
	lastDocument := 0.
	lastCount := 0.
	lastPlace := 0
]

{ #category : 'testing' }
TextPostings >> isEmpty [

	^ lastDocument = 0
]

{ #category : 'accessing' }
TextPostings >> lastCount [

	^ lastCount
]

{ #category : 'accessing' }
TextPostings >> lastDocument [

	^ lastDocument
]

{ #category : 'accessing' }
TextPostings >> placesSize [

	^ placesSize
]

{ #category : 'printing' }
TextPostings >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: term;
		nextPut: $)
]

{ #category : 'storing' }
TextPostings >> readFrom: aReader [

	term := aReader readString.
	previousDocument := aReader readNumber.
	lastDocument := aReader readNumber.
	lastCount := aReader readNumber.
	lastPlace := aReader readNumber.
	documentsSize := aReader readNumber.
	placesSize := aReader readNumber.
	bytes := aReader readBytes: self usedSize
]

{ #category : 'enumerating' }
TextPostings >> readFrom: aByteIndex to: anotherByteIndex after: aDocument into: documents counts: counts [
	"Put the documents that are written between two bytes into documents, and how many times the word is in each into counts. aDocument is the one written before, or 0. Answer how many documents there are."

	| index byte value shift document count size |
	index := aByteIndex.
	document := aDocument.
	size := 0.
	[ index < anotherByteIndex ] whileTrue: [
			index := index + 1.
			value := bytes at: index.
			value > 127 ifTrue: [
					value := value bitAnd: 127.
					shift := 7.
					[
						index := index + 1.
						byte := bytes at: index.
						value := value + ((byte bitAnd: 127) bitShift: shift).
						shift := shift + 7.
						byte > 127 ] whileTrue ].
			document := document + (value bitShift: -1).
			count := 1.
			(value bitAnd: 1) = 0 ifFalse: [
					index := index + 1.
					count := bytes at: index.
					count > 127 ifTrue: [
							count := count bitAnd: 127.
							shift := 7.
							[
								index := index + 1.
								byte := bytes at: index.
								count := count + ((byte bitAnd: 127) bitShift: shift).
								shift := shift + 7.
								byte > 127 ] whileTrue ] ].
			size := size + 1.
			documents at: size put: document.
			counts at: size put: count ].
	^ size
]

{ #category : 'accessing' }
TextPostings >> reader [

	^ TextPostingsReader on: self
]

{ #category : 'converting' }
TextPostings >> renumbered: numbers [
	"Answer the same postings with the new number of each document. 0 leaves a document out. The answer uses no more memory than it needs."

	| postings reader |
	postings := self class new term: term.
	reader := self reader.
	[ reader next ] whileTrue: [
			| number |
			number := numbers at: reader document.
			number = 0 ifFalse: [ reader places do: [ :each | postings addPlace: each in: number ] ] ].
	^ postings trim
]

{ #category : 'private' }
TextPostings >> reserveByte [
	"A byte array takes a multiple of 8 bytes in memory, so nothing is gained by a smaller step."

	documentsSize + placesSize < bytes size ifFalse: [ self resizeTo: (bytes size * 3 // 2 + 8 bitAnd: -8) ]
]

{ #category : 'private' }
TextPostings >> resizeTo: anInteger [

	| copy |
	copy := ByteArray new: anInteger.
	copy
		replaceFrom: 1
		to: documentsSize
		with: bytes
		startingAt: 1;
		replaceFrom: anInteger - placesSize + 1
		to: anInteger
		with: bytes
		startingAt: bytes size - placesSize + 1.
	bytes := copy
]

{ #category : 'accessing' }
TextPostings >> term [

	^ term
]

{ #category : 'accessing' }
TextPostings >> term: aString [

	term := aString
]

{ #category : 'adding' }
TextPostings >> trim [
	"Give back the memory that waits for more places."

	bytes size = self usedSize ifFalse: [ self resizeTo: self usedSize ]
]

{ #category : 'accessing' }
TextPostings >> usedSize [
	"Answer how many bytes are used. It tells rare words from common ones without reading me."

	^ documentsSize + placesSize
]

{ #category : 'private' }
TextPostings >> writeInDocuments: anInteger [

	| rest |
	rest := anInteger.
	[
		self reserveByte.
		documentsSize := documentsSize + 1.
		rest > 127 ] whileTrue: [
			bytes at: documentsSize put: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	bytes at: documentsSize put: rest
]

{ #category : 'private' }
TextPostings >> writeLastDocument [

	| step |
	lastDocument = 0 ifTrue: [ ^ self ].
	step := lastDocument - previousDocument * 2.
	lastCount = 1
		ifTrue: [ self writeInDocuments: step ]
		ifFalse: [
				self
					writeInDocuments: step + 1;
					writeInDocuments: lastCount ].
	previousDocument := lastDocument
]

{ #category : 'storing' }
TextPostings >> writeOn: aWriter [

	aWriter
		writeString: term;
		writeNumber: previousDocument;
		writeNumber: lastDocument;
		writeNumber: lastCount;
		writeNumber: lastPlace;
		writeNumber: documentsSize;
		writeNumber: placesSize;
		writeBytes: bytes from: 1 to: documentsSize;
		writeBytes: bytes from: bytes size - placesSize + 1 to: bytes size
]

{ #category : 'private' }
TextPostings >> writePlace: anInteger [

	| rest |
	rest := anInteger.
	[
		self reserveByte.
		placesSize := placesSize + 1.
		rest > 127 ] whileTrue: [
			bytes at: bytes size - placesSize + 1 put: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	bytes at: bytes size - placesSize + 1 put: rest
]

{ #category : 'storing' }
TextPostings >> writePlacesOn: aSegmentWriter numbers: numbers [
	"Give the places of the documents that have a number in numbers. When this is nil, they all do. The places are bytes from the right to the left, and the last byte of each number is the one under 128."

	| pages index |
	pages := aSegmentWriter postings.
	index := bytes size.
	self documentsDo: [ :document :count |
			| isWanted rest |
			isWanted := numbers isNil or: [ (numbers at: document) > 0 ].
			isWanted ifTrue: [ aSegmentWriter startPlaces ].
			rest := count.
			[ rest > 0 ] whileTrue: [
					| byte |
					byte := bytes at: index.
					index := index - 1.
					isWanted ifTrue: [ pages nextPut: byte ].
					byte < 128 ifTrue: [ rest := rest - 1 ] ] ]
]
