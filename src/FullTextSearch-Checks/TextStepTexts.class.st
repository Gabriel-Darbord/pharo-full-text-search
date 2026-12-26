"
I change random texts in steps. The number of a step says all that an index has after it, so another process, which knows only the seed, can tell whether an index on disk is right.

```smalltalk
| steps index |
steps := TextStepTexts seed: 1.
index := steps addFieldsTo: TextDiskIndex new.
index openOn: FileSystem memory root / 'steps'.
steps changeNext: index.
index commit.
(steps stepOf: index). ""1""
steps mistakesOf: index. ""#()""
index close.
```

One key is an array with the number of the last step. The others are strings, and there are few, so that many steps change or remove a text.

number: the last step.
texts: a dictionary from a key to an array with the text of each field.
twin: a `TextIndex` with the same changes.
"
Class {
	#name : 'TextStepTexts',
	#superclass : 'Object',
	#instVars : [
		'seed',
		'number',
		'texts',
		'twin'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextStepTexts class >> seed: anInteger [

	^ self new setSeed: anInteger
]

{ #category : 'accessing' }
TextStepTexts >> addFieldsTo: anIndex [

	^ (self questionsFor: 0) addFieldsTo: anIndex from: [ :key | texts at: key ]
]

{ #category : 'private' }
TextStepTexts >> changeIndexes: indexes [

	| questions |
	number > 0 ifTrue: [ self remove: { number } from: indexes ].
	number := number + 1.
	questions := self questionsFor: number.
	(questions random nextInteger: 40) timesRepeat: [
			| key |
			key := 'key ' , (questions random nextInteger: 400) printString.
			((texts includesKey: key) and: [ (questions random nextInteger: 3) = 1 ])
				ifTrue: [ self remove: key from: indexes ]
				ifFalse: [ self put: questions object at: key in: indexes ] ].
	self put: questions object at: { number } in: indexes
]

{ #category : 'changing' }
TextStepTexts >> changeNext: anIndex [
	"Make the changes of the next step in anIndex, which does not commit them."

	self changeIndexes: {
			anIndex.
			twin }
]

{ #category : 'changing' }
TextStepTexts >> goTo: anInteger [
	"Know what an index has after that step. I cannot go back."

	number > anInteger ifTrue: [ self error: 'This step is over' ].
	[ number < anInteger ] whileTrue: [ self changeIndexes: { twin } ]
]

{ #category : 'private' }
TextStepTexts >> keysOf: anIndex [

	^ Array streamContents: [ :stream | anIndex do: [ :each | stream nextPut: each ] ]
]

{ #category : 'comparing' }
TextStepTexts >> mistakesOf: anIndex [
	"Compare anIndex with what I know: the objects, their order, and the answers to 5 questions."

	| mistakes questions |
	mistakes := OrderedCollection new.
	(self keysOf: anIndex) = (self keysOf: twin) ifFalse: [ mistakes add: 'the objects' ].
	anIndex size = twin size ifFalse: [ mistakes add: 'the size' ].
	questions := TextRandomQuestions seed: Random new next hash.
	5 timesRepeat: [
			| query |
			query := questions query.
			((self pairsOf: (anIndex search: query)) = (self pairsOf: (twin search: query)) and: [
				 (self pairsOf: (anIndex bestHits: 5 for: query)) = (self pairsOf: (twin bestHits: 5 for: query)) ]) ifFalse: [
				mistakes add: query printString ] ].
	^ mistakes asArray
]

{ #category : 'accessing' }
TextStepTexts >> number [

	^ number
]

{ #category : 'private' }
TextStepTexts >> pairsOf: anAnswer [

	^ anAnswer collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'private' }
TextStepTexts >> put: anArray at: aKey in: indexes [

	texts at: aKey put: anArray.
	indexes do: [ :each | each add: aKey ]
]

{ #category : 'private' }
TextStepTexts >> questionsFor: anInteger [

	^ TextRandomQuestions seed: seed * 1000000 + anInteger
]

{ #category : 'private' }
TextStepTexts >> remove: aKey from: indexes [

	indexes do: [ :each | each remove: aKey ].
	texts removeKey: aKey
]

{ #category : 'initialization' }
TextStepTexts >> setSeed: anInteger [

	seed := anInteger.
	number := 0.
	texts := Dictionary new.
	twin := self addFieldsTo: TextIndex new
]

{ #category : 'comparing' }
TextStepTexts >> stepOf: anIndex [
	"Answer the number of the last step that anIndex has, or 0."

	^ (self keysOf: anIndex) detect: [ :each | each isString not ] ifFound: [ :key | key first ] ifNone: [ 0 ]
]
