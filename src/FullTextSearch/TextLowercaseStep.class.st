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
	"A word in ASCII is quick. In Turkish, the I is not."

	| hasCapitals |
	hasCapitals := false.
	1 to: aString size do: [ :index |
			| codePoint |
			codePoint := (aString at: index) asInteger.
			codePoint < 128 ifFalse: [ ^ aString collect: [ :each | self lowercase: each ] ].
			(codePoint >= 65 and: [ codePoint <= 90 ]) ifTrue: [ hasCapitals := true ] ].
	hasCapitals ifFalse: [ ^ aString ].
	isTurkic ifTrue: [ ^ aString collect: [ :each | self lowercase: each ] ].
	^ self lowercaseASCII: aString copy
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

{ #category : 'private' }
TextLowercaseStep >> lowercaseASCII: aString [
	"Change aString."

	1 to: aString size do: [ :index |
			| codePoint |
			codePoint := (aString at: index) asInteger.
			(codePoint >= 65 and: [ codePoint <= 90 ]) ifTrue: [ aString at: index put: (Character value: codePoint + 32) ] ].
	^ aString
]

{ #category : 'accessing' }
TextLowercaseStep >> signature [

	^ isTurkic
		  ifTrue: [ super signature , '(turkic)' ]
		  ifFalse: [ super signature ]
]
