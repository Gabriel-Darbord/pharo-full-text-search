"
I am the window of a `CodeSearch`: I find classes and methods by their words, and show their code. A double click, or the return key, opens the browser. The menu Tools of the image opens me.

```smalltalk
CodeSearchPresenter open
```
"
Class {
	#name : 'CodeSearchPresenter',
	#superclass : 'TextSearchPresenter',
	#category : 'FullTextSearch-Tools-Window',
	#package : 'FullTextSearch-Tools',
	#tag : 'Window'
}

{ #category : 'world menu' }
CodeSearchPresenter class >> menuCommandOn: aBuilder [

	<worldMenu>
	(aBuilder item: 'Full-Text Search')
		action: [ self open ];
		order: 33;
		parent: #Tools;
		help: 'Find classes and methods by the words in their names, comments and sources.';
		iconName: #smallFind
]

{ #category : 'instance creation' }
CodeSearchPresenter class >> open [
	"Open the window on the search over the whole image."

	^ (self on: CodeSearch current) open
]

{ #category : 'initialization' }
CodeSearchPresenter >> addColumnsTo: aTable [

	aTable
		addColumn: (SpStringTableColumn title: 'Code' evaluated: [ :hit | hit key ]);
		addColumn:
			((SpStringTableColumn title: 'Package' evaluated: [ :hit | hit object ifNil: [ '' ] ifNotNil: [ :item | item packageName ] ])
				 width: 160;
				 yourself);
		addColumn: (SpStringTableColumn title: 'Text' evaluated: [ :hit | (hit shownTextOfSize: 160) asString ])
]

{ #category : 'actions' }
CodeSearchPresenter >> browse: aHit [
	"The code can be gone since the search."

	aHit ifNotNil: [ aHit object ifNotNil: [ :item | item browse ] ]
]

{ #category : 'initialization' }
CodeSearchPresenter >> connectPresenters [

	super connectPresenters.
	hitTable whenActivatedDo: [ :selection | self browse: selection selectedItem ].
	questionField whenSubmitDo: [ :string | self browse: hitTable selection selectedItem ]
]

{ #category : 'initialization' }
CodeSearchPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter title: 'Full-text search in the code'
]

{ #category : 'initialization' }
CodeSearchPresenter >> newHitText [

	^ self newCode
		  beNotEditable;
		  yourself
]

{ #category : 'accessing' }
CodeSearchPresenter >> placeholder [

	^ 'sort collection class:Array "in place" read*'
]

{ #category : 'actions' }
CodeSearchPresenter >> show: aHit [

	| item |
	item := aHit ifNotNil: [ aHit object ].
	item
		ifNil: [
				hitText
					beForBehavior: nil;
					text: '' ]
		ifNotNil: [ item showIn: hitText ]
]

{ #category : 'private' }
CodeSearchPresenter >> statusOf: anAnswer [
	"While the code is read, an answer can miss something."

	| found |
	found := super statusOf: anAnswer.
	^ searcher progress = 1
		  ifTrue: [ found ]
		  ifFalse: [
				  '{1}. The code is being read: {2} % is done' format: {
						  found.
						  (searcher progress * 100) truncated } ]
]
