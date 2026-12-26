"
I make sure that an index on disk has one writer at a time, in all the images of the computer.

The operating system keeps the lock, and it frees it when the image ends in any way. So the lock of an image that died is gone, and nobody has to guess whether a writer still lives.

An index that nobody has any more, and that was never closed, loses its lock too: the garbage collector finds me, and a copy of me frees the lock, as for the files of Pharo. When a lock is refused, `on:` first looks for such an index.

Each of my subclasses knows one way to lock, and `on:` takes the right one. I signal a `TextIndexLockedError` when another writer has the lock.

file: the file that is locked. What is in it does not matter.
session: the session of the image that took the lock. When an image is saved and started again, it has the lock no longer.

Registry: a `FinalizationRegistry` with the locks that this image has.
"
Class {
	#name : 'TextWriterLock',
	#superclass : 'Object',
	#instVars : [
		'file',
		'session'
	],
	#classVars : [
		'Registry'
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

{ #category : 'private' }
TextWriterLock class >> lock: aFileReference [

	| lock |
	lock := (self classFor: aFileReference) new
		        setFile: aFileReference;
		        lock;
		        yourself.
	^ self registry add: lock finalizer: lock copy
]

{ #category : 'instance creation' }
TextWriterLock class >> on: aFileReference [
	"Lock the file, or signal a TextIndexLockedError. The lock can belong to an index of this image that was not closed and that nobody has any more. So look for garbage, and try again."

	^ [ self lock: aFileReference ]
		  on: TextIndexLockedError
		  do: [ :error |
				  self registry isEmpty ifTrue: [ error pass ].
				  Smalltalk garbageCollect.
				  error return: (self lock: aFileReference) ]
]

{ #category : 'accessing' }
TextWriterLock class >> registry [

	^ Registry ifNil: [ Registry := FinalizationRegistry new ]
]

{ #category : 'finalization' }
TextWriterLock >> finalize [
	"I am the copy of a lock that nobody has any more."

	self isValid ifTrue: [ self free ]
]

{ #category : 'private' }
TextWriterLock >> free [

	self subclassResponsibility
]

{ #category : 'testing' }
TextWriterLock >> isOn: aFileReference [

	^ file = aFileReference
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
	"In another session of the image there is nothing to free. The registry forgets me first, or my copy could free the lock of somebody else later."

	self class registry remove: self ifAbsent: [ ^ self ].
	self isValid ifTrue: [ self free ]
]
