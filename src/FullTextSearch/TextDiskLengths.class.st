"
I answer how many words the text of a document has in one field, for `TextDiskSegment`s that follow each other. A search asks for the documents nearly in their order, so I keep the page that I read last.

segments: the segments.
starts: for each segment, the number before its first document.
page: the bytes of the page.
before, stop: the page has the documents after `before`, and up to `stop`.
size: how many bytes a length has there.
"
Class {
	#name : 'TextDiskLengths',
	#superclass : 'Object',
	#instVars : [
		'segments',
		'starts',
		'fieldNumber',
		'page',
		'before',
		'stop',
		'size'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskLengths class >> of: segments starts: numbers field: anInteger [

	^ self new setSegments: segments starts: numbers field: anInteger
]

{ #category : 'accessing' }
TextDiskLengths >> at: aDocument [

	| index |
	(aDocument > before and: [ aDocument <= stop ]) ifFalse: [ self goTo: aDocument ].
	index := aDocument - before.
	size = 1 ifTrue: [ ^ page at: index ].
	index := index - 1 * size.
	size = 2 ifTrue: [ ^ (page at: index + 1) + ((page at: index + 2) bitShift: 8) ].
	^ (page at: index + 1) + ((page at: index + 2) bitShift: 8) + ((page at: index + 3) bitShift: 16)
	  + ((page at: index + 4) bitShift: 24)
]

{ #category : 'private' }
TextDiskLengths >> goTo: aDocument [

	| number segment field perPage pageIndex start |
	number := starts size.
	[ (starts at: number) >= aDocument ] whileTrue: [ number := number - 1 ].
	segment := segments at: number.
	start := starts at: number.
	field := segment fieldAt: fieldNumber.
	size := field lengthSize.
	perPage := TextPageFile payloadSize // size.
	pageIndex := aDocument - start - 1 // perPage.
	page := segment indexFile page: field lengthPage + pageIndex.
	before := start + (pageIndex * perPage).
	stop := before + perPage min: start + segment documentCount
]

{ #category : 'initialization' }
TextDiskLengths >> setSegments: someSegments starts: numbers field: anInteger [

	segments := someSegments.
	starts := numbers.
	fieldNumber := anInteger.
	before := stop := 0
]
