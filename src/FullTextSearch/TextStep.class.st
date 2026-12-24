"
I am one step between a word of a text and the words of an index. A `TextAnalyzer` sends each word through its steps, one after the other.

The usual step changes a word or leaves it out. It is a subclass that implements `convert:`, which takes a string and answers a string, or nil to leave the word out. For a step that is used once, a block is enough:

```smalltalk
| analyzer |
analyzer := TextAnalyzer plain.
analyzer addStep: (TextBlockStep named: 'no digits' converting: [ :word |
	(word allSatisfy: [ :each | each isDigit ]) ifFalse: [ word ] ]).
analyzer stringsIn: 'Pharo 14'. ""#('pharo')""
```

A step that makes several words of one implements `wordsFrom:` instead.

The answer of a step depends on nothing but the word, as the analyzer remembers it. `signature` names the step and its options: an index saved with other steps is refused.
"
Class {
	#name : 'TextStep',
	#superclass : 'Object',
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'converting' }
TextStep >> convert: aString [
	"Answer the string to go on with, or nil to leave the word out."

	^ self subclassResponsibility
]

{ #category : 'testing' }
TextStep >> isForWholeWords [
	"Tell whether I need a whole word. The start of a word, such as font*, does not go through these steps."

	^ false
]

{ #category : 'accessing' }
TextStep >> signature [
	"Answer a string that is the same for two steps that always do the same."

	^ self class name asString
]

{ #category : 'converting' }
TextStep >> wordsFrom: aWord [
	"Answer the words that aWord becomes. The position of each is its place among them, from 0."

	^ (self convert: aWord string) ifNil: [ #(  ) ] ifNotNil: [ :string | { (aWord withString: string) } ]
]
