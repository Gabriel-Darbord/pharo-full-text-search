"
I am a question made of several others. The score of a document is the sum of their scores.

children: an array of questions.
"
Class {
	#name : 'TextCompositeQuery',
	#superclass : 'TextQuery',
	#instVars : [
		'children'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextCompositeQuery class >> children: aCollection [

	^ self new setChildren: aCollection asArray
]

{ #category : 'converting' }
TextCompositeQuery >> asUnwanted [

	^ self class children: (children collect: [ :each | each asUnwanted ])
]

{ #category : 'accessing' }
TextCompositeQuery >> children [

	^ children copy
]

{ #category : 'printing' }
TextCompositeQuery >> connection [
	"Answer the word between two of my questions."

	^ self subclassResponsibility
]

{ #category : 'searching' }
TextCompositeQuery >> explain: aDocument in: aSearch [

	| parts |
	((self matchesIn: aSearch) scoreAt: aDocument) ifNil: [ ^ nil ].
	parts := children collect: [ :each | each explain: aDocument in: aSearch ] thenReject: [ :each | each isNil ].
	^ TextExplanation
		  value: (parts inject: 0.0 into: [ :sum :each | sum + each value ])
		  text: 'the sum for ' , self asString
		  parts: parts
]

{ #category : 'searching' }
TextCompositeQuery >> phrasesIn: aSearch do: aBlock [

	children do: [ :each | each phrasesIn: aSearch do: aBlock ]
]

{ #category : 'initialization' }
TextCompositeQuery >> setChildren: anArray [

	children := anArray
]

{ #category : 'printing' }
TextCompositeQuery >> writeOn: aStream [

	children do: [ :each | each writeOn: aStream inside: self strength ] separatedBy: [
			aStream
				space;
				nextPutAll: self connection;
				space ]
]
