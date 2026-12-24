Class {
	#name : 'TextPostingsTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextPostingsTest >> postingsFrom: aCollection [
	"aCollection has associations from a document to its places."

	| postings |
	postings := TextPostings new term: 'font'.
	aCollection do: [ :each | each value do: [ :place | postings addPlace: place in: each key ] ].
	^ postings
]

{ #category : 'running' }
TextPostingsTest >> randomDocuments: aRandom [
	"Small and large steps, so that the numbers take one byte or several."

	| document |
	document := 0.
	^ (1 to: (aRandom nextInteger: 30)) collect: [ :index |
			  | place |
			  document := document + (aRandom nextInteger: (#( 1 100 20000 3000000 ) atRandom: aRandom)).
			  place := 0.
			  document -> ((1 to: (aRandom nextInteger: (#( 1 3 200 ) atRandom: aRandom))) collect: [ :each |
				   place := place + (aRandom nextInteger: (#( 5 300 100000 ) atRandom: aRandom)) ]) ]
]

{ #category : 'running' }
TextPostingsTest >> read: aPostings [

	| reader |
	reader := aPostings reader.
	^ Array streamContents: [ :stream | [ reader next ] whileTrue: [ stream nextPut: reader document -> reader places ] ]
]

{ #category : 'tests' }
TextPostingsTest >> testAddAfterTrim [

	| postings |
	postings := (self postingsFrom: { (1 -> #( 4 9 )) }) trim.
	postings
		addPlace: 300 in: 1;
		addPlace: 2 in: 500.
	self assert: (self read: postings) equals: {
			(1 -> #( 4 9 300 )).
			(500 -> #( 2 )) }
]

{ #category : 'tests' }
TextPostingsTest >> testDocumentsAndPlaces [

	| random |
	random := Random seed: 7.
	200 timesRepeat: [
			| documents postings |
			documents := self randomDocuments: random.
			postings := self postingsFrom: documents.
			self assert: (self read: postings) equals: documents.
			self
				assert: (Array streamContents: [ :stream | postings documentsDo: [ :document :count | stream nextPut: document -> count ] ])
				equals: (documents collect: [ :each | each key -> each value size ]).
			self assert: postings documentCount equals: documents size.
			self assert: (self read: postings trim) equals: documents.
			self assert: postings bytes size equals: postings usedSize ]
]

{ #category : 'tests' }
TextPostingsTest >> testEmpty [

	| postings |
	postings := TextPostings new term: 'font'.
	self assertEmpty: postings.
	self assert: postings documentCount equals: 0.
	self deny: postings reader next
]

{ #category : 'tests' }
TextPostingsTest >> testPlacesCanBeSkipped [

	| reader |
	reader := (self postingsFrom: {
			           (1 -> #( 4 900 )).
			           (2 -> #( 5000 )).
			           (9 -> #( 1 2 3 )) }) reader.
	reader
		next;
		next;
		next.
	self assert: reader document equals: 9.
	self assert: reader count equals: 3.
	self assert: reader places equals: #( 1 2 3 ).
	self deny: reader next.
	self deny: reader next
]

{ #category : 'tests' }
TextPostingsTest >> testRenumbered [

	| postings |
	postings := self postingsFrom: {
			            (1 -> #( 4 )).
			            (3 -> #( 7 8 )).
			            (4 -> #( 1 )) }.
	self assert: (self read: (postings renumbered: #[ 0 1 2 3 ])) equals: {
			(2 -> #( 7 8 )).
			(3 -> #( 1 )) }.
	self assertEmpty: (postings renumbered: #[ 0 1 0 0 ])
]
