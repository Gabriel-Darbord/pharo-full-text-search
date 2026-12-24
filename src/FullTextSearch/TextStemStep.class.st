"
I bring the forms of a word together: `reading` and `reads` become `read`. A Snowball algorithm of the language does it. What it answers is a key for the index, and not always a word that exists.

```smalltalk
| step |
step := TextStemStep forLanguage: 'english'.
step convert: 'reading'. ""'read'""
step convert: 'ponies'. ""'poni'""
```

The algorithms expect small letters and accents, so put me after `TextLowercaseStep` and before `TextFoldingStep`.
"
Class {
	#name : 'TextStemStep',
	#superclass : 'TextStep',
	#instVars : [
		'stemmer'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextStemStep class >> forLanguage: aString [
	"The languages are in the comment of SnowballStemmer."

	^ self stemmer: (SnowballStemmer forLanguage: aString)
]

{ #category : 'instance creation' }
TextStemStep class >> stemmer: aStemmer [
	"Answer a step for an object that understands stem: and signature."

	^ self new setStemmer: aStemmer
]

{ #category : 'converting' }
TextStemStep >> convert: aString [
	"A stem can be empty: then the word stays as it is."

	^ (stemmer stem: aString) ifEmpty: [ aString ]
]

{ #category : 'testing' }
TextStemStep >> isForWholeWords [

	^ true
]

{ #category : 'initialization' }
TextStemStep >> setStemmer: aStemmer [

	stemmer := aStemmer
]

{ #category : 'accessing' }
TextStemStep >> signature [

	^ String streamContents: [ :stream | stream << super signature << '(' << stemmer signature << ')' ]
]
