Class {
	#name : 'TextIndexTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
TextIndexTest >> assert: anIndex holds: aDictionary [
	"aDictionary has the text of each object. Compare what anIndex knows with a new reading of the texts."

	| documents content alive expected found |
	documents := anIndex readSlotNamed: #documents.
	content := (anIndex readSlotNamed: #contents) first.
	alive := (1 to: documents last) select: [ :each | documents isAlive: each ].
	self assert: (alive collect: [ :each | documents at: each ] as: Set) equals: aDictionary keys asSet.
	expected := Set new.
	aDictionary keysAndValuesDo: [ :key :text |
			TextAnalyzer plain wordsIn: text do: [ :string :position |
					expected add: {
							string.
							key.
							position } ] ].
	found := Set new.
	content terms do: [ :postings |
			| reader |
			reader := postings reader.
			[ reader next ] whileTrue: [
					(documents isAlive: reader document) ifTrue: [
							reader places do: [ :place |
									found add: {
											postings term.
											(documents at: reader document).
											place } ] ] ] ].
	self assert: found equals: expected.
	self assert: content totalLength equals: expected size.
	self assert: anIndex size equals: aDictionary size
]

{ #category : 'running' }
TextIndexTest >> change: anIndex texts: aDictionary with: aRandom [
	"Add, change or remove an object."

	| key |
	key := aRandom nextInteger: 60.
	(aRandom nextInteger: 3) = 1 ifFalse: [
			aDictionary at: key put: (self randomText: aRandom).
			^ anIndex add: key ].
	(aDictionary includesKey: key) ifFalse: [ ^ self should: [ anIndex remove: key ] raise: NotFound ].
	aDictionary removeKey: key.
	anIndex remove: key
]

{ #category : 'running' }
TextIndexTest >> randomText: aRandom [

	^ String streamContents: [ :stream |
			  (aRandom nextInteger: 12) - 1 timesRepeat: [
					  stream
						  nextPutAll: (#( 'a' 'b' 'font' 'fonts' 'read' 'red' ) atRandom: aRandom);
						  space ] ]
]

{ #category : 'tests' }
TextIndexTest >> testAddAllIsTheSameAsAdd [
	"The words, their positions and the numbers of the objects are the same, also when an object comes twice, and when the index forgets dead numbers in the middle."

	| random texts objects one other version |
	random := Random seed: 23.
	texts := (1 to: 40000) collect: [ :each | self randomText: random ].
	objects := (1 to: 40000) collect: [ :each | random nextInteger: 15000 ].
	version := 0.
	one := TextIndex of: [ :object | texts at: (version := version + 1) ].
	one addAll: objects.
	version := 0.
	other := TextIndex of: [ :object | texts at: (version := version + 1) ].
	objects do: [ :each | other add: each ].
	#( #last #size #deadCount ) do: [ :each |
		self assert: ((one readSlotNamed: #documents) perform: each) equals: ((other readSlotNamed: #documents) perform: each) ].
	self assert: one asBytes equals: other asBytes
]

{ #category : 'tests' }
TextIndexTest >> testAddAllShowsWholeObjects [
	"Another process searches while the objects come. It finds both words of an object, or none."

	| index isDone counts halves |
	index := TextIndex new
		         field: #start of: [ :number | 'first' ];
		         field: #end of: [ :number | 'second' ];
		         yourself.
	counts := Set new.
	halves := 0.
	isDone := false.
	[
		[ isDone ] whileFalse: [
				counts add: (index search: 'first') size.
				halves := halves + (index search: 'first -second') size.
				(Delay forMilliseconds: 1) wait ] ] forkAt: Processor activePriority + 1.
	[ index addAll: (1 to: 60000) ] ensure: [ isDone := true ].
	self assert: index size equals: 60000.
	self assert: halves equals: 0.
	self assert: counts size > 2
]

{ #category : 'tests' }
TextIndexTest >> testAddAllUntilAnObjectThatCannotBeRead [

	| index |
	index := TextIndex of: [ :number | (1000 / (number - 700)) printString ].
	self should: [ index addAll: (1 to: 1000) ] raise: ZeroDivide.
	self assert: index size equals: 699.
	#( 1 699 ) do: [ :each | self assert: (index includes: each) ].
	self deny: (index includes: 700)
]

{ #category : 'tests' }
TextIndexTest >> testEqualObjects [

	| index |
	index := TextIndex of: #yourself.
	index addAll: {
			'one' copy.
			'one' copy }.
	self assert: index size equals: 1.
	self assert: (index includes: 'one').
	index := TextIndex identity
		         field: #text of: #yourself;
		         yourself.
	index addAll: {
			'one' copy.
			'one' copy }.
	self assert: index size equals: 2.
	self deny: (index includes: 'one' copy)
]

{ #category : 'tests' }
TextIndexTest >> testFieldsComeBeforeObjects [

	| index |
	self should: [ TextIndex new add: 'text' ] raise: TextIndexError.
	index := TextIndex of: #yourself.
	self should: [ index field: #text of: #yourself ] raise: TextIndexError.
	index add: 'text'.
	self should: [ index field: #other of: #yourself ] raise: TextIndexError.
	self should: [ index add: nil ] raise: TextIndexError.
	self should: [ index fieldNamed: #other ] raise: TextIndexError
]

{ #category : 'tests' }
TextIndexTest >> testKeys [

	| objects index found |
	objects := Dictionary newFromPairs: #( 'a' 'text of a' 'b' 'text of b' ).
	index := TextIndex keyOf: [ :text | text last asString ] objectOf: [ :key | objects at: key ifAbsent: [ nil ] ].
	index
		field: #text of: #yourself;
		addAll: objects values.
	self assert: (index includes: 'other text of a').
	objects removeKey: 'b'.
	found := OrderedCollection new.
	index do: [ :each | found add: each ].
	self assert: found asArray equals: #( 'text of a' )
]

{ #category : 'tests' }
TextIndexTest >> testObjectsWithoutText [

	| index |
	index := TextIndex new
		         field: #a of: [ :each | nil ];
		         field: #b of: [ :each | '' ];
		         yourself.
	index addAll: #( 1 2 ).
	self assert: index size equals: 2.
	self assert: index printString equals: 'a TextIndex(2 objects, a, b)'
]

{ #category : 'tests' }
TextIndexTest >> testRandomChanges [

	| random texts index |
	random := Random seed: 11.
	texts := Dictionary new.
	index := TextIndex of: [ :key | texts at: key ].
	1 to: 3000 do: [ :step |
			self change: index texts: texts with: random.
			step \\ 700 = 0 ifTrue: [ index compact ].
			step \\ 100 = 0 ifTrue: [ self assert: index holds: texts ] ].
	self assert: (index readSlotNamed: #documents) last < 1000.
	index removeAll.
	self assert: index holds: Dictionary new
]

{ #category : 'tests' }
TextIndexTest >> testSeveralProcessesAdd [

	| index done |
	index := TextIndex of: #printString.
	done := Semaphore new.
	1 to: 4 do: [ :process |
			[
				process to: 2000 by: 4 do: [ :each |
						index add: each.
						each \\ 7 = 0 ifTrue: [ Processor yield ] ].
				done signal ] forkAt: Processor userBackgroundPriority ].
	4 timesRepeat: [ self deny: (done waitTimeoutSeconds: 60) ].
	self assert: index holds: ((1 to: 2000) collect: [ :each | each -> each printString ] as: Dictionary)
]

{ #category : 'tests' }
TextIndexTest >> testWeakIndexForgetsWhileItGrows [

	| index |
	index := TextIndex weak
		         field: #text of: #printString;
		         yourself.
	5000 timesRepeat: [ index add: Object new ].
	Smalltalk garbageCollect.
	5000 timesRepeat: [ index add: Object new ].
	Smalltalk garbageCollect.
	10000 timesRepeat: [ index add: Object new ].
	self assert: (index readSlotNamed: #documents) last < 19000
]

{ #category : 'tests' }
TextIndexTest >> testWeakIndexLosesObjects [

	| index kept |
	index := TextIndex weak
		         field: #text of: #printString;
		         yourself.
	kept := Object new.
	index
		add: kept;
		add: Object new;
		add: Object new.
	3 timesRepeat: [ Smalltalk garbageCollect ].
	self assert: index size equals: 1.
	self assert: (index includes: kept).
	self assert: (index readSlotNamed: #contents) first totalLength equals: 2.
	index remove: kept.
	self assertEmpty: index
]
