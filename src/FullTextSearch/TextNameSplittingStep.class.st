"
I cut a name of a program into its words. A capital letter after a small one starts a word, and so do the last capital of several before a small letter, a digit after a letter, and a letter after a digit. All that is no letter, no digit and no apostrophe separates words.

```smalltalk
(TextNameSplittingStep new partsOf: 'readStreamDo:') . ""#('read' 'Stream' 'Do')""
(TextNameSplittingStep new partsOf: 'XMLReader2') . ""#('XML' 'Reader' '2')""
(TextNameSplittingStep new partsOf: 'at:ifAbsent:') . ""#('at' 'if' 'Absent')""
```

The parts have places that follow each other, so a name in a question is searched as a phrase. I look at capital letters: put me before `TextLowercaseStep`.
"
Class {
	#name : 'TextNameSplittingStep',
	#superclass : 'TextStep',
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'converting' }
TextNameSplittingStep >> convert: aString [
	"I make several words of one."

	^ self shouldNotImplement
]

{ #category : 'private' }
TextNameSplittingStep >> isSeparator: aCharacter [
	"A mark such as a combining accent belongs to the letter before it."

	aCharacter asInteger < 128 ifFalse: [ ^ false ].
	^ (aCharacter isAlphaNumeric or: [ aCharacter = $' ]) not
]

{ #category : 'converting' }
TextNameSplittingStep >> partsOf: aString [

	^ Array streamContents: [ :stream |
		  self partsOf: aString do: [ :start :stop | stream nextPut: (aString copyFrom: start to: stop) ] ]
]

{ #category : 'private' }
TextNameSplittingStep >> partsOf: aString do: aBlock [

	| start |
	start := 1.
	1 to: aString size do: [ :index |
			(self isSeparator: (aString at: index))
				ifTrue: [
						start < index ifTrue: [ aBlock value: start value: index - 1 ].
						start := index + 1 ]
				ifFalse: [
						(start < index and: [ self startsPart: index in: aString ]) ifTrue: [
								aBlock value: start value: index - 1.
								start := index ] ] ].
	start <= aString size ifTrue: [ aBlock value: start value: aString size ]
]

{ #category : 'private' }
TextNameSplittingStep >> startsPart: anIndex in: aString [
	"Tell whether a part starts at anIndex, which is not the first character of a part."

	| previous current |
	previous := aString at: anIndex - 1.
	current := aString at: anIndex.
	current isDigit = previous isDigit ifFalse: [
			^ current isDigit
				  ifTrue: [ previous isLetter ]
				  ifFalse: [ current isLetter ] ].
	current isUppercase ifFalse: [ ^ false ].
	previous isLowercase ifTrue: [ ^ true ].
	^ previous isUppercase and: [ anIndex < aString size and: [ (aString at: anIndex + 1) isLowercase ] ]
]

{ #category : 'converting' }
TextNameSplittingStep >> wordsFrom: aWord [

	| position |
	position := -1.
	^ Array streamContents: [ :stream |
			  self
				  partsOf: aWord string
				  do: [ :start :stop | stream nextPut: (aWord partFrom: start to: stop position: (position := position + 1)) ] ]
]
