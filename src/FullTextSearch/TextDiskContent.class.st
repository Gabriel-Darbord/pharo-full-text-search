"
I am one field of a `TextDiskState`, for one search. I answer what a `TextFieldContent` answers for an index in memory.

terms: a `TextDiskTerms`.
lengths: a `TextDiskLengths`.
totalLength: the sum of the lengths, for the documents that count.
"
Class {
	#name : 'TextDiskContent',
	#superclass : 'Object',
	#instVars : [
		'terms',
		'lengths',
		'totalLength'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskContent class >> of: aDiskState field: anInteger [

	^ self new setState: aDiskState field: anInteger
]

{ #category : 'accessing' }
TextDiskContent >> blocksOf: aDiskPostings in: aDiskState during: aSearch [
	"Answer the TextDiskBlocks of a word, or nil when the word is rare, as it is read faster without them."

	aDiskPostings documentsSize < 1024 ifTrue: [ ^ nil ].
	^ aDiskPostings blocksWith: lengths during: aSearch
]

{ #category : 'accessing' }
TextDiskContent >> lengths [

	^ lengths
]

{ #category : 'initialization' }
TextDiskContent >> setState: aDiskState field: anInteger [

	terms := TextDiskTerms of: aDiskState field: anInteger.
	lengths := TextDiskLengths of: aDiskState segments starts: aDiskState starts field: anInteger.
	totalLength := aDiskState totalLengthOf: anInteger
]

{ #category : 'accessing' }
TextDiskContent >> terms [

	^ terms
]

{ #category : 'accessing' }
TextDiskContent >> totalLength [

	^ totalLength
]
