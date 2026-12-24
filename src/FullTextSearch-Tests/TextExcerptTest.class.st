Class {
	#name : 'TextExcerptTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextExcerptTest >> assert: aString for: aQuestion size: anInteger shows: anotherString [

	self assert: ((self excerptOf: aString for: aQuestion size: anInteger) markedFrom: '[' to: ']') equals: anotherString
]

{ #category : 'running' }
TextExcerptTest >> excerptOf: aString for: aQuestion size: anInteger [

	| index |
	index := (TextIndex of: #yourself)
		         add: aString;
		         yourself.
	^ (index search: aQuestion) first excerptOfSize: anInteger
]

{ #category : 'running' }
TextExcerptTest >> hitIn: aString for: aQuestion within: aDuration [

	| index |
	index := (TextIndex of: #yourself)
		         timeLimit: aDuration;
		         add: aString;
		         yourself.
	^ (index search: aQuestion) first
]

{ #category : 'running' }
TextExcerptTest >> slowBestOf: places size: anInteger [
	"Look at every piece of the text that starts with a place."

	| pieces |
	pieces := (1 to: places size) collect: [ :first |
			          | last |
			          last := (first + 1 to: places size)
				                  detect: [ :each | (places at: each) stop - (places at: first) start >= anInteger ]
				                  ifNone: [ places size + 1 ].
			          places copyFrom: first to: last - 1 ].
	^ pieces detectMax: [ :each | (each collect: [ :place | place query ] as: IdentitySet) size * 1000 + each size ]
]

{ #category : 'tests' }
TextExcerptTest >> testALongWord [
	"It is cut at the size that was asked for."

	self
		assert: (String streamContents: [ :stream | stream << 'a ' << ('b' repeat: 500) << ' c' ])
		for: 'b*'
		size: 10
		shows: '… [bbbbbbbbbb] …'
]

{ #category : 'tests' }
TextExcerptTest >> testBoldText [

	| text |
	text := (self excerptOf: 'Old fonts' for: 'fonts' size: 50) asText.
	self assert: text asString equals: 'Old fonts'.
	self assertEmpty: (text attributesAt: 1).
	self assert: (text attributesAt: 5) equals: { TextEmphasis bold }
]

{ #category : 'tests' }
TextExcerptTest >> testEveryKindOfQuestion [

	self
		assert: 'fonts fnot front'
		for: 'font*'
		size: 50
		shows: '[fonts] fnot front'.
	self
		assert: 'fonts fnot front'
		for: 'font~'
		size: 50
		shows: '[fonts] [fnot] [front]'.
	self
		assert: 'fonts fnot front'
		for: 'fonts -old'
		size: 50
		shows: '[fonts] fnot front'.
	self
		assert: 'fonts fnot front'
		for: 'NOT old'
		size: 50
		shows: 'fonts fnot front'
]

{ #category : 'tests' }
TextExcerptTest >> testHardQuestionsEnd [
	"What a stranger can type to make a server busy: words that are everywhere in a long text."

	| text |
	text := 'the pear plum pie cat ' repeat: 5000.
	{
		('the ' repeat: 200).
		('p* ' repeat: 200).
		(String streamContents: [ :stream | 1 to: 20 do: [ :each | stream << '"' << ('the pear plum pie cat ' repeat: each) << '" ' ] ]) }
		do: [ :question |
				| hit time |
				hit := self hitIn: text for: question within: 1 second.
				time := [
					        [ hit excerpt ]
						        on: TextSearchTimeout
						        do: [ :error | nil ] ] timeToRun.
				self assert: time < 5 seconds ]
]

{ #category : 'tests' }
TextExcerptTest >> testManyDifferentWords [
	"One start of a word can stand for all the words of a long text."

	| text |
	text := ' ' join: ((1 to: 20000) collect: [ :each | 'w' , each asString ]).
	self assert: (self hitIn: text for: 'w*' within: 10 seconds) places size equals: 20000
]

{ #category : 'tests' }
TextExcerptTest >> testPartsOfAName [

	| index hit |
	index := TextIndex new
		         field: #code of: #yourself analyzer: TextAnalyzer code;
		         yourself.
	index add: 'self readStreamDo: aBlock'.
	hit := (index search: 'stream') first.
	self assert: (hit excerpt markedFrom: '[' to: ']') equals: 'self read[Stream]Do: aBlock'.
	hit := (index search: 'readStream') first.
	self assert: hit places size equals: 1.
	self assert: hit places first string equals: 'readStream'.
	self assert: hit places first start equals: 6
]

{ #category : 'tests' }
TextExcerptTest >> testRepeatedWords [
	"A word that comes twice in the question has its places once, also when one of them is for a field."

	| index hit |
	index := TextIndex new
		         field: #title of: #first;
		         field: #text of: #last;
		         yourself.
	index add: #( 'Old fonts' 'New fonts' ).
	hit := (index search: 'fonts title:fonts fonts font* font* title:old') first.
	self assert: (hit places collect: [ :each | each field -> each string ]) equals: {
			(#title -> 'Old').
			(#title -> 'fonts').
			(#title -> 'fonts').
			(#text -> 'fonts').
			(#text -> 'fonts') }
]

{ #category : 'tests' }
TextExcerptTest >> testSpaces [

	self
		assert: 'One

   two	three  '
		for: 'two'
		size: 100
		shows: 'One [two] three '
]

{ #category : 'tests' }
TextExcerptTest >> testTheBestField [

	| index hit |
	index := TextIndex new
		         field: #title of: #first;
		         field: #text of: #last;
		         yourself.
	index
		add: #( 'Fonts' 'A long text about fonts' );
		add: #( 'Letters' 'x' ).
	hit := (index search: 'fonts') first.
	self assert: hit excerpt field equals: #text.
	self assert: (hit excerptOf: #title ofSize: 50) asString equals: 'Fonts'.
	self should: [ hit excerptOf: #other ofSize: 50 ] raise: TextIndexError.
	self assert: (hit places collect: [ :each | each field ]) equals: #( #title #text ).
	self assert: (index search: 'letters') first excerpt field equals: #title
]

{ #category : 'tests' }
TextExcerptTest >> testTheBestPart [
	"Two different words say more than the same word twice."

	| text |
	text := String streamContents: [ :stream |
		        stream << 'font font font ' << ('x ' repeat: 100) << 'old font ' << ('y ' repeat: 100) ].
	self
		assert: text
		for: 'font old'
		size: 21
		shows: '… x x x [old] [font] y y y …'
]

{ #category : 'tests' }
TextExcerptTest >> testTheBestPartOfManyPlaces [
	"The quick way answers the same as the simple one."

	| random queries |
	random := Random seed: 67.
	queries := #( 'a' 'b' 'c' 'd' ) collect: [ :each | TextQuery word: each ].
	500 timesRepeat: [
			| start places size |
			start := 1.
			places := (1 to: (random nextInteger: 30)) collect: [ :each |
					          start := start + (random nextInteger: 8) - 1.
					          TextPlace
						          field: #text
						          start: start
						          stop: start + (random nextInteger: 10)
						          string: ''
						          query: (queries atRandom: random) ].
			size := random nextInteger: 60.
			self assert: (TextExcerpt new bestOf: places size: size) equals: (self slowBestOf: places size: size) ]
]

{ #category : 'tests' }
TextExcerptTest >> testTheTextHasChanged [

	| texts index hit |
	texts := { 'old font' }.
	index := (TextIndex of: [ :number | texts at: number ])
		         add: 1;
		         yourself.
	hit := (index search: 'font') first.
	texts at: 1 put: 'something else'.
	self assertEmpty: hit places.
	self assert: hit excerpt asString equals: 'something else'
]

{ #category : 'tests' }
TextExcerptTest >> testTimeLimit [
	"It is there for the places and the excerpt too."

	| index hit |
	index := (TextIndex of: #yourself)
		         add: 'old fonts';
		         yourself.
	hit := (index search: 'fonts') first.
	index timeLimit: 0 seconds.
	self should: [ hit places ] raise: TextSearchTimeout.
	self should: [ hit excerpt ] raise: TextSearchTimeout.
	hit := (index
		        timeLimit: nil;
		        search: 'fonts') first.
	self assert: hit places size equals: 1
]

{ #category : 'tests' }
TextExcerptTest >> testWholeText [

	self
		assert: 'Old fonts, new fonts.'
		for: 'fonts'
		size: 100
		shows: 'Old [fonts], new [fonts].'.
	self
		assert: 'Old fonts, new fonts.'
		for: '"fonts new" old'
		size: 100
		shows: '[Old] [fonts, new] fonts.'
]
