"
I find the stem of a word by an algorithm of the project Snowball. Each of my subclasses is one algorithm, for one language.

```smalltalk
(SnowballStemmer forLanguage: 'english') stem: 'connections'. ""'connect'""
(SnowballStemmer forLanguage: 'fr') stem: 'continuellement'. ""'continuel'""
SnowballStemmer languageNames size. ""39""
```

A language is asked for by its name in English or by its ISO 639 codes. The word must be in small letters, with its accents.

The methods of my subclasses are translated by `SnowballTranslator`, in the package FullTextSearch-Snowball, from the files in `data/snowball`. Do not change them by hand. I am what they need to run: a word with a cursor in it. The variables and the messages follow the manual of the Snowball language.

`stem:` works on a copy of the receiver, so several processes can share a stemmer.

current: the word, which changes while the algorithm runs.
cursor: how many characters are before the place where the algorithm looks.
limit, limitBackward: the ends of the part that the algorithm sees, counted in the same way.
sliceStart, sliceEnd: the part to replace.
tables: the groupings and the amongs of a subclass, made when they are first needed.
"
Class {
	#name : 'SnowballStemmer',
	#superclass : 'Object',
	#instVars : [
		'current',
		'cursor',
		'limit',
		'limitBackward',
		'sliceStart',
		'sliceEnd'
	],
	#classInstVars : [
		'tables'
	],
	#category : 'FullTextSearch-Stemmers-Runtime',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Runtime'
}

{ #category : 'accessing' }
SnowballStemmer class >> classForLanguage: aString [
	"Answer the class of the algorithm for a language, by its name in English or by its ISO 639 code."

	| name |
	name := aString asString asLowercase.
	^ self subclasses detect: [ :each | each languageCodes includes: name ] ifNone: [ SnowballLanguageError signalFor: aString ]
]

{ #category : 'instance creation' }
SnowballStemmer class >> forLanguage: aString [

	^ (self classForLanguage: aString) new
]

{ #category : 'testing' }
SnowballStemmer class >> isAbstract [

	^ self == SnowballStemmer
]

{ #category : 'accessing' }
SnowballStemmer class >> languageCodes [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SnowballStemmer class >> languageName [
	"Answer the name of the algorithm in Snowball. It is a language, or the author of the algorithm when a language has several."

	^ self languageCodes first
]

{ #category : 'accessing' }
SnowballStemmer class >> languageNames [

	^ (self subclasses collect: [ :each | each languageName ] as: Array) sort
]

{ #category : 'private' }
SnowballStemmer class >> resetMyTables [

	tables := nil
]

{ #category : 'tables' }
SnowballStemmer class >> resetTables [
	"Forget the tables of all the algorithms. They are made again when they are needed."

	self withAllSubclassesDo: [ :each | each resetMyTables ]
]

{ #category : 'accessing' }
SnowballStemmer class >> snowballVersion [
	"Answer the version of Snowball that my subclasses come from."

	^ '3.2.1'
]

{ #category : 'accessing' }
SnowballStemmer class >> stopWords [
	"Answer the words that say little about a text, from the project snowball-stopwords, or nothing when it has no list for the language."

	^ #(  )
]

{ #category : 'tables' }
SnowballStemmer class >> tableAt: anInteger ifAbsentPut: aBlock [

	tables ifNil: [ tables := Array new: self tableCount ].
	^ (tables at: anInteger) ifNil: [ tables at: anInteger put: aBlock value ]
]

{ #category : 'accessing' }
SnowballStemmer class >> tableCount [

	^ self subclassResponsibility
]

{ #category : 'tables' }
SnowballStemmer >> among: anInteger endings: anArray [

	^ self class tableAt: anInteger ifAbsentPut: [ SnowballAmong strings: anArray backward: true ]
]

{ #category : 'tables' }
SnowballStemmer >> among: anInteger strings: anArray [

	^ self class tableAt: anInteger ifAbsentPut: [ SnowballAmong strings: anArray backward: false ]
]

{ #category : 'changing' }
SnowballStemmer >> attach: aString [
	"Put aString after the cursor."

	| place |
	place := cursor.
	self insert: aString.
	cursor := place
]

{ #category : 'moving backward' }
SnowballStemmer >> back [

	cursor > limitBackward ifFalse: [ ^ false ].
	cursor := cursor - 1.
	^ true
]

{ #category : 'finding' }
SnowballStemmer >> find: anAmong [
	"Move past the longest string of anAmong that is the next text. Answer its result, or 0 when there is none."

	| node index best pending |
	node := anAmong.
	index := cursor.
	pending := #(  ).
	[
		node result ifNotNil: [
				node condition
					ifNil: [
							best := node -> index.
							pending := #(  ) ]
					ifNotNil: [ pending := pending copyWith: node -> index ] ].
		index < limit and: [ (node := node childAt: (current at: index + 1)) isNotNil ] ] whileTrue: [ index := index + 1 ].
	^ self take: best orLastOf: pending
]

{ #category : 'finding' }
SnowballStemmer >> findBack: anAmong [
	"Move before the longest string of anAmong that ends here. Answer its result, or 0 when there is none."

	| node index best pending |
	node := anAmong.
	index := cursor.
	pending := #(  ).
	[
		node result ifNotNil: [
				node condition
					ifNil: [
							best := node -> index.
							pending := #(  ) ]
					ifNotNil: [ pending := pending copyWith: node -> index ] ].
		index > limitBackward and: [ (node := node childAt: (current at: index)) isNotNil ] ] whileTrue: [ index := index - 1 ].
	^ self take: best orLastOf: pending
]

{ #category : 'moving backward' }
SnowballStemmer >> goBackPastIn: aGrouping [

	^ (self goBackToIn: aGrouping) and: [ self back ]
]

{ #category : 'moving backward' }
SnowballStemmer >> goBackPastNotIn: aGrouping [

	^ (self goBackToNotIn: aGrouping) and: [ self back ]
]

{ #category : 'moving backward' }
SnowballStemmer >> goBackToIn: aGrouping [

	[ cursor > limitBackward ] whileTrue: [
			(aGrouping includes: (current at: cursor)) ifTrue: [ ^ true ].
			cursor := cursor - 1 ].
	^ false
]

{ #category : 'moving backward' }
SnowballStemmer >> goBackToNotIn: aGrouping [

	[ cursor > limitBackward ] whileTrue: [
			(aGrouping includes: (current at: cursor)) ifFalse: [ ^ true ].
			cursor := cursor - 1 ].
	^ false
]

{ #category : 'moving' }
SnowballStemmer >> goPastIn: aGrouping [

	^ (self goToIn: aGrouping) and: [ self next ]
]

{ #category : 'moving' }
SnowballStemmer >> goPastNotIn: aGrouping [

	^ (self goToNotIn: aGrouping) and: [ self next ]
]

{ #category : 'moving' }
SnowballStemmer >> goToIn: aGrouping [
	"Move to the next character that is in aGrouping."

	[ cursor < limit ] whileTrue: [
			(aGrouping includes: (current at: cursor + 1)) ifTrue: [ ^ true ].
			cursor := cursor + 1 ].
	^ false
]

{ #category : 'moving' }
SnowballStemmer >> goToNotIn: aGrouping [

	[ cursor < limit ] whileTrue: [
			(aGrouping includes: (current at: cursor + 1)) ifFalse: [ ^ true ].
			cursor := cursor + 1 ].
	^ false
]

{ #category : 'tables' }
SnowballStemmer >> grouping: anInteger characters: aString [

	^ self class tableAt: anInteger ifAbsentPut: [ SnowballGrouping characters: aString ]
]

{ #category : 'moving' }
SnowballStemmer >> hop: anInteger [

	(anInteger >= 0 and: [ cursor + anInteger <= limit ]) ifFalse: [ ^ false ].
	cursor := cursor + anInteger.
	^ true
]

{ #category : 'moving backward' }
SnowballStemmer >> hopBack: anInteger [

	(anInteger >= 0 and: [ cursor - anInteger >= limitBackward ]) ifFalse: [ ^ false ].
	cursor := cursor - anInteger.
	^ true
]

{ #category : 'changing' }
SnowballStemmer >> insert: aString [
	"Put aString before the cursor."

	| place |
	place := cursor.
	self replaceFrom: place to: place with: aString.
	place <= sliceStart ifTrue: [ sliceStart := sliceStart + aString size ].
	place <= sliceEnd ifTrue: [ sliceEnd := sliceEnd + aString size ]
]

{ #category : 'moving backward' }
SnowballStemmer >> moveBackTo: anInteger [

	cursor >= anInteger ifFalse: [ ^ false ].
	cursor := anInteger.
	^ true
]

{ #category : 'moving' }
SnowballStemmer >> moveTo: anInteger [

	cursor <= anInteger ifFalse: [ ^ false ].
	cursor := anInteger.
	^ true
]

{ #category : 'moving' }
SnowballStemmer >> next [

	cursor < limit ifFalse: [ ^ false ].
	cursor := cursor + 1.
	^ true
]

{ #category : 'reading' }
SnowballStemmer >> read: aString [
	"Move past aString when it is the next text."

	| size |
	size := aString size.
	cursor + size <= limit ifFalse: [ ^ false ].
	1 to: size do: [ :index | (current at: cursor + index) == (aString at: index) ifFalse: [ ^ false ] ].
	cursor := cursor + size.
	^ true
]

{ #category : 'reading backward' }
SnowballStemmer >> readBack: aString [
	"Move before aString when it is the text that ends here."

	| size start |
	size := aString size.
	start := cursor - size.
	start >= limitBackward ifFalse: [ ^ false ].
	1 to: size do: [ :index | (current at: start + index) == (aString at: index) ifFalse: [ ^ false ] ].
	cursor := start.
	^ true
]

{ #category : 'reading backward' }
SnowballStemmer >> readBackIn: aGrouping [

	(cursor > limitBackward and: [ aGrouping includes: (current at: cursor) ]) ifFalse: [ ^ false ].
	cursor := cursor - 1.
	^ true
]

{ #category : 'reading backward' }
SnowballStemmer >> readBackNotIn: aGrouping [

	(cursor > limitBackward and: [ (aGrouping includes: (current at: cursor)) not ]) ifFalse: [ ^ false ].
	cursor := cursor - 1.
	^ true
]

{ #category : 'reading' }
SnowballStemmer >> readIn: aGrouping [
	"Move past the next character when it is in aGrouping."

	(cursor < limit and: [ aGrouping includes: (current at: cursor + 1) ]) ifFalse: [ ^ false ].
	cursor := cursor + 1.
	^ true
]

{ #category : 'reading' }
SnowballStemmer >> readNotIn: aGrouping [

	(cursor < limit and: [ (aGrouping includes: (current at: cursor + 1)) not ]) ifFalse: [ ^ false ].
	cursor := cursor + 1.
	^ true
]

{ #category : 'private' }
SnowballStemmer >> replaceFrom: start to: stop with: aString [

	| growth |
	growth := aString size - (stop - start).
	(aString isWideString and: [ current isWideString not ]) ifTrue: [ current := current asWideString ].
	current := current copyReplaceFrom: start + 1 to: stop with: aString.
	limit := limit + growth.
	cursor >= stop
		ifTrue: [ cursor := cursor + growth ]
		ifFalse: [ cursor > start ifTrue: [ cursor := start ] ]
]

{ #category : 'changing' }
SnowballStemmer >> replaceSlice: aString [

	self replaceFrom: sliceStart to: sliceEnd with: aString.
	sliceEnd := sliceStart + aString size
]

{ #category : 'accessing' }
SnowballStemmer >> signature [
	"Answer a string that is the same for two algorithms that always do the same."

	^ String streamContents: [ :stream | stream << self class languageName << ' ' << self class snowballVersion ]
]

{ #category : 'changing' }
SnowballStemmer >> slice [

	^ current copyFrom: sliceStart + 1 to: sliceEnd
]

{ #category : 'stemming' }
SnowballStemmer >> stem [
	"I am the algorithm. Work on the current word, and answer whether the program of Snowball succeeds."

	^ self subclassResponsibility
]

{ #category : 'stemming' }
SnowballStemmer >> stem: aString [
	"Answer the stem of aString. It can be empty."

	^ self copy stemWord: aString
]

{ #category : 'private' }
SnowballStemmer >> stemWord: aString [

	current := aString.
	cursor := 0.
	limit := aString size.
	limitBackward := 0.
	sliceStart := 0.
	sliceEnd := 0.
	self stem.
	^ current
]

{ #category : 'private' }
SnowballStemmer >> take: anAssociation orLastOf: pending [
	"Each association has a node of an among and the cursor after its string. Those of pending are longer than the first one, but their condition must hold."

	| start |
	start := cursor.
	pending reverseDo: [ :each |
			cursor := each value.
			(self perform: each key condition) ifTrue: [
					cursor := each value.
					^ each key result ] ].
	cursor := start.
	anAssociation ifNil: [ ^ 0 ].
	cursor := anAssociation value.
	^ anAssociation key result
]
