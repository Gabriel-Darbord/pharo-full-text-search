"
I add the scores of several scorers. My subclasses say which documents count.

When I am the whole question, `scoresIn:for:` leaves out a document as soon as it cannot be one of the best. For this I add what is known of its score to the bounds of what is not known yet. I always add in the order of the question, so the sum is as large as that of the scores, also after rounding.

children: the scorers, in the order of the question.
found: for each of them, the scores in the range that is read now, or nil when they are not known yet.
highest: for each of them, its bound in this range, or nil when it has nothing there.
sums: the array that `scoresIn:of:` answers each time.
"
Class {
	#name : 'TextSumScorer',
	#superclass : 'TextScorer',
	#instVars : [
		'children',
		'found',
		'highest',
		'sums'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'accessing' }
TextSumScorer >> allScoreCount [

	^ children inject: 0 into: [ :sum :each | sum + each allScoreCount ]
]

{ #category : 'private' }
TextSumScorer >> dropFrom: candidates in: aRange for: aTextBestDocuments [
	"Take away the documents that cannot be one of the best."

	| start |
	start := ranges startOf: aRange.
	1 to: candidates size do: [ :place |
			((candidates at: place) isNil or: [ aTextBestDocuments canTake: (self sumAt: place) at: start + place ]) ifFalse: [
				candidates at: place put: nil ] ]
]

{ #category : 'testing' }
TextSumScorer >> isExhaustive [

	^ children allSatisfy: [ :each | each isExhaustive ]
]

{ #category : 'private' }
TextSumScorer >> read: aRange from: anIndex of: candidates [
	"Ask one of the scorers for its scores. One that has nothing in this range is not asked."

	(highest at: anIndex) ifNil: [ ^ self ].
	found at: anIndex put: ((children at: anIndex) scoresIn: aRange of: candidates)
]

{ #category : 'enumerating' }
TextSumScorer >> readersDo: aBlock [

	children do: [ :each | each readersDo: aBlock ]
]

{ #category : 'accessing' }
TextSumScorer >> scoreCount [

	^ children inject: 0 into: [ :sum :each | sum + each scoreCount ]
]

{ #category : 'initialization' }
TextSumScorer >> setChildren: aCollection ranges: aTextRanges [

	children := aCollection asArray.
	ranges := aTextRanges.
	found := Array new: children size.
	highest := Array new: children size.
	sums := Array new: ranges size
]

{ #category : 'private' }
TextSumScorer >> start: aRange [
	"Nothing is known yet about the scores of this range."

	1 to: children size do: [ :index |
			found at: index put: nil.
			highest at: index put: ((children at: index) bounds at: aRange) ]
]

{ #category : 'private' }
TextSumScorer >> sumAt: aPlace [
	"Answer the score of a document. For the scorers that were not asked yet, take their bound."

	| sum |
	sum := 0.0.
	1 to: children size do: [ :index |
			| scores |
			scores := found at: index.
			(scores ifNil: [ highest at: index ] ifNotNil: [ scores at: aPlace ]) ifNotNil: [ :score | sum := sum + score ] ].
	^ sum
]
