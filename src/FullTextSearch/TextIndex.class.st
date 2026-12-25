"
I find objects by the words in their texts, the best answers first.

```smalltalk
| index |
index := TextIndex new
	field: #name of: [ :class | class name ] weight: 3 analyzer: TextAnalyzer code;
	field: #comment of: [ :class | class comment ] language: 'english';
	yourself.
index addAll: { Set. Bag. Dictionary. OrderedCollection }.
index size. ""4""
(index search: 'name:dictionary') first object. ""Dictionary""
```

Each object that I hold is a document. It has one text for each field, and a block reads the text from it. I keep the words of the texts and their places, not the texts.

`add:` reads an object. Send it again when the object has changed. `remove:` forgets it. Both can come at any time, also while another process searches.

`saveTo:` writes me to a file, and `openFrom:` takes the file back in an index with the same fields, without reading a text again.

`search:` takes a text that a person types, or a `TextQuery`. It answers a `TextAnswer`, which knows all the documents that were found. When only the first few are wanted, `bestHits:for:` answers them, often in much less time when a common word is in the question. It does not say how many there are in all:

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
(index bestHits: 2 for: 'fonts') collect: [ :hit | hit object ]. ""#('fonts' 'old fonts')""
```

An object is found again by `=`, as in a Set. There are other ways to hold the objects:

- `TextIndex identity`: two equal objects are two documents;
- `TextIndex weak`: the same, and I do not keep the objects alive;
- `TextIndex keyOf: aBlock objectOf: anotherBlock`: I keep a key for each object, such as the path of a file, and ask for the object when somebody wants it. Only this one, and an index of strings, symbols or integers, can be saved.

fields: the fields, in order.
contents: a `TextFieldContent` for each field.
documents: a `TextDocumentTable` with the objects or their keys.
keyBlock, objectBlock: from an object to its key, and back.
parser: the `TextQueryParser` that reads the questions. Change it to read wrong questions as plain words, or to ask for all the words.
ranking: a `TextBM25`.
timeLimit: how long a question can take, or nil.
mutex: one process at a time changes me or searches in me. The texts are read outside of it.
"
Class {
	#name : 'TextIndex',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'contents',
		'documents',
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
TextIndex class >> identity [
	"Answer an index where two equal objects are two documents."

	^ self new setDocuments: (TextDocumentTable new
			   isIdentity: true;
			   yourself)
]

{ #category : 'instance creation' }
TextIndex class >> keyOf: aBlock objectOf: anotherBlock [
	"Answer an index that keeps the keys of the objects. aBlock answers the key of an object, and anotherBlock the object of a key, or nil when there is none any more."

	^ self new setKeyOf: aBlock objectOf: anotherBlock
]

{ #category : 'instance creation' }
TextIndex class >> of: aBlock [
	"Answer an index with one field, text, that aBlock reads from an object."

	^ self new
		  field: #text of: aBlock;
		  yourself
]

{ #category : 'instance creation' }
TextIndex class >> weak [
	"Answer an index that does not keep its objects alive."

	^ self new setDocuments: TextWeakDocumentTable new
]

{ #category : 'adding' }
TextIndex >> add: anObject [
	"Read anObject. When I have it already, what I knew about it is forgotten."

	self writeAll: { (self read: anObject) }.
	^ anObject
]

{ #category : 'adding' }
TextIndex >> addAll: aCollection [
	"This is quicker than add: for each object. The objects come in groups: I read some, then write them together. Others who search meanwhile find whole objects, and each group a little later. When an object cannot be read, those before it are here."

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
TextIndex >> addField: aField [

	^ mutex critical: [
			  documents last > 0 ifTrue: [ TextIndexError signal: 'An index takes no new field after its first object' ].
			  (self includesField: aField name) ifTrue: [ TextIndexError signal: 'There is already a field ' , aField name ].
			  fields add: aField.
			  contents := contents copyWith: TextFieldContent new.
			  aField ]
]

{ #category : 'private' }
TextIndex >> answer: aQuery to: matches limit: anInteger [
	"In a weak index the garbage collector can take an object during the search."

	| keys scores isWhole |
	isWhole := true.
	keys := matches documents collect: [ :each |
			        | key |
			        key := documents at: each.
			        key ifNil: [ isWhole := false ].
			        key ].
	scores := matches scores.
	isWhole ifFalse: [
			| kept |
			kept := (1 to: keys size) select: [ :each | (keys at: each) isNotNil ].
			keys := kept collect: [ :each | keys at: each ].
			scores := kept collect: [ :each | scores at: each ] ].
	^ TextAnswer
		  index: self
		  query: aQuery
		  keys: keys
		  scores: scores
		  limit: anInteger
]

{ #category : 'private' }
TextIndex >> asBytes [

	^ mutex critical: [
			  | writer |
			  documents deadCount > 0 ifTrue: [ self compact ].
			  writer := TextIndexWriter new.
			  writer writeAll: fields do: [ :each |
					  writer
						  writeString: each name;
						  writeString: each analyzer signature ].
			  documents writeOn: writer.
			  contents do: [ :each | each write: documents last on: writer ].
			  writer contents ]
]

{ #category : 'searching' }
TextIndex >> bestHits: anInteger for: aQuestion [
	"Answer an array with the best anInteger hits, or all when there are fewer. They are the first ones of search:, in the same order and with the same scores. I leave out the documents that cannot be one of them, so I do not know how many there are in all: ask search: for this."

	| query hits |
	query := self queryOf: aQuestion.
	^ mutex critical: [
			  [ hits isNil ] whileTrue: [ hits := self hitsOf: (TextBestSearch best: anInteger for: query in: self newSearch) for: query ].
			  hits ]
]

{ #category : 'private' }
TextIndex >> checkFields: anArray [
	"anArray has the name of each field in a file, and the signature of its analyzer."

	| names |
	names := anArray collect: [ :each | each key ].
	names = (fields collect: [ :each | each name ] as: Array) ifFalse: [
		TextIndexFileError signal: ('The file has other fields: {1}' format: { (', ' join: names) }) ].
	fields with: anArray do: [ :field :each |
			field analyzer signature = each value ifFalse: [
					TextIndexFileError signal:
						('The file has other words in the field {1}, as its analyzer has changed. Read the objects again' format: { field name }) ] ]
]

{ #category : 'cleaning' }
TextIndex >> compact [
	"Give back the memory that the removed objects used, and what waits for the next ones. I do the first on my own when there are many. The two assignments follow each other, so that no process sees one without the other."

	mutex critical: [
			| numbers newContents newDocuments |
			self sweep.
			numbers := documents newNumbers.
			newContents := contents collect: [ :each | each renumbered: numbers ].
			newDocuments := documents renumbered: numbers.
			contents := newContents.
			documents := newDocuments ]
]

{ #category : 'private' }
TextIndex >> compactIfNeeded [
	"The work is in proportion to the number of changes that made it necessary: I look for lost objects only when the table of documents is full."

	documents isFull ifTrue: [ self sweep ].
	self hasManyDead ifTrue: [ self compact ]
]

{ #category : 'enumerating' }
TextIndex >> do: aBlock [
	"Evaluate aBlock with each object, in the order in which they were read."

	| keys |
	keys := OrderedCollection new.
	mutex critical: [ documents do: [ :each | keys add: each ] ].
	keys do: [ :key | (objectBlock value: key) ifNotNil: [ :object | aBlock value: object ] ]
]

{ #category : 'private' }
TextIndex >> explain: aQuery forKey: anObject [

	^ mutex critical: [
			  | number |
			  number := documents numberOf: anObject.
			  number = 0
				  ifTrue: [ nil ]
				  ifFalse: [ aQuery explain: number in: self newSearch ] ]
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock [
	"Add a field. aBlock answers the text of an object, or nil."

	^ self field: aSymbol of: aBlock weight: 1
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock analyzer: anAnalyzer [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: 1
		  analyzer: anAnalyzer
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock language: aString [
	"The words that say little are left out, and the forms of a word count as one."

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: 1
		  language: aString
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock weight: aNumber [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: aNumber
		  analyzer: TextAnalyzer plain
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock weight: aNumber analyzer: anAnalyzer [

	^ self addField: (TextIndexField
			   named: aSymbol
			   reader: aBlock
			   weight: aNumber
			   analyzer: anAnalyzer)
]

{ #category : 'fields' }
TextIndex >> field: aSymbol of: aBlock weight: aNumber language: aString [

	^ self
		  field: aSymbol
		  of: aBlock
		  weight: aNumber
		  analyzer: (TextAnalyzer language: aString)
]

{ #category : 'fields' }
TextIndex >> fieldNamed: aSymbol [

	^ fields detect: [ :each | each name = aSymbol ] ifNone: [ TextIndexError signal: 'There is no field ' , aSymbol asString ]
]

{ #category : 'fields' }
TextIndex >> fields [

	^ fields copy
]

{ #category : 'private' }
TextIndex >> hasManyDead [

	^ documents deadCount > (documents size // 4 + 100)
]

{ #category : 'private' }
TextIndex >> hitsOf: aBestSearch for: aQuery [
	"In a weak index the garbage collector can take an object during the search. Answer nil then: another document takes its place."

	^ Array new: aBestSearch documents size streamContents: [ :stream |
			  aBestSearch documents with: aBestSearch scores do: [ :document :score |
					  stream nextPut: (TextHit
							   index: self
							   query: aQuery
							   key: ((documents at: document) ifNil: [ ^ nil ])
							   score: score) ] ]
]

{ #category : 'testing' }
TextIndex >> includes: anObject [

	| key |
	key := keyBlock value: anObject.
	^ key isNotNil and: [ mutex critical: [ (documents numberOf: key) > 0 ] ]
]

{ #category : 'fields' }
TextIndex >> includesField: aSymbol [

	^ fields anySatisfy: [ :each | each name = aSymbol ]
]

{ #category : 'initialization' }
TextIndex >> initialize [

	super initialize.
	fields := OrderedCollection new.
	contents := #(  ).
	documents := TextDocumentTable new.
	keyBlock := objectBlock := [ :object | object ].
	parser := TextQueryParser new.
	ranking := TextBM25 new.
	timeLimit := 10 seconds.
	mutex := Mutex new
]

{ #category : 'testing' }
TextIndex >> isEmpty [

	^ self size = 0
]

{ #category : 'private' }
TextIndex >> maximumWaitingWords [
	"The words wait in memory, and nobody can search while they are written. This many take about a millisecond."

	^ 5000
]

{ #category : 'private' }
TextIndex >> needsTidying [
	"Tell whether compactIfNeeded has something to do."

	^ documents isFull or: [ self hasManyDead ]
]

{ #category : 'private' }
TextIndex >> newFileFor: aFileReference [
	"Answer where the bytes are until they take the place of aFileReference."

	^ aFileReference parent / (aFileReference basename , '.new')
]

{ #category : 'private' }
TextIndex >> newSearch [
	"The mutex is mine during the whole search."

	self sweep.
	^ (TextSearch
		   fields: fields
		   contents: contents
		   documents: documents
		   ranking: ranking)
		  timeLimit: timeLimit;
		  yourself
]

{ #category : 'private' }
TextIndex >> objectOfKey: anObject [

	^ objectBlock value: anObject
]

{ #category : 'storing' }
TextIndex >> openFrom: aFile [
	"Take what an index with the same fields wrote to aFile, in place of what I hold. No text is read. When the file cannot be used, a TextIndexFileError says why, and I stay as I was."

	| file new |
	documents isIdentity ifTrue: [ TextIndexError signal: 'An index of identity or a weak one cannot be opened from a file' ].
	file := aFile asFileReference.
	new := self newFileFor: file.
	(file exists not and: [ new exists ]) ifTrue: [ file := new ].
	self readFrom: (TextIndexReader on: (file binaryReadStreamDo: [ :stream | stream upToEnd ]))
]

{ #category : 'configuring' }
TextIndex >> parser [

	^ parser
]

{ #category : 'configuring' }
TextIndex >> parser: aParser [

	parser := aParser
]

{ #category : 'printing' }
TextIndex >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self size;
		nextPutAll: ' objects, '.
	fields do: [ :each | aStream nextPutAll: each name ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]

{ #category : 'private' }
TextIndex >> queryOf: aQuestion [

	^ aQuestion isString
		  ifTrue: [ parser parse: aQuestion fields: (fields collect: [ :each | each name ]) ]
		  ifFalse: [ aQuestion ]
]

{ #category : 'configuring' }
TextIndex >> ranking [

	^ ranking
]

{ #category : 'configuring' }
TextIndex >> ranking: aRanking [

	ranking := aRanking
]

{ #category : 'private' }
TextIndex >> read: anObject [
	"Answer an association with the key of anObject, and its words for each field."

	| key |
	fields ifEmpty: [ TextIndexError signal: 'An index needs a field before its first object' ].
	key := keyBlock value: anObject.
	key ifNil: [ TextIndexError signal: 'nil cannot be in an index' ].
	^ key -> (fields collect: [ :each | each wordsOf: anObject ] as: Array)
]

{ #category : 'private' }
TextIndex >> readFrom: aReader [

	| names newDocuments newContents |
	names := aReader readAll: [ aReader readString -> aReader readString ].
	self checkFields: names.
	newDocuments := TextDocumentTable new.
	newDocuments readFrom: aReader.
	newContents := names collect: [ :each |
			               TextFieldContent new
				               read: newDocuments last from: aReader;
				               yourself ].
	aReader readEnd.
	mutex critical: [
			contents := newContents.
			documents := newDocuments ]
]

{ #category : 'removing' }
TextIndex >> remove: anObject [

	^ self remove: anObject ifAbsent: [ NotFound signalFor: anObject ]
]

{ #category : 'removing' }
TextIndex >> remove: anObject ifAbsent: aBlock [

	^ (self removeKey: (keyBlock value: anObject))
		  ifTrue: [ anObject ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'removing' }
TextIndex >> removeAll [

	mutex critical: [
			| empty table |
			empty := contents collect: [ :each | TextFieldContent new ].
			table := documents class new
				         isIdentity: documents isIdentity;
				         yourself.
			contents := empty.
			documents := table ]
]

{ #category : 'removing' }
TextIndex >> removeKey: aKey [
	"Forget the object with that key, also when the object is gone. Without keyOf:objectOf: an object is its own key. Tell whether it was here."

	^ mutex critical: [
			  | number |
			  number := documents numberOf: aKey.
			  number = 0 ifFalse: [
					  [ self removeNumber: number ] valueUnpreemptively.
					  self compactIfNeeded ].
			  number > 0 ]
]

{ #category : 'private' }
TextIndex >> removeNumber: aNumber [

	contents do: [ :each | each remove: aNumber ].
	documents remove: aNumber
]

{ #category : 'storing' }
TextIndex >> saveTo: aFile [
	"Write what I know to aFile, a file reference or a path. The texts are not in it, but their words are. The bytes go to a new file first, which then takes the place of the old one: when something goes wrong in between, one of the two is whole. Others can search while the file is written."

	| file new bytes |
	documents isIdentity ifTrue: [
			TextIndexError signal:
				'An index of identity or a weak one cannot be saved: the objects in the file would be other objects. Make the index with keyOf:objectOf:' ].
	file := aFile asFileReference.
	new := self newFileFor: file.
	bytes := self asBytes.
	new ensureDelete.
	new binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ].
	file ensureDelete.
	new renameTo: file basename.
	^ aFile
]

{ #category : 'searching' }
TextIndex >> search: aQuestion [
	"aQuestion is a string or a TextQuery. Answer a TextAnswer, the best hits first."

	^ self search: aQuestion limit: nil
]

{ #category : 'searching' }
TextIndex >> search: aQuestion limit: anInteger [
	"Show at most anInteger hits."

	| query |
	query := self queryOf: aQuestion.
	^ mutex critical: [ self answer: query to: (query matchesIn: self newSearch) limit: anInteger ]
]

{ #category : 'initialization' }
TextIndex >> setDocuments: aTable [

	documents := aTable
]

{ #category : 'initialization' }
TextIndex >> setKeyOf: aBlock objectOf: anotherBlock [

	keyBlock := aBlock.
	objectBlock := anotherBlock
]

{ #category : 'accessing' }
TextIndex >> size [
	"Answer how many objects I hold."

	^ mutex critical: [
			  self sweep.
			  documents size ]
]

{ #category : 'private' }
TextIndex >> sweep [
	"Forget the objects that nobody else kept."

	[ documents sweep do: [ :number | contents do: [ :each | each remove: number ] ] ] valueUnpreemptively
]

{ #category : 'configuring' }
TextIndex >> timeLimit [

	^ timeLimit
]

{ #category : 'configuring' }
TextIndex >> timeLimit: aDuration [
	"After this time a question ends with a TextSearchTimeout, and so do the places and the excerpt of a hit. nil sets no limit."

	timeLimit := aDuration
]

{ #category : 'private' }
TextIndex >> write: words for: aKey [
	"Nobody can stop the process in the middle of this, which would leave a part of the words. The numbers of an object that is here already go away at the end."

	| old number |
	old := documents numberOf: aKey.
	number := documents add: aKey.
	contents with: words do: [ :content :some |
			content
				add: some as: number;
				accept: number ].
	old = 0 ifFalse: [ self removeNumber: old ].
	documents accept: number
]

{ #category : 'private' }
TextIndex >> writeAll: readings [
	"Each reading has the key of an object, and its words for each field. I tidy up at the same moments as when the objects come one by one, and other processes can run then."

	| rest |
	rest := readings readStream.
	[ rest atEnd ] whileFalse: [
			mutex critical: [
					[
						[
							| reading |
							reading := rest next.
							self write: reading value for: reading key.
							rest atEnd or: [ self needsTidying ] ] whileFalse ] valueUnpreemptively.
					self compactIfNeeded ] ]
]
