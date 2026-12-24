"
I am a step made of a block. The block takes a word and answers the word to index, or nil to leave it out.

```smalltalk
| step |
step := TextBlockStep named: 'ize' converting: [ :word | word copyReplaceAll: 'ise' with: 'ize' ].
step convert: 'organise'. ""'organize'""
```

A block cannot tell what it does, so the name says it. An index that was saved with one name is refused by an analyzer with another: change the name when the block changes.
"
Class {
	#name : 'TextBlockStep',
	#superclass : 'TextStep',
	#instVars : [
		'name',
		'block'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'instance creation' }
TextBlockStep class >> named: aString converting: aBlock [

	^ self new setName: aString block: aBlock
]

{ #category : 'converting' }
TextBlockStep >> convert: aString [

	^ block value: aString
]

{ #category : 'initialization' }
TextBlockStep >> setName: aString block: aBlock [

	name := aString.
	block := aBlock
]

{ #category : 'accessing' }
TextBlockStep >> signature [

	^ String streamContents: [ :stream | stream << super signature << '(' << name << ')' ]
]
