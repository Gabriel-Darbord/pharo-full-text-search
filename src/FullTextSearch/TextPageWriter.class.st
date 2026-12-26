"
I write a file that a `TextPageFile` reads. I write from its first byte to its last one, and never go back.

A number takes one byte for each 7 bits, the low ones first, and the highest bit says that another byte follows. `nextNumber:size:` writes a number with a fixed size, the low byte first.

`close` waits until the disk has the bytes.

page, index: the bytes of the page that is being filled, and how many there are.
pageNumber: how many pages are written before it.
"
Class {
	#name : 'TextPageWriter',
	#superclass : 'Object',
	#instVars : [
		'file',
		'stream',
		'id',
		'page',
		'index',
		'pageNumber',
		'bytes'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextPageWriter class >> newId [
	"Answer a random number for a new file. It has 28 bits, as the checksums."

	^ UUID new hash bitAnd: 16rFFFFFFF
]

{ #category : 'instance creation' }
TextPageWriter class >> on: aFileReference id: anInteger [
	"Make the file, or write over it."

	^ self new setFile: aFileReference id: anInteger
]

{ #category : 'closing' }
TextPageWriter >> abandon [
	"Close the file as it is. It is of no use."

	stream close
]

{ #category : 'closing' }
TextPageWriter >> close [
	"The file is whole after this, also when the computer stops."

	self startPage.
	TextIndexFolder close: stream of: file
]

{ #category : 'accessing' }
TextPageWriter >> file [

	^ file
]

{ #category : 'accessing' }
TextPageWriter >> id [

	^ id
]

{ #category : 'writing' }
TextPageWriter >> nextNumber: anInteger [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			self nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	self nextPut: rest
]

{ #category : 'writing' }
TextPageWriter >> nextNumber: anInteger size: aSize [
	"Write a number that always takes aSize bytes."

	0 to: aSize - 1 do: [ :each | self nextPut: ((anInteger bitShift: -8 * each) bitAnd: 255) ]
]

{ #category : 'writing' }
TextPageWriter >> nextPut: aByte [

	index < TextPageFile payloadSize ifFalse: [ self writePage ].
	index := index + 1.
	page at: index put: aByte
]

{ #category : 'writing' }
TextPageWriter >> nextPutAll: aByteArray [

	| done |
	done := 0.
	[ done < aByteArray size ] whileTrue: [
			| count |
			index < TextPageFile payloadSize ifFalse: [ self writePage ].
			count := aByteArray size - done min: TextPageFile payloadSize - index.
			page
				replaceFrom: index + 1
				to: index + count
				with: aByteArray
				startingAt: done + 1.
			index := index + count.
			done := done + count ]
]

{ #category : 'accessing' }
TextPageWriter >> pageCount [
	"Answer how many pages are written."

	^ pageNumber
]

{ #category : 'accessing' }
TextPageWriter >> position [

	^ pageNumber * TextPageFile payloadSize + index
]

{ #category : 'initialization' }
TextPageWriter >> setFile: aFileReference id: anInteger [

	file := aFileReference.
	id := anInteger.
	stream := TextIndexFolder openToWrite: file.
	page := ByteArray new: TextPageFile payloadSize.
	bytes := ByteArray new: TextPageFile pageSize.
	index := pageNumber := 0
]

{ #category : 'writing' }
TextPageWriter >> startPage [
	"Go to the start of a page, and answer its number."

	index > 0 ifTrue: [ self writePage ].
	^ pageNumber
]

{ #category : 'writing' }
TextPageWriter >> startPageUnlessLeft: anInteger [
	"Go to the next page when this one has not anInteger bytes left. The bytes that are left stay 0."

	TextPageFile payloadSize - index < anInteger ifTrue: [ self writePage ]
]

{ #category : 'private' }
TextPageWriter >> writePage [

	| checksum size |
	size := page size.
	checksum := TextPageFile checksumOf: page id: id page: pageNumber.
	bytes
		replaceFrom: 1
		to: size
		with: page
		startingAt: 1.
	1 to: 4 do: [ :each | bytes at: size + each put: (checksum byteAt: each) ].
	stream nextPutAll: bytes.
	page atAllPut: 0.
	index := 0.
	pageNumber := pageNumber + 1
]
