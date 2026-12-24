"
I turn a text into the words of an index. I cut the text with a word breaker, then I send each word through a chain of steps.

```smalltalk
| analyzer |
analyzer := TextAnalyzer language: 'english'.
(analyzer stringsIn: 'The fonts were read.') ""#('font' 'read')""
```

```smalltalk
TextAnalyzer code stringsIn: 'readStreamDo:'. ""#('read' 'stream' 'do')""
```

The chains that are ready:

- `plain`: small letters, no accents;
- `language:`: the same, without the words that say little, and with the stems of a language;
- `code`: names are cut into their parts, then as `plain`;
- `code:`: names are cut into their parts, then the stems of a language.

The chain is yours to change, before the first text is indexed: `addStep:`, `addStep:before:`, `removeSteps:` and `breaker:`.

breaker: cuts a text into words; it understands `wordsIn:do:`.
steps: the steps, in order.
maximumWordSize: only the first characters of a longer word are looked at.
known: what the steps made of the words I have seen, as the same words come again and again. It is forgotten when there is too much of it.
mutex: one process at a time reads or changes `known`, as several processes can share me.
"
Class {
	#name : 'TextAnalyzer',
	#superclass : 'Object',
	#instVars : [
		'breaker',
		'steps',
		'maximumWordSize',
		'known',
		'mutex'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextAnalyzer class >> code [
	"Answer an analyzer for the names in a program."

	^ self plain
		  addStep: TextNameSplittingStep new before: TextCompositionStep;
		  yourself
]

{ #category : 'instance creation' }
TextAnalyzer class >> code: aString [
	"Answer an analyzer for the names in a program that are words of a language. No word is left out: do and at say something in a name."

	^ self withSteps: {
			  TextNameSplittingStep new.
			  TextCompositionStep new.
			  (self lowercaseStepFor: aString).
			  (TextStemStep forLanguage: aString).
			  TextFoldingStep new }
]

{ #category : 'instance creation' }
TextAnalyzer class >> language: aString [
	"Answer an analyzer for a text in one language, by its name in English or by its ISO 639 code. The accents go away after the stems, as the algorithms need them."

	^ self withSteps: {
			  TextCompositionStep new.
			  (self lowercaseStepFor: aString).
			  (TextStopWordStep forLanguage: aString).
			  (TextStemStep forLanguage: aString).
			  TextFoldingStep new }
]

{ #category : 'private' }
TextAnalyzer class >> lowercaseStepFor: aString [

	^ (SnowballStemmer classForLanguage: aString) languageName = 'turkish'
		  ifTrue: [ TextLowercaseStep turkic ]
		  ifFalse: [ TextLowercaseStep new ]
]

{ #category : 'instance creation' }
TextAnalyzer class >> plain [
	"Answer an analyzer for a text in any language."

	^ self withSteps: {
			  TextCompositionStep new.
			  TextLowercaseStep new.
			  TextFoldingStep new }
]

{ #category : 'instance creation' }
TextAnalyzer class >> withSteps: aCollection [

	^ self new setSteps: aCollection
]

{ #category : 'accessing' }
TextAnalyzer >> addStep: aStep [
	"Put aStep at the end of the chain."

	steps add: aStep.
	self forgetWords.
	^ aStep
]

{ #category : 'accessing' }
TextAnalyzer >> addStep: aStep before: aClass [
	"Put aStep before the first step of aClass. When there is none, put it at the end."

	| index |
	index := steps findFirst: [ :each | each class = aClass ].
	index = 0 ifTrue: [ ^ self addStep: aStep ].
	steps add: aStep beforeIndex: index.
	self forgetWords.
	^ aStep
]

{ #category : 'private' }
TextAnalyzer >> analysisOf: aString [
	"Read the dictionary inside of the mutex too: when another process makes it grow during the read, the answer can be that of another word. The steps can take long, so they work outside of it. Two processes can then analyze the same word, with the same result."

	| analysis |
	analysis := mutex critical: [ known at: aString ifAbsent: [ nil ] ].
	analysis ifNotNil: [ ^ analysis ].
	analysis := self analyze: aString with: steps.
	mutex critical: [
			known size < self maximumKnownWords ifFalse: [ self forgetWords ].
			known at: aString put: analysis ].
	^ analysis
]

{ #category : 'private' }
TextAnalyzer >> analyze: aString with: aCollection [
	"Answer an association: how many positions the word takes in the text, and its words with positions from 0. A word that is left out keeps its position. A word that becomes several takes one for each."

	| words count |
	words := { (TextWord
		          string: aString
		          start: 1
		          stop: aString size
		          position: 0) }.
	count := 1.
	aCollection do: [ :step |
			| shift |
			shift := 0.
			words := Array streamContents: [ :stream |
					         words do: [ :word |
							         | parts |
							         parts := step wordsFrom: (word movedBy: 0 position: 0).
							         parts do: [ :part | stream nextPut: (part movedBy: 0 position: word position + shift + part position) ].
							         parts ifNotEmpty: [ shift := shift + parts last position ] ] ].
			count := count + shift ].
	^ count -> (words collect: [ :each | each withString: (self compact: each string) ])
]

{ #category : 'accessing' }
TextAnalyzer >> breaker [

	^ breaker
]

{ #category : 'accessing' }
TextAnalyzer >> breaker: anObject [
	"anObject understands wordsIn:do: and signature, as TextWordBreaker does."

	breaker := anObject
]

{ #category : 'private' }
TextAnalyzer >> compact: aString [
	"A string with small code points takes less memory in a ByteString."

	^ (aString isWideString and: [ aString allSatisfy: [ :each | each asInteger < 256 ] ])
		  ifTrue: [ aString asByteString ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
TextAnalyzer >> forgetWords [

	known := Dictionary new
]

{ #category : 'initialization' }
TextAnalyzer >> initialize [

	super initialize.
	breaker := TextWordBreaker new.
	steps := OrderedCollection new.
	maximumWordSize := 200.
	mutex := Mutex new.
	self forgetWords
]

{ #category : 'private' }
TextAnalyzer >> maximumKnownWords [

	^ 20000
]

{ #category : 'accessing' }
TextAnalyzer >> maximumWordSize [

	^ maximumWordSize
]

{ #category : 'accessing' }
TextAnalyzer >> maximumWordSize: anInteger [

	maximumWordSize := anInteger.
	self forgetWords
]

{ #category : 'analyzing' }
TextAnalyzer >> partsIn: aString [
	"Answer the words for the start of a word, such as font*. The steps that need a whole word do nothing. What is left out has no place here, so the positions follow each other."

	| chain |
	chain := steps reject: [ :each | each isForWholeWords ].
	^ Array streamContents: [ :stream |
			  breaker wordsIn: aString do: [ :start :stop |
				  (self analyze: (self rawWordIn: aString from: start to: stop) with: chain) value do: [ :each | stream nextPut: each string ] ] ]
]

{ #category : 'private' }
TextAnalyzer >> rawWordIn: aString from: start to: stop [

	^ aString copyFrom: start to: (stop min: start + maximumWordSize - 1)
]

{ #category : 'analyzing' }
TextAnalyzer >> rawWordsIn: aString do: aBlock [
	"Evaluate aBlock with the start of each word of the text, the word, its position, and what the steps made of it."

	| string position |
	string := aString asString.
	position := 1.
	breaker wordsIn: string do: [ :start :stop |
			| raw analysis |
			raw := self rawWordIn: string from: start to: stop.
			analysis := self analysisOf: raw.
			aBlock
				value: start
				value: raw
				value: position
				value: analysis value.
			position := position + analysis key ]
]

{ #category : 'accessing' }
TextAnalyzer >> removeSteps: aClass [
	"Take the steps of aClass out of the chain."

	steps := steps reject: [ :each | each class = aClass ].
	self forgetWords
]

{ #category : 'initialization' }
TextAnalyzer >> setSteps: aCollection [

	steps := aCollection asOrderedCollection
]

{ #category : 'accessing' }
TextAnalyzer >> signature [
	"Answer a string that is the same for two analyzers that always answer the same words."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: breaker signature;
				  space;
				  print: maximumWordSize.
			  steps do: [ :each |
					  stream
						  space;
						  nextPutAll: each signature ] ]
]

{ #category : 'accessing' }
TextAnalyzer >> steps [
	"Answer a copy: change the chain with my own messages."

	^ steps copy
]

{ #category : 'analyzing' }
TextAnalyzer >> stringsIn: aString [

	^ Array streamContents: [ :stream | self wordsIn: aString do: [ :string :position | stream nextPut: string ] ]
]

{ #category : 'analyzing' }
TextAnalyzer >> wordsIn: aString [
	"Answer an array of TextWord."

	^ Array streamContents: [ :stream |
			  self rawWordsIn: aString do: [ :start :raw :position :words |
				  words do: [ :each | stream nextPut: (each movedBy: start - 1 position: position + each position) ] ] ]
]

{ #category : 'analyzing' }
TextAnalyzer >> wordsIn: aString do: aBlock [
	"Evaluate aBlock with the string and the position of each word."

	self
		rawWordsIn: aString
		do: [ :start :raw :position :words | words do: [ :each | aBlock value: each string value: position + each position ] ]
]
