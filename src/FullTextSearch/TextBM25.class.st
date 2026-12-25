"
I say how good an answer is, by the formula BM25.

A word that few documents have says more than one that is everywhere. A document that has it often is better, but the tenth time counts less than the second. In a short text a word counts more than in a long one.

```smalltalk
| ranking |
ranking := TextBM25 new.
(ranking rarityOf: 1 among: 1000) > (ranking rarityOf: 500 among: 1000). ""true""
(ranking lengthFactorOf: 50 average: 100) < (ranking lengthFactorOf: 200 average: 100). ""true""
```

With several fields I am what is called BM25F: the times that a word is in each field are divided by the length factor of the text, multiplied by the weight of the field and added, before the formula looks at them. So a word that is in the title and in the text is still one word.

With one field of weight 1, the score of a word is

    ln(1 + (N - n + 0.5) / (n + 0.5)) * f / (f + k1 * (1 - b + b * length / mean length))

where N is the number of documents, n how many have the word, and f how many times this one has it. Lucene and Tantivy have the same formula.

k1: how fast more of the same word stops to count. With 0, once is as good as many times.
b: how much the length of the text counts, from 0 to 1.
"
Class {
	#name : 'TextBM25',
	#superclass : 'Object',
	#instVars : [
		'k1',
		'b'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextBM25 class >> k1: aNumber b: anotherNumber [

	^ self new setK1: aNumber b: anotherNumber
]

{ #category : 'accessing' }
TextBM25 >> b [

	^ b
]

{ #category : 'initialization' }
TextBM25 >> initialize [

	super initialize.
	self setK1: 1.2 b: 0.75
]

{ #category : 'scoring' }
TextBM25 >> isMonotone [
	"Tell whether these are always true: scoreOf:rarity: does not go down when its first argument goes up, lengthFactorOf:average: does not go down when its first argument goes up, and no answer is under 0. A search for the best hits can then leave out documents. A subclass can have another formula, so it must say this for itself."

	^ self class == TextBM25
]

{ #category : 'accessing' }
TextBM25 >> k1 [

	^ k1
]

{ #category : 'scoring' }
TextBM25 >> lengthFactorOf: aNumber average: anotherNumber [
	"Answer what the times that a word is in a text are divided by. It is 1 for a text of the mean length."

	^ 1.0 - b + (b * aNumber / anotherNumber)
]

{ #category : 'printing' }
TextBM25 >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(k1: ';
		print: k1;
		nextPutAll: ', b: ';
		print: b;
		nextPut: $)
]

{ #category : 'scoring' }
TextBM25 >> rarityOf: aNumber among: total [
	"Answer how much a word says that aNumber of the total documents have. It is always more than 0."

	^ (1 + (total - aNumber + 0.5 / (aNumber + 0.5))) ln
]

{ #category : 'scoring' }
TextBM25 >> scoreOf: aNumber rarity: anotherNumber [
	"aNumber says how many times a document has the word, with the lengths and the weights in it. It is n * r / (k1 + n), written so that the answer never goes down when aNumber goes up, also not in the last digit. A search for the best hits needs this."

	^ aNumber = 0
		  ifTrue: [ 0.0 ]
		  ifFalse: [ anotherNumber / (1.0 + (k1 / aNumber)) ]
]

{ #category : 'initialization' }
TextBM25 >> setK1: aNumber b: anotherNumber [

	(aNumber >= 0 and: [ anotherNumber between: 0 and: 1 ]) ifFalse: [
		TextIndexError signal: 'k1 must be at least 0, and b from 0 to 1' ].
	k1 := aNumber asFloat.
	b := anotherNumber asFloat
]
