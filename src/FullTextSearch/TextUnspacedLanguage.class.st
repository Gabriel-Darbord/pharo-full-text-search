"
I am a language that puts no space between two words, such as Thai or Chinese. I know how to cut a text in it, and which dictionary has its words.

```smalltalk
(TextUnspacedLanguage named: 'th') name. ""'thai'""
(TextUnspacedLanguage named: 'zh') group. ""'ChineseJapanese'""
(TextUnspacedLanguage named: 'zh') isCutByDictionary. ""true""
(TextUnspacedLanguage named: 'ja') isCutByDictionary. ""false""
(TextUnspacedLanguage named: 'english'). ""nil""
```

`TextAnalyzer language:` asks me for the analyzer. The page `docs/words.md` has the measures that decided how each language is cut: words of a dictionary for most of them, and single characters for Japanese.

The dictionaries are large, so each one is in a group of the baseline that is not loaded by default. I am always there, to say which group is missing.

names: the name in English, and the ISO 639 codes.
group: the group of the baseline that loads the dictionary.
dictionaryName: the name of the class that has the words.
isCutByDictionary: whether an index has the words of the dictionary. If not, it has each character.
"
Class {
	#name : 'TextUnspacedLanguage',
	#superclass : 'Object',
	#instVars : [
		'names',
		'group',
		'dictionaryName',
		'isCutByDictionary'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
TextUnspacedLanguage class >> all [

	^ {
		  (self names: #( 'thai' 'th' 'tha' ) group: 'Thai' dictionary: #UnicodeThaiDictionary).
		  (self names: #( 'lao' 'lo' ) group: 'Lao' dictionary: #UnicodeLaoDictionary).
		  (self names: #( 'khmer' 'km' 'khm' ) group: 'Khmer' dictionary: #UnicodeKhmerDictionary).
		  (self names: #( 'burmese' 'my' 'mya' 'bur' ) group: 'Burmese' dictionary: #UnicodeBurmeseDictionary).
		  (self names: #( 'chinese' 'zh' 'zho' 'chi' ) group: 'ChineseJapanese' dictionary: #UnicodeChineseJapaneseDictionary).
		  (self names: #( 'japanese' 'ja' 'jpn' ) group: 'ChineseJapanese' dictionary: #UnicodeChineseJapaneseDictionary)
			  beCutIntoCharacters }
]

{ #category : 'accessing' }
TextUnspacedLanguage class >> named: aString [
	"Answer the language with this name in English or this ISO 639 code, or nil when it is not one of mine."

	| wanted |
	wanted := aString asString asLowercase.
	^ self all detect: [ :each | each names includes: wanted ] ifNone: [ nil ]
]

{ #category : 'private' }
TextUnspacedLanguage class >> names: anArray group: aString dictionary: aSymbol [

	^ self new setNames: anArray group: aString dictionary: aSymbol
]

{ #category : 'accessing' }
TextUnspacedLanguage class >> withWordsIn: aString [
	"aString is the signature of an analyzer. Answer the languages whose dictionary it names."

	^ self all select: [ :each | aString includesSubstring: each dictionaryName ]
]

{ #category : 'converting' }
TextUnspacedLanguage >> asAnalyzer [
	"Answer an analyzer for a text in this language. It cuts a question as it cuts the text."

	| breaker analyzer |
	breaker := isCutByDictionary
		           ifTrue: [ self dictionaryBreaker ]
		           ifFalse: [ TextWordBreaker new ].
	analyzer := TextAnalyzer plain.
	analyzer
		breaker: breaker;
		questionBreaker: breaker.
	self hasTwoWidths ifTrue: [ analyzer addStep: TextWidthStep new before: TextCompositionStep ].
	^ analyzer
]

{ #category : 'initialization' }
TextUnspacedLanguage >> beCutIntoCharacters [

	isCutByDictionary := false
]

{ #category : 'private' }
TextUnspacedLanguage >> dictionaryBreaker [

	^ self isLoaded
		  ifTrue: [ (self class environment at: #TextDictionaryBreaker) language: self name ]
		  ifFalse: [ TextDictionaryError signalFor: self ]
]

{ #category : 'accessing' }
TextUnspacedLanguage >> dictionaryClass [
	"Answer the class that has the words, or nil when its group is not loaded."

	^ self class environment at: dictionaryName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
TextUnspacedLanguage >> dictionaryName [

	^ dictionaryName
]

{ #category : 'accessing' }
TextUnspacedLanguage >> group [

	^ group
]

{ #category : 'testing' }
TextUnspacedLanguage >> hasTwoWidths [
	"The old standards of Chinese and Japanese have letters in two widths."

	^ group = 'ChineseJapanese'
]

{ #category : 'initialization' }
TextUnspacedLanguage >> initialize [

	super initialize.
	isCutByDictionary := true
]

{ #category : 'testing' }
TextUnspacedLanguage >> isCutByDictionary [

	^ isCutByDictionary
]

{ #category : 'testing' }
TextUnspacedLanguage >> isLoaded [
	"Tell whether the dictionary is in the image, and the class that cuts with it."

	^ self dictionaryClass isNotNil and: [ self class environment includesKey: #TextDictionaryBreaker ]
]

{ #category : 'accessing' }
TextUnspacedLanguage >> name [

	^ names first
]

{ #category : 'accessing' }
TextUnspacedLanguage >> names [

	^ names
]

{ #category : 'printing' }
TextUnspacedLanguage >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : 'accessing' }
TextUnspacedLanguage >> problemOf: aSignature with: anotherSignature [
	"The words of a file were found with my dictionary. anotherSignature is the one in the file, and aSignature that of the analyzer that opens it. Answer what is wrong with the dictionary, or nil when it is the same one."

	| words |
	self isLoaded ifFalse: [ ^ 'It is not loaded: load the group {1} of the baseline of FullTextSearch' format: { group } ].
	words := self dictionaryBreaker signatureOf: self dictionaryClass.
	(anotherSignature includesSubstring: words) ifFalse: [ ^ 'The image has another version of it. Read the objects again' ].
	^ (aSignature includesSubstring: words) ifFalse: [ 'The analyzer of the field does not use it' ]
]

{ #category : 'initialization' }
TextUnspacedLanguage >> setNames: anArray group: aString dictionary: aSymbol [

	names := anArray.
	group := aString.
	dictionaryName := aSymbol
]
