"
I make sure that an index on disk has one writer at a time, in all the images of the computer.

The operating system keeps the lock, and it frees it when the image ends in any way. So the lock of an image that died is gone, and nobody has to guess whether a writer still lives.

Each of my subclasses knows one way to do this, and `on:` takes the right one. I signal a `TextIndexLockedError` when another writer has the lock.

file: the file that is locked. What is in it does not matter.
session: the session of the image that took the lock. When an image is saved and started again, it has the lock no longer.
"
Class {
	#name : 'TextWriterLock',
	#superclass : 'Object',
	#instVars : [
		'file',
		'session'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'private' }
TextWriterLock class >> classFor: aFileReference [

	aFileReference fileSystem isDiskFileSystem ifFalse: [ ^ TextMemoryWriterLock ].
	^ OSPlatform current isWindows
		  ifTrue: [ TextWindowsWriterLock ]
		  ifFalse: [ TextUnixWriterLock ]
]

{ #category : 'instance creation' }
TextWriterLock class >> on: aFileReference [
	"Lock the file, or signal a TextIndexLockedError."

	^ (self classFor: aFileReference) new
		  setFile: aFileReference;
		  lock;
		  yourself
]

{ #category : 'private' }
TextWriterLock >> free [

	self subclassResponsibility
]

{ #category : 'testing' }
TextWriterLock >> isValid [
	"Tell whether this is still the session that took the lock."

	^ session == Smalltalk session
]

{ #category : 'locking' }
TextWriterLock >> lock [

	self subclassResponsibility
]

{ #category : 'initialization' }
TextWriterLock >> setFile: aFileReference [

	file := aFileReference.
	session := Smalltalk session
]

{ #category : 'private' }
TextWriterLock >> signalCannotOpen [
	"No other writer is the reason."

	^ TextIndexError signal: ('The file {1} cannot be opened to write' format: { file fullName })
]

{ #category : 'private' }
TextWriterLock >> signalLocked [

	^ TextIndexLockedError signal:
		  ('Another writer has the index in {1} open. An index on disk has one writer at a time' format: { file parent fullName })
]

{ #category : 'locking' }
TextWriterLock >> unlock [
	"In another session of the image there is nothing to free."

	self isValid ifTrue: [ self free ]
]
