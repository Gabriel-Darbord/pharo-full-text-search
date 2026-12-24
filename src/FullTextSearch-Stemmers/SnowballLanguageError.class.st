"
I say that there is no algorithm for a language.

```smalltalk
[ SnowballStemmer forLanguage: 'klingon' ] on: SnowballLanguageError do: [ :error | error language ]. ""'klingon'""
```
"
Class {
	#name : 'SnowballLanguageError',
	#superclass : 'Error',
	#instVars : [
		'language'
	],
	#category : 'FullTextSearch-Stemmers-Runtime',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Runtime'
}

{ #category : 'signalling' }
SnowballLanguageError class >> signalFor: aString [

	^ self new
		  language: aString;
		  signal
]

{ #category : 'accessing' }
SnowballLanguageError >> language [

	^ language
]

{ #category : 'accessing' }
SnowballLanguageError >> language: aString [

	language := aString
]

{ #category : 'printing' }
SnowballLanguageError >> messageText [

	^ messageText ifNil: [
			  String streamContents: [ :stream |
					  stream
						  nextPutAll: 'Snowball has no algorithm for ';
						  print: language;
						  nextPutAll: '. It has '.
					  SnowballStemmer languageNames do: [ :each | stream nextPutAll: each ] separatedBy: [ stream nextPutAll: ', ' ].
					  stream nextPut: $. ] ]
]
