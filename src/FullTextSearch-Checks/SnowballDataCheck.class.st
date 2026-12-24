"
I compare the stems with the lists of the project Snowball: millions of words, each with its stem.
"
Class {
	#name : 'SnowballDataCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SnowballDataCheck >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'accessing' }
SnowballDataCheck >> mistakesOf: aStemmer in: aDirectory [
	"Each line of the one file is a word, and the same line of the other is its stem. Answer the number of words, and those whose stem is another one."

	| count mistakes |
	count := 0.
	mistakes := OrderedCollection new.
	aDirectory / 'voc.txt' readStreamDo: [ :words |
			aDirectory / 'output.txt' readStreamDo: [ :stems |
					[ words atEnd ] whileFalse: [
							| word |
							word := words upTo: Character lf.
							count := count + 1.
							(aStemmer stem: word) = (stems upTo: Character lf) ifFalse: [ mistakes add: word ] ].
					stems atEnd ifFalse: [ mistakes add: 'There are more stems than words' ] ] ].
	^ count -> mistakes asArray
]

{ #category : 'tests' }
SnowballDataCheck >> testStems [
	"Every language is looked at, also when one before it has mistakes."

	| directory results |
	directory := FullTextSearchChecks download: 'snowball-data'.
	results := SnowballStemmer languageNames collect: [ :each |
			           | result |
			           result := self mistakesOf: (SnowballStemmer forLanguage: each) in: directory / each.
			           self traceCr: ('{1}: {2} words, {3} wrong' format: {
						            each.
						            result key.
						            result value size }).
			           each -> result value ].
	self assertEmpty: (results reject: [ :each | each value isEmpty ])
]
