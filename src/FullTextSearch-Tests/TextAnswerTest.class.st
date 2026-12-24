Class {
	#name : 'TextAnswerTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextAnswerTest >> index [
	"The number of a text says how often it has the word, so the last ones are the best."

	^ (TextIndex of: [ :number | ('font ' repeat: number \\ 50 + 1) , ('other ' repeat: 60 - (number \\ 50)) ])
		  addAll: (1 to: 1000);
		  yourself
]

{ #category : 'tests' }
TextAnswerTest >> testCounts [

	| answer |
	answer := self index search: 'font' limit: 1.
	self
		assert: (answer countsBy: [ :number |
					 number < 11
						 ifTrue: [ #low ]
						 ifFalse: [
								 number > 900
									 ifTrue: [ nil ]
									 ifFalse: [ #middle ] ] ])
		equals: {
				(#middle -> 890).
				(#low -> 10) }
]

{ #category : 'tests' }
TextAnswerTest >> testExplainAfterAChange [

	| index hit |
	index := TextIndex of: #yourself.
	index addAll: #( 'old font' 'font' ).
	hit := (index search: 'old') first.
	self assert: hit explain value equals: hit score.
	index remove: 'old font'.
	self assert: hit explain isNil
]

{ #category : 'tests' }
TextAnswerTest >> testExplanation [
	"0.693 * 3.8 / (1.2 + 3.8), where 3.8 is the sum of the two fields."

	| index lines |
	index := TextIndex new
		         field: #title of: #first weight: 3;
		         field: #text of: #last;
		         yourself.
	index addAll: #( #( 'fonts' 'old fonts' ) #( 'letters' 'new' ) ).
	lines := (index search: 'fonts -new') first explain asString lines.
	self assert: lines first equals: '0.527 the sum for fonts AND NOT new'.
	self assert: lines second equals: '  0.527 for fonts'.
	self assert: lines third equals: '    0.693 as 1 of 2 objects have it'.
	self
		assert: lines fourth
		equals: '    3.000 as the field title, of weight 3, has it 1 times in 1 words, where the mean is 1.0 words'.
	self
		assert: lines fifth
		equals: '    0.800 as the field text, of weight 1, has it 1 times in 2 words, where the mean is 1.5 words'
]

{ #category : 'tests' }
TextAnswerTest >> testObjectsThatAreGone [

	| objects index answer |
	objects := Dictionary newFromPairs: #( 1 'old font' 2 'font' 3 'font, font' ).
	index := TextIndex keyOf: [ :number | number ] objectOf: [ :number | objects at: number ifAbsent: [ nil ] ].
	index
		field: #text of: [ :number | objects at: number ];
		addAll: #( 1 2 3 ).
	answer := index search: 'font'.
	objects removeKey: 2.
	self assert: (answer detect: [ :each | each key = 2 ]) object isNil.
	self assertEmpty: (answer detect: [ :each | each key = 2 ]) places.
	self assert: (answer detect: [ :each | each key = 2 ]) excerpt asString equals: ''.
	self assert: ((answer sortedBy: #size) collect: [ :each | each key ]) equals: #( 1 3 2 ).
	self assert: (answer where: [ :text | true ]) size equals: 2.
	self assert: (answer countsBy: [ :text | text size ]) equals: {
			(10 -> 1).
			(8 -> 1) }
]

{ #category : 'tests' }
TextAnswerTest >> testOrder [
	"The hits are asked for in several ways, and have the same order each time."

	| index answer all expected |
	index := self index.
	expected := (1 to: 1000) asArray sort: [ :one :other |
		            one \\ 50 > (other \\ 50) or: [ one \\ 50 = (other \\ 50) and: [ one <= other ] ] ].
	answer := index search: 'font'.
	self assert: ((answer page: 1 size: 10) collect: [ :each | each object ]) equals: (expected first: 10).
	self assert: ((answer page: 7 size: 30) collect: [ :each | each object ]) equals: (expected copyFrom: 181 to: 210).
	all := answer collect: [ :each | each object ].
	self assert: all equals: expected.
	self assert: ((index search: 'font' limit: 25) collect: [ :each | each object ]) equals: (expected first: 25)
]

{ #category : 'tests' }
TextAnswerTest >> testPages [

	| answer |
	answer := self index search: 'font' limit: 5.
	self assert: answer size equals: 5.
	self assert: answer total equals: 1000.
	self assert: (answer page: 34 size: 30) size equals: 10.
	self assertEmpty: (answer page: 35 size: 30).
	self should: [ answer at: 6 ] raise: SubscriptOutOfBounds.
	self assert: answer printString equals: 'a TextAnswer(5 of 1000 hits for font)'
]

{ #category : 'tests' }
TextAnswerTest >> testSortedBy [

	| answer |
	answer := (self index search: 'font' limit: 3) sortedBy: [ :number | number // 100 ].
	self assert: (answer collect: [ :each | each object ]) equals: #( 49 99 48 ).
	answer := answer sortedBy: #yourself descending.
	self assert: (answer collect: [ :each | each object ]) equals: #( 1000 999 998 )
]

{ #category : 'tests' }
TextAnswerTest >> testWhere [

	| answer |
	answer := (self index search: 'font' limit: 3) where: [ :number | number < 10 ].
	self assert: answer total equals: 9.
	self assert: (answer collect: [ :each | each object ]) equals: #( 9 8 7 )
]
