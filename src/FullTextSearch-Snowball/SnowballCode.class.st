"
I am the Pharo code of one Snowball command. A command does something, and then signals true or false. So I am some statements, and an expression that answers the signal.

```smalltalk
| code |
code := (SnowballCode test: 'self next') then: (SnowballCode statement: 'sliceEnd := cursor').
code source. ""'^ (self next) and: [ sliceEnd := cursor. true ]'""
```

statements: a collection of strings.
test: a string, or nil when the command always signals true.
"
Class {
	#name : 'SnowballCode',
	#superclass : 'Object',
	#instVars : [
		'statements',
		'test'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'instance creation' }
SnowballCode class >> failure [

	^ self test: 'false'
]

{ #category : 'instance creation' }
SnowballCode class >> nothing [

	^ self statements: #(  ) test: nil
]

{ #category : 'instance creation' }
SnowballCode class >> statement: aString [

	^ self statements: { aString } test: nil
]

{ #category : 'instance creation' }
SnowballCode class >> statements: aCollection test: aString [

	^ self new setStatements: aCollection asArray test: aString
]

{ #category : 'instance creation' }
SnowballCode class >> test: aString [

	^ self statements: #(  ) test: aString
]

{ #category : 'testing' }
SnowballCode >> alwaysFails [

	^ test = 'false'
]

{ #category : 'testing' }
SnowballCode >> alwaysSucceeds [

	^ test isNil
]

{ #category : 'converting' }
SnowballCode >> body [
	"Answer what to write in a block that answers my signal."

	^ '. ' join: (statements copyWith: (test ifNil: [ 'true' ]))
]

{ #category : 'testing' }
SnowballCode >> doesNothing [

	^ test isNil and: [ statements isEmpty ]
]

{ #category : 'combining' }
SnowballCode >> else: aCode [
	"Answer the code that goes on with aCode when I signal false."

	test ifNil: [ ^ self ].
	^ self class
		  statements: statements
		  test: (String streamContents: [ :stream | stream << '(' << test << ') or: [ ' << aCode body << ' ]' ])
]

{ #category : 'initialization' }
SnowballCode >> setStatements: aCollection test: aString [

	statements := aCollection.
	test := aString
]

{ #category : 'converting' }
SnowballCode >> source [
	"Answer what to write in a method that answers my signal."

	^ '. ' join: (statements copyWith: '^ ' , (test ifNil: [ 'true' ]))
]

{ #category : 'accessing' }
SnowballCode >> statements [

	^ statements
]

{ #category : 'accessing' }
SnowballCode >> test [

	^ test
]

{ #category : 'combining' }
SnowballCode >> then: aCode [
	"Answer the code that goes on with aCode when I signal true."

	(self alwaysFails or: [ aCode doesNothing ]) ifTrue: [ ^ self ].
	^ self class statements: (test ifNil: [ statements , aCode statements ] ifNotNil: [ statements ]) test: (test
			   ifNil: [ aCode test ]
			   ifNotNil: [ String streamContents: [ :stream | stream << '(' << test << ') and: [ ' << aCode body << ' ]' ] ])
]

{ #category : 'combining' }
SnowballCode >> withoutSignal [
	"Answer code that does the same and always signals true."

	^ self class
		  statements: ((self alwaysSucceeds or: [ self alwaysFails ])
				   ifTrue: [ statements ]
				   ifFalse: [ statements copyWith: test ])
		  test: nil
]
