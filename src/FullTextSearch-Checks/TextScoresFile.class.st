"
I write what another search program needs to answer the same questions as a `TextIndex`, and what the index answered. The programs in `checks` read it.

The index has one field. I write in the directory `checks/results`:

- `name-texts.txt`: the words of each text on a line, as the analyzer of the field made them;
- `name-questions.txt`: the words of each question, in the same way;
- `name-scores.bin`: for each question the number of hits, then the number of the text of each hit from 1, then their scores. The numbers take 4 bytes and the scores 8, the low byte first;
- `name-best.bin`: the same for the best 1, 10 and 100 hits of each question, as a `TextBestSearch` finds them;
- `name-low.bin`: the same as a `TextLowBoundSearch` finds them, which is wrong on purpose.

A text has its number as key in the index.
"
Class {
	#name : 'TextScoresFile',
	#superclass : 'Object',
	#instVars : [
		'name',
		'index'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextScoresFile class >> named: aString texts: aCollection analyzer: anAnalyzer [
	"Read the texts and write their words."

	^ self new
		  setName: aString;
		  readTexts: aCollection analyzer: anAnalyzer;
		  yourself
]

{ #category : 'private' }
TextScoresFile >> addNumbersTo: anInteger [

	index addAll: (1 to: anInteger)
]

{ #category : 'private' }
TextScoresFile >> analyzer [

	^ index fields first analyzer
]

{ #category : 'writing' }
TextScoresFile >> answer: aCollection [
	"Answer each question of aCollection, a string, as the texts that have any of its words."

	| queries |
	self writeWordsOf: aCollection to: 'questions.txt'.
	queries := aCollection collect: [ :each | self queryOf: each ].
	(self file: 'scores.bin') binaryWriteStreamDo: [ :stream |
		queries do: [ :each | stream nextPutAll: (self bytesOf: (index search: each)) ] ].
	self writeBestHitsOf: queries to: 'best.bin' with: TextBestSearch.
	self writeBestHitsOf: queries to: 'low.bin' with: TextLowBoundSearch
]

{ #category : 'comparing' }
TextScoresFile >> bytesIn: aString [

	^ (self referenceTo: aString) binaryReadStreamDo: [ :stream | stream upToEnd ]
]

{ #category : 'private' }
TextScoresFile >> bytesOf: anAnswer [

	| bytes size |
	size := anAnswer size.
	bytes := ByteArray new: 4 + (12 * size).
	bytes unsignedLongAt: 1 put: size bigEndian: false.
	anAnswer doWithIndex: [ :hit :rank |
			bytes unsignedLongAt: rank * 4 + 1 put: hit object bigEndian: false.
			bytes doubleAt: 4 * size + (8 * rank) - 3 put: hit score bigEndian: false ].
	^ bytes
]

{ #category : 'comparing' }
TextScoresFile >> differencesWith: aTextScoresFile [
	"Answer the names of the files that have other bytes. The search that is wrong on purpose is wrong in its own way."

	^ #( 'texts.txt' 'questions.txt' 'scores.bin' 'best.bin' ) reject: [ :each |
		  (self bytesIn: each) = (aTextScoresFile bytesIn: each) ]
]

{ #category : 'private' }
TextScoresFile >> file: aString [
	"Answer an empty file, as a stream does not shorten one that is there."

	^ (self referenceTo: aString)
		  ensureDelete;
		  yourself
]

{ #category : 'accessing' }
TextScoresFile >> index [

	^ index
]

{ #category : 'private' }
TextScoresFile >> newIndex [

	^ TextIndex new
]

{ #category : 'private' }
TextScoresFile >> queryOf: aString [

	| words |
	words := OrderedCollection new.
	self analyzer rawWordsIn: aString do: [ :start :raw :position :analysis | words add: raw ].
	^ TextQuery any: (words collect: [ :each | TextQuery word: each ])
]

{ #category : 'writing' }
TextScoresFile >> readTexts: aCollection analyzer: anAnalyzer [

	index := self newIndex.
	index field: #text of: [ :number | self textAt: number in: aCollection ] analyzer: anAnalyzer.
	self addNumbersTo: aCollection size.
	self writeWordsOf: aCollection to: 'texts.txt'
]

{ #category : 'private' }
TextScoresFile >> referenceTo: aString [

	^ FullTextSearchChecks results / (String streamContents: [ :stream | stream << name << '-' << aString ])
]

{ #category : 'initialization' }
TextScoresFile >> setName: aString [

	name := aString
]

{ #category : 'private' }
TextScoresFile >> textAt: anInteger in: aCollection [

	^ aCollection at: anInteger
]

{ #category : 'private' }
TextScoresFile >> writeBestHitsOf: queries to: aString with: aSearchClass [
	"Each search goes through the ranges, also when the index would take another way."

	(self file: aString) binaryWriteStreamDo: [ :stream |
			queries do: [ :query |
					#( 1 10 100 ) do: [ :size |
							| search |
							search := aSearchClass new: size for: query in: index newSearch.
							search findInRanges.
							stream nextPutAll: (self bytesOf: (index hitsOf: search for: query)) ] ] ]
]

{ #category : 'private' }
TextScoresFile >> writeWordsOf: aCollection to: aString [

	(self file: aString) writeStreamDo: [ :stream |
			aCollection do: [ :each |
					(self analyzer stringsIn: each) do: [ :word | stream nextPutAll: word ] separatedBy: [ stream space ].
					stream lf ] ]
]
