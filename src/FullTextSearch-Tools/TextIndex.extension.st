Extension { #name : 'TextIndex' }

{ #category : '*FullTextSearch-Tools' }
TextIndex >> documentCountOf: aPostings [
	"The postings can have documents that are gone."

	| count alive |
	count := 0.
	alive := documents alive.
	aPostings documentsDo: [ :document :times | count := count + (alive at: document) ].
	^ count
]

{ #category : '*FullTextSearch-Tools' }
TextIndex >> inspectionSearch: aBuilder [
	"Ask me a question."

	<inspectorPresentationOrder: 0 title: 'Search'>
	^ TextSearchPresenter on: self
]

{ #category : '*FullTextSearch-Tools' }
TextIndex >> inspectionWords: aBuilder [
	"Show my words, those that are in the most objects first."

	<inspectorPresentationOrder: 1 title: 'Words'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Word' evaluated: [ :each | each first ]);
		  addColumn: (SpStringTableColumn title: 'Field' evaluated: [ :each | each second ]);
		  addColumn: (SpStringTableColumn title: 'Objects' evaluated: [ :each | each third printString ]);
		  items: self wordCounts;
		  yourself
]

{ #category : '*FullTextSearch-Tools' }
TextIndex >> wordCounts [
	"Answer an array for each word of each field: the word, the name of the field, and how many objects have the word there."

	| counts |
	counts := OrderedCollection new.
	mutex critical: [
			fields with: contents do: [ :field :content |
					content terms do: [ :each |
							counts add: {
									each term.
									field name.
									(self documentCountOf: each) } ] ] ].
	^ (counts reject: [ :each | each third = 0 ]) asArray sort: [ :one :other |
		  one third > other third or: [ one third = other third and: [ one first < other first ] ] ]
]
