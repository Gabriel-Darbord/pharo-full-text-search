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
	"Answer the sum of these bounds, in the order of the question."

	| sum |
	sum := 0.0.
	1 to: children size do: [ :index | (indexes includes: index) ifTrue: [ sum := sum + (highest at: index) ] ].
	^ sum
]

{ #category : 'private' }
TextUnionScorer >> lowScorersFor: aTextBestDocuments after: aDocument [
	"Answer the indexes of the scorers with the lowest bounds, as many as are not enough together for one of the best documents. Those that have nothing in this range play no part."

	| low |
	low := OrderedCollection new.
	aTextBestDocuments isFull ifFalse: [ ^ low ].
	[
		| lowest |
		lowest := 0.
		1 to: children size do: [ :index |
				((highest at: index) isNil or: [ low includes: index ]) ifFalse: [
					(lowest = 0 or: [ (highest at: index) < (highest at: lowest) ]) ifTrue: [ lowest := index ] ] ].
		lowest = 0 ifTrue: [ ^ low ].
		low add: lowest.
		aTextBestDocuments canTake: (self highestOf: low) at: aDocument + 1 ] whileFalse.
	low removeLast.
	^ low
]

{ #category : 'scoring' }
TextUnionScorer >> scoresIn: aRange for: aTextBestDocuments [
	"The sums are first those of the scorers that a document needs, and say only which documents are left."

	| low |
	self start: aRange.
	low := self lowScorersFor: aTextBestDocuments after: (ranges startOf: aRange).
	low ifEmpty: [ ^ self scoresIn: aRange of: nil ].
	sums atAllPut: nil.
	1 to: children size do: [ :index |
			(low includes: index) ifFalse: [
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
