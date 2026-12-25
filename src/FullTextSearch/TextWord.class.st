"
I am a word that a `TextAnalyzer` found in a text.

```smalltalk
((TextAnalyzer language: 'english') wordsIn: 'Reading the fonts') last. ""a TextWord(font 13-17 at 3)""
```

string: the word as the index knows it, after all the steps.
start, stop: the first and the last index of the word in the text.
position: the place of the word among the words of the text, from 1. A phrase is made of words with positions that follow each other. A word that a step left out keeps its position, so the numbers can have holes.
"
Class {
	#name : 'TextWord',
	#superclass : 'Object',
	#instVars : [
		'string',
		'start',
		'stop',
		'position'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextWord class >> string: aString start: anInteger stop: anotherInteger position: aPosition [

	^ self new
		  setString: aString
		  start: anInteger
		  stop: anotherInteger
		  position: aPosition
]

{ #category : 'converting' }
TextWord >> atPosition: aPosition [

	^ position = aPosition
		  ifTrue: [ self ]
		  ifFalse: [ self movedBy: 0 position: aPosition ]
]

{ #category : 'accessing' }
TextWord >> interval [
	"Answer where I am in the text."

	^ start to: stop
]

{ #category : 'converting' }
TextWord >> movedBy: anOffset position: aPosition [

	^ self class
		  string: string
		  start: start + anOffset
		  stop: stop + anOffset
		  position: aPosition
]

{ #category : 'converting' }
TextWord >> partFrom: anInteger to: anotherInteger position: aPosition [
	"Answer the word made of some of my characters. aPosition is its place among my parts, from 0."

	^ self class
		  string: (string copyFrom: anInteger to: anotherInteger)
		  start: start + anInteger - 1
		  stop: start + anotherInteger - 1
		  position: aPosition
]

{ #category : 'accessing' }
TextWord >> position [

	^ position
]

{ #category : 'printing' }
TextWord >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: string;
		space;
		print: start;
		nextPut: $-;
		print: stop;
		nextPutAll: ' at ';
		print: position;
		nextPut: $)
]

{ #category : 'initialization' }
TextWord >> setString: aString start: anInteger stop: anotherInteger position: aPosition [

	string := aString.
	start := anInteger.
	stop := anotherInteger.
	position := aPosition
]

{ #category : 'accessing' }
TextWord >> start [

	^ start
]

{ #category : 'accessing' }
TextWord >> stop [

	^ stop
]

{ #category : 'accessing' }
TextWord >> string [

	^ string
]

{ #category : 'converting' }
TextWord >> withString: aString [

	^ string == aString
		  ifTrue: [ self ]
		  ifFalse: [
				  self class
					  string: aString
					  start: start
					  stop: stop
					  position: position ]
]
