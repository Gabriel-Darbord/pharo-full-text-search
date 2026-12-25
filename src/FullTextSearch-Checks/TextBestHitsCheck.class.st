"
I compare the best hits of 10,000 random questions with those of a search in all the documents. The indexes change between the questions.
"
Class {
	#name : 'TextBestHitsCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
TextBestHitsCheck >> defaultTimeLimit [

	^ 2 hours
]

{ #category : 'accessing' }
TextBestHitsCheck >> show: counts [
	"Say how often each thing happened, on the Transcript and in a file."

	| lines file |
	lines := String streamContents: [ :stream |
			         counts asSet asArray sort do: [ :each |
					         stream
						         << each;
						         << ': ';
						         print: (counts occurrencesOf: each);
						         lf ] ].
	file := FullTextSearchChecks results / 'best-hits.txt'.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << lines ].
	Transcript
		cr;
		show: lines
]

{ #category : 'tests' }
TextBestHitsCheck >> testLowBounds [
	"With bounds that are too low, each index must have wrong answers. If not, the other test says nothing."

	1 to: 5 do: [ :seed |
			self denyEmpty: ((TextRandomBestHits seed: seed size: 2000)
					 searchClass: TextLowBoundSearch;
					 mistakesIn: 100) ]
]

{ #category : 'tests' }
TextBestHitsCheck >> testQuestions [
	"100 questions for each of 80 small indexes, and 200 for each of 10 larger ones."

	| counts |
	counts := Bag new.
	1 to: 90 do: [ :seed |
			| check |
			check := TextRandomBestHits seed: seed size: (seed <= 80
					          ifTrue: [ seed * 20 ]
					          ifFalse: [ 8000 ]).
			self assertEmpty: (check mistakesIn: (seed <= 80
						  ifTrue: [ 100 ]
						  ifFalse: [ 200 ])).
			counts addAll: check counts ].
	self show: counts.
	self assert: (counts occurrencesOf: #ranges) + (counts occurrencesOf: #found) + (counts occurrencesOf: #all) equals: 10000.
	#( #ranges #found #all #wentOver #tied #kept #reopened ) do: [ :each | self assert: (counts includes: each) ]
]
