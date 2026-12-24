"
I am a name that a program in the Snowball language declares.

```smalltalk
(SnowballName named: 'Step_1a' kind: #routines) pharoName. ""'step1a'""
```

name: the name in the program.
kind: #routines, #externals, #integers, #booleans, #strings or #groupings.
pharoName: the selector or the variable that I become.
characters: the characters of a grouping, in a string.
"
Class {
	#name : 'SnowballName',
	#superclass : 'Object',
	#instVars : [
		'name',
		'kind',
		'pharoName',
		'characters'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'accessing' }
SnowballName class >> kinds [

	^ #( 'routines' 'externals' 'integers' 'booleans' 'strings' 'groupings' )
]

{ #category : 'instance creation' }
SnowballName class >> named: aString kind: aSymbol [

	^ self new setName: aString kind: aSymbol
]

{ #category : 'initialization' }
SnowballName >> avoid: aCollection [
	"Take another name when mine is in aCollection or belongs to SnowballStemmer."

	((aCollection includes: pharoName) or: [ self isReserved ]) ifTrue: [ pharoName := pharoName , self suffix ]
]

{ #category : 'accessing' }
SnowballName >> characters [

	^ characters
]

{ #category : 'accessing' }
SnowballName >> characters: aString [

	characters := aString
]

{ #category : 'accessing' }
SnowballName >> initialValue [

	self isInteger ifTrue: [ ^ '0' ].
	^ self isBoolean
		  ifTrue: [ 'false' ]
		  ifFalse: [ '''''' ]
]

{ #category : 'testing' }
SnowballName >> isBoolean [

	^ kind == #booleans
]

{ #category : 'testing' }
SnowballName >> isGrouping [

	^ kind == #groupings
]

{ #category : 'testing' }
SnowballName >> isInteger [

	^ kind == #integers
]

{ #category : 'private' }
SnowballName >> isReserved [

	self isVariable ifTrue: [ ^ SnowballStemmer allInstVarNames includes: pharoName ].
	^ kind ~~ #externals and: [ SnowballStemmer selectors includes: pharoName asSymbol ]
]

{ #category : 'testing' }
SnowballName >> isString [

	^ kind == #strings
]

{ #category : 'testing' }
SnowballName >> isVariable [

	^ self isInteger or: [ self isBoolean or: [ self isString ] ]
]

{ #category : 'accessing' }
SnowballName >> kind [

	^ kind
]

{ #category : 'accessing' }
SnowballName >> pharoName [

	^ pharoName
]

{ #category : 'private' }
SnowballName >> pharoNameOf: aString [

	| parts |
	parts := aString substrings: '_'.
	^ String streamContents: [ :stream |
			  stream nextPutAll: ((parts first allSatisfy: [ :each | each isLowercase not ])
					   ifTrue: [ parts first asLowercase ]
					   ifFalse: [ parts first uncapitalized ]).
			  parts allButFirstDo: [ :each | stream nextPutAll: each capitalized ] ]
]

{ #category : 'accessing' }
SnowballName >> selector [

	^ pharoName asSymbol
]

{ #category : 'initialization' }
SnowballName >> setName: aString kind: aSymbol [

	name := aString.
	kind := aSymbol.
	pharoName := self pharoNameOf: aString
]

{ #category : 'private' }
SnowballName >> suffix [

	self isGrouping ifTrue: [ ^ 'Letters' ].
	^ self isVariable
		  ifTrue: [ 'Value' ]
		  ifFalse: [ 'Routine' ]
]
