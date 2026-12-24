"
I ask for the words that start with my text.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'a font' 'two fonts' 'the fountain' ).
(index search: (TextQuery prefix: 'fon')) size. ""2""
(index search: '""the foun""*') size. ""1""
```

Of several words, only the last one is the start of a word. I also find what my text finds as a whole word: in an English field, `running*` finds the texts with `run`, as their words are kept without their endings. All the words that I find count as one word for the score.
"
Class {
	#name : 'TextPrefixQuery',
	#superclass : 'TextPhraseQuery',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'searching' }
TextPrefixQuery >> patternsFor: anAnalyzer [
	"The start of a word is cut into parts, but it cannot be stemmed. What the field makes of it as a whole word is good too. When both have as many words, one pattern says it."

	| raws last head parts whole other |
	raws := OrderedCollection new.
	anAnalyzer rawWordsIn: string do: [ :start :raw :position :words |
			raws add: {
					raw.
					position.
					words } ].
	raws ifEmpty: [ ^ #(  ) ].
	last := raws removeLast.
	head := TextPattern new.
	raws do: [ :each |
			self
				addWords: each third
				of: each first
				at: each second
				to: head
				using: anAnalyzer ].
	whole := head copy.
	self
		addWords: last third
		of: last first
		at: last second
		to: whole
		using: anAnalyzer.
	parts := anAnalyzer partsIn: last first.
	parts ifEmpty: [
			^ whole isEmpty
				  ifTrue: [ #(  ) ]
				  ifFalse: [ { whole } ] ].
	other := head copy.
	parts allButLast doWithIndex: [ :each :index | other add: (TextExactTerm string: each) at: last second + index - 1 ].
	other add: (TextPrefixTerm string: parts last) at: last second + parts size - 1.
	last third ifEmpty: [ ^ { other } ].
	^ whole offsets = other offsets
		  ifTrue: [ { (other mergedWith: whole) } ]
		  ifFalse: [
				  {
					  other.
					  whole } ]
]

{ #category : 'printing' }
TextPrefixQuery >> writeOn: aStream [

	super writeOn: aStream.
	aStream nextPut: $*
]
