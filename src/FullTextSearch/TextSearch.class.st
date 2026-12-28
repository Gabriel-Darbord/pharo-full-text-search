"
I answer one question. I read the postings of its words, and compute the scores.

An index makes one of me for each question, and nobody else reads or changes the index while I work. `TextReading` makes one that knows a single document.

fields, contents, documents, ranking: those of the index.
deadline: the millisecond at which I give up, or nil. All that depends on the question looks at it with `checkTime`.
accumulator: a `TextAccumulator` that my questions use in turn. I make it when the first one needs it.
scope: the numbers of the fields that are searched now. A question to one field changes it for a while.
ranges: the `TextRanges` of a search for the best hits. I make them when they are needed.
phraseMatches: from each phrase that a search for the best hits needed in full, to the scope and the `TextMatches`. When this search goes over to all the documents, the phrase is not searched again. It is nil when there is no such phrase.
"
Class {
	#name : 'TextSearch',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'contents',
		'documents',
		'ranking',
		'deadline',
		'accumulator',
		'scope',
		'ranges',
		'phraseMatches'
	],
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}

{ #category : 'instance creation' }
TextSearch class >> fields: aCollection contents: anArray documents: aDocumentTable ranking: aRanking [

	^ self new
		  setFields: aCollection
		  contents: anArray
		  documents: aDocumentTable
		  ranking: aRanking
]

{ #category : 'private' }
TextSearch >> accumulate: patterns in: index [
	"Add how often each document has the patterns in a field, with its length and the weight of the field."

	| content lengths average weight sums |
	content := contents at: index.
	content totalLength = 0 ifTrue: [ ^ self ].
	lengths := content lengths.
	average := self averageLengthIn: content.
	weight := (fields at: index) weight.
	sums := self accumulator.
	patterns do: [ :pattern |
			self frequenciesOf: pattern in: content do: [ :document :frequency |
				sums add: weight * frequency / (ranking lengthFactorOf: (lengths at: document) average: average) at: document ] ]
]

{ #category : 'private' }
TextSearch >> accumulator [

	^ accumulator ifNil: [ accumulator := TextAccumulator new: documents last ]
]

{ #category : 'best hits' }
TextSearch >> addReadersOf: patterns in: index to: readers [
	"The order is that of accumulate:in:."

	| content |
	content := contents at: index.
	content totalLength = 0 ifTrue: [ ^ self ].
	patterns do: [ :pattern |
			(self postingsOf: pattern slots first in: content) do: [ :choice |
					| blocks |
					self checkTime.
					blocks := content blocksOf: choice key in: documents during: self.
					readers add: ((TextWordReader on: choice key blocks: blocks factor: choice value)
							 ranking: ranking
							 weight: (fields at: index) weight
							 lengths: content lengths
							 average: (self averageLengthIn: content);
							 readAlive: documents alive;
							 yourself) ] ]
]

{ #category : 'accessing' }
TextSearch >> allDocuments [
	"Answer the numbers of all documents, in their order."

	^ (1 to: documents last) select: [ :each | documents isAlive: each ]
]

{ #category : 'accessing' }
TextSearch >> analyzers [
	"Answer the analyzer of each field that is searched now."

	^ scope collect: [ :each | (fields at: each) analyzer ] as: Array
]

{ #category : 'private' }
TextSearch >> averageLengthIn: aContent [

	^ aContent totalLength / documents size asFloat
]

{ #category : 'best hits' }
TextSearch >> canBound [
	"Tell whether the ranking lets me say the highest score of a range of documents."

	^ ranking isMonotone
]

{ #category : 'searching' }
TextSearch >> checkTime [

	(deadline isNotNil and: [ Time millisecondClockValue >= deadline ]) ifTrue: [
		TextSearchTimeout signal: 'The question took too long' ]
]

{ #category : 'accessing' }
TextSearch >> documentCount [

	^ documents size
]

{ #category : 'best hits' }
TextSearch >> documentCountOf: readers [
	"Answer how many documents that are alive have one of the words. It must be exact, as the rarity depends on it."

	| marks count |
	readers size = 1 ifTrue: [ ^ readers first documentCount ].
	marks := documents alive copy.
	count := 0.
	readers do: [ :reader |
			self checkTime.
			reader documentsDo: [ :document |
					(marks at: document) = 1 ifTrue: [
							marks at: document put: 0.
							count := count + 1 ] ] ].
	^ count
]

{ #category : 'private' }
TextSearch >> documentsOf: choices [
	"Answer the documents that have one of the choices, in their order."

	| found |
	found := TextAccumulator new: documents last.
	choices do: [ :choice |
			self checkTime.
			choice key documentsDo: [ :document :count | (documents isAlive: document) ifTrue: [ found add: 1 at: document ] ] ].
	^ found takeMatches documents
]

{ #category : 'private' }
TextSearch >> documentsToTry: wanted required: required [
	"Start with the smallest number of documents that has them all."

	wanted ifEmpty: [ ^ self allDocuments ].
	required ifEmpty: [ ^ (self union: wanted) documents ].
	^ (required detectMin: [ :each | each size ]) documents
]

{ #category : 'explaining' }
TextSearch >> explain: aPhrase for: aDocument [
	"Answer a TextExplanation, or nil when the document does not have aPhrase."

	| matches score rarity |
	matches := self matchesOf: aPhrase.
	score := (matches scoreAt: aDocument) ifNil: [ ^ nil ].
	rarity := ranking rarityOf: matches size among: documents size.
	^ TextExplanation
		  value: score
		  text: 'for ' , aPhrase asString
		  parts: { (TextExplanation value: rarity text: ('as {1} of {2} objects have it' format: {
						    matches size.
						    documents size })) } , (self explainFieldsOf: aPhrase for: aDocument)
]

{ #category : 'explaining' }
TextSearch >> explainFieldsOf: aPhrase for: aDocument [
	"Answer an explanation for each field that has aPhrase. Their sum is what the formula takes as the number of times."

	^ Array streamContents: [ :stream |
			  scope do: [ :index |
					  | field content count |
					  field := fields at: index.
					  content := contents at: index.
					  count := 0.
					  (aPhrase patternsFor: field analyzer) do: [ :pattern |
						  self
							  frequenciesOf: pattern
							  in: content
							  do: [ :document :frequency | document = aDocument ifTrue: [ count := count + frequency ] ] ].
					  count > 0 ifTrue: [
							  stream nextPut: (self
									   explainFrequency: count
									   of: aDocument
									   in: field
									   content: content) ] ] ]
]

{ #category : 'explaining' }
TextSearch >> explainFrequency: aNumber of: aDocument in: aField content: aContent [

	| length average |
	length := aContent lengths at: aDocument.
	average := aContent totalLength / documents size asFloat.
	^ TextExplanation
		  value: aField weight * aNumber / (ranking lengthFactorOf: length average: average)
		  text: ('as the field {1}, of weight {2}, has it {3} times in {4} words, where the mean is {5} words' format: {
					   aField name.
					   aField weight.
					   (aNumber printShowingDecimalPlaces: (aNumber isInteger
							     ifTrue: [ 0 ]
							     ifFalse: [ 2 ])).
					   length.
					   (average printShowingDecimalPlaces: 1) })
]

{ #category : 'private' }
TextSearch >> frequenciesOf: aPattern in: aContent do: aBlock [
	"Evaluate aBlock with a document and how many times it has the pattern. A document can come more than once: the numbers are to be added."

	| choices |
	aPattern slots size = 1 ifFalse: [
		^ self placesOf: aPattern in: aContent do: [ :document :places | aBlock value: document value: places size ] ].
	choices := self postingsOf: aPattern slots first in: aContent.
	choices do: [ :choice |
			| factor |
			self checkTime.
			factor := choice value.
			choice key documentsDo: [ :document :count |
				(documents isAlive: document) ifTrue: [ aBlock value: document value: count * factor ] ] ]
]

{ #category : 'combining' }
TextSearch >> intersection: wanted without: unwanted [
	"Answer the documents that are in all the wanted matches, and in none of the others. Matches that are optional only count for the score, when there are others."

	| required numbers sums |
	(wanted isEmpty and: [ unwanted isEmpty ]) ifTrue: [ ^ TextMatches void ].
	required := wanted reject: [ :each | each isOptional ].
	numbers := self documentsToTry: wanted required: required.
	required do: [ :each | numbers := each documentsIn: numbers ].
	unwanted do: [ :each | numbers := each documentsNotIn: numbers ].
	self checkTime.
	sums := Array new: numbers size withAll: 0.0.
	wanted do: [ :each | each addScoresTo: sums of: numbers ].
	^ (TextMatches documents: numbers scores: sums)
		  isOptional: (required isEmpty and: [ unwanted isEmpty ]);
		  yourself
]

{ #category : 'searching' }
TextSearch >> matchesOf: aPhrase [
	"Answer the documents with aPhrase in at least one of the fields."

	phraseMatches ifNotNil: [ phraseMatches at: aPhrase ifPresent: [ :each | each key = scope ifTrue: [ ^ each value ] ] ].
	^ self matchesOfPatterns: (self patternsOf: aPhrase)
]

{ #category : 'private' }
TextSearch >> matchesOfPatterns: patterns [

	| matches rarity |
	(patterns allSatisfy: [ :each | each isEmpty ]) ifTrue: [ ^ TextMatches void ].
	scope with: patterns do: [ :index :some | self accumulate: some in: index ].
	matches := self accumulator takeMatches.
	rarity := ranking rarityOf: matches size among: documents size.
	^ (TextMatches documents: matches documents scores: (matches scores collect: [ :each | ranking scoreOf: each rarity: rarity ]))
		  isOptional: (patterns anySatisfy: [ :each | each isEmpty ]);
		  yourself
]

{ #category : 'private' }
TextSearch >> patternsOf: aPhrase [
	"Answer the patterns for each field that is searched now."

	^ scope collect: [ :each | aPhrase patternsFor: (fields at: each) analyzer ] as: Array
]

{ #category : 'private' }
TextSearch >> placesOf: choices among: numbers [
	"Answer the places of the choices in each document of numbers. A document can have thousands of the choices, so their places are put together once, at the end."

	| found |
	choices size = 1 ifTrue: [ ^ self placesOfChoice: choices first among: numbers ].
	found := (1 to: numbers size) collect: [ :each | OrderedCollection new ].
	choices do: [ :choice | self readPlacesOf: choice key among: numbers do: [ :index :places | (found at: index) add: places ] ].
	^ found collect: [ :some |
			  self checkTime.
			  some size = 1
				  ifTrue: [ some first ]
				  ifFalse: [ (some flatCollect: [ :places | places ] as: Set) asArray sort ] ]
]

{ #category : 'private' }
TextSearch >> placesOf: aPattern in: aContent do: aBlock [
	"Evaluate aBlock with each document that has the pattern, and the places of its first word there. The rarest word comes first, as the others are only looked for in its documents."

	| slots numbers starts |
	slots := (aPattern slots with: aPattern offsets collect: [ :terms :offset | (self postingsOf: terms in: aContent) -> offset ])
		         asArray.
	slots := slots sort: [ :one :other | (self sizeOf: one key) <= (self sizeOf: other key) ].
	numbers := self documentsOf: slots first key.
	starts := (self placesOf: slots first key among: numbers) collect: [ :places |
		          places collect: [ :each | each - slots first value ] ].
	slots allButFirstDo: [ :slot |
			| kept |
			starts := starts
				          with: (self placesOf: slot key among: numbers)
				          collect: [ :some :places | self starts: some before: places by: slot value ].
			kept := (1 to: numbers size) select: [ :index | (starts at: index) isNotEmpty ].
			numbers := kept collect: [ :index | numbers at: index ].
			starts := kept collect: [ :index | starts at: index ] ].
	numbers with: starts do: aBlock
]

{ #category : 'private' }
TextSearch >> placesOfChoice: aChoice among: numbers [

	| found |
	found := Array new: numbers size withAll: #(  ).
	self readPlacesOf: aChoice key among: numbers do: [ :index :places | found at: index put: places ].
	^ found
]

{ #category : 'searching' }
TextSearch >> placesOfPhrase: aPhrase do: aBlock [
	"Evaluate aBlock with the number of a field, and the positions of the first and the last word, for each place that has aPhrase. It is for a search in one document."

	scope do: [ :index |
			(aPhrase patternsFor: (fields at: index) analyzer) do: [ :pattern |
					self
						placesOf: pattern
						in: (contents at: index)
						do: [ :document :starts | starts do: [ :start | aBlock value: index value: start value: start + pattern offsets last ] ] ] ]
]

{ #category : 'private' }
TextSearch >> postingsOf: terms in: aContent [
	"Answer associations from the postings that the terms take to how much they count. When two terms take the same postings, the higher number is good."

	| choices known |
	choices := OrderedCollection new.
	known := IdentityDictionary new.
	terms do: [ :term |
			term postingsIn: aContent terms for: self do: [ :postings :factor |
					| choice |
					choice := known at: postings ifAbsentPut: [ choices add: postings -> 0 ].
					choice value: (choice value max: factor) ] ].
	^ choices
]

{ #category : 'best hits' }
TextSearch >> ranges [
	"Answer the TextRanges that all the scorers of this question share."

	^ ranges ifNil: [ ranges := TextRanges to: documents last alive: documents alive ]
]

{ #category : 'best hits' }
TextSearch >> ranges: aTextRanges [
	"Take ranges of another size, before the first scorer is made."

	ranges := aTextRanges
]

{ #category : 'private' }
TextSearch >> readPlacesOf: aPostings among: numbers do: aBlock [
	"Evaluate aBlock with the index of a document in numbers, and the places of the word in it. Both are in the order of the documents."

	| reader index |
	reader := aPostings reader.
	index := 1.
	[ index <= numbers size and: [ reader nextFrom: (numbers at: index) ] ] whileTrue: [
			[ index <= numbers size and: [ (numbers at: index) < reader document ] ] whileTrue: [
					index := index + 1.
					index \\ 1000 = 0 ifTrue: [ self checkTime ] ].
			(index <= numbers size and: [ (numbers at: index) = reader document ]) ifTrue: [
					aBlock value: index value: reader places.
					index := index + 1 ] ].
	self checkTime
]

{ #category : 'accessing' }
TextSearch >> scope [
	"Answer the numbers of the fields that are searched now."

	^ scope
]

{ #category : 'best hits' }
TextSearch >> scorerOf: aPhrase [
	"Answer a TextScorer for the documents with aPhrase. How many documents have a phrase of several words is only known when it was searched, and its rarity needs this number. When a prefix or a word with mistakes takes many words, their bounds add up to more than any document has. To read them all at once is then faster."

	| patterns readers |
	patterns := self patternsOf: aPhrase.
	(patterns allSatisfy: [ :some | some allSatisfy: [ :each | each slots size = 1 ] ]) ifFalse: [
		^ self scorerOfFound: aPhrase patterns: patterns ].
	readers := OrderedCollection new.
	scope with: patterns do: [ :index :some | self addReadersOf: some in: index to: readers ].
	(readers isEmpty or: [ readers size > 16 ]) ifTrue: [ ^ self scorerOfFound: aPhrase patterns: patterns ].
	^ (self scorerOfReaders: readers)
		  isOptional: (patterns anySatisfy: [ :each | each isEmpty ]);
		  yourself
]

{ #category : 'best hits' }
TextSearch >> scorerOfAll: wanted without: unwanted [
	"This is intersection:without: with scorers. None of them is void."

	(wanted isEmpty and: [ unwanted isEmpty ]) ifTrue: [ ^ self scorerOfMatches: TextMatches void ].
	^ TextIntersectionScorer children: wanted unwanted: unwanted ranges: self ranges
]

{ #category : 'best hits' }
TextSearch >> scorerOfAny: aCollection [
	"This is union: with scorers."

	| scorers |
	scorers := aCollection reject: [ :each | each isVoid ].
	scorers ifEmpty: [ ^ self scorerOfMatches: TextMatches void ].
	scorers size = 1 ifTrue: [ ^ scorers first ].
	^ TextUnionScorer children: scorers ranges: self ranges
]

{ #category : 'best hits' }
TextSearch >> scorerOfFound: aPhrase patterns: patterns [
	"Search the phrase in full, and keep what it finds for matchesOf:."

	| matches |
	matches := self matchesOfPatterns: patterns.
	phraseMatches ifNil: [ phraseMatches := IdentityDictionary new ].
	phraseMatches at: aPhrase put: scope -> matches.
	^ self scorerOfMatches: matches
]

{ #category : 'best hits' }
TextSearch >> scorerOfMatches: aTextMatches [
	"The scores are all known. This is the way for a part of a question that gives no bound before it is searched in full."

	^ TextFoundScorer matches: aTextMatches ranges: self ranges
]

{ #category : 'best hits' }
TextSearch >> scorerOfReaders: readers [

	| size |
	size := self documentCountOf: readers.
	^ TextWordScorer
		  readers: readers asArray
		  ranking: ranking
		  rarity: (ranking rarityOf: size among: documents size)
		  size: size
		  ranges: self ranges
]

{ #category : 'best hits' }
TextSearch >> scorerWithout: aTextScorer [

	aTextScorer isVoid ifTrue: [ ^ aTextScorer ].
	^ TextComplementScorer unwanted: aTextScorer ranges: self ranges
]

{ #category : 'initialization' }
TextSearch >> setFields: aCollection contents: anArray documents: aDocumentTable ranking: aRanking [

	fields := aCollection.
	contents := anArray.
	documents := aDocumentTable.
	ranking := aRanking.
	scope := 1 to: fields size
]

{ #category : 'private' }
TextSearch >> sizeOf: choices [
	"Answer a number that is small for rare words."

	^ choices inject: 0 into: [ :sum :choice | sum + choice key usedSize ]
]

{ #category : 'private' }
TextSearch >> starts: starts before: places by: anOffset [
	"Answer the starts that have a place at anOffset after them. Both arrays are in their order."

	| index |
	index := 1.
	^ starts select: [ :start |
			  [ index <= places size and: [ (places at: index) < (start + anOffset) ] ] whileTrue: [ index := index + 1 ].
			  index <= places size and: [ (places at: index) = (start + anOffset) ] ]
]

{ #category : 'accessing' }
TextSearch >> timeLimit: aDuration [
	"nil sets no limit."

	deadline := aDuration ifNotNil: [ Time millisecondClockValue + aDuration asMilliSeconds ]
]

{ #category : 'combining' }
TextSearch >> union: aCollection [
	"Answer the documents of all the matches, each with the sum of its scores."

	| matches sums |
	matches := aCollection reject: [ :each | each isVoid ].
	matches ifEmpty: [ ^ TextMatches void ].
	matches size = 1 ifTrue: [ ^ matches first ].
	sums := self accumulator.
	matches do: [ :each |
			self checkTime.
			each documents with: each scores do: [ :document :score | sums add: score at: document ] ].
	^ sums takeMatches
		  isOptional: (matches allSatisfy: [ :each | each isOptional ]);
		  yourself
]

{ #category : 'searching' }
TextSearch >> within: aSymbol do: aBlock [
	"Search in one field while aBlock is evaluated."

	| old index |
	index := fields findFirst: [ :each | each name = aSymbol ].
	index = 0 ifTrue: [ TextIndexError signal: 'There is no field ' , aSymbol ].
	old := scope.
	scope := { index }.
	^ aBlock ensure: [ scope := old ]
]
