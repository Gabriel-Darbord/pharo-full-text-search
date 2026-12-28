"
I ask a question to one field only.

```smalltalk
| index |
index := TextIndex new field: #title of: #first; field: #text of: #last; yourself.
index addAll: #( #( 'Fonts' 'about letters' ) #( 'Letters' 'about fonts' ) ).
(index search: 'fonts') size. ""2""
(index search: 'title:fonts') size. ""1""
(index search: ((TextQuery word: 'fonts') inField: #title)) size. ""1""
```

Inside of me, a question to another field is a question to that field.
"
Class {
	#name : 'TextFieldQuery',
	#superclass : 'TextQuery',
	#instVars : [
		'field',
		'query'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextFieldQuery class >> field: aSymbol query: aQuery [

	^ self new setField: aSymbol query: aQuery
]

{ #category : 'converting' }
TextFieldQuery >> asUnwanted [

	^ query asUnwanted inField: field
]

{ #category : 'searching' }
TextFieldQuery >> explain: aDocument in: aSearch [

	^ aSearch within: field do: [ query explain: aDocument in: aSearch ]
]

{ #category : 'accessing' }
TextFieldQuery >> field [

	^ field
]

{ #category : 'searching' }
TextFieldQuery >> matchesIn: aSearch [

	^ aSearch within: field do: [ query matchesIn: aSearch ]
]

{ #category : 'searching' }
TextFieldQuery >> phrasesIn: aSearch do: aBlock [

	aSearch within: field do: [ query phrasesIn: aSearch do: aBlock ]
]

{ #category : 'accessing' }
TextFieldQuery >> query [

	^ query
]

{ #category : 'searching' }
TextFieldQuery >> scorerIn: aSearch [

	^ aSearch within: field do: [ query scorerIn: aSearch ]
]

{ #category : 'initialization' }
TextFieldQuery >> setField: aSymbol query: aQuery [

	field := aSymbol asSymbol.
	query := aQuery
]

{ #category : 'printing' }
TextFieldQuery >> writeOn: aStream [

	aStream
		nextPutAll: field;
		nextPut: $:.
	query writeOn: aStream inside: 3
]
