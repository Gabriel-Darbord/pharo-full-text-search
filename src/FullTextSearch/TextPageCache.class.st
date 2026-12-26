"
I keep the pages of files that were read last, up to a given size. A `TextDiskIndex` has one of me for all its files.

```smalltalk
| cache |
cache := TextPageCache size: 1024 * 1024.
cache pageLimit. ""256""
```

I have two generations. A page that is asked for goes to the recent one. When this one has half of my size, it becomes the older one, and the pages of the older one that nobody asked for in between are forgotten. So I need no list of who came last.

One process at a time reads a page, as a file has one position. The others wait for it.

recent, older: the pages, by a number that is made of the number of the file and that of the page.
halfSize: how many pages a generation has at most.
lastNumber: the last number that I gave to a file. No number comes twice.
readCount: how many pages were read from a file, as I did not have them.
"
Class {
	#name : 'TextPageCache',
	#superclass : 'Object',
	#instVars : [
		'recent',
		'older',
		'halfSize',
		'mutex',
		'lastNumber',
		'readCount'
	],
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}

{ #category : 'instance creation' }
TextPageCache class >> size: anInteger [
	"anInteger is how many bytes the pages can use. I keep 8 pages at least."

	^ self new setPageLimit: (anInteger // TextPageFile pageSize max: 8)
]

{ #category : 'accessing' }
TextPageCache >> newNumber [
	"Answer the number of a new file."

	^ mutex critical: [ lastNumber := lastNumber + 1 ]
]

{ #category : 'accessing' }
TextPageCache >> page: aPageNumber of: aPageFile [
	"Answer the bytes of a page. Nobody changes them."

	| key |
	key := (aPageFile number bitShift: 32) + aPageNumber.
	^ mutex critical: [
			  recent at: key ifAbsent: [
					  | page |
					  page := older at: key ifAbsent: [
							          readCount := readCount + 1.
							          aPageFile readPage: aPageNumber ].
					  recent size < halfSize ifFalse: [
							  older := recent.
							  recent := IdentityDictionary new: halfSize ].
					  recent at: key put: page ] ]
]

{ #category : 'accessing' }
TextPageCache >> pageCount [
	"Answer how many pages I have now."

	^ mutex critical: [ recent size + older size ]
]

{ #category : 'accessing' }
TextPageCache >> pageLimit [

	^ halfSize * 2
]

{ #category : 'printing' }
TextPageCache >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self pageCount;
		nextPutAll: ' of ';
		print: self pageLimit;
		nextPutAll: ' pages)'
]

{ #category : 'accessing' }
TextPageCache >> readAgain: aPageNumber of: aPageFile [
	"Read a page from the file, whether I have it or not."

	mutex critical: [ aPageFile readPage: aPageNumber ]
]

{ #category : 'accessing' }
TextPageCache >> readCount [

	^ readCount
]

{ #category : 'initialization' }
TextPageCache >> setPageLimit: anInteger [

	halfSize := anInteger // 2.
	recent := IdentityDictionary new.
	older := IdentityDictionary new.
	mutex := Mutex new.
	lastNumber := 0.
	readCount := 0
]
