"
I find the words of a text, in all scripts, by the rules of UAX #29. The work is done by the project UnicodeSegmentation.

```smalltalk
| words |
words := OrderedCollection new.
TextWordBreaker new wordsIn: 'It costs $3.50, no?' do: [ :start :stop | words add: start -> stop ].
words. ""an OrderedCollection(1->2 4->8 11->14 17->18)""
```

There is no dictionary in me. Each Chinese character is a word, and a word of the question with several of them is searched as a phrase. A text in Thai, Lao or Khmer has no spaces between its words, and I do not cut it well.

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
