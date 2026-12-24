"
I read one object again, to find the places of a question in it. I make an index of this one object, so that the places are found in the same way as the hits.

```smalltalk
| index reading |
index := TextIndex of: [ :text | text ].
reading := TextReading of: 'Old fonts, new fonts.' fields: index fields query: (TextQuery word: 'fonts').
(reading places collect: [ :place | place start ]). ""#(5 16)""
```

texts: the text of each field.
words: the `TextWord`s of each text.
places: a `TextPlace` for each word and phrase that was found.
"
Class {
	#name : 'TextReading',
	#superclass : 'Object',
	#instVars : [
		'query',
		'fields',
		'texts',
		'words',
		'places',
		'search'
	],
	#category : 'FullTextSearch-Answer',
	#package : 'FullTextSearch',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
TextReading class >> of: anObject fields: aCollection query: aQuery [

	^ self new setObject: anObject fields: aCollection query: aQuery
]

{ #category : 'private' }
TextReading >> contentOf: someWords [

	^ TextFieldContent new
		  add: (Array streamContents: [ :stream |
						   someWords do: [ :each |
									   stream
										   nextPut: each string;
										   nextPut: each position ] ])
		  as: 1;
		  accept: 1;
		  yourself
]

{ #category : 'accessing' }
TextReading >> excerptOf: aSymbol ofSize: anInteger [

	^ self excerptOf: (fields findFirst: [ :each | each name = aSymbol ]) size: anInteger
]

{ #category : 'private' }
TextReading >> excerptOf: index size: anInteger [

	^ TextExcerpt
		  field: (fields at: index) name
		  text: (texts at: index)
		  places: (self places select: [ :each | each field = (fields at: index) name ])
		  size: anInteger
]

{ #category : 'accessing' }
TextReading >> excerptOfSize: anInteger [
	"Take the field with the most different words of the question close together. When several have as many, a long text says more than a short one."

	| excerpts best |
	excerpts := (1 to: fields size) collect: [ :index | self excerptOf: index size: anInteger ].
	best := excerpts first.
	excerpts allButFirst do: [ :each | (each isBetterThan: best) ifTrue: [ best := each ] ].
	^ best
]

{ #category : 'private' }
TextReading >> findPlaces [
	"A place is there once for each phrase, also when two patterns of the phrase find it."

	| found limits phrases |
	found := (1 to: fields size) collect: [ :each | Set new ].
	limits := words collect: [ :each | self limitsOf: each ].
	phrases := OrderedCollection new.
	query phrasesIn: search do: [ :phrase |
			phrases add: phrase.
			search placesOfPhrase: phrase do: [ :index :first :last |
					(found at: index) add: {
							((limits at: index) at: first) first.
							((limits at: index) at: last) last.
							phrases size } ] ].
	^ Array streamContents: [ :stream |
			  found doWithIndex: [ :some :index |
					  (some asArray sort: [ :one :other | self is: one before: other ]) do: [ :each |
							  stream nextPut: (TextPlace
									   field: (fields at: index) name
									   start: each first
									   stop: each second
									   string: ((texts at: index) copyFrom: each first to: each second)
									   query: (phrases at: each third)) ] ] ]
]

{ #category : 'private' }
TextReading >> is: anArray before: anotherArray [
	"Compare the first number that is different."

	anArray with: anotherArray do: [ :one :other | one = other ifFalse: [ ^ one < other ] ].
	^ true
]

{ #category : 'private' }
TextReading >> limitsOf: someWords [
	"Answer the first and the last character of each position. Several words can be at one."

	| limits |
	limits := Dictionary new.
	someWords do: [ :each |
			limits
				at: each position
				update: [ :old |
						{
							(old first min: each start).
							(old last max: each stop) } ]
				initial: [
						{
							each start.
							each stop } ] ].
	^ limits
]

{ #category : 'accessing' }
TextReading >> places [
	"Answer the places in the order of the fields, and of the texts."

	^ places ifNil: [ places := self findPlaces ]
]

{ #category : 'initialization' }
TextReading >> setObject: anObject fields: aCollection query: aQuery [

	| documents |
	fields := aCollection.
	query := aQuery.
	texts := fields collect: [ :each | each textOf: anObject ] as: Array.
	words := fields with: texts collect: [ :field :text | field analyzer wordsIn: text ].
	documents := TextDocumentTable new.
	documents
		add: anObject;
		accept: 1.
	search := TextSearch
		          fields: fields
		          contents: (words collect: [ :each | self contentOf: each ] as: Array)
		          documents: documents
		          ranking: TextBM25 new
]
