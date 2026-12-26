"
I find objects by the words in their texts, as a `TextIndex` does, and my words are in the files of a folder. So I open at once, I can be larger than the memory, and a change does not write all of me again.

```smalltalk
| folder index |
folder := FileSystem memory root / 'notes'.
index := TextDiskIndex of: [ :text | text ].
index openOn: folder.
index addAll: #( 'old fonts' 'new fonts' ).
index commit.
(index search: 'new') first object. ""'new fonts'""
index close.
```

The fields are those of a `TextIndex`, and so are the questions, the answers and the scores. A key goes to the disk for each object: a string, a symbol, an integer, or an array of them. For other objects, make me with `keyOf:objectOf:`.

`add:` and `remove:` count from the next `commit` on. A commit is complete or did not happen, also when the image dies in the middle. What was not committed is lost with `close`.

One index at a time writes in a folder. Any number of others can read there, in this image or in others. A reader keeps the commit that it opened, until `refresh`:

```smalltalk
| folder writer reader |
folder := FileSystem memory root / 'notes'.
writer := TextDiskIndex of: [ :text | text ].
writer openOn: folder; add: 'old fonts'; commit.
reader := TextDiskIndex of: [ :text | text ].
reader openToReadOn: folder.
writer add: 'new fonts'; commit.
reader size. ""1""
reader refresh.
reader size. ""2""
reader close.
writer close.
```

`asDiskIndexOn:` makes me from a `TextIndex`. `importFrom:` adds what a `TextIndex` knows, and `importFile:` what is in the file of one.

folder: a `TextIndexFolder`, or nil when I am closed.
session: the session of the image that opened me. The files are not open in another one.
state: the `TextDiskState` of the commit that I search in.
oldStates: those before it that somebody still uses.
openSegments: the `TextDiskSegment`s whose files are open.
cache, cacheSize: a `TextPageCache`, and how many bytes it can use.
memoryLimit: how many bytes the documents that wait for a commit can use.
writer: a `TextDiskWriter`, or nil when I only read.
mutex: it protects the states and the open files. A search has it only for a moment.
"
Class {
	#name : 'TextDiskIndex',
	#superclass : 'TextAbstractIndex',
	#instVars : [
		'folder',
		'session',
		'state',
		'oldStates',
		'openSegments',
		'cache',
		'cacheSize',
		'memoryLimit',
		'writer'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'fields' }
TextDiskIndex >> addField: aField [

	self checkClosed.
	(self includesField: aField name) ifTrue: [ TextIndexError signal: 'There is already a field ' , aField name ].
	^ fields add: aField
]

{ #category : 'searching' }
TextDiskIndex >> bestHits: anInteger for: aQuestion [

	| query |
	query := self queryOf: aQuestion.
	^ self stateDo: [ :used |
		  self hitsOf: (TextBestSearch best: anInteger for: query in: (self newSearchIn: used)) for: query in: used ]
]

{ #category : 'private' }
TextDiskIndex >> cache [

	^ cache
]

{ #category : 'configuring' }
TextDiskIndex >> cacheSize [

	^ cacheSize
]

{ #category : 'configuring' }
TextDiskIndex >> cacheSize: anInteger [
	"The parts of the files that were read last stay in memory. anInteger is how many bytes they can use. Send it before I am opened. It does not change the answers."

	self checkClosed.
	cacheSize := anInteger
]

{ #category : 'private' }
TextDiskIndex >> checkClosed [

	self isOpen ifTrue: [ TextIndexError signal: 'This has to be said before the index is opened' ]
]

{ #category : 'private' }
TextDiskIndex >> checkOpen [

	folder ifNil: [ ^ TextIndexError signal: 'The index is closed' ].
	self isOpen ifFalse: [ TextIndexError signal: 'The index was opened before the image was saved and started again. Open it again' ]
]

{ #category : 'opening' }
TextDiskIndex >> close [
	"Close the files. What was added or removed after the last commit is lost. A merge that is under way stops. The answers that I gave can no longer say which objects they have."

	self isOpen ifTrue: [ writer ifNotNil: [ writer stop ] ].
	self closeFiles
]

{ #category : 'private' }
TextDiskIndex >> closeFiles [
	"The one who writes leaves only the files of the last commit."

	mutex critical: [
			self isOpen ifTrue: [
					openSegments do: [ :each | each close ].
					writer ifNotNil: [ writer deleteAllButState: state ].
					folder unlock ].
			self forgetFiles ]
]

{ #category : 'private' }
TextDiskIndex >> closeUnused [
	"Close the segments that no state needs any more. Then the writer can delete their files."

	mutex critical: [
			| needed |
			oldStates := oldStates select: [ :each | each isInUse ].
			needed := IdentitySet withAll: state segments.
			oldStates do: [ :each | needed addAll: each segments ].
			writer ifNotNil: [ needed addAll: writer segments ].
			openSegments := openSegments select: [ :each |
					                (needed includes: each)
						                ifTrue: [ true ]
						                ifFalse: [
								                each close.
								                false ] ] ]
]

{ #category : 'adding' }
TextDiskIndex >> commit [
	"What was added and removed until now counts from here on, for me, and for the readers when they ask for it. When this returns, the disk has it. When it does not return, all of it counts or nothing."

	self writer commit
]

{ #category : 'cleaning' }
TextDiskIndex >> compact [
	"Commit, and put all the segments together in one, without the documents that were removed. It takes longer the larger I am. I do what is useful of this on my own."

	self writer compact
]

{ #category : 'enumerating' }
TextDiskIndex >> do: aBlock [

	self stateDo: [ :used | used keysDo: [ :key | (objectBlock value: key) ifNotNil: [ :object | aBlock value: object ] ] ]
]

{ #category : 'private' }
TextDiskIndex >> explain: aQuery forKey: anObject [

	^ self stateDo: [ :used |
			  | number |
			  number := used numberOf: anObject.
			  number = 0 ifFalse: [ aQuery explain: number in: (self newSearchIn: used) ] ]
]

{ #category : 'private' }
TextDiskIndex >> forgetFiles [

	folder := session := state := cache := writer := nil.
	oldStates := OrderedCollection new.
	openSegments := OrderedCollection new
]

{ #category : 'testing' }
TextDiskIndex >> hasOldStates [
	"Tell whether somebody still uses a commit before the one that I search in."

	^ mutex critical: [ oldStates anySatisfy: [ :each | each isInUse ] ]
]

{ #category : 'private' }
TextDiskIndex >> hitsOf: aBestSearch for: aQuery in: aDiskState [

	^ aBestSearch documents with: aBestSearch scores collect: [ :document :score |
			  TextHit
				  index: self
				  query: aQuery
				  key: (aDiskState at: document)
				  score: score ]
]

{ #category : 'moving over' }
TextDiskIndex >> importFile: aFile [
	"Add what a TextIndex with the same fields wrote with saveTo:, and commit. aFile is a file reference or a path. All of it is in memory for a moment."

	| index |
	self writer.
	index := TextIndex keyOf: keyBlock objectOf: objectBlock.
	self giveSettingsTo: index.
	index openFrom: aFile.
	self importFrom: index
]

{ #category : 'moving over' }
TextDiskIndex >> importFrom: aTextIndex [
	"Add what an index in memory with the same fields knows, without reading a text again. Then I commit. An object that I have already takes the words that aTextIndex has for it."

	aTextIndex signatures = self signatures ifFalse: [
		TextIndexError signal: 'The other index has other fields, or its analyzers make other words' ].
	aTextIndex giveDocumentsTo: self writer
]

{ #category : 'testing' }
TextDiskIndex >> includes: anObject [
	"Tell whether the commit that I search in has the object."

	| key |
	key := keyBlock value: anObject.
	^ key isNotNil and: [ self stateDo: [ :used | (used numberOf: key) > 0 ] ]
]

{ #category : 'initialization' }
TextDiskIndex >> initialize [

	super initialize.
	cacheSize := 16 * 1024 * 1024.
	memoryLimit := 32 * 1024 * 1024.
	self forgetFiles
]

{ #category : 'private' }
TextDiskIndex >> install: aDiskState [
	"Those who search now go on in the old state."

	mutex critical: [
			state ifNotNil: [ oldStates add: state ].
			state := aDiskState ].
	self closeUnused
]

{ #category : 'testing' }
TextDiskIndex >> isOpen [

	^ folder isNotNil and: [ session == Smalltalk session ]
]

{ #category : 'testing' }
TextDiskIndex >> isWriter [
	"Tell whether I can change what is in the folder."

	^ self isOpen and: [ writer isNotNil ]
]

{ #category : 'configuring' }
TextDiskIndex >> memoryLimit [

	^ memoryLimit
]

{ #category : 'configuring' }
TextDiskIndex >> memoryLimit: anInteger [
	"The new documents wait in memory for the next commit. When they use more than anInteger bytes, about, they go to the disk before it. Send it before I am opened."

	self checkClosed.
	memoryLimit := anInteger
]

{ #category : 'private' }
TextDiskIndex >> newSearchIn: aDiskState [

	^ (TextSearch
		   fields: fields
		   contents: (aDiskState contents: fields size)
		   documents: aDiskState
		   ranking: ranking)
		  timeLimit: timeLimit;
		  yourself
]

{ #category : 'private' }
TextDiskIndex >> open: aFolder with: aBlock [

	| isOpen |
	self checkClosed.
	fields ifEmpty: [ TextIndexError signal: 'An index needs a field before it is opened' ].
	isOpen := false.
	[
		self forgetFiles.
		folder := TextIndexFolder on: aFolder.
		session := Smalltalk session.
		cache := TextPageCache size: cacheSize.
		aBlock value.
		isOpen := true ] ensure: [ isOpen ifFalse: [ self closeFiles ] ]
]

{ #category : 'private' }
TextDiskIndex >> openBasenames [
	"Answer the names of the files that somebody in this image can still read."

	^ mutex critical: [ openSegments flatCollect: [ :each | each basenames ] as: Set ]
]

{ #category : 'private' }
TextDiskIndex >> openNewSegment: aDiskSegment [
	"The writer has made a segment."

	^ mutex critical: [ self openSegment: aDiskSegment ]
]

{ #category : 'opening' }
TextDiskIndex >> openOn: aFolder [
	"Open the index in aFolder, a file reference or a path, to read and to write. When there is none, make an empty one. When another index writes there, in this image or in another one, a TextIndexLockedError says so."

	self open: aFolder with: [
			| commit |
			folder lock.
			commit := self readCommit ifNil: [ self writeFirstCommit ].
			writer := TextDiskWriter on: self folder: folder commit: commit ]
]

{ #category : 'private' }
TextDiskIndex >> openSegment: aDiskSegment [

	aDiskSegment openWith: cache.
	^ openSegments add: aDiskSegment
]

{ #category : 'opening' }
TextDiskIndex >> openToReadOn: aFolder [
	"Open the last commit of the index in aFolder. I keep it until refresh, whatever others write there."

	self
		open: aFolder
		with: [ self readCommit ifNil: [ TextIndexError signal: 'There is no index in ' , folder directory fullName ] ]
]

{ #category : 'printing' }
TextDiskIndex >> printOn: aStream [

	self isOpen ifTrue: [ ^ super printOn: aStream ].
	aStream nextPutAll: 'a TextDiskIndex(closed)'
]

{ #category : 'private' }
TextDiskIndex >> readCommit [
	"Read the last commit in the folder, open its files and take it as my state. Answer nil when there is none. The index that writes can make another commit while I read, and delete the files of this one: then I begin again."

	| tries |
	tries := 0.
	[
		| number |
		number := folder commitNumbers
			          ifEmpty: [ ^ folder hasSegments ifTrue: [ folder signalNoCommit ] ]
			          ifNotEmpty: [ :numbers | numbers first ].
		[ (TextDiskCommit in: folder number: number) ifNotNil: [ :commit | ^ self take: commit ] ]
			on: TextIndexFileError
			do: [ :error |
					(folder commitNumbers anySatisfy: [ :each | each > number ]) ifFalse: [ error pass ].
					error return ].
		tries := tries + 1.
		tries < 1000 ] whileTrue.
	TextIndexError signal: 'The index gets new commits faster than they can be read'
]

{ #category : 'opening' }
TextDiskIndex >> refresh [
	"Go to the last commit in the folder. Tell whether it is a new one. The index that writes there always has the last one."

	| before |
	self checkOpen.
	writer ifNotNil: [ ^ false ].
	before := state number.
	folder commitNumbers in: [ :numbers | (numbers isNotEmpty and: [ numbers first = before ]) ifTrue: [ ^ false ] ].
	self readCommit ifNil: [ folder signalNoCommit ].
	^ state number ~= before
]

{ #category : 'removing' }
TextDiskIndex >> removeAll [

	self writer removeAll
]

{ #category : 'removing' }
TextDiskIndex >> removeKey: aKey [

	^ self writer removeKey: aKey
]

{ #category : 'searching' }
TextDiskIndex >> search: aQuestion limit: anInteger [

	| query |
	query := self queryOf: aQuestion.
	^ self stateDo: [ :used |
			  | matches keys |
			  matches := query matchesIn: (self newSearchIn: used).
			  keys := TextDiskKeys of: matches documents in: used.
			  mutex critical: [ used addUser: keys ].
			  TextAnswer
				  index: self
				  query: query
				  keys: keys
				  scores: matches scores
				  limit: anInteger ]
]

{ #category : 'accessing' }
TextDiskIndex >> size [
	"Answer how many objects the commit has that I search in."

	^ self stateDo: [ :used | used size ]
]

{ #category : 'private' }
TextDiskIndex >> state [

	^ state
]

{ #category : 'private' }
TextDiskIndex >> stateDo: aBlock [
	"Evaluate aBlock with my state. Its files stay open meanwhile."

	| used |
	used := mutex critical: [
			        self checkOpen.
			        state
				        beginUse;
				        yourself ].
	^ [ aBlock value: used ] ensure: [ mutex critical: [ used endUse ] ]
]

{ #category : 'private' }
TextDiskIndex >> take: aCommit [
	"Open the segments that are not open yet, and search in this commit from now on."

	self checkFields: aCommit fields.
	mutex critical: [
			aCommit parts do: [ :each |
					each segment: (openSegments detect: [ :one | one isSameAs: each segment ] ifNone: [ self openSegment: each segment ]).
					each alive ] ].
	self install: aCommit state.
	^ aCommit
]

{ #category : 'cleaning' }
TextDiskIndex >> verify [
	"Read all the files of the commit that I search in. A TextIndexFileError names the first one that is damaged, and the place. A search does the same, but only for what it reads."

	self stateDo: [ :used | used verify ]
]

{ #category : 'cleaning' }
TextDiskIndex >> waitForMerges [
	"Return when there is nothing to put together any more."

	self writer waitForMerges
]

{ #category : 'private' }
TextDiskIndex >> writeAll: readings [

	self writer writeAll: readings
]

{ #category : 'private' }
TextDiskIndex >> writeFirstCommit [
	"The folder has no index. A reader can open an empty one."

	| commit |
	commit := TextDiskCommit
		          in: folder
		          number: 1
		          segmentNumber: 0
		          fields: self signatures
		          parts: #(  ).
	commit write.
	^ self take: commit
]

{ #category : 'private' }
TextDiskIndex >> writer [

	self checkOpen.
	^ writer ifNil: [ TextIndexError signal: 'The index is open to read only' ]
]
