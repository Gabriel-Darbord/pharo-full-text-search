"
I say that a file is not an index, that it is damaged, or that it belongs to an index with other fields.

```smalltalk
| file |
file := FileSystem memory root / 'names.index'.
file binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 1 2 3 ] ].
[ (TextIndex of: [ :text | text ]) openFrom: file ] on: TextIndexFileError do: [ :error | error messageText ]. ""'This is no file of an index'""
```
"
Class {
	#name : 'TextIndexFileError',
	#superclass : 'Error',
	#category : 'FullTextSearch-Storage',
	#package : 'FullTextSearch',
	#tag : 'Storage'
}
