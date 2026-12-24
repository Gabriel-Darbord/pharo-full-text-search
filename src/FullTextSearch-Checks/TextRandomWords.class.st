"
I make long random texts. I invent words, and use the first ones much more than the last ones, as people do: the word at the place n comes about n times less often than the first.

```smalltalk
| words |
words := TextRandomWords seed: 1 size: 100.
words words size. ""100""
(words text: 5) substrings size. ""5""
```

The same seed gives the same texts.

sums: for each word, how often it and the words before it come, all together.
"
Class {
	#name : 'TextRandomWords',
	#superclass : 'Object',
	#instVars : [
		'random',
		'words',
		'sums'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomWords class >> seed: anInteger size: anotherInteger [

	^ self new setRandom: (Random seed: anInteger) size: anotherInteger
]

{ #category : 'private' }
TextRandomWords >> newWord [
	"A word of 3 to 8 letters."

	^ (1 to: 2 + (random nextInteger: 6)) collect: [ :each | 'abcdefghijklmnopqrstuvwxyz' atRandom: random ] as: String
]

{ #category : 'accessing' }
TextRandomWords >> random [

	^ random
]

{ #category : 'initialization' }
TextRandomWords >> setRandom: aRandom size: anInteger [

	| all sum |
	random := aRandom.
	all := Set new.
	[ all size < anInteger ] whileTrue: [ all add: self newWord ].
	words := all asArray sort: [ :one :other |
			         one size = other size
				         ifTrue: [ one <= other ]
				         ifFalse: [ one size < other size ] ].
	sum := 0.0.
	sums := (1 to: anInteger) collect: [ :each | sum := sum + (1.0 / each) ]
]

{ #category : 'accessing' }
TextRandomWords >> text: anInteger [
	"Answer a text of anInteger words."

	^ String streamContents: [ :stream |
		  (1 to: anInteger) do: [ :each | stream nextPutAll: self word ] separatedBy: [ stream space ] ]
]

{ #category : 'accessing' }
TextRandomWords >> textOfAtMost: anInteger [

	^ self text: (random nextInteger: anInteger + 1) - 1
]

{ #category : 'accessing' }
TextRandomWords >> word [

	| place |
	place := random next * sums last.
	^ words at: (sums findBinaryIndex: [ :sum | place - sum ] do: [ :index | index ] ifNone: [ :before :after | after ])
]

{ #category : 'accessing' }
TextRandomWords >> words [

	^ words
]
