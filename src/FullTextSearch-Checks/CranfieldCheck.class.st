"
I answer the questions of the Cranfield collection. `checks/scores.py` compares the scores with those of bm25s, and `checks/cranfield.py` compares how good the answers are with those of Tantivy.
"
Class {
	#name : 'CranfieldCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
CranfieldCheck >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'tests' }
CranfieldCheck >> testCranfield [

	| collection files |
	collection := CranfieldCollection in: (FullTextSearchChecks download: 'cranfield').
	self assert: collection texts size equals: 1400.
	self assert: collection questions size equals: 225.
	files := {
		         (TextScoresFile named: 'cranfield' texts: collection texts analyzer: (TextAnalyzer language: 'english')).
		         (TextDiskScoresFile named: 'cranfield-disk' texts: collection texts analyzer: (TextAnalyzer language: 'english')) }.
	files do: [ :each | each answer: collection questions ].
	self assertEmpty: (files first differencesWith: files second)
]
