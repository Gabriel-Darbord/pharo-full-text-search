"
I write the subclasses of `SnowballStemmer`: one for each algorithm of Snowball in the folder `data` of the repository. A list of words to leave out goes into the same class when the project snowball-stopwords has one for the language.

```smalltalk
(SnowballInstaller on: 'data' asFileReference) install.
```

`install` changes the classes in the image. Export the package FullTextSearch-Stemmers after it. The tests of FullTextSearch-Snowball translate the programs again, and compare what they get with the methods in the image.

directory: the folder with `snowball` and `snowball-stopwords`.
"
Class {
	#name : 'SnowballInstaller',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'accessing' }
SnowballInstaller class >> exampleWords [
	"Answer a word for the comment of each class, taken from the lists of the project snowball-data."

	^ #( 'arabic' 'الكتابات' 'armenian' 'եղջյուրավոր' 'basque' 'gailuetan' 'catalan' 'escalador' 'czech' 'estetickou' 'danish'
	     'græshoppen' 'dutch' 'lijdende' 'dutch_porter' 'bespreking' 'earlymodernenglish' 'conclusions' 'english' 'fractures'
	     'esperanto' 'servilojn' 'estonian' 'piirdega' 'finnish' 'aroille' 'french' 'barbares' 'german' 'handschuhen' 'greek' 'προσωπικής'
	     'hindi' 'आईएमईआई' 'hungarian' 'beírjuk' 'indonesian' 'penyedap' 'irish' 'giobarsach' 'italian' 'nasconderla' 'lithuanian'
	     'kvadratui' 'lovins' 'brotherhood' 'nepali' 'नेपालको' 'norwegian' 'drøftingen' 'persian' 'خورنده' 'polish' 'handlować'
	     'porter' 'enchanting' 'portuguese' 'reencontrar' 'romanian' 'hotarelor' 'russian' 'горестное' 'serbian' 'obostranog'
	     'sesotho' 'bolaileng' 'spanish' 'bosques' 'swedish' 'egypterna' 'tamil' 'சரவணபவ' 'turkish' 'kolaylıklar' 'ukrainian'
	     'книжковому' 'yiddish' 'װיכטיקס' ) pairsCollect: [ :language :word | language -> word ]
]

{ #category : 'instance creation' }
SnowballInstaller class >> on: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
SnowballInstaller class >> stopWordLanguages [
	"Answer whose list of words to leave out an algorithm uses, when it is not the one of its own name."

	^ {
		  ('porter' -> 'english').
		  ('lovins' -> 'english').
		  ('dutch_porter' -> 'dutch') } asDictionary
]

{ #category : 'accessing' }
SnowballInstaller >> algorithmNames [

	^ ((directory / 'snowball' / 'algorithms' filesMatching: '*.sbl') collect: [ :each | each base ] as: Array) sort
]

{ #category : 'accessing' }
SnowballInstaller >> classMethodSourcesFor: aTranslator [
	"Answer the sources of the methods of the class side by selector."

	| sources words |
	sources := Dictionary new.
	sources at: #languageCodes put: 'languageCodes

	^ ' , (self languageCodesFor: aTranslator name) asArray printString.
	sources at: #tableCount put: 'tableCount

	^ ' , aTranslator tableCount printString.
	words := self stopWordsFor: aTranslator name.
	words ifNotEmpty: [
			sources at: #stopWords put: 'stopWords

	^ ' , words printString ].
	^ sources
]

{ #category : 'accessing' }
SnowballInstaller >> classNameFor: aString [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Snowball'.
			  (aString substrings: '_') do: [ :each | stream nextPutAll: each capitalized ].
			  stream nextPutAll: 'Stemmer' ]
]

{ #category : 'private' }
SnowballInstaller >> commentFor: aTranslator in: aClass [

	| word |
	word := self class exampleWords asDictionary at: aTranslator name.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'I am the algorithm `';
				  nextPutAll: aTranslator name;
				  nextPutAll: '` of Snowball ';
				  nextPutAll: SnowballStemmer snowballVersion;
				  nextPutAll: '.

```smalltalk
(SnowballStemmer forLanguage: ';
				  print: aTranslator name;
				  nextPutAll: ') stem: ';
				  print: word;
				  nextPutAll: '. "';
				  print: (aClass new stem: word);
				  nextPutAll: '"
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/';
				  nextPutAll: aTranslator name;
				  nextPutAll: '.sbl`. Do not change them by hand.'.
			  (self stopWordsFor: aTranslator name) ifNotEmpty: [
				  stream nextPutAll: ' The words of `stopWords` come from the project snowball-stopwords.' ].
			  stream nextPutAll: '

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.' ]
]

{ #category : 'installing' }
SnowballInstaller >> install [

	self algorithmNames do: [ :each | self install: each ]
]

{ #category : 'installing' }
SnowballInstaller >> install: aString [

	| translator class |
	translator := self translatorFor: aString.
	class := (SnowballStemmer << (self classNameFor: aString) asSymbol)
		         slots: translator variableNames;
		         package: 'FullTextSearch-Stemmers';
		         tag: 'Algorithms';
		         install.
	self install: translator methodSources in: class protocol: [ :selector | self protocolOf: selector in: translator ].
	self install: (self classMethodSourcesFor: translator) in: class class protocol: [ :selector | 'accessing' ].
	class resetTables.
	class comment: (self commentFor: translator in: class).
	^ class
]

{ #category : 'private' }
SnowballInstaller >> install: sources in: aClass protocol: aBlock [

	aClass selectors reject: [ :each | sources includesKey: each ] thenDo: [ :each | aClass removeSelector: each ].
	sources keysAndValuesDo: [ :selector :source |
		aClass compile: (aClass compiler parse: source) formattedCode classified: (aBlock value: selector) ]
]

{ #category : 'accessing' }
SnowballInstaller >> languageCodesFor: aString [
	"Answer the name and the ISO 639 codes, from a file of Snowball. The file does not name every algorithm."

	(directory / 'snowball' / 'modules.txt') contents linesDo: [ :line |
			| parts |
			parts := line substrings.
			(parts isNotEmpty and: [ parts first = aString ]) ifTrue: [ ^ parts third substrings: ',' ] ].
	^ { aString }
]

{ #category : 'private' }
SnowballInstaller >> protocolOf: aSelector in: aTranslator [

	aSelector == #initialize ifTrue: [ ^ 'initialization' ].
	^ (aTranslator tableSources includesKey: aSelector)
		  ifTrue: [ 'tables' ]
		  ifFalse: [ 'routines' ]
]

{ #category : 'initialization' }
SnowballInstaller >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
SnowballInstaller >> stopWordsFor: aString [

	| file words |
	file := directory / 'snowball-stopwords' / 'stopwords'
	        / ((self class stopWordLanguages at: aString ifAbsent: [ aString ]) , '.txt').
	file exists ifFalse: [ ^ #(  ) ].
	words := Set new.
	file contents linesDo: [ :line | words addAll: (line copyUpTo: $|) substrings ].
	^ words asArray sort
]

{ #category : 'accessing' }
SnowballInstaller >> translatorFor: aString [

	^ SnowballTranslator translate: (directory / 'snowball' / 'algorithms' / (aString , '.sbl')) contents named: aString
]
