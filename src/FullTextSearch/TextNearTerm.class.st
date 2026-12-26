"
I am all the words of an index that become a string by a few changes. A change is a letter that is replaced, added or taken away, or two neighbours that change places; no letter is changed twice.

```smalltalk
TextNearTerm string: 'font' distance: 1. ""font~1""
```

I walk through the words in their order. Two words that follow each other often start with the same letters, and what I know about these letters is not computed again. When no change of the rest can help, I leave out all the words with this start.
"
Class {
	#name : 'TextNearTerm',
	#superclass : 'TextTerm',
	#instVars : [
		'distance'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextNearTerm class >> string: aString distance: anInteger [

	^ (self string: aString) setDistance: anInteger
]

{ #category : 'comparing' }
TextNearTerm >> = anObject [

	^ super = anObject and: [ distance = anObject distance ]
]

{ #category : 'accessing' }
TextNearTerm >> distance [

	^ distance
]

{ #category : 'comparing' }
TextNearTerm >> hash [

	^ super hash bitXor: distance hash
]

{ #category : 'searching' }
TextNearTerm >> postingsIn: aTermTable for: aSearch do: aBlock [

	distance = 0 ifTrue: [ ^ (aTermTable at: string) ifNotNil: [ :postings | aBlock value: postings value: 1 ] ].
	aTermTable
		walkWith: (TextNearWalk string: string distance: distance)
		during: aSearch
		do: [ :postings :changes | aBlock value: postings value: 1 / (1.0 + changes) ]
]

{ #category : 'initialization' }
TextNearTerm >> setDistance: anInteger [

	distance := anInteger
]

{ #category : 'printing' }
TextNearTerm >> writeOn: aStream [

	super writeOn: aStream.
	aStream
		nextPut: $~;
		print: distance
]
