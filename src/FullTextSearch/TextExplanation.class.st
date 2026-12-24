"
I say how a score came to be. My parts are the numbers that it was made of.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'fonts and more fonts' 'letters' ).
((index search: 'fonts old') first explain asString lines) first. ""'0.700 the sum for fonts OR old'""
```

value: a number.
text: what it is.
parts: more explanations.
"
Class {
	#name : 'TextExplanation',
	#superclass : 'Object',
	#instVars : [
		'value',
		'text',
		'parts'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextExplanation class >> value: aNumber text: aString [

	^ self value: aNumber text: aString parts: #(  )
]

{ #category : 'instance creation' }
TextExplanation class >> value: aNumber text: aString parts: aCollection [

	^ self new setValue: aNumber text: aString parts: aCollection
]

{ #category : 'converting' }
TextExplanation >> asString [
	"Answer a line for each explanation, with its parts under it."

	^ String streamContents: [ :stream | self writeOn: stream indent: 0 ]
]

{ #category : 'accessing' }
TextExplanation >> parts [

	^ parts
]

{ #category : 'printing' }
TextExplanation >> printOn: aStream [

	aStream nextPutAll: self asString
]

{ #category : 'initialization' }
TextExplanation >> setValue: aNumber text: aString parts: aCollection [

	value := aNumber.
	text := aString.
	parts := aCollection
]

{ #category : 'accessing' }
TextExplanation >> text [

	^ text
]

{ #category : 'accessing' }
TextExplanation >> value [

	^ value
]

{ #category : 'printing' }
TextExplanation >> writeOn: aStream indent: anInteger [

	aStream
		space: anInteger * 2;
		nextPutAll: (value printShowingDecimalPlaces: 3);
		space;
		nextPutAll: text.
	parts do: [ :each |
			aStream cr.
			each writeOn: aStream indent: anInteger + 1 ]
]
