"
I say that an index on disk has a writer already.

```smalltalk
| folder index |
folder := FileSystem memory root / 'notes'.
index := TextDiskIndex of: [ :text | text ].
index openOn: folder.
[ (TextDiskIndex of: [ :text | text ]) openOn: folder ] on: TextIndexLockedError do: [ :error | error class ]. ""TextIndexLockedError""
index close.
```
"
Class {
	#name : 'TextIndexLockedError',
	#superclass : 'TextIndexError',
	#category : 'FullTextSearch-Disk',
	#package : 'FullTextSearch',
	#tag : 'Disk'
}
