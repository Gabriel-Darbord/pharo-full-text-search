"
I am the documents of an index in memory, for a `TextSegmentWriter`.

documents, contents: a `TextDocumentTable`, and a `TextFieldContent` for each field.
keys: the bytes of the key of each document, or nil when it is left out.
hashes: for each document that is not left out, the hash of its key, times 2 to the 32, plus its number here. They are in their order.
"
Class {
	#name : 'TextBufferSource',
	#superclass : 'TextSegmentSource',
	#instVars : [
		'documents',
		'contents',
		'keys',
		'hashes'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextBufferSource class >> documents: aDocumentTable contents: anArray [

	^ self new setDocuments: aDocumentTable contents: anArray
]

{ #category : 'accessing' }
TextBufferSource >> documentCount [

	^ keys size
]

{ #category : 'hashes' }
TextBufferSource >> goToNextHash [

	hashIndex := hashIndex + 1.
	nextHash := hashes at: hashIndex ifAbsent: [ ^ nextHash := nil ].
	nextHash := nextHash - (nextHash bitAnd: 16rFFFFFFFF) + (self newNumberOf: (nextHash bitAnd: 16rFFFFFFFF))
]

{ #category : 'hashes' }
TextBufferSource >> hashes [

	^ hashes
]

{ #category : 'hashes' }
TextBufferSource >> hashesDo: aBlock [
	"Evaluate aBlock with the hash of each key, in their order, and the key."

	hashes do: [ :each | aBlock value: (each bitShift: -32) value: (documents at: (each bitAnd: 16rFFFFFFFF)) ]
]

{ #category : 'accessing' }
TextBufferSource >> isLeftOut: aDocument [

	^ (keys at: aDocument) isNil
]

{ #category : 'reading' }
TextBufferSource >> keyBytesDo: aBlock [

	keys do: [ :bytes | bytes ifNotNil: [ aBlock value: bytes ] ]
]

{ #category : 'reading' }
TextBufferSource >> lengthSizeOf: aFieldNumber [

	| highest lengths |
	lengths := self lengthsOf: aFieldNumber.
	highest := 0.
	1 to: self documentCount do: [ :document | highest := highest max: (lengths at: document) ].
	highest < 256 ifTrue: [ ^ 1 ].
	^ highest < 65536
		  ifTrue: [ 2 ]
		  ifFalse: [ 4 ]
]

{ #category : 'reading' }
TextBufferSource >> lengthsOf: aFieldNumber [

	^ (contents at: aFieldNumber) lengths
]

{ #category : 'initialization' }
TextBufferSource >> setDocuments: aDocumentTable contents: anArray [

	documents := aDocumentTable.
	contents := anArray.
	keys := (1 to: documents last) collect: [ :document |
		        (documents isAlive: document) ifTrue: [ TextIndexWriter bytesOfKey: (documents at: document) ] ].
	hashes := OrderedCollection new: documents size.
	1 to: documents last do: [ :document |
			(documents isAlive: document) ifTrue: [
				hashes add: ((TextIndexWriter hashOfKey: (documents at: document)) bitShift: 32) + document ] ].
	hashes := hashes asArray sort
]

{ #category : 'reading' }
TextBufferSource >> termsOf: aFieldNumber [

	^ TextBufferCursor on: (contents at: aFieldNumber) terms sorted
]
