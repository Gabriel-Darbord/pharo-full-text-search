"
I change an index on disk, for the `TextDiskIndex` that was opened to write.

New documents wait in memory, in the same tables as those of a `TextIndex`. When they take more than `memoryLimit`, or when somebody asks for a commit, I write them to a new segment. A document that is added again takes the place of the old one, which is then marked as removed. Nobody finds a change before `commit`.

After a commit I look for segments that follow each other and have about the same size, and a process with a low priority puts them together: see `TextDiskMerge`. So an index has few segments, and a document is written again only a few times. When there are too many segments, those who add documents wait for this process.

folder: a `TextIndexFolder`, which has the lock.
mutex: one process at a time changes me. A merge has it only at its end.
parts: the `TextDiskPart`s that the next commit has.
documents, contents, wordCount: the documents that wait in memory, their words, and how many words were read.
segmentNumber: the last number that a segment got.
isChanged: true when the parts are not those of the last commit.
memoryLimit: how many bytes the waiting documents can use, about.
mergeMutex: one merge at a time.
merge: the `TextDiskMerge` that is under way, or nil.
mergeProcess, mergeDone: the process of the merges, and a semaphore for those who wait for its end.
mergeError: what went wrong in it. The next commit signals it.
isStopped: true when the index is being closed.
"
Class {
	#name : 'TextDiskWriter',
	#superclass : 'Object',
	#instVars : [
		'index',
		'folder',
		'mutex',
		'parts',
		'documents',
		'contents',
		'wordCount',
		'segmentNumber',
		'isChanged',
		'memoryLimit',
		'mergeMutex',
		'merge',
		'mergeProcess',
		'mergeDone',
		'mergeError',
		'isStopped'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'accessing' }
TextDiskWriter class >> maximumSegmentCount [
	"With more segments than this, those who change the index wait for the merges."

	^ 40
]

{ #category : 'accessing' }
TextDiskWriter class >> mergeSize [
	"Answer how many segments of about the same size become one. With a larger number a document is written again less often, and a question reads more segments."

	^ 8
]

{ #category : 'instance creation' }
TextDiskWriter class >> on: aDiskIndex folder: aFolder commit: aCommit [
	"aCommit is the last one, and its segments are open."

	^ self new setIndex: aDiskIndex folder: aFolder commit: aCommit
]

{ #category : 'accessing' }
TextDiskWriter class >> smallPageCount [
	"Answer how many pages a segment has that counts as a small one. All the small ones have about the same size for me."

	^ 256
]

{ #category : 'moving over' }
TextDiskWriter >> addDocuments: aDocumentTable contents: anArray [
	"They are those of a TextIndex, which nobody changes meanwhile."

	mutex critical: [
			self flush.
			aDocumentTable size > 0 ifTrue: [ self addSource: (TextBufferSource documents: aDocumentTable contents: anArray) ] ].
	self commit
]

{ #category : 'private' }
TextDiskWriter >> addSource: aBufferSource [
	"Until the segment is written nothing is changed."

	| replaced part |
	replaced := parts collect: [ :each | self documentsIn: each replacedBy: aBufferSource ].
	part := TextSegmentWriter
		        write: { aBufferSource }
		        fieldCount: contents size
		        in: folder
		        number: self newSegmentNumber.
	part ifNil: [ ^ self ].
	index openNewSegment: part segment.
	replaced doWithIndex: [ :some :number | some do: [ :each | self remove: each fromPart: number ] ].
	parts := parts copyWith: part.
	isChanged := true
]

{ #category : 'private' }
TextDiskWriter >> beginMergeOf: someParts [

	merge := TextDiskMerge of: (someParts collect: [ :each | self partToMergeOf: each ]) into: self newSegmentNumber
]

{ #category : 'accessing' }
TextDiskWriter >> byteCount [
	"Answer about how many bytes the waiting documents use: a word that is new needs some objects, one that is known a few bytes."

	^ contents inject: documents last * 100 + (wordCount * 5) into: [ :sum :each | sum + (each terms size * 200) ]
]

{ #category : 'committing' }
TextDiskWriter >> commit [

	mutex critical: [
			self flush.
			isChanged ifTrue: [
					parts := self writeCommitOf: parts.
					isChanged := false.
					index closeUnused ].
			self deleteOldFiles ].
	self hasTooManySegments
		ifTrue: [ self waitForMerges ]
		ifFalse: [ self startMerges ].
	self signalMergeError
]

{ #category : 'merging' }
TextDiskWriter >> compact [

	self
		commit;
		waitForMerges.
	mergeMutex critical: [
			mutex critical: [ (parts size > 1 or: [ parts anySatisfy: [ :each | each hasRemoved ] ]) ifTrue: [ self beginMergeOf: parts ] ].
			merge ifNotNil: [ self runMerge ] ].
	index hasOldStates ifTrue: [ "Answers that nobody has any more keep the old files open until the garbage collector finds them."
			Smalltalk garbageCollect.
			index closeUnused.
			mutex critical: [ self deleteOldFiles ] ]
]

{ #category : 'closing' }
TextDiskWriter >> deleteAllButState: aDiskState [
	"All the files are closed."

	| needed |
	needed := aDiskState parts flatCollect: [ :each | each basenames ] as: Set.
	needed add: (folder commitFile: aDiskState number) basename.
	folder deleteAllBut: needed
]

{ #category : 'private' }
TextDiskWriter >> deleteOldFiles [
	"Delete the files that no commit and nobody in this image needs. On Windows a file stays as long as a reader in another image has it open. Then it is deleted after another commit."

	| needed |
	needed := index openBasenames.
	needed add: (folder commitFile: folder commitNumbers first) basename.
	parts do: [ :each | needed addAll: each basenames ].
	index state parts do: [ :each | needed addAll: each basenames ].
	merge ifNotNil: [ :one | needed addAll: one basenames ].
	folder deleteAllBut: needed
]

{ #category : 'private' }
TextDiskWriter >> documentsIn: aPart replacedBy: aBufferSource [
	"Answer the documents whose key aBufferSource has too. The hashes come in their order, as they are on the disk, so each page is read once."

	^ Array streamContents: [ :stream |
			  aBufferSource hashesDo: [ :hash :key |
					  | document |
					  document := aPart documentWithKey: key hash: hash.
					  document > 0 ifTrue: [ stream nextPut: document ] ] ]
]

{ #category : 'private' }
TextDiskWriter >> finishMerge: aMerge [
	"Put the new segment in the last commit, which gives a new one with the same documents, and in the parts for the next commit. What was removed and is not committed stays so."

	| committed hadChanges |
	aMerge result ifNotNil: [ :part | index openNewSegment: part segment ].
	committed := aMerge applyTo: index state parts.
	hadChanges := isChanged.
	(aMerge applyTo: parts) ifNotNil: [ :some |
			isChanged := true.
			parts := some ].
	committed ifNotNil: [
			self writeCommitOf: committed.
			isChanged := hadChanges ].
	merge := nil.
	index closeUnused.
	self deleteOldFiles
]

{ #category : 'private' }
TextDiskWriter >> flush [
	"Write the waiting documents to a segment. No commit has it yet."

	documents size > 0 ifTrue: [ self addSource: (TextBufferSource documents: documents contents: contents) ].
	self forgetWaiting
]

{ #category : 'private' }
TextDiskWriter >> forgetWaiting [

	documents := TextDocumentTable new.
	contents := index fields collect: [ :each | TextFieldContent new ] as: Array.
	wordCount := 0
]

{ #category : 'merging' }
TextDiskWriter >> hasTooManySegments [

	^ parts size > self class maximumSegmentCount
]

{ #category : 'merging' }
TextDiskWriter >> levelOf: aPart [
	"Answer 0 for a small segment, 1 for one that is up to mergeSize times as large, and so on."

	| level pageCount |
	level := 0.
	pageCount := self class smallPageCount.
	[ aPart segment pageCount > pageCount ] whileTrue: [
			level := level + 1.
			pageCount := pageCount * self class mergeSize ].
	^ level
]

{ #category : 'private' }
TextDiskWriter >> mergeAllThenSignal: aSemaphore [
	"This is the process of the merges. The next commit says what went wrong here."

	[
		[ [ self mergeNext ] whileTrue ]
			on: Error
			do: [ :error | mergeError := error ] ] ensure: [
			mutex critical: [ mergeProcess == Processor activeProcess ifTrue: [ mergeProcess := nil ] ].
			aSemaphore signal ]
]

{ #category : 'private' }
TextDiskWriter >> mergeNext [
	"Tell whether there was something to do. When there was not, a commit that comes after this starts a new process."

	^ mergeMutex critical: [
			  mutex critical: [
					  (isStopped
						   ifTrue: [ nil ]
						   ifFalse: [ self nextRun ]) ifNil: [ mergeProcess := nil ] ifNotNil: [ :run | self beginMergeOf: run ] ].
			  merge isNotNil and: [
					  self runMerge.
					  true ] ]
]

{ #category : 'private' }
TextDiskWriter >> newSegmentNumber [

	^ segmentNumber := segmentNumber + 1
]

{ #category : 'merging' }
TextDiskWriter >> nextRun [
	"Answer the parts to put together next, or nil. They follow each other, so that the documents stay in their order. A run ends at a part of a higher level: a large segment is not written again for a few small ones. A part that has lost a quarter of its documents is written again alone, but only when the commit says so: a merge cannot leave out the others."

	| levels |
	levels := parts collect: [ :each | self levelOf: each ].
	0 to: (levels inject: 0 into: [ :highest :each | highest max: each ]) do: [ :level |
	(self runOf: level in: levels) ifNotNil: [ :run | ^ parts copyFrom: run first to: run last ] ].
	parts do: [ :each |
			| part |
			part := self partToMergeOf: each.
			part documentCount - part size * 4 > part documentCount ifTrue: [ ^ { each } ] ].
	^ self hasTooManySegments ifTrue: [ self smallestRun ]
]

{ #category : 'private' }
TextDiskWriter >> partToMergeOf: aPart [
	"When the last commit has the segment, answer its part. It has what is removed there, and not what is removed since then. So a new segment is right for the last commit too."

	^ index state parts detect: [ :each | each segment == aPart segment ] ifNone: [ aPart ]
]

{ #category : 'private' }
TextDiskWriter >> remove: aDocument fromPart: anIndex [
	"The state that others search in keeps its own part."

	| part |
	part := (parts at: anIndex) asChangeable.
	part remove: aDocument.
	parts := parts copy
		         at: anIndex put: part;
		         yourself.
	isChanged := true
]

{ #category : 'removing' }
TextDiskWriter >> removeAll [

	mutex critical: [
			self forgetWaiting.
			isChanged := isChanged or: [ parts isNotEmpty ].
			parts := #(  ) ]
]

{ #category : 'removing' }
TextDiskWriter >> removeKey: aKey [
	"Tell whether the object was here, on the disk or waiting."

	| hash |
	aKey ifNil: [ ^ false ].
	hash := TextIndexWriter hashOfKey: aKey.
	^ mutex critical: [
			  | number isFound |
			  number := documents numberOf: aKey.
			  isFound := number > 0.
			  isFound ifTrue: [ documents remove: number ].
			  parts doWithIndex: [ :part :partNumber |
					  | document |
					  document := part documentWithKey: aKey hash: hash.
					  document > 0 ifTrue: [
							  self remove: document fromPart: partNumber.
							  isFound := true ] ].
			  isFound ]
]

{ #category : 'private' }
TextDiskWriter >> runMerge [
	"Changes and commits can come meanwhile."

	[
		merge writeIn: folder fieldCount: contents size during: [ isStopped ifTrue: [ ^ self ] ].
		mutex critical: [ self finishMerge: merge ] ] ensure: [ merge := nil ]
]

{ #category : 'private' }
TextDiskWriter >> runOf: aLevel in: levels [
	"Answer the interval of the first run that has enough parts of aLevel, or nil. Parts of a lower level between them go with them."

	| first count |
	first := 1.
	count := 0.
	levels doWithIndex: [ :level :number |
			level > aLevel
				ifTrue: [
						first := number + 1.
						count := 0 ]
				ifFalse: [
						level = aLevel ifTrue: [ count := count + 1 ].
						count = self class mergeSize ifTrue: [ ^ first to: number ] ] ].
	^ nil
]

{ #category : 'accessing' }
TextDiskWriter >> segments [
	"Answer the segments that the next commit needs."

	^ parts collect: [ :each | each segment ]
]

{ #category : 'initialization' }
TextDiskWriter >> setIndex: aDiskIndex folder: aFolder commit: aCommit [

	index := aDiskIndex.
	folder := aFolder.
	memoryLimit := index memoryLimit.
	parts := aCommit parts.
	segmentNumber := aCommit segmentNumber max: folder lastSegmentNumber.
	isChanged := isStopped := false.
	mutex := Mutex new.
	mergeMutex := Mutex new.
	self
		forgetWaiting;
		deleteOldFiles
]

{ #category : 'merging' }
TextDiskWriter >> signalMergeError [
	"What was committed is right all the same, and the files that were to be merged are still there."

	mergeError ifNotNil: [ :error |
			mergeError := nil.
			TextIndexError signal: 'A merge has failed: ' , error description ]
]

{ #category : 'private' }
TextDiskWriter >> smallestRun [
	"Answer the parts that follow each other and have the fewest pages."

	| best bestCount |
	1 to: parts size - self class mergeSize + 1 do: [ :first |
			| run pageCount |
			run := parts copyFrom: first to: first + self class mergeSize - 1.
			pageCount := run inject: 0 into: [ :sum :each | sum + each segment pageCount ].
			(best isNil or: [ pageCount < bestCount ]) ifTrue: [
					best := run.
					bestCount := pageCount ] ].
	^ best
]

{ #category : 'merging' }
TextDiskWriter >> startMerges [
	"Start the process of the merges, when there is something to do and it does not run."

	mutex critical: [
			(mergeProcess isNil and: [ isStopped not and: [ self nextRun isNotNil ] ]) ifTrue: [
					| done |
					mergeDone := done := Semaphore new.
					mergeProcess := [ self mergeAllThenSignal: done ] newProcess.
					mergeProcess
						priority: Processor userBackgroundPriority;
						name: 'Merges of a full-text index';
						resume ] ]
]

{ #category : 'closing' }
TextDiskWriter >> stop [
	"End the merge that is under way. Its files are deleted."

	isStopped := true.
	[ self waitForMergeProcess ] whileTrue.
	mergeMutex critical: [ "A merge that somebody else asked for is over." ]
]

{ #category : 'private' }
TextDiskWriter >> waitForMergeProcess [
	"Tell whether there was one."

	| done |
	done := mutex critical: [ mergeProcess ifNotNil: [ mergeDone ] ].
	done ifNil: [ ^ false ].
	done
		wait;
		signal.
	^ true
]

{ #category : 'merging' }
TextDiskWriter >> waitForMerges [
	"The process has a low priority, and runs while I wait."

	[
		self signalMergeError.
		self startMerges.
		self waitForMergeProcess ] whileTrue
]

{ #category : 'private' }
TextDiskWriter >> write: words for: aKey [
	"An object that waits already is read again. The one on the disk is removed when these documents go there."

	| old number |
	TextIndexWriter bytesOfKey: aKey.
	[
		old := documents numberOf: aKey.
		number := documents add: aKey.
		contents with: words do: [ :content :some |
				content add: some as: number.
				wordCount := wordCount + (some size // 2) ].
		old = 0 ifFalse: [ documents remove: old ].
		documents accept: number ] valueUnpreemptively
]

{ #category : 'adding' }
TextDiskWriter >> writeAll: readings [

	mutex critical: [
			readings do: [ :each | self write: each value for: each key ].
			self byteCount > memoryLimit ifTrue: [ self flush ] ].
	self hasTooManySegments ifTrue: [ self waitForMerges ]
]

{ #category : 'private' }
TextDiskWriter >> writeCommitOf: someParts [
	"Answer the parts that have a document. Whatever happens before the file of the commit has its name, the last commit stays as it is."

	| used number commit |
	used := someParts select: [ :each | each size > 0 ].
	number := folder commitNumbers first + 1.
	used do: [ :each | each writeRemoved: number ].
	commit := TextDiskCommit
		          in: folder
		          number: number
		          segmentNumber: segmentNumber
		          fields: index signatures
		          parts: used.
	commit write.
	index install: commit state.
	^ used
]
