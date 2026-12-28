"
I cut 10,000 passages in each of Thai, Chinese and Japanese with the dictionaries. `checks/words.py` compares the words with those of the `ICUTokenizer` of Lucene. With the same passages I compare the index on disk with the one in memory.
"
Class {
	#name : 'DictionaryWordsCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'private' }
DictionaryWordsCheck >> compareIndexesIn: aString [
	"The questions are the first characters of some passages, without the spaces."

	| texts questions files |
	texts := OrderedCollection new.
	(MiraclCollection language: aString) passagesForWordsDo: [ :number :text | texts add: text ].
	self assert: texts size equals: 10000.
	questions := (1 to: texts size by: 50) collect: [ :each |
			             | text |
			             text := (texts at: each) copyWithout: Character space.
			             text first: (20 min: text size) ].
	files := {
		         (TextScoresFile named: aString texts: texts asArray analyzer: (TextAnalyzer language: aString)).
		         (TextDiskScoresFile named: aString , '-disk' texts: texts asArray analyzer: (TextAnalyzer language: aString)) }.
	files do: [ :each | each answer: questions ].
	self assertEmpty: (files first differencesWith: files second)
]

{ #category : 'accessing' }
DictionaryWordsCheck >> defaultTimeLimit [

	^ 20 minutes
]

{ #category : 'tests' }
DictionaryWordsCheck >> testChineseIndexes [

	self compareIndexesIn: 'zh'
]

{ #category : 'tests' }
DictionaryWordsCheck >> testChineseWords [

	self writeWordsOf: 'zh'
]

{ #category : 'tests' }
DictionaryWordsCheck >> testJapaneseIndexes [

	self compareIndexesIn: 'ja'
]

{ #category : 'tests' }
DictionaryWordsCheck >> testJapaneseWords [

	self writeWordsOf: 'ja'
]

{ #category : 'tests' }
DictionaryWordsCheck >> testThaiIndexes [

	self compareIndexesIn: 'th'
]

{ #category : 'tests' }
DictionaryWordsCheck >> testThaiWords [

	self writeWordsOf: 'th'
]

{ #category : 'private' }
DictionaryWordsCheck >> writeWordsOf: aString [
	"Write where each word is: a line for each passage, with its number, then the first and the last character of each word."

	| breaker |
	breaker := TextDictionaryBreaker language: aString.
	(FullTextSearchChecks results / (aString , '-pharo-words.txt'))
		ensureDelete;
		writeStreamDo: [ :stream |
				(MiraclCollection language: aString) passagesForWordsDo: [ :number :text |
							stream
								nextPutAll: number;
								tab.
							breaker wordsIn: text do: [ :start :stop |
									stream
										space;
										print: start;
										nextPut: $-;
										print: stop ].
							stream lf ] ]
]
