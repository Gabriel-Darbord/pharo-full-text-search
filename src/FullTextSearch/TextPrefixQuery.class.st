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

In a script without spaces, a dictionary cuts a text by what comes next. When the last word is not finished, it can cut the words before it in another way than in a text. So I try each place where the last word can start: `ร้านอาห*` finds `ร้านอาหาร`, although the dictionary makes `ร้า` and `นอาห` of the unfinished text.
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
TextPrefixQuery >> firstJoinedOf: raws [
	"Answer the index of the first of the last words that stand together, without a space."

	| first |
	first := raws size.
	[ first > 1 and: [ self isJoined: (raws at: first - 1) with: (raws at: first) ] ] whileTrue: [ first := first - 1 ].
	^ first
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
TextPrefixQuery >> is: head theStartOf: raws [
	"Tell whether head has all the words of raws but the last one."

	^ head size = (raws size - 1) and: [ (1 to: head size) allSatisfy: [ :index | (head at: index) first = (raws at: index) first ] ]
]

{ #category : 'searching' }
TextPrefixQuery >> isJoined: raw with: next [
	"Tell whether nothing stands between two words of a script without spaces."

	^ raw fourth + raw first size = next fourth and: [
		  (TextUnspacedScripts includes: raw first last) and: [ TextUnspacedScripts includes: next first first ] ]
]

{ #category : 'searching' }
TextPrefixQuery >> joinedPatternsOf: raws using: anAnalyzer [
	"A dictionary cuts a text by what comes next, and here the last word is not finished. So it can cut the words before it in another way than in a text: it makes `ร้า` and `นอาห` of `ร้านอาห`, but `ร้าน` and `อาหาร` of `ร้านอาหาร`. The last word of my text can start at any character of the words that stand together at its end. I try them all, and the analyzer cuts what is before. The cut that raws has already is left out, as each place would count two times."

	| first position run |
	(TextUnspacedScripts includes: raws last first first) ifFalse: [ ^ #(  ) ].
	first := self firstJoinedOf: raws.
	position := (raws at: first) second.
	run := String streamContents: [ :stream | raws from: first to: raws size do: [ :each | stream nextPutAll: each first ] ].
	^ Array streamContents: [ :stream |
			  (self lastStartsIn: run) do: [ :start |
					  | cut head |
					  cut := self rawsIn: (run first: start - 1) at: position using: anAnalyzer.
					  head := (raws first: first - 1) , cut.
					  (self is: head theStartOf: raws) ifFalse: [
							  | pattern |
							  pattern := self headOf: head size: head size using: anAnalyzer.
							  self addParts: (anAnalyzer partsOfWord: (run allButFirst: start - 1)) at: position + cut size to: pattern.
							  stream nextPut: pattern ] ] ]
]

{ #category : 'searching' }
TextPrefixQuery >> lastStartsIn: aString [
	"Answer where the last word of aString can start. A vowel sign does not start a word. No word of the dictionaries for Thai, Lao, Khmer and Burmese has more than 23 characters, so only the last ones are tried."

	| starts |
	starts := OrderedCollection new.
	TextWordBreaker new wordsIn: aString do: [ :start :stop | starts add: start ].
	^ starts last: (starts size min: 24)
]

{ #category : 'searching' }
TextPrefixQuery >> patternsFor: anAnalyzer [

	| raws |
	raws := self rawsIn: string at: 1 using: anAnalyzer.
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

{ #category : 'searching' }
TextPrefixQuery >> rawsIn: aString at: aPosition using: anAnalyzer [
	"Answer for each word of aString: the word, its position, what the analyzer makes of it, and where it starts. aPosition is that of the first one."

	^ Array streamContents: [ :stream |
			  anAnalyzer rawWordsIn: aString do: [ :start :raw :position :words |
					  stream nextPut: {
							  raw.
							  (aPosition + position - 1).
							  words.
							  start } ] ]
]

{ #category : 'printing' }
TextPrefixQuery >> writeOn: aStream [

	super writeOn: aStream.
	aStream nextPut: $*
]
