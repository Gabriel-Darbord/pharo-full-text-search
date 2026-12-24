"
I am a method that a `CodeSearch` finds by its selector and its source. A method that a class gets from a trait is found in the trait only.

```smalltalk
(CodeItem at: 'Set>>add:') method. ""Set>>#add:""
```
"
Class {
	#name : 'MethodItem',
	#superclass : 'CodeItem',
	#instVars : [
		'method'
	],
	#category : 'FullTextSearch-Tools-Code',
	#package : 'FullTextSearch-Tools',
	#tag : 'Code'
}

{ #category : 'instance creation' }
MethodItem class >> in: aClass at: aSymbol [
	"Answer nil when aClass has no method of its own with that selector."

	| method |
	method := aClass compiledMethodAt: aSymbol ifAbsent: [ ^ nil ].
	^ method origin == aClass ifTrue: [ self on: method ]
]

{ #category : 'instance creation' }
MethodItem class >> on: aCompiledMethod [

	^ self new setMethod: aCompiledMethod
]

{ #category : 'accessing' }
MethodItem class >> titleOf: aSymbol in: aClass [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aClass name;
				  nextPutAll: '>>';
				  nextPutAll: aSymbol ]
]

{ #category : 'showing' }
MethodItem >> browse [

	^ Smalltalk tools browser openOnClass: method methodClass selector: method selector
]

{ #category : 'accessing' }
MethodItem >> className [

	^ method methodClass instanceSide name
]

{ #category : 'accessing' }
MethodItem >> comment [
	"The comments of a method are in its source."

	^ ''
]

{ #category : 'accessing' }
MethodItem >> method [

	^ method
]

{ #category : 'accessing' }
MethodItem >> name [

	^ method selector
]

{ #category : 'accessing' }
MethodItem >> packageName [

	^ method package ifNil: [ '' ] ifNotNil: [ :package | package name asString ]
]

{ #category : 'initialization' }
MethodItem >> setMethod: aCompiledMethod [

	method := aCompiledMethod
]

{ #category : 'showing' }
MethodItem >> showIn: aCodePresenter [

	aCodePresenter
		withSyntaxHighlight;
		beForMethod: method;
		text: method sourceCode
]

{ #category : 'accessing' }
MethodItem >> source [

	^ method sourceCode
]

{ #category : 'accessing' }
MethodItem >> title [

	^ self class titleOf: method selector in: method methodClass
]
