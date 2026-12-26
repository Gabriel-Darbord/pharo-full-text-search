"
I write the file of a `TextDiskCommit`: magic bytes and a version, what the commit says, and the CRC-32 of all the bytes before.
"
Class {
	#name : 'TextCommitWriter',
	#superclass : 'TextIndexWriter',
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextCommitWriter class >> magic [

	^ #[ 16r89 70 84 67 13 10 26 10 ]
]

{ #category : 'accessing' }
TextCommitWriter class >> version [
	"Change it when the bytes of a file in the folder change their meaning. No other file is read before a commit."

	^ 1
]
