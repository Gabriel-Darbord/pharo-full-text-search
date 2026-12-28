"
I ask for a word, or for words that follow one another.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'the state of the art' 'art of the state' 'the state is art' ).
(index search: (TextQuery phrase: 'state of the art')) size. ""1""
(index search: (TextQuery word: 'state')) size. ""3""
```

Each field makes its own words of my text. One word of the text can become several in a field with names in code: `readStream` is found where `read` is followed by `stream`. When a field leaves a word out, such as `of` in an English text, its place stays, so any word can be there.

string: the text.
"
Class {
	#name : 'TextPhraseQuery',
	#superclass : 'TextQuery',
	#instVars : [
		'string'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextPhraseQuery class >> string: aString [

	^ self new setString: aString
]

{ #category : 'private' }
TextPhraseQuery >> addWords: words of: aString at: aPosition to: aPattern using: anAnalyzer [
	"words is what anAnalyzer made of aString, one word of my text."

	words do: [ :each | aPattern add: (TextExactTerm string: each string) at: aPosition + each position ]
]

{ #category : 'searching' }
TextPhraseQuery >> explain: aDocument in: aSearch [

	^ aSearch explain: self for: aDocument
]

{ #category : 'searching' }
TextPhraseQuery >> matchesIn: aSearch [

	^ aSearch matchesOf: self
]

{ #category : 'searching' }
TextPhraseQuery >> patternsFor: anAnalyzer [
	"Answer the TextPatterns that find me in a field. There is none when the field leaves out all of my words."

	| pattern |
	pattern := TextPattern new.
	anAnalyzer rawWordsIn: string do: [ :start :raw :position :words |
			self
				addWords: words
				of: raw
				at: position
				to: pattern
				using: anAnalyzer ].
	^ pattern isEmpty
		  ifTrue: [ #(  ) ]
		  ifFalse: [ { pattern } ]
]

{ #category : 'searching' }
TextPhraseQuery >> phrasesIn: aSearch do: aBlock [

	aBlock value: self
]

{ #category : 'searching' }
TextPhraseQuery >> scorerIn: aSearch [

	^ aSearch scorerOf: self
]

{ #category : 'initialization' }
TextPhraseQuery >> setString: aString [

	string := aString asString
]

{ #category : 'accessing' }
TextPhraseQuery >> string [

	^ string
]

{ #category : 'printing' }
TextPhraseQuery >> writeOn: aStream [
	"Quotes are needed when the text would be read in another way."

	| isPlain |
	isPlain := string isNotEmpty and: [
			           (string noneSatisfy: [ :each | each isSeparator or: [ '()"*~:' includes: each ] ]) and: [
				           string first ~= $- and: [
					           (#( 'AND' 'OR' 'NOT' ) includes: string) not and: [ (TextUnspacedScripts areIn: string) not ] ] ] ].
	isPlain ifTrue: [ ^ aStream nextPutAll: string ].
	aStream
		nextPut: $";
		nextPutAll: (string copyReplaceAll: '"' with: ' ');
		nextPut: $"
]
