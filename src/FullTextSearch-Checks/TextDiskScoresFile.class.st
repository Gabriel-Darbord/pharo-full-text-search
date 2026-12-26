"
I do the same with an index on disk. It gets the texts in many commits. Between them it gets others, which are removed later, and it is closed and opened again. So the numbers of the documents and of the words are right only when nothing counts a removed document. My files must have the same bytes as those of the index in memory.

folder: the index, in `checks/results`. It is deleted at the end of `answer:`.
"
Class {
	#name : 'TextDiskScoresFile',
	#superclass : 'TextScoresFile',
	#instVars : [
		'folder'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'private' }
TextDiskScoresFile >> addNumbersTo: anInteger [
	"After each tenth of the texts come others, with the numbers after anInteger. The last of them are removed in the last commit, and are still in their segment."

	| groupSize extra |
	index openOn: folder.
	groupSize := anInteger // 10 max: 1.
	extra := anInteger + 1 to: anInteger + (groupSize // 5).
	1 to: anInteger by: groupSize do: [ :first |
			index
				addAll: (first to: (first + groupSize - 1 min: anInteger));
				addAll: extra;
				commit;
				waitForMerges.
			extra do: [ :each | index remove: each ] ].
	index
		commit;
		close;
		openToReadOn: folder
]

{ #category : 'writing' }
TextDiskScoresFile >> answer: aCollection [

	[ super answer: aCollection ] ensure: [
			index close.
			folder ensureDeleteAll ]
]

{ #category : 'private' }
TextDiskScoresFile >> newIndex [

	folder := self referenceTo: 'index'.
	folder ensureDeleteAll.
	^ TextDiskIndex new
]

{ #category : 'private' }
TextDiskScoresFile >> textAt: anInteger in: aCollection [
	"The numbers after the last one have texts too."

	^ aCollection atWrap: anInteger
]
