Class {
	#name : 'TextQueryTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
TextQueryTest >> testCombining [

	| a b |
	a := TextQuery word: 'a'.
	b := TextQuery word: 'b'.
	self assert: (a & b & a) children size equals: 3.
	self assert: (a | b | a) children size equals: 3.
	self assert: (TextQuery any: { a }) equals: a.
	self assert: (TextQuery all: { a }) equals: a.
	self assert: (a | b) not asString equals: 'NOT (a OR b)'.
	self assert: (a & b inField: #title) asString equals: 'title:(a AND b)'
]

{ #category : 'tests' }
TextQueryTest >> testDistances [

	self should: [ TextQuery fuzzy: 'font' distance: 3 ] raise: TextIndexError.
	self assert: ((TextQuery fuzzy: 'fo') patternsFor: TextAnalyzer plain) first slots first first distance equals: 0.
	self assert: ((TextQuery fuzzy: 'fonts') patternsFor: TextAnalyzer plain) first slots first first distance equals: 1.
	self assert: ((TextQuery fuzzy: 'fontsy') patternsFor: TextAnalyzer plain) first slots first first distance equals: 2
]

{ #category : 'tests' }
TextQueryTest >> testEquality [

	self assert: (TextQuery word: 'a') equals: (TextQuery phrase: 'a').
	self deny: (TextQuery word: 'a') equals: (TextQuery prefix: 'a').
	self deny: (TextQuery word: 'a') equals: 'a'.
	self assert: ((TextQuery word: 'a') | (TextQuery word: 'b')) hash equals: (TextQuery parse: 'a b') hash
]

{ #category : 'tests' }
TextQueryTest >> testNearTerms [
	"Compare with a program that tries every change."

	| random letters words terms simple |
	random := Random seed: 21.
	letters := 'abcé'.
	words := ((1 to: 500)
		          collect: [ :each | (1 to: (random nextInteger: 7)) collect: [ :index | letters atRandom: random ] as: String ]
		          as: Set) asArray.
	terms := TextTermTable new.
	words do: [ :each | (terms postingsFor: each) addPlace: 1 in: 1 ].
	simple := TextSimpleSearch new.
	(words first: 100) do: [ :word |
			0 to: 2 do: [ :distance |
					| found expected |
					found := Dictionary new.
					(TextNearTerm string: word distance: distance)
						postingsIn: terms
						for: nil
						do: [ :postings :factor | found at: postings term put: factor asFloat ].
					expected := Dictionary new.
					words do: [ :each |
						(simple closenessOf: each to: word limit: distance) in: [ :factor |
							factor > 0 ifTrue: [ expected at: each put: factor asFloat ] ] ].
					self assert: found equals: expected ] ]
]

{ #category : 'tests' }
TextQueryTest >> testPatterns [

	| english |
	english := TextAnalyzer language: 'english'.
	self
		assert: ((TextQuery phrase: 'state of the arts') patternsFor: english) printString
		equals: 'an Array(a TextPattern(0: state, 3: art))'.
	self assert: ((TextQuery word: 'the') patternsFor: english) equals: #(  ).
	self assert: ((TextQuery prefix: 'the') patternsFor: english) printString equals: 'an Array(a TextPattern(0: the*))'.
	self
		assert: ((TextQuery prefix: 'old running') patternsFor: english) printString
		equals: 'an Array(a TextPattern(0: old, 1: running*|run))'.
	self
		assert: ((TextQuery prefix: 'readStr') patternsFor: TextAnalyzer code) printString
		equals: 'an Array(a TextPattern(0: read, 1: str*|str))'.
	self assert: ((TextQuery fuzzy: 'fonts') patternsFor: english) printString equals: 'an Array(a TextPattern(0: font~1|fonts~1))'
]
