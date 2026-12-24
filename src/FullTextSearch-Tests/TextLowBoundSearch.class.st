"
I am wrong on purpose: each of my bounds is a tenth too low, so I leave out documents that are among the best. The tests and the checks have to see this. If they do not, they prove nothing about a `TextBestSearch`.
"
Class {
	#name : 'TextLowBoundSearch',
	#superclass : 'TextBestSearch',
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'private' }
TextLowBoundSearch >> bounds [

	^ super bounds collect: [ :each | each ifNotNil: [ each * 0.9 ] ]
]
