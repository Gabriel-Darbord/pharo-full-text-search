"
I find the files of the repository that the tests read: the programs of Snowball in `data`, the README and the pages in `docs`.

I look in the repositories that this package was loaded from, on disk or by Iceberg. When the files are elsewhere, say where the repository is:

```smalltalk
FullTextSearchFiles repositoryDirectory: 'some/path' asFileReference
```

I signal an error when I find nothing: a test without its files must not pass.
"
Class {
	#name : 'FullTextSearchFiles',
	#superclass : 'Object',
	#classInstVars : [
		'repositoryDirectory'
	],
	#category : 'FullTextSearch-Tests-Support',
	#package : 'FullTextSearch-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
FullTextSearchFiles class >> dataDirectory [

	^ self repositoryDirectory / 'data'
]

{ #category : 'private' }
FullTextSearchFiles class >> findRepositoryDirectory [

	self sourceDirectories do: [ :each |
			{
				each.
				each parent } do: [ :root | (root / 'data' / 'snowball') exists ifTrue: [ ^ root ] ] ].
	^ self error:
		  'No repository of this package has the directory data. Say where it is with FullTextSearchFiles class>>repositoryDirectory:.'
]

{ #category : 'accessing' }
FullTextSearchFiles class >> repositoryDirectory [

	^ repositoryDirectory ifNil: [ repositoryDirectory := self findRepositoryDirectory ]
]

{ #category : 'accessing' }
FullTextSearchFiles class >> repositoryDirectory: aFileReference [

	repositoryDirectory := aFileReference
]

{ #category : 'private' }
FullTextSearchFiles class >> sourceDirectories [
	"Answer the directories this package may have been loaded from: those of its Monticello repositories, then those of Iceberg."

	| repositories |
	repositories := self package mcWorkingCopy repositoryGroup repositories select: [ :each | each isKindOf: MCDirectoryRepository ].
	^ (repositories collect: [ :each | each directory asFileReference ]) , (IceRepository registry
		   select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		   thenCollect: [ :each | each location asFileReference ])
]
