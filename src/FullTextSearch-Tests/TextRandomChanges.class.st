"
I add, change and remove random texts in an index, save it and open it again, and compare what it answers with an index that is made new. The same seed gives the same changes.

```smalltalk
(TextRandomChanges seed: 1) mistakesIn: 50. ""#()""
```

questions: a `TextRandomQuestions` for the texts and the questions.
texts: a dictionary from a key to an array with the text of each field.
index: the index that all the changes go through.
"
Class {
	#name : 'TextRandomChanges',
	#superclass : 'Object',
	#instVars : [
		'questions',
		'texts',
		'index'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomChanges class >> seed: anInteger [

	^ self new setQuestions: (TextRandomQuestions seed: anInteger)
]

{ #category : 'changing' }
TextRandomChanges >> change [
	"There are few keys, so that most of the additions change a text that is here. One change of 100 saves the index and opens it again."

	| key |
	key := 'key ' , (questions random nextInteger: 60) printString.
	(questions random nextInteger: 100) = 1 ifTrue: [ self reopen ].
	((texts includesKey: key) and: [ (questions random nextInteger: 3) = 1 ])
		ifTrue: [
				index remove: key.
				texts removeKey: key ]
		ifFalse: [
				texts at: key put: questions object.
				index add: key ]
]

{ #category : 'private' }
TextRandomChanges >> freshIndex [
	"Answer an index that has seen each text once."

	^ self newIndex
		  addAll: texts keys;
		  yourself
]

{ #category : 'private' }
TextRandomChanges >> hitsOf: aQuery in: anIndex [
	"The order of equal scores is that of the additions, so it is left out. The scores are the same to the last bit, as they are made of the same numbers in the same order."

	^ (anIndex search: aQuery) collect: [ :each | each object -> each score ] as: Set
]

{ #category : 'accessing' }
TextRandomChanges >> index [

	^ index
]

{ #category : 'comparing' }
TextRandomChanges >> mistakesIn: anInteger [
	"Make anInteger changes. After every tenth, ask a question. Answer the questions that the index does not answer as a new one does."

	| mistakes |
	mistakes := OrderedCollection new.
	1 to: anInteger do: [ :each |
			self change.
			(each isDivisibleBy: 10) ifTrue: [
					| query |
					query := questions query.
					(self hitsOf: query in: index) = (self hitsOf: query in: self freshIndex) ifFalse: [ mistakes add: query ] ] ].
	^ mistakes asArray
]

{ #category : 'private' }
TextRandomChanges >> newIndex [

	^ questions addFieldsTo: TextIndex new from: [ :key | texts at: key ]
]

{ #category : 'changing' }
TextRandomChanges >> reopen [

	| file |
	file := FileSystem memory root / 'changes.index'.
	index saveTo: file.
	index := self newIndex
		         openFrom: file;
		         yourself
]

{ #category : 'initialization' }
TextRandomChanges >> setQuestions: aTextRandomQuestions [

	questions := aTextRandomQuestions.
	texts := Dictionary new.
	index := self newIndex
]
