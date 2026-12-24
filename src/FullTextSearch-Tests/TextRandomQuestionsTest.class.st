Class {
	#name : 'TextRandomQuestionsTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
TextRandomQuestionsTest >> testSameAnswersAsTheSimpleSearch [

	1 to: 20 do: [ :seed | self assertEmpty: ((TextRandomQuestions seed: seed) mistakesIn: 20) ]
]
