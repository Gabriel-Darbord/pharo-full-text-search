Class {
	#name : 'TextIndexFileTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextIndexFileTest >> assertRefused: aByteArray [

	self write: aByteArray.
	self should: [ self newIndex openFrom: self file ] raise: TextIndexFileError
]

{ #category : 'accessing' }
TextIndexFileTest >> file [

	^ directory / 'words.index'
]

{ #category : 'accessing' }
TextIndexFileTest >> filledIndex [

	^ self newIndex
		  addAll: #( 'old fonts' 'new fonts and old ones' 'Σίσυφος' '' );
		  yourself
]

{ #category : 'accessing' }
TextIndexFileTest >> hitsOf: aString in: anIndex [

	^ (anIndex search: aString) collect: [ :each | each object -> each score ] as: Array
]

{ #category : 'accessing' }
TextIndexFileTest >> newIndex [
	"The texts are the objects. The second field has other words."

	^ TextIndex new
		  field: #plain of: [ :text | text ];
		  field: #english of: [ :text | text ] language: 'english';
		  yourself
]

{ #category : 'running' }
TextIndexFileTest >> setUp [

	super setUp.
	directory := FileSystem memory root
]

{ #category : 'tests' }
TextIndexFileTest >> testChangeAfterOpening [

	| index |
	self filledIndex saveTo: self file.
	index := self newIndex.
	index openFrom: self file.
	index
		remove: 'old fonts';
		add: 'fonts of today'.
	self
		assert: ((self hitsOf: 'fonts' in: index) collect: [ :each | each key ])
		equals: #( 'fonts of today' 'new fonts and old ones' )
]

{ #category : 'tests' }
TextIndexFileTest >> testDamagedFiles [
	"Every byte is changed once, and the file is cut at every place."

	| bytes |
	self filledIndex saveTo: self file.
	bytes := self file binaryReadStreamDo: [ :stream | stream upToEnd ].
	1 to: bytes size do: [ :index |
			self assertRefused: (bytes copy
					 at: index put: ((bytes at: index) bitXor: index \\ 255 + 1);
					 yourself).
			self assertRefused: (bytes first: index - 1) ].
	self assertRefused: bytes , #[ 0 ].
	self write: bytes.
	self newIndex openFrom: self file
]

{ #category : 'tests' }
TextIndexFileTest >> testEmptyIndex [

	| index |
	self newIndex saveTo: self file.
	index := self filledIndex.
	index openFrom: self file.
	self assert: index size equals: 0.
	index add: 'fonts'.
	self assert: (index search: 'fonts') size equals: 1
]

{ #category : 'tests' }
TextIndexFileTest >> testFileOfAnotherVersion [

	self writeWithChecksum: TextIndexWriter magic , #[ 0 0 0 ].
	self
		should: [ self newIndex openFrom: self file ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: 'another version'
		description: 'the reason'
]

{ #category : 'tests' }
TextIndexFileTest >> testKeys [

	| keys index opened |
	keys := {
		        'path'.
		        'σ'.
		        #selector.
		        0.
		        127.
		        128.
		        -5.
		        (2 ** 100).
		        (2 ** 100) negated.
		        {
			        'Foo'.
			        { #bar. 3 } }.
		        #(  ) }.
	index := TextIndex of: [ :key | 'word' ].
	index
		addAll: keys;
		saveTo: self file.
	opened := TextIndex of: [ :key | 'word' ].
	opened openFrom: self file.
	self assert: (Array streamContents: [ :stream | opened do: [ :each | stream nextPut: each ] ]) equals: keys.
	keys do: [ :each | self assert: (opened includes: each) ].
	self assert: (opened search: 'word') third object isSymbol
]

{ #category : 'tests' }
TextIndexFileTest >> testNoFile [

	self should: [ self newIndex openFrom: self file ] raise: FileDoesNotExistException
]

{ #category : 'tests' }
TextIndexFileTest >> testObjectsThatCannotBeSaved [

	{
		((TextIndex of: [ :each | 'word' ])
			 add: Object new;
			 yourself).
		TextIndex identity.
		TextIndex weak } do: [ :each |
			self should: [ each saveTo: self file ] raise: TextIndexError.
			self deny: self file exists ].
	self should: [ TextIndex weak openFrom: self file ] raise: TextIndexError
]

{ #category : 'tests' }
TextIndexFileTest >> testOpen [

	| index opened |
	index := self filledIndex.
	index saveTo: self file.
	opened := self newIndex.
	opened openFrom: self file.
	self assert: opened size equals: 4.
	#( 'font' 'fonts' 'english:font' '"old ones"' 'σισ*' 'fnots~' 'NOT old' ) do: [ :each |
		self assert: (self hitsOf: each in: opened) equals: (self hitsOf: each in: index) ].
	self assertCollection: directory childNames hasSameElements: #( 'words.index' )
]

{ #category : 'tests' }
TextIndexFileTest >> testOtherFields [

	| index |
	self filledIndex saveTo: self file.
	index := TextIndex new.
	index field: #plain of: [ :text | text ].
	index add: 'mine'.
	self
		should: [ index openFrom: self file ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: 'plain, english'
		description: 'the fields of the file'.
	index := TextIndex new.
	index
		field: #plain of: [ :text | text ];
		field: #english of: [ :text | text ] language: 'french';
		add: 'mine'.
	self
		should: [ index openFrom: self file ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: 'the field english'
		description: 'the field that changed'.
	self assert: (index search: 'mine') size equals: 1
]

{ #category : 'tests' }
TextIndexFileTest >> testRandomChanges [

	1 to: 5 do: [ :seed | self assertEmpty: ((TextRandomChanges seed: seed) mistakesIn: 200) ]
]

{ #category : 'tests' }
TextIndexFileTest >> testSaveLeavesOutRemovedObjects [

	| index opened |
	index := self filledIndex.
	index remove: 'Σίσυφος'.
	index saveTo: self file.
	opened := self newIndex.
	opened openFrom: self file.
	self assert: opened size equals: 3.
	self assertEmpty: (opened search: 'Σίσυφος')
]

{ #category : 'tests' }
TextIndexFileTest >> testStoppedBetweenTheTwoFiles [
	"The old file is gone, and the new one does not have its name yet."

	| index |
	self filledIndex saveTo: self file.
	self file renameTo: 'words.index.new'.
	index := self newIndex.
	index openFrom: directory / 'words.index'.
	self assert: index size equals: 4.
	index saveTo: directory / 'words.index'.
	self assertCollection: directory childNames hasSameElements: #( 'words.index' )
]

{ #category : 'tests' }
TextIndexFileTest >> testWrongBytesWithARightChecksum [
	"No file makes the reader wait or ask for much memory. A file that somebody made can still give a wrong index."

	{
		#[  ].
		#[ 255 255 255 255 255 255 127 ].
		#[ 0 0 0 ] } do: [ :each |
			self writeWithChecksum: TextIndexWriter magic , (ByteArray with: TextIndexWriter version) , each.
			self should: [ TextIndex new openFrom: self file ] raise: TextIndexFileError ]
]

{ #category : 'accessing' }
TextIndexFileTest >> write: aByteArray [
	"A write stream does not shorten a file that is there."

	self file ensureDelete.
	self file binaryWriteStreamDo: [ :stream | stream nextPutAll: aByteArray ]
]

{ #category : 'accessing' }
TextIndexFileTest >> writeWithChecksum: aByteArray [

	self write: aByteArray , (TextIndexWriter checksumOf: aByteArray to: aByteArray size)
]
