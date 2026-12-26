"
I do the same with an index on disk. The changes before a question are one commit, and the index is closed and opened again from time to time. The answers that I keep are older than the last commits and merges.

```smalltalk
(TextRandomDiskBestHits seed: 1 size: 300) mistakesIn: 20. ""#()""
```

folder: where the index is, in memory.
"
Class {
	#name : 'TextRandomDiskBestHits',
	#superclass : 'TextRandomBestHits',
	#instVars : [
		'folder'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'changing' }
TextRandomDiskBestHits >> change [

	super change.
	index commit
]

{ #category : 'private' }
TextRandomDiskBestHits >> folder [

	^ folder ifNil: [ folder := FileSystem memory root / 'best-hits' ]
]

{ #category : 'comparing' }
TextRandomDiskBestHits >> mistakesIn: anInteger [

	^ [ super mistakesIn: anInteger ] ensure: [ index close ]
]

{ #category : 'private' }
TextRandomDiskBestHits >> newIndex [

	^ (questions addFieldsTo: TextDiskIndex new from: [ :key | texts at: key ])
		  openOn: self folder;
		  yourself
]

{ #category : 'changing' }
TextRandomDiskBestHits >> reopen [
	"The answers that were kept end with the index."

	| new |
	kept removeAll.
	index
		commit;
		close.
	new := self newIndex.
	new fields with: index fields do: [ :one :other | one weight: other weight ].
	new ranking: index ranking.
	index := new.
	counts add: #reopened
]

{ #category : 'initialization' }
TextRandomDiskBestHits >> setQuestions: aTextRandomQuestions size: anInteger [

	super setQuestions: aTextRandomQuestions size: anInteger.
	index commit
]
