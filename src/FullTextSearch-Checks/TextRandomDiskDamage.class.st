"
I damage a file of an index on disk, and open the index to read. It must answer right, as many questions do not read what is damaged, or signal a `TextIndexFileError` that names the file.

```smalltalk
(TextRandomDiskDamage seed: 1) mistakesIn: 10. ""#()""
```

The index has several segments, and removed documents. One damage of 20 takes the whole file away. `bytes` are those of the file that is damaged next.

folder: the index.
files: a dictionary from the name of each file to its bytes when it is right.
file: the name of the file that is damaged.
refusedCount: how many times there was an error.
"
Class {
	#name : 'TextRandomDiskDamage',
	#superclass : 'TextRandomDamage',
	#instVars : [
		'folder',
		'files',
		'file',
		'refusedCount'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'private' }
TextRandomDiskDamage >> checkAnswersOf: anIndex [
	"The questions are asked in another order each time, as the first one that reads the damage ends this."

	(expected copy shuffleBy: questions random) do: [ :each |
		(self hitsOf: each key in: anIndex) = each value ifFalse: [ self error: 'The index answers wrong' ] ]
]

{ #category : 'private' }
TextRandomDiskDamage >> checkError: anError [
	"Without the file of the commit, nothing says which one is missing."

	((anError messageText includesSubstring: file) or: [
		 (file beginsWith: 'commit') and: [ anError messageText includesSubstring: 'the file of the commit is gone' ] ]) ifFalse: [
		self error: 'The error does not name the file' ]
]

{ #category : 'damaging' }
TextRandomDiskDamage >> mistakesIn: anInteger [
	"Damage a file in anInteger ways, one after the other. Answer the name and the bytes of those that were neither refused nor right."

	| mistakes names |
	mistakes := OrderedCollection new.
	names := files keys asArray sort.
	anInteger timesRepeat: [
			| damaged |
			file := names atRandom: questions random.
			bytes := files at: file.
			damaged := (questions random nextInteger: 20) = 1 ifFalse: [ self damagedBytes ].
			[ self opens: damaged ]
				on: Error
				do: [ :error | mistakes add: file -> damaged ].
			self write: bytes ].
	^ mistakes asArray
]

{ #category : 'private' }
TextRandomDiskDamage >> newIndex [

	^ questions addFieldsTo: TextDiskIndex new from: [ :object | object ]
]

{ #category : 'testing' }
TextRandomDiskDamage >> opens: aByteArray [
	"Tell whether nothing was refused. nil stands for a file that is gone."

	| index |
	self write: aByteArray.
	index := self newIndex.
	^ [
		  [
			  index openToReadOn: folder.
			  self checkAnswersOf: index.
			  true ]
			  on: TextIndexFileError
			  do: [ :error |
					  self checkError: error.
					  refusedCount := refusedCount + 1.
					  false ] ] ensure: [ index close ]
]

{ #category : 'initialization' }
TextRandomDiskDamage >> readFiles [

	files := Dictionary new.
	folder files do: [ :each | files at: each basename put: (each binaryReadStreamDo: [ :stream | stream upToEnd ]) ].
	files removeKey: 'writer.lock' ifAbsent: [ ]
]

{ #category : 'accessing' }
TextRandomDiskDamage >> refusedCount [

	^ refusedCount
]

{ #category : 'initialization' }
TextRandomDiskDamage >> setQuestions: aTextRandomQuestions [

	| index objects |
	questions := aTextRandomQuestions.
	refusedCount := 0.
	folder := FileSystem memory root / 'damaged'.
	index := self newIndex
		         openOn: folder;
		         yourself.
	objects := (1 to: 600) collect: [ :each | questions object ].
	#( 1 400 401 500 501 600 ) pairsDo: [ :first :last |
			index
				addAll: (objects copyFrom: first to: last);
				commit ].
	1 to: 600 by: 7 do: [ :each | index removeKey: (objects at: each) ].
	index commit.
	expected := (1 to: 10) collect: [ :each |
			            | query |
			            query := questions query.
			            query -> (self hitsOf: query in: index) ].
	index close.
	self readFiles
]

{ #category : 'private' }
TextRandomDiskDamage >> write: aByteArray [

	(folder / file) ensureDelete.
	aByteArray ifNotNil: [ :new | folder / file binaryWriteStreamDo: [ :stream | stream nextPutAll: new ] ]
]
