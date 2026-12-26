"
I am a part of an index on disk: some documents that follow each other, with their keys, their lengths and their words. I am written once and never change. A `TextDiskPart` knows which of my documents were removed since then.

My documents have the numbers from 1 to `documentCount`. A `TextSegmentWriter` writes my two files, and the page docs/disk-format.md describes them.

folder, number: they give the names of my files.
indexId, indexPageCount, postingsId, postingsPageCount: what the commit says about the two files. A file that is another one is damaged for me.
rootPage: the page of the index file that says where the rest is.
indexFile, postingsFile: a `TextPageFile` for each, when I am open.
fields: a `TextSegmentField` for each field.
keyPlacesPage: the first page of the places of the keys.
hashPage: the first page of the table from the hash of a key to its document.
"
Class {
	#name : 'TextDiskSegment',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'number',
		'documentCount',
		'indexId',
		'indexPageCount',
		'postingsId',
		'postingsPageCount',
		'rootPage',
		'indexFile',
		'postingsFile',
		'fields',
		'keyPlacesPage',
		'hashPage'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskSegment class >> in: aFolder number: anInteger [

	^ self new setFolder: aFolder number: anInteger
]

{ #category : 'instance creation' }
TextDiskSegment class >> in: aFolder readFrom: aReader [

	^ (self in: aFolder number: aReader readNumber)
		  readFrom: aReader;
		  yourself
]

{ #category : 'accessing' }
TextDiskSegment class >> keyGroupSize [
	"Answer how many keys have one place in the table of the places."

	^ 16
]

{ #category : 'accessing' }
TextDiskSegment class >> keyPlaceSize [
	"Answer how many bytes a place has in this table."

	^ 6
]

{ #category : 'accessing' }
TextDiskSegment >> basenames [

	^ {
		  self indexReference basename.
		  self postingsReference basename }
]

{ #category : 'opening' }
TextDiskSegment >> close [

	indexFile ifNotNil: [ :file | file close ].
	postingsFile ifNotNil: [ :file | file close ].
	indexFile := postingsFile := nil
]

{ #category : 'opening' }
TextDiskSegment >> copyWith: aPageCache [
	"Answer the same segment with files and a cache of its own. A merge reads this one, so that it does not take the pages of the searches out of their cache."

	^ self copy
		  forgetFiles;
		  openWith: aPageCache;
		  yourself
]

{ #category : 'private' }
TextDiskSegment >> documentAt: anIndex [

	^ self numberInHashTable: anIndex offset: 4
]

{ #category : 'accessing' }
TextDiskSegment >> documentCount [

	^ documentCount
]

{ #category : 'keys' }
TextDiskSegment >> documentsWithKey: aKey hash: aHash do: aBlock [
	"Evaluate aBlock with each document that has this key. All but one can be removed ones."

	| index |
	index := self firstIndexOfHash: aHash.
	[ index < documentCount and: [ (self hashAt: index) = aHash ] ] whileTrue: [
			| document |
			document := self documentAt: index.
			(self keyAt: document) = aKey ifTrue: [ aBlock value: document ].
			index := index + 1 ]
]

{ #category : 'accessing' }
TextDiskSegment >> fieldAt: anInteger [

	^ fields at: anInteger
]

{ #category : 'accessing' }
TextDiskSegment >> fieldCount [

	^ fields size
]

{ #category : 'private' }
TextDiskSegment >> firstIndexOfHash: aHash [
	"Answer the place in the table, from 0, of the first hash that is not under aHash. The hashes are spread over their whole range, so I guess where one is. Two guesses are followed by a search by halves in what is left."

	| low high lowHash highHash guesses |
	low := 0.
	high := documentCount.
	lowHash := 0.
	highHash := 16r10000000.
	guesses := 0.
	[ low < high ] whileTrue: [
			| middle found |
			guesses := guesses + 1.
			middle := (guesses <= 4 and: [ highHash > lowHash and: [ high - low > 64 ] ])
				          ifTrue: [
						          (low + (aHash - lowHash * (high - low) // (highHash - lowHash)) + (guesses even
							            ifTrue: [ 32 ]
							            ifFalse: [ -32 ]) max: low) min: high - 1 ]
				          ifFalse: [ low + high // 2 ].
			found := self hashAt: middle.
			found < aHash
				ifTrue: [
						low := middle + 1.
						lowHash := found ]
				ifFalse: [
						high := middle.
						highHash := found ] ].
	^ low
]

{ #category : 'accessing' }
TextDiskSegment >> folder [

	^ folder
]

{ #category : 'private' }
TextDiskSegment >> forgetFiles [

	indexFile := postingsFile := nil
]

{ #category : 'private' }
TextDiskSegment >> hashAt: anIndex [

	^ self numberInHashTable: anIndex offset: 0
]

{ #category : 'accessing' }
TextDiskSegment >> indexFile [

	^ indexFile ifNil: [ TextIndexError signal: 'The index is closed' ]
]

{ #category : 'accessing' }
TextDiskSegment >> indexId [

	^ indexId
]

{ #category : 'accessing' }
TextDiskSegment >> indexReference [

	^ folder segmentFile: number kind: 'index'
]

{ #category : 'testing' }
TextDiskSegment >> isOpen [

	^ indexFile isNotNil
]

{ #category : 'testing' }
TextDiskSegment >> isSameAs: aSegment [
	"Tell whether both are the same files."

	^ number = aSegment number and: [ indexId = aSegment indexId ]
]

{ #category : 'keys' }
TextDiskSegment >> keyAt: aDocument [
	"Each group of keys has its place in a table."

	| group reader |
	group := aDocument - 1 // self class keyGroupSize.
	reader := self keysFromGroup: group.
	aDocument - 1 \\ self class keyGroupSize timesRepeat: [ reader skip: reader nextNumber ].
	^ TextIndexReader keyIn: (reader next: reader nextNumber)
]

{ #category : 'keys' }
TextDiskSegment >> keyBytesDo: aBlock [
	"Evaluate aBlock with the bytes of each key, in the order of the documents."

	| reader |
	documentCount = 0 ifTrue: [ ^ self ].
	reader := self keysFromGroup: 0.
	documentCount timesRepeat: [ aBlock value: (reader next: reader nextNumber) ]
]

{ #category : 'keys' }
TextDiskSegment >> keysFromGroup: anInteger [
	"Answer a reader at the first key of a group, from 0."

	| perPage reader |
	perPage := TextPageFile payloadSize // self class keyPlaceSize.
	reader := self indexFile readerAt:
		          keyPlacesPage + (anInteger // perPage) * TextPageFile payloadSize + (anInteger \\ perPage * self class keyPlaceSize).
	^ self indexFile readerAt: (reader nextNumberOfSize: self class keyPlaceSize)
]

{ #category : 'accessing' }
TextDiskSegment >> number [

	^ number
]

{ #category : 'private' }
TextDiskSegment >> numberInHashTable: anIndex offset: anOffset [

	| perPage page place |
	perPage := TextPageFile payloadSize // 8.
	page := self indexFile page: hashPage + (anIndex // perPage).
	place := anIndex \\ perPage * 8 + anOffset.
	^ (page at: place + 1) + ((page at: place + 2) bitShift: 8) + ((page at: place + 3) bitShift: 16)
	  + ((page at: place + 4) bitShift: 24)
]

{ #category : 'opening' }
TextDiskSegment >> openWith: aPageCache [
	"Open the two files, and read where the parts are."

	self isOpen ifTrue: [ ^ self ].
	[
		indexFile := TextPageFile
			             on: self indexReference
			             id: indexId
			             pageCount: indexPageCount
			             cache: aPageCache.
		postingsFile := TextPageFile
			                on: self postingsReference
			                id: postingsId
			                pageCount: postingsPageCount
			                cache: aPageCache.
		self readRoot ] ifCurtailed: [ self close ]
]

{ #category : 'accessing' }
TextDiskSegment >> pageCount [

	^ indexPageCount + postingsPageCount
]

{ #category : 'accessing' }
TextDiskSegment >> postingsFile [

	^ postingsFile ifNil: [ TextIndexError signal: 'The index is closed' ]
]

{ #category : 'accessing' }
TextDiskSegment >> postingsReference [

	^ folder segmentFile: number kind: 'postings'
]

{ #category : 'printing' }
TextDiskSegment >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: number;
		nextPutAll: ', ';
		print: documentCount;
		nextPutAll: ' documents)'
]

{ #category : 'storing' }
TextDiskSegment >> readFrom: aReader [
	"My number is read already."

	documentCount := aReader readNumber.
	rootPage := aReader readNumber.
	indexId := aReader readNumber.
	indexPageCount := aReader readNumber.
	postingsId := aReader readNumber.
	postingsPageCount := aReader readNumber
]

{ #category : 'opening' }
TextDiskSegment >> readRoot [

	| reader |
	reader := indexFile readerAt: rootPage * TextPageFile payloadSize.
	fields := Array new: reader nextNumber.
	1 to: fields size do: [ :each | fields at: each put: (TextSegmentField new of: self readFrom: reader) ].
	keyPlacesPage := reader nextNumber.
	hashPage := reader nextNumber
]

{ #category : 'initialization' }
TextDiskSegment >> setDocumentCount: anInteger rootPage: aPageNumber index: anIndexWriter postings: aPostingsWriter [
	"Take what the two TextPageWriters wrote."

	documentCount := anInteger.
	rootPage := aPageNumber.
	indexId := anIndexWriter id.
	indexPageCount := anIndexWriter pageCount.
	postingsId := aPostingsWriter id.
	postingsPageCount := aPostingsWriter pageCount
]

{ #category : 'initialization' }
TextDiskSegment >> setFolder: aFolder number: anInteger [

	folder := aFolder.
	number := anInteger
]

{ #category : 'opening' }
TextDiskSegment >> verify [
	"Read each page of the files. One that is damaged gives a TextIndexFileError."

	indexFile verify.
	postingsFile verify
]

{ #category : 'storing' }
TextDiskSegment >> writeOn: aWriter [

	aWriter
		writeNumber: number;
		writeNumber: documentCount;
		writeNumber: rootPage;
		writeNumber: indexId;
		writeNumber: indexPageCount;
		writeNumber: postingsId;
		writeNumber: postingsPageCount
]
