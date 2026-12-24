Class {
	#name : 'TextAnalyzerTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextAnalyzerTest >> placesOf: anArray [

	^ anArray collect: [ :each |
			  {
				  each string.
				  each start.
				  each stop.
				  each position } ]
]

{ #category : 'tests' }
TextAnalyzerTest >> testChangeOfTheChain [

	| analyzer |
	analyzer := TextAnalyzer plain.
	self assert: (analyzer stringsIn: 'Été') equals: #( 'ete' ).
	analyzer removeSteps: TextFoldingStep.
	self assert: (analyzer stringsIn: 'Été') equals: #( 'été' ).
	analyzer addStep: (TextStopWordStep words: #( 'x' )) before: TextLowercaseStep.
	self assert: (analyzer steps collect: #class as: Array) equals: {
			TextCompositionStep.
			TextStopWordStep.
			TextLowercaseStep }.
	self deny: analyzer signature equals: TextAnalyzer plain signature
]

{ #category : 'tests' }
TextAnalyzerTest >> testEmpty [

	self assertEmpty: (TextAnalyzer plain wordsIn: '').
	self assertEmpty: (TextAnalyzer plain wordsIn: ' ... ')
]

{ #category : 'tests' }
TextAnalyzerTest >> testKnownWordsAreBounded [

	| analyzer text |
	analyzer := TextAnalyzer plain.
	text := ' ' join: ((1 to: 30000) collect: [ :each | 'w' , each asString ]).
	self assert: (analyzer stringsIn: text) size equals: 30000.
	self assert: (analyzer instVarNamed: 'known') size <= 20000.
	self assert: (analyzer stringsIn: 'w1 w30000') equals: #( 'w1' 'w30000' )
]

{ #category : 'tests' }
TextAnalyzerTest >> testLanguages [

	self assert: ((TextAnalyzer language: 'fr') stringsIn: 'L’été des avions') equals: #( 'ete' 'avion' ).
	self assert: ((TextAnalyzer language: 'turkish') stringsIn: 'KOLAYLIKLAR') equals: #( 'kolaylik' ).
	self assert: ((TextAnalyzer code: 'english') stringsIn: 'readingStreams') equals: #( 'read' 'stream' )
]

{ #category : 'tests' }
TextAnalyzerTest >> testLongWord [

	| analyzer |
	analyzer := TextAnalyzer plain.
	self assert: (analyzer stringsIn: (String new: 1000000 withAll: $a)) first size equals: 200.
	analyzer maximumWordSize: 3.
	self assert: (analyzer stringsIn: 'abcdef gh') equals: #( 'abc' 'gh' )
]

{ #category : 'tests' }
TextAnalyzerTest >> testPartLeftOutKeepsItsPosition [

	| analyzer |
	analyzer := TextAnalyzer code.
	analyzer addStep: (TextStopWordStep words: #( 'stream' 'do' )).
	self
		assert: (self placesOf: (analyzer wordsIn: 'readStreamDo readStream x'))
		equals: #( #( 'read' 1 4 1 ) #( 'read' 14 17 4 ) #( 'x' 25 25 6 ) )
]

{ #category : 'tests' }
TextAnalyzerTest >> testPartsOfAPrefix [
	"The start of a word has no stem, and is not left out."

	self assert: ((TextAnalyzer language: 'english') partsIn: 'The') equals: #( 'the' ).
	self assert: ((TextAnalyzer code: 'english') partsIn: 'readingStr') equals: #( 'reading' 'str' )
]

{ #category : 'tests' }
TextAnalyzerTest >> testPlaces [

	self
		assert: (self placesOf: ((TextAnalyzer language: 'english') wordsIn: 'Reading the fonts.'))
		equals: #( #( 'read' 1 7 1 ) #( 'font' 13 17 3 ) )
]

{ #category : 'tests' }
TextAnalyzerTest >> testPlacesOfParts [
	"Each part of a name takes a position, so that a phrase can cross the end of a name."

	self
		assert: (self placesOf: (TextAnalyzer code wordsIn: 'a readStream b'))
		equals: #( #( 'a' 1 1 1 ) #( 'read' 3 6 2 ) #( 'stream' 7 12 3 ) #( 'b' 14 14 4 ) )
]

{ #category : 'tests' }
TextAnalyzerTest >> testScripts [

	self assert: (TextAnalyzer plain stringsIn: '日本語 שָׁלוֹם') equals: #( '日' '本' '語' 'שלום' )
]

{ #category : 'tests' }
TextAnalyzerTest >> testSmallStrings [
	"A word with small code points is a ByteString, even when it comes from a text that is not."

	| words |
	words := TextAnalyzer plain stringsIn: 'café 日'.
	self assert: words first class identicalTo: ByteString
]

{ #category : 'tests' }
TextAnalyzerTest >> testTwoProcesses [
	"The other process makes the dictionary of the known words grow while a word is looked for in it."

	1 to: 20 do: [ :each |
			| analyzer known word |
			analyzer := TextAnalyzer plain.
			known := TextInterruptedDictionary new.
			analyzer instVarNamed: 'known' put: known.
			1 to: 50 do: [ :number | analyzer stringsIn: 'word' , number asString ].
			word := 'word' , each asString.
			known interruptWith: [
				[ 1 to: known capacity do: [ :number | analyzer stringsIn: 'new' , number asString ] ] forkAt: Processor activePriority + 1 ].
			self assert: (analyzer stringsIn: word) equals: { word }.
			self assert: known size > 100 ]
]

{ #category : 'tests' }
TextAnalyzerTest >> testTwoSteps [
	"A step can cut the parts that another step has cut."

	| analyzer |
	analyzer := TextAnalyzer withSteps: {
			            TextNameSplittingStep new.
			            (TextBlockStep named: 'none' converting: [ :each | each ]).
			            TextNameSplittingStep new }.
	self assert: (self placesOf: (analyzer wordsIn: 'aB_c')) equals: #( #( 'a' 1 1 1 ) #( 'B' 2 2 2 ) #( 'c' 4 4 3 ) )
]
