"
I am the index on disk as one commit left it, and I never change. A search works with one of me from its start to its end, also when there is a new commit meanwhile.

For a `TextSearch` I am the table of the documents, as a `TextDocumentTable` is. A document has the number that it has in its segment, plus how many documents the segments before have. So the numbers are in the order in which the documents were added.

I know who works with me, so that the files of a segment are closed only when nobody needs them any more.

number: the number of the commit.
parts: a `TextDiskPart` for each segment.
starts: for each part, the number before its first document.
last: the highest number.
size: how many documents count.
alive: a byte for each document, 1 when it counts. I make it for the first search.
userCount: how many searches work with me now.
users: the answers that still ask me for keys. I do not keep them alive.
"
Class {
	#name : 'TextDiskState',
	#superclass : 'Object',
	#instVars : [
		'number',
		'parts',
		'starts',
		'last',
		'size',
		'alive',
		'userCount',
		'users'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskState class >> number: anInteger parts: aCollection [

	^ self new setNumber: anInteger parts: aCollection
]

{ #category : 'using' }
TextDiskState >> addUser: anObject [
	"I am in use as long as somebody keeps anObject. The index has its mutex when it sends this."

	users add: anObject
]

{ #category : 'accessing' }
TextDiskState >> alive [
	"Answer a byte array with 1 for each number that counts. Nobody changes it."

	^ alive ifNil: [
			  | bytes |
			  bytes := ByteArray new: last withAll: 1.
			  parts with: starts do: [ :part :start |
					  part alive ifNotNil: [ :some |
							  bytes
								  replaceFrom: start + 1
								  to: start + some size
								  with: some
								  startingAt: 1 ] ].
			  alive := bytes ]
]

{ #category : 'accessing' }
TextDiskState >> at: aNumber [
	"Answer the key of a document."

	| index |
	index := self partNumberOf: aNumber.
	^ (parts at: index) segment keyAt: aNumber - (starts at: index)
]

{ #category : 'using' }
TextDiskState >> beginUse [
	"The index has its mutex when it sends this."

	userCount := userCount + 1
]

{ #category : 'accessing' }
TextDiskState >> contents: anInteger [
	"Answer a TextDiskContent for each of anInteger fields. They are for one search."

	^ (1 to: anInteger) collect: [ :each | TextDiskContent of: self field: each ]
]

{ #category : 'using' }
TextDiskState >> endUse [
	"The index has its mutex when it sends this."

	userCount := userCount - 1
]

{ #category : 'testing' }
TextDiskState >> hasRemovedAfter: aStart [
	"Tell whether documents were removed from the segment whose documents come after aStart."

	^ (parts at: (starts indexOf: aStart)) hasRemoved
]

{ #category : 'testing' }
TextDiskState >> isAlive: aNumber [

	^ (self alive at: aNumber) = 1
]

{ #category : 'using' }
TextDiskState >> isInUse [

	^ userCount > 0 or: [ users anySatisfy: [ :each | each isNotNil ] ]
]

{ #category : 'enumerating' }
TextDiskState >> keysDo: aBlock [
	"Evaluate aBlock with the key of each document that counts, in their order."

	parts do: [ :part |
			| document |
			document := 0.
			part segment keyBytesDo: [ :bytes |
					document := document + 1.
					(part isAlive: document) ifTrue: [ aBlock value: (TextIndexReader keyIn: bytes) ] ] ]
]

{ #category : 'accessing' }
TextDiskState >> last [
	"Answer the highest number of a document."

	^ last
]

{ #category : 'accessing' }
TextDiskState >> number [

	^ number
]

{ #category : 'accessing' }
TextDiskState >> numberOf: aKey [
	"Answer 0 when no document that counts has this key."

	| hash |
	hash := TextIndexWriter hashOfKey: aKey.
	parts size to: 1 by: -1 do: [ :index |
			| document |
			document := (parts at: index) documentWithKey: aKey hash: hash.
			document > 0 ifTrue: [ ^ (starts at: index) + document ] ].
	^ 0
]

{ #category : 'private' }
TextDiskState >> partNumberOf: aNumber [

	| index |
	index := starts size.
	[ (starts at: index) >= aNumber ] whileTrue: [ index := index - 1 ].
	^ index
]

{ #category : 'accessing' }
TextDiskState >> parts [

	^ parts
]

{ #category : 'printing' }
TextDiskState >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(commit ';
		print: number;
		nextPutAll: ', ';
		print: size;
		nextPutAll: ' documents, ';
		print: parts size;
		nextPutAll: ' segments)'
]

{ #category : 'accessing' }
TextDiskState >> segments [

	^ parts collect: [ :each | each segment ]
]

{ #category : 'initialization' }
TextDiskState >> setNumber: anInteger parts: aCollection [

	number := anInteger.
	parts := aCollection asArray.
	userCount := 0.
	users := WeakSet new.
	starts := Array new: parts size.
	last := size := 0.
	parts doWithIndex: [ :part :index |
			starts at: index put: last.
			last := last + part documentCount.
			size := size + part size ]
]

{ #category : 'accessing' }
TextDiskState >> size [
	"Answer how many documents count."

	^ size
]

{ #category : 'accessing' }
TextDiskState >> starts [

	^ starts
]

{ #category : 'accessing' }
TextDiskState >> totalLengthOf: aFieldNumber [

	^ parts inject: 0 into: [ :sum :each | sum + (each totalLengthOf: aFieldNumber) ]
]

{ #category : 'verifying' }
TextDiskState >> verify [

	parts do: [ :each | each verify ]
]
