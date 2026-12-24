"
I give one form to a word that can be written in two. A letter followed by its accent becomes one character, and the apostrophes of printers become the one of keyboards. The stems and the words to leave out need this.

```smalltalk
| twoCharacters |
twoCharacters := String with: $e with: 16r301 asCharacter.
(TextCompositionStep new convert: twoCharacters) size. ""1""
```

I compose the letters of the Latin, Greek, Cyrillic and Arabic scripts, as the normalization form C of Unicode does. The other scripts stay as they are. The decompositions come from the project Collation.
"
Class {
	#name : 'TextCompositionStep',
	#superclass : 'TextStep',
	#classInstVars : [
		'composites'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
TextCompositionStep class >> compositeOf: aCharacter with: aMark [
	"Answer nil when the two stay apart."

	^ self composites at: (self keyOf: aCharacter with: aMark) ifAbsent: nil
]

{ #category : 'accessing' }
TextCompositionStep class >> composites [
	"Answer the character made of a letter and a mark, by a number made of the two."

	^ composites ifNil: [ composites := self makeComposites ]
]

{ #category : 'accessing' }
TextCompositionStep class >> decompositionOf: aCharacter [
	"Answer a string with the letter and its marks. A character that I do not compose stays as it is."

	| string |
	string := aCharacter asString.
	^ (self isComposing: aCharacter)
		  ifTrue: [ CollationNormalizer default normalize: string ]
		  ifFalse: [ string ]
]

{ #category : 'testing' }
TextCompositionStep class >> isComposing: aCharacter [
	"Tell whether the character is of a script that I compose."

	| codePoint |
	codePoint := aCharacter asInteger.
	^ (codePoint between: 16rC0 and: 16r8FF) or: [ codePoint between: 16r1E00 and: 16r1FFF ]
]

{ #category : 'testing' }
TextCompositionStep class >> isMark: aCharacter [

	^ (self markClassOf: aCharacter) > 0
]

{ #category : 'private' }
TextCompositionStep class >> keyOf: aCharacter with: aMark [

	^ (aCharacter asInteger bitShift: 21) + aMark asInteger
]

{ #category : 'private' }
TextCompositionStep class >> makeComposites [
	"Read the decompositions from the shortest to the longest: the letter with all its marks but the last one is known by then. When two characters have the same decomposition, the first one is the usual one."

	| byDecomposition pairs |
	byDecomposition := Dictionary new.
	#( #( 16rC0 16r8FF ) #( 16r1E00 16r1FFF ) ) do: [ :range |
			range first to: range last do: [ :codePoint |
					| decomposition |
					decomposition := self decompositionOf: codePoint asCharacter.
					(decomposition size > 1 and: [ (self isMark: decomposition first) not ]) ifTrue: [
						byDecomposition at: decomposition ifAbsentPut: [ codePoint asCharacter ] ] ] ].
	pairs := Dictionary new.
	byDecomposition keysAndValuesDo: [ :decomposition :character |
			| letter |
			letter := decomposition size = 2
				          ifTrue: [ decomposition first ]
				          ifFalse: [ byDecomposition at: decomposition allButLast ifAbsent: nil ].
			letter ifNotNil: [ pairs at: (self keyOf: letter with: decomposition last) put: character ] ].
	^ pairs
]

{ #category : 'accessing' }
TextCompositionStep class >> markClassOf: aCharacter [
	"Answer the combining class that Unicode gives to a mark, or 0 for a letter and for the marks of the scripts that I do not compose."

	^ (self isComposing: aCharacter)
		  ifTrue: [ CollationNormalizer default combiningClassOf: aCharacter asInteger ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
TextCompositionStep class >> resetComposites [

	composites := nil
]

{ #category : 'private' }
TextCompositionStep >> compose: aString [
	"A mark joins the letter before it, unless a mark of the same class stands between the two."

	| characters letterIndex lastClass |
	characters := OrderedCollection new: aString size.
	letterIndex := 0.
	lastClass := 0.
	aString do: [ :each |
			| markClass composite |
			markClass := self class markClassOf: each.
			composite := (markClass > 0 and: [ letterIndex > 0 and: [ lastClass < markClass ] ]) ifTrue: [
				             self class compositeOf: (characters at: letterIndex) with: each ].
			composite ifNotNil: [ characters at: letterIndex put: composite ] ifNil: [
					characters add: each.
					lastClass := markClass.
					markClass = 0 ifTrue: [ letterIndex := characters size ] ] ].
	^ String withAll: characters
]

{ #category : 'converting' }
TextCompositionStep >> convert: aString [
	"The characters before 16r300 are composed already."

	1 to: aString size do: [ :index |
	(aString at: index) asInteger < 16r300 ifFalse: [ ^ self compose: (self sortMarksOf: (self decompose: aString)) ] ].
	^ aString
]

{ #category : 'private' }
TextCompositionStep >> decompose: aString [

	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  (self isApostrophe: each)
						  ifTrue: [ stream nextPut: $' ]
						  ifFalse: [ stream nextPutAll: (self class decompositionOf: each) ] ] ]
]

{ #category : 'private' }
TextCompositionStep >> isApostrophe: aCharacter [

	^ aCharacter asInteger = 16r2019 or: [ aCharacter asInteger = 16r2BC ]
]

{ #category : 'private' }
TextCompositionStep >> sortMarksOf: aString [
	"The marks after a letter have an order in Unicode. Those of the same class stay in the order they have."

	| string |
	string := aString copy.
	2 to: string size do: [ :index |
			| markClass place mark |
			mark := string at: index.
			markClass := self class markClassOf: mark.
			place := index.
			[ markClass > 0 and: [ place > 1 and: [ (self class markClassOf: (string at: place - 1)) > markClass ] ] ] whileTrue: [
					string at: place put: (string at: place - 1).
					place := place - 1 ].
			string at: place put: mark ].
	^ string
]
