"
I am the folder of a writer in a check. I tell a watcher about each moment at which the image could die: before a commit gets its name, after it, and after each file that is deleted. The files of the index are then what the next image would find.

```smalltalk
| watcher folder |
watcher := TextRandomDiskDeaths seed: 1 in: FileSystem memory root / 'watched'.
folder := TextWatchedFolder of: (TextIndexFolder on: FileSystem memory root / 'other') watcher: watcher.
folder commitNumbers. ""#()""
```

watcher: it understands `beforeCommit` and `afterChange`.
"
Class {
	#name : 'TextWatchedFolder',
	#superclass : 'TextIndexFolder',
	#instVars : [
		'watcher'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextWatchedFolder class >> of: aFolder watcher: anObject [
	"The lock stays with aFolder."

	^ (self on: aFolder directory)
		  setWatcher: anObject;
		  yourself
]

{ #category : 'files' }
TextWatchedFolder >> delete: aFileReference [

	| isGone |
	isGone := super delete: aFileReference.
	watcher afterChange.
	^ isGone
]

{ #category : 'initialization' }
TextWatchedFolder >> setWatcher: anObject [

	watcher := anObject
]

{ #category : 'files' }
TextWatchedFolder >> writeCommit: bytes as: anInteger [

	watcher beforeCommit.
	super writeCommit: bytes as: anInteger.
	watcher afterChange
]
