"
I say where a `TextDiskSegment` has the words of one field, and the lengths of its texts.

The words are in a tree of pages. The leaves have the words in the order of their bytes, and a level above has the first word of each page of the level below.

lengthPage, lengthSize: the first page with the lengths, and how many bytes each length has: 1, 2 or 4.
firstPage, pageCount: the leaves, which follow each other. There is none when the field has no word.
rootPage, depth: the top of the tree, and how many levels it has.
"
Class {
	#name : 'TextSegmentField',
	#superclass : 'Object',
	#instVars : [
		'segment',
		'lengthPage',
		'lengthSize',
		'firstPage',
		'pageCount',
		'rootPage',
		'depth'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextSegmentField >> depth [

	^ depth
]

{ #category : 'accessing' }
TextSegmentField >> firstPage [

	^ firstPage
]

{ #category : 'testing' }
TextSegmentField >> hasTerms [

	^ pageCount > 0
]

{ #category : 'accessing' }
TextSegmentField >> lastPage [

	^ firstPage + pageCount - 1
]

{ #category : 'accessing' }
TextSegmentField >> lengthPage [

	^ lengthPage
]

{ #category : 'accessing' }
TextSegmentField >> lengthSize [

	^ lengthSize
]

{ #category : 'initialization' }
TextSegmentField >> of: aSegment readFrom: aPageReader [

	segment := aSegment.
	lengthPage := aPageReader nextNumber.
	lengthSize := aPageReader nextNumber.
	firstPage := aPageReader nextNumber.
	pageCount := aPageReader nextNumber.
	rootPage := aPageReader nextNumber.
	depth := aPageReader nextNumber
]

{ #category : 'searching' }
TextSegmentField >> postingsOf: bytes [
	"Answer the TextSegmentPostings of a word, or nil."

	| cursor |
	cursor := self termsFrom: bytes.
	^ (cursor atEnd not and: [ (cursor compareWith: bytes) = 0 ]) ifTrue: [ cursor postings ]
]

{ #category : 'accessing' }
TextSegmentField >> rootPage [

	^ rootPage
]

{ #category : 'accessing' }
TextSegmentField >> segment [

	^ segment
]

{ #category : 'searching' }
TextSegmentField >> terms [
	"Answer a cursor at the first word."

	^ (TextTermCursor on: self)
		  goToFirst;
		  yourself
]

{ #category : 'searching' }
TextSegmentField >> termsFrom: bytes [
	"Answer a cursor at the first word that is not before bytes."

	^ (TextTermCursor on: self)
		  goTo: bytes;
		  yourself
]
