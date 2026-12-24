"
I am a place in a text where a hit has a word or a phrase of the question.

field: the name of the field.
start, stop: the first and the last character.
string: what is there.
query: the part of the question that is found here.
"
Class {
	#name : 'TextPlace',
	#superclass : 'Object',
	#instVars : [
		'field',
		'start',
		'stop',
		'string',
		'query'
	],
	#category : 'FullTextSearch-Answer',
	#package : 'FullTextSearch',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
TextPlace class >> field: aSymbol start: anInteger stop: anotherInteger string: aString query: aQuery [

	^ self new
		  setField: aSymbol
		  start: anInteger
		  stop: anotherInteger
		  string: aString
		  query: aQuery
]

{ #category : 'accessing' }
TextPlace >> field [

	^ field
]

{ #category : 'printing' }
TextPlace >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: field;
		space;
		print: start;
		nextPut: $-;
		print: stop;
		space;
		print: string;
		nextPut: $)
]

{ #category : 'accessing' }
TextPlace >> query [

	^ query
]

{ #category : 'initialization' }
TextPlace >> setField: aSymbol start: anInteger stop: anotherInteger string: aString query: aQuery [

	field := aSymbol.
	start := anInteger.
	stop := anotherInteger.
	string := aString.
	query := aQuery
]

{ #category : 'accessing' }
TextPlace >> start [

	^ start
]

{ #category : 'accessing' }
TextPlace >> stop [

	^ stop
]

{ #category : 'accessing' }
TextPlace >> string [

	^ string
]
