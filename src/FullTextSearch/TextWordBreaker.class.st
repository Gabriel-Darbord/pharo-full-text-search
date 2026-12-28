"
I find the words of a text, in all scripts, by the rules of UAX #29. The work is done by the project UnicodeSegmentation.

```smalltalk
| words |
words := OrderedCollection new.
TextWordBreaker new wordsIn: 'It costs $3.50, no?' do: [ :start :stop | words add: start -> stop ].
words. ""an OrderedCollection(1->2 4->8 11->14 17->18)""
```

There is no dictionary in me. Of the languages that put no space between their words, I only find the characters: each Chinese character is a word, and each letter of Thai. `TextDictionaryBreaker` finds their words.

A person can write a question in these languages without any space. `partsIn:do:` finds the parts of it that are searched each for itself.

To cut a text in another way, give the analyzer any object that understands `wordsIn:do:` and `signature`.
"
Class {
	#name : 'TextWordBreaker',
	#superclass : 'Object',
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'private' }
TextWordBreaker >> isAlphaNumeric: aCodePoint [
	"Tell whether an ASCII character is a letter or a digit."

	aCodePoint >= 97 ifTrue: [ ^ aCodePoint <= 122 ].
	aCodePoint >= 65 ifTrue: [ ^ aCodePoint <= 90 ].
	^ aCodePoint >= 48 and: [ aCodePoint <= 57 ]
]

{ #category : 'testing' }
TextWordBreaker >> isUnspaced: aCharacter [
	"Tell whether I find words in a text of this script that has no spaces."

	^ TextUnspacedScripts includes: aCharacter
]

{ #category : 'private' }
TextWordBreaker >> isWordFrom: start to: stop in: segments [
	"The answer is quick for ASCII characters. For the others, the segments know it."

	| string |
	string := segments string.
	start to: stop do: [ :index |
			| codePoint |
			codePoint := (string at: index) asInteger.
			codePoint < 128 ifFalse: [ ^ segments isWordAt: start ].
			(self isAlphaNumeric: codePoint) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'enumerating' }
TextWordBreaker >> partsIn: aString do: aBlock [
	"Evaluate aBlock with the first and the last index of each part of a question that is searched for itself. In a script without spaces, each word is one. The other words between two of them stay together, as the person who wrote them put no space there."

	| first last |
	first := last := 0.
	self wordsIn: aString do: [ :start :stop |
			(self isUnspaced: (aString at: start))
				ifTrue: [
						first > 0 ifTrue: [ aBlock value: first value: last ].
						first := 0.
						aBlock value: start value: stop ]
				ifFalse: [
						first = 0 ifTrue: [ first := start ].
						last := stop ] ].
	first > 0 ifTrue: [ aBlock value: first value: last ]
]

{ #category : 'accessing' }
TextWordBreaker >> signature [

	^ self class name asString
]

{ #category : 'enumerating' }
TextWordBreaker >> wordsIn: aString do: aBlock [
	"Evaluate aBlock with the first and the last index of each word of aString."

	| segments |
	segments := UnicodeWords on: aString.
	segments startsAndEndsDo: [ :start :stop |
		(self isWordFrom: start to: stop in: segments) ifTrue: [ aBlock value: start value: stop ] ]
]
