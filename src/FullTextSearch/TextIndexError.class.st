"
I say that an index is used in a way that it cannot follow, such as a new field when it already has documents.

```smalltalk
[ TextIndex new add: 'a text' ] on: TextIndexError do: [ :error | error messageText ]. ""'An index needs a field before its first object'""
```
"
Class {
	#name : 'TextIndexError',
	#superclass : 'Error',
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}
