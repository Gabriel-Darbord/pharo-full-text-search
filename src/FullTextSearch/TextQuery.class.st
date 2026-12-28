"
I am a question to an index. I am made with messages, or from a text that a person types.

```smalltalk
((TextQuery word: 'font') | (TextQuery prefix: 'typo')) & (TextQuery word: 'old') not. ""a TextAndQuery((font OR typo*) AND NOT old)""
(TextQuery parse: 'font typo* -old'). ""a TextAndQuery((font OR typo*) AND NOT old)""
```

My class side makes the simple questions: `word:`, `phrase:`, `prefix:` and `fuzzy:`. My instances put them together: `&`, `|`, `not` and `inField:`. `TextQueryParser` describes what a person can type.

My subclasses answer `matchesIn:`, which finds the documents with their scores, and `explain:in:`, which says how the score of a document came to be. They can also answer `scorerIn:`, for a search that leaves out documents that are not among the best. When a subclass has none, mine uses `matchesIn:`, and the best hits are right all the same. A question whose words are all left out by the fields, such as `the` in an English text, is void: it finds nothing, and in a larger question it plays no part.
"
Class {
	#name : 'TextQuery',
	#superclass : 'Object',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextQuery class >> all: aCollection [
	"Answer a question for the documents that all the questions of aCollection find."

	^ aCollection size = 1
		  ifTrue: [ aCollection anyOne ]
		  ifFalse: [ TextAndQuery children: aCollection ]
]

{ #category : 'instance creation' }
TextQuery class >> any: aCollection [
	"Answer a question for the documents that one of the questions of aCollection finds."

	^ aCollection size = 1
		  ifTrue: [ aCollection anyOne ]
		  ifFalse: [ TextOrQuery children: aCollection ]
]

{ #category : 'instance creation' }
TextQuery class >> fuzzy: aString [
	"The size of the word says how many letters can be wrong."

	^ self fuzzy: aString distance: nil
]

{ #category : 'instance creation' }
TextQuery class >> fuzzy: aString distance: anInteger [

	^ TextFuzzyQuery string: aString distance: anInteger
]

{ #category : 'instance creation' }
TextQuery class >> parse: aString [

	^ TextQueryParser new parse: aString
]

{ #category : 'instance creation' }
TextQuery class >> phrase: aString [

	^ TextPhraseQuery string: aString
]

{ #category : 'instance creation' }
TextQuery class >> prefix: aString [

	^ TextPrefixQuery string: aString
]

{ #category : 'instance creation' }
TextQuery class >> word: aString [
	"A text of several words is a phrase."

	^ self phrase: aString
]

{ #category : 'instance creation' }
TextQuery class >> wordsIn: aString [
	"The words of a text in a script without spaces, such as Thai or Chinese. One of them is enough. In a field whose analyzer cannot cut the text into words, it is a phrase."

	^ TextWordsQuery string: aString
]

{ #category : 'combining' }
TextQuery >> & aQuery [

	^ TextQuery all: {
			  self.
			  aQuery }
]

{ #category : 'comparing' }
TextQuery >> = anObject [

	^ self class = anObject class and: [ self asString = anObject asString ]
]

{ #category : 'converting' }
TextQuery >> asString [
	"Answer the question as a person would type it."

	^ String streamContents: [ :stream | self writeOn: stream ]
]

{ #category : 'converting' }
TextQuery >> asUnwanted [
	"Answer the question that takes away what I find."

	^ self
]

{ #category : 'searching' }
TextQuery >> explain: aDocument in: aSearch [
	"Answer a TextExplanation, or nil when I do not find the document."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
TextQuery >> hash [

	^ self asString hash
]

{ #category : 'combining' }
TextQuery >> inField: aSymbol [
	"Answer the same question to one field."

	^ TextFieldQuery field: aSymbol query: self
]

{ #category : 'testing' }
TextQuery >> isNegation [

	^ false
]

{ #category : 'searching' }
TextQuery >> matchesIn: aSearch [
	"Answer the TextMatches of aSearch."

	^ self subclassResponsibility
]

{ #category : 'combining' }
TextQuery >> not [

	^ TextNotQuery query: self asUnwanted
]

{ #category : 'searching' }
TextQuery >> phrasesIn: aSearch do: aBlock [
	"Evaluate aBlock with each word or phrase that a text should have. aSearch searches the right fields during this."

	self subclassResponsibility
]

{ #category : 'printing' }
TextQuery >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self asString;
		nextPut: $)
]

{ #category : 'searching' }
TextQuery >> scorerIn: aSearch [
	"Answer a TextScorer of aSearch, for a search for the best hits. This one looks at all the documents first, which is right for each question. A subclass can do better, when the scores stay those of matchesIn:."

	^ aSearch scorerOfMatches: (self matchesIn: aSearch)
]

{ #category : 'printing' }
TextQuery >> strength [
	"Answer how strongly my parts belong together in a text: 1 for OR, 2 for AND, 3 for NOT, 4 for a word."

	^ 4
]

{ #category : 'printing' }
TextQuery >> writeOn: aStream [
	"Write what a person would type for me."

	self subclassResponsibility
]

{ #category : 'printing' }
TextQuery >> writeOn: aStream inside: anInteger [
	"anInteger is the strength of the question around me. A weaker one needs brackets."

	self strength > anInteger ifTrue: [ ^ self writeOn: aStream ].
	aStream nextPut: $(.
	self writeOn: aStream.
	aStream nextPut: $)
]

{ #category : 'combining' }
TextQuery >> | aQuery [

	^ TextQuery any: {
			  self.
			  aQuery }
]
