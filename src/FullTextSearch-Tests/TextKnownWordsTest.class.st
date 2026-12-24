"
I test `TextKnownWords`, also when another process changes the table in the middle of a look for a word.
"
Class {
	#name : 'TextKnownWordsTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
TextKnownWordsTest >> knownWords: anInteger [

	| known |
	known := TextKnownWords new.
	1 to: anInteger do: [ :each | known at: 'word' , each printString put: each ].
	^ known
]

{ #category : 'helpers' }
TextKnownWordsTest >> put: anInteger in: aKnownWords [
	"Another process does it, and it is done when I go on."

	| done |
	done := Semaphore new.
	[
		1 to: anInteger do: [ :each | aKnownWords at: 'word' , each printString put: each ].
		done signal ] forkAt: Processor activePriority + 1.
	self deny: (done waitTimeoutSeconds: 10)
]

{ #category : 'tests' }
TextKnownWordsTest >> testAnotherProcessForgetsTheWords [
	"The word can be lost, but it never gets the value of another one."

	| moment |
	moment := 0.
	[
		| known text found |
		moment := moment + 1.
		known := self knownWords: 50.
		known maximumSize: 60.
		self put: 50 in: known.
		text := TextInterruptedText on: 'word17' at: moment do: [ self put: 1000 in: known ].
		found := known in: text from: 1 to: 6.
		self assert: (found isNil or: [ found = 17 ]).
		text wasInterrupted ] whileTrue
]

{ #category : 'tests' }
TextKnownWordsTest >> testAnotherProcessGrowsTheTable [
	"The other process puts many words in the middle of a look for one, at each moment of it."

	| moment |
	moment := 0.
	[
		| known text |
		moment := moment + 1.
		known := self knownWords: 50.
		text := TextInterruptedText on: 'word17' at: moment do: [ self put: 1000 in: known ].
		self assert: (known in: text from: 1 to: 6) equals: 17.
		text wasInterrupted ] whileTrue.
	self assert: moment > 12
]

{ #category : 'tests' }
TextKnownWordsTest >> testLookup [

	| known words |
	known := TextKnownWords new.
	words := (1 to: 3000) collect: [ :each |
			         each \\ 7 = 0
				         ifTrue: [ each printString , 'é' ]
				         ifFalse: [ each printString ] ].
	words do: [ :each | known at: each put: each reversed ].
	self assert: known size equals: 3000.
	words do: [ :each |
			| text |
			text := 'a <1s> b' expandMacrosWith: each.
			self assert: (known in: text from: 3 to: each size + 2) equals: each reversed ].
	self assert: (known in: 'fonts' from: 1 to: 5) isNil.
	self assert: (known in: '' from: 1 to: 0) isNil
]

{ #category : 'tests' }
TextKnownWordsTest >> testOldWordsAreForgotten [
	"A word that is asked for stays."

	| known |
	known := TextKnownWords new
		         maximumSize: 100;
		         yourself.
	known at: 'common' put: 'yes'.
	1 to: 1000 do: [ :each |
			known at: each printString put: each.
			self assert: (known in: 'common' from: 1 to: 6) equals: 'yes'.
			self assert: known size <= 100 ].
	self assert: (known in: '1' from: 1 to: 1) isNil.
	self assert: (known in: '1000' from: 1 to: 4) equals: 1000
]

{ #category : 'tests' }
TextKnownWordsTest >> testWideAndSmallStringsAreTheSameWord [

	| known |
	known := TextKnownWords new.
	known at: 'font' put: 1.
	self assert: (known in: 'Київ font' from: 6 to: 9) equals: 1
]
