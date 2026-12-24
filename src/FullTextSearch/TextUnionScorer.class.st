"
I find the documents that at least one of my scorers finds.

Many documents have only a common word, whose score is low. When the bounds of some scorers are together too low for one of the best hits, a document needs one of the others. So I read the others first, and look for the low ones only in the documents that are left. This is what the algorithm MaxScore does, here for each range.
"
Class {
	#name : 'TextUnionScorer',
	#superclass : 'TextSumScorer',
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextUnionScorer class >> children: aCollection ranges: aTextRanges [

	^ self new setChildren: aCollection ranges: aTextRanges
]

{ #category : 'private' }
TextUnionScorer >> add: scores to: anArray [

	1 to: anArray size do: [ :index |
			(scores at: index) ifNotNil: [ :score |
				anArray at: index put: ((anArray at: index) ifNil: [ score ] ifNotNil: [ :sum | sum + score ]) ] ]
]

{ #category : 'private' }
TextUnionScorer >> computeBounds [

	| all |
	all := Array new: ranges count.
	children do: [ :each | self add: each bounds to: all ].
	^ all
]

{ #category : 'private' }
TextUnionScorer >> highestOf: indexes [
	"Answer the sum of these bounds, in the order of the question. indexes are in this order too."

	| sum |
	sum := 0.0.
	indexes do: [ :index | sum := sum + (highest at: index) ].
	^ sum
]

{ #category : 'private' }
TextUnionScorer >> lowScorersFor: aTextBestDocuments after: aDocument [
	"Answer the indexes of the scorers with the lowest bounds, as many as are not enough together for one of the best documents. Those that have nothing in this range play no part.

	One scorer more never makes the sum of the bounds lower, so I can look for the number of scorers by halves. A question can have hundreds of words, and I am asked for each range."

	| lowestFirst enough tooMany |
	aTextBestDocuments isFull ifFalse: [ ^ #(  ) ].
	lowestFirst := (1 to: children size) select: [ :index | (highest at: index) isNotNil ].
	lowestFirst sort: [ :one :other |
			| lower |
			lower := (highest at: one) - (highest at: other).
			lower < 0 or: [ lower = 0 and: [ one <= other ] ] ].
	enough := 0.
	tooMany := lowestFirst size + 1.
	[ tooMany - enough > 1 ] whileTrue: [
			| middle |
			middle := enough + tooMany // 2.
			(aTextBestDocuments canTake: (self highestOf: (lowestFirst first: middle) sort) at: aDocument + 1)
				ifTrue: [ tooMany := middle ]
				ifFalse: [ enough := middle ] ].
	^ (lowestFirst first: enough) sort
]

{ #category : 'scoring' }
TextUnionScorer >> scoresIn: aRange for: aTextBestDocuments [
	"The sums are first those of the scorers that a document needs, and say only which documents are left."

	| low isLow |
	self start: aRange.
	low := self lowScorersFor: aTextBestDocuments after: (ranges startOf: aRange).
	low ifEmpty: [ ^ self scoresIn: aRange of: nil ].
	isLow := Array new: children size withAll: false.
	low do: [ :index | isLow at: index put: true ].
	sums atAllPut: nil.
	1 to: children size do: [ :index |
			(isLow at: index) ifFalse: [
					self read: aRange from: index of: nil.
					(found at: index) ifNotNil: [ :scores | self add: scores to: sums ] ] ].
	self dropFrom: sums in: aRange for: aTextBestDocuments.
	low do: [ :index | self read: aRange from: index of: sums ].
	1 to: sums size do: [ :place | (sums at: place) ifNotNil: [ sums at: place put: (self sumAt: place) ] ].
	^ sums
]

{ #category : 'scoring' }
TextUnionScorer >> scoresIn: aRange of: candidates [

	self start: aRange.
	sums atAllPut: nil.
	1 to: children size do: [ :index |
			self read: aRange from: index of: candidates.
			(found at: index) ifNotNil: [ :scores | self add: scores to: sums ] ].
	^ sums
]

{ #category : 'initialization' }
TextUnionScorer >> setChildren: aCollection ranges: aTextRanges [

	super setChildren: aCollection ranges: aTextRanges.
	isOptional := children allSatisfy: [ :each | each isOptional ]
]

{ #category : 'accessing' }
TextUnionScorer >> size [

	^ children inject: 0 into: [ :sum :each | sum + each size ]
]
