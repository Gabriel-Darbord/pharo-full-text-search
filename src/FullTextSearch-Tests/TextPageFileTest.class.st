Class {
	#name : 'TextPageFileTest',
	#superclass : 'TestCase',
	#instVars : [
		'file'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextPageFileTest >> changeByteAt: anIndex [

	| bytes |
	bytes := file binaryReadStreamDo: [ :stream | stream upToEnd ].
	bytes at: anIndex put: ((bytes at: anIndex) bitXor: 128).
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ]
]

{ #category : 'accessing' }
TextPageFileTest >> pages: aCount do: aBlock [

	^ self pages: aCount id: 7 do: aBlock
]

{ #category : 'accessing' }
TextPageFileTest >> pages: aCount id: anInteger do: aBlock [

	| pages |
	pages := TextPageFile
		         on: file
		         id: anInteger
		         pageCount: aCount
		         cache: (TextPageCache size: 4 * TextPageFile pageSize).
	^ [ aBlock value: pages ] ensure: [ pages close ]
]

{ #category : 'running' }
TextPageFileTest >> setUp [

	super setUp.
	file := FileSystem memory root / 'pages'
]

{ #category : 'tests' }
TextPageFileTest >> testBytesOverPages [

	| bytes count |
	bytes := ByteArray withAll: ((1 to: 10000) collect: [ :each | each \\ 251 ]).
	count := self write: [ :writer |
			         writer
				         nextPut: 9;
				         nextPutAll: bytes ].
	self pages: count do: [ :pages |
			self assert: ((pages readerAt: 1) next: 10000) equals: bytes.
			self should: [ (pages readerAt: 1) next: 100000 ] raise: TextIndexFileError ]
]

{ #category : 'tests' }
TextPageFileTest >> testCache [
	"It does not read a page twice while it has it, and it does not keep all."

	| count cache pages |
	count := self write: [ :writer | writer nextPutAll: (ByteArray new: 40000) ].
	cache := TextPageCache size: 4 * TextPageFile pageSize.
	pages := TextPageFile
		         on: file
		         id: 7
		         pageCount: count
		         cache: cache.
	5 timesRepeat: [
			pages
				page: 0;
				page: 1 ].
	self assert: cache readCount equals: 2.
	0 to: count - 1 do: [ :each | pages page: each ].
	pages page: 0.
	self assert: cache readCount equals: count + 1.
	pages close
]

{ #category : 'tests' }
TextPageFileTest >> testChangedByte [
	"The error names the file and the place. The other pages are good."

	self write: [ :writer | writer nextPutAll: (ByteArray new: 10000 withAll: 3) ].
	self changeByteAt: 5000.
	self pages: 3 do: [ :pages |
			self assert: (pages page: 0) first equals: 3.
			self
				should: [ pages page: 1 ]
				raise: TextIndexFileError
				whoseDescriptionIncludes: file fullName , ' is damaged: the bytes from 4096 to 8191'
				description: 'the place'.
			self should: [ pages verify ] raise: TextIndexFileError ]
]

{ #category : 'tests' }
TextPageFileTest >> testChecksum [
	"These numbers are in the files. A Pharo that computes others cannot read them."

	| bytes |
	bytes := ByteArray withAll: (1 to: 20).
	self assert: (ByteArray hashBytes: bytes startingWith: 12345) equals: 50092219.
	self assert: (ByteArray hashBytes: bytes startingWith: 16rFFFFFFF) equals: 18453345
]

{ #category : 'tests' }
TextPageFileTest >> testChecksumAsDocumented [
	"The words of the documentation, in Pharo."

	| bytes checksum |
	bytes := ByteArray withAll: (1 to: 255).
	checksum := (7 bitXor: 3 * 1664525 + 1) \\ (2 ** 28).
	bytes do: [ :each | checksum := checksum + each * 1664525 \\ (2 ** 28) ].
	self assert: (TextPageFile checksumOf: bytes id: 7 page: 3) equals: checksum
]

{ #category : 'tests' }
TextPageFileTest >> testMissingBytes [

	self write: [ :writer | writer nextPutAll: (ByteArray new: 8000) ].
	self
		should: [ self pages: 3 do: [ :pages |  ] ]
		raise: TextIndexFileError
		whoseDescriptionIncludes: 'it has 8192 bytes, and 12288 were written'
		description: 'the sizes'.
	file delete.
	self should: [ self pages: 3 do: [ :pages |  ] ] raise: TextIndexFileError
]

{ #category : 'tests' }
TextPageFileTest >> testNumbers [

	| numbers count |
	numbers := #( 0 1 127 128 16383 16384 1000000 ) , { (2 ** 40) }.
	count := self write: [ :writer |
			         1000 timesRepeat: [ numbers do: [ :each | writer nextNumber: each ] ].
			         writer nextNumber: 258 size: 4 ].
	self assert: count equals: 5.
	self pages: count do: [ :pages |
			| reader |
			reader := pages reader.
			1000 timesRepeat: [ numbers do: [ :each | self assert: reader nextNumber equals: each ] ].
			self assert: (reader nextNumberOfSize: 4) equals: 258.
			reader
				position: 0;
				skipNumbers: 8000.
			self assert: (reader next: 4) equals: #[ 2 1 0 0 ] ]
]

{ #category : 'tests' }
TextPageFileTest >> testPageOfAnotherPlace [
	"The checksum knows the file and the place."

	| bytes |
	self write: [ :writer | writer nextPutAll: (ByteArray new: 8000 withAll: 3) ].
	self pages: 2 id: 8 do: [ :pages | self should: [ pages page: 0 ] raise: TextIndexFileError ].
	bytes := file binaryReadStreamDo: [ :stream | stream upToEnd ].
	bytes
		replaceFrom: 4097
		to: 8192
		with: bytes
		startingAt: 1.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ].
	self pages: 2 do: [ :pages |
			pages page: 0.
			self should: [ pages page: 1 ] raise: TextIndexFileError ]
]

{ #category : 'accessing' }
TextPageFileTest >> write: aBlock [
	"Write a file with the identity 7, and answer the number of its pages."

	| writer |
	writer := TextPageWriter on: file id: 7.
	aBlock value: writer.
	writer close.
	^ writer pageCount
]
