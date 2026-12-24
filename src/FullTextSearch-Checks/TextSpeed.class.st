"
I measure how long an index takes to read many texts and to answer questions, and how much memory it needs. I write the texts and the questions to `checks/results`, and `checks/speed.py` does the same with Tantivy.

```smalltalk
TextSpeed imageMethods report.
TextSpeed randomTexts report
```

The numbers depend on the machine, so no check reads them.
"
Class {
	#name : 'TextSpeed',
	#superclass : 'Object',
	#instVars : [
		'name',
		'texts',
		'questions',
		'analyzer'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextSpeed class >> imageMethods [
	"The source of every method in the image. A question has two words of a method. They have letters only, so that no program reads a sign as an operator."

	| sources random |
	sources := OrderedCollection new.
	ProtoObject withAllSubclassesDo: [ :class | class methodsDo: [ :each | sources add: each sourceCode ] ].
	sources := sources asArray.
	random := Random seed: 1.
	^ self
		  named: 'methods'
		  texts: sources
		  questions: ((1 to: 1000) collect: [ :each |
					   | strings |
					   strings := (TextAnalyzer plain stringsIn: (sources atRandom: random)) select: [ :word |
						              word allSatisfy: [ :letter | letter between: $a and: $z ] ].
					   strings := strings copyWith: 'self'.
					   ' ' join: {
							   (strings atRandom: random).
							   (strings atRandom: random) } ])
		  analyzer: TextAnalyzer code
]

{ #category : 'instance creation' }
TextSpeed class >> named: aString texts: aCollection questions: anotherCollection analyzer: anAnalyzer [

	^ self new
		  setName: aString
		  texts: aCollection
		  questions: anotherCollection
		  analyzer: anAnalyzer
]

{ #category : 'instance creation' }
TextSpeed class >> randomTexts [
	"100,000 texts of 0 to 200 words."

	| words |
	words := TextRandomWords seed: 1 size: 50000.
	^ self
		  named: 'random'
		  texts: ((1 to: 100000) collect: [ :each | words textOfAtMost: 200 ])
		  questions: ((1 to: 1000) collect: [ :each | words text: 2 ])
		  analyzer: TextAnalyzer plain
]

{ #category : 'measuring' }
TextSpeed >> report [
	"Answer a line for each measure. The memory of the index is what it needs besides the texts."

	| before index file |
	self writeTexts.
	before := self usedMemory.
	index := TextIndex new
		         field: #text of: [ :number | texts at: number ] analyzer: analyzer;
		         yourself.
	file := FullTextSearchChecks results / (name , '.index').
	^ String streamContents: [ :stream |
			  stream << ('{1}: {2} texts of {3} characters' format: {
					   name.
					   texts size.
					   (texts sum: [ :each | each size ]) }).
			  self time: [ index addAll: (1 to: texts size) ] as: 'build' on: stream.
			  self time: [ index compact ] as: 'compact' on: stream.
			  stream cr << 'memory: ' << (self usedMemory - before) printString << ' bytes'.
			  self time: [ index saveTo: file ] as: 'save' on: stream.
			  stream cr << 'file: ' << file size printString << ' bytes'.
			  self time: [ index openFrom: file ] as: 'open' on: stream.
			  self
				  timeQuestions: '{1}'
				  in: index
				  as: 'question'
				  on: stream.
			  self
				  timeQuestions: '"{1}"'
				  in: index
				  as: 'phrase'
				  on: stream.
			  self
				  timeQuestions: '{2}*'
				  in: index
				  as: 'start of a word'
				  on: stream.
			  self
				  timeQuestions: '{3}~'
				  in: index
				  as: 'word that is nearly right'
				  on: stream ]
]

{ #category : 'initialization' }
TextSpeed >> setName: aString texts: aCollection questions: anotherCollection analyzer: anAnalyzer [

	name := aString.
	texts := aCollection.
	questions := anotherCollection.
	analyzer := anAnalyzer
]

{ #category : 'private' }
TextSpeed >> time: aBlock as: aString on: aStream [

	aStream cr << aString << ': ' << aBlock timeToRun asMilliSeconds printString << ' ms'
]

{ #category : 'private' }
TextSpeed >> timeQuestions: aString in: anIndex as: anotherString on: aStream [
	"In aString, {1} is a question, {2} the first letters of its first word, and {3} that word."

	| questionStrings time |
	questionStrings := questions collect: [ :each |
			                   | word |
			                   word := each copyUpTo: Character space.
			                   aString format: {
					                   each.
					                   (word first: (3 min: word size)).
					                   word } ].
	time := [ questionStrings do: [ :each | anIndex search: each limit: 10 ] ] timeToRun asMilliSeconds.
	aStream cr << anotherString << ': ' << (time / questions size printShowingDecimalPlaces: 3) << ' ms'
]

{ #category : 'private' }
TextSpeed >> usedMemory [

	3 timesRepeat: [ Smalltalk garbageCollect ].
	^ Smalltalk vm oldSpace - Smalltalk vm freeOldSpaceSize
]

{ #category : 'private' }
TextSpeed >> writeTexts [

	| file |
	file := FullTextSearchChecks results / (name , '-raw.jsonl').
	file ensureDelete.
	file writeStreamDo: [ :stream |
			{
				texts.
				questions } do: [ :each |
					STONJSON put: each asArray onStream: stream.
					stream lf ] ]
]
