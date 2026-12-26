"
I read the bytes that `TextIndexWriter` wrote.

I look at the checksum before anything else. A file that was cut, or where a part was changed, gives a `TextIndexFileError`. The checksum finds accidents. It does not stop a person who changes the file and the checksum: such a file can give wrong answers, but no code comes from a file.

bytes: the whole file.
position: the last byte that was read.
end: the last byte before the checksum.
"
Class {
	#name : 'TextIndexReader',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'position',
		'end'
	],
	#category : 'FullTextSearch-Storage',
	#package : 'FullTextSearch',
	#tag : 'Storage'
}

{ #category : 'keys' }
TextIndexReader class >> keyIn: aByteArray [
	"Answer the key that TextIndexWriter class>>bytesOfKey: wrote."

	^ self new readKeyIn: aByteArray
]

{ #category : 'instance creation' }
TextIndexReader class >> on: aByteArray [

	^ self new setBytes: aByteArray
]

{ #category : 'reading' }
TextIndexReader >> readAll: aBlock [
	"Answer an array with what aBlock reads each time."

	| things |
	things := Array new: self readSize.
	1 to: things size do: [ :index | things at: index put: aBlock value ].
	^ things
]

{ #category : 'reading' }
TextIndexReader >> readByte [

	position < end ifFalse: [ self signalDamage ].
	position := position + 1.
	^ bytes at: position
]

{ #category : 'reading' }
TextIndexReader >> readBytes: anInteger [

	anInteger <= (end - position) ifFalse: [ self signalDamage ].
	position := position + anInteger.
	^ bytes copyFrom: position - anInteger + 1 to: position
]

{ #category : 'reading' }
TextIndexReader >> readEnd [
	"Nothing follows the last field."

	position = end ifFalse: [ self signalDamage ]
]

{ #category : 'reading' }
TextIndexReader >> readKey [

	| kind |
	kind := self readByte.
	kind = 0 ifTrue: [ ^ self readString ].
	kind = 1 ifTrue: [ ^ self readString asSymbol ].
	kind = 2 ifTrue: [ ^ self readNumber ].
	kind = 3 ifTrue: [ ^ self readNumber negated ].
	kind = 4 ifTrue: [ ^ self readAll: [ self readKey ] ].
	^ self signalDamage
]

{ #category : 'reading' }
TextIndexReader >> readKeyIn: aByteArray [
	"There is no start of a file, and no checksum."

	bytes := aByteArray.
	position := 0.
	end := bytes size.
	^ self readKey
]

{ #category : 'reading' }
TextIndexReader >> readNumber [

	| byte number shift |
	number := self readByte.
	number > 127 ifFalse: [ ^ number ].
	number := number - 128.
	shift := 7.
	[
		byte := self readByte.
		number := number + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ number
]

{ #category : 'reading' }
TextIndexReader >> readSize [
	"Answer how many things follow. Each takes a byte at least, so a wrong number cannot ask for all the memory."

	| size |
	size := self readNumber.
	size <= (end - position) ifFalse: [ self signalDamage ].
	^ size
]

{ #category : 'reading' }
TextIndexReader >> readString [

	| number size string |
	number := self readNumber.
	size := number // 2.
	number even ifTrue: [ ^ (self readBytes: size) asString ].
	size <= (end - position) ifFalse: [ self signalDamage ].
	string := WideString new: size.
	1 to: size do: [ :index | string at: index put: (Character value: self readNumber) ].
	^ string
]

{ #category : 'initialization' }
TextIndexReader >> setBytes: aByteArray [
	"Look at the start and the checksum before the rest is read."

	| magic |
	magic := self writerClass magic.
	bytes := aByteArray.
	(bytes beginsWith: magic) ifFalse: [ self signalNoIndex ].
	end := bytes size - 4.
	(end > magic size and: [ (TextIndexWriter checksumOf: bytes to: end) = (bytes last: 4) ]) ifFalse: [ self signalDamage ].
	position := magic size.
	self readByte = self writerClass version ifFalse: [
		TextIndexFileError signal: 'The file was written by another version of FullTextSearch' ]
]

{ #category : 'private' }
TextIndexReader >> signalDamage [

	TextIndexFileError signal: 'The file of the index is damaged'
]

{ #category : 'private' }
TextIndexReader >> signalNoIndex [

	TextIndexFileError signal: 'This is no file of an index'
]

{ #category : 'private' }
TextIndexReader >> writerClass [
	"Answer the class that wrote the bytes."

	^ TextIndexWriter
]
