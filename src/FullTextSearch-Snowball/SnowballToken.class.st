"
I am a word of a program in the Snowball language.

kind: #name for a name or a command, #number, #string, #symbol for signs such as `<-`, or #end.
value: the string or the number.
line: where I am in the program.

```smalltalk
(SnowballScanner on: '<- ''ate''') next value. ""'<-'""
```
"
Class {
	#name : 'SnowballToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'line'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'instance creation' }
SnowballToken class >> kind: aSymbol value: anObject line: anInteger [

	^ self new setKind: aSymbol value: anObject line: anInteger
]

{ #category : 'testing' }
SnowballToken >> is: aString [
	"Tell whether I am the command or the sign aString."

	^ kind ~~ #string and: [ value = aString ]
]

{ #category : 'testing' }
SnowballToken >> isEnd [

	^ kind == #end
]

{ #category : 'testing' }
SnowballToken >> isName [

	^ kind == #name
]

{ #category : 'testing' }
SnowballToken >> isNumber [

	^ kind == #number
]

{ #category : 'testing' }
SnowballToken >> isString [

	^ kind == #string
]

{ #category : 'accessing' }
SnowballToken >> kind [

	^ kind
]

{ #category : 'accessing' }
SnowballToken >> line [

	^ line
]

{ #category : 'printing' }
SnowballToken >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: value;
		nextPut: $)
]

{ #category : 'initialization' }
SnowballToken >> setKind: aSymbol value: anObject line: anInteger [

	kind := aSymbol.
	value := anObject.
	line := anInteger
]

{ #category : 'accessing' }
SnowballToken >> value [

	^ value
]
