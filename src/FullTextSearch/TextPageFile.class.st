"
I read a file of an index on disk, a page at a time, and I check each page that I read.

```smalltalk
| file writer pages |
file := FileSystem memory root / 'some.pages'.
writer := TextPageWriter on: file id: 7.
writer nextNumber: 1000.
writer close.
pages := TextPageFile on: file id: 7 pageCount: writer pageCount cache: (TextPageCache size: 100000).
pages reader nextNumber. ""1000""
pages close.
```

A page has `payloadSize` bytes for its user, and then 4 bytes with their checksum. The checksum begins with the id of the file and the number of the page. So I also find a page that is whole, but belongs to another place or to another file.

A file is written once and never changes after that. When its size is not the one that was written down, or a checksum is wrong, I signal a `TextIndexFileError` with the name of the file and the place.

file: the file reference.
stream: the open file.
id: a random number that the writer of the file chose.
pageCount: how many pages the file has.
cache, number: the `TextPageCache`, and the number that I have there.
buffer: the bytes of the last page that was read, with its checksum.
"
Class {
	#name : 'TextPageFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'stream',
		'id',
		'pageCount',
		'cache',
		'number',
		'buffer'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextPageFile class >> checksumOf: bytes id: anInteger page: aPageNumber [
	"Begin with a number that depends on the place. For each byte, add it and multiply by 1664525, and keep 28 bits. The multiplier is odd, so a change of one byte always changes the result. A CRC-32 takes ten times as long in Pharo, and more than all the rest of the reading. Pharo computes this with a primitive."

	^ ByteArray hashBytes: bytes startingWith: (anInteger bitXor: aPageNumber * 1664525 + 1) \\ 16r10000000
]

{ #category : 'accessing' }
TextPageFile class >> headerOf: aKind [
	"Answer the first bytes of a file. aKind is 1 for the index of a segment, 2 for its postings, and 3 for its removed documents. They are for a person or a program that wants to know what the file is."

	^ self magic , {
		  self version.
		  aKind }
]

{ #category : 'accessing' }
TextPageFile class >> magic [
	"The high byte and the line ends show a file that something copied as a text."

	^ #[ 16r89 70 84 80 13 10 26 10 ]
]

{ #category : 'instance creation' }
TextPageFile class >> on: aFileReference id: anInteger pageCount: aCount cache: aPageCache [
	"Open the file. When there is none, the error of the file system says so."

	^ self new
		  setFile: aFileReference
		  id: anInteger
		  pageCount: aCount
		  cache: aPageCache
]

{ #category : 'accessing' }
TextPageFile class >> pageSize [

	^ 4096
]

{ #category : 'accessing' }
TextPageFile class >> payloadSize [
	"Answer how many bytes of a page are for its user."

	^ 4092
]

{ #category : 'accessing' }
TextPageFile class >> version [
	"Change it when the bytes of a file change their meaning."

	^ 1
]

{ #category : 'closing' }
TextPageFile >> close [

	stream ifNotNil: [ :open |
			stream := nil.
			open close ]
]

{ #category : 'accessing' }
TextPageFile >> file [

	^ file
]

{ #category : 'accessing' }
TextPageFile >> id [

	^ id
]

{ #category : 'accessing' }
TextPageFile >> number [

	^ number
]

{ #category : 'private' }
TextPageFile >> open [

	^ [ TextIndexFolder openToRead: file ]
		  on: FileException
		  do: [ :error | TextIndexFileError signal: ('The file {1} is gone, or it cannot be opened' format: { file fullName }) ]
]

{ #category : 'accessing' }
TextPageFile >> page: aPageNumber [
	"Answer the bytes of a page, from 0. They are not to be changed."

	^ cache page: aPageNumber of: self
]

{ #category : 'accessing' }
TextPageFile >> pageCount [

	^ pageCount
]

{ #category : 'printing' }
TextPageFile >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: file basename;
		nextPutAll: ', ';
		print: pageCount;
		nextPutAll: ' pages)'
]

{ #category : 'reading' }
TextPageFile >> readPage: aPageNumber [
	"Read the bytes of a page from the file. Only the cache asks for this, one process at a time."

	| pageSize payloadSize bytes checksum |
	pageSize := self class pageSize.
	payloadSize := self class payloadSize.
	(aPageNumber between: 0 and: pageCount - 1) ifFalse: [
			self signalDamage: ('a part of it speaks of the page {1}, and it has {2}' format: {
						 aPageNumber.
						 pageCount }) ].
	stream ifNil: [ TextIndexError signal: 'The index is closed' ].
	stream position: aPageNumber * pageSize.
	(stream readInto: buffer startingAt: 1 count: pageSize) = pageSize ifFalse: [ self signalDamageOfPage: aPageNumber ].
	bytes := buffer copyFrom: 1 to: payloadSize.
	checksum := 0.
	pageSize to: payloadSize + 1 by: -1 do: [ :index | checksum := (checksum bitShift: 8) + (buffer at: index) ].
	(self class checksumOf: bytes id: id page: aPageNumber) = checksum ifFalse: [ self signalDamageOfPage: aPageNumber ].
	^ bytes
]

{ #category : 'accessing' }
TextPageFile >> reader [
	"Answer a reader at the first byte."

	^ TextPageReader on: self
]

{ #category : 'accessing' }
TextPageFile >> readerAt: aPosition [

	^ self reader
		  position: aPosition;
		  yourself
]

{ #category : 'initialization' }
TextPageFile >> setFile: aFileReference id: anInteger pageCount: aCount cache: aPageCache [

	file := aFileReference.
	id := anInteger.
	pageCount := aCount.
	cache := aPageCache.
	number := cache newNumber.
	buffer := ByteArray new: self class pageSize.
	stream := self open.
	stream size = (pageCount * self class pageSize) ifFalse: [
			| size |
			size := stream size.
			self close.
			self signalDamage: ('it has {1} bytes, and {2} were written' format: {
						 size.
						 (pageCount * self class pageSize) }) ]
]

{ #category : 'private' }
TextPageFile >> signalDamage: aString [

	^ TextIndexFileError signal: ('The file {1} is damaged: {2}' format: {
				   file fullName.
				   aString })
]

{ #category : 'private' }
TextPageFile >> signalDamageOfPage: aPageNumber [

	^ self signalDamage: ('the bytes from {1} to {2} are not those that were written' format: {
				   (aPageNumber * self class pageSize).
				   (aPageNumber + 1 * self class pageSize - 1) })
]

{ #category : 'reading' }
TextPageFile >> verify [
	"Read each page from the file, also those in the cache."

	0 to: pageCount - 1 do: [ :each | cache readAgain: each of: self ]
]
