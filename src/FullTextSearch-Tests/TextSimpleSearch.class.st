"
I answer the same questions as a `TextIndex`, in a slow and simple way: I look at every word of every text, for each word of the question. The tests and the checks compare the two.

```smalltalk
| simple |
simple := TextSimpleSearch fields: (TextIndex of: [ :text | text ]) fields objects: #( 'old fonts' 'new fonts' ).
(simple hitsOf: (TextQuery parse: 'fonts -old')) keys. ""#('new fonts')""
```

I share the analyzers and the questions with the index, and nothing else: no postings, no places from an index, no tables of words.

A result inside of me is an array: a dictionary from the number of an object to its score, whether the question is void, and whether it is optional.

texts: for each object, a dictionary for each field, from a position to the words there.
"
Class {
	#name : 'TextSimpleSearch',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'objects',
		'texts'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextSimpleSearch class >> fields: aCollection objects: anotherCollection [

	^ self new setFields: aCollection objects: anotherCollection
]

{ #category : 'private' }
TextSimpleSearch >> closenessOf: aString to: anotherString limit: anInteger [

	| limit distance |
	limit := anInteger ifNil: [
			         anotherString size < 3
				         ifTrue: [ 0 ]
				         ifFalse: [
						         anotherString size < 6
							         ifTrue: [ 1 ]
							         ifFalse: [ 2 ] ] ].
	distance := self distanceFrom: aString asArray to: anotherString asArray limit: limit.
	^ distance > limit
		  ifTrue: [ 0 ]
		  ifFalse: [ 1.0 / (1 + distance) ]
]

{ #category : 'private' }
TextSimpleSearch >> count: aPattern in: positions [
	"aPattern has a position and a block for each word. The block answers how much a word counts, or 0. A phrase counts 1 at each place where every word is good; the positions of one word are all looked at for each of its forms."

	| first |
	aPattern size = 1 ifTrue: [
			^ positions
				  inject: 0
				  into: [ :sum :words | sum + (words inject: 0 into: [ :part :word | part + (aPattern first value value: word) ]) ] ].
	first := aPattern first key.
	^ positions keys count: [ :start |
			  aPattern allSatisfy: [ :each |
				  (positions at: start + each key - first ifAbsent: [ #(  ) ]) anySatisfy: [ :word | (each value value: word) > 0 ] ] ]
]

{ #category : 'private' }
TextSimpleSearch >> distanceFrom: some to: others limit: anInteger [
	"Try each change of the first character that is different, and give up after anInteger changes."

	| best |
	anInteger < 0 ifTrue: [ ^ 1 ].
	some isEmpty ifTrue: [ ^ others size ].
	others isEmpty ifTrue: [ ^ some size ].
	some first = others first ifTrue: [ ^ self distanceFrom: some allButFirst to: others allButFirst limit: anInteger ].
	best := (self distanceFrom: some allButFirst to: others allButFirst limit: anInteger - 1) min:
		        ((self distanceFrom: some allButFirst to: others limit: anInteger - 1) min:
			         (self distanceFrom: some to: others allButFirst limit: anInteger - 1)).
	(some size > 1 and: [ others size > 1 and: [ some first = others second and: [ some second = others first ] ] ]) ifTrue: [
		best := best min: (self distanceFrom: (some allButFirst: 2) to: (others allButFirst: 2) limit: anInteger - 1) ].
	^ best + 1
]

{ #category : 'private' }
TextSimpleSearch >> evaluate: aQuery in: scope [
	"The class of the question says what to do, so that nothing of its own search is used."

	aQuery class = TextOrQuery ifTrue: [ ^ self evaluateAny: aQuery children in: scope ].
	aQuery class = TextAndQuery ifTrue: [ ^ self evaluateAll: aQuery children in: scope ].
	aQuery class = TextNotQuery ifTrue: [ ^ self evaluateNot: aQuery query in: scope ].
	aQuery class = TextFieldQuery ifTrue: [
		^ self evaluate: aQuery query in: { (fields findFirst: [ :each | each name = aQuery field ]) } ].
	^ self evaluatePhrase: aQuery in: scope
]

{ #category : 'private' }
TextSimpleSearch >> evaluateAll: queries in: scope [
	"Look at each object: is it in all the results that are not optional? When all but those of NOT are optional, one of them is enough."

	| results wanted required found |
	results := (queries collect: [ :each | (self evaluate: each in: scope) copyWith: each class = TextNotQuery ]) reject: [ :each |
		           each second ].
	wanted := results reject: [ :each | each fourth ].
	required := results reject: [ :each | each third ].
	found := Dictionary new.
	1 to: objects size do: [ :number |
			((required allSatisfy: [ :each | each first includesKey: number ]) and: [
				 (wanted anySatisfy: [ :each | each third not or: [ each first includesKey: number ] ]) or: [ wanted isEmpty ] ]) ifTrue: [
				found at: number put: (results inject: 0 into: [ :sum :each | sum + (each first at: number ifAbsent: [ 0 ]) ]) ] ].
	^ {
		  found.
		  results isEmpty.
		  (results isNotEmpty and: [ required isEmpty ]) }
]

{ #category : 'private' }
TextSimpleSearch >> evaluateAny: queries in: scope [

	| results sums |
	results := (queries collect: [ :each | self evaluate: each in: scope ]) reject: [ :each | each second ].
	sums := Dictionary new.
	results do: [ :each |
		each first keysAndValuesDo: [ :number :score | sums at: number put: (sums at: number ifAbsent: [ 0 ]) + score ] ].
	^ {
		  sums.
		  results isEmpty.
		  (results isNotEmpty and: [ results allSatisfy: [ :each | each third ] ]) }
]

{ #category : 'private' }
TextSimpleSearch >> evaluateNot: aQuery in: scope [

	| result found |
	result := self evaluate: aQuery in: scope.
	result second ifTrue: [ ^ result ].
	found := Dictionary new.
	1 to: objects size do: [ :number | (result first includesKey: number) ifFalse: [ found at: number put: 0 ] ].
	^ {
		  found.
		  false.
		  false }
]

{ #category : 'private' }
TextSimpleSearch >> evaluatePhrase: aQuery in: scope [
	"Count the places in each text, then compute the formula as it is in the comment of TextBM25."

	| patterns sums rarity found |
	patterns := scope collect: [ :index | self patternsOf: aQuery for: (fields at: index) analyzer ] as: Array.
	(patterns allSatisfy: [ :each | each isEmpty ]) ifTrue: [
			^ {
				  Dictionary new.
				  true.
				  false } ].
	sums := Dictionary new.
	1 to: objects size do: [ :number |
			scope with: patterns do: [ :index :some |
					| count |
					count := some inject: 0 into: [ :sum :each | sum + (self count: each in: ((texts at: number) at: index)) ].
					count > 0 ifTrue: [
							sums at: number put: (sums at: number ifAbsent: [ 0 ])
								+ ((fields at: index) weight * count / (0.25 + (0.75 * (self lengthOf: number in: index) / (self meanLengthIn: index)))) ] ] ].
	rarity := (1 + (objects size - sums size + 0.5 / (sums size + 0.5))) ln.
	found := sums collect: [ :sum | rarity * sum / (sum + 1.2) ].
	^ {
		  found.
		  false.
		  (patterns anySatisfy: [ :each | each isEmpty ]) }
]

{ #category : 'private' }
TextSimpleSearch >> exact: associations [

	^ associations
		  collect: [ :each |
				  each key -> [ :word |
					  word = each value
						  ifTrue: [ 1 ]
						  ifFalse: [ 0 ] ] ]
		  as: Array
]

{ #category : 'private' }
TextSimpleSearch >> fuzzyPatternsOf: raws distance: anInteger for: anAnalyzer [

	^ self nonEmpty: { (raws
			   flatCollect: [ :raw |
					   | parts isAlike |
					   parts := anAnalyzer partsIn: raw first.
					   isAlike := (raw third collect: [ :each | each key - raw second ] as: Array) = (0 to: parts size - 1) asArray.
					   raw third withIndexCollect: [ :each :index |
							   each key -> [ :word |
								   (self closenessOf: word to: each value limit: anInteger) max: (isAlike
										    ifTrue: [ self closenessOf: word to: (parts at: index) limit: anInteger ]
										    ifFalse: [ 0 ]) ] ] ]
			   as: Array) }
]

{ #category : 'searching' }
TextSimpleSearch >> hitsOf: aQuery [
	"Answer a dictionary from each object that is found to its score."

	| hits |
	hits := IdentityDictionary new.
	(self evaluate: aQuery in: (1 to: fields size)) first keysAndValuesDo: [ :number :score |
		hits at: (objects at: number) put: score ].
	^ hits
]

{ #category : 'private' }
TextSimpleSearch >> lengthOf: number in: index [

	^ ((texts at: number) at: index) inject: 0 into: [ :sum :each | sum + each size ]
]

{ #category : 'private' }
TextSimpleSearch >> meanLengthIn: index [

	^ ((1 to: objects size) inject: 0 into: [ :sum :each | sum + (self lengthOf: each in: index) ]) / objects size
]

{ #category : 'private' }
TextSimpleSearch >> nonEmpty: patterns [

	^ patterns reject: [ :each | each isEmpty ]
]

{ #category : 'private' }
TextSimpleSearch >> patternsOf: aQuery for: anAnalyzer [

	| raws |
	raws := OrderedCollection new.
	anAnalyzer rawWordsIn: aQuery string do: [ :start :raw :position :words |
			raws add: {
					raw.
					position.
					(words collect: [ :each | position + each position -> each string ]) } ].
	aQuery class = TextPrefixQuery ifTrue: [ ^ self prefixPatternsOf: raws for: anAnalyzer ].
	aQuery class = TextFuzzyQuery ifTrue: [ ^ self fuzzyPatternsOf: raws distance: aQuery distance for: anAnalyzer ].
	^ self nonEmpty: { (self exact: (raws flatCollect: [ :each | each third ])) }
]

{ #category : 'private' }
TextSimpleSearch >> positionsIn: aString for: aField [

	| positions |
	positions := Dictionary new.
	(aField analyzer wordsIn: aString) do: [ :each |
		(positions at: each position ifAbsentPut: [ OrderedCollection new ]) add: each string ].
	^ positions
]

{ #category : 'private' }
TextSimpleSearch >> prefixPatternsOf: raws for: anAnalyzer [
	"The last word is good when it is the word of the question, or starts with its last part."

	| head last parts ending cut whole |
	raws ifEmpty: [ ^ #(  ) ].
	head := self exact: (raws allButLast flatCollect: [ :each | each third ]).
	last := raws last.
	whole := self exact: last third.
	parts := (anAnalyzer partsIn: last first) asArray withIndexCollect: [ :part :index | last second + index - 1 -> part ].
	parts ifEmpty: [ ^ self nonEmpty: { (head , whole) } ].
	ending := parts last value.
	cut := (self exact: parts allButLast) copyWith: parts last key -> [ :word |
			       (word beginsWith: ending)
				       ifTrue: [ 1 ]
				       ifFalse: [ 0 ] ].
	whole ifEmpty: [ ^ { (head , cut) } ].
	(cut collect: [ :each | each key ]) = (whole collect: [ :each | each key ]) ifFalse: [
			^ {
				  (head , cut).
				  (head , whole) } ].
	^ { (head
	   , (cut with: whole collect: [ :one :other | one key -> [ :word | (one value value: word) max: (other value value: word) ] ])) }
]

{ #category : 'initialization' }
TextSimpleSearch >> setFields: aCollection objects: anotherCollection [

	fields := aCollection asArray.
	objects := anotherCollection asArray.
	texts := objects collect: [ :object | fields collect: [ :field | self positionsIn: (field textOf: object) for: field ] ]
]
