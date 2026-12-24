"
I keep the best documents of those that I am shown, in their order. They can come in any order.

```smalltalk
| best |
best := TextBestDocuments new: 2.
best add: 7 score: 1.5; add: 9 score: 2.0; add: 3 score: 1.5.
best documents. ""#(9 3)""
best canTake: 1.5 at: 8. ""false""
best canTake: 1.5 at: 2. ""true""
```

Of two documents with the same score, the one with the lower number comes first, as in a `TextAnswer`.

limit: how many I keep.
size: how many I have.
documents, scores: the best ones, the best first.
"
Class {
	#name : 'TextBestDocuments',
	#superclass : 'Object',
	#instVars : [
		'limit',
		'size',
		'documents',
		'scores'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextBestDocuments class >> new: anInteger [
	"Answer an object that keeps anInteger documents."

	^ self new setLimit: anInteger
]

{ #category : 'adding' }
TextBestDocuments >> add: aDocument score: aScore [

	| index |
	(self canTake: aScore at: aDocument) ifFalse: [ ^ self ].
	index := size < limit
		         ifTrue: [ size := size + 1 ]
		         ifFalse: [ limit ].
	[ index > 1 and: [ self is: aDocument score: aScore before: index - 1 ] ] whileTrue: [
			documents at: index put: (documents at: index - 1).
			scores at: index put: (scores at: index - 1).
			index := index - 1 ].
	documents at: index put: aDocument.
	scores at: index put: aScore
]

{ #category : 'adding' }
TextBestDocuments >> addAll: aTextMatches [
	"I am empty. When many are wanted, to sort all the documents takes less time than to put each at its place."

	| found values order |
	found := aTextMatches documents.
	values := aTextMatches scores.
	limit < 100 ifTrue: [ ^ found with: values do: [ :document :score | self add: document score: score ] ].
	order := (1 to: found size) asArray sort: [ :one :other |
			         | score otherScore |
			         score := values at: one.
			         otherScore := values at: other.
			         score > otherScore or: [ score = otherScore and: [ one <= other ] ] ].
	size := limit min: found size.
	1 to: size do: [ :rank |
			documents at: rank put: (found at: (order at: rank)).
			scores at: rank put: (values at: (order at: rank)) ]
]

{ #category : 'testing' }
TextBestDocuments >> canTake: aScore at: aDocument [
	"Tell whether a document with this score is one of the best until now. When it has a lower score, or a higher number, it is not either."

	| last |
	size < limit ifTrue: [ ^ true ].
	limit = 0 ifTrue: [ ^ false ].
	last := scores at: limit.
	^ aScore > last or: [ aScore = last and: [ aDocument < (documents at: limit) ] ]
]

{ #category : 'accessing' }
TextBestDocuments >> documents [

	^ documents first: size
]

{ #category : 'private' }
TextBestDocuments >> is: aDocument score: aScore before: anIndex [

	| other |
	other := scores at: anIndex.
	^ aScore > other or: [ aScore = other and: [ aDocument < (documents at: anIndex) ] ]
]

{ #category : 'testing' }
TextBestDocuments >> isFull [

	^ size = limit
]

{ #category : 'accessing' }
TextBestDocuments >> limit [

	^ limit
]

{ #category : 'printing' }
TextBestDocuments >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: size;
		nextPutAll: ' of ';
		print: limit;
		nextPut: $)
]

{ #category : 'accessing' }
TextBestDocuments >> scores [

	^ scores first: size
]

{ #category : 'initialization' }
TextBestDocuments >> setLimit: anInteger [

	limit := anInteger.
	documents := Array new: limit.
	scores := Array new: limit.
	size := 0
]

{ #category : 'accessing' }
TextBestDocuments >> size [

	^ size
]
