"
I compute the scores for one word of a question, which can be in several fields, or be the start of several words. What my readers have for a document is added, and then comes the formula of the ranking.

readers: a `TextWordReader` for each word and field, in the order in which `TextSearch` reads them.
rarity: what the ranking says about the number of documents that have the word.
size: this number.
scores: the array that `scoresIn:of:` answers each time.
scoreCount: how many scores I computed.
"
Class {
	#name : 'TextWordScorer',
	#superclass : 'TextScorer',
	#instVars : [
		'readers',
		'ranking',
		'rarity',
		'size',
		'scores',
		'scoreCount'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextWordScorer class >> readers: aCollection ranking: aRanking rarity: aNumber size: anInteger ranges: aTextRanges [

	^ self new
		  setReaders: aCollection
		  ranking: aRanking
		  rarity: aNumber
		  size: anInteger
		  ranges: aTextRanges
]

{ #category : 'accessing' }
TextWordScorer >> allScoreCount [

	^ size
]

{ #category : 'private' }
TextWordScorer >> computeBounds [

	| sums |
	sums := Array new: ranges count.
	readers do: [ :each | each addBoundsTo: sums in: ranges ].
	self scoreAll: sums.
	^ sums
]

{ #category : 'testing' }
TextWordScorer >> isExhaustive [

	^ false
]

{ #category : 'enumerating' }
TextWordScorer >> readersDo: aBlock [

	readers do: aBlock
]

{ #category : 'private' }
TextWordScorer >> scoreAll: sums [
	"Answer how many there are."

	| count |
	count := 0.
	1 to: sums size do: [ :index |
			(sums at: index) ifNotNil: [ :sum |
					count := count + 1.
					sums at: index put: (ranking scoreOf: sum rarity: rarity) ] ].
	^ count
]

{ #category : 'accessing' }
TextWordScorer >> scoreCount [

	^ scoreCount
]

{ #category : 'scoring' }
TextWordScorer >> scoresIn: aRange of: candidates [

	scores atAllPut: nil.
	readers do: [ :each |
			each
				add: aRange
				in: ranges
				to: scores
				of: candidates ].
	scoreCount := scoreCount + (self scoreAll: scores).
	^ scores
]

{ #category : 'initialization' }
TextWordScorer >> setReaders: aCollection ranking: aRanking rarity: aNumber size: anInteger ranges: aTextRanges [

	readers := aCollection.
	ranking := aRanking.
	rarity := aNumber.
	size := anInteger.
	ranges := aTextRanges.
	scores := Array new: ranges size.
	scoreCount := 0
]

{ #category : 'accessing' }
TextWordScorer >> size [

	^ size
]
