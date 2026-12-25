"
I find the best hits of a question, and I leave out the documents that cannot be one of them. The hits and their scores are those of a search in all the documents, to the last bit.

An index makes one of me for `bestHits:for:`. The documents are cut into `TextRanges`, and a `TextScorer` says for each range the highest score that can be there. I read the ranges with the highest bounds first. When I have as many hits as are wanted, a range whose bound is under the last of them is left out. When the bound is equal to it, the range is left out if all its documents come after this hit.

For many questions nearly all the ranges can have one of the best hits. To read them one by one then takes more time than to search in all the documents. So I look at the number of scores before I start, and once more when a small part of the ranges was read, and go over to a search in all the documents when it needs less work. This changes only the time.

I signal a `TextSearchTimeout` when the time of the search is over. I never answer a list that is not complete.

query: the `TextQuery`.
search: a `TextSearch`.
best: a `TextBestDocuments`.
path: how I searched. #ranges when I could leave out documents, #found when each part of the question needed a search in full, and #all when the whole question did.
scorer: the `TextScorer` of the question, or nil for the path #all.
foundScoreCount: how many scores were known before the first range, from the parts of the question that needed a search in full.
rangeCount, readRangeCount: how many ranges have something for the question, and how many of them were read. On the path #all, these are the ranges that I read before I went over.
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
		'readRangeCount',
		'foundScoreCount'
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

{ #category : 'private' }
TextBestSearch >> canSaveWork [
	"The bounds are a number for each range and each reader. To compute them for a few scores wins nothing."

	^ scorer allScoreCount - scorer scoreCount >= (search ranges count * self readerCount)
]

{ #category : 'accessing' }
TextBestSearch >> documents [

	^ best documents
]

{ #category : 'searching' }
TextBestSearch >> find [
	"Take the way that needs the least work, as far as I can tell. The answer is the same."

	(search canBound and: [ self wantsFew ]) ifFalse: [ ^ self findInAll ].
	scorer := query scorerIn: search.
	scorer isExhaustive ifTrue: [ ^ self findInRanges ].
	(self canSaveWork and: [ self findInRangesWhile: [ :bounds | self savesWork: bounds ] ]) ifFalse: [ self findInAll ]
]

{ #category : 'searching' }
TextBestSearch >> findInAll [

	path := #all.
	scorer := nil.
	best := TextBestDocuments new: best limit.
	best addAll: (query matchesIn: search)
]

{ #category : 'searching' }
TextBestSearch >> findInRanges [

	self findInRangesWhile: [ :bounds | true ]
]

{ #category : 'private' }
TextBestSearch >> findInRangesWhile: aBlock [
	"Evaluate aBlock once with the bounds, when a small part of the ranges was read. When it answers false, stop there. Answer whether I have the best hits."

	| bounds ranges trial |
	scorer ifNil: [ scorer := query scorerIn: search ].
	path := scorer isExhaustive
		        ifTrue: [ #found ]
		        ifFalse: [ #ranges ].
	foundScoreCount := scorer scoreCount.
	bounds := self bounds.
	ranges := search ranges.
	trial := self trialCount.
	self bestFirst: bounds do: [ :range |
			| start |
			start := ranges startOf: range.
			(best canTake: (bounds at: range) at: start + 1) ifTrue: [
					search checkTime.
					readRangeCount := readRangeCount + 1.
					self add: (scorer scoresIn: range for: best) after: start.
					(readRangeCount = trial and: [ (aBlock value: bounds) not ]) ifTrue: [ ^ false ] ] ].
	^ true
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

{ #category : 'private' }
TextBestSearch >> readerCount [

	| count |
	count := 0.
	scorer readersDo: [ :each | count := count + 1 ].
	^ count
]

{ #category : 'private' }
TextBestSearch >> savesWork: bounds [
	"Compare the work of the ranges that are left with that of a search in all the documents. The best ranges came first, so the last of the best hits is already a good one, and most ranges that it does not leave out now have to be read. The unit is a score of a search in all the documents. In a range, a score takes about twice as long, and to ask a reader takes a quarter of it. This was measured with an index of the code of an image and with random texts."

	| ranges left scoresOfRange |
	ranges := search ranges.
	left := 0 - readRangeCount.
	bounds doWithIndex: [ :bound :range |
		(bound isNotNil and: [ best canTake: bound at: (ranges startOf: range) + 1 ]) ifTrue: [ left := left + 1 ] ].
	scoresOfRange := scorer scoreCount - foundScoreCount / readRangeCount.
	^ left * (scoresOfRange * 2 + (self readerCount / 4)) <= (scorer allScoreCount - foundScoreCount)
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
TextBestSearch >> trialCount [
	"Answer how many ranges I read before I look at the work that is left. The best hits can each be in another range, so when more hits are wanted, more ranges are needed until the last of them is a good one. But when I go over to all the documents, this work was for nothing, so it is a small part."

	| count |
	count := search ranges count.
	^ (count // 32 max: (best limit // 2 min: count // 8)) max: 16
]

{ #category : 'private' }
TextBestSearch >> wantsFew [
	"When a large part of the documents is wanted, to look for those that can be left out takes more time than it saves."

	^ best limit <= 1000 and: [ best limit * 20 <= search documentCount ]
]
