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
