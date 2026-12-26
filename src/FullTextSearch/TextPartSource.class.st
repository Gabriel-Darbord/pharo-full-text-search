"
I am the documents of a `TextDiskPart`, for the `TextSegmentWriter` of a merge.

segment: a `TextDiskSegment` with files of its own, which I close at the end.
alive: a byte for each document, 1 when it counts, or nil when all do.
"
Class {
	#name : 'TextPartSource',
	#superclass : 'TextSegmentSource',
	#instVars : [
		'segment',
		'alive'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextPartSource class >> segment: aDiskSegment alive: aByteArray [
	"aDiskSegment is open, and nobody else has it. aByteArray does not change while I am read."

	^ self new setSegment: aDiskSegment alive: aByteArray
]

{ #category : 'closing' }
TextPartSource >> close [

	segment close
]

{ #category : 'accessing' }
TextPartSource >> documentCount [

	^ segment documentCount
]

{ #category : 'private' }
TextPartSource >> findNumbers [

	alive ifNotNil: [ ^ super findNumbers ].
	size := self documentCount
]

{ #category : 'hashes' }
TextPartSource >> goToNextHash [

	[ hashIndex < segment documentCount ] whileTrue: [
			| number |
			number := self newNumberOf: (segment documentAt: hashIndex).
			nextHash := ((segment hashAt: hashIndex) bitShift: 32) + number.
			hashIndex := hashIndex + 1.
			number = 0 ifFalse: [ ^ self ] ].
	nextHash := nil
]

{ #category : 'accessing' }
TextPartSource >> isLeftOut: aDocument [

	^ (alive at: aDocument) = 0
]

{ #category : 'reading' }
TextPartSource >> keyBytesDo: aBlock [

	| document |
	document := 0.
	segment keyBytesDo: [ :bytes |
			document := document + 1.
			(self newNumberOf: document) = 0 ifFalse: [ aBlock value: bytes ] ]
]

{ #category : 'reading' }
TextPartSource >> lengthSizeOf: aFieldNumber [

	^ (segment fieldAt: aFieldNumber) lengthSize
]

{ #category : 'reading' }
TextPartSource >> lengthsOf: aFieldNumber [

	^ TextDiskLengths of: { segment } starts: #( 0 ) field: aFieldNumber
]

{ #category : 'initialization' }
TextPartSource >> setSegment: aDiskSegment alive: aByteArray [

	segment := aDiskSegment.
	alive := aByteArray
]

{ #category : 'reading' }
TextPartSource >> termsOf: aFieldNumber [

	^ (segment fieldAt: aFieldNumber) terms
]
