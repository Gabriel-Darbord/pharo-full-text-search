"
I cut the numbers of the documents into ranges of the same size. A search for the best hits says for each range the highest score that can be there, and reads the ranges that are left.

```smalltalk
| ranges |
ranges := TextRanges to: 1000 alive: (ByteArray new: 1000 withAll: 1).
ranges size. ""64""
ranges count. ""16""
ranges rangeOf: 65. ""2""
ranges startOf: 2. ""64""
```

The place of a document in its range is its number less `startOf:`. In a large index the ranges are larger, so that there are never many more than 4,000.

shift: the size of a range as a power of 2.
size: how many documents a range has.
count: how many ranges there are.
alive: a byte for each document, 1 when it counts.
last: the highest number of a document.
"
Class {
	#name : 'TextRanges',
	#superclass : 'Object',
	#instVars : [
		'shift',
		'size',
		'count',
		'alive',
		'last'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextRanges class >> to: anInteger alive: aByteArray [
	"anInteger is the highest number of a document."

	| shift |
	shift := 6.
	[ (anInteger bitShift: shift negated) > 4096 ] whileTrue: [ shift := shift + 1 ].
	^ self to: anInteger alive: aByteArray shift: shift
]

{ #category : 'instance creation' }
TextRanges class >> to: anInteger alive: aByteArray shift: aShift [
	"A range has 2 raisedTo: aShift documents, and never fewer than the ranges in TextBlocks."

	^ self new setLast: anInteger alive: aByteArray shift: aShift
]

{ #category : 'accessing' }
TextRanges >> alive [

	^ alive
]

{ #category : 'accessing' }
TextRanges >> count [

	^ count
]

{ #category : 'accessing' }
TextRanges >> last [

	^ last
]

{ #category : 'accessing' }
TextRanges >> putAliveOf: aRange in: scores of: candidates [
	"Give the score 0 to each document of a range that is alive, and nil to the others. When candidates is not nil, only the documents that are not nil in it count."

	| start |
	start := self startOf: aRange.
	1 to: size do: [ :place |
			| isHere |
			isHere := start + place <= last and: [
				          (alive at: start + place) = 1 and: [ candidates isNil or: [ (candidates at: place) isNotNil ] ] ].
			scores at: place put: (isHere ifTrue: [ 0.0 ]) ]
]

{ #category : 'accessing' }
TextRanges >> rangeOf: aDocument [

	^ (aDocument - 1 bitShift: shift negated) + 1
]

{ #category : 'initialization' }
TextRanges >> setLast: anInteger alive: aByteArray shift: aShift [

	last := anInteger.
	alive := aByteArray.
	shift := aShift.
	size := 1 bitShift: shift.
	count := last + size - 1 bitShift: shift negated
]

{ #category : 'accessing' }
TextRanges >> size [

	^ size
]

{ #category : 'accessing' }
TextRanges >> startOf: aRange [
	"Answer the number before the first document of a range."

	^ aRange - 1 * size
]
