"
I read a question that a person types.

```smalltalk
TextQuery parse: 'title:font read* -draft'. ""a TextAndQuery((title:font OR read*) AND NOT draft)""
TextQueryParser new requireAll; parse: 'old font'. ""a TextAndQuery(old AND font)""
(TextQueryParser new beLenient; parse: 'old (font') children size. ""2""
```

What a person can type:

- `old font`: one of the words, or both, which is better;
- `""old font""`: the words one after the other;
- `font*`: the words that start with it; `""old fon""*` for the last word of a phrase;
- `font~`: the words that are nearly the same; `font~1` and `font~2` say how many letters can be wrong;
- `title:font`, `title:""old font""`, `title:(old font)`: only in this field;
- `old AND font`, `old OR font`, `NOT font`, in capital letters; `-font` is the same as `NOT font`;
- `(old OR new) AND font`: brackets.

Words side by side belong together first, then NOT, then AND, then OR. What is asked not to be there is taken from the whole of the words beside it.

A question that is wrong gives a `TextQueryError` with the place. When I am lenient, I read it as plain words. The size of a question is limited, as a stranger can type it.

string, position: the question, and the character that comes next.
depth, count: how many brackets are open, and how many words there were.
fieldNames: the fields that exist, or nil when any name is right.
isLenient, requiresAll, readsUnknownFields: see `beLenient`, `requireAll` and `readUnknownFieldsAsWords`.
maximumSize, maximumWords, maximumDepth: the limits.
"
Class {
	#name : 'TextQueryParser',
	#superclass : 'Object',
	#instVars : [
		'string',
		'position',
		'depth',
		'count',
		'fieldNames',
		'isLenient',
		'requiresAll',
		'readsUnknownFields',
		'maximumSize',
		'maximumWords',
		'maximumDepth'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'testing' }
TextQueryParser >> atEnd [

	^ position > string size
]

{ #category : 'configuring' }
TextQueryParser >> beLenient [
	"Read a wrong question as plain words."

	isLenient := true
]

{ #category : 'configuring' }
TextQueryParser >> beStrict [
	"Signal an error for a wrong question. This is so when nobody says anything else."

	isLenient := false
]

{ #category : 'initialization' }
TextQueryParser >> initialize [

	super initialize.
	isLenient := requiresAll := readsUnknownFields := false.
	maximumSize := 10000.
	maximumWords := 200.
	maximumDepth := 50
]

{ #category : 'private' }
TextQueryParser >> isAt: aString [
	"Tell whether aString is the next word."

	^ (self isEndAt: position + aString size) and: [
		  position + aString size - 1 <= string size and: [ (string copyFrom: position to: position + aString size - 1) = aString ] ]
]

{ #category : 'testing' }
TextQueryParser >> isBeforeWord [
	"Tell whether something comes that readUnary can read, or that it can complain about."

	^ self atEnd not and: [ (string at: position) ~= $) and: [ (self isAt: 'AND') not and: [ (self isAt: 'OR') not ] ] ]
]

{ #category : 'testing' }
TextQueryParser >> isEndAt: anIndex [
	"Tell whether no word can go on at anIndex."

	^ anIndex > string size or: [
			  | character |
			  character := string at: anIndex.
			  (self isSpace: character) or: [ '()"' includes: character ] ]
]

{ #category : 'private' }
TextQueryParser >> isFieldFrom: start to: anIndex [
	"Tell whether a name and a colon are there."

	| name |
	((string at: anIndex) = $: and: [ anIndex > start ]) ifFalse: [ ^ false ].
	name := string copyFrom: start to: anIndex - 1.
	(name allSatisfy: [ :each | each isAlphaNumeric or: [ each = $_ ] ]) ifFalse: [ ^ false ].
	(fieldNames isNil or: [ fieldNames includes: name ]) ifTrue: [ ^ true ].
	readsUnknownFields ifFalse: [ self signal: 'There is no field ' , name at: start ].
	^ false
]

{ #category : 'testing' }
TextQueryParser >> isSpace: aCharacter [

	^ aCharacter isSeparator or: [ aCharacter isSpaceSeparator ]
]

{ #category : 'private' }
TextQueryParser >> join: aCollection [

	^ requiresAll
		  ifTrue: [ TextQuery all: aCollection ]
		  ifFalse: [ TextQuery any: aCollection ]
]

{ #category : 'configuring' }
TextQueryParser >> maximumDepth: anInteger [

	maximumDepth := anInteger
]

{ #category : 'configuring' }
TextQueryParser >> maximumSize: anInteger [

	maximumSize := anInteger
]

{ #category : 'configuring' }
TextQueryParser >> maximumWords: anInteger [

	maximumWords := anInteger
]

{ #category : 'private' }
TextQueryParser >> nested: aBlock at: aPosition [
	"Each level takes a part of the stack."

	depth := depth + 1.
	depth > maximumDepth ifTrue: [ self signal: ('Only {1} levels of brackets are possible' format: { maximumDepth }) at: aPosition ].
	^ aBlock value in: [ :result |
			  depth := depth - 1.
			  result ]
]

{ #category : 'private' }
TextQueryParser >> next [
	"Answer the next character, or nil."

	^ string at: position ifAbsent: [ nil ]
]

{ #category : 'reading' }
TextQueryParser >> parse: aString [
	"Any name of a field is right."

	^ self parse: aString fields: nil
]

{ #category : 'reading' }
TextQueryParser >> parse: aString fields: aCollection [
	"Answer the TextQuery of aString. aCollection has the names of the fields. A copy of me reads, so that several processes can use me."

	^ self copy read: aString fields: aCollection
]

{ #category : 'private' }
TextQueryParser >> questionFor: aString [
	"aString has no spaces. In some scripts it can have several words all the same."

	(TextUnspacedScripts areIn: aString) ifFalse: [ ^ TextQuery phrase: aString ].
	^ (TextQuery wordsIn: aString)
		  requiresAll: requiresAll;
		  maximumWords: maximumWords;
		  yourself
]

{ #category : 'private' }
TextQueryParser >> read: aString fields: aCollection [

	string := aString asString.
	fieldNames := aCollection.
	position := 1.
	depth := count := 0.
	^ isLenient
		  ifTrue: [
				  [ self readQuestion ]
					  on: TextQueryError
					  do: [ :error | error return: self readPlainWords ] ]
		  ifFalse: [ self readQuestion ]
]

{ #category : 'reading' }
TextQueryParser >> readAnd [

	| queries |
	queries := OrderedCollection with: self readNeighbours.
	[ self skipWord: 'AND' ] whileTrue: [
			self requireMoreAfter: 'AND'.
			queries add: self readNeighbours ].
	^ TextQuery all: queries
]

{ #category : 'reading' }
TextQueryParser >> readAtom [

	self next = $( ifTrue: [ ^ self readBrackets ].
	self next = $) ifTrue: [ self signal: 'This bracket was never opened' at: position ].
	count := count + 1.
	count > maximumWords ifTrue: [ self signal: ('A question can have at most {1} words' format: { maximumWords }) at: position ].
	^ self next = $"
		  ifTrue: [ self readPhrase ]
		  ifFalse: [ self readWord ]
]

{ #category : 'reading' }
TextQueryParser >> readBrackets [

	| start query |
	start := position.
	position := position + 1.
	self skipSpaces.
	self next = $) ifTrue: [ self signal: 'There is nothing between these brackets' at: start ].
	self atEnd ifTrue: [ self signal: 'This bracket is not closed' at: start ].
	query := self nested: [ self readOr ] at: start.
	self next = $) ifFalse: [ self signal: 'This bracket is not closed' at: start ].
	position := position + 1.
	self skipSpaces.
	^ query
]

{ #category : 'reading' }
TextQueryParser >> readDistanceFor: aString [

	position := position + 1.
	(self next isNotNil and: [ '12' includes: self next ]) ifFalse: [ ^ TextQuery fuzzy: aString ].
	position := position + 1.
	^ TextQuery fuzzy: aString distance: (string at: position - 1) digitValue
]

{ #category : 'reading' }
TextQueryParser >> readEndingOf: aString else: aBlock [
	"Read the star or the tilde after a word or a phrase. aBlock answers the question when there is none."

	| start query |
	start := position.
	query := self next = $*
		         ifTrue: [
				         position := position + 1.
				         TextQuery prefix: aString ]
		         ifFalse: [
				         self next = $~
					         ifTrue: [ self readDistanceFor: aString ]
					         ifFalse: [ aBlock value ] ].
	(position = start or: [ self isEndAt: position ]) ifFalse: [ self signal: 'This sign can only be at the end of a word' at: start ].
	self skipSpaces.
	^ query
]

{ #category : 'reading' }
TextQueryParser >> readFieldFrom: start [

	| name |
	name := string copyFrom: start to: position - 1.
	position := position + 1.
	((self isEndAt: position) and: [ self next ~= $( and: [ self next ~= $" ] ]) ifTrue: [
		self signal: ('A word must follow {1}:' format: { name }) at: position ].
	count := count - 1.
	^ (self nested: [ self readAtom ] at: start) inField: name
]

{ #category : 'reading' }
TextQueryParser >> readNeighbours [
	"Read the words that are side by side. What must not be there is taken from all the others."

	| wanted unwanted |
	wanted := OrderedCollection new.
	unwanted := OrderedCollection new.
	[
		| query |
		query := self readUnary.
		query isNegation
			ifTrue: [ unwanted add: query ]
			ifFalse: [ wanted add: query ].
		self isBeforeWord ] whileTrue.
	unwanted ifEmpty: [ ^ self join: wanted ].
	^ TextQuery all: (wanted ifEmpty: [ unwanted ] ifNotEmpty: [
				   (requiresAll
					    ifTrue: [ wanted ]
					    ifFalse: [ { (TextQuery any: wanted) } ]) , unwanted ])
]

{ #category : 'reading' }
TextQueryParser >> readOr [

	| queries |
	queries := OrderedCollection with: self readAnd.
	[ self skipWord: 'OR' ] whileTrue: [
			self requireMoreAfter: 'OR'.
			queries add: self readAnd ].
	^ TextQuery any: queries
]

{ #category : 'reading' }
TextQueryParser >> readPhrase [

	| stop text |
	stop := string indexOf: $" startingAt: position + 1.
	stop = 0 ifTrue: [ self signal: 'These quotes are not closed' at: position ].
	text := string copyFrom: position + 1 to: stop - 1.
	position := stop + 1.
	^ self readEndingOf: text else: [ TextQuery phrase: text ]
]

{ #category : 'private' }
TextQueryParser >> readPlainWords [
	"Take what the limits allow."

	| text words |
	text := string first: (string size min: maximumSize).
	words := text substrings: (text select: [ :each | self isSpace: each ]) asSet asArray.
	^ self join: ((words first: (words size min: maximumWords)) collect: [ :each | self questionFor: each ])
]

{ #category : 'private' }
TextQueryParser >> readQuestion [

	| query |
	string size > maximumSize ifTrue: [
		self signal: ('A question can have at most {1} characters' format: { maximumSize }) at: maximumSize + 1 ].
	self skipSpaces.
	self atEnd ifTrue: [ ^ TextOrQuery children: #(  ) ].
	query := self readOr.
	self atEnd ifFalse: [ self signal: 'This bracket was never opened' at: position ].
	^ query
]

{ #category : 'reading' }
TextQueryParser >> readUnary [

	| start |
	start := position.
	#( 'AND' 'OR' ) do: [ :each | (self skipWord: each) ifTrue: [ self signal: 'A word must come before ' , each at: start ] ].
	(self skipWord: 'NOT') ifTrue: [
			self requireMoreAfter: 'NOT'.
			^ self nested: [ self readUnary not ] at: start ].
	(self next = $- and: [ (self isEndAt: position + 1) not ]) ifTrue: [
			position := position + 1.
			^ self nested: [ self readUnary not ] at: start ].
	^ self readAtom
]

{ #category : 'configuring' }
TextQueryParser >> readUnknownFieldsAsWords [
	"Read at:put: or http://pharo.org as words, when there is no field with the name at or http."

	readsUnknownFields := true
]

{ #category : 'reading' }
TextQueryParser >> readWord [

	| start text |
	start := position.
	[ (self isEndAt: position) or: [ '*~' includes: (string at: position) ] ] whileFalse: [
			(self isFieldFrom: start to: position) ifTrue: [ ^ self readFieldFrom: start ].
			position := position + 1 ].
	text := string copyFrom: start to: position - 1.
	text ifEmpty: [ self signal: 'A word must come before this sign' at: position ].
	^ self readEndingOf: text else: [ self questionFor: text ]
]

{ #category : 'configuring' }
TextQueryParser >> requireAll [
	"Words side by side must all be there."

	requiresAll := true
]

{ #category : 'configuring' }
TextQueryParser >> requireAny [
	"Of words side by side, one is enough. This is so when nobody says anything else."

	requiresAll := false
]

{ #category : 'private' }
TextQueryParser >> requireMoreAfter: aString [
	"AND at the end of the question, or before a bracket that closes."

	self isBeforeWord ifTrue: [ ^ self ].
	self signal: 'A word must follow ' , aString at: position
]

{ #category : 'private' }
TextQueryParser >> signal: aString at: anInteger [

	TextQueryError signal: aString at: anInteger
]

{ #category : 'private' }
TextQueryParser >> skipSpaces [

	[ self atEnd not and: [ self isSpace: (string at: position) ] ] whileTrue: [ position := position + 1 ]
]

{ #category : 'private' }
TextQueryParser >> skipWord: aString [

	(self isAt: aString) ifFalse: [ ^ false ].
	position := position + aString size.
	self skipSpaces.
	^ true
]
