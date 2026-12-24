Class {
	#name : 'TextQueryParserTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextQueryParserTest >> assert: aString isWrongAt: anInteger saying: aMessage [

	[ TextQuery parse: aString ]
		on: TextQueryError
		do: [ :error | ^ self assert: aString -> error place -> error messageText equals: aString -> anInteger -> aMessage ].
	self fail: aString , ' is not wrong'
]

{ #category : 'running' }
TextQueryParserTest >> assert: aString means: aQuery [

	self assert: (TextQuery parse: aString) equals: aQuery
]

{ #category : 'tests' }
TextQueryParserTest >> testAnyTextIsReadOrRefused [

	| random signs lenient |
	random := Random seed: 9.
	signs := #( 'a' 'b1' 'AND' 'OR' 'NOT' '(' ')' '"' '*' '~' '1' ':' '-' ' ' ' ' ).
	lenient := TextQueryParser new
		           beLenient;
		           yourself.
	2000 timesRepeat: [
			| text query |
			text := '' join: ((1 to: (random nextInteger: 12)) collect: [ :each | signs atRandom: random ]).
			query := [ TextQuery parse: text ]
				         on: TextQueryError
				         do: [ :error |
						         self assert: (error place between: 1 and: text size + 1).
						         lenient parse: text ].
			self assert: query isNotNil ]
]

{ #category : 'tests' }
TextQueryParserTest >> testConnections [

	| a b c |
	a := self word: 'a'.
	b := self word: 'b'.
	c := self word: 'c'.
	self assert: 'a AND b OR c' means: a & b | c.
	self assert: 'a OR b AND c' means: a | (b & c).
	self assert: '(a OR b) AND c' means: a | b & c.
	self assert: 'a b AND c' means: a | b & c.
	self assert: 'NOT a' means: a not.
	self assert: '-a' means: a not.
	self assert: 'NOT (a b)' means: (a | b) not.
	self assert: 'a b -c' means: a | b & c not.
	self assert: '-c a b' means: a | b & c not.
	self assert: 'a AND NOT b' means: a & b not.
	self assert: 'a AND b AND c' means: a & b & c.
	self assert: 'a OR b OR c' means: a | b | c
]

{ #category : 'tests' }
TextQueryParserTest >> testEmpty [

	self assertEmpty: (TextQuery parse: '') children.
	self assertEmpty: (TextQuery parse: '  ') children
]

{ #category : 'tests' }
TextQueryParserTest >> testFields [

	self assert: 'title:font' means: ((self word: 'font') inField: #title).
	self assert: 'title:"old font"' means: ((TextQuery phrase: 'old font') inField: #title).
	self assert: 'title:fon* old' means: ((TextQuery prefix: 'fon') inField: #title) | (self word: 'old').
	self assert: 'title:(old font)' means: ((self word: 'old') | (self word: 'font') inField: #title)
]

{ #category : 'tests' }
TextQueryParserTest >> testLenient [

	| parser |
	parser := TextQueryParser new
		          beLenient;
		          yourself.
	self assert: (parser parse: 'a (b* AND') equals: (self word: 'a') | (self word: '(b*') | (self word: 'AND').
	self assert: (parser parse: 'a AND b') equals: (self word: 'a') & (self word: 'b').
	self assert: (parser parse: ('a) ' repeat: 5000)) children size equals: 200.
	self
		should: [
				parser
					beStrict;
					parse: 'a (' ]
		raise: TextQueryError
]

{ #category : 'tests' }
TextQueryParserTest >> testLimits [

	| brackets |
	brackets := '(' repeat: 60.
	self assert: brackets , 'a' isWrongAt: 51 saying: 'Only 50 levels of brackets are possible'.
	self assert: ('-' repeat: 60) , 'a' isWrongAt: 51 saying: 'Only 50 levels of brackets are possible'.
	self assert: ('a ' repeat: 201) isWrongAt: 401 saying: 'A question can have at most 200 words'.
	self assert: ('a' repeat: 1000000) isWrongAt: 10001 saying: 'A question can have at most 10000 characters'.
	self assert: (TextQuery parse: ('a ' repeat: 200)) children size equals: 200
]

{ #category : 'tests' }
TextQueryParserTest >> testMistakes [

	self assert: 'a AND' isWrongAt: 6 saying: 'A word must follow AND'.
	self assert: 'a OR )' isWrongAt: 6 saying: 'A word must follow OR'.
	self assert: 'a AND OR b' isWrongAt: 7 saying: 'A word must follow AND'.
	self assert: 'OR a' isWrongAt: 1 saying: 'A word must come before OR'.
	self assert: 'a NOT' isWrongAt: 6 saying: 'A word must follow NOT'.
	self assert: 'a (b c' isWrongAt: 3 saying: 'This bracket is not closed'.
	self assert: 'a (' isWrongAt: 3 saying: 'This bracket is not closed'.
	self assert: 'a b) c' isWrongAt: 4 saying: 'This bracket was never opened'.
	self assert: ')' isWrongAt: 1 saying: 'This bracket was never opened'.
	self assert: 'a ( )' isWrongAt: 3 saying: 'There is nothing between these brackets'.
	self assert: 'a "b c' isWrongAt: 3 saying: 'These quotes are not closed'.
	self assert: 'a *' isWrongAt: 3 saying: 'A word must come before this sign'.
	self assert: 'a*b' isWrongAt: 2 saying: 'This sign can only be at the end of a word'.
	self assert: 'a~3' isWrongAt: 2 saying: 'This sign can only be at the end of a word'.
	self assert: 'a**' isWrongAt: 2 saying: 'This sign can only be at the end of a word'.
	self assert: 'title: a' isWrongAt: 7 saying: 'A word must follow title:'
]

{ #category : 'tests' }
TextQueryParserTest >> testPrintedQueriesAreReadBack [

	| questions |
	questions := TextRandomQuestions seed: 5.
	500 timesRepeat: [
			| query |
			query := questions query.
			self assert: (TextQuery parse: query asString) equals: query ]
]

{ #category : 'tests' }
TextQueryParserTest >> testRequireAll [

	| parser |
	parser := TextQueryParser new
		          requireAll;
		          yourself.
	self assert: (parser parse: 'a b -c') equals: (TextQuery all: {
				 (self word: 'a').
				 (self word: 'b').
				 (self word: 'c') not }).
	self assert: (parser parse: 'a b OR c') equals: (self word: 'a') & (self word: 'b') | (self word: 'c').
	self
		assert: (parser
				 requireAny;
				 parse: 'a b')
		equals: (self word: 'a') | (self word: 'b')
]

{ #category : 'tests' }
TextQueryParserTest >> testSpaces [
	"A Japanese keyboard types a wide space."

	self
		assert: (String streamContents: [ :stream | stream << 'old' << (Character value: 16r3000) asString << 'font' ])
		means: (self word: 'old') | (self word: 'font')
]

{ #category : 'tests' }
TextQueryParserTest >> testUnknownFields [

	| parser |
	parser := TextQueryParser new.
	self should: [ parser parse: 'old http://pharo.org' fields: #( #title ) ] raise: TextQueryError.
	self assert: (parser parse: 'title:a' fields: #( #title )) equals: ((self word: 'a') inField: #title).
	parser readUnknownFieldsAsWords.
	self assert: (parser parse: 'at:put:' fields: #( #title )) equals: (self word: 'at:put:')
]

{ #category : 'tests' }
TextQueryParserTest >> testWords [

	self assert: 'font' means: (self word: 'font').
	self
		assert: ' old
 font '
		means: (self word: 'old') | (self word: 'font').
	self assert: '"old font"' means: (TextQuery phrase: 'old font').
	self assert: 'font*' means: (TextQuery prefix: 'font').
	self assert: '"old fon"*' means: (TextQuery prefix: 'old fon').
	self assert: 'font~' means: (TextQuery fuzzy: 'font').
	self assert: 'font~2' means: (TextQuery fuzzy: 'font' distance: 2).
	self assert: 'well-known' means: (self word: 'well-known').
	self assert: 'and or not' means: (self word: 'and') | (self word: 'or') | (self word: 'not').
	self assert: '"AND"' means: (self word: 'AND').
	self assert: 'ANDROID' means: (self word: 'ANDROID')
]

{ #category : 'running' }
TextQueryParserTest >> word: aString [

	^ TextQuery word: aString
]
