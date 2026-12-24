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
