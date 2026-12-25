"
I ask for the documents that all of my questions find.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' ).
(index search: 'fonts AND new') size. ""1""
```

A word can be left out by some of the fields that are searched, and not by the others: `the` is a word in the name of a method, and says little in its English comment. A document cannot be asked to have such a word, so it is optional: it only counts for the score. When all the words that I want are optional, one of them must be there.
"
Class {
	#name : 'TextAndQuery',
	#superclass : 'TextCompositeQuery',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'combining' }
TextAndQuery >> & aQuery [

	^ TextQuery all: (children copyWith: aQuery)
]

{ #category : 'printing' }
TextAndQuery >> connection [

	^ 'AND'
]

{ #category : 'searching' }
TextAndQuery >> matchesIn: aSearch [

	^ self partsBy: [ :each | each matchesIn: aSearch ] do: [ :wanted :unwanted | aSearch intersection: wanted without: unwanted ]
]

{ #category : 'searching' }
TextAndQuery >> partsBy: aBlock do: anotherBlock [
	"Evaluate anotherBlock with what aBlock answers for the questions that I want, and for those that a NOT is before. To take documents away needs less work than to make a list of all the others."

	| wanted unwanted |
	wanted := OrderedCollection new.
	unwanted := OrderedCollection new.
	children do: [ :each |
			| parts part |
			parts := each isNegation
				         ifTrue: [ unwanted ]
				         ifFalse: [ wanted ].
			part := aBlock value: (each isNegation
					         ifTrue: [ each query ]
					         ifFalse: [ each ]).
			part isVoid ifFalse: [ parts add: part ] ].
	^ anotherBlock value: wanted value: unwanted
]

{ #category : 'searching' }
TextAndQuery >> scorerIn: aSearch [

	^ self partsBy: [ :each | each scorerIn: aSearch ] do: [ :wanted :unwanted | aSearch scorerOfAll: wanted without: unwanted ]
]

{ #category : 'printing' }
TextAndQuery >> strength [

	^ 2
]
