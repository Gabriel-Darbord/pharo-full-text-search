"
I am a class or a trait that a `CodeSearch` finds by its name, its comment and its variables.

```smalltalk
(CodeItem at: 'Set') describedClass. ""Set""
```
"
Class {
	#name : 'ClassItem',
	#superclass : 'CodeItem',
	#instVars : [
		'class'
	],
	#category : 'FullTextSearch-Tools-Code',
	#package : 'FullTextSearch-Tools',
	#tag : 'Code'
}

{ #category : 'instance creation' }
ClassItem class >> on: aClass [

	^ self new setClass: aClass
]

{ #category : 'showing' }
ClassItem >> browse [

	^ Smalltalk tools browser openOnClass: class
]

{ #category : 'accessing' }
ClassItem >> className [

	^ class name
]

{ #category : 'accessing' }
ClassItem >> comment [
	"A class without a comment answers a text about that."

	^ class hasComment
		  ifTrue: [ class comment ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
ClassItem >> describedClass [

	^ class
]

{ #category : 'accessing' }
ClassItem >> name [

	^ class name
]

{ #category : 'accessing' }
ClassItem >> packageName [

	^ class package ifNil: [ '' ] ifNotNil: [ :package | package name asString ]
]

{ #category : 'initialization' }
ClassItem >> setClass: aClass [

	class := aClass
]

{ #category : 'showing' }
ClassItem >> showIn: aCodePresenter [
	"A comment is no code."

	aCodePresenter
		withoutSyntaxHighlight;
		text: class comment
]

{ #category : 'accessing' }
ClassItem >> source [
	"Answer the names of the variables."

	^ ' ' join: class instVarNames , class class instVarNames , class classVarNames
]

{ #category : 'accessing' }
ClassItem >> title [

	^ class name asString
]
