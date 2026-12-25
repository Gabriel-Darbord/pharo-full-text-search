"
I use some words much more than others, and 2,000 words very little, as in real texts. So a question can have a word of nearly every text beside one that few have.

```smalltalk
(TextRandomSkewedQuestions seed: 1) text isString. ""true""
```

"
Class {
	#name : 'TextRandomSkewedQuestions',
	#superclass : 'TextRandomQuestions',
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
TextRandomSkewedQuestions >> word [

	| words |
	(random nextInteger: 5) = 1 ifTrue: [ ^ 'w' , (random nextInteger: 2000) printString ].
	words := self words.
	^ words at: (random next squared * words size) truncated + 1
]
