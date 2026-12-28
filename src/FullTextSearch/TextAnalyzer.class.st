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
- `language:`: the same, without the words that say little, and with the stems of a language. Languages without spaces, such as Thai, have no stems: a `TextUnspacedLanguage` says how they are cut;
- `code`: names are cut into their parts, then as `plain`;
- `code:`: names are cut into their parts, then the stems of a language.

The chain is yours to change, before the first text is indexed: `addStep:`, `addStep:before:`, `removeSteps:` and `breaker:`.

breaker: cuts a text into words; it understands `wordsIn:do:`.
questionBreaker: cuts a question in a script without spaces; it understands `partsIn:do:`. When it is nil, only the spaces of a question cut it.
steps: the steps, in order.
maximumWordSize: only the first characters of a longer word are looked at.
knownWords: a `TextKnownWords` with what the steps made of the words that I have seen. Several processes can share it, and me.
"
Class {
	#name : 'TextAnalyzer',
	#superclass : 'Object',
	#instVars : [
		'breaker',
		'steps',
		'maximumWordSize',
		'knownWords',
		'questionBreaker'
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

	(TextUnspacedLanguage named: aString) ifNotNil: [ :language | ^ language asAnalyzer ].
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
TextAnalyzer >> analysesIn: aString do: aBlock [
	"Evaluate aBlock with the start and the stop of each word of the text, its position, and what the steps made of it. A long word stops early."

	| position |
	position := 1.
	breaker wordsIn: aString do: [ :start :end |
			| stop analysis |
			stop := self stopOf: start to: end.
			analysis := self analysisIn: aString from: start to: stop.
			aBlock
				value: start
				value: stop
				value: position
				value: analysis value.
			position := position + analysis key ]
]

{ #category : 'private' }
TextAnalyzer >> analysisIn: aString from: start to: stop [
	"Two processes can analyze the same word at the same time, with the same result."

	| known raw |
	known := self knownWords.
	^ (known in: aString from: start to: stop) ifNil: [
			  raw := aString copyFrom: start to: stop.
			  known at: raw put: (self analyze: raw with: steps) ]
]

{ #category : 'private' }
TextAnalyzer >> analyze: aString with: aCollection [
	"Answer an association: how many positions the word takes in the text, and its words with positions from 0. A word that is left out keeps its position. A word that becomes several takes one for each. Most words stay one word, which needs no new positions."

	| words count |
	words := { (TextWord
		          string: aString
		          start: 1
		          stop: aString size
		          position: 0) }.
	count := 1.
	aCollection do: [ :step |
			(words size = 1 and: [ words first position = 0 ])
				ifTrue: [
						words := step wordsFrom: words first.
						words ifNotEmpty: [ count := count + words last position ] ]
				ifFalse: [
						| moved |
						moved := self analyzeAll: words with: step.
						count := count + moved key.
						words := moved value ] ].
	^ count -> (words collect: [ :each | each withString: (self compact: each string) ])
]

{ #category : 'private' }
TextAnalyzer >> analyzeAll: words with: aStep [
	"Answer an association: how many more positions the words take after aStep, and the new words."

	| shift moved |
	shift := 0.
	moved := Array new: words size streamContents: [ :stream |
			         words do: [ :word |
					         | parts |
					         parts := aStep wordsFrom: (word atPosition: 0).
					         parts do: [ :part | stream nextPut: (part atPosition: word position + shift + part position) ].
					         parts ifNotEmpty: [ shift := shift + parts last position ] ] ].
	^ shift -> moved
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

	knownWords := TextKnownWords new
]

{ #category : 'initialization' }
TextAnalyzer >> initialize [

	super initialize.
	breaker := TextWordBreaker new.
	steps := OrderedCollection new.
	maximumWordSize := 200.
	self forgetWords
]

{ #category : 'private' }
TextAnalyzer >> knownWords [
	"An analyzer that was made by an older version of me has none."

	^ knownWords ifNil: [ knownWords := TextKnownWords new ]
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

{ #category : 'private' }
TextAnalyzer >> partsIn: aString [
	"Answer the words for the start of a word, such as font*. What is left out has no place here, so the positions follow each other."

	^ Array streamContents: [ :stream |
			  breaker
				  wordsIn: aString
				  do: [ :start :stop | stream nextPutAll: (self partsOfWord: (aString copyFrom: start to: (self stopOf: start to: stop))) ] ]
]

{ #category : 'private' }
TextAnalyzer >> partsOfWord: aString [
	"Answer what the steps make of the start of one word. The steps that need a whole word do nothing."

	^ (self analyze: aString with: (steps reject: [ :each | each isForWholeWords ])) value collect: [ :each | each string ]
]

{ #category : 'accessing' }
TextAnalyzer >> questionBreaker [
	"Answer nil when only the spaces cut a question into words."

	^ questionBreaker
]

{ #category : 'accessing' }
TextAnalyzer >> questionBreaker: anObject [
	"anObject cuts the words of a question that has no spaces between them. It understands partsIn:do:, as TextWordBreaker and TextDictionaryBreaker do. In most cases it is the breaker of the texts too."

	questionBreaker := anObject
]

{ #category : 'analyzing' }
TextAnalyzer >> questionPartsIn: aString [
	"Answer the parts of a question without spaces that are searched each for itself, in an array."

	questionBreaker ifNil: [ ^ { aString } ].
	^ Array streamContents: [ :stream |
		  questionBreaker partsIn: aString do: [ :start :stop | stream nextPut: (aString copyFrom: start to: stop) ] ]
]

{ #category : 'analyzing' }
TextAnalyzer >> rawWordsIn: aString do: aBlock [
	"Evaluate aBlock with the start of each word of the text, the word, its position, and what the steps made of it."

	| string |
	string := aString asString.
	self analysesIn: string do: [ :start :stop :position :words |
			aBlock
				value: start
				value: (string copyFrom: start to: stop)
				value: position
				value: words ]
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

{ #category : 'private' }
TextAnalyzer >> stopOf: start to: stop [

	^ stop min: start + maximumWordSize - 1
]

{ #category : 'analyzing' }
TextAnalyzer >> stringsIn: aString [

	^ Array streamContents: [ :stream | self wordsIn: aString do: [ :string :position | stream nextPut: string ] ]
]

{ #category : 'analyzing' }
TextAnalyzer >> wordsIn: aString [
	"Answer an array of TextWord."

	^ Array streamContents: [ :stream |
			  self analysesIn: aString asString do: [ :start :stop :position :words |
				  words do: [ :each | stream nextPut: (each movedBy: start - 1 position: position + each position) ] ] ]
]

{ #category : 'analyzing' }
TextAnalyzer >> wordsIn: aString do: aBlock [
	"Evaluate aBlock with the string and the position of each word."

	self analysesIn: aString asString do: [ :start :stop :position :words |
		1 to: words size do: [ :index |
			| word |
			word := words at: index.
			aBlock value: word string value: position + word position ] ]
]
