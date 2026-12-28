"
I hold the words of a field, each with its `TextPostings`.

```smalltalk
| terms |
terms := TextTermTable new.
#( 'fold' 'font' 'fonts' 'form' ) do: [ :each | terms postingsFor: each ].
(terms at: 'font') term. ""'font'""
(terms at: 'foo'). ""nil""
(terms startingWith: 'font') collect: [ :each | each term ]. ""#('font' 'fonts')""
```

I am a hash table with one array, as the postings know their word. The words are also kept in the order of their code points, for a search by the start of a word or for a word that is nearly right. New words wait in a list, and are put in order when somebody asks.

array: the postings, at the place that the hash of the word gives, or the next free one.
size: how many there are.
sorted: the postings in the order of their words.
recent: those that are not in `sorted` yet.
"
Class {
	#name : 'TextTermTable',
	#superclass : 'Object',
	#instVars : [
		'array',
		'size',
		'sorted',
		'recent'
	],
	#classInstVars : [
		'byteOrder',
		'equalAnswer'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'private' }
TextTermTable class >> byteOrder [

	^ byteOrder ifNil: [ byteOrder := (0 to: 255) as: ByteArray ]
]

{ #category : 'private' }
TextTermTable class >> equalAnswer [
	"What the primitive answers for two equal strings depends on the version of Pharo."

	^ equalAnswer ifNil: [ equalAnswer := ByteString compare: 'a' with: 'a' collated: self byteOrder ]
]

{ #category : 'comparing' }
TextTermTable class >> is: aString before: anotherString [
	"Compare the code points. The messages of String that compare look at the letters in other ways."

	(aString isWideString or: [ anotherString isWideString ]) ifFalse: [
		^ (ByteString compare: aString with: anotherString collated: self byteOrder) < self equalAnswer ].
	1 to: (aString size min: anotherString size) do: [ :index |
			| one other |
			one := (aString at: index) asInteger.
			other := (anotherString at: index) asInteger.
			one = other ifFalse: [ ^ one < other ] ].
	^ aString size < anotherString size
]

{ #category : 'adding' }
TextTermTable >> add: aPostings [
	"The word of aPostings is not in me."

	^ self add: aPostings at: (self indexOf: aPostings term)
]

{ #category : 'private' }
TextTermTable >> add: aPostings at: anIndex [

	array at: anIndex put: aPostings.
	recent add: aPostings.
	size := size + 1.
	size * 3 > (array size * 2) ifTrue: [ self grow ].
	^ aPostings
]

{ #category : 'accessing' }
TextTermTable >> at: aString [
	"Answer the postings of aString, or nil."

	^ array at: (self indexOf: aString)
]

{ #category : 'enumerating' }
TextTermTable >> do: aBlock [
	"Evaluate aBlock with the postings, in no special order."

	array do: [ :each | each ifNotNil: [ aBlock value: each ] ]
]

{ #category : 'private' }
TextTermTable >> firstIndexIn: postings notBefore: aString [

	| low high |
	low := 1.
	high := postings size + 1.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(self class is: (postings at: middle) term before: aString)
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'private' }
TextTermTable >> grow [

	| old |
	old := array.
	array := Array new: old size * 2.
	old do: [ :each | each ifNotNil: [ array at: (self indexOf: each term) put: each ] ]
]

{ #category : 'private' }
TextTermTable >> indexOf: aString [
	"Answer where aString is, or the free place for it. The size of the array is a power of 2."

	| mask index postings |
	mask := array size - 1.
	index := (aString hash bitAnd: mask) + 1.
	[ (postings := array at: index) isNil or: [ postings term == aString or: [ postings term = aString ] ] ] whileFalse: [
		index := (index bitAnd: mask) + 1 ].
	^ index
]

{ #category : 'initialization' }
TextTermTable >> initialize [

	super initialize.
	array := Array new: 32.
	size := 0.
	sorted := #(  ).
	recent := OrderedCollection new
]

{ #category : 'private' }
TextTermTable >> merge: some with: others [

	| merged one other |
	merged := Array new: some size + others size.
	one := other := 1.
	1 to: merged size do: [ :index |
			(other > others size or: [ one <= some size and: [ self class is: (some at: one) term before: (others at: other) term ] ])
				ifTrue: [
						merged at: index put: (some at: one).
						one := one + 1 ]
				ifFalse: [
						merged at: index put: (others at: other).
						other := other + 1 ] ].
	^ merged
]

{ #category : 'adding' }
TextTermTable >> postingsFor: aString [
	"Answer the postings of aString. Make them when the word is new."

	| index |
	index := self indexOf: aString.
	^ (array at: index) ifNil: [ self add: (TextPostings new term: aString) at: index ]
]

{ #category : 'storing' }
TextTermTable >> readFrom: aReader [

	self setSorted: (aReader readAll: [
				 TextPostings new
					 readFrom: aReader;
					 yourself ])
]

{ #category : 'converting' }
TextTermTable >> renumbered: numbers [
	"Answer the same table with the new number of each document. The words of dead documents are left out. The new table has its size from the start: the words come in the order of their hashes, and in a table that is too small they would all wait at the same places."

	| kept terms |
	kept := OrderedCollection new.
	self do: [ :each |
			| postings |
			postings := each renumbered: numbers.
			postings isEmpty ifFalse: [ kept add: postings ] ].
	terms := self class new.
	terms reserve: kept size.
	kept do: [ :each | terms add: each ].
	^ terms
]

{ #category : 'private' }
TextTermTable >> reserve: anInteger [
	"I am empty. Make the array large enough for so many words."

	array := Array new: (anInteger * 2 max: 32) asLargerPowerOfTwo
]

{ #category : 'initialization' }
TextTermTable >> setSorted: anArray [
	"anArray has postings in the order of their words, each word once."

	self reserve: anArray size.
	anArray do: [ :each | array at: (self indexOf: each term) put: each ].
	size := anArray size.
	sorted := anArray
]

{ #category : 'accessing' }
TextTermTable >> size [

	^ size
]

{ #category : 'accessing' }
TextTermTable >> sorted [
	"Answer the postings in the order of their words. A process that is stopped in the middle leaves me as I was."

	| news merged empty |
	recent isEmpty ifTrue: [ ^ sorted ].
	news := recent asArray sort: [ :one :other | self class is: one term before: other term ].
	merged := sorted isEmpty
		          ifTrue: [ news ]
		          ifFalse: [ self merge: sorted with: news ].
	empty := OrderedCollection new.
	sorted := merged.
	recent := empty.
	^ merged
]

{ #category : 'accessing' }
TextTermTable >> startingWith: aString [
	"Answer the postings of the words that start with aString, in their order."

	| postings low high |
	postings := self sorted.
	low := self firstIndexIn: postings notBefore: aString.
	high := low.
	[ high <= postings size and: [ (postings at: high) term beginsWith: aString ] ] whileTrue: [ high := high + 1 ].
	^ postings copyFrom: low to: high - 1
]

{ #category : 'adding' }
TextTermTable >> trim [

	self do: [ :each | each trim ]
]

{ #category : 'enumerating' }
TextTermTable >> walkWith: aNearWalk during: aSearch do: aBlock [
	"Evaluate aBlock with the postings of each word that is near, and how many changes there are. They come in the order of the words."

	self sorted doWithIndex: [ :postings :count |
			count \\ 1000 = 0 ifTrue: [ aSearch checkTime ].
			(aNearWalk distanceTo: postings term) ifNotNil: [ :changes | aBlock value: postings value: changes ] ]
]

{ #category : 'storing' }
TextTermTable >> writeOn: aWriter [

	aWriter writeAll: self sorted do: [ :each | each writeOn: aWriter ]
]
