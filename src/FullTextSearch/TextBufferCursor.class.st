"
I go through the words of a `TextTermTable` in their order. A `TextSegmentWriter` reads me as it reads a `TextTermCursor`.

sorted: the postings, in the order of their words.
index: the one I am at.
"
Class {
	#name : 'TextBufferCursor',
	#superclass : 'Object',
	#instVars : [
		'sorted',
		'index'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextBufferCursor class >> on: anArray [

	^ self new setSorted: anArray
]

{ #category : 'testing' }
TextBufferCursor >> atEnd [

	^ index > sorted size
]

{ #category : 'accessing' }
TextBufferCursor >> bytes [
	"Answer the bytes of the word, or nil after the last one."

	^ self atEnd ifFalse: [ TextTermBytes of: self postings term ]
]

{ #category : 'moving' }
TextBufferCursor >> next [

	index := index + 1
]

{ #category : 'accessing' }
TextBufferCursor >> postings [

	^ sorted at: index
]

{ #category : 'initialization' }
TextBufferCursor >> setSorted: anArray [

	sorted := anArray.
	index := 1
]
