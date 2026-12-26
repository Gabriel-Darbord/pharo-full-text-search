"
I am documents that a `TextSegmentWriter` puts in a new segment. My subclasses take them from memory or from another segment. A document that was removed or replaced is left out.

start: how many documents of the new segment come before mine.
numbers: for each of my documents, its number in the new segment, or 0 when it is left out. It is nil when none is left out: `start` is then added to each number.
size: how many documents are not left out.
hashIndex: how many entries of my table of hashes were read.
nextHash: the hash of a key, times 2 to the 32, plus the new number of the document. They come in their order. It is nil after the last one.
"
Class {
	#name : 'TextSegmentSource',
	#superclass : 'Object',
	#instVars : [
		'start',
		'numbers',
		'size',
		'hashIndex',
		'nextHash'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'closing' }
TextSegmentSource >> close [
	"I am read, or nobody will read me."

	
]

{ #category : 'accessing' }
TextSegmentSource >> documentCount [
	"Answer how many documents I have, with those that are left out."

	self subclassResponsibility
]

{ #category : 'private' }
TextSegmentSource >> findNumbers [

	| next |
	next := start.
	numbers := WordArray new: self documentCount.
	1 to: numbers size do: [ :document | (self isLeftOut: document) ifFalse: [ numbers at: document put: (next := next + 1) ] ].
	size := next - start.
	size = numbers size ifTrue: [ numbers := nil ]
]

{ #category : 'hashes' }
TextSegmentSource >> goToFirstHash [

	hashIndex := 0.
	self goToNextHash
]

{ #category : 'hashes' }
TextSegmentSource >> goToNextHash [

	self subclassResponsibility
]

{ #category : 'accessing' }
TextSegmentSource >> isLeftOut: aDocument [

	^ self subclassResponsibility
]

{ #category : 'reading' }
TextSegmentSource >> keyBytesDo: aBlock [
	"Evaluate aBlock with the bytes of the key of each document that is not left out, in their order."

	self subclassResponsibility
]

{ #category : 'reading' }
TextSegmentSource >> lengthSizeOf: aFieldNumber [
	"Answer how many bytes the longest text of a field needs for its length: 1, 2 or 4."

	self subclassResponsibility
]

{ #category : 'reading' }
TextSegmentSource >> lengthsOf: aFieldNumber [
	"Answer an object that knows the length of each document, by at:."

	self subclassResponsibility
]

{ #category : 'accessing' }
TextSegmentSource >> newNumberOf: aDocument [
	"Answer 0 for a document that is left out."

	^ numbers ifNil: [ start + aDocument ] ifNotNil: [ numbers at: aDocument ]
]

{ #category : 'hashes' }
TextSegmentSource >> nextHash [

	^ nextHash
]

{ #category : 'accessing' }
TextSegmentSource >> numbers [

	^ numbers
]

{ #category : 'reading' }
TextSegmentSource >> putLengthsOf: aFieldNumber into: anArray [
	"Put the length of each document that is not left out at its new number."

	| lengths |
	lengths := self lengthsOf: aFieldNumber.
	1 to: self documentCount do: [ :document |
			| number |
			number := self newNumberOf: document.
			number = 0 ifFalse: [ anArray at: number put: (lengths at: document) ] ]
]

{ #category : 'accessing' }
TextSegmentSource >> size [

	^ size
]

{ #category : 'accessing' }
TextSegmentSource >> start [

	^ start
]

{ #category : 'accessing' }
TextSegmentSource >> start: anInteger [
	"anInteger is how many documents come before mine. Send it before anything else."

	start := anInteger.
	self findNumbers
]

{ #category : 'reading' }
TextSegmentSource >> termsOf: aFieldNumber [
	"Answer a cursor at the first word."

	self subclassResponsibility
]
