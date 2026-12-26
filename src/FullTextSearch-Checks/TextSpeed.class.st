"
I measure how long an index takes to read many texts and to answer questions, and how much memory it needs. I write the texts and the questions to `checks/results`, and `checks/speed.py` does the same with Tantivy.

```smalltalk
TextSpeed imageMethods report.
TextSpeed randomTexts report.
TextSpeed evenTexts report.
TextSpeed codeSearch reportWords.
TextSpeed randomTexts reportDisk
```

`report` shows for each group of questions the median and the time under which 95 of 100 questions are. `reportStages` shows where the time of a question goes. `reportLeftOut` shows how many scores and blocks a search for the best hits leaves out. `reportWords` compares `search:limit:` and `bestHits:for:` for questions of 1 to 20 common words, with 10 and with 200 hits. `reportDisk` measures an index on disk beside the one in memory. The numbers depend on the machine, so no check reads them.

questions: associations from the name of a group to its questions. To the groups that I am given, I add `common`, with the most common words of the index.
index: the index of the texts. Their numbers are its keys.
"
Class {
	#name : 'TextSpeed',
	#superclass : 'Object',
	#instVars : [
		'name',
		'texts',
		'questions',
		'analyzer',
		'index'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextSpeed class >> codeSearch [
	"The index of the window for the code, with all its fields. It is for reportWords, as it has no texts of its own."

	^ (self
		   named: 'code'
		   texts: #(  )
		   questions: #(  )
		   analyzer: TextAnalyzer code)
		  index: (CodeSearch new
				   readAll;
				   stop;
				   index);
		  yourself
]

{ #category : 'instance creation' }
TextSpeed class >> evenTexts [
	"100,000 texts in which nothing can be left out: all are as long as the others, each has one of eight words three times, and a question asks for four of these. Each part of the index then looks as if a text with all four words could be there."

	| words random |
	words := #( 'alder' 'ash' 'beech' 'birch' 'elm' 'fir' 'oak' 'pine' ).
	random := Random seed: 1.
	^ self
		  named: 'even'
		  texts: ((1 to: 100000) collect: [ :each |
					   | word |
					   word := words atRandom: random.
					   ' ' join: ((1 to: 20) collect: [ :place |
								    place \\ 7 = 1
									    ifTrue: [ word ]
									    ifFalse: [ 'leaf' ] ]) ])
		  questions: { ('four words' -> ((1 to: 300) collect: [ :each | ' ' join: ((words copy shuffleBy: random) first: 4) ])) }
		  analyzer: TextAnalyzer plain
]

{ #category : 'instance creation' }
TextSpeed class >> imageMethods [
	"The source of every method in the image. A question has two words of a method. They have letters only, so that no program reads a sign as an operator."

	| sources random |
	sources := OrderedCollection new.
	ProtoObject withAllSubclassesDo: [ :class | class methodsDo: [ :each | sources add: each sourceCode ] ].
	sources := sources asArray.
	random := Random seed: 1.
	^ self
		  named: 'methods'
		  texts: sources
		  questions: { ('two words' -> ((1 to: 1000) collect: [ :each |
					    | strings |
					    strings := (TextAnalyzer plain stringsIn: (sources atRandom: random)) select: [ :word |
						               word allSatisfy: [ :letter | letter between: $a and: $z ] ].
					    strings := strings copyWith: 'self'.
					    ' ' join: {
							    (strings atRandom: random).
							    (strings atRandom: random) } ])) }
		  analyzer: TextAnalyzer code
]

{ #category : 'instance creation' }
TextSpeed class >> named: aString texts: aCollection questions: anotherCollection analyzer: anAnalyzer [

	^ self new
		  setName: aString
		  texts: aCollection
		  questions: anotherCollection
		  analyzer: anAnalyzer
]

{ #category : 'instance creation' }
TextSpeed class >> randomTexts [
	"100,000 texts of 0 to 200 words. A few words are in most of the texts, as in a language."

	| words random |
	words := TextRandomWords seed: 1 size: 50000.
	random := words random.
	^ self
		  named: 'random'
		  texts: ((1 to: 100000) collect: [ :each | words textOfAtMost: 200 ])
		  questions: {
				  ('two words' -> ((1 to: 1000) collect: [ :each | words text: 2 ])).
				  ('mixed' -> ((1 to: 300) collect: [ :each |
						    ' ' join: {
								    (words words at: (random nextInteger: 50)).
								    (words words at: 1000 + (random nextInteger: 49000)) } ])) }
		  analyzer: TextAnalyzer plain
]

{ #category : 'private' }
TextSpeed >> addCommonQuestions [
	"From 1 to 3 of the 50 words that are in the most texts."

	| words random |
	(questions anySatisfy: [ :each | each key = 'common' ]) ifTrue: [ ^ self ].
	words := self commonWords: 50.
	random := Random seed: 1.
	questions := questions copyWith: 'common'
		             ->
		             ((1 to: 300) collect: [ :each |
			              ' ' join: ((1 to: (random nextInteger: 3)) collect: [ :place | words atRandom: random ]) ])
]

{ #category : 'private' }
TextSpeed >> addFieldTo: anIndex [
	"An analyzer remembers words. This one has seen none, so the first index is no slower than the next ones. A number that is too high has the text of a lower one."

	^ anIndex
		  field: #text of: [ :number | texts atWrap: number ] analyzer: (analyzer copy
				   forgetWords;
				   yourself);
		  yourself
]

{ #category : 'private' }
TextSpeed >> addTexts: numbers [

	index
		addAll: numbers;
		commit
]

{ #category : 'private' }
TextSpeed >> analyze: aQuery [
	"Do what the search does later, and answer aQuery."

	self patternsOf: aQuery.
	^ aQuery
]

{ #category : 'private' }
TextSpeed >> bestTimeOf: aBlock [
	"The garbage of other questions can be collected in one of the three. So this is right to compare two ways, and says nothing about the slowest questions."

	^ ((1 to: 3) collect: [ :each | self timeOf: aBlock ]) min
]

{ #category : 'private' }
TextSpeed >> commonWords: anInteger [
	"Answer the words that are in the most texts. They have letters only, so that no program reads a sign as an operator. A word can be in several fields."

	| seen words |
	seen := Set new.
	words := index wordCounts collect: [ :each | each first ].
	words := words select: [ :word |
			         (word allSatisfy: [ :letter | letter between: $a and: $z ]) and: [
					         (seen includes: word) not and: [
							         seen add: word.
							         true ] ] ].
	^ words first: (anInteger min: words size)
]

{ #category : 'accessing' }
TextSpeed >> index [

	^ index
]

{ #category : 'initialization' }
TextSpeed >> index: aTextIndex [

	index := aTextIndex
]

{ #category : 'private' }
TextSpeed >> millisecondsOf: aBlock [

	| start |
	start := Time microsecondClockValue.
	aBlock value.
	^ Time microsecondClockValue - start / 1000.0
]

{ #category : 'private' }
TextSpeed >> newIndex [

	^ self addFieldTo: TextIndex new
]

{ #category : 'private' }
TextSpeed >> part: aNumber of: numbers [
	"Answer the number that this part of the numbers does not go over."

	^ numbers asArray sorted at: (aNumber * numbers size) ceiling
]

{ #category : 'private' }
TextSpeed >> patternsOf: aQuery [
	"The index has one field."

	| patterns |
	patterns := OrderedCollection new.
	aQuery phrasesIn: nil do: [ :phrase | patterns addAll: (phrase patternsFor: analyzer) ].
	^ patterns
]

{ #category : 'private' }
TextSpeed >> readPostingsOf: aQuery in: aSearch [

	| terms |
	terms := index contents first terms.
	(self patternsOf: aQuery) do: [ :pattern |
			pattern slots do: [ :slot |
				slot do: [ :term |
					term postingsIn: terms for: aSearch do: [ :postings :factor | postings documentsDo: [ :document :count |  ] ] ] ] ]
]

{ #category : 'private' }
TextSpeed >> readTexts [
	"Make the index, unless a report did."

	index ifNil: [
			index := self newIndex
				         addAll: (1 to: texts size);
				         yourself ].
	self addCommonQuestions
]

{ #category : 'measuring' }
TextSpeed >> report [
	"Answer a line for each measure. The memory of the index is what it needs besides the texts."

	| before file |
	index := nil.
	before := self usedMemory.
	file := FullTextSearchChecks results / (name , '.index').
	^ String streamContents: [ :stream |
			  stream << ('{1}: {2} texts of {3} characters' format: {
					   name.
					   texts size.
					   (texts sum: [ :each | each size ]) }).
			  self timeBuildsOn: stream.
			  self time: [ index compact ] as: 'compact' on: stream.
			  stream cr << 'memory: ' << (self usedMemory - before) printString << ' bytes'.
			  self time: [ index saveTo: file ] as: 'save' on: stream.
			  stream cr << 'file: ' << file size printString << ' bytes'.
			  self time: [ index openFrom: file ] as: 'open' on: stream.
			  self addCommonQuestions.
			  self writeTexts.
			  self timeAllQuestionsOn: stream ]
]

{ #category : 'measuring' }
TextSpeed >> reportDisk [
	"Answer a line for each measure of the index in memory, and then of an index on disk with the same texts."

	| directory |
	self readTexts.
	directory := FullTextSearchChecks results / (name , '-on-disk').
	directory
		ensureDeleteAll;
		ensureCreateDirectory.
	^ [
		  String streamContents: [ :stream |
				  self reportMemoryIn: directory on: stream.
				  self reportDiskIn: directory on: stream ] ] ensure: [
			  index := nil.
			  directory ensureDeleteAll ]
]

{ #category : 'private' }
TextSpeed >> reportDiskIn: aDirectory on: aStream [
	"The index is opened with a tenth of the texts too, to see what this time depends on."

	| folder tenth before |
	folder := aDirectory / 'disk'.
	tenth := texts size // 10.
	before := self usedMemory.
	index := nil.
	before := before - self usedMemory.
	aStream cr << 'memory: ' << before printString << ' bytes'.
	aStream
		cr;
		cr;
		<< ('{1}: {2} texts, on disk' format: {
						 name.
						 texts size }).
	before := self usedMemory.
	index := self addFieldTo: TextDiskIndex new.
	index openOn: folder.
	self addTexts: (1 to: tenth).
	self timeOpeningOf: folder on: aStream.
	self
		time: [
				1 to: 9 do: [ :each | self addTexts: (each * tenth + 1 to: each + 1 * tenth) ].
				index waitForMerges ]
		as: 'build the other nine tenths, with a commit for each'
		on: aStream.
	self writeSizeOf: folder on: aStream.
	self timeOpeningOf: folder on: aStream.
	self timeAllQuestionsOn: aStream.
	aStream cr << 'memory: ' << (self usedMemory - before) printString << ' bytes'.
	self timeAddingAndSaving: [ index commit ] on: aStream.
	self time: [ index waitForMerges ] as: 'wait for merges' on: aStream.
	self writeSizeOf: folder on: aStream.
	self time: [ index compact ] as: 'compact' on: aStream.
	self writeSizeOf: folder on: aStream.
	index close
]

{ #category : 'measuring' }
TextSpeed >> reportLeftOut [
	"Answer how much work a search for the best 10 hits leaves out, for each group of questions, and how many of its answers are not the first 10 of a search in all the documents. At the end is the memory of the blocks that all these questions needed. This does not depend on the machine."

	self readTexts.
	^ String streamContents: [ :stream |
			  questions do: [ :group |
					  stream << name << ', ' << group key.
					  self reportLeftOutOf: group value on: stream.
					  stream cr ].
			  stream << ('{1}, blocks: {2} bytes' format: {
					   name.
					   index contents first blocksByteCount }) ]
]

{ #category : 'private' }
TextSpeed >> reportLeftOutOf: aCollection on: aStream [
	"A word of a question that a document has makes one score. The blocks are those of the questions that take the path #ranges. A question on the path #all leaves out no score, and one on the path #found has none to leave out."

	| paths shares wrong blocks skippedBlocks |
	paths := Bag new.
	shares := OrderedCollection new.
	wrong := blocks := skippedBlocks := 0.
	aCollection do: [ :question |
			| query search |
			query := index queryOf: question.
			search := TextBestSearch best: 10 for: query in: index newSearch.
			paths add: search path.
			((index hitsOf: search for: query) collect: [ :each | each key -> each score ])
			= ((index search: query limit: 10) collect: [ :each | each key -> each score ] as: Array) ifFalse: [ wrong := wrong + 1 ].
			search path = #all ifTrue: [ shares add: 0 ].
			search path = #ranges ifTrue: [
					shares add: 1 - (search scorer scoreCount / search scorer allScoreCount).
					search scorer readersDo: [ :each |
							blocks := blocks + each blockCount.
							skippedBlocks := skippedBlocks + each skippedBlockCount ] ] ].
	aStream << (': {1} questions, {2} wrong answers' format: {
			 aCollection size.
			 wrong }).
	#( #ranges #found #all ) do: [ :path |
			aStream << (', {1} on the path {2}' format: {
					 (paths occurrencesOf: path).
					 path }) ].
	shares ifEmpty: [ ^ self ].
	aStream << (', {1} of {2} blocks never read, scores left out: median {3} %, 95 of 100 over {4} %' format: {
			 skippedBlocks.
			 blocks.
			 ((self part: 0.5 of: shares) * 100 printShowingDecimalPlaces: 1).
			 ((self part: 0.05 of: shares) * 100 printShowingDecimalPlaces: 1) })
]

{ #category : 'private' }
TextSpeed >> reportMemoryIn: aDirectory on: aStream [

	| file |
	file := aDirectory / 'memory.index'.
	aStream << ('{1}: {2} texts, in memory' format: {
			 name.
			 texts size }).
	self time: [ index saveTo: file ] as: 'save' on: aStream.
	aStream cr << 'file: ' << file size printString << ' bytes'.
	self time: [ index openFrom: file ] as: 'open' on: aStream.
	self timeAllQuestionsOn: aStream.
	self timeAddingAndSaving: [ index saveTo: file ] on: aStream
]

{ #category : 'measuring' }
TextSpeed >> reportStages [
	"Answer where the time of a question goes, for each group. The postings are read twice: once alone, and once for the scores."

	self readTexts.
	^ String streamContents: [ :stream |
			  questions do: [ :group |
					  (stream << name << ', ')
						  << group key;
						  cr;
						  << (self stagesOf: group value) report;
						  cr ] ]
]

{ #category : 'measuring' }
TextSpeed >> reportWords [
	"Answer the time of questions with 1 to 20 words, taken from the most common ones, for 10 hits and for the 200 of the window. slower is how many questions bestHits:for: takes longer for."

	| random |
	index ifNil: [ self readTexts ].
	random := Random seed: 1.
	^ String streamContents: [ :stream |
			  #( #( 1 50 ) #( 1 500 ) #( 2 50 ) #( 2 500 ) #( 3 500 ) #( 6 500 ) #( 20 500 ) ) do: [ :pair |
					  | words some |
					  words := self commonWords: pair second.
					  some := (1 to: 60) collect: [ :each | ' ' join: ((1 to: pair first) collect: [ :place | words atRandom: random ]) ].
					  stream << ('{1}, {2} of the {3} most common words' format: {
							   name.
							   pair first.
							   pair second }).
					  #( 10 200 ) do: [ :size | self timeQuestions: some size: size on: stream ].
					  stream cr ] ]
]

{ #category : 'initialization' }
TextSpeed >> setName: aString texts: aCollection questions: anotherCollection analyzer: anAnalyzer [

	name := aString.
	texts := aCollection.
	questions := anotherCollection.
	analyzer := anAnalyzer
]

{ #category : 'private' }
TextSpeed >> stagesOf: aCollection [
	"The window has 20 rows or so."

	| stages presenter |
	stages := TextStageTimes new.
	presenter := TextSearchPresenter on: index.
	aCollection do: [ :question |
			stages next.
			self stagesOf: question in: stages.
			stages of: 'search:limit: 10' do: [ (index search: question limit: 10) asArray ].
			stages of: 'bestHits: 10 for:' do: [ index bestHits: 10 for: question ].
			stages of: 'from a key to the rows of the window' do: [
					presenter search: question.
					(presenter hitTable items first: (20 min: presenter hitTable items size)) do: [ :hit | hit shownTextOfSize: 160 ] ] ].
	^ stages
]

{ #category : 'private' }
TextSpeed >> stagesOf: aQuestion in: stages [

	| query search matches answer hits |
	query := stages of: 'analysis' do: [ self analyze: (index queryOf: aQuestion) ].
	search := stages of: 'new search' do: [ index newSearch ].
	stages of: 'postings alone' do: [ self readPostingsOf: query in: search ].
	matches := stages of: 'postings and scores' do: [ query matchesIn: search ].
	answer := stages of: 'keys' do: [ index answer: query to: matches limit: 10 ].
	hits := stages of: 'order' do: [ answer asArray ].
	stages of: 'excerpts' do: [ hits do: [ :hit | hit excerpt ] ]
]

{ #category : 'private' }
TextSpeed >> summaryOf: times [

	^ 'median {1} ms, 95 of 100 under {2} ms' format: {
			  ((self part: 0.5 of: times) printShowingDecimalPlaces: 3).
			  ((self part: 0.95 of: times) printShowingDecimalPlaces: 3) }
]

{ #category : 'private' }
TextSpeed >> time: aBlock as: aString on: aStream [
	"The parameter 34 of the virtual machine is how many bytes were allocated."

	| allocated time |
	allocated := Smalltalk vm parameterAt: 34.
	time := aBlock timeToRun.
	allocated := (Smalltalk vm parameterAt: 34) - allocated.
	aStream
		cr;
		<< ('{1}: {2} ms, {3} bytes allocated' format: {
						 aString.
						 time asMilliSeconds.
						 allocated })
]

{ #category : 'private' }
TextSpeed >> timeAddingAndSaving: aBlock on: aStream [
	"Add 1,000 new texts ten times, and then one text ten times. aBlock makes sure that they are not lost."

	#( 1000 1 ) do: [ :count |
			| adding saving |
			adding := OrderedCollection new.
			saving := OrderedCollection new.
			10 timesRepeat: [
					| last |
					last := index size.
					adding add: (self millisecondsOf: [ index addAll: (last + 1 to: last + count) ]).
					saving add: (self millisecondsOf: aBlock) ].
			aStream cr << 'add ' << count printString << ': ' << (self summaryOf: adding).
			aStream cr << 'save or commit it: ' << (self summaryOf: saving) ]
]

{ #category : 'private' }
TextSpeed >> timeAllQuestionsOn: aStream [

	questions do: [ :group | self timeQuestions: group value as: group key on: aStream ].
	self timeOtherQuestionsOn: aStream
]

{ #category : 'private' }
TextSpeed >> timeBuildsOn: aStream [
	"Make the index in two ways, and before that only its words."

	self
		time: [ self newIndex in: [ :new | 1 to: texts size do: [ :each | new fields first wordsOf: each ] ] ]
		as: 'words alone'
		on: aStream.
	self time: [ self newIndex in: [ :new | 1 to: texts size do: [ :each | new add: each ] ] ] as: 'build with add:' on: aStream.
	self usedMemory.
	index := self newIndex.
	self time: [ index addAll: (1 to: texts size) ] as: 'build with addAll:' on: aStream
]

{ #category : 'private' }
TextSpeed >> timeOf: aBlock [
	"Answer the milliseconds of aBlock. A clock can have steps of a millisecond, so a short block is evaluated many times."

	| start now count |
	count := 0.
	start := Time microsecondClockValue.
	[
		aBlock value.
		count := count + 1.
		now := Time microsecondClockValue.
		now - start < 20000 ] whileTrue.
	^ now - start / 1000.0 / count
]

{ #category : 'private' }
TextSpeed >> timeOpeningOf: aFolder on: aStream [
	"The index is open before and after this."

	| times |
	times := (1 to: 20) collect: [ :each |
			         index close.
			         self millisecondsOf: [ index openOn: aFolder ] ].
	aStream cr << 'open with ' << index size printString << ' texts: ' << (self summaryOf: times)
]

{ #category : 'private' }
TextSpeed >> timeOtherQuestionsOn: aStream [
	"In a format, {1} is a question, {2} the first letters of its first word, and {3} that word. These questions are slower, so there are fewer."

	| some |
	some := questions first value.
	some := some first: (200 min: some size).
	{
		('phrase' -> '"{1}"').
		('start of a word' -> '{2}*').
		('word that is nearly right' -> '{3}~') } do: [ :each |
			| written |
			written := some collect: [ :question |
					           | word |
					           word := question copyUpTo: Character space.
					           each value format: {
							           question.
							           (word first: (3 min: word size)).
							           word } ].
			self timeQuestions: written as: each key on: aStream ]
]

{ #category : 'private' }
TextSpeed >> timeQuestions: aCollection as: aString on: aStream [

	| times |
	times := aCollection collect: [ :each | self timeOf: [ (index search: each limit: 10) asArray ] ].
	aStream cr << aString << ', search:limit: ' << (self summaryOf: times).
	times := aCollection collect: [ :each | self timeOf: [ index bestHits: 10 for: each ] ].
	aStream cr << aString << ', bestHits:for: ' << (self summaryOf: times)
]

{ #category : 'private' }
TextSpeed >> timeQuestions: aCollection size: anInteger on: aStream [

	| all best |
	all := aCollection collect: [ :each | self bestTimeOf: [ (index search: each limit: anInteger) asArray ] ].
	best := aCollection collect: [ :each | self bestTimeOf: [ index bestHits: anInteger for: each ] ].
	aStream
		cr;
		<< ('{1} hits, search:limit: {2}, bestHits:for: {3}, slower {4} of {5}' format: {
						 anInteger.
						 (self summaryOf: all).
						 (self summaryOf: best).
						 ((1 to: all size) count: [ :each | (best at: each) > (all at: each) ]).
						 all size })
]

{ #category : 'private' }
TextSpeed >> usedMemory [

	3 timesRepeat: [ Smalltalk garbageCollect ].
	^ Smalltalk vm oldSpace - Smalltalk vm freeOldSpaceSize
]

{ #category : 'private' }
TextSpeed >> writeSizeOf: aFolder on: aStream [

	aStream cr << ('files: {1}, {2} bytes' format: {
			 aFolder files size.
			 (aFolder files inject: 0 into: [ :sum :each | sum + each size ]) })
]

{ #category : 'private' }
TextSpeed >> writeTexts [
	"The first line has the texts, and the second one the groups of questions."

	| file |
	file := FullTextSearchChecks results / (name , '-raw.jsonl').
	file ensureDelete.
	file writeStreamDo: [ :stream |
			{
				texts asArray.
				(questions collect: [ :each |
						 {
							 each key.
							 each value asArray } ]) } do: [ :each |
					STONJSON put: each onStream: stream.
					stream lf ] ]
]
