"
I load the packages of FullTextSearch, and the two projects that they need: UnicodeSegmentation and Collation.

- `Core`: the index, the questions, and the stems of all the languages;
- `Tools`: Core, the search in the code of the image with its window, and the pane of the inspector;
- `Snowball`: Core, and the translator that writes the stems;
- `Tests`: all of it, and the tests;
- `Checks`: Core, and the comparisons with other programs;
- `default`: Tools.

```smalltalk
Metacello new
	baseline: 'FullTextSearch';
	repository: 'github://Gabriel-Darbord/pharo-full-text-search:main/src';
	load
```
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
				unicodeSegmentation: spec.
			spec
				package: 'FullTextSearch-Stemmers' with: [ spec postLoadDoIt: #resetStemmers ];
				package: 'FullTextSearch' with: [
						spec
							requires: #( 'FullTextSearch-Stemmers' 'Collation' 'UnicodeSegmentation' );
							postLoadDoIt: #resetSteps ];
				package: 'FullTextSearch-Snowball' with: [ spec requires: #( 'FullTextSearch-Stemmers' ) ];
				package: 'FullTextSearch-Tests' with: [ spec requires: #( 'FullTextSearch' 'FullTextSearch-Snowball' ) ].
			spec
				group: 'Core' with: #( 'FullTextSearch' );
				group: 'Snowball' with: #( 'Core' 'FullTextSearch-Snowball' );
				group: 'Tests' with: #( 'FullTextSearch-Tests' );
				group: 'default' with: #( 'Core' ) ]
]

{ #category : 'dependencies' }
BaselineOfFullTextSearch >> collation: spec [

	spec baseline: 'Collation' with: [
			spec
				repository: 'github://Gabriel-Darbord/pharo-collation:453bd8abdbb3b8e6514e885ddda4758b82fe278f/src';
				loads: #( 'Core' ) ]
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
				repository: 'github://Gabriel-Darbord/pharo-unicode-segmentation:9e29f8b7b2b182356243558465b5ebc6c4a94f69/src';
				loads: #( 'Core' ) ]
]
