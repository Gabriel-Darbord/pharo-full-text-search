Class {
	#name : 'TextSearchPresenterTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
TextSearchPresenterTest >> index [

	^ (TextIndex of: [ :text | text ])
		  addAll: #( 'old fonts' 'new letters' 'fonts and letters' );
		  yourself
]

{ #category : 'tests' }
TextSearchPresenterTest >> testCodeSearch [

	| presenter window |
	presenter := CodeSearchPresenter on: ((CodeSearch onPackages: #( 'FullTextSearch' ))
			              readAll;
			              stop;
			              yourself).
	window := presenter open.
	[
		presenter questionField text: 'name:"units in the last place" OR name:TextIndex'.
		self assert: presenter hitTable selection selectedItem object describedClass equals: TextIndex.
		self assert: presenter hitText text asString equals: TextIndex comment.
		presenter questionField text: 'class:TextBM25 name:printOn'.
		self assert: presenter hitText text asString equals: (TextBM25 >> #printOn:) sourceCode ] ensure: [ window close ]
]

{ #category : 'tests' }
TextSearchPresenterTest >> testInspectorPanes [

	| index hit |
	index := self index.
	index remove: 'new letters'.
	self assert: index wordCounts first equals: #( 'fonts' #text 2 ).
	self assert: (index inspectionWords: SpPresenter new) items size equals: 4.
	self assert: (index inspectionSearch: SpPresenter new) class equals: TextSearchPresenter.
	hit := (index search: 'old') first.
	self assert: (hit inspectionText: SpPresenter new) text asString equals: 'old fonts'.
	self assert: (hit inspectionScore: SpPresenter new) text lines first equals: hit explain asString lines first
]

{ #category : 'tests' }
TextSearchPresenterTest >> testManyHits [

	| index presenter |
	index := self index.
	1 to: 300 do: [ :each | index add: 'fonts ' , each printString ].
	presenter := TextSearchPresenter on: index.
	presenter questionField text: 'fonts'.
	self assert: presenter hitTable items size equals: 200.
	self assert: presenter status label equals: 'More than 200 found, the best 200 are shown'
]

{ #category : 'tests' }
TextSearchPresenterTest >> testSearch [

	| presenter |
	presenter := TextSearchPresenter on: self index.
	presenter questionField text: 'fonts'.
	self assert: (presenter hitTable items collect: [ :each | each object ] as: Array) equals: #( 'old fonts' 'fonts and letters' ).
	self assert: presenter status label equals: '2 found'.
	self assert: presenter hitText text asString equals: 'old fonts'.
	self assert: (presenter hitText text attributesAt: 5) equals: { TextEmphasis bold }.
	presenter hitTable selectIndex: 2.
	self assert: presenter hitText text asString equals: 'fonts and letters'.
	presenter questionField text: ' '.
	self assertEmpty: presenter hitTable items.
	self assert: presenter status label equals: ''.
	self assert: presenter hitText text asString equals: ''
]

{ #category : 'tests' }
TextSearchPresenterTest >> testSlowText [
	"A text that takes too long is no error in a window."

	| index hit |
	index := self index.
	hit := (index search: 'old') first.
	index timeLimit: 0 seconds.
	self assert: (hit inspectionText: SpPresenter new) text asString equals: 'The question took too long'
]

{ #category : 'tests' }
TextSearchPresenterTest >> testWrongQuestion [

	| presenter |
	presenter := TextSearchPresenter on: self index.
	presenter questionField text: 'fonts AND'.
	self assertEmpty: presenter hitTable items.
	self assert: presenter status label equals: 'A word must follow AND, at character 10'
]
