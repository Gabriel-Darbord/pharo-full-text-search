"
I say in which documents of a `TextDiskState` a word is, and at which places. I put together the `TextSegmentPostings` of the segments that have the word. I answer what `TextPostings` answer for an index in memory.

parts, starts: the postings, and for each of them the number before the first document of its segment.
documentsSize: how many documents have the word, with the removed ones.
documentCount: how many without them.
blocks: my `TextDiskBlocks`, when somebody asked for them.
"
Class {
	#name : 'TextDiskPostings',
	#superclass : 'Object',
	#instVars : [
		'term',
		'state',
		'parts',
		'starts',
		'documentsSize',
		'documentCount',
		'blocks'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskPostings class >> term: aString parts: anArray starts: anotherArray in: aDiskState [

	^ self new
		  setTerm: aString
		  parts: anArray
		  starts: anotherArray
		  in: aDiskState
]

{ #category : 'accessing' }
TextDiskPostings >> blocksWith: aDiskLengths during: aSearch [

	^ blocks := TextDiskBlocks on: self lengths: aDiskLengths during: aSearch
]

{ #category : 'private' }
TextDiskPostings >> countIn: aSegmentPostings after: aStart [

	| count alive |
	(state hasRemovedAfter: aStart) ifFalse: [ ^ aSegmentPostings documentCount ].
	alive := state alive.
	count := 0.
	aSegmentPostings documentsDo: [ :document :times | count := count + (alive at: aStart + document) ].
	^ count
]

{ #category : 'accessing' }
TextDiskPostings >> documentCount [
	"Answer how many documents that count have the word. Where some were removed, I read all of them."

	^ documentCount ifNil: [
			  | sum |
			  sum := 0.
			  parts with: starts do: [ :part :start | sum := sum + (self countIn: part after: start) ].
			  documentCount := sum ]
]

{ #category : 'enumerating' }
TextDiskPostings >> documentsDo: aBlock [
	"Evaluate aBlock with each document, and how many times the word is in it. Some can be removed."

	parts with: starts do: [ :part :start |
			start = 0
				ifTrue: [ part documentsDo: aBlock ]
				ifFalse: [ part documentsDo: [ :document :count | aBlock value: start + document value: count ] ] ]
]

{ #category : 'accessing' }
TextDiskPostings >> documentsSize [
	"Answer how many documents have the word, with the removed ones. It tells rare words from common ones without reading me."

	^ documentsSize
]

{ #category : 'accessing' }
TextDiskPostings >> parts [

	^ parts
]

{ #category : 'printing' }
TextDiskPostings >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: term;
		nextPut: $)
]

{ #category : 'accessing' }
TextDiskPostings >> reader [

	^ TextDiskPostingsReader on: (blocks ifNil: [ self blocksWith: nil during: nil ])
]

{ #category : 'initialization' }
TextDiskPostings >> setTerm: aString parts: anArray starts: anotherArray in: aDiskState [

	term := aString.
	parts := anArray.
	starts := anotherArray.
	state := aDiskState.
	documentsSize := parts inject: 0 into: [ :sum :each | sum + each documentCount ]
]

{ #category : 'accessing' }
TextDiskPostings >> startOf: aPartNumber [

	^ starts at: aPartNumber
]

{ #category : 'accessing' }
TextDiskPostings >> term [

	^ term
]

{ #category : 'accessing' }
TextDiskPostings >> usedSize [

	^ documentsSize
]
