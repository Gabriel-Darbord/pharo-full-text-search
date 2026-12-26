"
I go through the words of one field in one `TextDiskSegment`, in the order of their bytes. I am at one word, or after the last one.

A page of the tree starts with the number of its entries, and the place of each entry, 2 bytes each. So I find a word by halves. An entry starts with a number: 4 times how many bytes of the word are here, plus 2 when the word is longer than that, plus 1 when it has a character that is not ASCII. The bytes follow. When the word is longer, the position of the whole word in the postings file comes next. An entry of a leaf then says how many documents have the word, and where these are, and one of a level above has the number of a page.

page, pageNumber, entryCount: the page that I am in.
entry: the number of my entry, from 1.
index: the last byte of the page that I read.
start, size, isLong, isASCII, longPosition: where the bytes of the word begin, and what the first number says.
"
Class {
	#name : 'TextTermCursor',
	#superclass : 'Object',
	#instVars : [
		'segment',
		'field',
		'page',
		'pageNumber',
		'entryCount',
		'entry',
		'index',
		'start',
		'size',
		'isLong',
		'isASCII',
		'longPosition'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextTermCursor class >> maximumSize [
	"Answer how many bytes of a word are in an entry at most. A page has room for several entries then."

	^ 1000
]

{ #category : 'instance creation' }
TextTermCursor class >> on: aSegmentField [
	"Answer a cursor that is nowhere yet. goToFirst or goTo: comes next."

	^ self new setField: aSegmentField
]

{ #category : 'testing' }
TextTermCursor >> atEnd [
	"Tell whether I am after the last word."

	^ page isNil
]

{ #category : 'accessing' }
TextTermCursor >> bytes [
	"Answer the bytes of the word, or nil after the last one."

	page ifNil: [ ^ nil ].
	^ isLong
		  ifTrue: [ (segment postingsFile readerAt: longPosition) in: [ :reader | reader next: reader nextNumber ] ]
		  ifFalse: [ page copyFrom: start + 1 to: start + size ]
]

{ #category : 'testing' }
TextTermCursor >> canHaveSizeFrom: smallest to: largest [
	"Tell whether the word can have such a number of characters, without reading it. When it is not ASCII, a character has up to 6 bytes."

	isLong ifTrue: [ ^ true ].
	^ size >= smallest and: [
			  size <= (isASCII
				   ifTrue: [ largest ]
				   ifFalse: [ largest * 6 ]) ]
]

{ #category : 'private' }
TextTermCursor >> compareEntry: anInteger with: bytes [

	self goToEntry: anInteger.
	^ self compareWith: bytes
]

{ #category : 'comparing' }
TextTermCursor >> compareWith: bytes [
	"Answer a number under 0 when my word comes before bytes, 0 when it is the same, and a number over 0 when it comes after."

	1 to: (size min: bytes size) do: [ :each |
			| difference |
			difference := (page at: start + each) - (bytes at: each).
			difference = 0 ifFalse: [ ^ difference ] ].
	isLong ifFalse: [ ^ size - bytes size ].
	size < bytes size ifFalse: [ ^ 1 ].
	^ self bytes in: [ :mine |
			  mine = bytes
				  ifTrue: [ 0 ]
				  ifFalse: [
						  (TextTermBytes is: mine before: bytes)
							  ifTrue: [ -1 ]
							  ifFalse: [ 1 ] ] ]
]

{ #category : 'private' }
TextTermCursor >> firstEntryNotBefore: bytes [
	"Answer one more than there are entries when all are before."

	| low high |
	low := 1.
	high := entryCount + 1.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(self compareEntry: middle with: bytes) < 0
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'positioning' }
TextTermCursor >> goTo: bytes [
	"Go to the first word that is not before bytes."

	| found |
	field hasTerms ifFalse: [ ^ self ].
	self goToPage: field rootPage.
	field depth - 1 timesRepeat: [
			found := self firstEntryNotBefore: bytes.
			(found > entryCount or: [ (self compareEntry: found with: bytes) > 0 ]) ifTrue: [ found := found - 1 max: 1 ].
			self goToEntry: found.
			self goToPage: self nextNumber ].
	found := self firstEntryNotBefore: bytes.
	found > entryCount
		ifTrue: [
				entry := entryCount.
				self next ]
		ifFalse: [ self goToEntry: found ]
]

{ #category : 'private' }
TextTermCursor >> goToEntry: anInteger [

	| head |
	entry := anInteger.
	index := (page at: 2 * entry + 1) + ((page at: 2 * entry + 2) bitShift: 8).
	head := self nextNumber.
	start := index.
	size := head bitShift: -2.
	isLong := (head bitAnd: 2) > 0.
	isASCII := (head bitAnd: 1) = 0.
	index := index + size.
	longPosition := isLong ifTrue: [ self nextNumber ]
]

{ #category : 'moving' }
TextTermCursor >> goToFirst [

	field hasTerms ifFalse: [ ^ self ].
	self goToPage: field firstPage.
	self goToEntry: 1
]

{ #category : 'private' }
TextTermCursor >> goToPage: aPageNumber [

	pageNumber := aPageNumber.
	page := segment indexFile page: aPageNumber.
	entryCount := (page at: 1) + ((page at: 2) bitShift: 8)
]

{ #category : 'positioning' }
TextTermCursor >> next [
	"Go to the next word."

	entry < entryCount ifTrue: [ ^ self goToEntry: entry + 1 ].
	pageNumber < field lastPage ifFalse: [ ^ page := nil ].
	self goToPage: pageNumber + 1.
	self goToEntry: 1
]

{ #category : 'private' }
TextTermCursor >> nextNumber [

	| byte value shift |
	index := index + 1.
	value := page at: index.
	value > 127 ifFalse: [ ^ value ].
	value := value bitAnd: 127.
	shift := 7.
	[
		index := index + 1.
		byte := page at: index.
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'accessing' }
TextTermCursor >> postings [
	"Answer the TextSegmentPostings of the word. Ask once at each word."

	| count documents places |
	count := self nextNumber.
	documents := self nextNumber.
	places := documents + self nextNumber.
	^ TextSegmentPostings
		  file: segment postingsFile
		  documentCount: count
		  documentsAt: documents
		  placesAt: places
		  blocksAt: (count < TextDiskBlocks maximumSize ifFalse: [ places + self nextNumber ])
]

{ #category : 'initialization' }
TextTermCursor >> setField: aSegmentField [

	field := aSegmentField.
	segment := field segment
]

{ #category : 'comparing' }
TextTermCursor >> startsWith: bytes [

	(size < bytes size and: [ isLong not ]) ifTrue: [ ^ false ].
	1 to: (size min: bytes size) do: [ :each | (page at: start + each) = (bytes at: each) ifFalse: [ ^ false ] ].
	^ size >= bytes size or: [ self bytes beginsWith: bytes ]
]

{ #category : 'accessing' }
TextTermCursor >> term [

	^ TextTermBytes stringOf: self bytes
]
