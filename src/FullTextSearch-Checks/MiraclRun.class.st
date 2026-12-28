"
I answer the questions of MIRACL in one language, with one way to cut a text. I write the best 100 passages of each question to `checks/results`, for `checks/miracl.py`.

```smalltalk no example
(MiraclRun language: 'th' way: 'words') run.
(MiraclRun language: 'th' way: 'pairs') run
```

The ways are:

- `characters`: the rules of Unicode without a dictionary, so each character is a word;
- `words`: the words of the dictionary;
- `pairs`: pairs of neighbours, see `TextPairBreaker`;
- `phrases`: the index has characters. The dictionary cuts only the question, and each of its words is a phrase.

The scores do not depend on how a text is cut, so I answer the questions with two rankings: the one of a new index, and the one that Anserini uses for these languages. The file `miracl.txt` gets a line with the times.

collection: the passages and the questions.
language: the ISO 639 code.
way: one of the four names.
index: the index of the passages, which are in it by their numbers.
"
Class {
	#name : 'MiraclRun',
	#superclass : 'Object',
	#instVars : [
		'collection',
		'language',
		'way',
		'index'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
MiraclRun class >> language: aString way: anotherString [

	^ self new setLanguage: aString way: anotherString
]

{ #category : 'accessing' }
MiraclRun >> analyzer [
	"Answer the analyzer of the language, which cuts in my way."

	^ (TextUnspacedLanguage named: language) asAnalyzer
		  breaker: self breaker;
		  questionBreaker: self questionBreaker;
		  yourself
]

{ #category : 'running' }
MiraclRun >> answer: questions with: aRanking [
	"Write the best passages of each question. Answer how long the search took."

	| hits time |
	index ranking: aRanking.
	time := [ hits := questions collect: [ :each | index bestHits: 100 for: (TextQuery wordsIn: each value) ] ] timeToRun.
	(FullTextSearchChecks results / ('{1}-pharo-{2}-{3}-{4}.run' format: {
					  language.
					  way.
					  aRanking k1.
					  aRanking b }))
		ensureDelete;
		writeStreamDo: [ :stream | questions with: hits do: [ :question :some | self write: some of: question key on: stream ] ].
	^ time
]

{ #category : 'accessing' }
MiraclRun >> breaker [

	^ way caseOf: {
			  ([ 'characters' ] -> [ TextWordBreaker new ]).
			  ([ 'phrases' ] -> [ TextWordBreaker new ]).
			  ([ 'pairs' ] -> [ TextPairBreaker new ]).
			  ([ 'words' ] -> [ TextDictionaryBreaker language: language ]) }
]

{ #category : 'running' }
MiraclRun >> indexPassages [

	| waiting |
	index := TextIndex keyOf: [ :each | each key ] objectOf: [ :key | key ].
	index field: #text of: [ :each | each value ] analyzer: self analyzer.
	index timeLimit: nil.
	waiting := OrderedCollection new.
	collection passagesDo: [ :number :text |
			waiting add: number -> text.
			waiting size = 500 ifTrue: [
					index addAll: waiting.
					waiting := OrderedCollection new ] ].
	index
		addAll: waiting;
		compact
]

{ #category : 'accessing' }
MiraclRun >> questionBreaker [

	^ way = 'phrases'
		  ifTrue: [ TextDictionaryBreaker language: language ]
		  ifFalse: [ self breaker ]
]

{ #category : 'accessing' }
MiraclRun >> rankings [
	"Answer the ranking of a new index, and that of Anserini."

	^ {
		  TextBM25 new.
		  (TextBM25 k1: 0.9 b: 0.4) }
]

{ #category : 'private' }
MiraclRun >> report: times [

	(FullTextSearchChecks results / 'miracl.txt')
		ensureCreateFile;
		writeStreamDo: [ :stream |
				stream setToEnd.
				stream << ('{1} {2}: {3} passages in {4}, the questions in {5} and {6}' format: {
								 language.
								 way.
								 index size } , times).
				stream lf ]
]

{ #category : 'running' }
MiraclRun >> run [

	| questions times |
	questions := collection questions.
	times := { [ self indexPassages ] timeToRun } , (self rankings collect: [ :each | self answer: questions with: each ]).
	self report: times
]

{ #category : 'initialization' }
MiraclRun >> setLanguage: aString way: anotherString [

	language := aString.
	way := anotherString.
	collection := MiraclCollection language: aString
]

{ #category : 'private' }
MiraclRun >> write: hits of: aString on: aStream [

	hits do: [ :hit |
			aStream
				nextPutAll: aString;
				tab;
				nextPutAll: hit object;
				tab;
				print: hit score;
				lf ]
]
