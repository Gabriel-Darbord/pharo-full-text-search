"
I ask many random questions, make many random changes and damage many files. The package of the tests has a few of each.
"
Class {
	#name : 'TextRandomCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
TextRandomCheck >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'tests' }
TextRandomCheck >> testChanges [
	"20,000 changes in one index, which is saved and opened about 200 times."

	self assertEmpty: ((TextRandomChanges seed: 1) mistakesIn: 20000)
]

{ #category : 'tests' }
TextRandomCheck >> testDamagedFiles [
	"20,000 files. The one that is right is opened too."

	| damage |
	damage := TextRandomDamage seed: 1.
	self assertEmpty: (damage mistakesIn: 20000).
	self assert: (damage opens: damage bytes)
]

{ #category : 'tests' }
TextRandomCheck >> testQuestions [
	"20,000 questions, 100 for each of 200 groups of texts."

	1 to: 200 do: [ :seed | self assertEmpty: ((TextRandomQuestions seed: seed) mistakesIn: 100) ]
]
