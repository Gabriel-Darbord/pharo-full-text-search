"
I run the examples of the class comments, of the README and of the pages in `docs`. An example is a block of code marked `smalltalk`. A line that ends with a comment, after its full stop, says what the expression prints:

    3 + 4. ""7""

A block that has no such line is not run, but it must compile.
"
Class {
	#name : 'FullTextSearchExamplesTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
FullTextSearchExamplesTest >> examplesIn: aString [
	"Answer the lines of each block marked as smalltalk."

	| blocks lines |
	blocks := OrderedCollection new.
	aString lines do: [ :line |
			line = '```smalltalk'
				ifTrue: [ lines := OrderedCollection new ]
				ifFalse: [
						lines ifNotNil: [
								line = '```'
									ifTrue: [
											blocks add: lines.
											lines := nil ]
									ifFalse: [ lines add: line ] ] ] ].
	^ blocks
]

{ #category : 'running' }
FullTextSearchExamplesTest >> packages [

	^ PackageOrganizer default packages select: [ :each | each name beginsWith: 'FullTextSearch' ]
]

{ #category : 'running' }
FullTextSearchExamplesTest >> resultIn: aLine [
	"Answer what is between the quotes at the end of the line, or nil."

	| start |
	(aLine endsWith: '"') ifFalse: [ ^ nil ].
	start := aLine indexOfSubCollection: '. "'.
	^ start = 0 ifFalse: [ aLine copyFrom: start + 3 to: aLine size - 1 ]
]

{ #category : 'running' }
FullTextSearchExamplesTest >> runExample: lines from: aSource [
	"Each result is that of all the lines before it, as a reader would run them. Answer how many results were checked."

	| count code |
	count := 0.
	code := ''.
	lines do: [ :line |
			code := code , line , String cr.
			(self resultIn: line) ifNotNil: [ :result |
					count := count + 1.
					self assert: aSource -> line -> (self class compiler evaluate: code) printString equals: aSource -> line -> result ] ].
	self class compiler compile: (String streamContents: [ :stream | stream << 'example' << String cr << code ]).
	^ count
]

{ #category : 'running' }
FullTextSearchExamplesTest >> runExamplesIn: aString from: aSource [

	^ (self examplesIn: aString) inject: 0 into: [ :count :lines | count + (self runExample: lines from: aSource) ]
]

{ #category : 'tests' }
FullTextSearchExamplesTest >> testClassComments [

	| count |
	count := 0.
	self packages do: [ :package |
		package definedClasses do: [ :class | count := count + (self runExamplesIn: class comment from: class name) ] ].
	self assert: count > 60
]

{ #category : 'tests' }
FullTextSearchExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :package |
		package definedClasses do: [ :class | self assert: class -> (class isTestCase or: [ class hasComment ]) equals: class -> true ] ]
]

{ #category : 'tests' }
FullTextSearchExamplesTest >> testReadmeAndPages [

	| pages count |
	pages := (FullTextSearchFiles repositoryDirectory / 'docs') files select: [ :each | each extension = 'md' ].
	count := 0.
	{ (FullTextSearchFiles repositoryDirectory / 'README.md') } , pages do: [ :file |
		count := count + (self runExamplesIn: file contents from: file basename) ].
	self assert: count > 40
]
