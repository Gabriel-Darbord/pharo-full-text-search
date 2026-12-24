"
I am a field for a question, with the hits below it. I search while the person types. I say how many objects were found, when they all are in the table, or what is wrong in the question. The words that were found in the selected hit are in bold.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' ).
(TextSearchPresenter on: index) open
```

The inspector shows me as a pane of a `TextIndex`.

searcher: a `TextIndex`, or another object that understands `bestHits:for:`.
"
Class {
	#name : 'TextSearchPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'searcher',
		'questionField',
		'hitTable',
		'hitText',
		'status'
	],
	#category : 'FullTextSearch-Tools-Window',
	#package : 'FullTextSearch-Tools',
	#tag : 'Window'
}

{ #category : 'initialization' }
TextSearchPresenter >> addColumnsTo: aTable [

	aTable
		addColumn: (SpStringTableColumn title: 'Object' evaluated: [ :hit | hit object printString ]);
		addColumn: (SpStringTableColumn title: 'Text' evaluated: [ :hit | (hit shownTextOfSize: 160) asString ]);
		addColumn: ((SpStringTableColumn title: 'Score' evaluated: [ :hit | hit score printShowingDecimalPlaces: 3 ])
				 width: 70;
				 yourself)
]

{ #category : 'initialization' }
TextSearchPresenter >> connectPresenters [

	super connectPresenters.
	questionField whenTextChangedDo: [ :string | self search: string ].
	hitTable whenSelectionChangedDo: [ :selection | self show: selection selectedItem ]
]

{ #category : 'layout' }
TextSearchPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: questionField expand: false;
		  add: status expand: false;
		  add: (SpPanedLayout newTopToBottom
				   positionOfSlider: 60 percent;
				   add: hitTable;
				   add: hitText;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
TextSearchPresenter >> hitTable [

	^ hitTable
]

{ #category : 'accessing' }
TextSearchPresenter >> hitText [

	^ hitText
]

{ #category : 'initialization' }
TextSearchPresenter >> initializePresenters [

	super initializePresenters.
	questionField := self newTextInput
		                 placeholder: self placeholder;
		                 yourself.
	hitTable := self newTable
		            beResizable;
		            yourself.
	self addColumnsTo: hitTable.
	hitText := self newHitText.
	status := self newLabel
]

{ #category : 'initialization' }
TextSearchPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Full-text search';
		initialExtent: 800 @ 600;
		whenOpenedDo: [ questionField takeKeyboardFocus ]
]

{ #category : 'accessing' }
TextSearchPresenter >> maximumHits [
	"Nobody reads more in a table."

	^ 200
]

{ #category : 'initialization' }
TextSearchPresenter >> newHitText [

	^ self newText
		  beNotEditable;
		  yourself
]

{ #category : 'accessing' }
TextSearchPresenter >> placeholder [

	^ 'font* "old letters" title:book NOT film'
]

{ #category : 'accessing' }
TextSearchPresenter >> questionField [

	^ questionField
]

{ #category : 'actions' }
TextSearchPresenter >> search: aString [
	"Answer aString in the table. While a question is typed it is often wrong for a moment, so an error is a line of text and no window. I ask for one hit more than I show, and so I know whether there are more."

	| hits |
	(aString allSatisfy: [ :each | each isSeparator ]) ifTrue: [ ^ self showHits: #(  ) status: '' ].
	hits := [ searcher bestHits: self maximumHits + 1 for: aString ]
		        on: TextQueryError , TextSearchTimeout
		        do: [ :error | ^ self showHits: #(  ) status: error description ].
	self showHits: (hits first: (hits size min: self maximumHits)) status: (self statusOf: hits)
]

{ #category : 'initialization' }
TextSearchPresenter >> setModelBeforeInitialization: aSearcher [

	searcher := aSearcher
]

{ #category : 'actions' }
TextSearchPresenter >> show: aHit [
	"aHit can be nil."

	hitText text: (aHit ifNil: [ '' ] ifNotNil: [ aHit shownTextOfSize: 5000 ])
]

{ #category : 'actions' }
TextSearchPresenter >> showHits: anArray status: aString [

	status label: aString.
	hitTable
		unselectAll;
		items: anArray.
	self show: nil.
	anArray ifNotEmpty: [ hitTable selectIndex: 1 ]
]

{ #category : 'accessing' }
TextSearchPresenter >> status [

	^ status
]

{ #category : 'private' }
TextSearchPresenter >> statusOf: hits [
	"To count all the hits of a common word takes much longer than to find the best ones."

	^ hits size > self maximumHits
		  ifTrue: [ 'More than {1} found, the best {1} are shown' format: { self maximumHits } ]
		  ifFalse: [ hits size printString , ' found' ]
]
