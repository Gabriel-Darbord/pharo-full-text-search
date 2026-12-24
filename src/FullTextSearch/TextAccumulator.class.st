"
I add numbers for documents that come in any order, and answer them as `TextMatches`. Then I can be used again.

```smalltalk
| accumulator matches |
accumulator := TextAccumulator new: 10.
accumulator add: 1.5 at: 7; add: 0.5 at: 2; add: 1.0 at: 7.
matches := accumulator takeMatches.
matches documents -> matches scores. ""#(2 7)->#(0.5 2.5)""
```

values: the sum of each document, or nil.
documents: those that have one, in the order in which they came.
"
Class {
	#name : 'TextAccumulator',
	#superclass : 'Object',
	#instVars : [
		'values',
		'documents'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextAccumulator class >> new: anInteger [
	"anInteger is the highest number of a document."

	^ self new setSize: anInteger
]

{ #category : 'adding' }
TextAccumulator >> add: aNumber at: aDocument [

	| old |
	(old := values at: aDocument)
		ifNil: [
				documents addLast: aDocument.
				values at: aDocument put: aNumber ]
		ifNotNil: [ values at: aDocument put: old + aNumber ]
]

{ #category : 'private' }
TextAccumulator >> isInOrder: aCollection [

	| last |
	last := 0.
	aCollection do: [ :each |
			each < last ifTrue: [ ^ false ].
			last := each ].
	^ true
]

{ #category : 'initialization' }
TextAccumulator >> setSize: anInteger [

	values := Array new: anInteger.
	documents := OrderedCollection new
]

{ #category : 'private' }
TextAccumulator >> sortedDocuments [
	"The documents of one word are in their order already. When there are many others, to look at all the values takes less time than to sort."

	(self isInOrder: documents) ifTrue: [ ^ documents asArray ].
	documents size * 16 < values size ifTrue: [ ^ documents asArray sort ].
	^ Array
		  new: documents size
		  streamContents: [ :stream | values doWithIndex: [ :value :document | value ifNotNil: [ stream nextPut: document ] ] ]
]

{ #category : 'accessing' }
TextAccumulator >> takeMatches [
	"Answer the documents with their sums, and forget them."

	| found |
	found := self sortedDocuments.
	documents := OrderedCollection new.
	^ TextMatches documents: found scores: (found collect: [ :each |
				   | value |
				   value := values at: each.
				   values at: each put: nil.
				   value ])
]
