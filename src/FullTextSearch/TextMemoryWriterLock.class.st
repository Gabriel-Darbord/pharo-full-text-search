"
I lock an index in a file system that no other image sees, such as one in memory. The lock is there as long as the file is.
"
Class {
	#name : 'TextMemoryWriterLock',
	#superclass : 'TextWriterLock',
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'private' }
TextMemoryWriterLock >> free [

	file ensureDelete
]

{ #category : 'locking' }
TextMemoryWriterLock >> lock [

	file exists ifTrue: [ ^ self signalLocked ].
	file ensureCreateFile
]
