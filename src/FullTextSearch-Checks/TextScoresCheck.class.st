"
I answer the questions whose scores `checks/scores.py` compares with those of bm25s, a program in Python.
"
Class {
	#name : 'TextScoresCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
TextScoresCheck >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'accessing' }
TextScoresCheck >> questionFrom: words [
	"Answer from 1 to 4 words. Half of them are rare."

	^ ' ' join: ((1 to: (words random nextInteger: 4)) collect: [ :each |
				   (words random nextInteger: 2) = 1
					   ifTrue: [ words word ]
					   ifFalse: [ words words atRandom: words random ] ])
]

{ #category : 'tests' }
TextScoresCheck >> testRandomTexts [
	"50,000 texts and 5,000 questions."

	| words file |
	words := TextRandomWords seed: 67 size: 30000.
	file := TextScoresFile
		        named: 'random'
		        texts: ((1 to: 50000) collect: [ :each | words textOfAtMost: 60 ])
		        analyzer: TextAnalyzer plain.
	self assert: file index size equals: 50000.
	file answer: ((1 to: 5000) collect: [ :each | self questionFrom: words ])
]
