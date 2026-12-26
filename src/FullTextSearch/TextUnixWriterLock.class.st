"
I lock a file with `flock`, on Linux and macOS.

The lock belongs to the open file. It ends when the file is closed, and the system closes the files of a process that ends. A program that the image starts does not get the file.

descriptor: the number of the open file.
"
Class {
	#name : 'TextUnixWriterLock',
	#superclass : 'TextWriterLock',
	#instVars : [
		'descriptor'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'system' }
TextUnixWriterLock class >> syncDirectory: aFileReference [
	"Wait until the disk has the names of the files in a directory. A new name can be lost without this when the power goes."

	| number lock |
	lock := self new.
	number := lock openFile: (lock bytesOf: aFileReference) flags: 0.
	number < 0 ifTrue: [ ^ self ].
	lock syncFile: number.
	lock closeFile: number
]

{ #category : 'system' }
TextUnixWriterLock >> bytesOf: aFileReference [
	"Answer the path as C reads it."

	^ aFileReference fullName utf8Encoded copyWith: 0
]

{ #category : 'system' }
TextUnixWriterLock >> closeFile: anInteger [

	^ self ffiCall: #( int close(int anInteger) )
]

{ #category : 'private' }
TextUnixWriterLock >> closeOnExecFlag [

	^ OSPlatform current isMacOS
		  ifTrue: [ 16r1000000 ]
		  ifFalse: [ 16r80000 ]
]

{ #category : 'system' }
TextUnixWriterLock >> ffiLibraryName [

	^ LibC
]

{ #category : 'private' }
TextUnixWriterLock >> free [

	self closeFile: descriptor
]

{ #category : 'locking' }
TextUnixWriterLock >> lock [
	"6 asks for a lock that nobody else has, and not to wait for it. 2 opens the file to read and write. Pharo makes the file, and has errors of its own when it cannot open it."

	[ file ensureCreateFile ]
		on: Error
		do: [ ^ self signalCannotOpen ].
	descriptor := self openFile: (self bytesOf: file) flags: 2 + self closeOnExecFlag.
	descriptor < 0 ifTrue: [ ^ self signalCannotOpen ].
	(self lockFile: descriptor operation: 6) = 0 ifFalse: [
			self free.
			self signalLocked ]
]

{ #category : 'system' }
TextUnixWriterLock >> lockFile: anInteger operation: anOperation [

	^ self ffiCall: #( int flock(int anInteger, int anOperation) )
]

{ #category : 'system' }
TextUnixWriterLock >> openFile: aByteArray flags: anInteger [

	^ self ffiCall: #( int open(void* aByteArray, int anInteger) )
]

{ #category : 'system' }
TextUnixWriterLock >> syncFile: anInteger [

	^ self ffiCall: #( int fsync(int anInteger) )
]
