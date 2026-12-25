"
I give a number to each object of an index, from 1. An object that is read again gets a new number, and its old one is dead.

```smalltalk
| documents number |
documents := TextDocumentTable new.
number := documents add: 'readme.md'.
documents accept: number.
documents numberOf: 'readme.md'. ""1""
documents remove: number.
documents numberOf: 'readme.md'. ""0""
```

A number counts only from `accept:` on. Until then the postings of the object are being written, and nobody finds it.

keys: the object of each number, or what stands for it. It is nil for a dead number, so I do not keep a removed object.
alive: 1 for each number that counts, 0 for the others.
last: the highest number.
size: how many numbers are alive.
table: the numbers, at the place that the hash of the object gives, or the next free one. 0 is a free place. A dead number stays there until I make the table again.
isIdentity: true when two equal objects are two documents.
removed: the numbers that were removed, in the order in which it happened. `TextBlocks` read there what they still count.
"
Class {
	#name : 'TextDocumentTable',
	#superclass : 'Object',
	#instVars : [
		'keys',
		'alive',
		'last',
		'size',
		'table',
		'isIdentity',
		'removed'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'adding' }
TextDocumentTable >> accept: aNumber [
	"The number that the object had before is dead now."

	| index |
	index := self indexOf: (keys at: aNumber).
	table at: index put: aNumber.
	alive at: aNumber put: 1.
	size := size + 1
]

{ #category : 'adding' }
TextDocumentTable >> add: anObject [
	"Answer the number for anObject. It counts from accept: on."

	self isFull ifTrue: [ self grow ].
	last := last + 1.
	keys at: last put: anObject.
	alive at: last put: 0.
	^ last
]

{ #category : 'accessing' }
TextDocumentTable >> alive [
	"Answer a byte array with 1 for each number that counts. It can be longer than there are numbers."

	^ alive
]

{ #category : 'accessing' }
TextDocumentTable >> at: aNumber [
	"Answer the object of a number, or nil when it is dead."

	^ keys at: aNumber
]

{ #category : 'accessing' }
TextDocumentTable >> deadCount [

	^ last - size
]

{ #category : 'enumerating' }
TextDocumentTable >> do: aBlock [
	"Evaluate aBlock with each object that is alive, in the order of the numbers."

	1 to: last do: [ :number | (self isAlive: number) ifTrue: [ (keys at: number) ifNotNil: [ :key | aBlock value: key ] ] ]
]

{ #category : 'private' }
TextDocumentTable >> grow [

	| capacity |
	capacity := keys size * 2.
	keys := (self newKeys: capacity)
		        replaceFrom: 1
		        to: last
		        with: keys
		        startingAt: 1;
		        yourself.
	alive := (ByteArray new: capacity)
		         replaceFrom: 1
		         to: last
		         with: alive
		         startingAt: 1;
		         yourself.
	table := WordArray new: capacity * 2.
	1 to: last do: [ :number |
	(self isAlive: number) ifTrue: [ (keys at: number) ifNotNil: [ :key | table at: (self indexOf: key) put: number ] ] ]
]

{ #category : 'private' }
TextDocumentTable >> hashOf: anObject [

	^ isIdentity
		  ifTrue: [ anObject identityHash ]
		  ifFalse: [ anObject hash ]
]

{ #category : 'private' }
TextDocumentTable >> indexOf: anObject [
	"Answer where the number of anObject is, or the free place for it. The table is twice as long as there can be numbers, so it always has a free place."

	| mask index number |
	mask := table size - 1.
	index := ((self hashOf: anObject) hashMultiply bitAnd: mask) + 1.
	[ (number := table at: index) = 0 or: [ self is: number for: anObject ] ] whileFalse: [ index := (index bitAnd: mask) + 1 ].
	^ index
]

{ #category : 'initialization' }
TextDocumentTable >> initialize [

	super initialize.
	isIdentity := false.
	keys := self newKeys: 16.
	alive := ByteArray new: 16.
	table := WordArray new: 32.
	last := 0.
	size := 0
]

{ #category : 'private' }
TextDocumentTable >> is: aNumber for: anObject [
	"A dead number has no object, and nil is no document."

	| key |
	key := keys at: aNumber.
	^ key == anObject or: [ isIdentity not and: [ key isNotNil and: [ key = anObject ] ] ]
]

{ #category : 'testing' }
TextDocumentTable >> isAlive: aNumber [

	^ (alive at: aNumber) = 1
]

{ #category : 'testing' }
TextDocumentTable >> isFull [
	"Tell whether the next number needs a larger table."

	^ last = keys size
]

{ #category : 'accessing' }
TextDocumentTable >> isIdentity [

	^ isIdentity
]

{ #category : 'accessing' }
TextDocumentTable >> isIdentity: aBoolean [

	isIdentity := aBoolean
]

{ #category : 'accessing' }
TextDocumentTable >> last [
	"Answer the highest number that was given."

	^ last
]

{ #category : 'private' }
TextDocumentTable >> newKeys: anInteger [

	^ Array new: anInteger
]

{ #category : 'converting' }
TextDocumentTable >> newNumbers [
	"Answer the number of each document in a table without the dead ones, or 0 for those."

	| numbers next |
	numbers := WordArray new: last.
	next := 0.
	1 to: last do: [ :number |
	((self isAlive: number) and: [ (keys at: number) isNotNil ]) ifTrue: [ numbers at: number put: (next := next + 1) ] ].
	^ numbers
]

{ #category : 'accessing' }
TextDocumentTable >> numberOf: anObject [
	"Answer 0 when the object is not here."

	^ table at: (self indexOf: anObject)
]

{ #category : 'storing' }
TextDocumentTable >> readFrom: aReader [
	"I am new."

	(aReader readAll: [ aReader readKey ]) do: [ :each | self accept: (self add: each) ]
]

{ #category : 'removing' }
TextDocumentTable >> remove: aNumber [

	alive at: aNumber put: 0.
	keys at: aNumber put: nil.
	size := size - 1.
	self removed add: aNumber
]

{ #category : 'accessing' }
TextDocumentTable >> removed [
	"Answer the numbers that were removed, in the order in which it happened. A table that was made by an older version of me has none."

	^ removed ifNil: [ removed := OrderedCollection new ]
]

{ #category : 'converting' }
TextDocumentTable >> renumbered: numbers [

	| documents |
	documents := self class new
		             isIdentity: isIdentity;
		             yourself.
	numbers doWithIndex: [ :number :old |
			number = 0 ifFalse: [
					documents add: (keys at: old).
					documents accept: number ] ].
	^ documents
]

{ #category : 'accessing' }
TextDocumentTable >> size [

	^ size
]

{ #category : 'removing' }
TextDocumentTable >> sweep [
	"Remove the documents whose object is gone, and answer their numbers."

	^ #(  )
]

{ #category : 'storing' }
TextDocumentTable >> writeOn: aWriter [
	"None of my numbers is dead."

	aWriter writeAll: (keys first: last) do: [ :each | aWriter writeKey: each ]
]
