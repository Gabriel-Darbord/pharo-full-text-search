"
I say how many changes there are between one string and each of the words that I am asked for. A change is a letter that is replaced, added or taken away, or two neighbours that change places; no letter is changed twice.

```smalltalk
| walk |
walk := TextNearWalk string: 'font' distance: 1.
walk distanceTo: 'fond'. ""1""
walk distanceTo: 'font'. ""0""
walk distanceTo: 'form'. ""nil""
```

The words must come in the order of their code points. Two words that follow each other often start with the same letters, and what I know about these letters is not computed again. When no change of the rest can help, I leave out all the words with this start. `restart` begins with a first word again.

string, distance: what is looked for, and how many changes are allowed.
rows: the distances between each start of my string and each start of the last word that was computed.
word: this last word.
known: how many rows after the first are right for it.
dead: the size of a start of it that no change can help, or a number larger than every size.
"
Class {
	#name : 'TextNearWalk',
	#superclass : 'Object',
	#instVars : [
		'string',
		'distance',
		'rows',
		'word',
		'known',
		'dead'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextNearWalk class >> string: aString distance: anInteger [

	^ self new setString: aString distance: anInteger
]

{ #category : 'private' }
TextNearWalk >> commonStartOf: aString and: anotherString upTo: aLimit [
	"Answer how many characters both strings start with, at most aLimit."

	| size |
	size := aLimit min: aString size.
	1 to: size do: [ :index | (aString at: index) == (anotherString at: index) ifFalse: [ ^ index - 1 ] ].
	^ size
]

{ #category : 'private' }
TextNearWalk >> computeRow: index for: aString [
	"Compute the distances between the first characters of aString and each start of mine. Answer the smallest one that a longer word can still come to."

	| row above character smallest |
	row := rows at: index + 1.
	above := rows at: index.
	character := aString at: index.
	smallest := row at: 1 put: index.
	1 to: string size do: [ :column |
			| value |
			value := (string at: column) == character
				         ifTrue: [ above at: column ]
				         ifFalse: [ 1 + (((above at: column) min: (above at: column + 1)) min: (row at: column)) ].
			(index > 1 and: [
				 column > 1 and: [ (string at: column) == (aString at: index - 1) and: [ (string at: column - 1) == character ] ] ]) ifTrue: [
				value := value min: ((rows at: index - 1) at: column - 1) + 1 ].
			row at: column + 1 put: value.
			value < smallest ifTrue: [ smallest := value ] ].
	^ smallest
]

{ #category : 'walking' }
TextNearWalk >> distanceTo: aString [
	"Answer how many changes there are, or nil when they are too many."

	| size common |
	size := aString size.
	(size - string size) abs <= distance ifFalse: [ ^ nil ].
	common := self commonStartOf: aString and: word upTo: known.
	common < dead ifFalse: [ ^ nil ].
	word := aString.
	dead := SmallInteger maxVal.
	known := common.
	[ known < size and: [ dead > size ] ] whileTrue: [
			known := known + 1.
			(self computeRow: known for: aString) > distance ifTrue: [ dead := known ] ].
	dead > size ifFalse: [ ^ nil ].
	^ ((rows at: size + 1) at: string size + 1) in: [ :changes | changes <= distance ifTrue: [ changes ] ]
]

{ #category : 'accessing' }
TextNearWalk >> largestSize [
	"Answer how many characters a word has at most."

	^ string size + distance
]

{ #category : 'walking' }
TextNearWalk >> restart [
	"The next word can come before the last one."

	word := ''.
	known := 0.
	dead := SmallInteger maxVal
]

{ #category : 'initialization' }
TextNearWalk >> setString: aString distance: anInteger [

	string := aString.
	distance := anInteger.
	rows := (0 to: string size + distance)
		        collect: [ :row | (0 to: string size) collect: [ :column | row + column ] as: Array ]
		        as: Array.
	self restart
]

{ #category : 'accessing' }
TextNearWalk >> smallestSize [
	"Answer how many characters a word has at least."

	^ string size - distance
]
