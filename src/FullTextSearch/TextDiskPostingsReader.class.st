"
I read `TextDiskPostings` from the first document to the last one, as a `TextPostingsReader` does for an index in memory. With `nextFrom:` I go past the blocks where the document cannot be.

blocks: the `TextDiskBlocks` of the word.
block: the number of the block that I am in, or 0.
documents, counts, size: its documents, how many times each has the word, and how many documents there are.
index: the document that I am at.
places: a reader for the places of this block, or nil when nobody asked for them yet.
unread: how many places there are between that reader and those of my document.
"
Class {
	#name : 'TextDiskPostingsReader',
	#superclass : 'Object',
	#instVars : [
		'blocks',
		'block',
		'documents',
		'counts',
		'size',
		'index',
		'places',
		'unread'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskPostingsReader class >> on: aDiskBlocks [

	^ self new setBlocks: aDiskBlocks
]

{ #category : 'accessing' }
TextDiskPostingsReader >> count [

	^ counts at: index
]

{ #category : 'accessing' }
TextDiskPostingsReader >> document [

	^ documents at: index
]

{ #category : 'private' }
TextDiskPostingsReader >> goToBlock: anInteger [
	"Go to the first document of a block. Tell whether there is such a block."

	anInteger > blocks size ifTrue: [
			block := blocks size.
			index := size.
			^ false ].
	block := anInteger.
	size := blocks read: block into: documents counts: counts.
	index := 1.
	places := nil.
	unread := 0.
	^ true
]

{ #category : 'reading' }
TextDiskPostingsReader >> next [
	"Go to the next document. Tell whether there is one."

	index < size ifFalse: [ ^ self goToBlock: block + 1 ].
	index > 0 ifTrue: [ unread := unread + (counts at: index) ].
	index := index + 1.
	^ true
]

{ #category : 'reading' }
TextDiskPostingsReader >> nextFrom: aDocument [
	"Go to the next document that is not before aDocument. Tell whether there is one."

	(block = 0 or: [ (blocks lastOf: block) < aDocument ]) ifTrue: [
			| wanted |
			wanted := blocks blockOf: aDocument.
			wanted > block ifTrue: [
					(self goToBlock: wanted) ifFalse: [ ^ false ].
					self document >= aDocument ifTrue: [ ^ true ] ] ].
	[ self next ] whileTrue: [ self document >= aDocument ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'reading' }
TextDiskPostingsReader >> places [
	"Answer the places of the word in the document. They can be read once."

	| found place |
	places ifNil: [ places := blocks placesOf: block ].
	places skipNumbers: unread.
	found := Array new: self count.
	place := 0.
	1 to: found size do: [ :each | found at: each put: (place := place + places nextNumber) ].
	unread := self count negated.
	^ found
]

{ #category : 'initialization' }
TextDiskPostingsReader >> setBlocks: aDiskBlocks [

	blocks := aDiskBlocks.
	documents := Array new: blocks class maximumSize.
	counts := Array new: documents size.
	block := size := index := unread := 0
]
