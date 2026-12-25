"
I test how a `TextUnionScorer` chooses the scorers that are too low, which it does for each range. The answers of a whole search are in `TextBestHitsTest`.
"
Class {
	#name : 'TextUnionScorerTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextUnionScorerTest >> lowOf: scores for: best [
	"Take the lowest bound that is left, one after the other, until the sum is enough. The sum is in the order of the question."

	| left low |
	left := (1 to: scores size) asOrderedCollection.
	low := #(  ).
	[ left isNotEmpty ] whileTrue: [
			| lowest more |
			lowest := left detectMin: [ :index | scores at: index ].
			left remove: lowest.
			more := (low copyWith: lowest) sort.
			(best canTake: (more inject: 0.0 into: [ :sum :index | sum + (scores at: index) ]) at: 1) ifTrue: [ ^ low ].
			low := more ].
	^ low
]

{ #category : 'accessing' }
TextUnionScorerTest >> scorerOf: scores [
	"Each score is the bound of a scorer, for the document 1."

	| ranges |
	ranges := TextRanges to: 64 alive: (ByteArray new: 64 withAll: 1).
	^ TextUnionScorer
		  children:
		  (scores collect: [ :each | TextFoundScorer matches: (TextMatches documents: #( 1 ) scores: { each }) ranges: ranges ])
		  ranges: ranges
]

{ #category : 'tests' }
TextUnionScorerTest >> testLowScorers [
	"Many of the bounds are equal, and some sums are equal to the score to beat."

	| random |
	random := Random seed: 1.
	300 timesRepeat: [
			| scores best scorer |
			scores := (1 to: (random nextInteger: 12)) collect: [ :each | (random nextInteger: 8) / 10.0 ].
			best := (TextBestDocuments new: 1)
				        add: (random nextInteger: 2) score: (random nextInteger: 40) / 10.0;
				        yourself.
			scorer := self scorerOf: scores.
			scorer start: 1.
			self assert: (scorer lowScorersFor: best after: 0) equals: (self lowOf: scores for: best) ]
]

{ #category : 'tests' }
TextUnionScorerTest >> testLowScorersOfManyWords [
	"A question can have 200 words. The scorer is asked for each range, so it must not try all the numbers of words."

	| best scorer |
	best := (TextCountedBestDocuments new: 1)
		        add: 1 score: 50.0;
		        yourself.
	scorer := self scorerOf: (1 to: 200) asArray / 10.0.
	scorer start: 1.
	self assert: (scorer lowScorersFor: best after: 0) equals: (1 to: 31) asArray.
	self assert: best questionCount <= 10
]

{ #category : 'tests' }
TextUnionScorerTest >> testNothingIsLowAtFirst [
	"Before there are enough hits, each document can be one of them."

	| scorer |
	scorer := self scorerOf: #( 0.1 0.2 ).
	scorer start: 1.
	self assertEmpty: (scorer lowScorersFor: (TextBestDocuments new: 1) after: 0)
]
