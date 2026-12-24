"
I say which words of an index are good for one place of a phrase. `postingsIn:for:do:` finds them, each with a factor: how much it counts, from 0 to 1.
"
Class {
	#name : 'TextTerm',
	#superclass : 'Object',
	#instVars : [
		'string'
	],
	#category : 'FullTextSearch-Query',
	#package : 'FullTextSearch',
	#tag : 'Query'
}

{ #category : 'instance creation' }
TextTerm class >> string: aString [

	^ self new setString: aString
]

{ #category : 'comparing' }
TextTerm >> = anObject [

	^ self class = anObject class and: [ string = anObject string ]
]

{ #category : 'comparing' }
TextTerm >> hash [

	^ string hash
]

{ #category : 'searching' }
TextTerm >> postingsIn: aTermTable for: aSearch do: aBlock [
	"Evaluate aBlock with the TextPostings of each word that I take, and how much it counts. aSearch says when there is no time left."

	self subclassResponsibility
]

{ #category : 'printing' }
TextTerm >> printOn: aStream [

	self writeOn: aStream
]

{ #category : 'initialization' }
TextTerm >> setString: aString [

	string := aString
]

{ #category : 'accessing' }
TextTerm >> string [

	^ string
]

{ #category : 'printing' }
TextTerm >> writeOn: aStream [

	aStream nextPutAll: string
]
