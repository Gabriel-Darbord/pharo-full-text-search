"
I give the scores of a part of a question that was searched in full, as `TextMatches`. It is what a phrase needs: how many documents have it is a part of its score, and only a search in all of them tells.

matches: the documents with their scores.
starts: for each range, the index of its first document in the matches.
scores: the array that `scoresIn:of:` answers each time.
"
Class {
	#name : 'TextFoundScorer',
	#superclass : 'TextScorer',
	#instVars : [
		'matches',
		'starts',
		'scores'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextFoundScorer class >> matches: aTextMatches ranges: aTextRanges [

	^ self new setMatches: aTextMatches ranges: aTextRanges
]

{ #category : 'accessing' }
TextFoundScorer >> allScoreCount [

	^ matches size
]

{ #category : 'private' }
TextFoundScorer >> computeBounds [
	"Each document is looked at, so these bounds are the highest scores."

	| highest documents values |
	highest := Array new: ranges count.
	starts := Array new: ranges count.
	documents := matches documents.
	values := matches scores.
	1 to: documents size do: [ :index |
			| range score old |
			range := ranges rangeOf: (documents at: index).
			score := values at: index.
			old := highest at: range.
			old ifNil: [ starts at: range put: index ].
			(old isNil or: [ score > old ]) ifTrue: [ highest at: range put: score ] ].
	^ highest
]

{ #category : 'testing' }
TextFoundScorer >> isExhaustive [

	^ true
]

{ #category : 'enumerating' }
TextFoundScorer >> readersDo: aBlock [
	"The postings were read before."

	
]

{ #category : 'accessing' }
TextFoundScorer >> scoreCount [

	^ matches size
]

{ #category : 'scoring' }
TextFoundScorer >> scoresIn: aRange of: candidates [

	| index start documents place |
	self bounds.
	scores atAllPut: nil.
	index := (starts at: aRange) ifNil: [ ^ scores ].
	start := ranges startOf: aRange.
	documents := matches documents.
	[ index <= documents size and: [ (place := (documents at: index) - start) <= scores size ] ] whileTrue: [
			(candidates isNil or: [ (candidates at: place) isNotNil ]) ifTrue: [ scores at: place put: (matches scores at: index) ].
			index := index + 1 ].
	^ scores
]

{ #category : 'initialization' }
TextFoundScorer >> setMatches: aTextMatches ranges: aTextRanges [

	matches := aTextMatches.
	ranges := aTextRanges.
	isVoid := matches isVoid.
	isOptional := matches isOptional.
	scores := Array new: ranges size
]

{ #category : 'accessing' }
TextFoundScorer >> size [

	^ matches size
]
