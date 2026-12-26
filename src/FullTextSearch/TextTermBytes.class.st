"
I turn the words of an index into bytes and back.

```smalltalk
TextTermBytes of: 'font'. ""#[102 111 110 116]""
TextTermBytes stringOf: #[102 111 110 116]. ""'font'""
```

The bytes are those of UTF-8. A code point over 16r10FFFF, which Unicode does not have but a Pharo string can, goes on in the same way with 5 or 6 bytes. So the order of the bytes is the order of the code points, as in a `TextTermTable`, and a word that starts with another one has bytes that start with its bytes.
"
Class {
	#name : 'TextTermBytes',
	#superclass : 'Object',
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'converting' }
TextTermBytes class >> is: bytes before: otherBytes [

	1 to: (bytes size min: otherBytes size) do: [ :index |
			| one other |
			one := bytes at: index.
			other := otherBytes at: index.
			one = other ifFalse: [ ^ one < other ] ].
	^ bytes size < otherBytes size
]

{ #category : 'private' }
TextTermBytes class >> isASCII: aString [

	1 to: aString size do: [ :index | (aString at: index) asInteger < 128 ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'converting' }
TextTermBytes class >> of: aString [

	(self isASCII: aString) ifTrue: [ ^ aString asByteArray ].
	^ ByteArray new: aString size * 2 streamContents: [ :stream | aString do: [ :each | self write: each asInteger on: stream ] ]
]

{ #category : 'private' }
TextTermBytes class >> sizeAt: aByte [
	"Answer how many bytes a character has that starts with aByte."

	aByte < 16r80 ifTrue: [ ^ 1 ].
	aByte < 16rE0 ifTrue: [ ^ 2 ].
	aByte < 16rF0 ifTrue: [ ^ 3 ].
	aByte < 16rF8 ifTrue: [ ^ 4 ].
	^ aByte < 16rFC
		  ifTrue: [ 5 ]
		  ifFalse: [ 6 ]
]

{ #category : 'converting' }
TextTermBytes class >> stringOf: bytes [

	| codes index string |
	(bytes allSatisfy: [ :each | each < 128 ]) ifTrue: [ ^ bytes asString ].
	codes := OrderedCollection new: bytes size.
	index := 1.
	[ index <= bytes size ] whileTrue: [
			| byte size code |
			byte := bytes at: index.
			size := self sizeAt: byte.
			code := size = 1
				        ifTrue: [ byte ]
				        ifFalse: [ byte bitAnd: (1 bitShift: 7 - size) - 1 ].
			index + 1 to: index + size - 1 do: [ :each | code := (code bitShift: 6) + ((bytes at: each) bitAnd: 63) ].
			codes add: code.
			index := index + size ].
	string := (codes allSatisfy: [ :each | each < 256 ])
		          ifTrue: [ String new: codes size ]
		          ifFalse: [ WideString new: codes size ].
	codes doWithIndex: [ :code :place | string at: place put: (Character value: code) ].
	^ string
]

{ #category : 'private' }
TextTermBytes class >> write: aCode on: aStream [

	| size limits |
	aCode < 16r80 ifTrue: [ ^ aStream nextPut: aCode ].
	limits := #( 16r80 16r800 16r10000 16r200000 16r4000000 ).
	size := limits count: [ :each | aCode >= each ].
	size := size + 1.
	aStream nextPut: ((16rFF00 bitShift: size negated) bitAnd: 16rFF) + (aCode bitShift: -6 * (size - 1)).
	size - 2 to: 0 by: -1 do: [ :each | aStream nextPut: 16r80 + ((aCode bitShift: -6 * each) bitAnd: 63) ]
]
