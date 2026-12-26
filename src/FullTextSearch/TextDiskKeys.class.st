"
I am the keys of the documents that a question found in an index on disk. A `TextAnswer` has me in the place of an array. Most people look at the first hits only, so I read a key when somebody asks for it.

The files that I read stay as long as somebody has the answer, also when a merge has put their documents in another segment. When the index is closed, I cannot read any more.

state: the `TextDiskState` that was searched.
documents: the numbers of the documents.
"
Class {
	#name : 'TextDiskKeys',
	#superclass : 'Object',
	#instVars : [
		'state',
		'documents'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskKeys class >> of: anArray in: aDiskState [

	^ self new setDocuments: anArray in: aDiskState
]

{ #category : 'accessing' }
TextDiskKeys >> at: anInteger [

	^ state at: (documents at: anInteger)
]

{ #category : 'enumerating' }
TextDiskKeys >> collect: aBlock [
	"Answer an array."

	^ documents collect: [ :each | aBlock value: (state at: each) ] as: Array
]

{ #category : 'printing' }
TextDiskKeys >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self size;
		nextPutAll: ' keys)'
]

{ #category : 'initialization' }
TextDiskKeys >> setDocuments: anArray in: aDiskState [

	documents := anArray.
	state := aDiskState
]

{ #category : 'accessing' }
TextDiskKeys >> size [

	^ documents size
]
