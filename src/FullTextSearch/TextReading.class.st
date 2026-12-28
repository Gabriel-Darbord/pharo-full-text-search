"
I read one object again, to find the places of a question in it. I make an index of this one object, so that the places are found in the same way as the hits.

```smalltalk
| index reading |
index := TextIndex of: [ :text | text ].
reading := TextReading of: 'Old fonts, new fonts.' fields: index fields query: (TextQuery word: 'fonts').
(reading places collect: [ :place | place start ]). ""#(5 16)""
```

A question can ask for words that are everywhere in a long text. `timeLimit:` says how long I look for its places, then I signal a `TextSearchTimeout`. The time to read the text itself does not count, as it does not depend on the question.

texts: the text of each field.
words: the `TextWord`s of each text.
places: a `TextPlace` for each word and phrase that was found.
timeLimit: how long the search for the places can take, or nil.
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
		'search',
		'timeLimit'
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
		  words: (words at: index)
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
	"A place is there once for each phrase, also when two patterns of the phrase find it, or when the question has the phrase twice."

	| found limits numbers searched |
	found := (1 to: fields size) collect: [ :each | Set new ].
	limits := words collect: [ :each | self limitsOf: each ].
	numbers := OrderedDictionary new.
	searched := Set new.
	search timeLimit: timeLimit.
	query phrasesIn: search do: [ :phrase |
			| number part |
			number := numbers at: phrase ifAbsentPut: [ numbers size + 1 ].
			part := number -> search scope asArray.
			(searched includes: part) ifFalse: [
					searched add: part.
					search placesOfPhrase: phrase do: [ :index :first :last |
							search checkTime.
							(found at: index) add: {
									((limits at: index) at: first) first.
									((limits at: index) at: last) last.
									number } ] ] ].
	^ self placesFrom: found phrases: numbers keys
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

{ #category : 'private' }
TextReading >> placesFrom: found phrases: phrases [
	"Answer an array of TextPlace, in the order of the fields and of the texts. found has a set for each field, with the start, the stop and the number of the phrase of each place."

	^ Array streamContents: [ :stream |
			  found doWithIndex: [ :some :index |
					  | sorted |
					  sorted := some asArray sort: [ :one :other |
							            search checkTime.
							            self is: one before: other ].
					  sorted do: [ :each |
							  search checkTime.
							  stream nextPut: (TextPlace
									   field: (fields at: index) name
									   start: each first
									   stop: each second
									   string: ((texts at: index) copyFrom: each first to: each second)
									   query: (phrases at: each third)) ] ] ]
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

{ #category : 'accessing' }
TextReading >> timeLimit: aDuration [
	"nil sets no limit."

	timeLimit := aDuration
]
