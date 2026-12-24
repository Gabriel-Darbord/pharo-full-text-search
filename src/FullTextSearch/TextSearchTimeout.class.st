"
I say that a question took too long. `TextIndex>>timeLimit:` sets the limit.

```smalltalk
| index |
index := TextIndex of: [ :number | number printString ].
index addAll: (1 to: 5000); timeLimit: 0 seconds.
[ index search: '1*' ] on: TextSearchTimeout do: [ :error | error messageText ]. ""'The question took too long'""
```
"
Class {
	#name : 'TextSearchTimeout',
	#superclass : 'Error',
	#category : 'FullTextSearch-Ranking',
	#package : 'FullTextSearch',
	#tag : 'Ranking'
}
