"
I am a class or a method of the image, as a `CodeSearch` finds it.

```smalltalk
| item |
item := CodeItem at: 'OrderedCollection class>>new:'.
item title. ""'OrderedCollection class>>new:'""
item packageName. ""'Collections-Sequenceable'""
CodeItem at: 'NoSuchClass>>new'. ""nil""
```

A search keeps my key only, which is my title, and asks for the item when somebody wants it. So it keeps no removed method alive, and shows the code as it is now.
"
Class {
	#name : 'CodeItem',
	#superclass : 'Object',
	#category : 'FullTextSearch-Tools-Code',
	#package : 'FullTextSearch-Tools',
	#tag : 'Code'
}

{ #category : 'instance creation' }
CodeItem class >> at: aString [
	"Answer the item with that title, or nil when it is not in the image any more."

	| index class |
	index := aString indexOfSubCollection: '>>'.
	index = 0 ifTrue: [ ^ (self classNamed: aString) ifNotNil: [ :found | ClassItem on: found ] ].
	class := self classNamed: (aString first: index - 1).
	^ class ifNotNil: [ MethodItem in: class at: (aString allButFirst: index + 1) asSymbol ]
]

{ #category : 'private' }
CodeItem class >> classNamed: aString [
	"The class side of a class has a name in two words."

	| word class |
	word := aString copyUpTo: Character space.
	class := self environment at: word asSymbol ifAbsent: [ ^ nil ].
	(class isBehavior and: [ class originalName = word ]) ifFalse: [ ^ nil ].
	^ word size = aString size
		  ifTrue: [ class ]
		  ifFalse: [ class classSide ]
]

{ #category : 'comparing' }
CodeItem >> = anObject [

	^ self species = anObject species and: [ self title = anObject title ]
]

{ #category : 'showing' }
CodeItem >> browse [
	"Open the browser on me."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CodeItem >> className [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CodeItem >> comment [

	^ self subclassResponsibility
]

{ #category : 'comparing' }
CodeItem >> hash [

	^ self title hash
]

{ #category : 'accessing' }
CodeItem >> name [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CodeItem >> packageName [

	^ self subclassResponsibility
]

{ #category : 'printing' }
CodeItem >> printOn: aStream [

	aStream nextPutAll: self title
]

{ #category : 'showing' }
CodeItem >> showIn: aCodePresenter [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CodeItem >> source [
	"Answer the text that is searched."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CodeItem >> title [
	"Answer a name that CodeItem class>>at: understands."

	^ self subclassResponsibility
]
