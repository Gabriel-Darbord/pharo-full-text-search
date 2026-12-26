Extension { #name : 'TextDiskWriter' }

{ #category : '*FullTextSearch-Checks' }
TextDiskWriter >> watchedBy: anObject [
	"From now on anObject hears of what I do in the folder: see TextWatchedFolder."

	folder := TextWatchedFolder of: folder watcher: anObject
]
