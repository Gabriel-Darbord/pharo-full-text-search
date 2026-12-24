"
I ask for the documents that at least one of my questions finds. A document that several of them find is a better answer.

```smalltalk
TextQuery parse: 'one two OR three'. ""a TextOrQuery((one OR two) OR three)""
```
"
Class {
	#name : 'TextOrQuery',
	#superclass : 'TextCompositeQuery',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'printing' }
TextOrQuery >> connection [

	^ 'OR'
]

{ #category : 'searching' }
TextOrQuery >> matchesIn: aSearch [

	^ aSearch union: (children collect: [ :each | each matchesIn: aSearch ])
]

{ #category : 'searching' }
TextOrQuery >> scorerIn: aSearch [

	^ aSearch scorerOfAny: (children collect: [ :each | each scorerIn: aSearch ])
]

{ #category : 'printing' }
TextOrQuery >> strength [

	^ 1
]

{ #category : 'combining' }
TextOrQuery >> | aQuery [

	^ TextQuery any: (children copyWith: aQuery)
]
