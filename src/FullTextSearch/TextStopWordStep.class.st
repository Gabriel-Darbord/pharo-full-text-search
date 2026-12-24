"
I leave out the words that say little about a text, such as `the` and `of`.

```smalltalk
| step |
step := TextStopWordStep forLanguage: 'english'.
step convert: 'the'. ""nil""
step convert: 'font'. ""'font'""
(TextStopWordStep words: #( 'todo' )) convert: 'todo'. ""nil""
```

The lists by language are those of the project snowball-stopwords. Not every language has one. The words are compared as they are, so put me after `TextLowercaseStep` and before the stems.
"
Class {
	#name : 'TextStopWordStep',
	#superclass : 'TextStep',
	#instVars : [
		'words',
		'name'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextStopWordStep class >> forLanguage: aString [
	"The step does nothing when there is no list for the language."

	| stemmerClass |
	stemmerClass := SnowballStemmer classForLanguage: aString.
	^ self new setWords: stemmerClass stopWords name: stemmerClass languageName
]

{ #category : 'instance creation' }
TextStopWordStep class >> words: aCollection [

	^ self new setWords: aCollection name: (' ' join: aCollection asSet asArray sort)
]

{ #category : 'converting' }
TextStopWordStep >> convert: aString [

	^ (words includes: aString) ifFalse: [ aString ]
]

{ #category : 'testing' }
TextStopWordStep >> isForWholeWords [

	^ true
]

{ #category : 'initialization' }
TextStopWordStep >> setWords: aCollection name: aString [

	words := aCollection asSet.
	name := aString
]

{ #category : 'accessing' }
TextStopWordStep >> signature [

	^ String streamContents: [ :stream | stream << super signature << '(' << name << ')' ]
]
