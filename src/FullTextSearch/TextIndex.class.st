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

contents: a `TextFieldContent` for each field.
documents: a `TextDocumentTable` with the objects or their keys.
mutex: one process at a time changes me or searches in me. The texts are read outside of it.
"
Class {
	#name : 'TextIndex',
	#superclass : 'TextAbstractIndex',
	#instVars : [
		'contents',
		'documents'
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
TextIndex class >> weak [
	"Answer an index that does not keep its objects alive."

	^ self new setDocuments: TextWeakDocumentTable new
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

{ #category : 'storing' }
TextIndex >> asDiskIndexOn: aFolder [
	"Answer a TextDiskIndex in aFolder, a file reference or a path, with what I know. It is open to write, and the first commit is done. No text is read. I stay as I am."

	| index isDone |
	isDone := false.
	index := TextDiskIndex keyOf: keyBlock objectOf: objectBlock.
	self giveSettingsTo: index.
	index openOn: aFolder.
	^ [
		  index isEmpty ifFalse: [ TextIndexError signal: 'There is an index in this folder already. Open it, and use importFrom:' ].
		  index importFrom: self.
		  isDone := true.
		  index ] ensure: [ isDone ifFalse: [ index close ] ]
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

{ #category : 'private' }
TextIndex >> giveDocumentsTo: aDiskWriter [

	documents isIdentity ifTrue: [
		TextIndexError signal: 'An index of identity or a weak one cannot be put on a disk: the objects there would be other objects' ].
	mutex critical: [ aDiskWriter addDocuments: documents contents: contents ]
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

{ #category : 'initialization' }
TextIndex >> initialize [

	super initialize.
	contents := #(  ).
	documents := TextDocumentTable new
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
