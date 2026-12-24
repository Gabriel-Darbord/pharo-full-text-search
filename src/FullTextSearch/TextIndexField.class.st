"
I describe one field of an index, such as the title of a page or its text. I know how to read the text from an object, and how to cut it into words.

```smalltalk
| index |
index := TextIndex new.
index field: #name of: [ :class | class name ] weight: 3.
(index fieldNamed: #name) weight. ""3""
```

name: a symbol, for a question such as `name:stream`.
reader: a block that answers the text of an object, or nil.
weight: how much a word counts here, beside the other fields. It can change at any time.
analyzer: the `TextAnalyzer` that makes the words.
"
Class {
	#name : 'TextIndexField',
	#superclass : 'Object',
	#instVars : [
		'name',
		'reader',
		'weight',
		'analyzer'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'instance creation' }
TextIndexField class >> named: aSymbol reader: aBlock weight: aNumber analyzer: anAnalyzer [

	^ self new
		  setName: aSymbol
		  reader: aBlock
		  weight: aNumber
		  analyzer: anAnalyzer
]

{ #category : 'accessing' }
TextIndexField >> analyzer [

	^ analyzer
]

{ #category : 'accessing' }
TextIndexField >> name [

	^ name
]

{ #category : 'printing' }
TextIndexField >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
TextIndexField >> setName: aSymbol reader: aBlock weight: aNumber analyzer: anAnalyzer [

	name := aSymbol asSymbol.
	reader := aBlock.
	analyzer := anAnalyzer.
	self weight: aNumber
]

{ #category : 'reading' }
TextIndexField >> textOf: anObject [
	"Answer the text of anObject. An object can have none."

	^ (reader value: anObject) ifNil: [ '' ] ifNotNil: [ :text | text asString ]
]

{ #category : 'accessing' }
TextIndexField >> weight [

	^ weight
]

{ #category : 'accessing' }
TextIndexField >> weight: aNumber [

	aNumber >= 0 ifFalse: [ TextIndexError signal: 'The weight of a field is at least 0' ].
	weight := aNumber
]

{ #category : 'reading' }
TextIndexField >> wordsOf: anObject [
	"Answer an array with each word of the text, followed by its position."

	^ Array streamContents: [ :stream |
			  analyzer wordsIn: (self textOf: anObject) do: [ :string :position |
					  stream
						  nextPut: string;
						  nextPut: position ] ]
]
