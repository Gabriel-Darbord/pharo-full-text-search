"
I am the answer to a question: the hits, the best first.

```smalltalk
| index answer |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'fonts, fonts' 'a font' 'letters' ).
answer := index search: 'fonts' limit: 1.
answer size -> answer total. ""1->2""
answer first object. ""'fonts, fonts'""
((index search: 'fonts') page: 2 size: 1) first object. ""'old fonts'""
```

I am a collection of `TextHit`. Those with the same score are in the order in which the index read them. I do not change when the index does: I keep the objects that were found, or their keys.

These messages look at all the documents that were found, also when there is a limit:

- `total`: how many there are;
- `where:`: the answer with only some of the objects;
- `sortedBy:`: the answer in the order of something else;
- `countsBy:`: how many objects there are for each value of a property.

```smalltalk
| index answer |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
answer := index search: 'fonts'.
(answer countsBy: [ :text | text size ]). ""{9->2. 5->1}""
((answer sortedBy: [ :text | text ]) collect: [ :hit | hit object ]). ""#('fonts' 'new fonts' 'old fonts')""
((answer where: [ :text | text beginsWith: 'new' ]) collect: [ :hit | hit object ]). ""#('new fonts')""
```

keys, scores: the documents that were found, in the order of the index.
order, orderedSize: the numbers of the best ones, and how many of them are known until now. The rest is put in order when somebody asks.
limit: how many hits I show, or nil for all.
"
Class {
	#name : 'TextAnswer',
	#superclass : 'SequenceableCollection',
	#instVars : [
		'index',
		'query',
		'keys',
		'scores',
		'order',
		'orderedSize',
		'limit'
	],
	#category : 'FullTextSearch-Answer',
	#package : 'FullTextSearch',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
TextAnswer class >> index: anIndex query: aQuery keys: anArray scores: anotherArray limit: anInteger [

	^ self basicNew initialize
		  setIndex: anIndex
		  query: aQuery
		  keys: anArray
		  scores: anotherArray
		  limit: anInteger
]

{ #category : 'private' }
TextAnswer >> allInOrder [
	"Answer the numbers of all the documents, the best first."

	self orderUpTo: keys size.
	^ order
]

{ #category : 'accessing' }
TextAnswer >> at: anInteger [
	"Answer the hit at this rank."

	(anInteger between: 1 and: self size) ifFalse: [ ^ self errorSubscriptBounds: anInteger ].
	^ self hitAt: anInteger
]

{ #category : 'private' }
TextAnswer >> best: anInteger [
	"Answer the numbers of the best documents in their order. When twice as many wait, the worse half goes away, and from then on a document must be better than the last one that is left."

	| waiting threshold |
	waiting := OrderedCollection new: anInteger * 2.
	threshold := -1.
	scores doWithIndex: [ :score :number |
			score > threshold ifTrue: [
					waiting addLast: number.
					waiting size = (anInteger * 2) ifTrue: [
							waiting := (self best: anInteger of: waiting) asOrderedCollection.
							threshold := scores at: waiting last ] ] ].
	^ self best: anInteger of: waiting
]

{ #category : 'private' }
TextAnswer >> best: anInteger of: aCollection [

	^ (aCollection asArray sort: [ :one :other | self is: one before: other ]) first: (anInteger min: aCollection size)
]

{ #category : 'private' }
TextAnswer >> compare: anObject with: anotherObject by: aFunction [
	"Answer a number under 0 when anObject comes first. nil comes after the others."

	anObject ifNil: [ ^ anotherObject ifNil: [ 0 ] ifNotNil: [ 1 ] ].
	anotherObject ifNil: [ ^ -1 ].
	^ aFunction collate: anObject with: anotherObject
]

{ #category : 'counting' }
TextAnswer >> countsBy: aBlock [
	"Answer an array of associations from each value that aBlock answers for an object, to how many objects have it. The highest number comes first. nil is not counted."

	| counts values |
	counts := Dictionary new.
	values := OrderedCollection new.
	self allInOrder do: [ :number |
			(index objectOfKey: (keys at: number)) ifNotNil: [ :object |
					(aBlock value: object) ifNotNil: [ :value |
						(counts at: value ifAbsentPut: [ values add: value -> 0 ]) in: [ :count | count value: count value + 1 ] ] ] ].
	^ self stableSort: values
]

{ #category : 'private' }
TextAnswer >> hitAt: anInteger [

	| number |
	self orderUpTo: anInteger.
	number := order at: anInteger.
	^ TextHit
		  index: index
		  query: query
		  key: (keys at: number)
		  score: (scores at: number)
]

{ #category : 'private' }
TextAnswer >> is: aNumber before: anotherNumber [
	"Of two documents with the same score, the one that was read first comes first."

	| one other |
	one := scores at: aNumber.
	other := scores at: anotherNumber.
	^ one > other or: [ one = other and: [ aNumber <= anotherNumber ] ]
]

{ #category : 'private' }
TextAnswer >> orderUpTo: anInteger [
	"To put all the documents in order takes time, and most people look at the first ones only."

	| wanted |
	anInteger <= orderedSize ifTrue: [ ^ self ].
	wanted := anInteger * 2 max: 50.
	order := wanted * 4 >= keys size
		         ifTrue: [ (1 to: keys size) asArray sort: [ :one :other | self is: one before: other ] ]
		         ifFalse: [ self best: wanted ].
	orderedSize := order size
]

{ #category : 'accessing' }
TextAnswer >> page: anInteger size: aSize [
	"Answer an array with the hits of a page, from 1. A page after the last one is empty. The limit plays no part."

	| first |
	first := anInteger - 1 * aSize + 1 max: 1.
	^ (first to: (anInteger * aSize min: keys size)) collect: [ :each | self hitAt: each ]
]

{ #category : 'printing' }
TextAnswer >> printOn: aStream [

	aStream
		nextPutAll: 'a TextAnswer(';
		print: self size;
		nextPutAll: ' of ';
		print: self total;
		nextPutAll: ' hits for ';
		nextPutAll: query asString;
		nextPut: $)
]

{ #category : 'accessing' }
TextAnswer >> query [
	"Answer the TextQuery."

	^ query
]

{ #category : 'initialization' }
TextAnswer >> setIndex: anIndex query: aQuery keys: anArray scores: anotherArray limit: anInteger [

	index := anIndex.
	query := aQuery.
	keys := anArray.
	scores := anotherArray.
	limit := anInteger.
	order := #(  ).
	orderedSize := 0
]

{ #category : 'initialization' }
TextAnswer >> setOrder: anArray [

	order := anArray.
	orderedSize := anArray size
]

{ #category : 'accessing' }
TextAnswer >> size [
	"Answer how many hits I show."

	^ limit ifNil: [ keys size ] ifNotNil: [ limit min: keys size ]
]

{ #category : 'changing the answer' }
TextAnswer >> sortedBy: aBlock [
	"Answer the hits in the order of what aBlock answers for an object. A sort function such as [ :each | each size ] descending is also right. For the same value, the best answer comes first. An object that is gone is at the end."

	| function objects numbers ranks |
	function := aBlock asSortFunction.
	objects := keys collect: [ :each | index objectOfKey: each ].
	numbers := self allInOrder.
	ranks := Array new: keys size.
	numbers doWithIndex: [ :number :rank | ranks at: number put: rank ].
	numbers := numbers sorted: [ :one :other |
			           | comparison |
			           comparison := self compare: (objects at: one) with: (objects at: other) by: function.
			           comparison < 0 or: [ comparison = 0 and: [ (ranks at: one) <= (ranks at: other) ] ] ].
	^ (self class
		   index: index
		   query: query
		   keys: keys
		   scores: scores
		   limit: limit) setOrder: numbers
]

{ #category : 'private' }
TextAnswer >> species [

	^ Array
]

{ #category : 'private' }
TextAnswer >> stableSort: associations [
	"Values with the same number stay in their order."

	| ranks |
	ranks := IdentityDictionary new.
	associations doWithIndex: [ :each :rank | ranks at: each put: rank ].
	^ associations asArray sort: [ :one :other |
		  one value > other value or: [ one value = other value and: [ (ranks at: one) <= (ranks at: other) ] ] ]
]

{ #category : 'accessing' }
TextAnswer >> total [
	"Answer how many documents were found, also those after the limit."

	^ keys size
]

{ #category : 'changing the answer' }
TextAnswer >> where: aBlock [
	"Answer the hits whose object makes aBlock true. An object that is gone is left out."

	| numbers |
	numbers := (1 to: keys size) select: [ :each |
		           (index objectOfKey: (keys at: each)) ifNil: [ false ] ifNotNil: [ :object | aBlock value: object ] ].
	^ self class
		  index: index
		  query: query
		  keys: (numbers collect: [ :each | keys at: each ])
		  scores: (numbers collect: [ :each | scores at: each ])
		  limit: limit
]
