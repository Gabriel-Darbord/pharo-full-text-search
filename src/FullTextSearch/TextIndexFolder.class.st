"
I am the directory of an index on disk. I know the names of its files, and I am the only one who makes, renames and deletes them.

```smalltalk
| folder |
folder := TextIndexFolder on: FileSystem memory root / 'notes'.
(folder segmentFile: 12 kind: 'index') basename. ""'segment-12.index'""
(folder removedFile: 38 of: 12) basename. ""'segment-12-38.removed'""
(folder commitFile: 40) basename. ""'commit-40'""
folder commitNumbers. ""#()""
```

- `commit-40` says which files make the index. The one with the highest number counts. It is written as `commit-40.new`, and gets its name when it is whole.
- `segment-12.index` and `segment-12.postings` have a part of the documents.
- `segment-12-38.removed` says which documents of the segment 12 are removed. The commit 38 wrote it.
- `writer.lock` is locked by the image that writes. The file stays there, only the lock counts.

I leave all other files of the directory alone.

directory: the file reference.
lock: a `TextWriterLock` when this index can write, or nil.
"
Class {
	#name : 'TextIndexFolder',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'lock'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'files' }
TextIndexFolder class >> close: aStream of: aFileReference [
	"Wait until the disk has the bytes that were written, then close the stream."

	aFileReference fileSystem isDiskFileSystem ifTrue: [
			aStream
				flush;
				sync ].
	aStream close
]

{ #category : 'instance creation' }
TextIndexFolder class >> on: aFileReference [

	^ self new setDirectory: aFileReference asFileReference
]

{ #category : 'files' }
TextIndexFolder class >> openToRead: aFileReference [
	"Answer a stream of bytes. On a disk it has no buffer, as the pages are one."

	^ aFileReference fileSystem isDiskFileSystem
		  ifTrue: [ (File named: aFileReference fullName) openForRead ]
		  ifFalse: [ aFileReference binaryReadStream ]
]

{ #category : 'files' }
TextIndexFolder class >> openToWrite: aFileReference [
	"Answer a stream of bytes to a file that is empty."

	aFileReference ensureDelete.
	^ aFileReference fileSystem isDiskFileSystem
		  ifTrue: [ (File named: aFileReference fullName) openForWrite ]
		  ifFalse: [ aFileReference binaryWriteStream ]
]

{ #category : 'private' }
TextIndexFolder >> basenames [

	^ directory exists
		  ifTrue: [ directory entries collect: [ :each | each basename ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'files' }
TextIndexFolder >> commitFile: anInteger [

	^ directory / ('commit-' , anInteger printString)
]

{ #category : 'accessing' }
TextIndexFolder >> commitNumbers [
	"Answer the numbers of the commits that are whole, the highest first. Usually there is one."

	| numbers |
	numbers := OrderedCollection new.
	self basenames do: [ :each |
			(self numberIn: each after: 'commit-') ifNotNil: [ :number |
				(self commitFile: number) basename = each ifTrue: [ numbers add: number ] ] ].
	^ numbers asArray sort: [ :one :other | one >= other ]
]

{ #category : 'files' }
TextIndexFolder >> delete: aFileReference [
	"Tell whether the file is gone."

	^ [
		  aFileReference ensureDelete.
		  true ]
		  on: Error
		  do: [ false ]
]

{ #category : 'files' }
TextIndexFolder >> deleteAllBut: basenames [
	"Delete the files of the index that are not in basenames. On Windows a file that somebody has open cannot be deleted. It stays, and the next time is another try."

	self basenames do: [ :each |
		((self isMine: each) and: [ (basenames includes: each) not ]) ifTrue: [ self delete: directory / each ] ]
]

{ #category : 'accessing' }
TextIndexFolder >> directory [

	^ directory
]

{ #category : 'files' }
TextIndexFolder >> ensureDirectory [

	directory ensureCreateDirectory
]

{ #category : 'locking' }
TextIndexFolder >> hasLock [

	^ lock isNotNil and: [ lock isValid ]
]

{ #category : 'accessing' }
TextIndexFolder >> hasSegments [

	^ self basenames anySatisfy: [ :each | (self numberIn: each after: 'segment-') isNotNil ]
]

{ #category : 'private' }
TextIndexFolder >> isMine: aString [
	"Tell whether a file has the name of a commit or of a part of a segment, whole or not."

	| segment removed |
	(self numberIn: aString after: 'commit-') ifNotNil: [ :number |
			| name |
			name := (self commitFile: number) basename.
			^ aString = name or: [ aString = (name , '.new') ] ].
	segment := (self numberIn: aString after: 'segment-') ifNil: [ ^ false ].
	(#( 'index' 'postings' ) anySatisfy: [ :kind | (self segmentFile: segment kind: kind) basename = aString ]) ifTrue: [ ^ true ].
	removed := (self numberIn: aString after: ('segment-{1}-' format: { segment })) ifNil: [ ^ false ].
	^ (self removedFile: removed of: segment) basename = aString
]

{ #category : 'accessing' }
TextIndexFolder >> lastSegmentNumber [
	"Answer the highest number in the names of the files, or 0."

	^ self basenames inject: 0 into: [ :highest :each | highest max: ((self numberIn: each after: 'segment-') ifNil: [ 0 ]) ]
]

{ #category : 'locking' }
TextIndexFolder >> lock [

	self ensureDirectory.
	lock := TextWriterLock on: self lockFile
]

{ #category : 'files' }
TextIndexFolder >> lockFile [

	^ directory / 'writer.lock'
]

{ #category : 'private' }
TextIndexFolder >> numberIn: aString after: aPrefix [
	"Answer the number that follows aPrefix, or nil when aString is not of this kind. Leading zeros are not mine."

	| digits |
	(aString beginsWith: aPrefix) ifFalse: [ ^ nil ].
	digits := (aString allButFirst: aPrefix size) readStream upToAny: '-.'.
	(digits isNotEmpty and: [ digits allSatisfy: [ :each | '0123456789' includes: each ] ]) ifFalse: [ ^ nil ].
	^ digits asInteger
]

{ #category : 'printing' }
TextIndexFolder >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: directory;
		nextPut: $)
]

{ #category : 'files' }
TextIndexFolder >> readCommit: anInteger [
	"Answer the bytes of the commit, or nil when it is gone."

	^ [ (self commitFile: anInteger) binaryReadStreamDo: [ :stream | stream upToEnd ] ]
		  on: FileDoesNotExistException
		  do: [ nil ]
]

{ #category : 'files' }
TextIndexFolder >> removedFile: anInteger of: aSegmentNumber [

	^ directory / ('segment-{1}-{2}.removed' format: {
			   aSegmentNumber.
			   anInteger })
]

{ #category : 'private' }
TextIndexFolder >> rename: aFileReference to: anotherFileReference [
	"On Windows another program, such as one that looks for viruses, can have a new file open for a moment."

	| tries |
	tries := 0.
	[ aFileReference renameTo: anotherFileReference basename ]
		on: Error
		do: [ :error |
				tries := tries + 1.
				(tries < 20 and: [ aFileReference exists and: [ anotherFileReference exists not ] ]) ifFalse: [ error pass ].
				(Delay forMilliseconds: 10 * tries) wait.
				error retry ]
]

{ #category : 'files' }
TextIndexFolder >> segmentFile: anInteger kind: aString [

	^ directory / ('segment-{1}.{2}' format: {
			   anInteger.
			   aString })
]

{ #category : 'initialization' }
TextIndexFolder >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'private' }
TextIndexFolder >> signalNoCommit [

	^ TextIndexFileError signal:
		  ('The index in {1} is damaged: it has segments, but the file of the commit is gone' format: { directory fullName })
]

{ #category : 'files' }
TextIndexFolder >> sync [
	"Wait until the disk has the names of the files. Windows has no such message, and writes them in its own journal."

	(directory fileSystem isDiskFileSystem and: [ OSPlatform current isWindows not ]) ifTrue: [
		TextUnixWriterLock syncDirectory: directory ]
]

{ #category : 'locking' }
TextIndexFolder >> unlock [

	lock ifNotNil: [ :old |
			lock := nil.
			old unlock ]
]

{ #category : 'files' }
TextIndexFolder >> writeCommit: bytes as: anInteger [
	"The commit counts from the moment when the file gets its name."

	| file new stream |
	file := self commitFile: anInteger.
	new := directory / (file basename , '.new').
	stream := self class openToWrite: new.
	[ stream nextPutAll: bytes ] ensure: [ self class close: stream of: new ].
	self rename: new to: file.
	self sync
]
