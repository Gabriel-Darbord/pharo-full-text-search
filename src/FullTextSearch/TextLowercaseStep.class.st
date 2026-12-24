"
I write a word in small letters.

```smalltalk
TextLowercaseStep new convert: 'ÉTÉ'. ""'été'""
(TextLowercaseStep new convert: 'ILIK') = 'ilik'. ""true""
```

In Turkish, the small letter of I has no dot. `TextLowercaseStep turkic` knows it.
"
Class {
	#name : 'TextLowercaseStep',
	#superclass : 'TextStep',
	#instVars : [
		'isTurkic'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextLowercaseStep class >> turkic [
	"Answer a step for Turkish and Azerbaijani, where the capital of a small i has a dot."

	^ self new
		  isTurkic: true;
		  yourself
]

{ #category : 'converting' }
TextLowercaseStep >> convert: aString [

	(aString allSatisfy: [ :each | each asInteger < 128 and: [ each isUppercase not ] ]) ifTrue: [ ^ aString ].
	^ aString collect: [ :each | self lowercase: each ]
]

{ #category : 'initialization' }
TextLowercaseStep >> initialize [

	super initialize.
	isTurkic := false
]

{ #category : 'accessing' }
TextLowercaseStep >> isTurkic: aBoolean [

	isTurkic := aBoolean
]

{ #category : 'private' }
TextLowercaseStep >> lowercase: aCharacter [
	"Pharo gives no small letter for the capital I with a dot."

	| codePoint |
	codePoint := aCharacter asInteger.
	codePoint = 16r130 ifTrue: [ ^ $i ].
	(isTurkic and: [ codePoint = 73 ]) ifTrue: [ ^ 16r131 asCharacter ].
	^ aCharacter asLowercase
]

{ #category : 'accessing' }
TextLowercaseStep >> signature [

	^ isTurkic
		  ifTrue: [ super signature , '(turkic)' ]
		  ifFalse: [ super signature ]
]
