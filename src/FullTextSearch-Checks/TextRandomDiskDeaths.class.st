"
I make the changes of my superclass, and look at the folder at each moment at which the image could die. Another index opens it there, reads each page, and must have the last commit that was complete, or the one that is under way. Now and then the file of a commit cannot be written. The writer goes on after that, and nothing may be lost.

A program that kills processes meets such a moment only by chance. I meet each of them.

```smalltalk
| deaths |
deaths := TextRandomDiskDeaths seed: 1 in: FileSystem memory root / 'deaths'.
deaths mistakesIn: 50. ""#()""
deaths deathCount > 10. ""true""
```

committed: what the last commit answers: a question, the number of objects, and the hits.
next: the same for the commit that is under way, or nil.
process: the process that makes the changes. A commit fails only there.
random: the moments of the failures. The changes have random numbers of their own.
canFail: true when somebody here waits for the error.
deathCount: how many times another index opened the folder.
failureCount: how many commits have failed.
"
Class {
	#name : 'TextRandomDiskDeaths',
	#superclass : 'TextRandomDiskChanges',
	#instVars : [
		'committed',
		'next',
		'process',
		'random',
		'canFail',
		'deathCount',
		'failureCount'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'watching' }
TextRandomDiskDeaths >> afterChange [
	"The image could die here. Look at what the next one would find."

	| reader |
	deathCount := deathCount + 1.
	reader := self addFieldsTo: TextDiskIndex new.
	[
		reader
			openToReadOn: folder;
			verify.
		((self does: reader have: committed) or: [ next isNotNil and: [ self does: reader have: next ] ]) ifFalse: [
			mistakes add: 'another state after ' , commitCount printString , ' commits' ] ]
		on: TextIndexError
		do: [ :error | mistakes add: error description ].
	reader close
]

{ #category : 'watching' }
TextRandomDiskDeaths >> beforeCommit [
	"Everything is written but the file of the commit. One time of 10 it cannot be written."

	self afterChange.
	(canFail and: [ Processor activeProcess == process and: [ (random nextInteger: 10) = 1 ] ]) ifFalse: [ ^ self ].
	failureCount := failureCount + 1.
	FileWriteError new signal: 'The disk is full'
]

{ #category : 'changing' }
TextRandomDiskDeaths >> changeDuringMerge [
	"When the merge fails at its end, the index stays as it was, and the changes still wait."

	canFail := true.
	[ super changeDuringMerge ]
		on: FileWriteError
		do: [ self compareWithReader ].
	canFail := false
]

{ #category : 'changing' }
TextRandomDiskDeaths >> commit [
	"Try until the disk takes it."

	| couldFail |
	couldFail := canFail.
	next := self newAnswers.
	canFail := true.
	[ super commit ]
		on: FileWriteError
		do: [ :error | error retry ].
	canFail := couldFail.
	self commitIsDone
]

{ #category : 'private' }
TextRandomDiskDeaths >> commitIsDone [

	committed := next.
	next := nil
]

{ #category : 'changing' }
TextRandomDiskDeaths >> compact [

	next := self newAnswers.
	super compact.
	self commitIsDone
]

{ #category : 'accessing' }
TextRandomDiskDeaths >> deathCount [

	^ deathCount
]

{ #category : 'private' }
TextRandomDiskDeaths >> does: anIndex have: someAnswers [

	^ anIndex size = someAnswers second and: [ (self hitsOf: someAnswers first in: anIndex) = someAnswers last ]
]

{ #category : 'accessing' }
TextRandomDiskDeaths >> failureCount [

	^ failureCount
]

{ #category : 'private' }
TextRandomDiskDeaths >> newAnswers [

	| query |
	query := questions query.
	^ {
		  query.
		  texts size.
		  (self hitsOf: query in: twin) }
]

{ #category : 'private' }
TextRandomDiskDeaths >> open [

	super open.
	index writer watchedBy: self
]

{ #category : 'initialization' }
TextRandomDiskDeaths >> setQuestions: aTextRandomQuestions folder: aFileReference [

	process := Processor activeProcess.
	random := Random seed: 1.
	canFail := false.
	deathCount := failureCount := 0.
	super setQuestions: aTextRandomQuestions folder: aFileReference.
	committed := self newAnswers
]
