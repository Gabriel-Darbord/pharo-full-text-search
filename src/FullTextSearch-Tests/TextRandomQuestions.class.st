"
I make random texts and random questions about them. The words are few and alike, so that the questions find something, and the letters that are wrong matter. The same seed gives the same questions.

```smalltalk
(TextRandomQuestions seed: 1) text isString. ""true""
```
"
Class {
	#name : 'TextRandomQuestions',
	#superclass : 'Object',
	#instVars : [
		'random'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextRandomQuestions class >> seed: anInteger [

	^ self new setRandom: (Random seed: anInteger)
]

{ #category : 'accessing' }
TextRandomQuestions >> addFieldsTo: anIndex from: aBlock [
	"aBlock answers the texts of an object. Each field makes other words of a text."

	^ anIndex
		  field: #plain of: [ :object | (aBlock value: object) first ];
		  field: #code
		  of: [ :object | (aBlock value: object) second ]
		  weight: 2
		  analyzer: TextAnalyzer code;
		  field: #english
		  of: [ :object | (aBlock value: object) third ]
		  weight: 0.5
		  language: 'english';
		  yourself
]

{ #category : 'comparing' }
TextRandomQuestions >> hitsIn: anAnswer [

	^ anAnswer inject: IdentityDictionary new into: [ :hits :each |
			  hits at: each object put: each score.
			  hits ]
]

{ #category : 'accessing' }
TextRandomQuestions >> index [
	"Answer an empty index for my objects."

	^ self addFieldsTo: TextIndex identity from: [ :object | object ]
]

{ #category : 'comparing' }
TextRandomQuestions >> is: anAnswer equalTo: aDictionary [
	"Tell whether the hits are the same, the scores too, and the best come first."

	| hits |
	hits := self hitsIn: anAnswer.
	^ hits size = anAnswer size and: [
			  hits size = aDictionary size and: [
					  (hits associations allSatisfy: [ :each | ((aDictionary at: each key ifAbsent: [ -1 ]) - each value) abs < 1e-10 ]) and: [
						  (anAnswer collect: [ :each | each score negated ]) isSorted ] ] ]
]

{ #category : 'comparing' }
TextRandomQuestions >> mistakesIn: aNumber [
	"Make objects, and ask them aNumber of questions. Answer the questions that an index does not answer as TextSimpleSearch does, as a message and as a text, or whose scores explain says otherwise."

	| objects index simple |
	objects := (1 to: 25) collect: [ :each | self object ].
	index := self index
		         addAll: objects;
		         yourself.
	simple := TextSimpleSearch fields: index fields objects: objects.
	^ ((1 to: aNumber) collect: [ :each | self query ]) reject: [ :query |
			  | answer |
			  answer := index search: query.
			  (self is: answer equalTo: (simple hitsOf: query)) and: [
					  (self is: (index search: query asString) equalTo: (self hitsIn: answer)) and: [
						  answer allSatisfy: [ :hit | (hit explain value - hit score) abs < 1e-12 ] ] ] ]
]

{ #category : 'accessing' }
TextRandomQuestions >> object [
	"Answer an array with a text for each of three fields."

	^ {
		  self text.
		  self text.
		  self text }
]

{ #category : 'private' }
TextRandomQuestions >> queriesOfDepth: anInteger [

	^ (1 to: 1 + (random nextInteger: 2)) collect: [ :each | self queryOfDepth: anInteger ]
]

{ #category : 'accessing' }
TextRandomQuestions >> query [
	"Answer a question of up to 3 levels."

	^ self queryOfDepth: 3
]

{ #category : 'private' }
TextRandomQuestions >> queryOfDepth: anInteger [

	| kind |
	kind := random nextInteger: (anInteger = 0
			         ifTrue: [ 5 ]
			         ifFalse: [ 10 ]).
	kind <= 5 ifTrue: [ ^ self simpleQuery: kind ].
	kind = 6 ifTrue: [ ^ (self queryOfDepth: anInteger - 1) not ].
	kind = 7 ifTrue: [ ^ (self queryOfDepth: anInteger - 1) inField: (#( #plain #code #english ) atRandom: random) ].
	kind = 8 ifTrue: [ ^ TextQuery all: (self queriesOfDepth: anInteger - 1) ].
	^ TextQuery any: (self queriesOfDepth: anInteger - 1)
]

{ #category : 'accessing' }
TextRandomQuestions >> random [

	^ random
]

{ #category : 'initialization' }
TextRandomQuestions >> setRandom: aRandom [

	random := aRandom
]

{ #category : 'private' }
TextRandomQuestions >> simpleQuery: anInteger [

	| phrase |
	phrase := ' ' join: ((1 to: 1 + (random nextInteger: 2)) collect: [ :each | self word ]).
	anInteger = 1 ifTrue: [ ^ TextQuery word: self word ].
	anInteger = 2 ifTrue: [ ^ TextQuery phrase: phrase ].
	anInteger = 3 ifTrue: [ ^ TextQuery prefix: (self startOf: self word) ].
	anInteger = 4 ifTrue: [ ^ TextQuery prefix: (self startOf: phrase) ].
	^ TextQuery fuzzy: self word distance: (#( nil 1 2 ) atRandom: random)
]

{ #category : 'private' }
TextRandomQuestions >> startOf: aString [

	^ aString first: (random nextInteger: aString size)
]

{ #category : 'accessing' }
TextRandomQuestions >> text [
	"Answer from 0 to 12 words."

	^ ' ' join: ((1 to: (random nextInteger: 13) - 1) collect: [ :each | self word ])
]

{ #category : 'accessing' }
TextRandomQuestions >> word [

	^ self words atRandom: random
]

{ #category : 'accessing' }
TextRandomQuestions >> words [

	^ #( 'a' 'the' 'of' 'and' 'read' 'reads' 'reader' 'red' 'font' 'fonts' 'fnot' 'fount' 'readStream' 'streamReader' 'run' 'running'
	     'runs' 'été' 'ete' 'Σίσυφος' '3' '300' 'well-known' 'known' 'don''t' )
]
