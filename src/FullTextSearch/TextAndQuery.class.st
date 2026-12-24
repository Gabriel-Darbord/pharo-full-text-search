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
	"To take documents away needs less work than to make a list of all the others."

	| wanted unwanted |
	wanted := OrderedCollection new.
	unwanted := OrderedCollection new.
	children do: [ :each |
			| matches |
			each isNegation
				ifTrue: [
						matches := each query matchesIn: aSearch.
						matches isVoid ifFalse: [ unwanted add: matches ] ]
				ifFalse: [
						matches := each matchesIn: aSearch.
						matches isVoid ifFalse: [ wanted add: matches ] ] ].
	^ aSearch intersection: wanted without: unwanted
]

{ #category : 'printing' }
TextAndQuery >> strength [

	^ 2
]
