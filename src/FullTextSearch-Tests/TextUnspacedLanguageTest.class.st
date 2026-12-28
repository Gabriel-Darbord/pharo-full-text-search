"
I test the search in the languages that put no space between two words. Each question goes to an index in memory, and to the same index on disk.
"
Class {
	#name : 'TextUnspacedLanguageTest',
	#superclass : 'TestCase',
	#instVars : [
		'opened'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextUnspacedLanguageTest >> assert: aQuestion shows: excerpts in: indexes [

	self
		assert: aQuestion
		shows: excerpts
		size: 100
		in: indexes
]

{ #category : 'running' }
TextUnspacedLanguageTest >> assert: aQuestion shows: excerpts size: anInteger in: indexes [

	indexes do: [ :each |
		self assert: aQuestion -> (self excerptsOf: aQuestion size: anInteger in: each) equals: aQuestion -> excerpts ]
]

{ #category : 'data' }
TextUnspacedLanguageTest >> chinese [

	^ self indexesOf: #( '我喜欢学习中文' '北京大学的历史' '上海在北京的南边' ) in: 'chinese'
]

{ #category : 'running' }
TextUnspacedLanguageTest >> excerptsOf: aQuestion size: anInteger in: anIndex [

	^ (anIndex search: aQuestion) collect: [ :hit | (hit excerptOfSize: anInteger) markedFrom: '[' to: ']' ] as: Array
]

{ #category : 'running' }
TextUnspacedLanguageTest >> indexesOf: texts in: aString [
	"Answer an index in memory, and one on disk that was closed and opened again."

	| memory folder writer reader |
	memory := (self newIndex: TextIndex in: aString)
		          addAll: texts;
		          yourself.
	folder := FileSystem memory root / aString.
	writer := self newIndex: TextDiskIndex in: aString.
	writer
		openOn: folder;
		addAll: texts;
		commit;
		close.
	reader := self newIndex: TextDiskIndex in: aString.
	opened add: reader.
	reader openOn: folder.
	^ {
		  memory.
		  reader }
]

{ #category : 'data' }
TextUnspacedLanguageTest >> japanese [

	^ self indexesOf: #( '東京都の人口は多い' '京都に行く' 'コンピュータを使う' ) in: 'japanese'
]

{ #category : 'running' }
TextUnspacedLanguageTest >> newIndex: aClass in: aString [

	^ aClass new
		  field: #text of: [ :text | text ] language: aString;
		  timeLimit: nil;
		  yourself
]

{ #category : 'running' }
TextUnspacedLanguageTest >> setUp [

	super setUp.
	opened := OrderedCollection new
]

{ #category : 'running' }
TextUnspacedLanguageTest >> tearDown [

	opened do: [ :each | each close ].
	super tearDown
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testAnotherVersionOfADictionary [

	| language signature other |
	language := TextUnspacedLanguage named: 'thai'.
	signature := language asAnalyzer signature.
	other := signature copyReplaceAll: (UnicodeThaiDictionary sourceChecksum first: 16) with: '0123456789abcdef'.
	self assert: (language problemOf: signature with: signature) isNil.
	self assert: ((language problemOf: signature with: other) includesSubstring: 'another version')
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testExcerptIsCutBetweenWords [

	self
		assert: 'ภาษา'
		shows: #( '…มี[ภาษา]…' )
		size: 8
		in: self thai.
	self
		assert: '北京'
		shows: #( '[北京]大学…' '…在[北京]的…' )
		size: 4
		in: self chinese
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testExcerptOfAMixedText [
	"The sign for more text has a space where the text has one."

	| indexes |
	indexes := self indexesOf: #( 'one two ภาษาไทย three four' ) in: 'thai'.
	self
		assert: 'ไทย'
		shows: #( '… ภาษา[ไทย] …' )
		size: 12
		in: indexes.
	self
		assert: 'three'
		shows: #( '…ไทย [three] four' )
		size: 14
		in: indexes
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testExplain [

	self chinese do: [ :each |
			| hit |
			hit := (each search: '中文历史') first.
			self assert: hit explain value equals: hit score ]
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testIndexOpenedWithoutItsDictionary [

	| root |
	root := FileSystem memory root.
	(self newIndex: TextIndex in: 'thai') saveTo: root / 'thai.index'.
	(self newIndex: TextDiskIndex in: 'thai')
		openOn: root / 'thai';
		commit;
		close.
	{
		[ (TextIndex of: [ :text | text ]) openFrom: root / 'thai.index' ].
		[ (TextDiskIndex of: [ :text | text ]) openOn: root / 'thai' ] } do: [ :each |
			self
				should: each
				raise: TextIndexFileError
				whoseDescriptionIncludes: 'The words of the field text in the file come from the dictionary Thai'
				description: 'the reason' ]
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testLanguages [

	{
		('thai' -> 'ภาษาไทยง่าย' -> #( 'ภาษา' 'ไทย' 'ง่าย' )).
		('lo' -> 'ພາສາລາວງ່າຍ' -> #( 'ພາສາ' 'ລາວ' 'ງ່າຍ' )).
		('khm' -> 'ភាសាខ្មែរងាយ' -> #( 'ភាសាខ្មែរ' 'ងាយ' )).
		('Burmese' -> 'မြန်မာစာ' -> #( 'မြန်မာ' 'စာ' )).
		('zh' -> '我喜欢学习中文' -> #( '我' '喜欢' '学习' '中文' )).
		('ja' -> '京都に行く' -> #( '京' '都' 'に' '行' 'く' )) } do: [ :each |
			| analyzer |
			analyzer := TextAnalyzer language: each key key.
			self assert: (analyzer stringsIn: each key value) equals: each value.
			self assert: (analyzer questionPartsIn: each key value) equals: each value ]
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testMissingDictionary [

	| language |
	language := TextUnspacedLanguage names: #( 'elvish' ) group: 'Elvish' dictionary: #TextNoSuchDictionary.
	self deny: language isLoaded.
	self
		should: [ language asAnalyzer ]
		raise: TextDictionaryError
		whoseDescriptionIncludes: 'Load the group Elvish'
		description: 'the reason'.
	self assert: ((language problemOf: 'TextWordBreaker' with: 'TextDictionaryBreaker(TextNoSuchDictionary 12)') includesSubstring:
			 'load the group Elvish')
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testMixedQuestion [
	"The words between two of the dictionary stay together."

	| breaker text parts |
	breaker := TextDictionaryBreaker language: 'zh'.
	text := 'foo.bar学习e-mail'.
	parts := OrderedCollection new.
	breaker partsIn: text do: [ :start :stop | parts add: (text copyFrom: start to: stop) ].
	self assertCollection: parts hasSameElements: #( 'foo.bar' '学习' 'e-mail' )
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testPhrase [

	self assert: '"ภาษาไทย"' shows: #( 'ประเทศไทยมี[ภาษาไทย]' ) in: self thai.
	self assert: '"ไทยภาษา"' shows: #(  ) in: self thai.
	self assert: '"北京大学"' shows: #( '[北京大学]的历史' ) in: self chinese.
	self assert: '"人口"' shows: #( '東京都の[人口]は多い' ) in: self japanese.
	self assert: '"口人"' shows: #(  ) in: self japanese
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testPrefix [
	"The dictionary cuts a word that is not finished into shorter ones."

	self assert: ((TextAnalyzer language: 'thai') stringsIn: 'ประเท') equals: #( 'ประ' 'เท' ).
	self assert: 'มหาวิทยาล*' shows: #( '[มหาวิทยาลัย]ในกรุงเทพ' ) in: self thai.
	self assert: 'ภาษาไท*' shows: #( 'ประเทศไทยมี[ภาษาไทย]' ) in: self thai.
	self assert: 'รักประเท*' shows: #( 'ฉัน[รักประเทศ]ลาว' ) in: self thai.
	self assert: '北京大*' shows: #( '[北京大学]的历史' ) in: self chinese.
	self assert: 'コンピ*' shows: #( '[コンピュータ]を使う' ) in: self japanese
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testPrefixChangesTheWordsBefore [
	"The dictionary cuts the words before the last one in another way when that one is not finished."

	| analyzer indexes |
	analyzer := TextAnalyzer language: 'thai'.
	self assert: (analyzer stringsIn: 'ร้านอาห') equals: #( 'ร้า' 'นอาห' ).
	self assert: (analyzer stringsIn: 'ร้านอาหาร') equals: #( 'ร้าน' 'อาหาร' ).
	self assert: (analyzer stringsIn: 'ผลง') equals: #( 'ผลง' ).
	self assert: (analyzer stringsIn: 'ผลงาน') equals: #( 'ผล' 'งาน' ).
	indexes := self indexesOf: #( 'ร้านอาหารทะเลสด' 'มหาวิทยาลัยเชียงใหม่' 'มีผลงาน' ) in: 'thai'.
	self assert: 'ร้านอาห*' shows: #( '[ร้านอาหาร]ทะเลสด' ) in: indexes.
	self assert: '"ร้าน อาห"*' shows: #( '[ร้านอาหาร]ทะเลสด' ) in: indexes.
	self assert: 'อาหารทะเลส*' shows: #( 'ร้าน[อาหารทะเลสด]' ) in: indexes.
	self assert: 'มหาวิทยาลัยเชียงให*' shows: #( '[มหาวิทยาลัยเชียงใหม่]' ) in: indexes.
	self assert: 'ผลง*' shows: #( 'มี[ผลงาน]' ) in: indexes.
	self assert: 'อาหารร้าน*' shows: #(  ) in: indexes
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testPrefixCountsAPlaceOnce [
	"Of the cuts that are tried, two must not be the same one."

	(self indexesOf: #( 'ภาษาไทยและภาษาไทย' ) in: 'thai') do: [ :each |
			#( 'ภาษาไท*' 'ภาษาไทย*' 'ภาษ*' '"ภาษาไทย"' ) do: [ :question |
					| hit |
					hit := (each search: question) first.
					self assert: hit places size equals: 2.
					self assert: hit score equals: (each search: '"ภาษาไทย"') first score ] ]
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testQuestionWithoutSpaces [

	self assert: 'ฉันรักมหาวิทยาลัย' shows: #( '[ฉันรัก]ประเทศลาว' '[มหาวิทยาลัย]ในกรุงเทพ' ) in: self thai.
	self assert: '中文历史' shows: #( '我喜欢学习[中文]' '北京大学的[历史]' ) in: self chinese.
	self assert: '京都' shows: #( '[京都]に行く' '東[京都]の人口は多い' ) in: self japanese
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testRequireAll [

	| indexes |
	indexes := self chinese.
	indexes do: [ :each | each parser requireAll ].
	self assert: '中文历史' shows: #(  ) in: indexes.
	self assert: '历史北京' shows: #( '[北京]大学的[历史]' ) in: indexes
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testSeveralLanguages [

	| breaker |
	breaker := TextDictionaryBreaker languages: #( 'thai' 'lao' ).
	self assert: breaker signature equals: (TextDictionaryBreaker languages: #( 'lo' 'th' 'thai' )) signature.
	self deny: breaker signature equals: (TextDictionaryBreaker language: 'thai') signature.
	self
		should: [ TextDictionaryBreaker language: 'english' ]
		raise: Error
		whoseDescriptionIncludes: 'no dictionary for english'
		description: 'the reason'
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testTwoWidths [

	self assert: 'ﾋﾟ*' shows: #(  ) in: self japanese.
	self assert: 'ｺﾝﾋﾟｭｰﾀ' shows: #( '[コンピュータ]を使う' ) in: self japanese.
	self assert: 'pharo' shows: #( '[Ｐｈａｒｏ]を使う' ) in: (self indexesOf: #( 'Ｐｈａｒｏを使う' ) in: 'japanese')
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testUnwanted [
	"One of its words can be in a text that is wanted."

	self assert: '-ภาษาไทย' shows: #( 'มหาวิทยาลัยในกรุงเทพ' 'ฉันรักประเทศลาว' ) in: self thai.
	self assert: 'NOT 北京大学' shows: #( '我喜欢学习中文' '上海在北京的南边' ) in: self chinese.
	self assert: '都 -東京' shows: #( '京[都]に行く' ) in: self japanese
]

{ #category : 'tests' }
TextUnspacedLanguageTest >> testWordBesideAnotherScript [
	"The rules of Unicode keep letters and digits together. A person searches the word without the number."

	| indexes |
	{
		('thai' -> 'ช่อง3 ปี๒๕๕๐' -> #( 'ช่อง' '3' 'ปี' '๒๕๕๐' )).
		('thai' -> 'ราคา3.50บาท' -> #( 'ราคา' '3.50' 'บาท' )).
		('thai' -> 'ใช้iPhoneถ่ายรูป' -> #( 'ใช้' 'iphone' 'ถ่าย' 'รูป' )).
		('thai' -> 'ไทย.com พ.ศ. 3G' -> #( 'ไทย' 'com' 'พ.ศ' '3g' )).
		('lao' -> 'ພາສາ3' -> #( 'ພາສາ' '3' )).
		('khmer' -> 'ងាយ3' -> #( 'ងាយ' '3' )).
		('burmese' -> 'စာ3' -> #( 'စာ' '3' )).
		('chinese' -> '学习3G' -> #( '学习' '3g' )) } do: [ :each |
		self assert: ((TextAnalyzer language: each key key) stringsIn: each key value) equals: each value ].
	indexes := self indexesOf: #( 'ใช้iPhoneถ่ายรูปปี2010' ) in: 'thai'.
	self assert: 'iphone' shows: #( 'ใช้[iPhone]ถ่ายรูปปี2010' ) in: indexes.
	self assert: '2010' shows: #( 'ใช้iPhoneถ่ายรูปปี[2010]' ) in: indexes.
	self assert: 'ปี' shows: #( 'ใช้iPhoneถ่ายรูป[ปี]2010' ) in: indexes.
	self assert: 'ปี20*' shows: #( 'ใช้iPhoneถ่ายรูป[ปี2010]' ) in: indexes.
	self assert: '"ปี2010"' shows: #( 'ใช้iPhoneถ่ายรูป[ปี2010]' ) in: indexes
]

{ #category : 'data' }
TextUnspacedLanguageTest >> thai [

	^ self indexesOf: #( 'ประเทศไทยมีภาษาไทย' 'มหาวิทยาลัยในกรุงเทพ' 'ฉันรักประเทศลาว' ) in: 'thai'
]
