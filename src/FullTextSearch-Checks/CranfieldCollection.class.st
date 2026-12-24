"
I read the Cranfield collection: 1,400 summaries of articles about the flight of planes, and 225 questions about them. People have judged which summaries answer which question.

```smalltalk
(CranfieldCollection in: FullTextSearchChecks downloads / 'cranfield') texts size
```

`checks/download.py` downloads the files. The judgements, in the file `cranqrel`, are read by `checks/cranfield.py` only.

directory: where the files are.
"
Class {
	#name : 'CranfieldCollection',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
CranfieldCollection class >> in: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
CranfieldCollection >> questions [
	"Answer the questions. The judgements count them from 1: the numbers in the file have holes."

	^ self textsIn: 'cran.qry'
]

{ #category : 'initialization' }
CranfieldCollection >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'accessing' }
CranfieldCollection >> texts [
	"Answer the summaries. Each starts with its title. Two of them are empty."

	^ self textsIn: 'cran.all.1400'
]

{ #category : 'private' }
CranfieldCollection >> textsIn: aString [
	"A line that starts with .I starts a record, and the text comes after the line .W. The lines with .T, .A and .B are for the title, the author and the source."

	| texts text |
	texts := OrderedCollection new.
	(directory / aString) contents linesDo: [ :line |
			(line beginsWith: '.I ') ifTrue: [ texts add: (WriteStream on: String new) ].
			line = '.W'
				ifTrue: [ text := texts last ]
				ifFalse: [
						(#( '.I' '.T' '.A' '.B' ) includes: (line first: (2 min: line size))) ifTrue: [ text := nil ].
						text ifNotNil: [
								text
									nextPutAll: line;
									space ] ] ].
	^ texts collect: [ :each | each contents ] as: Array
]
