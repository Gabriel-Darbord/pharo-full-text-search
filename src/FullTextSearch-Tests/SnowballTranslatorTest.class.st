Class {
	#name : 'SnowballTranslatorTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SnowballTranslatorTest >> sourceOf: aCommand [
	"Answer the source of the method for a forward command, without the selector and the blanks."

	^ self
		  sourceOf: aCommand
		  in:
		  'externals ( stem ) routines ( r ) integers ( i j ) booleans ( b ) strings ( s ) groupings ( v ) define v ''aeiou'' define stem as '
]

{ #category : 'running' }
SnowballTranslatorTest >> sourceOf: aCommand in: aHeader [

	| source |
	source := (SnowballTranslator translate: aHeader , aCommand named: 'test') methodSources at: #stem.
	^ ' ' join: (source lines allButFirst reject: [ :each | each isEmpty ])
]

{ #category : 'tests' }
SnowballTranslatorTest >> testAmong [

	| sources |
	sources := (SnowballTranslator
		            translate:
		            'externals ( stem ) define stem as ( [substring] among ( ''a'' ''b'' (delete) ''c'' (<-''x'') ''d'' (delete) ''e'' ) )'
		            named: 'test') methodSources.
	self assert: (sources at: #stemAmong1) equals: 'stemAmong1

	^ self among: 1 strings: #( #( ''a'' 1 ) #( ''b'' 1 ) #( ''c'' 2 ) #( ''d'' 1 ) #( ''e'' 3 ) )'
]

{ #category : 'tests' }
SnowballTranslatorTest >> testArithmetic [

	#( '$i = 3 + 4 * j' 'i := (3 + (4 * j)). ^ true' '$i -= 1' 'i := i - 1. ^ true' '$i >= limit' '^ i >= limit' '$(i + 1 < len)'
	   '^ (i + 1) < current size' '$(lenof ''ab'' == -2)' '^ ''ab'' size = 2 negated' ) pairsDo: [ :command :expected |
		self assert: (self sourceOf: command) equals: expected ]
]

{ #category : 'tests' }
SnowballTranslatorTest >> testBackward [

	self
		assert: (self sourceOf: 'backwards (''a'' or ''b'')')
		equals:
		'| cursor1 | limitBackward := cursor. cursor := limit. cursor1 := limit - cursor. ^ ((self readBack: ''a'') or: [ cursor := limit - cursor1. self readBack: ''b'' ]) and: [ cursor := limitBackward. true ]'
]

{ #category : 'tests' }
SnowballTranslatorTest >> testConnections [

	self assert: (self sourceOf: '(''a'' ''b'')') equals: '^ (self read: ''a'') and: [ self read: ''b'' ]'.
	self
		assert: (self sourceOf: '(''a'' or ''b'')')
		equals: '| cursor1 | cursor1 := cursor. ^ (self read: ''a'') or: [ cursor := cursor1. self read: ''b'' ]'.
	self
		assert: (self sourceOf: '(''a'' and ''b'')')
		equals: '| cursor1 | cursor1 := cursor. ^ (self read: ''a'') and: [ cursor := cursor1. self read: ''b'' ]'
]

{ #category : 'tests' }
SnowballTranslatorTest >> testErrors [

	#( 'define x as next' 1 'externals ( stem )
define stem as (
reverse next )' 3 'externals ( stem )
define stem as foo' 2 'externals ( stem ) define stem as ''abc' 1 '/* no end' 1 'externals ( stem ) define stem as ( next'
	   1 'externals ( stem ) define stem as $x = 1' 1 ) pairsDo: [ :program :line |
			self
				should: [ SnowballTranslator translate: program named: 'test' ]
				raise: SnowballSyntaxError
				withExceptionDo: [ :error | self assert: program -> error line equals: program -> line ] ]
]

{ #category : 'tests' }
SnowballTranslatorTest >> testNames [

	#( 'Step_1a' #routines 'step1a' 'EN' #integers 'en' 'cursor' #integers 'cursorValue' 'next' #routines 'nextRoutine' 'slice'
	   #groupings 'sliceLetters' 'v_WXY' #groupings 'vWXY' ) groupsOf: 3 atATimeDo: [ :name :kind :expected |
			self
				assert: ((SnowballName named: name kind: kind)
						 avoid: #(  );
						 pharoName)
				equals: expected ]
]

{ #category : 'tests' }
SnowballTranslatorTest >> testSimpleCommands [

	#( '''ab''' '^ self read: ''ab''' 'next' '^ self next' 'v' '^ self readIn: self v' 'non v' '^ self readNotIn: self v'
	   'goto v' '^ self goToIn: self v' 'gopast non v' '^ self goPastNotIn: self v' 'hop 2' '^ self hop: 2' 'setmark i' 'i := cursor. ^ true'
	   'tomark i' '^ self moveTo: i' 'atmark i' '^ cursor = i' 'set b' 'b := true. ^ true' 'b' '^ b' '[' 'sliceStart := cursor. ^ true'
	   '-> s' 's := self slice. ^ true' '<- ''x''' 'self replaceSlice: ''x''. ^ true' 'insert s' 'self insert: s. ^ true'
	   'r' '^ self r' ) pairsDo: [ :command :expected | self assert: (self sourceOf: command) equals: expected ]
]

{ #category : 'tests' }
SnowballTranslatorTest >> testStrings [
	"A string can name characters, and a comment can be of two kinds."

	self
		assert: (self
				 sourceOf: ' /* one */ ''{o"}{U+E9}{''}{{}'' // two'
				 in: 'stringescapes {} stringdef o" ''{U+F6}'' externals ( stem ) define stem as')
		equals: (String streamContents: [ :stream |
				 stream << '^ self read: ''' << (String with: 16rF6 asCharacter with: 16rE9 asCharacter) << '''''{''' ])
]
