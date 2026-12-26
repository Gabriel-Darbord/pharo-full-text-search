"
I compare the answers of an index on disk with those of an index in memory that gets the same changes, I open its folder at each moment at which the image could die, and I damage its files. Then I put faults in the code on purpose, and each of them must be found.
"
Class {
	#name : 'TextDiskCheck',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Checks-Checks',
	#package : 'FullTextSearch-Checks',
	#tag : 'Checks'
}

{ #category : 'accessing' }
TextDiskCheck >> defaultTimeLimit [

	^ 30 minutes
]

{ #category : 'accessing' }
TextDiskCheck >> folder [

	^ FullTextSearchChecks results / 'changes-index'
]

{ #category : 'accessing' }
TextDiskCheck >> mistakesWith: aSource in: aClass [

	^ self mistakesWith: aSource in: aClass from: TextRandomDiskChanges
]

{ #category : 'accessing' }
TextDiskCheck >> mistakesWith: aSource in: aClass from: aChangesClass [
	"Answer what the random changes find while a method is wrong. An error is a find too. Not each seed meets each fault."

	^ (TextPlantedFault in: aClass source: aSource) during: [
			  (1 to: 5) flatCollect: [ :seed |
					  [ (aChangesClass seed: seed in: FileSystem memory root / 'fault') mistakesIn: 500 ]
						  on: Error
						  do: [ :error | { error description } ] ] ]
]

{ #category : 'running' }
TextDiskCheck >> tearDown [

	self folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
TextDiskCheck >> testBestHits [

	1 to: 21 do: [ :seed |
			self assertEmpty: ((TextRandomDiskBestHits seed: seed size: (seed <= 20
						   ifTrue: [ seed * 50 ]
						   ifFalse: [ 4000 ])) mistakesIn: 100) ]
]

{ #category : 'tests' }
TextDiskCheck >> testChanges [
	"5,000 changes on a real disk, and 1,000 for each of 10 other seeds in memory."

	| changes |
	changes := TextRandomDiskChanges seed: 108 in: self folder.
	self assertEmpty: (changes mistakesIn: 5000).
	self assert: changes commitCount > 300.
	1 to: 10 do: [ :seed |
	self assertEmpty: ((TextRandomDiskChanges seed: seed in: FileSystem memory root / 'changes') mistakesIn: 1000) ]
]

{ #category : 'tests' }
TextDiskCheck >> testCommitWithoutItsLastWrite [

	self denyEmpty: (self
			 mistakesWith: 'writeCommitOf: someParts
	| used number commit |
	used := someParts select: [ :each | each size > 0 ].
	number := folder commitNumbers first + 1.
	used do: [ :each | each writeRemoved: number ].
	commit := TextDiskCommit in: folder number: number segmentNumber: segmentNumber fields: index signatures parts: used.
	index install: commit state.
	^ used'
			 in: TextDiskWriter)
]

{ #category : 'tests' }
TextDiskCheck >> testCommitWithoutTheRemovedDocuments [

	self denyEmpty: (self mistakesWith: 'writeRemoved: aCommitNumber' in: TextDiskPart)
]

{ #category : 'tests' }
TextDiskCheck >> testDamage [
	"Most of 2,000 damaged files are refused, and the others give the right answers."

	| damage |
	damage := TextRandomDiskDamage seed: 1.
	self assertEmpty: (damage mistakesIn: 2000).
	self assert: damage refusedCount > 1500
]

{ #category : 'tests' }
TextDiskCheck >> testDeaths [
	"At each moment at which the image could die, the folder has the last commit."

	| deathCount failureCount |
	deathCount := failureCount := 0.
	1 to: 20 do: [ :seed |
			| deaths |
			deaths := TextRandomDiskDeaths seed: seed in: FileSystem memory root / 'deaths'.
			self assertEmpty: (deaths mistakesIn: 500).
			deathCount := deathCount + deaths deathCount.
			failureCount := failureCount + deaths failureCount ].
	self assert: deathCount > 1000.
	self assert: failureCount > 50
]

{ #category : 'tests' }
TextDiskCheck >> testFileOfTheLastCommitWrittenAgain [
	"Each segment counts the files of its removed documents by itself. After a merge, two of them have the same name."

	self denyEmpty: (self
			 mistakesWith: ((TextDiskPart >> #writeRemoved:) sourceCode
					  copyReplaceAll: 'removedNumber := aCommitNumber'
					  with: 'removedNumber := removedNumber + 1')
			 in: TextDiskPart
			 from: TextRandomDiskDeaths)
]

{ #category : 'tests' }
TextDiskCheck >> testNoFault [
	"With the right method in the place of the wrong one there is nothing to find. So the other tests find the faults."

	{
		TextRandomDiskChanges.
		TextRandomDiskDeaths } do: [ :each | self assertEmpty: (self mistakesWith: 'size ^ size' in: TextDiskState from: each) ]
]

{ #category : 'tests' }
TextDiskCheck >> testRemovedDocumentsComeBack [

	self denyEmpty: (self mistakesWith: 'removeFrom: aPart whatIsRemovedIn: someParts ^ aPart' in: TextDiskMerge)
]

{ #category : 'tests' }
TextDiskCheck >> testWrongCountOfDocuments [
	"The scores count those that are removed."

	self denyEmpty: (self mistakesWith: 'size ^ last' in: TextDiskState)
]
