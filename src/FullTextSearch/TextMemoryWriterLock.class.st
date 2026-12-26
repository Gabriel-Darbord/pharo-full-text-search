"
I lock an index in a file system that no other image sees, such as one in memory. No file is needed for this: the registry of my superclass has the locks of this image.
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
	"The registry has forgotten me, and nothing else knows of the lock."

	
]

{ #category : 'locking' }
TextMemoryWriterLock >> lock [
	"All the others are in this image, so the registry knows them."

	(self class registry keys anySatisfy: [ :each | each isValid and: [ each isOn: file ] ]) ifTrue: [ self signalLocked ]
]
