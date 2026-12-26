Extension { #name : 'TextDiskWriter' }

{ #category : '*FullTextSearch-Tests' }
TextDiskWriter >> mergeAllAround: aBlock [
	"Merge all the parts. aBlock changes the index after the merge has begun and before it writes. It must not wait for merges."

	mergeMutex critical: [
			mutex critical: [ parts isNotEmpty ifTrue: [ self beginMergeOf: parts ] ].
			aBlock value.
			merge ifNotNil: [ self runMerge ] ]
]
