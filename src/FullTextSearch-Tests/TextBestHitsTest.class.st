"
I test `bestHits:for:` of a `TextIndex`: it answers the first hits of `search:`, and leaves out documents where it can.
"
Class {
	#name : 'TextBestHitsTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextBestHitsTest >> assertBestHitsOf: aQuestion in: anIndex [
	"The pages of an answer say what is right."

	| all |
	all := self pairsOf: (anIndex search: aQuestion).
	#( 0 1 10 100 ) do: [ :size |
		self assert: (self pairsOf: (anIndex bestHits: size for: aQuestion)) equals: (all first: (size min: all size)) ]
]

{ #category : 'accessing' }
TextBestHitsTest >> evenIndex [
	"5,000 numbers. Each of six words is in a third of them, one time, and all the texts are as long as the others."

	| index words |
	words := #( 'alder' 'ash' 'beech' 'birch' 'elm' 'fir' ).
	index := TextIndex new
		         field: #text of: [ :number |
				         ' ' join: {
							         (words at: number \\ 6 + 1).
							         (words at: number // 6 \\ 6 + 1).
							         'leaf' } ];
		         yourself.
	index addAll: (1 to: 5000).
	^ index
]

{ #category : 'accessing' }
TextBestHitsTest >> pairsOf: hits [

	^ hits collect: [ :each | each key -> each score ] as: Array
]

{ #category : 'accessing' }
TextBestHitsTest >> pathOf: aQuestion in: anIndex [

	^ (self searchFor: aQuestion in: anIndex) path
]

{ #category : 'accessing' }
TextBestHitsTest >> searchFor: aQuestion in: anIndex [

	^ TextBestSearch best: 10 for: (anIndex queryOf: aQuestion) in: anIndex newSearch
]

{ #category : 'accessing' }
TextBestHitsTest >> skewedIndex [
	"5,000 numbers. Most have the word common, some have the word rare, and few have both more than once."

	| index |
	index := TextIndex new
		         field: #text of: [ :number |
				         String streamContents: [ :stream |
							         stream << 'every'.
							         number \\ 5 = 0 ifFalse: [ number \\ 7 + 1 timesRepeat: [ stream << ' common' ] ].
							         number \\ 100 = 0 ifTrue: [ stream << ' rare' ].
							         number \\ 11 timesRepeat: [ stream << ' other' ] ] ];
		         yourself.
	index addAll: (1 to: 5000).
	^ index
]

{ #category : 'tests' }
TextBestHitsTest >> testAnswersThatWereKept [
	"An answer keeps the hits that it had, whatever is asked or changed later."

	| index answer first third |
	index := self skewedIndex.
	first := self pairsOf: ((index search: 'common') page: 1 size: 10).
	third := self pairsOf: ((index search: 'common') page: 3 size: 10).
	answer := index search: 'common' limit: 10.
	index bestHits: 10 for: 'common'.
	first do: [ :each | index remove: each key ].
	index addAll: (5001 to: 5100).
	index bestHits: 10 for: 'common'.
	index compact.
	self assert: answer total equals: 4000.
	self assert: (self pairsOf: (answer page: 1 size: 10)) equals: first.
	self assert: (self pairsOf: (answer page: 3 size: 10)) equals: third
]

{ #category : 'tests' }
TextBestHitsTest >> testChangesOfIndex [
	"The blocks of a word are made at the first search, so the changes come after one."

	| index |
	index := self skewedIndex.
	self assertBestHitsOf: 'common other' in: index.
	(index bestHits: 10 for: 'common') do: [ :each | index remove: each object ].
	self assertBestHitsOf: 'common other' in: index.
	index addAll: (4000 to: 6000).
	self assertBestHitsOf: 'common other' in: index.
	(1 to: 3000) do: [ :each | (index includes: each) ifTrue: [ index remove: each ] ].
	self assertBestHitsOf: 'common other' in: index.
	index compact.
	self assertBestHitsOf: 'common other' in: index
]

{ #category : 'tests' }
TextBestHitsTest >> testChangesOfScores [

	| index |
	index := TextIndex new
		         field: #text of: [ :number | 'common ' repeat: number \\ 7 ];
		         field: #same of: [ :number | 'common other ' repeat: number \\ 3 ];
		         addAll: (1 to: 3000);
		         yourself.
	self assertBestHitsOf: 'common other' in: index.
	index fields second weight: 5.
	self assertBestHitsOf: 'common other' in: index.
	index fields first weight: 0.
	self assertBestHitsOf: 'common other' in: index.
	index ranking: (TextBM25 k1: 0 b: 0).
	self assertBestHitsOf: 'common other' in: index.
	index ranking: (TextBM25 k1: 3 b: 1).
	self assertBestHitsOf: 'common other' in: index
]

{ #category : 'tests' }
TextBestHitsTest >> testDocumentsLeftOut [

	| search |
	search := self searchFor: 'common' in: self skewedIndex.
	self assert: search readRangeCount < search rangeCount.
	self assert: search scorer scoreCount * 2 < search scorer allScoreCount
]

{ #category : 'tests' }
TextBestHitsTest >> testEqualScores [
	"All documents are the same, so the first ones are the best."

	| index |
	index := TextIndex new
		         field: #text of: [ :number | 'the same words' ];
		         addAll: (1 to: 3000);
		         yourself.
	#( 'same' 'the same' 'the AND same' 'same -other' ) do: [ :each |
			#( 1 10 64 65 ) do: [ :size |
				self assert: ((index bestHits: size for: each) collect: [ :hit | hit key ]) equals: (1 to: size) asArray ] ].
	self assert: (self searchFor: 'same' in: index) readRangeCount equals: 1
]

{ #category : 'tests' }
TextBestHitsTest >> testFewHits [

	| index |
	index := TextIndex new
		         field: #text of: #yourself;
		         addAll: #( 'old fonts' 'new fonts' 'old words' );
		         yourself.
	self assert: ((index bestHits: 10 for: 'fonts') collect: [ :each | each object ]) equals: #( 'old fonts' 'new fonts' ).
	self assert: ((index bestHits: 1 for: 'fonts') collect: [ :each | each object ]) equals: #( 'old fonts' ).
	self assert: ((index bestHits: 1000000 for: 'old OR new') collect: [ :each | each object ] as: Set) size equals: 3.
	self assertEmpty: (index bestHits: 10 for: 'nothing').
	self assertEmpty: (index bestHits: 10 for: '')
]

{ #category : 'tests' }
TextBestHitsTest >> testGoesOverToAllDocuments [
	"Each range can have a document with two of the words, so nearly none can be left out. The search sees this after a few ranges."

	| index search |
	index := self evenIndex.
	search := self searchFor: 'alder ash beech birch' in: index.
	self assert: search path equals: #all.
	self assert: search readRangeCount > 0.
	self assert: search readRangeCount * 4 < search rangeCount.
	self assertBestHitsOf: 'alder ash beech birch' in: index.
	self assertBestHitsOf: 'alder ash "birch leaf" beech' in: index
]

{ #category : 'tests' }
TextBestHitsTest >> testLowBoundIsSeen [
	"With bounds that are too low, the comparison must find mistakes."

	self denyEmpty: ((TextRandomBestHits seed: 1 size: 400)
			 searchClass: TextLowBoundSearch;
			 mistakesIn: 50)
]

{ #category : 'tests' }
TextBestHitsTest >> testManyWords [
	"The words of a text that somebody pastes. The bounds of so many words are more work than the scores."

	| index question search |
	index := TextIndex new
		         field: #text of: [ :number | ' ' join: ((1 to: 10) collect: [ :each | 'w' , (number * each \\ 211) asString ]) ];
		         addAll: (1 to: 5000);
		         yourself.
	question := ' ' join: ((1 to: 200) collect: [ :each | 'w' , each asString ]).
	search := self searchFor: question in: index.
	self assert: search path equals: #all.
	self assertBestHitsOf: question in: index
]

{ #category : 'tests' }
TextBestHitsTest >> testNoHitsWanted [

	self assertEmpty: (self skewedIndex bestHits: 0 for: 'common').
	self assertEmpty: (self skewedIndex bestHits: -1 for: 'common').
	self assertEmpty: (TextIndex new
			 field: #text of: #yourself;
			 bestHits: 10 for: 'common')
]

{ #category : 'tests' }
TextBestHitsTest >> testOtherRanking [
	"I know nothing about the scores of another ranking, so all documents get one."

	| index class |
	index := self skewedIndex.
	class := TextBM25 newAnonymousSubclass.
	class compile: 'scoreOf: aNumber rarity: anotherNumber
	^ anotherNumber / (1 + aNumber)'.
	index ranking: (class k1: 1.2 b: 0.75).
	self assert: (self pathOf: 'common' in: index) equals: #all.
	self assertBestHitsOf: 'common other' in: index
]

{ #category : 'tests' }
TextBestHitsTest >> testPaths [
	"Each question takes the path that the documentation names."

	| index |
	index := self skewedIndex.
	self assert: (self pathOf: 'common' in: index) equals: #ranges.
	self assert: (self pathOf: 'common rare' in: index) equals: #ranges.
	self assert: (self pathOf: 'common AND rare' in: index) equals: #ranges.
	self assert: (self pathOf: 'common -other' in: index) equals: #ranges.
	self assert: (self pathOf: '"common rare"' in: index) equals: #found.
	self assert: (self pathOf: 'rare' in: index) equals: #all.
	self assert: (self pathOf: 'common other' in: index) equals: #all.
	self assert: (TextBestSearch best: 300 for: (index queryOf: 'common') in: index newSearch) path equals: #all
]

{ #category : 'tests' }
TextBestHitsTest >> testPhraseIsSearchedOnce [
	"When the search goes over to all the documents, it has the phrase already. In another field the same phrase finds something else."

	| index phrase search |
	index := TextIndex new
		         field: #one of: [ :text | text ];
		         field: #two of: [ :text | 'old fonts' ];
		         addAll: #( 'new fonts' 'old fonts' );
		         yourself.
	phrase := TextQuery phrase: 'old fonts'.
	search := index newSearch.
	search within: #one do: [ phrase scorerIn: search ].
	search within: #one do: [
			self assert: (phrase matchesIn: search) identicalTo: (phrase matchesIn: search).
			self assert: (phrase matchesIn: search) size equals: 1 ].
	self assert: (phrase matchesIn: search) size equals: 2
]

{ #category : 'tests' }
TextBestHitsTest >> testQuestions [

	| index |
	index := self skewedIndex.
	#( 'common' 'every' 'rare' 'common rare' 'common other every' 'common AND rare' 'common -rare' 'NOT common' 'com*' 'comon~'
	   '"common rare"' '"common common"' 'other OR (common AND rare)' 'text:common' 'nothing common' ) do: [ :each |
		self assertBestHitsOf: each in: index ]
]

{ #category : 'tests' }
TextBestHitsTest >> testRandomQuestions [
	"`TextBestHitsCheck` asks many more. The larger index has more than one range for most words."

	1 to: 5 do: [ :seed | self assertEmpty: ((TextRandomBestHits seed: seed size: 200) mistakesIn: 40) ].
	self assertEmpty: ((TextRandomBestHits seed: 6 size: 1500) mistakesIn: 40)
]

{ #category : 'tests' }
TextBestHitsTest >> testSavedIndex [

	| index opened file |
	index := self skewedIndex.
	index remove: 13.
	file := FileSystem memory root / 'words.index'.
	index saveTo: file.
	opened := TextIndex new
		          field: #text of: [ :number | self fail ];
		          openFrom: file;
		          yourself.
	#( 'common' 'common other' 'rare' ) do: [ :each |
			self assert: (self pairsOf: (opened bestHits: 10 for: each)) equals: (self pairsOf: (index bestHits: 10 for: each)).
			self assertBestHitsOf: each in: opened ]
]

{ #category : 'tests' }
TextBestHitsTest >> testTimeLimit [
	"There is no answer that has only a part of the hits."

	| index |
	index := self skewedIndex.
	index timeLimit: 0 seconds.
	#( 'common' 'common other' 'common AND other' 'com*' '"common rare"' ) do: [ :each |
		self should: [ index bestHits: 10 for: each ] raise: TextSearchTimeout ]
]

{ #category : 'tests' }
TextBestHitsTest >> testWeakIndex [
	"The best objects are gone, so others take their places."

	| index objects hits |
	index := TextIndex weak
		         field: #text of: [ :each | (' ' join: ((1 to: each contents size) collect: [ :one | 'word' ])) , ' end' ];
		         yourself.
	objects := (1 to: 3000) collect: [ :each | WriteStream with: (String new: each \\ 10 + 1 withAll: $a) ].
	index addAll: objects.
	self assert: (index bestHits: 10 for: 'word') size equals: 10.
	objects := objects select: [ :each | each contents size < 4 ].
	3 timesRepeat: [ Smalltalk garbageCollect ].
	hits := index bestHits: 10 for: 'word'.
	self assert: hits size equals: 10.
	hits do: [ :each | self assert: each object contents size equals: 3 ].
	self assert: index size equals: objects size
]

{ #category : 'tests' }
TextBestHitsTest >> testWrongQuestion [
	"It is wrong also when no hit is wanted, as in search:."

	| index |
	index := self skewedIndex.
	#( 0 10 ) do: [ :size |
			self should: [ (index search: 'title:common') asArray ] raise: TextQueryError.
			self should: [ index bestHits: size for: 'title:common' ] raise: TextQueryError ]
]
