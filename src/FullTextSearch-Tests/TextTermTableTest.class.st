Class {
	#name : 'TextTermTableTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextTermTableTest >> randomWords: aRandom [

	| letters |
	letters := {
		           $a.
		           $b.
		           $A.
		           $_.
		           $1.
		           (Character value: 233).
		           (Character value: 255).
		           (Character value: 960).
		           (Character value: 16r1F600) }.
	^ ((1 to: 400)
		   collect: [ :index | (1 to: (aRandom nextInteger: 5)) collect: [ :each | letters atRandom: aRandom ] as: String ]
		   as: Set) asArray
]

{ #category : 'running' }
TextTermTableTest >> sortKeyOf: aString [
	"Answer a number that has the order of the code points, for a word of at most 5 characters."

	| key |
	key := 0.
	1 to: 5 do: [ :index |
			key := (key bitShift: 21) + (index > aString size
				        ifTrue: [ 0 ]
				        ifFalse: [ (aString at: index) asInteger ]) ].
	^ key
]

{ #category : 'tests' }
TextTermTableTest >> testLookup [

	| terms words |
	words := self randomWords: (Random seed: 3).
	terms := TextTermTable new.
	words do: [ :each | terms postingsFor: each ].
	self assert: terms size equals: words size.
	words do: [ :each |
			self assert: (terms at: each) term equals: each.
			self assert: (terms postingsFor: each) identicalTo: (terms at: each) ].
	self assert: (terms at: 'missing') isNil
]

{ #category : 'tests' }
TextTermTableTest >> testOrder [
	"New words come between two readings of the order."

	| terms words |
	words := self randomWords: (Random seed: 4).
	terms := TextTermTable new.
	(words first: 100) do: [ :each | terms postingsFor: each ].
	self assert: terms sorted size equals: 100.
	words do: [ :each | terms postingsFor: each ].
	self assert: (terms sorted collect: [ :each | each term ]) equals: (words sorted: [ :each | self sortKeyOf: each ] ascending)
]

{ #category : 'tests' }
TextTermTableTest >> testRenumbered [
	"The words of a dead document go away, and the table can take new words after it."

	| terms other |
	terms := TextTermTable new.
	1 to: 999 do: [ :each | (terms postingsFor: 'w' , each printString) addPlace: 1 in: each \\ 3 + 1 ].
	other := terms renumbered: #[ 1 0 2 ].
	self assert: other size equals: 666.
	self assert: (other at: 'w1') isNil.
	#( 'w2' 'w3' 'w999' ) do: [ :each | self assert: (other at: each) term equals: each ].
	other postingsFor: 'w1'.
	self assert: other size equals: 667.
	self assert: other sorted size equals: 667
]

{ #category : 'tests' }
TextTermTableTest >> testRenumberedWithManyWords [
	"The words come in the order of their hashes. In a table that grows, they all looked for a place in the same part of it, which took a time in proportion to the square of their number."

	| terms |
	terms := TextTermTable new.
	1 to: 300000 do: [ :each | (terms postingsFor: 'w' , (each * 7919) printString) addPlace: 1 in: 1 ].
	self should: [ self assert: (terms renumbered: #[ 1 ]) size equals: 300000 ] notTakeMoreThan: 3 seconds
]

{ #category : 'tests' }
TextTermTableTest >> testStartingWith [

	| terms words |
	words := self randomWords: (Random seed: 5).
	terms := TextTermTable new.
	words do: [ :each | terms postingsFor: each ].
	#( '' 'a' 'ab' 'zz' 'b' ) , (words first: 50) do: [ :start |
			self
				assert: ((terms startingWith: start) collect: [ :each | each term ] as: Set)
				equals: (words select: [ :each | each beginsWith: start ]) asSet ]
]
