"
I ask for the words that are nearly mine: one or two letters are changed, are missing, are too many, or have changed places with their neighbour.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'a font' 'a fnot' 'a front' 'a fact' ).
(index search: (TextQuery fuzzy: 'font')) size. ""3""
(index search: (TextQuery fuzzy: 'font' distance: 2)) size. ""4""
```

All the words that I find count as one word for the score. A word with one change counts for a half, and one with two changes for a third.

distance: how many changes are allowed. When it is nil, the size of the word decides: none up to 2 letters, one up to 5 letters, two for longer words.
"
Class {
	#name : 'TextFuzzyQuery',
	#superclass : 'TextPhraseQuery',
	#instVars : [
		'distance'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextFuzzyQuery class >> string: aString distance: anInteger [

	(anInteger isNil or: [ anInteger between: 0 and: 2 ]) ifFalse: [
		TextIndexError signal: 'At most 2 letters of a word can be wrong' ].
	^ (self string: aString) setDistance: anInteger
]

{ #category : 'private' }
TextFuzzyQuery >> addTerm: aString at: aPosition to: aPattern [

	aPattern add: (TextNearTerm string: aString distance: (self distanceFor: aString)) at: aPosition
]

{ #category : 'private' }
TextFuzzyQuery >> addWords: words of: aString at: aPosition to: aPattern using: anAnalyzer [
	"A letter that is wrong can lead to a wrong stem, so I also look for the word without its stem."

	| parts |
	words ifEmpty: [ ^ self ].
	words do: [ :each | self addTerm: each string at: aPosition + each position to: aPattern ].
	parts := anAnalyzer partsIn: aString.
	(words collect: [ :each | each position ] as: Array) = (0 to: parts size - 1) asArray ifFalse: [ ^ self ].
	parts doWithIndex: [ :each :index | self addTerm: each at: aPosition + index - 1 to: aPattern ]
]

{ #category : 'accessing' }
TextFuzzyQuery >> distance [

	^ distance
]

{ #category : 'private' }
TextFuzzyQuery >> distanceFor: aString [

	^ distance ifNil: [
			  aString size < 3
				  ifTrue: [ 0 ]
				  ifFalse: [
						  aString size < 6
							  ifTrue: [ 1 ]
							  ifFalse: [ 2 ] ] ]
]

{ #category : 'initialization' }
TextFuzzyQuery >> setDistance: anInteger [

	distance := anInteger
]

{ #category : 'printing' }
TextFuzzyQuery >> writeOn: aStream [

	super writeOn: aStream.
	aStream nextPut: $~.
	distance ifNotNil: [ aStream print: distance ]
]
