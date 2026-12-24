"
I give the score 0 to each document that another scorer does not find.

unwanted: the other scorer.
scores: the array that `scoresIn:of:` answers each time.
"
Class {
	#name : 'TextComplementScorer',
	#superclass : 'TextScorer',
	#instVars : [
		'unwanted',
		'scores'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextComplementScorer class >> unwanted: aTextScorer ranges: aTextRanges [

	^ self new setUnwanted: aTextScorer ranges: aTextRanges
]

{ #category : 'accessing' }
TextComplementScorer >> allScoreCount [

	^ unwanted allScoreCount
]

{ #category : 'private' }
TextComplementScorer >> computeBounds [

	^ Array new: ranges count withAll: 0.0
]

{ #category : 'testing' }
TextComplementScorer >> isExhaustive [

	^ unwanted isExhaustive
]

{ #category : 'enumerating' }
TextComplementScorer >> readersDo: aBlock [

	unwanted readersDo: aBlock
]

{ #category : 'accessing' }
TextComplementScorer >> scoreCount [

	^ unwanted scoreCount
]

{ #category : 'scoring' }
TextComplementScorer >> scoresIn: aRange of: candidates [

	| found |
	ranges putAliveOf: aRange in: scores of: candidates.
	(unwanted bounds at: aRange) ifNil: [ ^ scores ].
	found := unwanted scoresIn: aRange of: scores.
	1 to: scores size do: [ :place | (found at: place) ifNotNil: [ scores at: place put: nil ] ].
	^ scores
]

{ #category : 'initialization' }
TextComplementScorer >> setUnwanted: aTextScorer ranges: aTextRanges [

	unwanted := aTextScorer.
	ranges := aTextRanges.
	scores := Array new: ranges size
]

{ #category : 'accessing' }
TextComplementScorer >> size [

	^ ranges last
]
