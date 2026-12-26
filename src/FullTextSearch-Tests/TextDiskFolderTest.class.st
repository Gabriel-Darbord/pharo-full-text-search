"
I test an index in a folder of the real disk. The other tests of the index on disk use a file system in memory, which has no lock of the operating system, and which lets go of an open file.
"
Class {
	#name : 'TextDiskFolderTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
TextDiskFolderTest >> loseAWriterOn: aFolder [
	"Nobody has the index after this, and it was not closed."

	self newIndex
		openOn: aFolder;
		add: 'old fonts';
		commit;
		add: 'later'
]

{ #category : 'accessing' }
TextDiskFolderTest >> newIndex [

	^ TextDiskIndex of: [ :text | text ]
]

{ #category : 'running' }
TextDiskFolderTest >> setUp [
	"The name has letters that are not ASCII, for the calls of the operating system."

	super setUp.
	folder := FileLocator temp asFileReference / ('fts-' , UUID new asString36) / 'été σ'
]

{ #category : 'running' }
TextDiskFolderTest >> tearDown [

	folder parent ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
TextDiskFolderTest >> testLock [

	| lock file |
	folder ensureCreateDirectory.
	file := folder / 'writer.lock'.
	lock := TextWriterLock on: file.
	self should: [ TextWriterLock on: file ] raise: TextIndexLockedError.
	lock unlock.
	(TextWriterLock on: file) unlock.
	self assert: file exists
]

{ #category : 'tests' }
TextDiskFolderTest >> testLockThatCannotBeOpened [
	"No other writer is there, and the error does not speak of one. A directory in the place of the file does this on each system."

	(folder / 'writer.lock') ensureCreateDirectory.
	self
		should: [ self newIndex openOn: folder ]
		raise: TextIndexError
		whoseDescriptionIncludes: 'writer.lock cannot be opened to write'
		description: 'the file is the reason'
]

{ #category : 'tests' }
TextDiskFolderTest >> testLostLockThatWasFreed [
	"The end of a lock that was freed takes nothing from the next one."

	| file next |
	folder ensureCreateDirectory.
	file := folder / 'writer.lock'.
	(TextWriterLock on: file) unlock.
	next := TextWriterLock on: file.
	Smalltalk garbageCollect.
	self should: [ TextWriterLock on: file ] raise: TextIndexLockedError.
	next unlock
]

{ #category : 'tests' }
TextDiskFolderTest >> testLostWriter [
	"The garbage collector frees the lock of an index that was not closed, on the disk and in memory."

	{
		folder.
		(FileSystem memory root / 'notes') } do: [ :each |
			| index |
			self loseAWriterOn: each.
			index := self newIndex.
			index openOn: each.
			self assert: index size equals: 1.
			self should: [ self newIndex openOn: each ] raise: TextIndexLockedError.
			index close ]
]

{ #category : 'tests' }
TextDiskFolderTest >> testRandomChanges [

	self assertEmpty: ((TextRandomDiskChanges seed: 1 in: folder) mistakesIn: 200)
]

{ #category : 'tests' }
TextDiskFolderTest >> testWriterAndReader [

	| writer reader |
	writer := self newIndex openOn: folder.
	reader := self newIndex.
	[
		writer
			add: 'old fonts';
			commit.
		self should: [ reader openOn: folder ] raise: TextIndexLockedError.
		reader openToReadOn: folder.
		writer
			add: 'new fonts';
			remove: 'old fonts';
			compact.
		self assert: (reader search: 'fonts') first object equals: 'old fonts'.
		reader refresh.
		self assert: (reader search: 'fonts') first object equals: 'new fonts' ] ensure: [
			reader close.
			writer close ].
	writer openOn: folder.
	self assert: folder files size equals: 4.
	writer close
]
