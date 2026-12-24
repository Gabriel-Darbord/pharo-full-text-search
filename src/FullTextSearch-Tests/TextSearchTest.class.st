Class {
	#name : 'TextSearchTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextSearchTest >> indexOf: aCollection [

	^ (TextIndex of: #yourself)
		  addAll: aCollection;
		  yourself
]

{ #category : 'running' }
TextSearchTest >> objectsFor: aQuestion in: anIndex [

	^ (anIndex search: aQuestion) collect: [ :each | each object ]
]

{ #category : 'tests' }
TextSearchTest >> testAStoppedSearchLeavesTheIndexFree [

	| index process started |
	index := self indexOf: ((1 to: 2000) collect: [ :each | 'a' , each printString ]).
	started := Semaphore new.
	process := [
		           started signal.
		           [ index search: 'a* a* a* a* a*' ] repeat ] forkAt: Processor userBackgroundPriority.
	started wait.
	20 timesRepeat: [ 2 milliSeconds wait ].
	process terminate.
	index add: 'a'.
	self assert: (index search: 'a*') size equals: 2001
]

{ #category : 'tests' }
TextSearchTest >> testAWordOfAMegabyte [

	| index |
	index := self indexOf: {
			         ('a' repeat: 1000000).
			         'b' }.
	self assert: (index search: 'aaaa*') size equals: 1.
	self assert: (index search: (TextQuery word: ('a' repeat: 1000000))) size equals: 1.
	self should: [ index search: ('a' repeat: 1000000) ] raise: TextQueryError
]

{ #category : 'tests' }
TextSearchTest >> testEmptyIndex [

	| index |
	index := TextIndex of: #yourself.
	self assertEmpty: (index search: 'a* -b').
	self assertEmpty: (index search: 'NOT a').
	self assertEmpty: (index search: '').
	self assertEmpty: (index search: '?!')
]

{ #category : 'tests' }
TextSearchTest >> testHardQuestionsEnd [
	"What a stranger can type to make a server busy."

	| index |
	index := self indexOf:
		         ((1 to: 2000) collect: [ :each |
			          String streamContents: [ :stream | stream << 'a' << each printString << ' a b c a b c' ] ]).
	index timeLimit: 1 seconds.
	{
		('a* ' repeat: 200).
		('aaaaaaaaaaaa~ ' repeat: 200).
		(String streamContents: [ :stream | stream << ('(' repeat: 49) << 'a* b*' << (')' repeat: 49) ]).
		(String streamContents: [ :stream | stream << '"' << ('a b c ' repeat: 1600) << '"' ]).
		('NOT (a* b*) ' repeat: 90) } do: [ :question |
			| time |
			time := [
				        [ index search: question ]
					        on: TextSearchTimeout
					        do: [ :error | nil ] ] timeToRun.
			self assert: time < 3 seconds ]
]

{ #category : 'tests' }
TextSearchTest >> testRanking [

	| index |
	index := self indexOf: #( 'font font' 'font old new' ).
	index ranking: (TextBM25 k1: 0 b: 0).
	self assert: (index search: 'font') first score equals: (index search: 'font') last score.
	self should: [ TextBM25 k1: -1 b: 0 ] raise: TextIndexError.
	self should: [ TextBM25 k1: 1 b: 2 ] raise: TextIndexError
]

{ #category : 'tests' }
TextSearchTest >> testScoreOfOneWord [
	"3 documents, 2 have the word; the mean length is 2. In the shorter text one time counts more than two times in the longer one."

	| answer rarity |
	answer := (self indexOf: #( 'font' 'font font old' 'new old' )) search: 'font'.
	rarity := (1 + (1.5 / 2.5)) ln.
	self assert: answer first object equals: 'font'.
	self assert: answer first score closeTo: rarity * 1 / (1 + (1.2 * (0.25 + (0.75 * 1 / 2)))) precision: 1e-12.
	self assert: answer last score closeTo: rarity * 2 / (2 + (1.2 * (0.25 + (0.75 * 3 / 2)))) precision: 1e-12
]

{ #category : 'tests' }
TextSearchTest >> testSearchWhileAnotherProcessAdds [
	"The objects that are there from the start are always found."

	| index isDone process |
	index := self indexOf: ((1 to: 200) collect: [ :each | 'font ' , each printString ]).
	isDone := false.
	process := [
		           1 to: 3000 do: [ :each |
				           index add: 'letter ' , each printString.
				           each \\ 3 = 0 ifTrue: [ index remove: 'letter ' , each printString ].
				           index add: 'font ' , (each \\ 200 + 1) printString.
				           each \\ 10 = 0 ifTrue: [ Processor yield ] ].
		           isDone := true ] forkAt: Processor activePriority.
	[ isDone ] whileFalse: [
			self assert: (index search: 'font') size equals: 200.
			Processor yield ].
	self assert: process isTerminated | isDone.
	self assert: (index search: 'letter') size equals: 2000
]

{ #category : 'tests' }
TextSearchTest >> testTimeLimit [

	| index |
	index := self indexOf: ((1 to: 3000) collect: [ :each | each printString ]).
	index timeLimit: 0 seconds.
	self should: [ index search: '1' ] raise: TextSearchTimeout.
	index timeLimit: nil.
	self assert: (index search: '1') size equals: 1
]

{ #category : 'tests' }
TextSearchTest >> testUnknownField [

	| index |
	index := self indexOf: #( 'a' ).
	self should: [ index search: 'title:a' ] raise: TextQueryError.
	self should: [ index search: ((TextQuery word: 'a') inField: #title) ] raise: TextIndexError
]

{ #category : 'tests' }
TextSearchTest >> testWeakIndex [
	"The answer keeps what it found."

	| index answer |
	index := TextIndex weak
		         field: #text of: #first;
		         yourself.
	index
		add: { 'font' };
		add: { 'fonts' }.
	answer := index search: 'font*'.
	Smalltalk garbageCollect.
	self assert: answer size equals: (index search: 'font*') size.
	answer := nil.
	Smalltalk garbageCollect.
	self assertEmpty: (index search: 'font*')
]

{ #category : 'tests' }
TextSearchTest >> testWeights [

	| index |
	index := TextIndex new
		         field: #title of: #first weight: 5;
		         field: #text of: #last;
		         yourself.
	index addAll: #( #( 'letters' 'fonts' ) #( 'fonts' 'letters' ) ).
	self assert: (self objectsFor: 'fonts' in: index) first equals: #( 'fonts' 'letters' ).
	(index fieldNamed: #title) weight: 0.1.
	self assert: (self objectsFor: 'fonts' in: index) first equals: #( 'letters' 'fonts' ).
	(index fieldNamed: #title) weight: 0.
	self assert: (index search: 'title:fonts') first score equals: 0.0.
	self should: [ (index fieldNamed: #title) weight: -1 ] raise: TextIndexError
]

{ #category : 'tests' }
TextSearchTest >> testWordsThatFieldsLeaveOut [
	"`the` is a word in the first field, and is left out in the second one."

	| index |
	index := TextIndex new
		         field: #name of: #first;
		         field: #text of: #last language: 'english';
		         yourself.
	index addAll: #( #( 'the' 'font' ) #( 'one' 'the font' ) #( 'the' 'letter' ) ).
	self assert: (self objectsFor: 'the AND font' in: index) equals: #( #( 'the' 'font' ) #( 'one' 'the font' ) ).
	self assert: (index search: 'the') size equals: 2.
	self assertEmpty: (index search: 'text:the').
	self assertEmpty: (index search: 'NOT text:the').
	self assert: (index search: 'text:(font AND the)') size equals: 2
]
