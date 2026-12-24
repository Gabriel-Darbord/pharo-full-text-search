"
I add numbers for documents that come in any order, and answer them as `TextMatches`. Then I can be used again.

```smalltalk
| accumulator matches |
accumulator := TextAccumulator new: 10.
accumulator add: 1.5 at: 7; add: 0.5 at: 2; add: 1.0 at: 7.
matches := accumulator takeMatches.
matches documents -> matches scores. ""#(2 7)->#(0.5 2.5)""
```

I am sent a message for each document of each word of a question, so I am written to be fast.

values: the sum of each document, or nil.
documents: those that have one, in the order in which they came. It is longer than there are documents.
size: how many documents there are.
isInOrder: true as long as each document that came was higher than the one before it.
"
Class {
	#name : 'TextAccumulator',
	#superclass : 'Object',
	#instVars : [
		'values',
		'documents',
		'size',
		'isInOrder'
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
	old := values at: aDocument.
	old ifNotNil: [
			values at: aDocument put: old + aNumber.
			^ self ].
	values at: aDocument put: aNumber.
	size = documents size ifTrue: [ documents := documents grownBy: size + 16 ].
	(size > 0 and: [ aDocument < (documents at: size) ]) ifTrue: [ isInOrder := false ].
	size := size + 1.
	documents at: size put: aDocument
]

{ #category : 'initialization' }
TextAccumulator >> setSize: anInteger [

	values := Array new: anInteger.
	documents := Array new: 16.
	size := 0.
	isInOrder := true
]

{ #category : 'private' }
TextAccumulator >> sortedDocuments [
	"The documents of one word are in their order already. When there are many others, to look at all the values takes less time than to sort."

	| sorted |
	sorted := documents first: size.
	isInOrder ifTrue: [ ^ sorted ].
	size * 16 < values size ifTrue: [ ^ sorted sort ].
	size := 0.
	1 to: values size do: [ :document | (values at: document) ifNotNil: [ sorted at: (size := size + 1) put: document ] ].
	^ sorted
]

{ #category : 'accessing' }
TextAccumulator >> takeMatches [
	"Answer the documents with their sums, and forget them."

	| found sums |
	found := self sortedDocuments.
	sums := Array new: found size.
	1 to: found size do: [ :index |
			| document |
			document := found at: index.
			sums at: index put: (values at: document).
			values at: document put: nil ].
	size := 0.
	isInOrder := true.
	^ TextMatches documents: found scores: sums
]
