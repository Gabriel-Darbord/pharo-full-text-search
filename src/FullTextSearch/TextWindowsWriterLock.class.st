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

{ #category : 'private' }
TextWindowsWriterLock >> free [

	File close: handle
]

{ #category : 'locking' }
TextWindowsWriterLock >> lock [
	"The primitive answers nil when the file cannot be opened."

	handle := (File open: file fullName utf8Encoded writable: true) ifNil: [ self signalLocked ]
]
