"
I count how many times I am asked whether a score is one of the best. A test reads from this how much work a `TextScorer` does, and needs no clock.

questionCount: this number.
"
Class {
	#name : 'TextCountedBestDocuments',
	#superclass : 'TextBestDocuments',
	#instVars : [
		'questionCount'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
TextCountedBestDocuments >> canTake: aScore at: aDocument [

	questionCount := questionCount + 1.
	^ super canTake: aScore at: aDocument
]

{ #category : 'initialization' }
TextCountedBestDocuments >> initialize [

	super initialize.
	questionCount := 0
]

{ #category : 'accessing' }
TextCountedBestDocuments >> questionCount [

	^ questionCount
]
