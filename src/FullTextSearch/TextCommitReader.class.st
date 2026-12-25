"
I read the bytes that `TextCommitWriter` wrote.

file: where they come from. An error names it.
"
Class {
	#name : 'TextCommitReader',
	#superclass : 'TextIndexReader',
	#instVars : [
		'file'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextCommitReader class >> on: aByteArray file: aFileReference [

	^ self new
		  setFile: aFileReference;
		  setBytes: aByteArray;
		  yourself
]

{ #category : 'initialization' }
TextCommitReader >> setFile: aFileReference [

	file := aFileReference
]

{ #category : 'private' }
TextCommitReader >> signalDamage [

	TextIndexFileError signal: ('The file {1} is damaged: its {2} bytes are not those that were written' format: {
				 file fullName.
				 bytes size })
]

{ #category : 'private' }
TextCommitReader >> signalNoIndex [

	TextIndexFileError signal:
		('The file {1} is damaged, or it is no commit of an index: it starts with other bytes' format: { file fullName })
]

{ #category : 'private' }
TextCommitReader >> writerClass [

	^ TextCommitWriter
]
