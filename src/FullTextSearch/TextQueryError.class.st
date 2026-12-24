"
I say what is wrong in a question that somebody typed, and where.

```smalltalk
[ TextQuery parse: 'font AND' ] on: TextQueryError do: [ :error | error place -> error messageText ]. ""9->'A word must follow AND'""
```

place: the number of the first character that cannot be read. It is one more than the size of the question when something is missing at its end.
"
Class {
	#name : 'TextQueryError',
	#superclass : 'Error',
	#instVars : [
		'place'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'signalling' }
TextQueryError class >> signal: aString at: anInteger [

	^ self new
		  setPlace: anInteger;
		  signal: aString
]

{ #category : 'accessing' }
TextQueryError >> description [

	^ '{1}, at character {2}' format: {
			  self messageText.
			  place }
]

{ #category : 'accessing' }
TextQueryError >> place [

	^ place
]

{ #category : 'initialization' }
TextQueryError >> setPlace: anInteger [

	place := anInteger
]
