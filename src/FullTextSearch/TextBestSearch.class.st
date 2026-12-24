"
I find the best hits of a question, and I leave out the documents that cannot be one of them. The hits and their scores are those of a search in all the documents, to the last bit.

An index makes one of me for `bestHits:for:`. The documents are cut into `TextRanges`, and a `TextScorer` says for each range the highest score that can be there. I read the ranges with the highest bounds first. When I have as many hits as are wanted, a range whose bound is under the last of them is left out. When the bound is equal to it, the range is left out if all its documents come after this hit.

I signal a `TextSearchTimeout` when the time of the search is over. I never answer a list that is not complete.

query: the `TextQuery`.
search: a `TextSearch`.
best: a `TextBestDocuments`.
path: how I searched. #ranges when I could leave out documents, #found when each part of the question needed a search in full, and #all when the whole question did.
scorer: the `TextScorer` of the question, or nil for the path #all.
rangeCount, readRangeCount: how many ranges have something for the question, and how many of them were read.
"
Class {
	#name : 'TextBestSearch',
	#superclass : 'Object',
	#instVars : [
		'query',
		'search',
		'best',
		'path',
		'scorer',
		'rangeCount',
		'readRangeCount'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextBestSearch class >> best: anInteger for: aQuery in: aSearch [
	"Answer a search that is done."

	^ (self new: anInteger for: aQuery in: aSearch)
		  find;
		  yourself
]

{ #category : 'instance creation' }
TextBestSearch class >> new: anInteger for: aQuery in: aSearch [
	"Answer a search that waits for find. findInRanges and findInAll are for a check that compares the two."

	^ self new setQuery: aQuery search: aSearch size: anInteger
]

{ #category : 'private' }
TextBestSearch >> add: scores after: aDocument [

	1 to: scores size do: [ :place | (scores at: place) ifNotNil: [ :score | best add: aDocument + place score: score ] ]
]

{ #category : 'private' }
TextBestSearch >> bestFirst: bounds do: aBlock [
	"Evaluate aBlock with each range that has a bound, those with the higher ones first. It is not an exact order, which would take a sort and win nothing."

	| highest groups |
	highest := 0.0.
	bounds do: [ :each | each ifNotNil: [ highest := highest max: each ] ].
	groups := (1 to: 256) collect: [ :each | OrderedCollection new ].
	bounds doWithIndex: [ :bound :range |
			bound ifNotNil: [
					| group |
					group := highest = 0.0
						         ifTrue: [ 1 ]
						         ifFalse: [ 256 - (bound / highest * 255) truncated ].
					(groups at: group) add: range.
					rangeCount := rangeCount + 1 ] ].
	groups do: [ :group | group do: aBlock ]
]

{ #category : 'private' }
TextBestSearch >> bounds [
	"The search is right only when none of these is too low."

	^ scorer bounds
]

{ #category : 'accessing' }
TextBestSearch >> documents [

	^ best documents
]

{ #category : 'searching' }
TextBestSearch >> find [
	"Take the way that needs the least time."

	(search canBound and: [ self wantsFew ]) ifFalse: [ ^ self findInAll ].
	scorer := query scorerIn: search.
	(scorer isExhaustive or: [ scorer allScoreCount >= search ranges count ])
		ifTrue: [ self findInRanges ]
		ifFalse: [ self findInAll ]
]

{ #category : 'searching' }
TextBestSearch >> findInAll [

	path := #all.
	scorer := nil.
	best addAll: (query matchesIn: search)
]

{ #category : 'searching' }
TextBestSearch >> findInRanges [

	| bounds ranges |
	scorer ifNil: [ scorer := query scorerIn: search ].
	path := scorer isExhaustive
		        ifTrue: [ #found ]
		        ifFalse: [ #ranges ].
	bounds := self bounds.
	ranges := search ranges.
	self bestFirst: bounds do: [ :range |
			| start |
			start := ranges startOf: range.
			(best canTake: (bounds at: range) at: start + 1) ifTrue: [
					search checkTime.
					readRangeCount := readRangeCount + 1.
					self add: (scorer scoresIn: range for: best) after: start ] ]
]

{ #category : 'accessing' }
TextBestSearch >> path [

	^ path
]

{ #category : 'printing' }
TextBestSearch >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: path;
		nextPutAll: ', read ';
		print: readRangeCount;
		nextPutAll: ' of ';
		print: rangeCount;
		nextPutAll: ' ranges)'
]

{ #category : 'accessing' }
TextBestSearch >> rangeCount [

	^ rangeCount
]

{ #category : 'accessing' }
TextBestSearch >> readRangeCount [

	^ readRangeCount
]

{ #category : 'accessing' }
TextBestSearch >> scorer [

	^ scorer
]

{ #category : 'accessing' }
TextBestSearch >> scores [

	^ best scores
]

{ #category : 'initialization' }
TextBestSearch >> setQuery: aQuery search: aSearch size: anInteger [

	query := aQuery.
	search := aSearch.
	best := TextBestDocuments new: ((anInteger max: 0) min: search documentCount).
	rangeCount := readRangeCount := 0
]

{ #category : 'private' }
TextBestSearch >> wantsFew [
	"When a large part of the documents is wanted, to look for those that can be left out takes more time than it saves."

	^ best limit <= 1000 and: [ best limit * 20 <= search documentCount ]
]
