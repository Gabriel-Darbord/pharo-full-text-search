"
I lock a file by opening it to write, on Windows. Pharo opens it so that nobody else can do the same until it is closed, and the system closes the files of a process that ends.

handle: the open file.
"
Class {
	#name : 'TextWindowsWriterLock',
	#superclass : 'TextWriterLock',
	#instVars : [
		'handle'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'system' }
TextWindowsWriterLock >> ffiLibraryName [

	^ 'kernel32.dll'
]

{ #category : 'private' }
TextWindowsWriterLock >> free [

	File close: handle
]

{ #category : 'system' }
TextWindowsWriterLock >> lastError [
	"Answer why the last call of this thread to Windows has failed."

	^ self ffiCall: #( uint GetLastError() )
]

{ #category : 'locking' }
TextWindowsWriterLock >> lock [
	"The primitive answers nil when the file cannot be opened. Windows then has the number 32 when somebody else has it open, and another one when it is read-only, for example. The first question for the number finds the function, which could change it."

	| error |
	self lastError.
	[
		handle := File open: file fullName utf8Encoded writable: true.
		handle ifNil: [ error := self lastError ] ] valueUnpreemptively.
	handle ifNotNil: [ ^ self ].
	error = 32 ifTrue: [ ^ self signalLocked ].
	self signalCannotOpen
]
