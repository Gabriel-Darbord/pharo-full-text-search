Class {
	#name : 'TextStepTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextStepTest >> assert: aStep converts: pairs [

	pairs pairsDo: [ :word :expected | self assert: word -> (aStep convert: word) equals: word -> expected ]
]

{ #category : 'tests' }
TextStepTest >> testASCII [

	0 to: 127 do: [ :codePoint |
			| character |
			character := codePoint asCharacter.
			self assert: (TextWordBreaker new isAlphaNumeric: codePoint) equals: character isAlphaNumeric.
			self assert: (TextNameSplittingStep new isSeparator: character) equals: (character isAlphaNumeric or: [ character = $' ]) not ]
]

{ #category : 'tests' }
TextStepTest >> testComposition [

	| step |
	step := TextCompositionStep new.
	#( #( 16r65 16r301 ) #( 16rE9 ) #( 16r75 16r304 16r308 ) #( 16r1E7B ) #( 16r75 16r308 16r304 ) #( 16r1D6 ) #( 16r61 16r302 16r323 )
	   #( 16r1EAD ) #( 16r2019 ) #( 16r27 ) #( 16r439 ) #( 16r439 ) #( 16r1F71 ) #( 16r3AC ) #( 16r915 16r93C ) #( 16r915 16r93C ) )
		pairsDo: [ :codes :expected |
			self assert: ((step convert: (String withAll: (codes collect: #asCharacter))) asArray collect: #asInteger) equals: expected ]
]

{ #category : 'tests' }
TextStepTest >> testFolding [

	self
		assert: TextFoldingStep new
		converts:
			#( 'abc' 'abc' 'été' 'ete' 'straße' 'strasse' 'łódź' 'lodz' 'λόγος' 'λογοσ' 'ёж' 'еж' 'київ' 'київ' 'أب' 'اب' 'हिन्दी' 'हिन्दी'
			   'が' 'が' ).
	self assert: (TextFoldingStep new convert: (String with: 16r301 asCharacter)) isNil
]

{ #category : 'tests' }
TextStepTest >> testLowercase [

	self assert: TextLowercaseStep new converts: #( 'abc' 'abc' 'ABC' 'abc' 'ÉTÉ' 'été' 'Київ' 'київ' 'İI' 'ii' ).
	self assert: TextLowercaseStep turkic converts: #( 'İI' 'iı' )
]

{ #category : 'tests' }
TextStepTest >> testNameSplitting [

	#( 'readStreamDo:' #( 'read' 'Stream' 'Do' ) 'XMLParser' #( 'XML' 'Parser' ) 'at:ifAbsent:' #( 'at' 'if' 'Absent' )
	   'foo_bar' #( 'foo' 'bar' ) 'utf8Decode' #( 'utf' '8' 'Decode' ) 'HTTP2' #( 'HTTP' '2' ) 'word' #( 'word' ) '_' #(  ) 'don''t'
	   #( 'don''t' ) ) pairsDo: [ :name :parts |
		self assert: name -> (TextNameSplittingStep new partsOf: name) equals: name -> parts ]
]

{ #category : 'tests' }
TextStepTest >> testQuickWaysChangeNothing [
	"A word in ASCII is quick for most steps. With a letter such as ề at its end it takes the long way."

	| random characters splitting |
	random := Random seed: 5.
	characters := (33 to: 126) collect: [ :each | each asCharacter ] as: String.
	splitting := TextNameSplittingStep new.
	2000 timesRepeat: [
			| word |
			word := (1 to: (random nextInteger: 9)) collect: [ :each | characters atRandom: random ] as: String.
			(random nextInteger: 2) = 1 ifTrue: [ word := word select: [ :each | each isLetter ] ].
			{
				TextLowercaseStep new.
				TextLowercaseStep turkic.
				TextCompositionStep new.
				TextFoldingStep new } do: [ :step |
					| long |
					long := step convert: word , 'ề'.
					self assert: (step convert: word) equals: (long first: word size) ].
			self
				assert: ((splitting wordsFrom: (self wordOf: word)) collect: [ :each | each string ] as: Array)
				equals: (splitting partsOf: word) ]
]

{ #category : 'tests' }
TextStepTest >> testSignatures [
	"Two steps that do not do the same have another signature."

	| steps |
	steps := {
		         TextLowercaseStep new.
		         TextLowercaseStep turkic.
		         TextFoldingStep new.
		         TextCompositionStep new.
		         TextNameSplittingStep new.
		         (TextStopWordStep forLanguage: 'french').
		         (TextStopWordStep forLanguage: 'english').
		         (TextStopWordStep words: #( 'a' )).
		         (TextStemStep forLanguage: 'french').
		         (TextStemStep forLanguage: 'english').
		         (TextBlockStep named: 'x' converting: [ :each | each ]) }.
	self assert: (steps collect: #signature as: Set) size equals: steps size
]

{ #category : 'tests' }
TextStepTest >> testStemIsNeverEmpty [

	self
		assert: (TextStemStep stemmer: (TextBlockStep named: 'none' converting: [ :each | '' ])) signature
		equals: 'TextStemStep(TextBlockStep(none))'.
	self assert: (TextStemStep forLanguage: 'english') converts: #( 'ponies' 'poni' )
]

{ #category : 'tests' }
TextStepTest >> testStopWords [

	self assert: (TextStopWordStep forLanguage: 'french') converts: #( 'les' nil 'fonte' 'fonte' ).
	self assert: (TextStopWordStep words: #( 'todo' )) converts: #( 'todo' nil 'the' 'the' )
]

{ #category : 'tests' }
TextStepTest >> testWidth [
	"The normalization form KC of Unicode is another way to find the same forms. It knows more characters, so only these are compared."

	| step form letters marks |
	step := TextWidthStep new.
	form := UnicodeNormalizationForm nfkc.
	letters := {
		           (16r3041 to: 16r3096).
		           (16r309D to: 16r309E).
		           (16r30A1 to: 16r30FE).
		           (16rFF01 to: 16rFF5E).
		           (16rFF65 to: 16rFF9D) } flatCollect: [ :each | each asArray ].
	marks := #( 16r3099 16r309A 16rFF9E 16rFF9F ).
	letters do: [ :letter |
			{ (String with: letter asCharacter) } , (marks collect: [ :mark | String with: letter asCharacter with: mark asCharacter ])
				do: [ :each | self assert: each -> (step convert: each) equals: each -> (form normalize: each) ] ].
	self assert: (step convert: 'été') equals: 'été'
]

{ #category : 'helpers' }
TextStepTest >> wordOf: aString [

	^ TextWord
		  string: aString
		  start: 1
		  stop: aString size
		  position: 0
]
