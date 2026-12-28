"
I answer the questions of MIRACL in Thai, Chinese and Japanese, with the analyzer of each language. `checks/miracl.py` tells how good the answers are, beside those of Lucene.
"
Class {
	#name : 'MiraclCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'private' }
MiraclCheck >> answer: aString [

	| language |
	language := TextUnspacedLanguage named: aString.
	(MiraclRun language: aString way: (language isCutByDictionary
			  ifTrue: [ 'words' ]
			  ifFalse: [ 'characters' ])) run
]

{ #category : 'accessing' }
MiraclCheck >> defaultTimeLimit [

	^ 60 minutes
]

{ #category : 'tests' }
MiraclCheck >> testChinese [

	self answer: 'zh'
]

{ #category : 'tests' }
MiraclCheck >> testJapanese [

	self answer: 'ja'
]

{ #category : 'tests' }
MiraclCheck >> testThai [

	self answer: 'th'
]
