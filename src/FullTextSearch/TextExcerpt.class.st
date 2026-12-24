"
I am a short piece of a text, around the words that were found.

```smalltalk
| index excerpt |
index := TextIndex of: [ :text | text ].
index add: 'A long text about many things, and one of them is the shape of old fonts in books, which is a long story.'.
excerpt := (index search: 'fonts') first excerptOfSize: 40.
excerpt asString. ""'… the shape of old fonts in books, which …'""
(excerpt markedFrom: '<b>' to: '</b>'). ""'… the shape of old <b>fonts</b> in books, which …'""
```

I show the part of the text that has the most different words of the question. Lines and wide spaces become one space.

`asText` answers the words that were found in bold, for a Morphic or Spec window. `do:` gives the pieces one by one, to write them in another way: for a web page, the special characters of each piece must be replaced.

field: the name of the field that the text comes from.
pieces: associations from a string to true, when it was found.
startsText, endsText: whether I start and end with the text.
textSize: the size of the whole text.
found: how many different words and phrases of the question I show.
"
Class {
	#name : 'TextExcerpt',
	#superclass : 'Object',
	#instVars : [
		'field',
		'pieces',
		'startsText',
		'endsText',
		'textSize',
		'found'
	],
	#category : 'FullTextSearch-Answer',
	#package : 'FullTextSearch',
	#tag : 'Answer'
}

{ #category : 'instance creation' }
TextExcerpt class >> field: aSymbol text: aString places: aCollection size: anInteger [
	"aCollection has the places in the order of the text. Show about anInteger characters."

	^ self new
		  setField: aSymbol
		  text: aString
		  places: aCollection
		  size: (anInteger max: 1)
]

{ #category : 'converting' }
TextExcerpt >> asString [

	^ self markedFrom: '' to: ''
]

{ #category : 'converting' }
TextExcerpt >> asText [
	"Answer the excerpt with the words that were found in bold."

	| text start |
	text := self asString asText.
	start := 1.
	self do: [ :piece :isFound |
			isFound ifTrue: [ text addAttribute: TextEmphasis bold from: start to: start + piece size - 1 ].
			start := start + piece size ].
	^ text
]

{ #category : 'private' }
TextExcerpt >> bestOf: places size: anInteger [
	"Answer the places that go together in a piece of the text, with the most different words of the question, then with the most places. A text can have very many places, so I go through them once: when the first place moves on, the last one never goes back."

	| counts last best bestValue |
	counts := IdentityDictionary new.
	last := 0.
	best := 1 to: 0.
	bestValue := 0 -> 0.
	places doWithIndex: [ :place :first |
			| value |
			[ last < first or: [ last < places size and: [ (places at: last + 1) stop - place start < anInteger ] ] ] whileTrue: [
					last := last + 1.
					counts at: (places at: last) query update: [ :count | count + 1 ] initial: [ 1 ] ].
			value := counts size -> (last - first + 1).
			(value key > bestValue key or: [ value key = bestValue key and: [ value value > bestValue value ] ]) ifTrue: [
					bestValue := value.
					best := first to: last ].
			(counts at: place query) = 1
				ifTrue: [ counts removeKey: place query ]
				ifFalse: [ counts at: place query update: [ :count | count - 1 ] initial: [ 0 ] ] ].
	^ places copyFrom: best first to: best last
]

{ #category : 'enumerating' }
TextExcerpt >> do: aBlock [
	"Evaluate aBlock with each piece, and whether it is what was found. Several spaces and lines become one space."

	| isAfterSpace |
	startsText ifFalse: [ aBlock value: '… ' value: false ].
	isAfterSpace := true.
	pieces do: [ :piece |
			| string |
			string := String streamContents: [ :stream |
					          piece key do: [ :each |
							          each isSeparator
								          ifFalse: [ stream nextPut: each ]
								          ifTrue: [ isAfterSpace ifFalse: [ stream space ] ].
							          isAfterSpace := each isSeparator ] ].
			string ifNotEmpty: [ aBlock value: string value: piece value ] ].
	endsText ifFalse: [
			aBlock
				value: (isAfterSpace
						 ifTrue: [ '…' ]
						 ifFalse: [ ' …' ])
				value: false ]
]

{ #category : 'accessing' }
TextExcerpt >> field [

	^ field
]

{ #category : 'accessing' }
TextExcerpt >> found [

	^ found
]

{ #category : 'testing' }
TextExcerpt >> isBetterThan: anExcerpt [

	^ found > anExcerpt found or: [ found = anExcerpt found and: [ textSize > anExcerpt textSize ] ]
]

{ #category : 'testing' }
TextExcerpt >> isEmpty [

	^ pieces isEmpty
]

{ #category : 'private' }
TextExcerpt >> limitsIn: aString around: places size: anInteger [
	"Answer the first and the last character to show: about as much before the places as after them, and no part of a word."

	| first last from to |
	aString ifEmpty: [ ^ #( 1 0 ) ].
	first := places ifEmpty: [ 1 ] ifNotEmpty: [ places first start ].
	last := places
		        ifEmpty: [ 1 ]
		        ifNotEmpty: [ (places inject: first into: [ :highest :each | highest max: each stop ]) min: first + anInteger - 1 ].
	from := first - (anInteger - (last - first + 1) // 2) max: 1.
	to := from + anInteger - 1 min: aString size.
	from := from min: (to - anInteger + 1 max: 1).
	[ from > 1 and: [ from < first and: [ (aString at: from - 1) isSeparator not ] ] ] whileTrue: [ from := from + 1 ].
	[ to < aString size and: [ to > last and: [ (aString at: to + 1) isSeparator not ] ] ] whileTrue: [ to := to - 1 ].
	^ {
		  from.
		  to }
]

{ #category : 'converting' }
TextExcerpt >> markedFrom: aString to: anotherString [
	"Answer the excerpt with aString before each word that was found, and anotherString after it. For HTML, use do: and replace the special characters of each piece."

	^ String streamContents: [ :stream |
			  self do: [ :piece :isFound |
					  isFound ifTrue: [ stream nextPutAll: aString ].
					  stream nextPutAll: piece.
					  isFound ifTrue: [ stream nextPutAll: anotherString ] ] ]
]

{ #category : 'private' }
TextExcerpt >> piecesOf: aString from: start to: stop places: places [
	"Places can share characters, and can start before the excerpt or end after it. So I take from each place only what is in the excerpt and in no place before it."

	| next |
	next := start.
	^ Array streamContents: [ :stream |
			  places do: [ :each |
					  | first last |
					  first := each start max: next.
					  last := each stop min: stop.
					  first <= last ifTrue: [
							  first > next ifTrue: [ stream nextPut: (aString copyFrom: next to: first - 1) -> false ].
							  stream nextPut: (aString copyFrom: first to: last) -> true.
							  next := last + 1 ] ].
			  next <= stop ifTrue: [ stream nextPut: (aString copyFrom: next to: stop) -> false ] ]
]

{ #category : 'printing' }
TextExcerpt >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: (self markedFrom: '[' to: ']');
		nextPut: $)
]

{ #category : 'initialization' }
TextExcerpt >> setField: aSymbol text: aString places: aCollection size: anInteger [

	| shown limits |
	field := aSymbol.
	textSize := aString size.
	shown := self bestOf: aCollection size: anInteger.
	found := (shown collect: [ :each | each query ] as: IdentitySet) size.
	limits := self limitsIn: aString around: shown size: anInteger.
	startsText := limits first = 1.
	endsText := limits last = textSize.
	pieces := self
		          piecesOf: aString
		          from: limits first
		          to: limits last
		          places: aCollection
]

{ #category : 'accessing' }
TextExcerpt >> textSize [

	^ textSize
]
