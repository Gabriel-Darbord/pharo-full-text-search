"
I am what one process of the operating system does with an index on disk that others use too. The program `checks/disk.py` starts the processes, reads the lines that I print, and kills some of them.

```smalltalk no example
(TextDiskProcess in: '/tmp/notes' seed: 1) write
```

- `write` checks what the last process has left, and then makes one step after the other, until somebody kills me. It prints `begin 5` before the step 5, `commit 5` before its commit and `end 5` after it. Around a merge that it waits for, it prints `merge 5` and `merged 5`.
- `writeWithFault` does the same with a commit that is not one step.
- `readFor: 60` reads for 60 seconds while another process writes.
- `lock` tries to be a second writer.

steps: a `TextStepTexts`, which knows what the index must have.
"
Class {
	#name : 'TextDiskProcess',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'steps',
		'index'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextDiskProcess class >> in: aString seed: anInteger [

	^ self new setFolder: aString seed: anInteger
]

{ #category : 'private' }
TextDiskProcess >> checkState [
	"Say which step the index has, and whether all of it is there."

	| number |
	number := steps stepOf: index.
	number < steps number ifTrue: [ ^ self say: 'wrong: the index went back to the step ' , number printString ].
	steps goTo: number.
	(steps mistakesOf: index) ifEmpty: [ self say: 'right ' , number printString ] ifNotEmpty: [ :mistakes |
			self say: ('wrong: step {1}, {2}' format: {
						 number.
						 (', ' join: mistakes) }) ]
]

{ #category : 'running' }
TextDiskProcess >> lock [

	[
		index openOn: folder.
		self say: 'open' ]
		on: TextIndexLockedError
		do: [ :error | self say: 'locked: ' , error messageText ].
	index close
]

{ #category : 'running' }
TextDiskProcess >> readFor: seconds [
	"Ask several times in the state that I have, while the writer goes on, then ask for the new one."

	| end |
	end := DateAndTime now + seconds seconds.
	index openToReadOn: folder.
	[ DateAndTime now < end ] whileTrue: [
			3 timesRepeat: [
					self checkState.
					(Delay forMilliseconds: 100 atRandom) wait ].
			index refresh ].
	index close.
	self say: 'done'
]

{ #category : 'private' }
TextDiskProcess >> say: aString [
	"The program that started me must have the line before I go on."

	Stdio stdout
		nextPutAll: aString utf8Encoded;
		nextPut: 10;
		flush
]

{ #category : 'initialization' }
TextDiskProcess >> setFolder: aString seed: anInteger [

	folder := aString asFileReference.
	steps := TextStepTexts seed: anInteger.
	index := steps addFieldsTo: TextDiskIndex new
]

{ #category : 'running' }
TextDiskProcess >> write [

	self say: 'ready'.
	index
		openOn: folder;
		verify.
	self checkState.
	[ true ] whileTrue: [ self writeStep ]
]

{ #category : 'running' }
TextDiskProcess >> writeStep [
	"One step of 5 also waits for the merges, or puts all together."

	| name |
	name := (steps number + 1) printString.
	self say: 'begin ' , name.
	steps changeNext: index.
	self say: 'commit ' , name.
	index commit.
	self say: 'end ' , name.
	steps number \\ 5 = 0 ifFalse: [ ^ self ].
	self say: 'merge ' , name.
	steps number \\ 10 = 0
		ifTrue: [ index compact ]
		ifFalse: [ index waitForMerges ].
	self say: 'merged ' , name
]

{ #category : 'running' }
TextDiskProcess >> writeWithFault [
	"Write the file of a commit under its last name, and in two parts. The program must find this."

	(TextPlantedFault in: TextIndexFolder source: 'writeCommit: bytes as: anInteger

	| file stream |
	file := self commitFile: anInteger.
	stream := self class openToWrite: file.
	stream nextPutAll: (bytes first: bytes size // 2); flush.
	(Delay forMilliseconds: 5) wait.
	stream nextPutAll: (bytes allButFirst: bytes size // 2).
	self class close: stream of: file') during: [ self write ]
]
