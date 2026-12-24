"
I find the longest of several strings at a place of a word. Snowball calls it an among. I am a node of a tree, and each character leads to another node.

```smalltalk
| among |
among := SnowballAmong strings: #( #( 'ing' 1 ) #( 'ed' 2 ) ) backward: true.
among childAt: $g. ""a SnowballAmong""
```

Each string comes with a number above 0 that says what to do when it is found, and maybe with the selector of a condition. When the condition is not true, the next shorter string counts.

characters: the characters that lead on, in a string.
children: the nodes they lead to.
result: the number of the string that ends here, or nil.
condition: a selector for the stemmer, or nil.
"
Class {
	#name : 'SnowballAmong',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'children',
		'result',
		'condition'
	],
	#category : 'FullTextSearch-Stemmers-Runtime',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Runtime'
}

{ #category : 'instance creation' }
SnowballAmong class >> strings: anArray backward: aBoolean [
	"Each element is an array with a string, its result and, when there is one, its condition. When aBoolean is true, the strings are read from their end."

	| root |
	root := self new.
	anArray do: [ :each |
			root
				addString: (aBoolean
						 ifTrue: [ each first reversed ]
						 ifFalse: [ each first ])
				result: each second
				condition: (each at: 3 ifAbsent: nil) ].
	^ root
]

{ #category : 'private' }
SnowballAmong >> addChildAt: aCharacter [

	^ (self childAt: aCharacter) ifNil: [
			  | child |
			  child := self class new.
			  characters := characters copyWith: aCharacter.
			  children := children copyWith: child.
			  child ]
]

{ #category : 'initialization' }
SnowballAmong >> addString: aString result: anInteger condition: aSelector [

	| node |
	node := self.
	aString do: [ :each | node := node addChildAt: each ].
	node setResult: anInteger condition: aSelector
]

{ #category : 'accessing' }
SnowballAmong >> childAt: aCharacter [
	"Answer the node that aCharacter leads to, or nil."

	1 to: characters size do: [ :index | (characters at: index) == aCharacter ifTrue: [ ^ children at: index ] ].
	^ nil
]

{ #category : 'accessing' }
SnowballAmong >> condition [

	^ condition
]

{ #category : 'initialization' }
SnowballAmong >> initialize [

	super initialize.
	characters := ''.
	children := #(  )
]

{ #category : 'accessing' }
SnowballAmong >> result [

	^ result
]

{ #category : 'initialization' }
SnowballAmong >> setResult: anInteger condition: aSelector [

	result := anInteger.
	condition := aSelector
]
