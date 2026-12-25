"
I ask for the documents that another question does not find. They all have the score 0.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'letters' ).
((index search: 'fonts -old') collect: [ :hit | hit object ]). ""#('new fonts')""
((index search: 'NOT old') collect: [ :hit | hit object ]). ""#('new fonts' 'letters')""
```
"
Class {
	#name : 'TextNotQuery',
	#superclass : 'TextQuery',
	#instVars : [
		'query'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextNotQuery class >> query: aQuery [

	^ self new setQuery: aQuery
]

{ #category : 'searching' }
TextNotQuery >> explain: aDocument in: aSearch [

	^ (query explain: aDocument in: aSearch) ifNil: [ TextExplanation value: 0.0 text: 'for ' , self asString ] ifNotNil: [ nil ]
]

{ #category : 'testing' }
TextNotQuery >> isNegation [

	^ true
]

{ #category : 'searching' }
TextNotQuery >> matchesIn: aSearch [

	| matches |
	matches := query matchesIn: aSearch.
	matches isVoid ifTrue: [ ^ matches ].
	^ TextMatches documents: (matches documentsNotIn: aSearch allDocuments)
]

{ #category : 'searching' }
TextNotQuery >> phrasesIn: aSearch do: aBlock [
	"A text should not have my words."

	
]

{ #category : 'accessing' }
TextNotQuery >> query [

	^ query
]

{ #category : 'searching' }
TextNotQuery >> scorerIn: aSearch [

	^ aSearch scorerWithout: (query scorerIn: aSearch)
]

{ #category : 'initialization' }
TextNotQuery >> setQuery: aQuery [

	query := aQuery
]

{ #category : 'printing' }
TextNotQuery >> strength [

	^ 3
]

{ #category : 'printing' }
TextNotQuery >> writeOn: aStream [

	aStream nextPutAll: 'NOT '.
	query writeOn: aStream inside: 2
]
