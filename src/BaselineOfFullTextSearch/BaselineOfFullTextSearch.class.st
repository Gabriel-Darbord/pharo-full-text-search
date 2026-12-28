"
I load the packages of FullTextSearch, and the two projects that they need: UnicodeSegmentation and Collation.

- `Core`: the index, the questions, and the stems of all the languages;
- `Tools`: Core, the search in the code of the image with its window, and the pane of the inspector;
- `Thai`, `Lao`, `Khmer`, `Burmese`, `ChineseJapanese`: Core, and the dictionary that finds the words of these languages;
- `Dictionaries`: these five groups;
- `Snowball`: Core, and the translator that writes the stems;
- `Tests`: all of it, and the tests;
- `Checks`: Tests, and the comparisons with other programs;
- `default`: Tools.

```smalltalk
Metacello new
	baseline: 'FullTextSearch';
	repository: 'github://Gabriel-Darbord/pharo-full-text-search:main/src';
	load
```

For a search in English and in Thai, load `#( 'default' 'Thai' )`.
"
Class {
	#name : 'BaselineOfFullTextSearch',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfFullTextSearch',
	#package : 'BaselineOfFullTextSearch'
}

{ #category : 'baselines' }
BaselineOfFullTextSearch >> baseline: spec [

	<baseline>
	spec for: #common do: [
			self
				collation: spec;
				unicodeSegmentation: spec;
				dictionaries: spec.
			spec
				package: 'FullTextSearch-Stemmers' with: [ spec postLoadDoIt: #resetStemmers ];
				package: 'FullTextSearch' with: [
						spec
							requires: #( 'FullTextSearch-Stemmers' 'Collation' 'UnicodeSegmentation' );
							postLoadDoIt: #resetSteps ];
				package: 'FullTextSearch-Dictionaries' with: [ spec requires: #( 'FullTextSearch' ) ];
				package: 'FullTextSearch-Tools' with: [ spec requires: #( 'FullTextSearch' ) ];
				package: 'FullTextSearch-Snowball' with: [ spec requires: #( 'FullTextSearch-Stemmers' ) ];
				package: 'FullTextSearch-Tests' with: [ spec requires: #( 'FullTextSearch-Tools' 'FullTextSearch-Snowball'
				   'Dictionaries' ) ];
				package: 'FullTextSearch-Checks' with: [ spec requires: #( 'FullTextSearch-Tests' ) ].
			spec
				group: 'Core' with: #( 'FullTextSearch' );
				group: 'Dictionaries' with: self languages;
				group: 'Tools' with: #( 'Core' 'FullTextSearch-Tools' );
				group: 'Snowball' with: #( 'Core' 'FullTextSearch-Snowball' );
				group: 'Tests' with: #( 'Tools' 'Snowball' 'Dictionaries' 'FullTextSearch-Tests' );
				group: 'Checks' with: #( 'Tests' 'FullTextSearch-Checks' );
				group: 'default' with: #( 'Tools' ) ]
]

{ #category : 'dependencies' }
BaselineOfFullTextSearch >> collation: spec [

	spec baseline: 'Collation' with: [
			spec
				repository: 'github://Gabriel-Darbord/pharo-collation:453bd8abdbb3b8e6514e885ddda4758b82fe278f/src';
				loads: #( 'Core' ) ]
]

{ #category : 'dependencies' }
BaselineOfFullTextSearch >> dictionaries: spec [
	"Each language is a group with the same name as in UnicodeSegmentation. No other group loads a dictionary, except for the tests."

	self languages do: [ :language |
			| words |
			words := 'UnicodeSegmentation' , language.
			spec
				project: words copyFrom: 'UnicodeSegmentation' with: [ spec loads: { language } ];
				group: language with: {
						'Core'.
						words.
						'FullTextSearch-Dictionaries' } ]
]

{ #category : 'accessing' }
BaselineOfFullTextSearch >> languages [
	"Answer the groups that load a dictionary."

	^ #( 'Thai' 'Lao' 'Khmer' 'Burmese' 'ChineseJapanese' )
]

{ #category : 'actions' }
BaselineOfFullTextSearch >> resetStemmers [
	"An image that has used an older version keeps the tables made from its programs."

	self class environment at: #SnowballStemmer ifPresent: [ :class | class resetTables ]
]

{ #category : 'actions' }
BaselineOfFullTextSearch >> resetSteps [

	self class environment at: #TextCompositionStep ifPresent: [ :class | class resetComposites ].
	self class environment at: #TextFoldingStep ifPresent: [ :class | class resetLetters ]
]

{ #category : 'dependencies' }
BaselineOfFullTextSearch >> unicodeSegmentation: spec [

	spec baseline: 'UnicodeSegmentation' with: [
			spec
				repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:17a861810000a7e0b3ff252dc3c63a12c82d96fb/src';
				loads: #( 'Core' ) ]
]
