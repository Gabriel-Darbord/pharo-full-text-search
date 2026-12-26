"
I find the words of one field in all the segments of a `TextDiskState`. I answer what a `TextTermTable` answers for an index in memory.

known: from a word to its `TextDiskPostings`, for the words that this search has asked for. So a word has one object only, by which a search knows it again.
"
Class {
	#name : 'TextDiskTerms',
	#superclass : 'Object',
	#instVars : [
		'state',
		'fieldNumber',
		'known'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskTerms class >> of: aDiskState field: anInteger [

	^ self new setState: aDiskState field: anInteger
]

{ #category : 'accessing' }
TextDiskTerms >> at: aString [
	"Answer the TextDiskPostings of a word, or nil."

	^ known at: aString ifAbsentPut: [ self find: aString ]
]

{ #category : 'private' }
TextDiskTerms >> find: aString [

	| bytes parts starts |
	bytes := TextTermBytes of: aString.
	parts := OrderedCollection new.
	starts := OrderedCollection new.
	state segments with: state starts do: [ :segment :start |
			((segment fieldAt: fieldNumber) postingsOf: bytes) ifNotNil: [ :postings |
					parts add: postings.
					starts add: start ] ].
	parts ifEmpty: [ ^ nil ].
	^ TextDiskPostings
		  term: aString
		  parts: parts asArray
		  starts: starts asArray
		  in: state
]

{ #category : 'private' }
TextDiskTerms >> postingsOfAll: words [
	"words goes from the bytes of a word to an association for each segment that has it, from the postings to the number before its first document. Answer the TextDiskPostings in the order of the words."

	^ (words keys asArray sort: [ :one :other | TextTermBytes is: one before: other ]) collect: [ :bytes |
			  | term |
			  term := TextTermBytes stringOf: bytes.
			  known at: term ifAbsentPut: [
					  | found |
					  found := words at: bytes.
					  TextDiskPostings
						  term: term
						  parts: (found collect: [ :each | each key ] as: Array)
						  starts: (found collect: [ :each | each value ] as: Array)
						  in: state ] ]
]

{ #category : 'initialization' }
TextDiskTerms >> setState: aDiskState field: anInteger [

	state := aDiskState.
	fieldNumber := anInteger.
	known := Dictionary new
]

{ #category : 'accessing' }
TextDiskTerms >> startingWith: aString [
	"Answer the postings of the words that start with aString, in their order."

	| bytes words |
	bytes := TextTermBytes of: aString.
	words := Dictionary new.
	state segments with: state starts do: [ :segment :start |
			| cursor |
			cursor := (segment fieldAt: fieldNumber) termsFrom: bytes.
			[ cursor atEnd not and: [ cursor startsWith: bytes ] ] whileTrue: [
					(words at: cursor bytes ifAbsentPut: [ OrderedCollection new ]) add: cursor postings -> start.
					cursor next ] ].
	^ self postingsOfAll: words
]

{ #category : 'enumerating' }
TextDiskTerms >> walkWith: aNearWalk during: aSearch do: aBlock [
	"Each segment has its own order of the words, so I walk through them one after the other. Then I evaluate aBlock with the postings of each word that is near, and its distance, in the order of the words."

	| words distances |
	words := Dictionary new.
	distances := Dictionary new.
	state segments with: state starts do: [ :segment :start |
			| cursor count |
			cursor := (segment fieldAt: fieldNumber) terms.
			count := 0.
			aNearWalk restart.
			[ cursor atEnd ] whileFalse: [
					(count := count + 1) \\ 1000 = 0 ifTrue: [ aSearch checkTime ].
					(cursor canHaveSizeFrom: aNearWalk smallestSize to: aNearWalk largestSize) ifTrue: [
							(aNearWalk distanceTo: cursor term) ifNotNil: [ :distance |
									| bytes |
									bytes := cursor bytes.
									distances at: bytes put: distance.
									(words at: bytes ifAbsentPut: [ OrderedCollection new ]) add: cursor postings -> start ] ].
					cursor next ] ].
	(self postingsOfAll: words) do: [ :each | aBlock value: each value: (distances at: (TextTermBytes of: each term)) ]
]
