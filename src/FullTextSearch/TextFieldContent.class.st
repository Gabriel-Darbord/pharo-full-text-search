"
I am what an index knows about one of its fields: which words are where, and how long each text is.

```smalltalk
| content |
content := TextFieldContent new.
content add: #( 'read' 1 'font' 2 ) as: 1.
content accept: 1.
(content terms at: 'font') documentCount. ""1""
content totalLength. ""2""
```

terms: a `TextTermTable`.
lengths: how many words the text of each document has, by its number.
totalLength: the sum of the lengths, for the documents that are alive.
"
Class {
	#name : 'TextFieldContent',
	#superclass : 'Object',
	#instVars : [
		'terms',
		'lengths',
		'totalLength'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'adding' }
TextFieldContent >> accept: aNumber [

	totalLength := totalLength + (lengths at: aNumber)
]

{ #category : 'adding' }
TextFieldContent >> add: words as: aNumber [
	"words has a string, then its position, then the next string."

	words pairsDo: [ :string :position | (terms postingsFor: string) addPlace: position in: aNumber ].
	aNumber > lengths size ifTrue: [
			lengths := (WordArray new: (lengths size * 2 max: aNumber))
				           replaceFrom: 1
				           to: lengths size
				           with: lengths
				           startingAt: 1;
				           yourself ].
	lengths at: aNumber put: words size // 2
]

{ #category : 'initialization' }
TextFieldContent >> initialize [

	super initialize.
	terms := TextTermTable new.
	lengths := WordArray new: 16.
	totalLength := 0
]

{ #category : 'accessing' }
TextFieldContent >> lengths [

	^ lengths
]

{ #category : 'storing' }
TextFieldContent >> read: anInteger from: aReader [

	lengths := WordArray new: (anInteger max: 1).
	1 to: anInteger do: [ :number | lengths at: number put: aReader readNumber ].
	totalLength := lengths sum.
	terms readFrom: aReader
]

{ #category : 'removing' }
TextFieldContent >> remove: aNumber [

	totalLength := totalLength - (lengths at: aNumber)
]

{ #category : 'converting' }
TextFieldContent >> renumbered: numbers [
	"Answer the same content with the new number of each document. 0 leaves a document out."

	| newLengths |
	newLengths := WordArray new: ((numbers inject: 0 into: [ :highest :each | highest max: each ]) max: 1).
	numbers doWithIndex: [ :number :old | number = 0 ifFalse: [ newLengths at: number put: (lengths at: old) ] ].
	^ self class new setTerms: (terms renumbered: numbers) lengths: newLengths totalLength: newLengths sum
]

{ #category : 'initialization' }
TextFieldContent >> setTerms: aTermTable lengths: aWordArray totalLength: anInteger [

	terms := aTermTable.
	lengths := aWordArray.
	totalLength := anInteger
]

{ #category : 'accessing' }
TextFieldContent >> terms [

	^ terms
]

{ #category : 'accessing' }
TextFieldContent >> totalLength [

	^ totalLength
]

{ #category : 'storing' }
TextFieldContent >> write: anInteger on: aWriter [
	"anInteger is the number of documents. None of them is dead."

	1 to: anInteger do: [ :number | aWriter writeNumber: (lengths at: number) ].
	terms writeOn: aWriter
]
