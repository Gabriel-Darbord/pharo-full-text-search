"
I am what the indexes have in common: the fields, how a text becomes words, and how a question is asked. My subclasses say where the words are: `TextIndex` keeps them in memory, and `TextDiskIndex` in the files of a folder.

fields: the fields, in order.
keyBlock, objectBlock: from an object to its key, and back.
mutex: my subclasses say what it protects.
parser: the `TextQueryParser` that reads the questions. Change it to read wrong questions as plain words, or to ask for all the words.
ranking: a `TextBM25`.
timeLimit: how long a question can take, or nil.
"
Class {
	#name : 'TextAbstractIndex',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'keyBlock',
		'objectBlock',
		'mutex',
		'parser',
		'ranking',
		'timeLimit'
	],
	#category : 'FullTextSearch-Index',
	#package : 'FullTextSearch',
	#tag : 'Index'
}

{ #category : 'instance creation' }
TextAbstractIndex class >> keyOf: aBlock objectOf: anotherBlock [
	"Answer an index that keeps the keys of the objects. aBlock answers the key of an object, and anotherBlock the object of a key, or nil when there is none any more."

	^ self new setKeyOf: aBlock objectOf: anotherBlock
]

{ #category : 'instance creation' }
TextAbstractIndex class >> of: aBlock [
	"Answer an index with one field, text, that aBlock reads from an object."

	^ self new
		  field: #text of: aBlock;
		  yourself
]

{ #category : 'adding' }
TextAbstractIndex >> add: anObject [
	"Read anObject. When I have it already, what I knew about it is forgotten."

	self writeAll: { (self read: anObject) }.
	^ anObject
]

{ #category : 'adding' }
TextAbstractIndex >> addAll: aCollection [
	"This is quicker than add: for each object. The objects come in groups: I read some, then write them together. When an object cannot be read, those before it are here."

	| waiting wordCount |
	waiting := OrderedCollection new.
	wordCount := 0.
	[
		aCollection do: [ :each |
				| reading |
				reading := waiting add: (self read: each).
				wordCount := reading value inject: wordCount + 1 into: [ :sum :words | sum + (words size // 2) ].
				wordCount < self maximumWaitingWords ifFalse: [
						self writeAll: waiting.
						waiting := OrderedCollection new.
						wordCount := 0 ] ] ] ensure: [ self writeAll: waiting ].
	^ aCollection
]

{ #category : 'fields' }
TextAbstractIndex >> addField: aField [

	self subclassResponsibility
]

{ #category : 'searching' }
TextAbstractIndex >> bestHits: anInteger for: aQuestion [
	"Answer an array with the best anInteger hits, or all when there are fewer. They are the first ones of search:, in the same order and with the same scores. I leave out the documents that cannot be one of them, so I do not know how many there are in all: ask search: for this."

	self subclassResponsibility
]

{ #category : 'private' }
TextAbstractIndex >> checkFields: anArray [
	"anArray has the name of each field in a file, and the signature of its analyzer."

	| names |
	names := anArray collect: [ :each | each key ].
	names = (fields collect: [ :each | each name ] as: Array) ifFalse: [
		TextIndexFileError signal: ('The file has other fields: {1}' format: { (', ' join: names) }) ].
	fields with: anArray do: [ :field :each |
		field analyzer signature = each value ifFalse: [ TextIndexFileError signal: (self differenceOf: field from: each value) ] ]
]

{ #category : 'cleaning' }
TextAbstractIndex >> compact [
	"Leave nothing of the objects that were removed or replaced."

	self subclassResponsibility
]

{ #category : 'private' }
TextAbstractIndex >> differenceOf: aField from: aSignature [
	"Say why the words of the field in a file are not those of aField. aSignature is that of the analyzer that made the file."

	| mine problem |
	mine := aField analyzer signature.
	(TextUnspacedLanguage withWordsIn: aSignature) ifNotEmpty: [ :languages |
			problem := languages first problemOf: mine with: aSignature.
			problem ifNotNil: [
					^ 'The words of the field {1} in the file come from the dictionary {2}. {3}' format: {
							  aField name.
							  languages first group.
							  problem } ] ].
	^ 'The file has other words in the field {1}, as its analyzer has changed. Read the objects again' format: { aField name }
]

{ #category : 'enumerating' }
TextAbstractIndex >> do: aBlock [
	"Evaluate aBlock with each object, in the order in which they were read."

	self subclassResponsibility
]

{ #category : 'private' }
TextAbstractIndex >> explain: aQuery forKey: anObject [

	self subclassResponsibility
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock [
	"Add a field. aBlock answers the text of an object, or nil."

	^ self field: aSymbol of: aBlock weight: 1
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock analyzer: anAnalyzer [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: 1
		  analyzer: anAnalyzer
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock language: aString [
	"The words that say little are left out, and the forms of a word count as one."

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: 1
		  language: aString
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock weight: aNumber [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: aNumber
		  analyzer: TextAnalyzer plain
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock weight: aNumber analyzer: anAnalyzer [

	^ self addField: (TextIndexField
			   named: aSymbol
			   reader: aBlock
			   weight: aNumber
			   analyzer: anAnalyzer)
]

{ #category : 'fields' }
TextAbstractIndex >> field: aSymbol of: aBlock weight: aNumber language: aString [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: aNumber
		  analyzer: (TextAnalyzer language: aString)
]

{ #category : 'fields' }
TextAbstractIndex >> fieldNamed: aSymbol [

	^ fields detect: [ :each | each name = aSymbol ] ifNone: [ TextIndexError signal: 'There is no field ' , aSymbol asString ]
]

{ #category : 'fields' }
TextAbstractIndex >> fields [

	^ fields copy
]

{ #category : 'private' }
TextAbstractIndex >> giveSettingsTo: anIndex [
	"anIndex is new. It gets the same fields, and answers the same questions."

	fields do: [ :each | anIndex addField: each ].
	anIndex
		parser: parser;
		ranking: ranking;
		timeLimit: timeLimit
]

{ #category : 'testing' }
TextAbstractIndex >> includes: anObject [

	self subclassResponsibility
]

{ #category : 'fields' }
TextAbstractIndex >> includesField: aSymbol [

	^ fields anySatisfy: [ :each | each name = aSymbol ]
]

{ #category : 'initialization' }
TextAbstractIndex >> initialize [

	super initialize.
	fields := OrderedCollection new.
	keyBlock := objectBlock := [ :object | object ].
	parser := TextQueryParser new.
	ranking := TextBM25 new.
	timeLimit := 10 seconds.
	mutex := Mutex new
]

{ #category : 'testing' }
TextAbstractIndex >> isEmpty [

	^ self size = 0
]

{ #category : 'private' }
TextAbstractIndex >> maximumWaitingWords [
	"The words wait in memory, and nobody can search while they are written. This many take about a millisecond."

	^ 5000
]

{ #category : 'private' }
TextAbstractIndex >> objectOfKey: anObject [

	^ objectBlock value: anObject
]

{ #category : 'configuring' }
TextAbstractIndex >> parser [

	^ parser
]

{ #category : 'configuring' }
TextAbstractIndex >> parser: aParser [

	parser := aParser
]

{ #category : 'printing' }
TextAbstractIndex >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self size;
		nextPutAll: ' objects, '.
	fields do: [ :each | aStream nextPutAll: each name ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]

{ #category : 'private' }
TextAbstractIndex >> queryOf: aQuestion [

	^ aQuestion isString
		  ifTrue: [ parser parse: aQuestion fields: (fields collect: [ :each | each name ]) ]
		  ifFalse: [ aQuestion ]
]

{ #category : 'configuring' }
TextAbstractIndex >> ranking [

	^ ranking
]

{ #category : 'configuring' }
TextAbstractIndex >> ranking: aRanking [

	ranking := aRanking
]

{ #category : 'private' }
TextAbstractIndex >> read: anObject [
	"Answer an association with the key of anObject, and its words for each field."

	| key |
	fields ifEmpty: [ TextIndexError signal: 'An index needs a field before its first object' ].
	key := keyBlock value: anObject.
	key ifNil: [ TextIndexError signal: 'nil cannot be in an index' ].
	^ key -> (fields collect: [ :each | each wordsOf: anObject ] as: Array)
]

{ #category : 'removing' }
TextAbstractIndex >> remove: anObject [

	^ self remove: anObject ifAbsent: [ NotFound signalFor: anObject ]
]

{ #category : 'removing' }
TextAbstractIndex >> remove: anObject ifAbsent: aBlock [

	^ (self removeKey: (keyBlock value: anObject))
		  ifTrue: [ anObject ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'removing' }
TextAbstractIndex >> removeAll [

	self subclassResponsibility
]

{ #category : 'removing' }
TextAbstractIndex >> removeKey: aKey [
	"Forget the object with that key, also when the object is gone. Without keyOf:objectOf: an object is its own key. Tell whether it was here."

	self subclassResponsibility
]

{ #category : 'searching' }
TextAbstractIndex >> search: aQuestion [
	"aQuestion is a string or a TextQuery. Answer a TextAnswer, the best hits first."

	^ self search: aQuestion limit: nil
]

{ #category : 'searching' }
TextAbstractIndex >> search: aQuestion limit: anInteger [
	"Show at most anInteger hits."

	self subclassResponsibility
]

{ #category : 'initialization' }
TextAbstractIndex >> setKeyOf: aBlock objectOf: anotherBlock [

	keyBlock := aBlock.
	objectBlock := anotherBlock
]

{ #category : 'private' }
TextAbstractIndex >> signatures [
	"Answer the name of each field, and the signature of its analyzer."

	^ fields collect: [ :each | each name -> each analyzer signature ] as: Array
]

{ #category : 'accessing' }
TextAbstractIndex >> size [
	"Answer how many objects I hold."

	^ self subclassResponsibility
]

{ #category : 'configuring' }
TextAbstractIndex >> timeLimit [

	^ timeLimit
]

{ #category : 'configuring' }
TextAbstractIndex >> timeLimit: aDuration [
	"After this time a question ends with a TextSearchTimeout, and so do the places and the excerpt of a hit. nil sets no limit."

	timeLimit := aDuration
]

{ #category : 'private' }
TextAbstractIndex >> writeAll: readings [
	"Each reading has the key of an object, and its words for each field."

	self subclassResponsibility
]
