"
I am what a phrase becomes in one field: at each place, the words that are good there.

```smalltalk
| pattern |
pattern := TextPattern new.
pattern add: (TextExactTerm string: 'state') at: 2; add: (TextExactTerm string: 'art') at: 5.
pattern offsets. ""#(0 3)""
pattern. ""a TextPattern(0: state, 3: art)""
```

positions: the places in the phrase, in their order.
slots: a collection of `TextTerm` for each of them.
"
Class {
	#name : 'TextPattern',
	#superclass : 'Object',
	#instVars : [
		'slots',
		'positions'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'adding' }
TextPattern >> add: aTerm at: aPosition [
	"The positions come in their order, or are there already."

	(positions isEmpty or: [ positions last < aPosition ]) ifTrue: [
			positions add: aPosition.
			slots add: (OrderedCollection with: aTerm).
			^ aTerm ].
	(slots at: (positions indexOf: aPosition)) in: [ :terms | (terms includes: aTerm) ifFalse: [ terms add: aTerm ] ].
	^ aTerm
]

{ #category : 'initialization' }
TextPattern >> initialize [

	super initialize.
	positions := OrderedCollection new.
	slots := OrderedCollection new
]

{ #category : 'testing' }
TextPattern >> isEmpty [

	^ positions isEmpty
]

{ #category : 'converting' }
TextPattern >> mergedWith: aPattern [
	"Answer a pattern where each place takes my terms, and those of aPattern, which has the same offsets."

	^ self copy in: [ :merged |
			  aPattern slots doWithIndex: [ :terms :index | terms do: [ :each | merged add: each at: (positions at: index) ] ].
			  merged ]
]

{ #category : 'accessing' }
TextPattern >> offsets [
	"Answer how far each place is from the first one."

	^ positions collect: [ :each | each - positions first ] as: Array
]

{ #category : 'copying' }
TextPattern >> postCopy [

	super postCopy.
	positions := positions copy.
	slots := slots collect: [ :each | each copy ]
]

{ #category : 'printing' }
TextPattern >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	self offsets with: slots do: [ :offset :terms |
			offset = 0 ifFalse: [ aStream nextPutAll: ', ' ].
			aStream
				print: offset;
				nextPutAll: ': '.
			terms do: [ :each | each writeOn: aStream ] separatedBy: [ aStream nextPut: $| ] ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
TextPattern >> slots [
	"Answer the terms of each place."

	^ slots
]
