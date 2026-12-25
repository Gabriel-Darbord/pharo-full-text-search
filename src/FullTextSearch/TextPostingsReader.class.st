"
I read a `TextPostings` from its first document to its last one.

```smalltalk
| postings reader |
postings := TextPostings new term: 'font'.
postings addPlace: 3 in: 1; addPlace: 8 in: 1; addPlace: 5 in: 4.
reader := postings reader.
reader next. ""true""
reader next. ""true""
reader document -> reader places. ""4->#(5)""
reader next. ""false""
```

The places of a document can be read once, or not at all: `next` goes past them.

documentIndex, placeIndex: the bytes read last on each side.
document, count: the document I am at, and how many times it has the word.
unread: how many places of it I have not read.
"
Class {
	#name : 'TextPostingsReader',
	#superclass : 'Object',
	#instVars : [
		'postings',
		'bytes',
		'documentsSize',
		'documentIndex',
		'placeIndex',
		'document',
		'count',
		'unread'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'instance creation' }
TextPostingsReader class >> on: aPostings [

	^ self new setPostings: aPostings
]

{ #category : 'accessing' }
TextPostingsReader >> count [

	^ count
]

{ #category : 'accessing' }
TextPostingsReader >> document [

	^ document
]

{ #category : 'reading' }
TextPostingsReader >> next [
	"Go to the next document. Tell whether there is one."

	| step |
	self skipPlaces.
	documentIndex < documentsSize ifFalse: [
			document = postings lastDocument ifTrue: [ ^ false ].
			document := postings lastDocument.
			unread := count := postings lastCount.
			^ true ].
	step := self readInDocuments.
	document := document + (step bitShift: -1).
	count := (step bitAnd: 1) = 0
		         ifTrue: [ 1 ]
		         ifFalse: [ self readInDocuments ].
	unread := count.
	^ true
]

{ #category : 'reading' }
TextPostingsReader >> nextFrom: aDocument [
	"Go to the next document that is not before aDocument. Tell whether there is one."

	[ self next ] whileTrue: [ document >= aDocument ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'reading' }
TextPostingsReader >> places [
	"Answer the places of the word in the document."

	| place |
	place := 0.
	^ (Array new: unread) in: [ :places |
			  1 to: unread do: [ :index | places at: index put: (place := place + self readPlace) ].
			  unread := 0.
			  places ]
]

{ #category : 'private' }
TextPostingsReader >> readInDocuments [

	| byte value shift |
	documentIndex := documentIndex + 1.
	value := bytes at: documentIndex.
	value > 127 ifFalse: [ ^ value ].
	value := value bitAnd: 127.
	shift := 7.
	[
		documentIndex := documentIndex + 1.
		byte := bytes at: documentIndex.
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'private' }
TextPostingsReader >> readPlace [

	| byte value shift |
	placeIndex := placeIndex - 1.
	value := bytes at: placeIndex.
	value > 127 ifFalse: [ ^ value ].
	value := value bitAnd: 127.
	shift := 7.
	[
		placeIndex := placeIndex - 1.
		byte := bytes at: placeIndex.
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'initialization' }
TextPostingsReader >> setPostings: aPostings [

	postings := aPostings.
	bytes := postings bytes.
	documentsSize := postings documentsSize.
	documentIndex := 0.
	placeIndex := bytes size + 1.
	document := 0.
	unread := 0
]

{ #category : 'private' }
TextPostingsReader >> skipPlaces [
	"The last byte of a number is the one under 128."

	[ unread > 0 ] whileTrue: [
			placeIndex := placeIndex - 1.
			(bytes at: placeIndex) < 128 ifTrue: [ unread := unread - 1 ] ]
]
