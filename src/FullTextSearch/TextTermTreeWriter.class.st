"
I write the words of one field as a tree of pages, which a `TextTermCursor` reads. The words come in the order of their bytes. I write the leaves first, and keep the first word of each one for the level above.

file: the `TextPageWriter` of the index file.
bytes: the entries of the page that is being filled.
places: where each of them starts in `bytes`.
firstStart: the first of them, without its numbers.
parents: for each page of the level that is being written, an association from its first word to its number.
firstPage, pageCount, rootPage, depth: see `TextSegmentField`.
"
Class {
	#name : 'TextTermTreeWriter',
	#superclass : 'Object',
	#instVars : [
		'file',
		'bytes',
		'places',
		'firstPage',
		'pageCount',
		'parents',
		'firstStart',
		'rootPage',
		'depth'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextTermTreeWriter class >> on: aPageWriter [

	^ self new setFile: aPageWriter
]

{ #category : 'writing' }
TextTermTreeWriter >> add: aByteArray longAt: aPosition numbers: numbers [
	"Add a word. When it is longer than an entry may have, aPosition says where the whole word is in the postings file."

	| size start stream |
	size := aByteArray size min: TextTermCursor maximumSize.
	stream := WriteStream on: (ByteArray new: size + 12).
	self
		putNumber: size * 4 + (aPosition ifNil: [ 0 ] ifNotNil: [ 2 ]) + ((TextTermBytes isASCII: aByteArray)
				 ifTrue: [ 0 ]
				 ifFalse: [ 1 ])
		on: stream.
	stream next: size putAll: aByteArray startingAt: 1.
	aPosition ifNotNil: [ self putNumber: aPosition on: stream ].
	start := stream contents.
	stream := WriteStream on: (ByteArray new: 24).
	numbers do: [ :each | self putNumber: each on: stream ].
	self addEntry: start with: stream contents
]

{ #category : 'private' }
TextTermTreeWriter >> addEntry: start with: rest [
	"Each entry takes two bytes more for its place, and the page two for how many there are."

	places size * 2 + 4 + bytes position + start size + rest size > TextPageFile payloadSize ifTrue: [ self writePage ].
	places ifEmpty: [ firstStart := start ].
	places add: bytes position.
	bytes
		nextPutAll: start;
		nextPutAll: rest
]

{ #category : 'writing' }
TextTermTreeWriter >> finish [
	"Write the levels above the leaves, until there is one page only."

	places ifEmpty: [ ^ self ].
	self writePage.
	firstPage := parents first value.
	pageCount := parents size.
	depth := 1.
	[ parents size > 1 ] whileTrue: [
			| level |
			level := parents.
			parents := OrderedCollection new.
			level do: [ :each |
				self addEntry: each key with: (ByteArray streamContents: [ :stream | self putNumber: each value on: stream ]) ].
			self writePage.
			depth := depth + 1 ].
	rootPage := parents first value
]

{ #category : 'accessing' }
TextTermTreeWriter >> numbers [
	"Answer what TextSegmentField reads about the words."

	^ {
		  firstPage.
		  pageCount.
		  rootPage.
		  depth }
]

{ #category : 'private' }
TextTermTreeWriter >> putNumber: anInteger on: aStream [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : 'initialization' }
TextTermTreeWriter >> setFile: aPageWriter [

	file := aPageWriter.
	bytes := WriteStream on: (ByteArray new: TextPageFile payloadSize).
	places := OrderedCollection new.
	parents := OrderedCollection new.
	firstPage := pageCount := rootPage := depth := 0
]

{ #category : 'private' }
TextTermTreeWriter >> writePage [

	| start |
	parents add: firstStart -> file startPage.
	start := places size * 2 + 2.
	file nextNumber: places size size: 2.
	places do: [ :each | file nextNumber: start + each size: 2 ].
	file nextPutAll: bytes contents.
	bytes reset.
	places removeAll
]
