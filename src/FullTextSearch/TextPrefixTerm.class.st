"
I am all the words of an index that start with a string.
"
Class {
	#name : 'TextPrefixTerm',
	#superclass : 'TextTerm',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'searching' }
TextPrefixTerm >> postingsIn: aTermTable for: aSearch do: aBlock [

	(aTermTable startingWith: string) do: [ :postings | aBlock value: postings value: 1 ]
]

{ #category : 'printing' }
TextPrefixTerm >> writeOn: aStream [

	super writeOn: aStream.
	aStream nextPut: $*
]
