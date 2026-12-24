"
I am one object that a question found.

```smalltalk
| index hit |
index := TextIndex of: [ :text | text ].
index add: 'Letters and fonts, old and new.'.
hit := (index search: 'font* new') first.
hit object. ""'Letters and fonts, old and new.'""
hit places first string. ""'fonts'""
(hit excerpt markedFrom: '[' to: ']'). ""'Letters and [fonts], old and [new].'""
```

`places` and `excerpt` read the text of the object again, as the index does not keep it. When the text has changed since then, they show what it is now.

They end with a `TextSearchTimeout` when the places take longer than the `timeLimit` of the index.

`explain` says how the score came to be, with what the index knows now.

reading: the text and its words, once somebody asked for them.
"
Class {
	#name : 'TextHit',
	#superclass : 'Object',
	#instVars : [
		'index',
		'query',
		'key',
		'score',
		'reading'
	],
	#category : 'FullTextSearch-Answer',
	#package : 'FullTextSearch',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
TextHit class >> index: anIndex query: aQuery key: anObject score: aNumber [

	^ self new
		  setIndex: anIndex
		  query: aQuery
		  key: anObject
		  score: aNumber
]

{ #category : 'accessing' }
TextHit >> excerpt [
	"Answer a TextExcerpt of about two lines."

	^ self excerptOfSize: 160
]

{ #category : 'accessing' }
TextHit >> excerptOf: aSymbol ofSize: anInteger [
	"Answer a TextExcerpt with about anInteger characters of one field."

	index fieldNamed: aSymbol.
	^ self reading ifNil: [ self noExcerpt ] ifNotNil: [ :found | found excerptOf: aSymbol ofSize: anInteger ]
]

{ #category : 'accessing' }
TextHit >> excerptOfSize: anInteger [
	"Answer a TextExcerpt with about anInteger characters, from the field that has most of the question."

	^ self reading ifNil: [ self noExcerpt ] ifNotNil: [ :found | found excerptOfSize: anInteger ]
]

{ #category : 'accessing' }
TextHit >> explain [
	"Answer a TextExplanation, or nil when the object is no longer an answer to the question."

	^ index explain: query forKey: key
]

{ #category : 'accessing' }
TextHit >> key [
	"Answer what the index keeps for the object. It is the object itself, if the index was not made by keyOf:objectOf:."

	^ key
]

{ #category : 'private' }
TextHit >> noExcerpt [

	^ TextExcerpt
		  field: index fields first name
		  text: ''
		  places: #(  )
		  size: 1
]

{ #category : 'accessing' }
TextHit >> object [
	"Answer nil when the index has only a key, and the object of the key is gone."

	^ index objectOfKey: key
]

{ #category : 'accessing' }
TextHit >> places [
	"Answer an array of TextPlace, in the order of the fields and of the texts."

	^ self reading ifNil: [ #(  ) ] ifNotNil: [ :found | found places ]
]

{ #category : 'printing' }
TextHit >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: (score printShowingDecimalPlaces: 3);
		space;
		print: key;
		nextPut: $)
]

{ #category : 'private' }
TextHit >> reading [
	"Answer nil when the object is gone."

	^ reading ifNil: [
			  reading := self object ifNotNil: [ :object |
					             (TextReading of: object fields: index fields query: query)
						             timeLimit: index timeLimit;
						             yourself ] ]
]

{ #category : 'accessing' }
TextHit >> score [

	^ score
]

{ #category : 'initialization' }
TextHit >> setIndex: anIndex query: aQuery key: anObject score: aNumber [

	index := anIndex.
	query := aQuery.
	key := anObject.
	score := aNumber
]
