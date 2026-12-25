"
I add up the time, the memory and the garbage collections of the stages of some work that is done many times, and show the mean of each.

```smalltalk
| stages |
stages := TextStageTimes new.
100 timesRepeat: [
	| array |
	stages next.
	array := stages of: 'make' do: [ Array new: 10000 ].
	stages of: 'fill' do: [ array atAllPut: 0 ] ].
stages report
```

The clock of some systems goes in steps of a millisecond. The mean of many short times is right all the same, but a single one says nothing.

names: the stages, in the order in which they came first.
sums: for each name, an array with the microseconds, the bytes that were allocated, and the milliseconds in the garbage collector.
count: how many times the work was done.
"
Class {
	#name : 'TextStageTimes',
	#superclass : 'Object',
	#instVars : [
		'names',
		'sums',
		'count'
	],
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'initialization' }
TextStageTimes >> initialize [

	super initialize.
	names := OrderedCollection new.
	sums := Dictionary new.
	count := 0
]

{ #category : 'measuring' }
TextStageTimes >> next [
	"The work starts once more."

	count := count + 1
]

{ #category : 'private' }
TextStageTimes >> numbers [
	"The parameters 8 and 10 of the virtual machine are the milliseconds of its two garbage collectors, and 34 is how many bytes were allocated."

	| vm |
	vm := Smalltalk vm.
	^ {
		  Time microsecondClockValue.
		  (vm parameterAt: 34).
		  ((vm parameterAt: 8) + (vm parameterAt: 10)) }
]

{ #category : 'measuring' }
TextStageTimes >> of: aString do: aBlock [
	"Answer what aBlock answers."

	| before value after sum |
	before := self numbers.
	value := aBlock value.
	after := self numbers.
	sum := sums at: aString ifAbsentPut: [
			       names add: aString.
			       Array new: 3 withAll: 0 ].
	1 to: 3 do: [ :index | sum at: index put: (sum at: index) + (after at: index) - (before at: index) ].
	^ value
]

{ #category : 'accessing' }
TextStageTimes >> report [
	"Answer a line for each stage, with its means."

	^ String streamContents: [ :stream |
			  names
				  do: [ :name |
						  | sum |
						  sum := sums at: name.
						  stream << ('{1}: {2} ms, {3} KB, {4} ms in the garbage collector' format: {
								   name.
								   (sum first / count / 1000 printShowingDecimalPlaces: 3).
								   (sum second / count / 1024 printShowingDecimalPlaces: 1).
								   (sum third / count printShowingDecimalPlaces: 3) }) ]
				  separatedBy: [ stream cr ] ]
]
