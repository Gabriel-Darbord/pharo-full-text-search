"
I read the passages of Wikipedia and the questions of MIRACL in one language. People have judged which passages answer which question.

```smalltalk
(MiraclCollection language: 'th') questions size
```

`checks/download.py` downloads the files, and says which passages it keeps. The judgements are read by `checks/miracl.py` only.

directory: where the files are.
language: the ISO 639 code, which starts the names of the files.
"
Class {
	#name : 'MiraclCollection',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'language'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
MiraclCollection class >> language: aString [

	^ self new setLanguage: aString in: (FullTextSearchChecks download: 'miracl')
]

{ #category : 'private' }
MiraclCollection >> linesOf: aString do: aBlock [

	directory / aString readStreamDo: [ :stream |
			[ stream atEnd ] whileFalse: [
					| line tab |
					line := stream nextLine.
					tab := line indexOf: Character tab.
					aBlock value: (line first: tab - 1) asByteString value: (line allButFirst: tab) ] ]
]

{ #category : 'enumerating' }
MiraclCollection >> passagesDo: aBlock [
	"Give aBlock the number and the text of each passage. The text starts with the title of the article."

	self linesOf: language , '-passages.tsv' do: aBlock
]

{ #category : 'enumerating' }
MiraclCollection >> passagesForWordsDo: aBlock [
	"The same for the 10,000 passages of the comparison of the words."

	self linesOf: language , '-words.tsv' do: aBlock
]

{ #category : 'accessing' }
MiraclCollection >> questions [
	"Answer associations from the number of a question to its text."

	| questions |
	questions := OrderedCollection new.
	self linesOf: ('topics.miracl-v1.0-{1}-dev.tsv' format: { language }) do: [ :number :text | questions add: number -> text ].
	^ questions
]

{ #category : 'initialization' }
MiraclCollection >> setLanguage: aString in: aFileReference [

	language := aString.
	directory := aFileReference
]
