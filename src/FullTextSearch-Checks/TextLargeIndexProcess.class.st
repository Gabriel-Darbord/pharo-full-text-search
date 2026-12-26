"
I build an index on disk that is larger than the memory that the image may take, and search in it. The virtual machine refuses more memory than the limit. The program `checks/disk.py` starts me in a process of my own.

```smalltalk no example
(TextLargeIndexProcess in: '/tmp/large' megabytes: 128) runUntil: 700
```

A text has 1,002 words. They are 10 pieces of 100 random words, which other texts have too, a word that only this text has, and a word that one text of 1,000 has. So it is known what a question must find.

limit: how many bytes the old space may have. The image itself is in it.
words: the `TextRandomWords` of the pieces.
texts: the pieces.
random: it says which pieces a text has.
count: how many objects the index has. Their keys are the numbers from 1.
highest: how many bytes the old space had at most.
"
Class {
	#name : 'TextLargeIndexProcess',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'limit',
		'index',
		'texts',
		'random',
		'count',
		'highest',
		'words'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextLargeIndexProcess class >> in: aString megabytes: anInteger [

	^ self new setFolder: aString limit: anInteger * 1024 * 1024
]

{ #category : 'private' }
TextLargeIndexProcess >> addTexts: anInteger [

	index
		addAll: (count + 1 to: count + anInteger);
		commit.
	count := count + anInteger
]

{ #category : 'running' }
TextLargeIndexProcess >> buildUntil: aSize [

	| time |
	time := [
		        index openOn: folder.
		        [ self indexSize < aSize ] whileTrue: [ self addTexts: 2000 ].
		        index
			        waitForMerges;
			        close ] timeToRun.
	self say: ('built {1} texts of 1002 words, {2} on disk, in {3} s' format: {
				 count.
				 (self megabytes: self indexSize).
				 time asSeconds })
]

{ #category : 'private' }
TextLargeIndexProcess >> expect: anObject from: aBlock [

	| found |
	found := aBlock value.
	found = anObject ifFalse: [
			self say: ('wrong: {1} and not {2}' format: {
						 found printString.
						 anObject printString }) ]
]

{ #category : 'accessing' }
TextLargeIndexProcess >> indexSize [

	^ folder files inject: 0 into: [ :sum :each | sum + each size ]
]

{ #category : 'private' }
TextLargeIndexProcess >> megabytes: anInteger [

	^ (anInteger / (1024 * 1024)) rounded printString , ' MB'
]

{ #category : 'private' }
TextLargeIndexProcess >> numberAt: anInteger of: total [
	"The numbers go from the first text to the last one."

	^ 1 + (anInteger - 1 * (count - 1) // (total - 1))
]

{ #category : 'private' }
TextLargeIndexProcess >> ownWordOf: anInteger [

	^ 'own' , anInteger printString
]

{ #category : 'running' }
TextLargeIndexProcess >> runUntil: megabytes [
	"Build until the files have so many megabytes, and search."

	| watcher |
	Smalltalk vm parameterAt: 67 put: limit.
	watcher := [
		           [
			           highest := highest max: Smalltalk vm oldSpace.
			           (Delay forMilliseconds: 20) wait ] repeat ] forkAt: Processor activePriority + 1.
	self buildUntil: megabytes * 1024 * 1024.
	self search.
	watcher terminate.
	self say: ('limit {1}, highest old space {2}' format: {
				 (self megabytes: limit).
				 (self megabytes: highest) })
]

{ #category : 'private' }
TextLargeIndexProcess >> say: aString [

	Stdio stdout
		nextPutAll: aString utf8Encoded;
		nextPut: 10;
		flush
]

{ #category : 'running' }
TextLargeIndexProcess >> search [

	| time |
	time := [ index openToReadOn: folder ] timeToRun.
	self say: ('opened in {1} ms' format: { time asMilliSeconds }).
	self expect: count from: [ index size ].
	self time: 'a word of one text' repeat: 100 do: [ :each | self searchOwnWordOf: (self numberAt: each of: 100) ].
	self time: 'a word of one text of 1000' repeat: 100 do: [ :each | self searchSharedWordOf: each ].
	self time: 'the best 10 of a phrase' repeat: 100 do: [ :each | self searchPhraseOf: (self numberAt: each of: 100) ].
	self time: 'the best 10 of two common words' repeat: 10 do: [ :each | self searchCommonWords: each ].
	time := [ index verify ] timeToRun.
	self say: ('verified in {1} s' format: { time asSeconds }).
	index close
]

{ #category : 'private' }
TextLargeIndexProcess >> searchCommonWords: anInteger [
	"The best hits are the first ones of all the hits."

	| question all |
	question := ' ' join: {
			            (words words at: anInteger).
			            (words words at: anInteger * 20) }.
	all := index search: question.
	self
		expect: ((1 to: 10) collect: [ :each | (all at: each) key -> (all at: each) score ])
		from: [ (index bestHits: 10 for: question) collect: [ :hit | hit key -> hit score ] ]
]

{ #category : 'private' }
TextLargeIndexProcess >> searchOwnWordOf: anInteger [

	self expect: { anInteger } from: [ (index search: (self ownWordOf: anInteger)) asArray collect: [ :hit | hit key ] ]
]

{ #category : 'private' }
TextLargeIndexProcess >> searchPhraseOf: anInteger [
	"The two last words of a text."

	| question |
	question := '"{1} {2}"' format: {
			            (self ownWordOf: anInteger).
			            (self sharedWordOf: anInteger) }.
	self expect: { anInteger } from: [ (index bestHits: 10 for: question) asArray collect: [ :hit | hit key ] ]
]

{ #category : 'private' }
TextLargeIndexProcess >> searchSharedWordOf: anInteger [

	self
		expect: ((1 to: count) select: [ :each | each \\ 1000 = anInteger ]) asArray
		from: [ ((index search: (self sharedWordOf: anInteger)) asArray collect: [ :hit | hit key ]) sorted ]
]

{ #category : 'initialization' }
TextLargeIndexProcess >> setFolder: aString limit: anInteger [

	folder := aString asFileReference.
	limit := anInteger.
	count := highest := 0.
	words := TextRandomWords seed: 108 size: 50000.
	random := words random.
	texts := (1 to: 2000) collect: [ :each | words text: 100 ].
	index := TextDiskIndex of: [ :number | self textOf: number ].
	index
		cacheSize: limit // 16;
		memoryLimit: limit // 16
]

{ #category : 'private' }
TextLargeIndexProcess >> sharedWordOf: anInteger [

	^ 'shared' , (anInteger \\ 1000) printString
]

{ #category : 'private' }
TextLargeIndexProcess >> textOf: anInteger [

	^ String streamContents: [ :stream |
			  10 timesRepeat: [
					  stream
						  nextPutAll: (texts atRandom: random);
						  space ].
			  stream
				  nextPutAll: (self ownWordOf: anInteger);
				  space;
				  nextPutAll: (self sharedWordOf: anInteger) ]
]

{ #category : 'private' }
TextLargeIndexProcess >> time: aString repeat: anInteger do: aBlock [

	| time |
	time := [ 1 to: anInteger do: aBlock ] timeToRun.
	self say: ('{1}: {2} ms each' format: {
				 aString.
				 (time asMilliSeconds / anInteger printShowingDecimalPlaces: 1) })
]
