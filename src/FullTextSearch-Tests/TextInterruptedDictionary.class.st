"
I am a dictionary that lets something happen in the middle of a look for a key, once. A test uses me to run another process at the worst moment, which nearly never comes by chance.

```smalltalk
| dictionary |
dictionary := TextInterruptedDictionary new.
dictionary at: 1 put: 'one'.
dictionary interruptWith: [ dictionary at: 2 put: 'two' ].
dictionary at: 1. ""'one'""
dictionary size. ""2""
```

interruption: the block to evaluate at the next look for a key, or nil.

"
Class {
	#name : 'TextInterruptedDictionary',
	#superclass : 'Dictionary',
	#instVars : [
		'interruption'
	],
	#category : 'FullTextSearch-Tests-Helpers',
	#package : 'FullTextSearch-Tests',
	#tag : 'Helpers'
}

{ #category : 'configuring' }
TextInterruptedDictionary >> interruptWith: aBlock [

	interruption := aBlock
]

{ #category : 'private' }
TextInterruptedDictionary >> scanFor: anObject [

	interruption ifNotNil: [ :block |
			interruption := nil.
			block value ].
	^ super scanFor: anObject
]
