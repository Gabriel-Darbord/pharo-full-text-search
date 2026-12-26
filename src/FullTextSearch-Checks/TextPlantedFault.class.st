"
I put a method that is wrong on purpose in the place of a right one for a moment. A check has to find it. The right method is back at the end, whatever happens.

```smalltalk
(TextPlantedFault in: Color source: 'red ^ 0') during: [ (Color r: 1 g: 0 b: 0) red ]. ""0""
(Color r: 1 g: 0 b: 0) red. ""1.0""
```

behavior: the class that has the method.
selector: the name of the method.
method: the wrong one.
"
Class {
	#name : 'TextPlantedFault',
	#superclass : 'Object',
	#instVars : [
		'behavior',
		'selector',
		'method'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'instance creation' }
TextPlantedFault class >> in: aClass source: aString [
	"aClass has a method with the selector of aString."

	^ self new setClass: aClass source: aString
]

{ #category : 'evaluating' }
TextPlantedFault >> during: aBlock [
	"The package does not count as changed."

	| right |
	right := behavior compiledMethodAt: selector.
	^ [
		  behavior addSelectorSilently: selector withMethod: method.
		  aBlock value ] ensure: [ behavior addSelectorSilently: selector withMethod: right ]
]

{ #category : 'initialization' }
TextPlantedFault >> setClass: aClass source: aString [

	behavior := aClass.
	method := behavior compiler compile: aString.
	selector := method selector
]
