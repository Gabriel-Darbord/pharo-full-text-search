"
I find the classes and the methods of the image by the words in their names, comments and sources.

```smalltalk
| search |
search := CodeSearch onPackages: #( 'Collections-Unordered' ).
search readAll.
(search search: 'class:bag name:occurrences') first object. ""Bag>>occurrencesOf:""
```

`CodeSearch current` is the search over the whole image, which the window uses. It reads the code in a process of low priority, and answers from what is read so far. `CodeSearch reset` forgets it.

The fields are `name`, `class`, `package`, `comment` (of a class) and `source`. A name is cut into its words. The words are taken in their English stems, and none is left out.

I listen to the changes of the system. A class or a method that changes is only noted, and is read before the next question. So a change costs almost nothing, and an answer is always up to date.

index: a `TextIndex` with the titles of the items as keys.
packages: the names of the packages to read, or nil for all.
unread: the keys that the first reading has still to read.
readCount: how many it has read.
changed: the keys of what has changed since.
changedMutex: guards `changed` and `unread`.
readMutex: one item is read at a time, so that an old source does not replace a new one.
isListening: true when I hear of the changes.
"
Class {
	#name : 'CodeSearch',
	#superclass : 'Object',
	#instVars : [
		'index',
		'packages',
		'unread',
		'readCount',
		'changed',
		'changedMutex',
		'readMutex',
		'isListening'
	],
	#classVars : [
		'Current'
	],
	#category : 'FullTextSearch-Tools-Code',
	#package : 'FullTextSearch-Tools',
	#tag : 'Code'
}

{ #category : 'accessing' }
CodeSearch class >> current [
	"Answer the search over the whole image. The first time, it starts to read the code."

	^ Current ifNil: [
			  Current := self new.
			  Current readInBackground.
			  Current ]
]

{ #category : 'instance creation' }
CodeSearch class >> onPackages: aCollection [
	"Answer a search over the packages with these names. Send it readAll or readInBackground."

	^ self new
		  setPackages: aCollection;
		  yourself
]

{ #category : 'class initialization' }
CodeSearch class >> reset [
	"Forget the search over the whole image, and give back its memory."

	Current ifNotNil: [ :search |
			Current := nil.
			search stop ]
]

{ #category : 'private' }
CodeSearch >> allKeys [

	| keys |
	keys := OrderedCollection new.
	PackageOrganizer default packages do: [ :each |
		(self includesPackage: each name) ifTrue: [ keys addAll: (self keysOfPackage: each) ] ].
	^ keys
]

{ #category : 'searching' }
CodeSearch >> bestHits: anInteger for: aQuestion [
	"Answer an array with the best hits only. For ten hits of one common word this is much faster than search:. For most questions with several words it takes about the same time. It does not say how many hits there are in all."

	self readChanges.
	^ index bestHits: anInteger for: aQuestion
]

{ #category : 'changes' }
CodeSearch >> classChanged: anAnnouncement [
	"The methods of a class that is removed go with it."

	self noteClass: anAnnouncement classAffected
]

{ #category : 'changes' }
CodeSearch >> classMoved: anAnnouncement [

	self noteClass: anAnnouncement classAffected
]

{ #category : 'changes' }
CodeSearch >> classRenamed: anAnnouncement [

	{
		anAnnouncement oldName.
		anAnnouncement newName } do: [ :each |
		self note: (self keysOfClass: anAnnouncement classAffected instanceSide named: each asString) ]
]

{ #category : 'changes' }
CodeSearch >> codeAnnouncer [

	^ self class codeChangeAnnouncer
]

{ #category : 'testing' }
CodeSearch >> includesPackage: aString [

	^ packages isNil or: [ packages includes: aString asSymbol ]
]

{ #category : 'accessing' }
CodeSearch >> index [

	^ index
]

{ #category : 'initialization' }
CodeSearch >> initialize [

	super initialize.
	index := self newIndex.
	unread := OrderedCollection new.
	readCount := 0.
	changed := Set new.
	changedMutex := Mutex new.
	readMutex := Mutex new.
	isListening := false
]

{ #category : 'private' }
CodeSearch >> keysOfClass: aClass named: aString [
	"Answer the keys of a class and its methods, with the name that the class has or had. The class side of a trait has another name than that of a class."

	| sideName |
	sideName := aClass classSide name copyAfterLast: Character space.
	^ { aString } , (aClass instanceSide selectors
		   collect: [ :each |
				   '{1}>>{2}' format: {
						   aString.
						   each } ]
		   as: Array) , (aClass classSide selectors
		   collect: [ :each |
				   '{1} {2}>>{3}' format: {
						   aString.
						   sideName.
						   each } ]
		   as: Array)
]

{ #category : 'private' }
CodeSearch >> keysOfPackage: aPackage [

	^ (aPackage definedClasses collect: [ :each | each name asString ] as: Array)
	  , (aPackage methods collect: [ :each | MethodItem titleOf: each selector in: each methodClass ] as: Array)
]

{ #category : 'changes' }
CodeSearch >> listen [
	"The announcer refers to me weakly, so a search that nobody uses goes away."

	isListening ifTrue: [ ^ self ].
	isListening := true.
	self codeAnnouncer weak
		when: ClassAdded , ClassRemoved , ClassCommented , ClassModifiedClassDefinition send: #classChanged: to: self;
		when: ClassRepackaged send: #classMoved: to: self;
		when: ClassRenamed send: #classRenamed: to: self;
		when: MethodAdded , MethodModified , MethodRemoved , MethodRepackaged send: #methodChanged: to: self;
		when: PackageRenamed send: #packageRenamed: to: self
]

{ #category : 'changes' }
CodeSearch >> methodChanged: anAnnouncement [

	self note: { (MethodItem titleOf: anAnnouncement selector in: anAnnouncement methodClass) }
]

{ #category : 'private' }
CodeSearch >> newIndex [
	"The questions come from a person who types: what is wrong is read as words."

	| new names |
	new := TextIndex keyOf: [ :item | item title ] objectOf: [ :title | CodeItem at: title ].
	names := TextAnalyzer code: 'english'.
	new
		field: #name
		of: [ :item | item name ]
		weight: 3
		analyzer: names;
		field: #class
		of: [ :item | item className ]
		weight: 1.5
		analyzer: names;
		field: #package
		of: [ :item | item packageName ]
		weight: 0.5
		analyzer: names;
		field: #comment of: [ :item | item comment ] language: 'english';
		field: #source
		of: [ :item | item source ]
		weight: 1
		analyzer: names.
	new parser
		beLenient;
		readUnknownFieldsAsWords.
	^ new
]

{ #category : 'changes' }
CodeSearch >> note: aCollection [
	"This runs in the process that changes the code, so it does as little as possible."

	changedMutex critical: [ changed addAll: aCollection ]
]

{ #category : 'private' }
CodeSearch >> noteClass: aClass [

	| class |
	class := aClass instanceSide.
	self note: (self keysOfClass: class named: class originalName)
]

{ #category : 'changes' }
CodeSearch >> packageRenamed: anAnnouncement [

	self note: (self keysOfPackage: anAnnouncement package)
]

{ #category : 'printing' }
CodeSearch >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: index size;
		nextPutAll: ' classes and methods)'
]

{ #category : 'reading' }
CodeSearch >> progress [
	"Answer from 0 to 1, how much of the first reading is done."

	| rest |
	rest := unread size.
	^ rest = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ readCount / (readCount + rest) ]
]

{ #category : 'private' }
CodeSearch >> read: aString [

	readMutex critical: [
			| item |
			item := CodeItem at: aString.
			(item isNotNil and: [ self includesPackage: item packageName ])
				ifTrue: [ index add: item ]
				ifFalse: [ index removeKey: aString ] ]
]

{ #category : 'reading' }
CodeSearch >> readAll [
	"Read all the code now."

	self start.
	self readUnread
]

{ #category : 'private' }
CodeSearch >> readChanges [
	"A key leaves the set before it is read, so a change that comes in between puts it there again."

	| key |
	[ (key := changedMutex critical: [ changed isEmpty ifFalse: [ changed remove: changed anyOne ] ]) isNotNil ] whileTrue: [
		self read: key ]
]

{ #category : 'reading' }
CodeSearch >> readInBackground [
	"Read all the code in a process that runs when nothing else does."

	self start.
	[ self readUnread ] forkAt: Processor userBackgroundPriority named: 'Full-text search reads the code'
]

{ #category : 'private' }
CodeSearch >> readUnread [

	| key |
	[ (key := changedMutex critical: [ unread isEmpty ifFalse: [ unread removeFirst ] ]) isNotNil ] whileTrue: [
			self read: key.
			readCount := readCount + 1 ].
	index compact
]

{ #category : 'searching' }
CodeSearch >> search: aQuestion [

	^ self search: aQuestion limit: nil
]

{ #category : 'searching' }
CodeSearch >> search: aQuestion limit: anInteger [
	"Answer a TextAnswer. The objects of its hits are items, or nil for what has gone since."

	self readChanges.
	^ index search: aQuestion limit: anInteger
]

{ #category : 'initialization' }
CodeSearch >> setPackages: aCollection [

	packages := aCollection collect: [ :each | each asSymbol ] as: Set
]

{ #category : 'reading' }
CodeSearch >> start [
	"Listen first: what changes from now on is read again."

	self listen.
	changedMutex critical: [ unread := self allKeys ]
]

{ #category : 'reading' }
CodeSearch >> stop [
	"Stop to read and to listen. What was read stays."

	changedMutex critical: [ unread := OrderedCollection new ].
	self codeAnnouncer unsubscribe: self.
	isListening := false
]
