"
I am what the file of a commit says: which segments an index on disk has, and which of their documents count. The file gets its name when all of it is written, and it never changes. So a commit is complete, or it did not happen.

folder: a `TextIndexFolder`.
number: a commit has the number of the one before, plus 1 or more. The highest one counts.
segmentNumber: no segment has a higher number.
fields: for each field, an association from its name to the signature of its analyzer.
parts: a `TextDiskPart` for each segment, in the order of the documents.
"
Class {
	#name : 'TextDiskCommit',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'number',
		'segmentNumber',
		'fields',
		'parts'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskCommit class >> in: aFolder number: anInteger [
	"Read a commit, or answer nil when its file is gone."

	^ (aFolder readCommit: anInteger) ifNotNil: [ :bytes | self new readFrom: bytes in: aFolder number: anInteger ]
]

{ #category : 'instance creation' }
TextDiskCommit class >> in: aFolder number: anInteger segmentNumber: aSegmentNumber fields: associations parts: anArray [

	^ self new
		  setFolder: aFolder
		  number: anInteger
		  segmentNumber: aSegmentNumber
		  fields: associations
		  parts: anArray
]

{ #category : 'accessing' }
TextDiskCommit >> fields [

	^ fields
]

{ #category : 'accessing' }
TextDiskCommit >> number [

	^ number
]

{ #category : 'accessing' }
TextDiskCommit >> parts [

	^ parts
]

{ #category : 'storing' }
TextDiskCommit >> readFrom: bytes in: aFolder number: anInteger [

	| reader |
	reader := TextCommitReader on: bytes file: (aFolder commitFile: anInteger).
	folder := aFolder.
	number := reader readNumber.
	number = anInteger ifFalse: [ reader signalDamage ].
	segmentNumber := reader readNumber.
	fields := reader readAll: [ reader readString -> reader readString ].
	parts := reader readAll: [ TextDiskPart in: folder readFrom: reader fieldCount: fields size ].
	reader readEnd
]

{ #category : 'accessing' }
TextDiskCommit >> segmentNumber [

	^ segmentNumber
]

{ #category : 'initialization' }
TextDiskCommit >> setFolder: aFolder number: anInteger segmentNumber: aSegmentNumber fields: associations parts: anArray [

	folder := aFolder.
	number := anInteger.
	segmentNumber := aSegmentNumber.
	fields := associations.
	parts := anArray
]

{ #category : 'accessing' }
TextDiskCommit >> state [

	^ TextDiskState number: number parts: parts
]

{ #category : 'storing' }
TextDiskCommit >> write [

	| writer |
	writer := TextCommitWriter new.
	writer
		writeNumber: number;
		writeNumber: segmentNumber;
		writeAll: fields do: [ :each |
				writer
					writeString: each key;
					writeString: each value ];
		writeAll: parts do: [ :each | each writeOn: writer ].
	folder writeCommit: writer contents as: number
]
