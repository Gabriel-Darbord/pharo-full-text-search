"
I number the objects of an index without keeping them alive. When nothing else refers to an object, the garbage collector takes it, and the index no longer finds it.

```smalltalk
| documents number |
documents := TextWeakDocumentTable new.
number := documents add: Object new.
documents accept: number.
Smalltalk garbageCollect.
documents sweep. ""#(1)""
documents size. ""0""
```

Two equal objects are two documents for me.

collections: what the virtual machine counted when I last looked for lost objects. Without a new garbage collection there is nothing to look for.
"
Class {
	#name : 'TextWeakDocumentTable',
	#superclass : 'TextDocumentTable',
	#instVars : [
		'collections'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'private' }
TextWeakDocumentTable >> garbageCollections [
	"Answer how many garbage collections there were: those of the whole memory, and those of the new objects."

	^ (Smalltalk vm parameterAt: 7) -> (Smalltalk vm parameterAt: 9)
]

{ #category : 'initialization' }
TextWeakDocumentTable >> initialize [

	super initialize.
	isIdentity := true.
	collections := self garbageCollections
]

{ #category : 'private' }
TextWeakDocumentTable >> newKeys: anInteger [

	^ WeakArray new: anInteger
]

{ #category : 'removing' }
TextWeakDocumentTable >> sweep [

	| now numbers |
	now := self garbageCollections.
	now = collections ifTrue: [ ^ #(  ) ].
	collections := now.
	numbers := OrderedCollection new.
	1 to: last do: [ :number | ((keys at: number) isNil and: [ self isAlive: number ]) ifTrue: [ numbers add: number ] ].
	numbers do: [ :each | self remove: each ].
	^ numbers asArray
]
