"
I add, change and remove random texts in an index on disk and in one in memory, and compare their answers after each commit. The hits, their order and their scores must be the same, to the last bit. Between the changes I commit, wait for the merges, put all the segments together, and close the index and open it again. The same seed gives the same changes.

```smalltalk
| changes |
changes := TextRandomDiskChanges seed: 1 in: FileSystem memory root / 'changes'.
changes mistakesIn: 50. ""#()""
```

questions: a `TextRandomQuestions` for the texts and the questions.
texts: a dictionary from a key to an array with the text of each field.
folder: where the index on disk is.
index: the `TextDiskIndex`.
twin: the `TextIndex` that gets the same changes.
mistakes: the questions with another answer.
commitCount: how many times the two were compared.
"
Class {
	#name : 'TextRandomDiskChanges',
	#superclass : 'Object',
	#instVars : [
		'questions',
		'texts',
		'folder',
		'index',
		'twin',
		'mistakes',
		'commitCount'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomDiskChanges class >> seed: anInteger in: aFolder [
	"aFolder is a file reference. What is there is deleted."

	^ self new setQuestions: (TextRandomQuestions seed: anInteger) folder: aFolder
]

{ #category : 'private' }
TextRandomDiskChanges >> addFieldsTo: anIndex [

	^ questions addFieldsTo: anIndex from: [ :key | texts at: key ]
]

{ #category : 'private' }
TextRandomDiskChanges >> bestHitsOf: aQuery in: anIndex [

	^ (anIndex bestHits: 5 for: aQuery) collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'changing' }
TextRandomDiskChanges >> change [
	"There are few keys, so that most of the additions change a text that is here."

	| key |
	key := 'key ' , (questions random nextInteger: 60) printString.
	((texts includesKey: key) and: [ (questions random nextInteger: 3) = 1 ])
		ifTrue: [
				index remove: key.
				twin remove: key.
				texts removeKey: key ]
		ifFalse: [
				texts at: key put: questions object.
				index add: key.
				twin add: key ]
]

{ #category : 'changing' }
TextRandomDiskChanges >> changeDuringMerge [
	"Some of the changes are in a commit before the merge ends, and some are not. There are few segments at the start, so that no change waits for this merge."

	index waitForMerges.
	index writer mergeAllAround: [
			5 timesRepeat: [ self change ].
			self commit.
			5 timesRepeat: [ self change ] ].
	self compareWithReader
]

{ #category : 'private' }
TextRandomDiskChanges >> chooseFrom: anArray [

	^ anArray atRandom: questions random
]

{ #category : 'changing' }
TextRandomDiskChanges >> commit [

	index commit
]

{ #category : 'accessing' }
TextRandomDiskChanges >> commitCount [

	^ commitCount
]

{ #category : 'changing' }
TextRandomDiskChanges >> compact [

	index compact
]

{ #category : 'comparing' }
TextRandomDiskChanges >> compare [

	| query |
	commitCount := commitCount + 1.
	query := questions query.
	(index size = texts size and: [
			 (self hitsOf: query in: index) = (self hitsOf: query in: twin) and: [
				 (self bestHitsOf: query in: index) = (self bestHitsOf: query in: twin) ] ]) ifFalse: [ mistakes add: query ]
]

{ #category : 'comparing' }
TextRandomDiskChanges >> compareWithReader [
	"What the merge has committed must be right without the changes after it. So another index reads the folder, and must have as many objects as mine finds."

	| reader |
	reader := self addFieldsTo: TextDiskIndex new.
	reader openToReadOn: folder.
	[ reader size = index size ifFalse: [ mistakes add: reader size -> index size ] ] ensure: [ reader close ]
]

{ #category : 'private' }
TextRandomDiskChanges >> hitsOf: aQuery in: anIndex [

	^ (anIndex search: aQuery) collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'accessing' }
TextRandomDiskChanges >> index [

	^ index
]

{ #category : 'changing' }
TextRandomDiskChanges >> maintain [
	"One time of 10 commit, and sometimes do more."

	| number |
	number := questions random nextInteger: 1000.
	number > 100 ifTrue: [ ^ self ].
	number <= 5 ifTrue: [ self compact ].
	(number between: 6 and: 20) ifTrue: [
			self commit.
			index waitForMerges ].
	(number between: 21 and: 30) ifTrue: [ self changeDuringMerge ].
	number > 20 ifTrue: [ self commit ].
	(number between: 31 and: 40) ifTrue: [
			index close.
			self open ].
	self compare
]

{ #category : 'comparing' }
TextRandomDiskChanges >> mistakesIn: anInteger [
	"Make anInteger changes, and close the index. Answer the questions that it does not answer as the index in memory does."

	[
		anInteger timesRepeat: [
				self
					change;
					maintain ].
		self commit.
		index verify.
		self compare ] ensure: [ index close ].
	^ mistakes asArray
]

{ #category : 'private' }
TextRandomDiskChanges >> open [
	"With the lowest limit each addition makes a segment, and with the highest one each commit does."

	index := self addFieldsTo: TextDiskIndex new.
	index
		cacheSize: (self chooseFrom: #( 4096 65536 16777216 ));
		memoryLimit: (self chooseFrom: #( 1 20000 33554432 ));
		openOn: folder
]

{ #category : 'initialization' }
TextRandomDiskChanges >> setQuestions: aTextRandomQuestions folder: aFileReference [

	questions := aTextRandomQuestions.
	folder := aFileReference.
	folder ensureDeleteAll.
	texts := Dictionary new.
	mistakes := OrderedCollection new.
	commitCount := 0.
	twin := self addFieldsTo: TextIndex new.
	self open
]
