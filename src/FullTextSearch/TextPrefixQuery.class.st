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

In a script without spaces, a dictionary cannot know where the last word starts, as it is not finished. So I try the last words together too: `ประเท*` finds `ประเทศ`, where the dictionary knows `ประ` and `เท`.
"
Class {
	#name : 'TextPrefixQuery',
	#superclass : 'TextPhraseQuery',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'searching' }
TextPrefixQuery >> addParts: parts at: aPosition to: aPattern [
	"The last part is the start of a word."

	parts ifEmpty: [ ^ self ].
	parts allButLast doWithIndex: [ :each :index | aPattern add: (TextExactTerm string: each) at: aPosition + index - 1 ].
	aPattern add: (TextPrefixTerm string: parts last) at: aPosition + parts size - 1
]

{ #category : 'searching' }
TextPrefixQuery >> headOf: raws size: anInteger using: anAnalyzer [
	"Answer a pattern with the first words, which are whole."

	| pattern |
	pattern := TextPattern new.
	raws from: 1 to: anInteger do: [ :each |
			self
				addWords: each third
				of: each first
				at: each second
				to: pattern
				using: anAnalyzer ].
	^ pattern
]

{ #category : 'searching' }
TextPrefixQuery >> isJoined: raw with: next [
	"Tell whether nothing stands between two words of a script without spaces."

	^ raw fourth + raw first size = next fourth and: [
		  (TextUnspacedScripts includes: raw first last) and: [ TextUnspacedScripts includes: next first first ] ]
]

{ #category : 'searching' }
TextPrefixQuery >> joinedPatternsOf: raws using: anAnalyzer [
	"A dictionary does not know a word that is not finished, and cuts it into shorter ones. So the last words together can be the start of one word of a text. Only a few are tried, as a word is not long."

	| first joined |
	first := raws size.
	joined := raws last first.
	^ Array streamContents: [ :stream |
			  [ first > 1 and: [ raws size - first < 7 and: [ self isJoined: (raws at: first - 1) with: (raws at: first) ] ] ] whileTrue: [
					  | pattern |
					  first := first - 1.
					  joined := (raws at: first) first , joined.
					  pattern := self headOf: raws size: first - 1 using: anAnalyzer.
					  self addParts: (anAnalyzer partsOfWord: joined) at: (raws at: first) second to: pattern.
					  stream nextPut: pattern ] ]
]

{ #category : 'searching' }
TextPrefixQuery >> patternsFor: anAnalyzer [

	| raws |
	raws := OrderedCollection new.
	anAnalyzer rawWordsIn: string do: [ :start :raw :position :words |
			raws add: {
					raw.
					position.
					words.
					start } ].
	raws ifEmpty: [ ^ #(  ) ].
	^ (self patternsOf: raws using: anAnalyzer) , (self joinedPatternsOf: raws using: anAnalyzer)
]

{ #category : 'searching' }
TextPrefixQuery >> patternsOf: raws using: anAnalyzer [
	"The start of a word is cut into parts, but it cannot be stemmed. What the field makes of it as a whole word is good too. When both have as many words, one pattern says it."

	| last whole parts other |
	last := raws last.
	whole := self headOf: raws size: raws size using: anAnalyzer.
	parts := anAnalyzer partsIn: last first.
	parts ifEmpty: [
			^ whole isEmpty
				  ifTrue: [ #(  ) ]
				  ifFalse: [ { whole } ] ].
	other := self headOf: raws size: raws size - 1 using: anAnalyzer.
	self addParts: parts at: last second to: other.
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
