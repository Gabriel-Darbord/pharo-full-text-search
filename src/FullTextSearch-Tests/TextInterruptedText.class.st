"
I am a text that lets something happen when one of its characters is read, once. A test uses me to run another process at the worst moment, which nearly never comes by chance.

```smalltalk
| text log |
log := OrderedCollection new.
text := TextInterruptedText on: 'word' at: 2 do: [ log add: 'now' ].
text at: 1. ""$w""
text wasInterrupted. ""false""
text at: 2. ""$o""
log size. ""1""
```

string: the characters.
countdown: how many characters are read until the interruption.
interruption: the block to evaluate then.
"
Class {
	#name : 'TextInterruptedText',
	#superclass : 'Object',
	#instVars : [
		'string',
		'countdown',
		'interruption'
	],
	#category : 'FullTextSearch-Tests-Helpers',
	#package : 'FullTextSearch-Tests',
	#tag : 'Helpers'
}

{ #category : 'instance creation' }
TextInterruptedText class >> on: aString at: anInteger do: aBlock [
	"Evaluate aBlock when that many characters are read."

	^ self new setString: aString at: anInteger do: aBlock
]

{ #category : 'accessing' }
TextInterruptedText >> at: anIndex [

	countdown := countdown - 1.
	countdown = 0 ifTrue: [ interruption value ].
	^ string at: anIndex
]

{ #category : 'copying' }
TextInterruptedText >> copyFrom: start to: stop [

	^ string copyFrom: start to: stop
]

{ #category : 'initialization' }
TextInterruptedText >> setString: aString at: anInteger do: aBlock [

	string := aString.
	countdown := anInteger.
	interruption := aBlock
]

{ #category : 'accessing' }
TextInterruptedText >> size [

	^ string size
]

{ #category : 'testing' }
TextInterruptedText >> wasInterrupted [

	^ countdown <= 0
]
