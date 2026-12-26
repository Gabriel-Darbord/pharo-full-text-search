Extension { #name : 'TextDiskIndex' }

{ #category : '*FullTextSearch-Tests' }
TextDiskIndex >> hitsOf: aBestSearch for: aQuery [
	"As in a TextIndex. The search is in my state."

	^ self hitsOf: aBestSearch for: aQuery in: state
]

{ #category : '*FullTextSearch-Tests' }
TextDiskIndex >> newSearch [
	"Nobody commits before the search ends, or its files can be closed."

	^ self newSearchIn: state
]
