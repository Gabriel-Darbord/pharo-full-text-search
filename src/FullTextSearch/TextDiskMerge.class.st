"
I put segments that follow each other together in a new one, without the documents that were removed. Searches and changes go on meanwhile: I read with files of my own. At the end `applyTo:` puts the new segment in the place of the old ones, and removes from it what was removed since I began.

segments: the `TextDiskSegment`s.
aliveBefore: for each of them, a byte for each document, 1 when it counted at the start, or nil when all did.
sources: the `TextPartSource`s. They know the new number of each document.
segmentNumber: the number of the new segment.
result: the new `TextDiskPart`, or nil when no document was left.
applied: associations from the parts that I replaced to the new one.
"
Class {
	#name : 'TextDiskMerge',
	#superclass : 'Object',
	#instVars : [
		'segments',
		'aliveBefore',
		'sources',
		'segmentNumber',
		'result',
		'applied'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextDiskMerge class >> of: someParts into: aSegmentNumber [
	"The parts follow each other. The writer has its mutex when it sends this, so that no document is removed meanwhile."

	^ self new setParts: someParts segmentNumber: aSegmentNumber
]

{ #category : 'applying' }
TextDiskMerge >> applyTo: someParts [
	"Answer the parts with the new segment in the place of the old ones, or nil when they do not have all of these. The new segment is open."

	| first last old new |
	first := someParts findFirst: [ :each | each segment == segments first ].
	last := first + segments size - 1.
	(first = 0 or: [ last > someParts size ]) ifTrue: [ ^ nil ].
	old := someParts copyFrom: first to: last.
	(self are: (old collect: [ :each | each segment ]) theSameAs: segments) ifFalse: [ ^ nil ].
	new := self partFor: old.
	^ (someParts first: first - 1) , (new ifNil: [ #(  ) ] ifNotNil: [ { new } ]) , (someParts allButFirst: last)
]

{ #category : 'private' }
TextDiskMerge >> are: things theSameAs: others [

	things with: others do: [ :one :other | one == other ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
TextDiskMerge >> basenames [
	"Answer the names of the files that I write, and of those that I read. A commit can drop a segment before I have opened it."

	^ (segments flatCollect: [ :each | each basenames ] as: OrderedCollection)
		  addAll: (TextDiskSegment in: segments first folder number: segmentNumber) basenames;
		  yourself
]

{ #category : 'accessing' }
TextDiskMerge >> cacheSize [
	"A merge reads each part of a segment from its start to its end, so a few pages for each are enough."

	^ 64 * TextPageFile pageSize * segments size
]

{ #category : 'private' }
TextDiskMerge >> partFor: someParts [
	"Two lists that have the same parts get the same new one."

	| new |
	result ifNil: [ ^ nil ].
	applied do: [ :each | (self are: each key theSameAs: someParts) ifTrue: [ ^ each value ] ].
	new := self removeFrom: result whatIsRemovedIn: someParts.
	applied add: someParts -> new.
	^ new
]

{ #category : 'private' }
TextDiskMerge >> removeFrom: aPart whatIsRemovedIn: someParts [
	"Answer a part without the documents that were removed since I began."

	| new |
	new := aPart.
	someParts with: sources do: [ :part :source |
			part hasRemoved ifTrue: [
					part alive doWithIndex: [ :alive :document |
							(alive = 0 and: [ (source newNumberOf: document) > 0 ]) ifTrue: [
									new := new asChangeable.
									new remove: (source newNumberOf: document) ] ] ] ].
	^ new
]

{ #category : 'accessing' }
TextDiskMerge >> result [

	^ result
]

{ #category : 'initialization' }
TextDiskMerge >> setParts: someParts segmentNumber: aSegmentNumber [

	segments := someParts collect: [ :each | each segment ].
	aliveBefore := someParts collect: [ :each | each alive copy ].
	segmentNumber := aSegmentNumber.
	applied := OrderedCollection new
]

{ #category : 'merging' }
TextDiskMerge >> writeIn: aFolder fieldCount: anInteger during: aBlock [
	"Write the new segment. aBlock is evaluated from time to time, and can leave with a return."

	| cache |
	cache := TextPageCache size: self cacheSize.
	sources := OrderedCollection new.
	[
	segments
		with: aliveBefore
		do: [ :segment :alive | sources add: (TextPartSource segment: (segment copyWith: cache) alive: alive) ] ] ifCurtailed: [
		sources do: [ :each | each close ] ].
	result := TextSegmentWriter
		          write: sources
		          fieldCount: anInteger
		          in: aFolder
		          number: segmentNumber
		          during: aBlock
]
