"
I find the documents that all my scorers find, and none of the unwanted ones. The scorers that are optional only count for the score. When all are optional, one of them is enough. Without any scorer, all the documents are found, with the score 0.

required: the indexes of the scorers that are not optional, the one with the fewest documents first.
optional: the indexes of the others.
unwanted: the scorers whose documents I leave out.
"
Class {
	#name : 'TextIntersectionScorer',
	#superclass : 'TextSumScorer',
	#instVars : [
		'required',
		'optional',
		'unwanted'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextIntersectionScorer class >> children: aCollection unwanted: anotherCollection ranges: aTextRanges [

	^ self new
		  setChildren: aCollection ranges: aTextRanges;
		  setUnwanted: anotherCollection
]

{ #category : 'accessing' }
TextIntersectionScorer >> allScoreCount [

	^ unwanted inject: super allScoreCount into: [ :sum :each | sum + each allScoreCount ]
]

{ #category : 'private' }
TextIntersectionScorer >> canFind [
	"Tell whether the bounds of this range leave a document."

	required ifNotEmpty: [ ^ required allSatisfy: [ :index | (highest at: index) isNotNil ] ].
	^ children isEmpty or: [ highest anySatisfy: [ :each | each isNotNil ] ]
]

{ #category : 'private' }
TextIntersectionScorer >> computeBounds [

	^ (1 to: ranges count) collect: [ :range |
			  self start: range.
			  self canFind ifTrue: [ self sumAt: 0 ] ]
]

{ #category : 'testing' }
TextIntersectionScorer >> isExhaustive [

	^ super isExhaustive and: [ unwanted allSatisfy: [ :each | each isExhaustive ] ]
]

{ #category : 'private' }
TextIntersectionScorer >> putRequiredOf: aRange of: candidates for: aTextBestDocuments [

	| left |
	children ifEmpty: [ ^ ranges putAliveOf: aRange in: sums of: candidates ].
	required ifEmpty: [
			sums atAllPut: nil.
			^ optional do: [ :index |
					  self read: aRange from: index of: candidates.
					  (found at: index) ifNotNil: [ :scores |
						  1 to: sums size do: [ :place | (scores at: place) ifNotNil: [ :score | sums at: place put: score ] ] ] ] ].
	left := candidates.
	required do: [ :index |
			self read: aRange from: index of: left.
			left := found at: index.
			aTextBestDocuments ifNotNil: [ self dropFrom: left in: aRange for: aTextBestDocuments ] ].
	sums
		replaceFrom: 1
		to: sums size
		with: left
		startingAt: 1
]

{ #category : 'enumerating' }
TextIntersectionScorer >> readersDo: aBlock [

	super readersDo: aBlock.
	unwanted do: [ :each | each readersDo: aBlock ]
]

{ #category : 'private' }
TextIntersectionScorer >> removeAll: scores [

	1 to: sums size do: [ :place | (scores at: place) ifNotNil: [ sums at: place put: nil ] ]
]

{ #category : 'accessing' }
TextIntersectionScorer >> scoreCount [

	^ unwanted inject: super scoreCount into: [ :sum :each | sum + each scoreCount ]
]

{ #category : 'scoring' }
TextIntersectionScorer >> scoresIn: aRange for: aTextBestDocuments [

	^ self scoresIn: aRange of: nil for: (aTextBestDocuments isFull ifTrue: [ aTextBestDocuments ])
]

{ #category : 'scoring' }
TextIntersectionScorer >> scoresIn: aRange of: candidates [

	^ self scoresIn: aRange of: candidates for: nil
]

{ #category : 'private' }
TextIntersectionScorer >> scoresIn: aRange of: candidates for: aTextBestDocuments [
	"Without aTextBestDocuments, all the documents of candidates count. The sums are first only the documents that are left."

	self start: aRange.
	self putRequiredOf: aRange of: candidates for: aTextBestDocuments.
	unwanted do: [ :each | (each bounds at: aRange) ifNotNil: [ self removeAll: (each scoresIn: aRange of: sums) ] ].
	required ifNotEmpty: [ optional do: [ :index | self read: aRange from: index of: sums ] ].
	1 to: sums size do: [ :place | (sums at: place) ifNotNil: [ sums at: place put: (self sumAt: place) ] ].
	^ sums
]

{ #category : 'initialization' }
TextIntersectionScorer >> setUnwanted: aCollection [

	unwanted := aCollection asArray.
	optional := (1 to: children size) select: [ :each | (children at: each) isOptional ].
	required := ((1 to: children size) reject: [ :each | (children at: each) isOptional ]) asArray sort: [ :one :other |
		            (children at: one) size <= (children at: other) size ].
	isOptional := required isEmpty and: [ unwanted isEmpty ]
]

{ #category : 'accessing' }
TextIntersectionScorer >> size [

	required ifNotEmpty: [ ^ (children at: required first) size ].
	children ifEmpty: [ ^ ranges last ].
	^ children inject: 0 into: [ :sum :each | sum + each size ]
]
