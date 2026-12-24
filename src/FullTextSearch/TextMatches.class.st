"
I am what a question finds: the numbers of the documents, in their order, and the score of each.

```smalltalk
| matches |
matches := TextMatches documents: #( 2 5 9 ) scores: #( 1.5 0.5 2.0 ).
(matches scoreAt: 5). ""0.5""
(matches scoreAt: 6). ""nil""
(matches documentsIn: #( 1 2 9 )). ""#(2 9)""
```

isVoid: true when the question has no words that any field knows. It plays no part in a larger question then.
isOptional: true when some of the fields leave the word out, so that no document can be asked to have it.
"
Class {
	#name : 'TextMatches',
	#superclass : 'Object',
	#instVars : [
		'documents',
		'scores',
		'isVoid',
		'isOptional'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextMatches class >> documents: aCollection [
	"Answer matches that all have the score 0."

	^ self documents: aCollection scores: ((Array new: aCollection size)
			   atAllPut: 0.0;
			   yourself)
]

{ #category : 'instance creation' }
TextMatches class >> documents: aCollection scores: anotherCollection [

	^ self new setDocuments: aCollection scores: anotherCollection
]

{ #category : 'instance creation' }
TextMatches class >> void [
	"Answer what a question without any word finds."

	^ (self documents: #(  ) scores: #(  )) beVoid
]

{ #category : 'combining' }
TextMatches >> addScoresTo: sums of: anArray [
	"Add my score of each document of anArray to its place in sums."

	| index size |
	index := 1.
	size := documents size.
	anArray doWithIndex: [ :document :place |
			[ index <= size and: [ (documents at: index) < document ] ] whileTrue: [ index := index + 1 ].
			(index <= size and: [ (documents at: index) = document ]) ifTrue: [ sums at: place put: (sums at: place) + (scores at: index) ] ]
]

{ #category : 'initialization' }
TextMatches >> beVoid [

	isVoid := true
]

{ #category : 'accessing' }
TextMatches >> documents [

	^ documents
]

{ #category : 'combining' }
TextMatches >> documentsIn: anArray [
	"Answer the documents of anArray that I have too. They are in their order."

	^ self select: anArray that: true
]

{ #category : 'combining' }
TextMatches >> documentsNotIn: anArray [
	"Answer the documents of anArray that I do not have. They are in their order."

	^ self select: anArray that: false
]

{ #category : 'testing' }
TextMatches >> isOptional [

	^ isOptional
]

{ #category : 'accessing' }
TextMatches >> isOptional: aBoolean [

	isOptional := aBoolean
]

{ #category : 'testing' }
TextMatches >> isVoid [

	^ isVoid
]

{ #category : 'printing' }
TextMatches >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: documents size;
		nextPut: $)
]

{ #category : 'accessing' }
TextMatches >> scoreAt: aDocument [
	"Answer nil when the document is not here."

	^ documents findBinaryIndex: [ :each | aDocument - each ] do: [ :index | scores at: index ] ifNone: [ nil ]
]

{ #category : 'accessing' }
TextMatches >> scores [

	^ scores
]

{ #category : 'private' }
TextMatches >> select: anArray that: isHere [

	| index size |
	index := 1.
	size := documents size.
	^ Array new: anArray size streamContents: [ :stream |
			  anArray do: [ :document |
					  [ index <= size and: [ (documents at: index) < document ] ] whileTrue: [ index := index + 1 ].
					  (index <= size and: [ (documents at: index) = document ]) == isHere ifTrue: [ stream nextPut: document ] ] ]
]

{ #category : 'initialization' }
TextMatches >> setDocuments: aCollection scores: anotherCollection [

	documents := aCollection.
	scores := anotherCollection.
	isVoid := isOptional := false
]

{ #category : 'accessing' }
TextMatches >> size [

	^ documents size
]
