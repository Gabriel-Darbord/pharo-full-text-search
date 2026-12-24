"
I am all the words of an index that become a string by a few changes. A change is a letter that is replaced, added or taken away, or two neighbours that change places; no letter is changed twice.

```smalltalk
TextNearTerm string: 'font' distance: 1. ""font~1""
```

I walk through the words in their order. Two words that follow each other often start with the same letters, and what I know about these letters is not computed again. When no change of the rest can help, I leave out all the words with this start.
"
Class {
	#name : 'TextNearTerm',
	#superclass : 'TextTerm',
	#instVars : [
		'distance'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextNearTerm class >> string: aString distance: anInteger [

	^ (self string: aString) setDistance: anInteger
]

{ #category : 'comparing' }
TextNearTerm >> = anObject [

	^ super = anObject and: [ distance = anObject distance ]
]

{ #category : 'private' }
TextNearTerm >> commonStartOf: aString and: anotherString upTo: aLimit [
	"Answer how many characters both strings start with, at most aLimit."

	| size |
	size := aLimit min: aString size.
	1 to: size do: [ :index | (aString at: index) == (anotherString at: index) ifFalse: [ ^ index - 1 ] ].
	^ size
]

{ #category : 'private' }
TextNearTerm >> computeRow: index of: rows for: aString [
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

{ #category : 'accessing' }
TextNearTerm >> distance [

	^ distance
]

{ #category : 'comparing' }
TextNearTerm >> hash [

	^ super hash bitXor: distance hash
]

{ #category : 'searching' }
TextNearTerm >> postingsIn: aTermTable for: aSearch do: aBlock [
	"rows has the distances between each start of my string and each start of the last word that was computed, which has `known` right rows after the first. dead is the size of a start of it that no change can help, or a number larger than every size."

	| rows word known dead |
	distance = 0 ifTrue: [ ^ (aTermTable at: string) ifNotNil: [ :postings | aBlock value: postings value: 1 ] ].
	rows := (0 to: string size + distance)
		        collect: [ :row | (0 to: string size) collect: [ :column | row + column ] as: Array ]
		        as: Array.
	word := ''.
	known := 0.
	dead := SmallInteger maxVal.
	aTermTable sorted doWithIndex: [ :postings :count |
			| term common size |
			count \\ 1000 = 0 ifTrue: [ aSearch checkTime ].
			term := postings term.
			size := term size.
			(size - string size) abs <= distance ifTrue: [
					common := self commonStartOf: term and: word upTo: known.
					common < dead ifTrue: [
							word := term.
							dead := SmallInteger maxVal.
							known := common.
							[ known < size and: [ dead > size ] ] whileTrue: [
									known := known + 1.
									(self computeRow: known of: rows for: term) > distance ifTrue: [ dead := known ] ].
							(dead > size and: [ ((rows at: size + 1) at: string size + 1) <= distance ]) ifTrue: [
								aBlock value: postings value: 1 / (1.0 + ((rows at: size + 1) at: string size + 1)) ] ] ] ]
]

{ #category : 'initialization' }
TextNearTerm >> setDistance: anInteger [

	distance := anInteger
]

{ #category : 'printing' }
TextNearTerm >> writeOn: aStream [

	super writeOn: aStream.
	aStream
		nextPut: $~;
		print: distance
]
