"
I take the accents away, so that `ete` finds `été`. A few letters that have no accent for Unicode are changed too, such as `ø` and `ß`.

```smalltalk
TextFoldingStep new convert: 'été'. ""'ete'""
TextFoldingStep new convert: 'straße'. ""'strasse'""
```

Only the marks above and below a letter go away, and the vowel points of Hebrew and Arabic. The signs that are a part of the letters stay, such as those of Hindi and Japanese. The decompositions come from the project Collation.
"
Class {
	#name : 'TextFoldingStep',
	#superclass : 'TextStep',
	#classVars : [
		'Letters'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
TextFoldingStep class >> letters [
	"Answer what to write for the letters that Unicode does not take apart."

	^ Letters ifNil: [
			  Letters := {
				             (16rDF -> 'ss').
				             (16rE6 -> 'ae').
				             (16rF0 -> 'd').
				             (16rF8 -> 'o').
				             (16rFE -> 'th').
				             (16r111 -> 'd').
				             (16r127 -> 'h').
				             (16r131 -> 'i').
				             (16r142 -> 'l').
				             (16r153 -> 'oe').
				             (16r167 -> 't').
				             (16r3C2 -> (String with: 16r3C3 asCharacter)) }
				             collect: [ :each | each key asCharacter -> each value ]
				             as: Dictionary ]
]

{ #category : 'initialization' }
TextFoldingStep class >> resetLetters [

	Letters := nil
]

{ #category : 'converting' }
TextFoldingStep >> convert: aString [
	"A word that is made of nothing but marks is left out."

	1 to: aString size do: [ :index | (aString at: index) asInteger < 128 ifFalse: [ ^ (self foldAll: aString) ifEmpty: [ nil ] ] ].
	^ aString
]

{ #category : 'private' }
TextFoldingStep >> fold: aCharacter [

	(self keepsMarks: aCharacter) ifTrue: [ ^ aCharacter asString ].
	^ self class letters
		  at: aCharacter
		  ifAbsent: [ (TextCompositionStep decompositionOf: aCharacter) reject: [ :each | self isAccent: each ] ]
]

{ #category : 'private' }
TextFoldingStep >> foldAll: aString [

	^ String streamContents: [ :stream | aString do: [ :each | stream nextPutAll: (self fold: each) ] ]
]

{ #category : 'testing' }
TextFoldingStep >> isAccent: aCharacter [
	"The classes from 10 to 35 are the vowel points of Hebrew and Arabic. From 200, a class tells the place around the letter."

	| markClass |
	markClass := TextCompositionStep markClassOf: aCharacter.
	^ markClass = 1 or: [ markClass >= 200 or: [ markClass between: 10 and: 35 ] ]
]

{ #category : 'testing' }
TextFoldingStep >> keepsMarks: aCharacter [
	"In the Cyrillic script, a letter with a mark is a letter of its own. Only the io is often written without its mark."

	^ (aCharacter asInteger between: 16r400 and: 16r52F) and: [
		  aCharacter asInteger ~= 16r451 and: [ (TextCompositionStep isMark: aCharacter) not ] ]
]
