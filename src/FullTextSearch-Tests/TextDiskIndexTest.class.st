Class {
	#name : 'TextDiskIndexTest',
	#superclass : 'TestCase',
	#instVars : [
		'folder',
		'opened'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextDiskIndexTest >> addFieldsTo: anIndex [

	^ anIndex
		  field: #plain of: [ :text | text ];
		  field: #english of: [ :text | text ] language: 'english';
		  yourself
]

{ #category : 'accessing' }
TextDiskIndexTest >> filesWith: aString [
	"Answer the names of the files that have the bytes of aString."

	^ folder files
		  select: [ :each | (each binaryReadStreamDo: [ :stream | stream upToEnd ]) asString includesSubstring: aString ]
		  thenCollect: [ :each | each basename ]
]

{ #category : 'accessing' }
TextDiskIndexTest >> filledIndex [

	^ self writer
		  addAll: self texts;
		  commit;
		  yourself
]

{ #category : 'accessing' }
TextDiskIndexTest >> hitsOf: aString in: anIndex [

	^ (anIndex search: aString) collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'accessing' }
TextDiskIndexTest >> newIndex [
	"The texts are the objects. The second field has other words."

	^ opened add: (self addFieldsTo: TextDiskIndex new)
]

{ #category : 'accessing' }
TextDiskIndexTest >> objectsOf: aString in: anIndex [

	^ (anIndex search: aString) collect: [ :each | each object ] as: Array
]

{ #category : 'accessing' }
TextDiskIndexTest >> questions [

	^ #( 'font' 'fonts' 'english:font' '"old ones"' 'σισ*' 'fnots~' 'NOT old' 'old AND new' )
]

{ #category : 'accessing' }
TextDiskIndexTest >> reader [

	^ self newIndex
		  openToReadOn: folder;
		  yourself
]

{ #category : 'accessing' }
TextDiskIndexTest >> segmentCount [

	^ folder childNames count: [ :each | each endsWith: '.postings' ]
]

{ #category : 'running' }
TextDiskIndexTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'notes'.
	opened := OrderedCollection new
]

{ #category : 'running' }
TextDiskIndexTest >> tearDown [

	opened do: [ :each | each close ].
	super tearDown
]

{ #category : 'tests' }
TextDiskIndexTest >> testAnswerAfterMerge [
	"An answer keeps the files that it needs."

	| index answer |
	index := self filledIndex.
	answer := index search: 'fonts' limit: 1.
	index
		removeAll;
		add: 'fonts';
		compact.
	self assert: (answer collect: [ :each | each object ]) equals: #( 'old fonts' ).
	self assert: (answer page: 2 size: 1) first object equals: 'new fonts and old ones'.
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'fonts' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testAsDiskIndexOn [

	| memory disk |
	memory := self addFieldsTo: TextIndex new.
	memory addAll: self texts.
	memory
		remove: 'old fonts';
		add: 'old fonts'.
	disk := opened add: (memory asDiskIndexOn: folder).
	self assert: disk isWriter.
	self questions do: [ :each | self assert: (self hitsOf: each in: disk) equals: (self hitsOf: each in: memory) ].
	self should: [ memory asDiskIndexOn: folder ] raise: TextIndexError.
	disk
		add: 'more fonts';
		commit.
	self assert: (disk search: 'fonts') size equals: 3.
	self assert: (memory search: 'fonts') size equals: 2
]

{ #category : 'tests' }
TextDiskIndexTest >> testChangesDuringMerge [

	| index |
	index := self filledIndex.
	index
		add: 'more fonts';
		commit.
	index writer mergeAllAround: [
			index
				remove: 'old fonts';
				commit;
				remove: 'more fonts';
				add: 'fonts' ].
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'more fonts' 'new fonts and old ones' ).
	self assert: (self objectsOf: 'fonts' in: self reader) equals: #( 'more fonts' 'new fonts and old ones' ).
	index commit.
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'fonts' 'new fonts and old ones' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testCloseForgetsWhatIsNotCommitted [

	| index |
	index := self filledIndex.
	index
		add: 'later';
		remove: 'old fonts';
		close.
	self deny: index isOpen.
	index openOn: folder.
	self assert: index size equals: 4.
	self assertEmpty: (index search: 'later')
]

{ #category : 'tests' }
TextDiskIndexTest >> testClosed [

	| index answer |
	index := self filledIndex.
	answer := index search: 'fonts'.
	index close.
	{
		[ index search: 'fonts' ].
		[ index add: 'fonts' ].
		[ index commit ].
		[ index size ].
		[ index refresh ].
		[ answer first object ] } do: [ :each | self should: each raise: TextIndexError ].
	self assert: index printString equals: 'a TextDiskIndex(closed)'.
	index close
]

{ #category : 'tests' }
TextDiskIndexTest >> testCommit [

	| index |
	index := self writer.
	index add: 'fonts'.
	self assertEmpty: (index search: 'fonts').
	self deny: (index includes: 'fonts').
	index commit.
	self assert: (index search: 'fonts') size equals: 1.
	self assert: (index includes: 'fonts').
	index remove: 'fonts'.
	self assert: index size equals: 1.
	index commit.
	self assertEmpty: index
]

{ #category : 'tests' }
TextDiskIndexTest >> testCommitOfNothing [

	| index names |
	index := self filledIndex.
	names := folder childNames sort.
	index commit.
	self assert: folder childNames sort equals: names
]

{ #category : 'tests' }
TextDiskIndexTest >> testCompact [
	"Nothing is left of what was removed."

	| index |
	index := self writer.
	index
		addAll: self texts;
		add: 'secret fonts';
		commit;
		remove: 'secret fonts';
		commit.
	self denyEmpty: (self filesWith: 'secret').
	index compact.
	self assertEmpty: (self filesWith: 'secret').
	self assert: self segmentCount equals: 1.
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'old fonts' 'new fonts and old ones' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testDamagedCommit [
	"An index does not go back to an older commit without saying so."

	| index file |
	self filledIndex close.
	file := folder files detect: [ :each | each basename beginsWith: 'commit' ].
	file binaryWriteStreamDo: [ :stream |
			stream
				position: 20;
				nextPutAll: #[ 1 2 3 4 5 ] ].
	index := self newIndex.
	self
		should: [ index openOn: folder ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: file basename
		description: 'the name of the file'.
	self should: [ index openToReadOn: folder ] raise: TextIndexFileError
]

{ #category : 'tests' }
TextDiskIndexTest >> testDo [

	| index |
	index := self filledIndex.
	index
		remove: 'Σίσυφος';
		add: 'later';
		commit.
	self
		assert: (Array streamContents: [ :stream | index do: [ :each | stream nextPut: each ] ])
		equals: #( 'old fonts' 'new fonts and old ones' '' 'later' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testEmptySegment [
	"The files of a segment without a document go with the commit."

	| index |
	index := self filledIndex.
	index
		add: 'secret fonts';
		commit;
		remove: 'secret fonts';
		commit.
	self assertEmpty: (self filesWith: 'secret')
]

{ #category : 'tests' }
TextDiskIndexTest >> testErrorInAText [
	"The objects before it are there."

	| index |
	index := TextDiskIndex of: [ :number | (10 / (number - 3)) printString ].
	opened add: index.
	index openOn: folder.
	self should: [ index addAll: (1 to: 5) ] raise: ZeroDivide.
	index commit.
	self assert: index size equals: 2
]

{ #category : 'tests' }
TextDiskIndexTest >> testFilesOfTheLastCommitStay [
	"A merge ends while a removal is in the last commit, and another one is not. Until the next commit is there, the last one needs its files as they are."

	| index removed |
	index := self filledIndex.
	index writer mergeAllAround: [
			index
				remove: 'old fonts';
				commit;
				remove: self texts last ].
	removed := folder childNames select: [ :each | each endsWith: '.removed' ].
	self assert: removed size equals: 1.
	index commit.
	self deny: (folder childNames includes: removed first).
	self assert: (folder childNames count: [ :each | each endsWith: '.removed' ]) equals: 1.
	self assert: self reader size equals: self texts size - 2
]

{ #category : 'tests' }
TextDiskIndexTest >> testHit [
	"A hit has all that it has in a TextIndex."

	| memory hits |
	memory := self addFieldsTo: TextIndex new.
	memory addAll: self texts.
	hits := {
		        memory.
		        self filledIndex } collect: [ :each | (each search: 'old ones') first ].
	self assert: hits second object equals: 'new fonts and old ones'.
	self assert: (hits second excerpt markedFrom: '[' to: ']') equals: (hits first excerpt markedFrom: '[' to: ']').
	self assert: hits second explain printString equals: hits first explain printString.
	self assert: hits second explain value equals: hits second score
]

{ #category : 'tests' }
TextDiskIndexTest >> testImportFile [
	"The file of a TextIndex. The objects are not read again."

	| memory file index |
	memory := TextIndex of: [ :text | text ].
	memory addAll: self texts.
	file := FileSystem memory root / 'notes.index'.
	memory saveTo: file.
	index := TextDiskIndex of: [ :text | self fail ].
	opened add: index.
	index
		openOn: folder;
		importFile: file;
		commit.
	#( 'fonts' '"old ones"' 'fnots~' ) do: [ :each |
		self assert: (self hitsOf: each in: index) equals: (self hitsOf: each in: memory) ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testImportOtherFields [

	| memory index |
	memory := TextIndex of: [ :text | text ].
	memory add: 'fonts'.
	index := self writer.
	self should: [ index importFrom: memory ] raise: TextIndexError.
	index commit.
	self assertEmpty: index
]

{ #category : 'tests' }
TextDiskIndexTest >> testKeys [

	| keys index |
	keys := {
		        'path'.
		        'σ'.
		        #selector.
		        0.
		        128.
		        -5.
		        (2 ** 100) negated.
		        {
			        'Foo'.
			        { #bar. 3 } }.
		        #(  ) }.
	index := TextDiskIndex of: [ :key | 'word' ].
	opened add: index.
	index
		openOn: folder;
		addAll: keys;
		commit.
	self assert: ((index search: 'word') collect: [ :each | each object ]) equals: keys.
	keys do: [ :each | self assert: (index includes: each) ].
	self should: [ index add: Object new ] raise: TextIndexError.
	index commit.
	self assert: index size equals: keys size
]

{ #category : 'tests' }
TextDiskIndexTest >> testLongWord [
	"It does not fit in a page."

	| index long |
	long := String new: 9000 withAll: $a.
	index := TextDiskIndex new.
	opened add: index.
	index field: #text of: [ :text | text ] analyzer: (TextAnalyzer new
			 maximumWordSize: 10000;
			 yourself).
	index
		openOn: folder;
		addAll: {
				(long , 'b').
				long.
				'aa' };
		commit.
	self assert: ((index search: long) collect: [ :each | each object size ] as: Array) equals: #( 9000 ).
	self assert: (index search: long , '*') size equals: 2.
	self assert: (index search: 'a*') size equals: 3
]

{ #category : 'tests' }
TextDiskIndexTest >> testMerges [
	"100 commits leave few segments."

	| index numbers |
	index := TextDiskIndex of: [ :number | 'word ' , number printString ].
	opened add: index.
	index openOn: folder.
	numbers := 1 to: 100.
	numbers do: [ :each |
			index
				add: each;
				commit ].
	index waitForMerges.
	self assert: self segmentCount <= 8.
	self assert: (self objectsOf: 'word' in: index) equals: numbers asArray.
	self assert: (index search: '77') first object equals: 77
]

{ #category : 'tests' }
TextDiskIndexTest >> testMissingFile [

	| file |
	self filledIndex close.
	file := folder files detect: [ :each | each basename endsWith: '.postings' ].
	file delete.
	self
		should: [ self newIndex openOn: folder ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: file basename
		description: 'the name of the file'
]

{ #category : 'tests' }
TextDiskIndexTest >> testNoFields [

	self should: [ TextDiskIndex new openOn: folder ] raise: TextIndexError.
	self deny: folder exists
]

{ #category : 'tests' }
TextDiskIndexTest >> testOpenAgain [

	| index |
	self filledIndex close.
	index := self writer.
	index
		remove: 'old fonts';
		add: 'fonts of today';
		commit.
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'fonts of today' 'new fonts and old ones' ).
	index close.
	self assert: (self objectsOf: 'fonts' in: self reader) equals: #( 'fonts of today' 'new fonts and old ones' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testOpenTwice [

	| index |
	index := self filledIndex.
	self should: [ index openOn: folder ] raise: TextIndexError.
	self assert: index size equals: 4
]

{ #category : 'tests' }
TextDiskIndexTest >> testOtherFields [

	| index |
	self filledIndex close.
	index := TextDiskIndex of: [ :text | text ].
	opened add: index.
	self
		should: [ index openOn: folder ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: 'plain, english'
		description: 'the fields of the files'.
	self deny: index isOpen.
	self assert: self writer size equals: 4
]

{ #category : 'tests' }
TextDiskIndexTest >> testRandomBestHits [

	1 to: 3 do: [ :seed | self assertEmpty: ((TextRandomDiskBestHits seed: seed size: seed * 300) mistakesIn: 30) ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testRandomChanges [

	1 to: 5 do: [ :seed |
	self assertEmpty: ((TextRandomDiskChanges seed: seed in: FileSystem memory root / 'changes') mistakesIn: 200) ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testReader [

	| writer reader |
	writer := self filledIndex.
	reader := self reader.
	self deny: reader isWriter.
	self assert: writer isWriter.
	self deny: reader refresh.
	writer
		remove: 'old fonts';
		commit;
		compact.
	self assert: (reader search: 'fonts') size equals: 2.
	self assert: reader refresh.
	self assert: (reader search: 'fonts') size equals: 1.
	self deny: writer refresh.
	{
		[ reader add: 'fonts' ].
		[ reader removeAll ].
		[ reader commit ].
		[ reader compact ] } do: [ :each | self should: each raise: TextIndexError ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testReaderWithoutAnIndex [

	| index |
	index := self newIndex.
	self
		should: [ index openToReadOn: folder ]
		raise: TextIndexError
		whoseDescriptionIncludes: folder fullName
		description: 'the folder'.
	self deny: index isOpen.
	self deny: folder exists
]

{ #category : 'tests' }
TextDiskIndexTest >> testRemove [

	| index |
	index := self filledIndex.
	self should: [ index remove: 'other' ] raise: NotFound.
	self assert: (index remove: 'other' ifAbsent: [ 3 ]) equals: 3.
	self deny: (index removeKey: 'other').
	self assert: (index removeKey: 'old fonts').
	self deny: (index removeKey: 'old fonts').
	index commit.
	self assert: index size equals: 3.
	self deny: (index includes: 'old fonts').
	self assert: (self objectsOf: 'fonts' in: index) equals: #( 'new fonts and old ones' )
]

{ #category : 'tests' }
TextDiskIndexTest >> testRemoveAll [

	| index |
	index := self filledIndex.
	index
		add: 'more';
		removeAll;
		add: 'fonts';
		commit.
	self assert: index size equals: 1.
	index
		removeAll;
		commit;
		close.
	self assert: folder files size equals: 1.
	self assertEmpty: self reader
]

{ #category : 'tests' }
TextDiskIndexTest >> testReplace [
	"The last text counts, whether the old one waits or is on the disk."

	| text index |
	index := TextDiskIndex keyOf: [ :object | 'key' ] objectOf: [ :key | text ].
	opened add: index.
	index field: #text of: [ :object | text ].
	index openOn: folder.
	#( 'one' 'two' 'three' ) do: [ :each |
			text := each.
			index add: each.
			each = 'two' ifFalse: [ index commit ] ].
	self assert: index size equals: 1.
	self assertEmpty: (index search: 'one two').
	self assert: (index search: 'three') size equals: 1
]

{ #category : 'tests' }
TextDiskIndexTest >> testSameAnswersAsInMemory [

	| memory disk |
	memory := self addFieldsTo: TextIndex new.
	memory addAll: self texts.
	disk := self filledIndex.
	self assert: disk size equals: 4.
	self questions do: [ :each |
			self assert: (self hitsOf: each in: disk) equals: (self hitsOf: each in: memory).
			self
				assert: ((disk bestHits: 2 for: each) collect: [ :hit | hit object -> hit score ])
				equals: ((memory bestHits: 2 for: each) collect: [ :hit | hit object -> hit score ]) ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testSearchesDuringMerges [
	"Another process searches while this one adds, commits and merges. Each answer has all the objects of a commit."

	| index sizes isDone searcher |
	index := TextDiskIndex of: [ :number | 'word' ].
	opened add: index.
	index openOn: folder.
	sizes := OrderedCollection new.
	isDone := false.
	searcher := [
		            [ isDone ] whileFalse: [
				            sizes add: (index search: 'word') size.
				            (Delay forMilliseconds: 1) wait ] ] forkAt: Processor activePriority + 1.
	0 to: 29 do: [ :each |
			index
				addAll: (each * 10 + 1 to: each * 10 + 10);
				commit ].
	index compact.
	isDone := true.
	searcher terminate.
	self denyEmpty: sizes.
	self assertEmpty: (sizes reject: [ :each | each isDivisibleBy: 10 ]).
	self assert: sizes isSorted
]

{ #category : 'tests' }
TextDiskIndexTest >> testSecondWriter [

	| first second |
	first := self filledIndex.
	second := self newIndex.
	self should: [ second openOn: folder ] raise: TextIndexLockedError.
	self deny: second isOpen.
	first close.
	second openOn: folder.
	self assert: second size equals: 4
]

{ #category : 'tests' }
TextDiskIndexTest >> testSettingsBeforeOpening [

	| index |
	index := self filledIndex.
	{
		[ index cacheSize: 1 ].
		[ index memoryLimit: 1 ].
		[ index field: #other of: [ :text | text ] ] } do: [ :each | self should: each raise: TextIndexError ]
]

{ #category : 'tests' }
TextDiskIndexTest >> testSizeOfTheCache [
	"One page is enough, and nothing is slower to be right."

	| index |
	self filledIndex close.
	index := self newIndex.
	index
		cacheSize: 1;
		openToReadOn: folder.
	self assert: (index search: 'fonts') size equals: 2
]

{ #category : 'tests' }
TextDiskIndexTest >> testVerify [

	| index file bytes |
	index := self filledIndex.
	index
		verify;
		close.
	file := folder files detect: [ :each | each basename endsWith: '.postings' ].
	bytes := file binaryReadStreamDo: [ :stream | stream upToEnd ].
	bytes at: 100 put: ((bytes at: 100) bitXor: 1).
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ].
	self
		should: [
				index
					openToReadOn: folder;
					verify ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: file basename
		description: 'the name of the file'
]

{ #category : 'tests' }
TextDiskIndexTest >> testWaitingSegments [
	"With a small limit of memory, what waits for the commit is in files already."

	| index |
	index := self newIndex.
	index
		memoryLimit: 1;
		openOn: folder;
		add: 'old fonts';
		add: 'new fonts'.
	self assertEmpty: index.
	self assert: self segmentCount equals: 2.
	index commit.
	self assert: (index search: 'fonts') size equals: 2
]

{ #category : 'accessing' }
TextDiskIndexTest >> texts [

	^ #( 'old fonts' 'new fonts and old ones' 'Σίσυφος' '' )
]

{ #category : 'accessing' }
TextDiskIndexTest >> writer [

	^ self newIndex
		  openOn: folder;
		  yourself
]
