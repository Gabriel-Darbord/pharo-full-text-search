"
I write an index as bytes.

```smalltalk
| index file |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' ).
file := FileSystem memory root / 'names.index'.
index saveTo: file.
(index openFrom: file) size. ""2""
```

The bytes are:

- the magic bytes that `TextIndexWriter class>>magic` answers, then a byte with the version of the format;
- the number of fields; for each its name, and the signature of its analyzer;
- the number of objects, and their keys;
- for each field the length of each text, the number of words, and each word in the order of the code points, with its postings;
- 4 bytes with the CRC-32 of all the bytes before.

A number takes one byte for each 7 bits, the low ones first, and the highest bit says that another byte follows. A string is twice its size, then one byte for each character. When it has a character over 255, one is added to the first number, and each character is written as a number. A key starts with a byte that says its kind.
"
Class {
	#name : 'TextIndexWriter',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'FullTextSearch-Storage',
	#package : 'FullTextSearch',
	#tag : 'Storage'
}

{ #category : 'keys' }
TextIndexWriter class >> bytesOfKey: anObject [
	"Answer the bytes that writeKey: writes. An object that cannot be a key in a file gives a TextIndexError."

	^ self new
		  beEmpty;
		  writeKey: anObject;
		  bytes
]

{ #category : 'accessing' }
TextIndexWriter class >> checksumOf: bytes to: anInteger [
	"Answer the CRC-32 of the first bytes, as 4 bytes, the low one first."

	| checksum |
	checksum := (ZipWriteStream
		             updateCrc: 16rFFFFFFFF
		             from: 1
		             to: anInteger
		             in: bytes) bitXor: 16rFFFFFFFF.
	^ (1 to: 4) collect: [ :each | checksum byteAt: each ] as: ByteArray
]

{ #category : 'keys' }
TextIndexWriter class >> hashOfKey: anObject [
	"Answer a number of 28 bits. Two keys that are equal have the same one. A symbol is equal to the string with the same characters, so it counts as this string."

	^ ByteArray hashBytes: (self bytesOfKey: (self stringsIn: anObject)) startingWith: 0
]

{ #category : 'accessing' }
TextIndexWriter class >> magic [
	"The high byte and the line ends show a file that something copied as a text."

	^ #[ 16r89 70 84 83 13 10 26 10 ]
]

{ #category : 'private' }
TextIndexWriter class >> stringsIn: anObject [

	anObject isSymbol ifTrue: [ ^ anObject asString ].
	anObject isArray ifTrue: [ ^ anObject collect: [ :each | self stringsIn: each ] ].
	^ anObject
]

{ #category : 'accessing' }
TextIndexWriter class >> version [
	"Change it when the bytes change their meaning."

	^ 1
]

{ #category : 'initialization' }
TextIndexWriter >> beEmpty [
	"Leave out the start of a file."

	stream := WriteStream on: (ByteArray new: 32)
]

{ #category : 'accessing' }
TextIndexWriter >> bytes [
	"Answer what I wrote until now, without a checksum."

	^ stream contents
]

{ #category : 'accessing' }
TextIndexWriter >> contents [
	"Answer all the bytes, with their checksum."

	| bytes |
	bytes := stream contents.
	^ bytes , (self class checksumOf: bytes to: bytes size)
]

{ #category : 'initialization' }
TextIndexWriter >> initialize [

	super initialize.
	stream := WriteStream on: (ByteArray new: 1024).
	stream
		nextPutAll: self class magic;
		nextPut: self class version
]

{ #category : 'writing' }
TextIndexWriter >> writeAll: aCollection do: aBlock [
	"Write how many there are, then each of them with aBlock."

	self writeNumber: aCollection size.
	aCollection do: aBlock
]

{ #category : 'writing' }
TextIndexWriter >> writeBytes: bytes from: start to: stop [

	stream next: stop - start + 1 putAll: bytes startingAt: start
]

{ #category : 'writing' }
TextIndexWriter >> writeKey: anObject [
	"No other object can be written so that the same one comes back."

	anObject isSymbol ifTrue: [
			^ self
				  writeKind: 1;
				  writeString: anObject ].
	anObject isString ifTrue: [
			^ self
				  writeKind: 0;
				  writeString: anObject ].
	anObject isInteger ifTrue: [
			^ self
				  writeKind: (anObject < 0
						   ifTrue: [ 3 ]
						   ifFalse: [ 2 ]);
				  writeNumber: anObject abs ].
	anObject isArray ifTrue: [
			^ self
				  writeKind: 4;
				  writeAll: anObject do: [ :each | self writeKey: each ] ].
	TextIndexError signal:
		('Only strings, symbols, integers and arrays of them can be saved, and this is {1}. Make the index with keyOf:objectOf:'
			 format: { anObject class name })
]

{ #category : 'private' }
TextIndexWriter >> writeKind: aByte [

	stream nextPut: aByte
]

{ #category : 'writing' }
TextIndexWriter >> writeNumber: anInteger [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			stream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	stream nextPut: rest
]

{ #category : 'writing' }
TextIndexWriter >> writeString: aString [

	(aString allSatisfy: [ :each | each asInteger < 256 ])
		ifTrue: [
				self writeNumber: aString size * 2.
				aString do: [ :each | stream nextPut: each asInteger ] ]
		ifFalse: [
				self writeNumber: aString size * 2 + 1.
				aString do: [ :each | self writeNumber: each asInteger ] ]
]
