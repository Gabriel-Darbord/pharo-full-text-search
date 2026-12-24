"
I damage the file of an index in many ways, as a broken disk or a copy that stopped does. Such a file must be refused, or give an index that answers right.

```smalltalk
(TextRandomDamage seed: 1) mistakesIn: 10. ""#()""
```

questions: makes the texts, the questions and the damages.
bytes: the file that is right.
expected: for each question, what the index answered before it was saved.
"
Class {
	#name : 'TextRandomDamage',
	#superclass : 'Object',
	#instVars : [
		'questions',
		'bytes',
		'expected'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomDamage class >> seed: anInteger [

	^ self new setQuestions: (TextRandomQuestions seed: anInteger)
]

{ #category : 'accessing' }
TextRandomDamage >> bytes [

	^ bytes
]

{ #category : 'private' }
TextRandomDamage >> change: anIndex with: aByte [
	"The byte can be the same as before: then the file is right."

	^ bytes copy
		  at: anIndex put: aByte;
		  yourself
]

{ #category : 'damaging' }
TextRandomDamage >> damagedBytes [

	| kind start size |
	kind := questions random nextInteger: 6.
	start := questions random nextInteger: bytes size.
	kind = 1 ifTrue: [ ^ bytes first: start - 1 ].
	kind = 2 ifTrue: [ ^ self change: start with: ((bytes at: start) bitXor: (1 bitShift: (questions random nextInteger: 8) - 1)) ].
	kind = 3 ifTrue: [ ^ self change: start with: (questions random nextInteger: 256) - 1 ].
	size := questions random nextInteger: (bytes size - start + 1 min: 512).
	kind = 4 ifTrue: [ ^ (bytes first: start - 1) , (bytes allButFirst: start + size - 1) ].
	kind = 5 ifTrue: [ ^ (bytes first: start - 1) , (ByteArray new: size) , (bytes allButFirst: start + size - 1) ].
	^ (bytes first: start + size - 1) , (bytes allButFirst: start - 1)
]

{ #category : 'private' }
TextRandomDamage >> file [

	^ FileSystem memory root / 'damaged.index'
]

{ #category : 'private' }
TextRandomDamage >> hitsOf: aQuery in: anIndex [

	^ (anIndex search: aQuery) collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'damaging' }
TextRandomDamage >> mistakesIn: anInteger [
	"Damage the file in anInteger ways. Answer the bytes of the files that were neither refused nor right."

	^ ((1 to: anInteger) collect: [ :each | self damagedBytes ]) reject: [ :each |
			  [
				  self opens: each.
				  true ]
				  on: Error
				  do: [ :error | error return: false ] ]
]

{ #category : 'private' }
TextRandomDamage >> newIndex [
	"The texts of an object are its key, so the file has long keys."

	^ questions addFieldsTo: TextIndex new from: [ :object | object ]
]

{ #category : 'testing' }
TextRandomDamage >> opens: aByteArray [
	"Tell whether the file is accepted. An index that answers wrong, or another error than the one of a file that is refused, is an error."

	| file index |
	file := self file.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: aByteArray ].
	index := self newIndex.
	[ index openFrom: file ]
		on: TextIndexFileError
		do: [ :error | ^ false ].
	expected do: [ :each | (self hitsOf: each key in: index) = each value ifFalse: [ self error: 'The index answers wrong' ] ].
	^ true
]

{ #category : 'initialization' }
TextRandomDamage >> setQuestions: aTextRandomQuestions [

	| index file |
	questions := aTextRandomQuestions.
	index := self newIndex.
	index addAll: ((1 to: 40) collect: [ :each | questions object ]).
	file := self file.
	index saveTo: file.
	bytes := file binaryReadStreamDo: [ :stream | stream upToEnd ].
	expected := (1 to: 10) collect: [ :each |
			            | query |
			            query := questions query.
			            query -> (self hitsOf: query in: index) ]
]
