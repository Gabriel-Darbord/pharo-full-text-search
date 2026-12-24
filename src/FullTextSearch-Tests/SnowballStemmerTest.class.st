Class {
	#name : 'SnowballStemmerTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
SnowballStemmerTest >> testEmptyWord [

	SnowballStemmer subclasses do: [ :each | self assert: (each new stem: '') equals: '' ]
]

{ #category : 'tests' }
SnowballStemmerTest >> testExampleOfEveryAlgorithm [
	"The words and the stems come from the lists of the project snowball-data."

	#( 'arabic' 'الكتابات' 'كتاب' 'armenian' 'եղջյուրավոր' 'եղջյուր' 'basque' 'gailuetan' 'gailu' 'catalan' 'escalador' 'escal'
	   'czech' 'estetickou' 'estetick' 'danish' 'græshoppen' 'græshop' 'dutch' 'lijdende' 'lijd' 'dutch_porter' 'bespreking'
	   'besprek' 'earlymodernenglish' 'gazing' 'gaze' 'english' 'fractures' 'fractur' 'esperanto' 'servilojn' 'servil' 'estonian'
	   'sõltuvate' 'sõltu' 'finnish' 'aroille' 'aro' 'french' 'désolée' 'désol' 'german' 'längstens' 'langst' 'greek' 'βάλβιδους'
	   'βαλβιδ' 'hindi' 'आईएमईआई' 'आईएमई' 'hungarian' 'káoszában' 'káosz' 'indonesian' 'penyedap' 'sedap' 'irish' 'dtuairteáil'
	   'tuairte' 'italian' 'nasconderla' 'nascond' 'lithuanian' 'dygiųjų' 'dyg' 'lovins' 'brotherhood' 'brother' 'norwegian'
	   'kompliserte' 'kompliser' 'persian' 'خورنده' 'خور' 'polish' 'skończonych' 'skończon' 'porter' 'certainties' 'certainti'
	   'portuguese' 'execuções' 'execu' 'romanian' 'stăpânit' 'stăpân' 'russian' 'оторопевший' 'оторопевш' 'serbian' 'obostranog'
	   'obostran' 'sesotho' 'lindiwe' 'ndiwe' 'spanish' 'deslices' 'deslic' 'swedish' 'skarpsinnig' 'skarpsinn' 'tamil' 'சரவணபவ'
	   'சரவண' 'turkish' 'yumağının' 'yumak' 'ukrainian' 'книжковому' 'книжков' 'yiddish' 'גערײיצטן' 'רײיצ' )
		groupsOf: 3
		atATimeDo: [ :language :word :stem |
		self assert: language -> ((SnowballStemmer forLanguage: language) stem: word) equals: language -> stem ]
]

{ #category : 'tests' }
SnowballStemmerTest >> testLanguages [

	self assert: SnowballStemmer languageNames size equals: 39.
	self assert: (SnowballStemmer classForLanguage: 'fr') identicalTo: (SnowballStemmer classForLanguage: 'French').
	self should: [ SnowballStemmer forLanguage: 'klingon' ] raise: SnowballLanguageError
]

{ #category : 'tests' }
SnowballStemmerTest >> testStemIsACopy [

	| stemmer word |
	stemmer := SnowballStemmer forLanguage: 'english'.
	word := 'happy'.
	self assert: (stemmer stem: word) equals: 'happi'.
	self assert: word equals: 'happy'.
	self assert: (stemmer stem: 'yes') equals: 'yes'
]

{ #category : 'tests' }
SnowballStemmerTest >> testStopWords [

	| words |
	words := (SnowballStemmer classForLanguage: 'english') stopWords.
	self assert: (words includes: 'the').
	self deny: (words includes: '|').
	self assert: words equals: words asSet sorted.
	self assertEmpty: (SnowballStemmer classForLanguage: 'tamil') stopWords
]

{ #category : 'tests' }
SnowballStemmerTest >> testTablesAreMadeAgain [

	| stemmer |
	stemmer := SnowballStemmer forLanguage: 'english'.
	self assert: (stemmer stem: 'connections') equals: 'connect'.
	SnowballStemmer resetTables.
	self assert: (stemmer stem: 'connections') equals: 'connect'
]
