"
I say that a program in the Snowball language has something that `SnowballTranslator` does not read, and in which line.

```smalltalk
[ SnowballTranslator translate: 'externals ( stem ) define stem as reverse next' named: 'demo' ]
	on: SnowballSyntaxError
	do: [ :error | error line ]. ""1""
```
"
Class {
	#name : 'SnowballSyntaxError',
	#superclass : 'Error',
	#instVars : [
		'line'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'signalling' }
SnowballSyntaxError class >> signal: aString line: anInteger [

	^ self new
		  line: anInteger;
		  signal: (String streamContents: [ :stream |
						   stream
							   nextPutAll: aString;
							   nextPutAll: ' in line ';
							   print: anInteger ])
]

{ #category : 'accessing' }
SnowballSyntaxError >> line [

	^ line
]

{ #category : 'accessing' }
SnowballSyntaxError >> line: anInteger [

	line := anInteger
]
