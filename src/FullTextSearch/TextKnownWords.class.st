"
I remember what an analyzer made of the words that it has seen. The same words come again and again, so most of the work of a `TextAnalyzer` is to look here.

```smalltalk
| known |
known := TextKnownWords new.
known at: 'fonts' put: 'font'.
known in: 'old fonts' from: 5 to: 9. ""'font'""
known in: 'old fonts' from: 1 to: 3. ""nil""
```

I take the place of a word in a text, and copy nothing to look for it.

Several processes can share me, and a look needs no mutex. This is right for these reasons. A process reads the table once and stays with it. In a table, a free place is filled once and never changes again. The value is written before its word, so who finds the word finds its value. When a table is full, another one takes its place, and nobody writes in the old one. So the worst that can happen is that a word that has just come is not found.

I do not grow for ever. When I have `maximumSize` words, they become the older ones, and I start again. An older word that is asked for is taken over, so the common words stay.

table: an array with a word, its value, the next word, and so on. A word is at the place that its hash gives, or at the next free one.
older: the table before this one.
size: how many words are in the table.
maximumSize: how many it can take.
mutex: one process at a time writes.
"
Class {
	#name : 'TextKnownWords',
	#superclass : 'Object',
	#instVars : [
		'table',
		'older',
		'size',
		'maximumSize',
		'mutex'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
TextKnownWords >> at: aString put: anObject [
	"Another process can have put the word before. What it put is the same."

	mutex critical: [
			| index |
			size < maximumSize ifFalse: [ self startAgain ].
			size * 3 > table size ifTrue: [ self grow ].
			index := self indexOf: aString in: table.
			(table at: index) ifNil: [
					table
						at: index + 1 put: anObject;
						at: index put: aString.
					size := size + 1 ] ].
	^ anObject
]

{ #category : 'private' }
TextKnownWords >> grow [
	"Others can read the old table until the new one is ready."

	| new |
	new := self newTableOf: table size.
	1 to: table size by: 2 do: [ :old |
			(table at: old) ifNotNil: [ :word |
					| index |
					index := self indexOf: word in: new.
					new
						at: index put: word;
						at: index + 1 put: (table at: old + 1) ] ].
	table := new
]

{ #category : 'private' }
TextKnownWords >> hashOf: aString from: start to: stop [

	| hash |
	hash := stop - start.
	start to: stop do: [ :index | hash := hash * 31 + (aString at: index) asInteger bitAnd: 16r3FFFFFFF ].
	^ hash bitXor: (hash bitShift: -15)
]

{ #category : 'accessing' }
TextKnownWords >> in: aString from: start to: stop [
	"Answer the value of the word at this place of a text, or nil when I do not know it."

	| hash value |
	hash := self hashOf: aString from: start to: stop.
	(self
		 valueIn: table
		 of: aString
		 from: start
		 to: stop
		 hash: hash) ifNotNil: [ :known | ^ known ].
	value := self
		         valueIn: older
		         of: aString
		         from: start
		         to: stop
		         hash: hash.
	value ifNotNil: [ self at: (aString copyFrom: start to: stop) put: value ].
	^ value
]

{ #category : 'private' }
TextKnownWords >> indexOf: aString in: anArray [
	"Answer where the word is in the table, or the free place for it."

	| mask place word |
	mask := anArray size // 2 - 1.
	place := (self hashOf: aString from: 1 to: aString size) bitAnd: mask.
	[
		word := anArray at: place * 2 + 1.
		word isNil or: [
				self
					is: word
					in: aString
					from: 1
					to: aString size ] ] whileFalse: [ place := place + 1 bitAnd: mask ].
	^ place * 2 + 1
]

{ #category : 'initialization' }
TextKnownWords >> initialize [

	super initialize.
	mutex := Mutex new.
	self maximumSize: 10000
]

{ #category : 'private' }
TextKnownWords >> is: aWord in: aString from: start to: stop [

	| offset |
	aWord size = (stop - start + 1) ifFalse: [ ^ false ].
	offset := start - 1.
	1 to: aWord size do: [ :index | (aWord at: index) == (aString at: offset + index) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
TextKnownWords >> maximumSize: anInteger [
	"Forget all the words, and take this many before the first ones become older."

	maximumSize := anInteger.
	size := 0.
	table := older := self newTableOf: 64
]

{ #category : 'private' }
TextKnownWords >> newTableOf: anInteger [
	"The number of places is a power of 2."

	^ Array new: anInteger * 2
]

{ #category : 'printing' }
TextKnownWords >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: size;
		nextPutAll: ' words)'
]

{ #category : 'accessing' }
TextKnownWords >> size [
	"Answer how many words I have, without the older ones."

	^ size
]

{ #category : 'private' }
TextKnownWords >> startAgain [
	"The two assignments follow each other, so nobody sees one without the other."

	| new |
	new := self newTableOf: table size // 2.
	older := table.
	table := new.
	size := 0
]

{ #category : 'private' }
TextKnownWords >> valueIn: anArray of: aString from: start to: stop hash: anInteger [
	"Another process can fill anArray meanwhile. It writes the value before the word, so the value of a word that I see is there."

	| mask place word |
	mask := anArray size // 2 - 1.
	place := anInteger bitAnd: mask.
	[
		word := anArray at: place * 2 + 1.
		word ifNil: [ ^ nil ].
		self
			is: word
			in: aString
			from: start
			to: stop ] whileFalse: [ place := place + 1 bitAnd: mask ].
	^ anArray at: place * 2 + 2
]
