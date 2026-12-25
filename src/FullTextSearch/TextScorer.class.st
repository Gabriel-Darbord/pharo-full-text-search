"
I compute the scores for one part of a question, one range of documents at a time. A `TextQuery` makes me with `scorerIn:`, and a `TextBestSearch` asks me.

- `bounds` has for each range a score that no document there goes over, or nil when the range has nothing for me.
- `scoresIn:of:` answers the scores of the documents of one range. It is an array with a place for each document, and nil for those that I do not find.

A bound has to be right to the last bit, also after rounding. So it is made by the same operations as a score and in the same order, from numbers that are at least as large. Each of these operations is monotone: a larger number never gives a smaller result, and rounding does not change that. The sum of the bounds is then never under the sum of the scores.

ranges: a `TextRanges`.
isVoid, isOptional: the same as for `TextMatches`.
"
Class {
	#name : 'TextScorer',
	#superclass : 'Object',
	#instVars : [
		'ranges',
		'bounds',
		'isVoid',
		'isOptional'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'accessing' }
TextScorer >> allScoreCount [
	"Answer how many scores a search in all the documents computes."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TextScorer >> bounds [
	"Answer an array with a number for each range. No document of the range has a higher score. It is nil when I find nothing there."

	^ bounds ifNil: [ bounds := self computeBounds ]
]

{ #category : 'private' }
TextScorer >> computeBounds [

	^ self subclassResponsibility
]

{ #category : 'initialization' }
TextScorer >> initialize [

	super initialize.
	isVoid := isOptional := false
]

{ #category : 'testing' }
TextScorer >> isExhaustive [
	"Tell whether all the scores were computed before I was made."

	^ self subclassResponsibility
]

{ #category : 'testing' }
TextScorer >> isOptional [

	^ isOptional
]

{ #category : 'accessing' }
TextScorer >> isOptional: aBoolean [

	isOptional := aBoolean
]

{ #category : 'testing' }
TextScorer >> isVoid [

	^ isVoid
]

{ #category : 'enumerating' }
TextScorer >> readersDo: aBlock [
	"Evaluate aBlock with each TextWordReader that I use."

	self subclassResponsibility
]

{ #category : 'accessing' }
TextScorer >> scoreCount [
	"Answer how many scores were computed until now. A document has one for each word of the question."

	^ self subclassResponsibility
]

{ #category : 'scoring' }
TextScorer >> scoresIn: aRange for: aTextBestDocuments [
	"I am the whole question. Answer the scores of a range. A document that cannot be one of the best can be left out."

	^ self scoresIn: aRange of: nil
]

{ #category : 'scoring' }
TextScorer >> scoresIn: aRange of: candidates [
	"Answer an array with the score of each document of a range, and nil for those that I do not find. When candidates is not nil, it is such an array too, and I look only at the documents that are not nil in it. My answer is good until the next range."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
TextScorer >> size [
	"Answer how many documents I find, or a higher number."

	^ self subclassResponsibility
]
