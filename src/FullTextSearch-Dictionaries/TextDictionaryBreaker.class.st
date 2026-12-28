"
I find the words of a text as `TextWordBreaker` does, and I look up in a dictionary the words of the languages that put no space between them. The dictionaries are those of ICU, and the project UnicodeSegmentation has them.

```smalltalk
| analyzer |
analyzer := TextAnalyzer language: 'thai'.
analyzer breaker class. ""TextDictionaryBreaker""
analyzer stringsIn: 'ภาษาไทยง่าย'. ""#('ภาษา' 'ไทย' 'ง่าย')""
```

I can have several dictionaries, for texts that mix the languages:

```smalltalk
| breaker analyzer |
breaker := TextDictionaryBreaker languages: #( 'thai' 'lao' ).
analyzer := TextAnalyzer plain.
analyzer
	breaker: breaker;
	questionBreaker: breaker.
analyzer stringsIn: 'ภาษาไทย ພາສາລາວ'. ""#('ภาษา' 'ไทย' 'ພາສາ' 'ລາວ')""
```

My package is loaded with the group of a language, such as `Thai`. When the group is missing, `TextDictionaryError` names it.

dictionaries: the instances of `UnicodeDictionary` that I look into.
"
Class {
	#name : 'TextDictionaryBreaker',
	#superclass : 'TextWordBreaker',
	#instVars : [
		'dictionaries'
	],
	#category : 'FullTextSearch-Dictionaries',
	#package : 'FullTextSearch-Dictionaries'
}

{ #category : 'instance creation' }
TextDictionaryBreaker class >> language: aString [
	"Answer a breaker for one language, by its name in English or by its ISO 639 code."

	^ self languages: { aString }
]

{ #category : 'instance creation' }
TextDictionaryBreaker class >> languages: aCollection [
	"Answer a breaker for a text that can have several of these languages. The order says nothing, so that two breakers with the same dictionaries have the same signature."

	| classes |
	classes := aCollection collect: [ :each |
			           | language |
			           language := (TextUnspacedLanguage named: each) ifNil: [ self error: 'There is no dictionary for ' , each asString ].
			           language dictionaryClass ifNil: [ TextDictionaryError signalFor: language ] ].
	^ self new setDictionaries:
		  ((classes asSet asArray sort: [ :one :other | one name < other name ]) collect: [ :each | each default ])
]

{ #category : 'testing' }
TextDictionaryBreaker >> isUnspaced: aCharacter [
	"Another script without spaces has no words for me."

	^ dictionaries anySatisfy: [ :each | each includes: aCharacter asInteger ]
]

{ #category : 'private' }
TextDictionaryBreaker >> isWordFrom: start to: stop in: segments [
	"The segment is known already, so I only ask for its characters."

	^ segments hasWordFrom: start to: stop
]

{ #category : 'initialization' }
TextDictionaryBreaker >> setDictionaries: aCollection [

	dictionaries := aCollection
]

{ #category : 'accessing' }
TextDictionaryBreaker >> signature [

	^ String streamContents: [ :stream |
			  stream nextPutAll: super signature.
			  dictionaries do: [ :each | stream nextPutAll: (self signatureOf: each class) ] ]
]

{ #category : 'accessing' }
TextDictionaryBreaker >> signatureOf: aClass [
	"Another version of a dictionary can have other words, so the start of its checksum is here."

	^ '({1} {2})' format: {
			  aClass name.
			  (aClass sourceChecksum first: 16) }
]

{ #category : 'enumerating' }
TextDictionaryBreaker >> wordsIn: aString do: aBlock [

	| segments |
	segments := UnicodeDictionaryWords on: aString dictionaries: dictionaries.
	segments startsAndEndsDo: [ :start :stop |
		(self isWordFrom: start to: stop in: segments) ifTrue: [ aBlock value: start value: stop ] ]
]
