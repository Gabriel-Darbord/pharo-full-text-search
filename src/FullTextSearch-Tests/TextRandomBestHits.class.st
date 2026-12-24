"
I ask an index that changes all the time for its best hits, and compare them with the first ones of a search in all the documents: the objects, their order, and each score to the last bit. The same seed gives the same questions.

```smalltalk
(TextRandomBestHits seed: 1 size: 300) mistakesIn: 20. ""#()""
```

Between two questions, objects are added, changed and removed. From time to time the weight of a field changes, or the parameters of the ranking, or the index is saved and opened again, or compacted. I also keep some answers of `search:`, and look later whether they are still what they were.

questions: a `TextRandomSkewedQuestions`.
texts: a dictionary from a key, an integer, to an array with the text of each field.
index: the index of the keys.
counts: a bag of what happened. The paths of `TextBestSearch` are in it, and #wentOver when one began with the ranges and then looked at all the documents.
kept: arrays of an answer and what it said when it was new.
highestKey: the last key that was given.
searchClass: `TextBestSearch`, or a class that is wrong on purpose.
"
Class {
	#name : 'TextRandomBestHits',
	#superclass : 'Object',
	#instVars : [
		'questions',
		'texts',
		'index',
		'counts',
		'kept',
		'highestKey',
		'searchClass'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomBestHits class >> seed: anInteger size: aSize [
	"The index has about aSize objects."

	^ self new setQuestions: (TextRandomSkewedQuestions seed: anInteger) size: aSize
]

{ #category : 'changing' }
TextRandomBestHits >> add [

	highestKey := highestKey + 1.
	texts at: highestKey put: questions object.
	index add: highestKey
]

{ #category : 'changing' }
TextRandomBestHits >> change [
	"Most changes are small. The size of the index stays about the same."

	(self random: 6) - 1 timesRepeat: [ self changeObject ].
	(self random: 50) = 1 ifTrue: [ self changeWeight ].
	(self random: 50) = 1 ifTrue: [ self changeRanking ].
	(self random: 300) = 1 ifTrue: [ self reopen ].
	(self random: 300) = 1 ifTrue: [ index compact ].
	(self random: 300) = 1 ifTrue: [ self replaceMany ]
]

{ #category : 'changing' }
TextRandomBestHits >> changeObject [

	| key |
	key := self random: highestKey.
	(texts includesKey: key) ifFalse: [ ^ self ].
	(self random: 3) = 1 ifTrue: [
			index remove: key.
			texts removeKey: key.
			^ self add ].
	texts at: key put: questions object.
	index add: key
]

{ #category : 'changing' }
TextRandomBestHits >> changeRanking [

	index ranking:
		(TextBM25 k1: (#( 0 0.4 1.2 1.2 2 10 ) atRandom: questions random) b: (#( 0 0.3 0.75 0.75 1 ) atRandom: questions random))
]

{ #category : 'changing' }
TextRandomBestHits >> changeWeight [

	(index fields atRandom: questions random) weight: ({
			 0.
			 0.5.
			 1.
			 2.
			 3.7.
			 (1 / 3) } atRandom: questions random)
]

{ #category : 'private' }
TextRandomBestHits >> contentsOf: anAnswer [

	^ {
		  anAnswer total.
		  (self pairsOf: (anAnswer page: 1 size: 10)).
		  (self pairsOf: (anAnswer page: 3 size: 10)).
		  (anAnswer countsBy: [ :key | key \\ 7 ]) }
]

{ #category : 'private' }
TextRandomBestHits >> countTiesOf: anAnswer at: anInteger [
	"Only the order says which of two equal hits is the last one."

	(anInteger > 0 and: [ anInteger < anAnswer total ]) ifFalse: [ ^ self ].
	(anAnswer at: anInteger) score = (anAnswer at: anInteger + 1) score ifTrue: [ counts add: #tied ]
]

{ #category : 'accessing' }
TextRandomBestHits >> counts [

	^ counts
]

{ #category : 'private' }
TextRandomBestHits >> hitsInRanges: anInteger for: aQuery [
	"The ranges have the size that they have in larger indexes too."

	| search |
	search := index newSearch.
	search ranges: (TextRanges to: search ranges last alive: search ranges alive shift: 5 + (self random: 4)).
	^ index
		  hitsOf: ((searchClass new: anInteger for: aQuery in: search)
				   findInRanges;
				   yourself)
		  for: aQuery
]

{ #category : 'accessing' }
TextRandomBestHits >> index [

	^ index
]

{ #category : 'initialization' }
TextRandomBestHits >> initialize [

	super initialize.
	searchClass := TextBestSearch
]

{ #category : 'private' }
TextRandomBestHits >> is: anInteger rightFor: aQuery [
	"Look at the hits of the index, and at those of a search in ranges, also when the index would search in another way."

	| answer expected search |
	answer := index search: aQuery.
	expected := self pairsOf: ((1 to: (anInteger min: answer total)) collect: [ :rank | answer at: rank ]).
	self countTiesOf: answer at: anInteger.
	search := searchClass best: anInteger for: aQuery in: index newSearch.
	counts add: search path.
	(search path = #all and: [ search readRangeCount > 0 ]) ifTrue: [ counts add: #wentOver ].
	^ {
		  (index bestHits: anInteger for: aQuery).
		  (index hitsOf: search for: aQuery).
		  (self hitsInRanges: anInteger for: aQuery) } allSatisfy: [ :hits | (self pairsOf: hits) = expected ]
]

{ #category : 'private' }
TextRandomBestHits >> isKept: anArray [

	^ (self contentsOf: anArray first) = anArray second
]

{ #category : 'private' }
TextRandomBestHits >> keepAnswerTo: aQuery [
	"The answer that is kept has not put its hits in order yet. Another one says what is right."

	(self random: 20) = 1 ifFalse: [ ^ self ].
	kept add: {
			(index search: aQuery limit: 10).
			(self contentsOf: (index search: aQuery limit: 10)) }.
	counts add: #kept
]

{ #category : 'comparing' }
TextRandomBestHits >> mistakesIn: anInteger [
	"Ask anInteger questions. Answer an association from the question to the number of hits for each wrong one, and what an answer that I kept no longer says."

	| mistakes |
	mistakes := OrderedCollection new.
	anInteger timesRepeat: [
			| query size |
			self change.
			query := questions query.
			size := {
				        0.
				        1.
				        2.
				        5.
				        10.
				        10.
				        10.
				        100.
				        texts size.
				        (texts size * 2) } atRandom: questions random.
			(self is: size rightFor: query) ifFalse: [ mistakes add: query -> size ].
			self keepAnswerTo: query.
			kept size > 5 ifTrue: [ (self isKept: kept removeFirst) ifFalse: [ mistakes add: #kept ] ] ].
	^ mistakes asArray
]

{ #category : 'private' }
TextRandomBestHits >> newIndex [

	^ questions addFieldsTo: TextIndex new from: [ :key | texts at: key ]
]

{ #category : 'private' }
TextRandomBestHits >> pairsOf: hits [

	^ hits collect: [ :each | each key -> each score ] as: Array
]

{ #category : 'private' }
TextRandomBestHits >> random: anInteger [

	^ questions random nextInteger: anInteger
]

{ #category : 'changing' }
TextRandomBestHits >> reopen [
	"The weights and the ranking are not in the file."

	| file new |
	file := FileSystem memory root / 'best.index'.
	index saveTo: file.
	new := self newIndex
		       openFrom: file;
		       yourself.
	new fields with: index fields do: [ :one :other | one weight: other weight ].
	new ranking: index ranking.
	index := new.
	counts add: #reopened
]

{ #category : 'changing' }
TextRandomBestHits >> replaceMany [

	texts keys sort do: [ :key |
			(self random: 10) = 1 ifTrue: [
					index remove: key.
					texts removeKey: key.
					self add ] ]
]

{ #category : 'accessing' }
TextRandomBestHits >> searchClass: aClass [

	searchClass := aClass
]

{ #category : 'initialization' }
TextRandomBestHits >> setQuestions: aTextRandomQuestions size: anInteger [

	questions := aTextRandomQuestions.
	texts := Dictionary new.
	counts := Bag new.
	kept := OrderedCollection new.
	highestKey := 0.
	index := self newIndex.
	anInteger timesRepeat: [ self add ]
]
