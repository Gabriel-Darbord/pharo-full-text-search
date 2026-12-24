Class {
	#name : 'CodeSearchTest',
	#superclass : 'TestCase',
	#instVars : [
		'search'
	],
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
CodeSearchTest >> assert: aString finds: anArray [

	self assertCollection: (self titlesFor: aString) hasSameElements: anArray
]

{ #category : 'accessing' }
CodeSearchTest >> newClass: aSymbol [

	^ (Object << aSymbol)
		  package: self packageName;
		  install
]

{ #category : 'accessing' }
CodeSearchTest >> packageName [

	^ 'FullTextSearch-MadeByTests'
]

{ #category : 'accessing' }
CodeSearchTest >> packageNames [

	^ {
		  self packageName.
		  (self packageName , '2') }
]

{ #category : 'running' }
CodeSearchTest >> setUp [

	super setUp.
	self newClass: #FullTextSearchZebra.
	search := CodeSearch onPackages: { self packageName }.
	search readAll
]

{ #category : 'running' }
CodeSearchTest >> tearDown [

	search stop.
	self packageNames do: [ :each | PackageOrganizer default packageNamed: each ifPresent: [ :package | package removeFromSystem ] ].
	super tearDown
]

{ #category : 'tests' }
CodeSearchTest >> testComments [

	self zebra comment: 'I have stripes.'.
	self assert: 'comment:stripe' finds: #( 'FullTextSearchZebra' ).
	self zebra comment: 'I am grey.'.
	self assert: 'comment:stripe' finds: #(  )
]

{ #category : 'tests' }
CodeSearchTest >> testMethods [

	self zebra compile: 'gallopAcross: aSavanna
	"Run without a stop."

	^ aSavanna'.
	self assert: 'name:gallop' finds: #( 'FullTextSearchZebra>>gallopAcross:' ).
	self assert: 'running AND savannas' finds: #( 'FullTextSearchZebra>>gallopAcross:' ).
	self zebra compile: 'gallopAcross: aSavanna
	^ nil'.
	self assert: 'run' finds: #(  ).
	self zebra removeSelector: #gallopAcross:.
	self assert: 'gallop' finds: #(  )
]

{ #category : 'tests' }
CodeSearchTest >> testMethodsOfTheClassSide [

	self zebra class compile: 'graze
	^ self new'.
	self assert: 'graze' finds: #( 'FullTextSearchZebra class>>graze' ).
	self assert: (search search: 'graze') first object method equals: self zebra class >> #graze
]

{ #category : 'tests' }
CodeSearchTest >> testNewAndRemovedClasses [

	self zebra compile: 'graze
	^ self'.
	self newClass: #FullTextSearchGiraffe.
	self assert: 'giraffe' finds: #( 'FullTextSearchGiraffe' ).
	self assert: 'zebra' finds: #( 'FullTextSearchZebra' 'FullTextSearchZebra>>graze' ).
	self zebra removeFromSystem.
	self assert: 'zebra' finds: #(  ).
	self assert: search index size equals: 1
]

{ #category : 'tests' }
CodeSearchTest >> testOtherPackages [
	"What moves out of the packages is not found any more, and a method can be in another package than its class. The package must be there first, as Pharo otherwise takes one whose name starts in the same way."

	| other |
	other := PackageOrganizer default ensurePackage: self packageNames last.
	self zebra compile: 'graze
	^ self'.
	self zebra
		compile: 'swim
	^ self'
		classified: '*' , other name.
	self assert: 'zebra' finds: #( 'FullTextSearchZebra' 'FullTextSearchZebra>>graze' ).
	self zebra package: other.
	self assert: 'zebra' finds: #(  )
]

{ #category : 'tests' }
CodeSearchTest >> testReadInBackground [
	"The process of low priority must finish while the test waits."

	| other |
	other := CodeSearch onPackages: { self packageName }.
	self assert: other progress equals: 1.
	other start.
	self assert: other progress equals: 0.
	self assertEmpty: (other search: 'zebra').
	other readInBackground.
	[ other progress = 1 and: [ (other search: 'zebra') size = 1 ] ] whileFalse: [ 10 milliSeconds wait ].
	other stop
]

{ #category : 'tests' }
CodeSearchTest >> testRename [

	self zebra compile: 'graze
	^ self'.
	self zebra class compile: 'graze
	^ self new'.
	self assert: 'graze' finds: #( 'FullTextSearchZebra>>graze' 'FullTextSearchZebra class>>graze' ).
	self zebra rename: #FullTextSearchDonkey.
	self assert: 'zebra' finds: #(  ).
	self assert: 'donkey' finds: #( 'FullTextSearchDonkey' 'FullTextSearchDonkey>>graze' 'FullTextSearchDonkey class>>graze' )
]

{ #category : 'tests' }
CodeSearchTest >> testRenamedPackage [

	self zebra compile: 'graze
	^ self'.
	(PackageOrganizer default packageNamed: self packageName) renameTo: self packageNames last.
	self assert: 'zebra' finds: #(  )
]

{ #category : 'tests' }
CodeSearchTest >> testSelectorsMakeWords [

	self zebra compile: 'readStreamDo: aBlock
	^ aBlock'.
	#( 'read' 'streams' 'readStream' 'name:"read stream do"' 'read*' ) do: [ :each |
		self assert: each finds: #( 'FullTextSearchZebra>>readStreamDo:' ) ]
]

{ #category : 'tests' }
CodeSearchTest >> testStop [

	search stop.
	self zebra compile: 'graze
	^ self'.
	self assert: 'graze' finds: #(  ).
	self assert: 'zebra' finds: #( 'FullTextSearchZebra' )
]

{ #category : 'tests' }
CodeSearchTest >> testTraits [
	"A method of a trait is found once."

	| trait |
	trait := (Trait << #TFullTextSearchAnimal)
		         package: self packageName;
		         install.
	trait compile: 'drink
	^ self'.
	(Object << #FullTextSearchZebra)
		traits: trait;
		package: self packageName;
		install.
	self assert: 'drink' finds: #( 'TFullTextSearchAnimal>>drink' )
]

{ #category : 'tests' }
CodeSearchTest >> testVariables [

	(Object << #FullTextSearchZebra)
		slots: #( hoof );
		package: self packageName;
		install.
	self assert: 'hoof' finds: #( 'FullTextSearchZebra' )
]

{ #category : 'tests' }
CodeSearchTest >> testWrongQuestionsAreWords [

	self assert: '"zebra' finds: #( 'FullTextSearchZebra' ).
	self assert: 'zebra AND' finds: #( 'FullTextSearchZebra' )
]

{ #category : 'accessing' }
CodeSearchTest >> titlesFor: aString [

	^ (search search: aString) collect: [ :each | each object title ] as: Set
]

{ #category : 'accessing' }
CodeSearchTest >> zebra [

	^ self class environment at: #FullTextSearchZebra
]
