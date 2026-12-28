"
I ask for the words of a text that has no spaces between them, such as a question in Thai or in Chinese.

```smalltalk
| index |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'chinese';
	yourself.
index addAll: #( '北京大学的历史' '我喜欢学习中文' '上海的天气' ).
((index search: (TextQuery wordsIn: '中文历史')) collect: [ :hit | hit object ]) size. ""2""
(index search: ((TextQuery wordsIn: '中文历史') requiresAll: true)) size. ""0""
```

The parser makes me from a word of a question with such a script in it. Only a field knows how to cut the text, so I ask the analyzers of the fields that are searched. Then I am a question for one of the words, or for all of them. A field whose analyzer does not cut the text searches it as a phrase, or searches the words that another field found.

string: the text.
requiresAll: whether all the words must be there. One is enough at first.
maximumWords: the words after this many are left out.
"
Class {
	#name : 'TextWordsQuery',
	#superclass : 'TextQuery',
	#instVars : [
		'string',
		'requiresAll',
		'maximumWords'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextWordsQuery class >> string: aString [

	^ self new setString: aString
]

{ #category : 'comparing' }
TextWordsQuery >> = anObject [

	^ super = anObject and: [ requiresAll = anObject requiresAll ]
]

{ #category : 'converting' }
TextWordsQuery >> asPhrase [

	^ TextQuery phrase: string
]

{ #category : 'converting' }
TextWordsQuery >> asUnwanted [
	"A text that is not wanted is the whole of it. Each of its words can be in a text that has nothing to do with it."

	^ self asPhrase
]

{ #category : 'searching' }
TextWordsQuery >> explain: aDocument in: aSearch [

	^ (self questionIn: aSearch) explain: aDocument in: aSearch
]

{ #category : 'comparing' }
TextWordsQuery >> hash [

	^ super hash bitXor: requiresAll hash
]

{ #category : 'initialization' }
TextWordsQuery >> initialize [

	super initialize.
	requiresAll := false.
	maximumWords := 200
]

{ #category : 'private' }
TextWordsQuery >> join: aCollection [

	| questions |
	questions := aCollection collect: [ :each | TextQuery phrase: each ] as: Array.
	^ requiresAll
		  ifTrue: [ TextQuery all: questions ]
		  ifFalse: [ TextQuery any: questions ]
]

{ #category : 'searching' }
TextWordsQuery >> matchesIn: aSearch [

	^ (self questionIn: aSearch) matchesIn: aSearch
]

{ #category : 'configuring' }
TextWordsQuery >> maximumWords: anInteger [
	"The words after this many are left out, as a stranger can type a long text."

	maximumWords := anInteger
]

{ #category : 'searching' }
TextWordsQuery >> phrasesIn: aSearch do: aBlock [

	(self questionIn: aSearch) phrasesIn: aSearch do: aBlock
]

{ #category : 'searching' }
TextWordsQuery >> questionIn: aSearch [
	"Answer the question that I am for the fields that are searched now. Each analyzer cuts my text in its way. One that leaves it whole knows nothing about its script, so it searches the words that the others found. When no analyzer cuts it, I am a phrase."

	| cuts |
	cuts := aSearch analyzers collect: [ :each | each questionPartsIn: string ] as: OrderedCollection.
	cuts := cuts select: [ :each | each size > 1 ].
	cuts ifEmpty: [ ^ self asPhrase ].
	^ TextQuery any: (cuts removeDuplicates collect: [ :each | self join: (each first: (each size min: maximumWords)) ])
]

{ #category : 'accessing' }
TextWordsQuery >> requiresAll [

	^ requiresAll
]

{ #category : 'configuring' }
TextWordsQuery >> requiresAll: aBoolean [
	"Tell whether all of my words must be there, or one of them."

	requiresAll := aBoolean
]

{ #category : 'searching' }
TextWordsQuery >> scorerIn: aSearch [

	^ (self questionIn: aSearch) scorerIn: aSearch
]

{ #category : 'initialization' }
TextWordsQuery >> setString: aString [

	string := aString asString
]

{ #category : 'accessing' }
TextWordsQuery >> string [

	^ string
]

{ #category : 'printing' }
TextWordsQuery >> writeOn: aStream [

	aStream nextPutAll: string
]
