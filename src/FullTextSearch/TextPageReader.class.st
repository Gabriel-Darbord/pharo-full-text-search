"
I read numbers and bytes that follow each other in a `TextPageFile`. They can go over the end of a page.

A position counts the bytes of the users of the pages, from 0, and not the checksums. So the position of a byte is the number of its page times `TextPageFile class>>payloadSize`, plus its place in the page.

page, pageNumber: the page that I am in, and its number from 0.
index: how many bytes of the page are read.
"
Class {
	#name : 'TextPageReader',
	#superclass : 'Object',
	#instVars : [
		'file',
		'page',
		'pageNumber',
		'index'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextPageReader class >> on: aPageFile [

	^ self new setFile: aPageFile
]

{ #category : 'reading' }
TextPageReader >> copyNumbers: anInteger to: aPageWriter [
	"Give the bytes of the next numbers to aPageWriter."

	| rest size |
	rest := anInteger.
	size := TextPageFile payloadSize.
	[ rest > 0 ] whileTrue: [
			| byte |
			index < size ifFalse: [ self goToPage: pageNumber + 1 ].
			index := index + 1.
			byte := page at: index.
			aPageWriter nextPut: byte.
			byte < 128 ifTrue: [ rest := rest - 1 ] ]
]

{ #category : 'positioning' }
TextPageReader >> goToPage: aPageNumber [

	page := file page: aPageNumber.
	pageNumber := aPageNumber.
	index := 0
]

{ #category : 'reading' }
TextPageReader >> next [
	"Answer the next byte."

	index < TextPageFile payloadSize ifFalse: [ self goToPage: pageNumber + 1 ].
	index := index + 1.
	^ page at: index
]

{ #category : 'reading' }
TextPageReader >> next: anInteger [
	"Answer the next bytes."

	| bytes done |
	anInteger <= (file pageCount * TextPageFile payloadSize - self position) ifFalse: [
		file signalDamage: 'a part of it is larger than the file' ].
	bytes := ByteArray new: anInteger.
	done := 0.
	[ done < anInteger ] whileTrue: [
			| count |
			index < TextPageFile payloadSize ifFalse: [ self goToPage: pageNumber + 1 ].
			count := anInteger - done min: TextPageFile payloadSize - index.
			bytes
				replaceFrom: done + 1
				to: done + count
				with: page
				startingAt: index + 1.
			index := index + count.
			done := done + count ].
	^ bytes
]

{ #category : 'reading' }
TextPageReader >> nextNumber [

	| byte value shift |
	value := self next.
	value > 127 ifFalse: [ ^ value ].
	value := value bitAnd: 127.
	shift := 7.
	[
		byte := self next.
		value := value + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ value
]

{ #category : 'reading' }
TextPageReader >> nextNumberOfSize: anInteger [
	"Read a number that has a fixed size."

	| value |
	value := 0.
	0 to: anInteger - 1 do: [ :each | value := value + (self next bitShift: 8 * each) ].
	^ value
]

{ #category : 'positioning' }
TextPageReader >> position [

	^ pageNumber * TextPageFile payloadSize + index
]

{ #category : 'positioning' }
TextPageReader >> position: aPosition [

	| wanted |
	wanted := aPosition // TextPageFile payloadSize.
	wanted = pageNumber ifFalse: [ self goToPage: wanted ].
	index := aPosition \\ TextPageFile payloadSize
]

{ #category : 'initialization' }
TextPageReader >> setFile: aPageFile [

	file := aPageFile.
	self goToPage: 0
]

{ #category : 'positioning' }
TextPageReader >> skip: anInteger [

	self position: self position + anInteger
]

{ #category : 'reading' }
TextPageReader >> skipNumbers: anInteger [
	"The last byte of a number is the one under 128."

	| rest size |
	rest := anInteger.
	size := TextPageFile payloadSize.
	[ rest > 0 ] whileTrue: [
			index < size ifFalse: [ self goToPage: pageNumber + 1 ].
			index := index + 1.
			(page at: index) < 128 ifTrue: [ rest := rest - 1 ] ]
]
