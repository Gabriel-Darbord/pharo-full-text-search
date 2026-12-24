"
I am one word of an index.
"
Class {
	#name : 'TextExactTerm',
	#superclass : 'TextTerm',
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'searching' }
TextExactTerm >> postingsIn: aTermTable for: aSearch do: aBlock [

	(aTermTable at: string) ifNotNil: [ :postings | aBlock value: postings value: 1 ]
]
