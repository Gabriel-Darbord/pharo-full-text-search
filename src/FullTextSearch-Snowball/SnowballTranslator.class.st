"
I translate a program in the Snowball language to the methods of a subclass of `SnowballStemmer`. Snowball is the small language in which the algorithms for stems are written: https://snowballstem.org/compiler/snowman.html.

```smalltalk
| translator |
translator := SnowballTranslator translate: 'externals ( stem ) define stem as ( [''s''] delete )' named: 'demo'.
translator methodSources at: #stem.
```

I read the program once, from left to right, and write the code of a command as soon as I have read it, as a `SnowballCode`. Each routine becomes a method that answers true or false, for the signal of Snowball. The branches are messages such as `and:` that the compiler of Pharo writes in line, so there is no block and no exception when an algorithm runs. Each grouping, and each list of strings in an `among`, becomes a method that makes its table when it is first needed.

I do not read the parts of the language that no algorithm of Snowball 3.2.1 uses: `reverse`, `$` before the name of a string, `=` on strings, `=>`, `get`, `hex`, `decimal`, `?`, and commands before the first string of an `among`. I signal a `SnowballSyntaxError` for them.

name: the name of the program.
scanner: the tokens that are left.
names: a SnowballName for each declared name.
isBackward: the direction of the commands that I read now.
routine: the SnowballName of the routine that I read now.
temporaries: the temporary variables of its method.
pendingAmong: the number of a `substring` that waits for its `among`.
tableCount: how many tables the program needs so far.
routineSources, tableSources: the methods, by selector.
"
Class {
	#name : 'SnowballTranslator',
	#superclass : 'Object',
	#instVars : [
		'name',
		'scanner',
		'names',
		'isBackward',
		'temporaries',
		'pendingAmong',
		'tableCount',
		'routineSources',
		'tableSources',
		'routine'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'accessing' }
SnowballTranslator class >> commands [
	"Answer the message that reads the rest of each command. Those that stand for themselves are in simpleCommands."

	^ {
		  ('(' -> #readBrackets).
		  ('among' -> #readAmong).
		  ('substring' -> #readSubstring).
		  ('do' -> #readDo).
		  ('try' -> #readTry).
		  ('test' -> #readTest).
		  ('not' -> #readNot).
		  ('fail' -> #readFail).
		  ('repeat' -> #readRepeat).
		  ('atleast' -> #readAtLeast).
		  ('loop' -> #readLoop).
		  ('goto' -> #readGoto).
		  ('gopast' -> #readGopast).
		  ('non' -> #readNon).
		  ('backwards' -> #readBackwards).
		  ('setlimit' -> #readSetLimit).
		  ('hop' -> #readHop).
		  ('tomark' -> #readToMark).
		  ('atmark' -> #readAtMark).
		  ('setmark' -> #readSetMark).
		  ('set' -> #readSet).
		  ('unset' -> #readUnset).
		  ('$' -> #readArithmetic).
		  ('->' -> #readSliceTo).
		  ('<-' -> #readReplace).
		  ('insert' -> #readInsert).
		  ('<+' -> #readInsert).
		  ('attach' -> #readAttach) } asDictionary
]

{ #category : 'accessing' }
SnowballTranslator class >> comparisons [

	^ {
		  ('==' -> ' = ').
		  ('!=' -> ' ~= ').
		  ('<' -> ' < ').
		  ('<=' -> ' <= ').
		  ('>' -> ' > ').
		  ('>=' -> ' >= ') } asDictionary
]

{ #category : 'accessing' }
SnowballTranslator class >> operators [
	"Snowball rounds a quotient towards zero."

	^ {
		  ('+' -> ' + ').
		  ('-' -> ' - ').
		  ('*' -> ' * ').
		  ('/' -> ' quo: ') } asDictionary
]

{ #category : 'accessing' }
SnowballTranslator class >> simpleCommands [
	"Answer the code of the commands without an argument, forward and backward. A code is a statement when it always signals true."

	^ {
		  ('next' -> {
			   (SnowballCode test: 'self next').
			   (SnowballCode test: 'self back') }).
		  ('atlimit' -> {
			   (SnowballCode test: 'cursor >= limit').
			   (SnowballCode test: 'cursor <= limitBackward') }).
		  ('tolimit' -> {
			   (SnowballCode statement: 'cursor := limit').
			   (SnowballCode statement: 'cursor := limitBackward') }).
		  ('[' -> {
			   (SnowballCode statement: 'sliceStart := cursor').
			   (SnowballCode statement: 'sliceEnd := cursor') }).
		  (']' -> {
			   (SnowballCode statement: 'sliceEnd := cursor').
			   (SnowballCode statement: 'sliceStart := cursor') }).
		  ('delete' -> {
			   (SnowballCode statement: 'self replaceSlice: ''''').
			   (SnowballCode statement: 'self replaceSlice: ''''') }).
		  ('true' -> {
			   SnowballCode nothing.
			   SnowballCode nothing }).
		  ('false' -> {
			   SnowballCode failure.
			   SnowballCode failure }) } asDictionary
]

{ #category : 'instance creation' }
SnowballTranslator class >> translate: aProgram named: aString [
	"Answer a translator that has read the whole program."

	^ self new
		  setName: aString program: aProgram;
		  translate;
		  yourself
]

{ #category : 'amongs' }
SnowballTranslator >> amongSelector [

	^ (routine pharoName , pendingAmong capitalized) asSymbol
]

{ #category : 'amongs' }
SnowballTranslator >> choose: found from: actions strings: strings [
	"found is the temporary variable with the number of the action to do."

	(actions size = 1 and: [ strings allSatisfy: [ :each | each second = 1 ] ]) ifTrue: [ ^ actions first ].
	^ (1 to: actions size) reversed
		  inject: SnowballCode nothing
		  into: [ :rest :index | (self when: found is: index do: (actions at: index)) then: rest ]
]

{ #category : 'commands' }
SnowballTranslator >> codeOfName: aName [

	aName isInteger ifTrue: [ self signal: 'An integer is no command' ].
	aName isString ifTrue: [ ^ self readingOf: aName pharoName ].
	aName isGrouping ifTrue: [ ^ self moving: #( 'readIn:' 'readBackIn:' ) with: aName ].
	^ SnowballCode test: (aName isBoolean
			   ifTrue: [ aName pharoName ]
			   ifFalse: [ 'self ' , aName pharoName ])
]

{ #category : 'declarations' }
SnowballTranslator >> declare: aString kind: aKind [

	| declared |
	declared := SnowballName named: aString kind: aKind.
	declared avoid: (names values collect: [ :each | each pharoName ] as: Set).
	names at: aString put: declared
]

{ #category : 'private' }
SnowballTranslator >> expect: aString [

	| token |
	token := scanner next.
	(token is: aString) ifFalse: [
		self signal: (String streamContents: [ :stream | stream << 'Expected ' << aString << ' but found ' << token value asString ]) ]
]

{ #category : 'initialization' }
SnowballTranslator >> initialize [

	super initialize.
	names := Dictionary new.
	isBackward := false.
	tableCount := 0.
	routineSources := OrderedDictionary new.
	tableSources := OrderedDictionary new
]

{ #category : 'private' }
SnowballTranslator >> initializeSource [

	| variables |
	variables := (names values select: [ :each | each isVariable ]) sorted: #pharoName ascending.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'initialize';
				  cr;
				  cr;
				  tab;
				  nextPutAll: 'super initialize'.
			  variables do: [ :each |
					  stream
						  nextPut: $.;
						  space;
						  nextPutAll: each pharoName;
						  nextPutAll: ' := ';
						  nextPutAll: each initialValue ] ]
]

{ #category : 'commands' }
SnowballTranslator >> join: commands with: connector [
	"Each command starts at the same place."

	| cursor joined |
	cursor := self newTemporary: 'cursor'.
	joined := commands last.
	commands allButLast reverseDo: [ :each |
			| next |
			next := (self restore: cursor) then: joined.
			joined := connector = 'and'
				          ifTrue: [ each then: next ]
				          ifFalse: [ each else: next ] ].
	^ (self save: cursor) then: joined
]

{ #category : 'accessing' }
SnowballTranslator >> methodSources [
	"Answer the sources of the methods by selector: those of the routines, of the tables, and initialize."

	^ OrderedDictionary new
		  addAll: routineSources;
		  addAll: tableSources;
		  at: #initialize put: self initializeSource;
		  yourself
]

{ #category : 'private' }
SnowballTranslator >> moving: selectors with: aName [
	"The first selector is for forward, the second one for backward."

	^ SnowballCode test: (String streamContents: [ :stream |
				   stream << 'self ' << (isBackward
					    ifTrue: [ selectors second ]
					    ifFalse: [ selectors first ]) << ' self ' << aName pharoName ])
]

{ #category : 'accessing' }
SnowballTranslator >> name [

	^ name
]

{ #category : 'private' }
SnowballTranslator >> nameAt: aString [

	^ names at: aString ifAbsent: [ self signal: aString , ' is not declared' ]
]

{ #category : 'private' }
SnowballTranslator >> newTable [

	^ tableCount := tableCount + 1
]

{ #category : 'private' }
SnowballTranslator >> newTemporary: aString [

	| count |
	count := temporaries count: [ :each | each beginsWith: aString ].
	^ temporaries add: aString , (count + 1) asString
]

{ #category : 'amongs' }
SnowballTranslator >> number: waiting with: anInteger into: strings [

	waiting do: [ :each |
			strings add: {
					each first.
					anInteger } , each allButFirst ]
]

{ #category : 'amongs' }
SnowballTranslator >> numberOf: aCode in: actions [
	"The same action written twice counts as one."

	| index |
	index := actions findFirst: [ :each | each source = aCode source ].
	index > 0 ifTrue: [ ^ index ].
	actions add: aCode.
	^ actions size
]

{ #category : 'amongs' }
SnowballTranslator >> readAmong [
	"Without a substring before it, an among looks for its strings itself."

	| search found strings actions selector |
	search := pendingAmong ifNil: [ self readSubstring ] ifNotNil: [ SnowballCode nothing ].
	found := pendingAmong.
	selector := self amongSelector.
	pendingAmong := nil.
	strings := OrderedCollection new.
	actions := OrderedCollection new.
	self readAmongStrings: strings actions: actions.
	tableSources at: selector put: (self sourceOfAmong: selector strings: strings).
	^ search then: (self choose: found from: actions strings: strings)
]

{ #category : 'amongs' }
SnowballTranslator >> readAmongStrings: strings actions: actions [
	"Fill strings with an array for each string: the string, the number of its action, and maybe the selector of its condition. An action follows the strings that it is for. The strings after the last action have none."

	| waiting |
	self expect: '('.
	waiting := OrderedCollection new.
	[ scanner peek is: ')' ] whileFalse: [
			| token |
			token := scanner next.
			token isString
				ifTrue: [ waiting add: { token value } ]
				ifFalse: [
						token isName
							ifTrue: [
									waiting add: {
											waiting removeLast first.
											(self nameAt: token value) selector } ]
							ifFalse: [
									((token is: '(') and: [ waiting isNotEmpty ]) ifFalse: [ self signalUnexpected: token ].
									self number: waiting with: (self numberOf: self readBrackets in: actions) into: strings.
									waiting removeAll ] ] ].
	scanner next.
	self number: waiting with: actions size + 1 into: strings
]

{ #category : 'commands' }
SnowballTranslator >> readArithmetic [

	| variable operator |
	(scanner peek is: '(') ifTrue: [
			scanner next.
			^ self readComparison ].
	variable := self nameAt: self readName.
	variable isInteger ifFalse: [ self signal: 'Commands on a string variable are not translated' ].
	operator := scanner next value.
	(self class comparisons includesKey: operator) ifTrue: [
		^ SnowballCode test: variable pharoName , (self class comparisons at: operator) , self readExpression ].
	operator = '=' ifTrue: [
		^ SnowballCode statement: (String streamContents: [ :stream | stream << variable pharoName << ' := ' << self readExpression ]) ].
	(#( '+=' '-=' '*=' '/=' ) includes: operator) ifFalse: [ self signal: 'Cannot read ' , operator asString ].
	^ SnowballCode statement: (String streamContents: [ :stream | stream << variable pharoName << ' := ' << variable pharoName ])
		  , (self class operators at: operator first asString) , self readExpression
]

{ #category : 'commands' }
SnowballTranslator >> readAtLeast [

	| cursor count minimum |
	cursor := self newTemporary: 'cursor'.
	count := self newTemporary: 'count'.
	minimum := self readExpression.
	^ ((SnowballCode
		    statements: {
				    (String streamContents: [ :stream | stream << count << ' := ' << minimum ]).
				    (String streamContents: [ :stream |
					     stream << '[ ' << ((self save: cursor) then: self readCommand) body << ' ] whileTrue: [ ' << count << ' := ' << count
					     << ' - 1 ]' ]) }
		    test: nil) then: (self restore: cursor)) then: (SnowballCode test: count , ' <= 0')
]

{ #category : 'commands' }
SnowballTranslator >> readAtMark [

	^ SnowballCode test: 'cursor = ' , self readExpression
]

{ #category : 'commands' }
SnowballTranslator >> readAttach [

	^ SnowballCode statement: (isBackward
			   ifTrue: [ 'self insert: ' ]
			   ifFalse: [ 'self attach: ' ]) , self readStringExpression
]

{ #category : 'declarations' }
SnowballTranslator >> readBackwardMode [

	self expect: '('.
	isBackward := true.
	[ scanner peek is: ')' ] whileFalse: [ self readDeclaration ].
	scanner next.
	isBackward := false
]

{ #category : 'commands' }
SnowballTranslator >> readBackwards [

	| command |
	isBackward := true.
	command := self readCommand.
	isBackward := false.
	^ ((SnowballCode statements: #( 'limitBackward := cursor' 'cursor := limit' ) test: nil) then: command) then:
		  (SnowballCode statement: 'cursor := limitBackward')
]

{ #category : 'commands' }
SnowballTranslator >> readBrackets [

	| commands |
	commands := OrderedCollection new.
	[ scanner peek is: ')' ] whileFalse: [ commands add: self readCommands ].
	scanner next.
	^ commands reversed inject: SnowballCode nothing into: [ :rest :each | each then: rest ]
]

{ #category : 'commands' }
SnowballTranslator >> readCommand [

	| token |
	token := scanner next.
	token isString ifTrue: [ ^ self readingOf: token value printString ].
	(names includesKey: token value) ifTrue: [ ^ self codeOfName: (names at: token value) ].
	self class simpleCommands at: token value ifPresent: [ :codes |
			^ isBackward
				  ifTrue: [ codes second ]
				  ifFalse: [ codes first ] ].
	^ self perform: (self class commands at: token value ifAbsent: [ self signalUnexpected: token ])
]

{ #category : 'commands' }
SnowballTranslator >> readCommands [
	"Read a command, and those that and or or join to it. The two have the same strength, and count from left to right."

	| command |
	command := self readCommand.
	[ (scanner peek is: 'and') or: [ scanner peek is: 'or' ] ] whileTrue: [ command := self readConnectionFrom: command ].
	^ command
]

{ #category : 'commands' }
SnowballTranslator >> readComparison [

	| left operator right |
	left := self readExpression.
	operator := scanner next value.
	right := self readExpression.
	self expect: ')'.
	^ SnowballCode test:
		  left , (self class comparisons at: operator ifAbsent: [ self signal: 'Cannot read ' , operator asString ]) , right
]

{ #category : 'commands' }
SnowballTranslator >> readConnectionFrom: aCode [

	| commands connector |
	commands := OrderedCollection with: aCode.
	connector := scanner peek value.
	[ scanner peek is: connector ] whileTrue: [
			scanner next.
			commands add: self readCommand ].
	^ self join: commands with: connector
]

{ #category : 'declarations' }
SnowballTranslator >> readDeclaration [

	| token |
	token := scanner next.
	(SnowballName kinds includes: token value) ifTrue: [ ^ self readNames: token value asSymbol ].
	(token is: 'define') ifTrue: [ ^ self readDefinition ].
	(token is: 'backwardmode') ifTrue: [ ^ self readBackwardMode ].
	self signalUnexpected: token
]

{ #category : 'declarations' }
SnowballTranslator >> readDefinition [

	routine := self nameAt: self readName.
	routine isGrouping ifTrue: [ ^ self readGrouping: routine ].
	self expect: 'as'.
	temporaries := OrderedCollection new.
	pendingAmong := nil.
	routineSources at: routine selector put: (self sourceOf: self readCommands)
]

{ #category : 'commands' }
SnowballTranslator >> readDo [

	| cursor |
	cursor := self newTemporary: 'cursor'.
	^ ((self save: cursor) then: self readCommand withoutSignal) then: (self restore: cursor)
]

{ #category : 'expressions' }
SnowballTranslator >> readExpression [
	"Read an arithmetic expression, and answer the source of it."

	| source |
	source := self readTerm.
	[ (scanner peek is: '+') or: [ scanner peek is: '-' ] ] whileTrue: [
			source := String streamContents: [ :stream |
				          stream << '(' << source << (self class operators at: scanner next value) << self readTerm << ')' ] ].
	^ source
]

{ #category : 'expressions' }
SnowballTranslator >> readFactor [

	| token |
	token := scanner next.
	token isNumber ifTrue: [ ^ token value asString ].
	(token is: '-') ifTrue: [ ^ self readFactor , ' negated' ].
	(token is: '(') ifTrue: [
			| source |
			source := self readExpression.
			self expect: ')'.
			^ source ].
	(token is: 'cursor') ifTrue: [ ^ 'cursor' ].
	(token is: 'limit') ifTrue: [
			^ isBackward
				  ifTrue: [ 'limitBackward' ]
				  ifFalse: [ 'limit' ] ].
	((token is: 'len') or: [ token is: 'size' ]) ifTrue: [ ^ 'current size' ].
	((token is: 'lenof') or: [ token is: 'sizeof' ]) ifTrue: [ ^ self readStringExpression , ' size' ].
	(names includesKey: token value) ifFalse: [ self signalUnexpected: token ].
	^ (names at: token value) pharoName
]

{ #category : 'commands' }
SnowballTranslator >> readFail [

	^ self readCommand withoutSignal then: SnowballCode failure
]

{ #category : 'commands' }
SnowballTranslator >> readGo: selectors not: otherSelectors [
	"A search for a grouping has its own message. Answer nil when something else comes."

	| token |
	token := scanner peek.
	(token is: 'non') ifTrue: [
			scanner next.
			^ self readNon: otherSelectors ].
	(token isName and: [ (names includesKey: token value) and: [ (names at: token value) isGrouping ] ]) ifFalse: [ ^ nil ].
	scanner next.
	^ self moving: selectors with: (names at: token value)
]

{ #category : 'commands' }
SnowballTranslator >> readGopast [

	^ (self readGo: #( 'goPastIn:' 'goBackPastIn:' ) not: #( 'goPastNotIn:' 'goBackPastNotIn:' )) ifNil: [ self readSearch: false ]
]

{ #category : 'commands' }
SnowballTranslator >> readGoto [

	^ (self readGo: #( 'goToIn:' 'goBackToIn:' ) not: #( 'goToNotIn:' 'goBackToNotIn:' )) ifNil: [ self readSearch: true ]
]

{ #category : 'declarations' }
SnowballTranslator >> readGrouping: aName [

	| characters |
	characters := self readGroupingPart.
	[ (scanner peek is: '+') or: [ scanner peek is: '-' ] ] whileTrue: [
			characters := (scanner next is: '+')
				              ifTrue: [ characters , self readGroupingPart ]
				              ifFalse: [ characters copyWithoutAll: self readGroupingPart ] ].
	aName characters: characters.
	tableSources at: aName selector put: (String streamContents: [ :stream |
				 stream
					 nextPutAll: aName pharoName;
					 cr;
					 cr;
					 tab;
					 nextPutAll: '^ self grouping: ';
					 print: self newTable;
					 nextPutAll: ' characters: ';
					 print: characters ])
]

{ #category : 'declarations' }
SnowballTranslator >> readGroupingPart [

	| token |
	token := scanner next.
	^ token isString
		  ifTrue: [ token value ]
		  ifFalse: [ (self nameAt: token value) characters ]
]

{ #category : 'commands' }
SnowballTranslator >> readHop [

	^ SnowballCode test: (isBackward
			   ifTrue: [ 'self hopBack: ' ]
			   ifFalse: [ 'self hop: ' ]) , self readExpression
]

{ #category : 'commands' }
SnowballTranslator >> readInsert [
	"The cursor ends after the new text in the direction of the reading. That is before the new text when the reading is backward."

	^ SnowballCode statement: (isBackward
			   ifTrue: [ 'self attach: ' ]
			   ifFalse: [ 'self insert: ' ]) , self readStringExpression
]

{ #category : 'commands' }
SnowballTranslator >> readLoop [

	| count times |
	count := self newTemporary: 'count'.
	times := self readExpression.
	^ SnowballCode
		  statements: {
				  (String streamContents: [ :stream | stream << count << ' := ' << times ]).
				  (String streamContents: [ :stream |
					   stream << '[ ' << count << ' > 0 and: [ ' << self readCommand body << ' ] ] whileTrue: [ ' << count << ' := ' << count
					   << ' - 1 ]' ]) }
		  test: count , ' <= 0'
]

{ #category : 'private' }
SnowballTranslator >> readName [

	| token |
	token := scanner next.
	token isName ifFalse: [ self signalUnexpected: token ].
	^ token value
]

{ #category : 'declarations' }
SnowballTranslator >> readNames: aKind [

	self expect: '('.
	[ scanner peek is: ')' ] whileFalse: [ self declare: self readName kind: aKind ].
	scanner next
]

{ #category : 'commands' }
SnowballTranslator >> readNon [

	^ self readNon: #( 'readNotIn:' 'readBackNotIn:' )
]

{ #category : 'commands' }
SnowballTranslator >> readNon: selectors [

	(scanner peek is: '-') ifTrue: [ scanner next ].
	^ self moving: selectors with: (self nameAt: self readName)
]

{ #category : 'commands' }
SnowballTranslator >> readNot [

	| cursor command |
	cursor := self newTemporary: 'cursor'.
	command := self readCommand.
	command alwaysSucceeds ifTrue: [ ^ SnowballCode failure ].
	^ ((self save: cursor) then:
		   (SnowballCode
			    statements: command statements
			    test: (String streamContents: [ :stream | stream << '(' << command test << ') not' ]))) then: (self restore: cursor)
]

{ #category : 'commands' }
SnowballTranslator >> readRepeat [

	| cursor |
	cursor := self newTemporary: 'cursor'.
	^ (SnowballCode statement:
		   (String streamContents: [ :stream | stream << '[ ' << ((self save: cursor) then: self readCommand) body << ' ] whileTrue' ]))
		  then: (self restore: cursor)
]

{ #category : 'commands' }
SnowballTranslator >> readReplace [

	^ SnowballCode statement: 'self replaceSlice: ' , self readStringExpression
]

{ #category : 'commands' }
SnowballTranslator >> readSearch: aBoolean [
	"Try the command at each place until it signals true. When aBoolean is true, the cursor goes back to the start of what was found."

	| cursor found attempt command |
	cursor := self newTemporary: 'cursor'.
	found := self newTemporary: 'found'.
	command := self readCommand.
	attempt := (self save: cursor) then: (SnowballCode
			            statements: command statements
			            test: (String streamContents: [ :stream | stream << found << ' := ' << (command test ifNil: [ 'true' ]) ])).
	attempt := attempt else: ((self restore: cursor) then: (SnowballCode test: (isBackward
					              ifTrue: [ 'cursor <= limitBackward' ]
					              ifFalse: [ 'cursor >= limit' ]))).
	^ (SnowballCode
		   statements: { (String streamContents: [ :stream |
					    stream << '[ ' << attempt body << ' ] whileFalse: [ cursor := cursor ' << (isBackward
						     ifTrue: [ '- 1 ]' ]
						     ifFalse: [ '+ 1 ]' ]) ]) }
		   test: found) then: (aBoolean
			   ifTrue: [ self restore: cursor ]
			   ifFalse: [ SnowballCode nothing ])
]

{ #category : 'commands' }
SnowballTranslator >> readSet [

	^ SnowballCode statement: (self nameAt: self readName) pharoName , ' := true'
]

{ #category : 'commands' }
SnowballTranslator >> readSetLimit [
	"The limit comes back also when the second command signals false."

	| cursor limit found place command |
	cursor := self newTemporary: 'cursor'.
	limit := self newTemporary: 'limit'.
	found := self newTemporary: 'found'.
	place := self readCommand.
	self expect: 'for'.
	command := self readCommand.
	^ (((self save: cursor) then: place) then: ((isBackward
			     ifTrue: [
					     SnowballCode
						     statements: {
								     (limit , ' := limitBackward').
								     'limitBackward := cursor' }
						     test: nil ]
			     ifFalse: [
					     SnowballCode
						     statements: {
								     (limit , ' := limit - cursor').
								     'limit := cursor' }
						     test: nil ]) then: (self restore: cursor))) then: (SnowballCode
			   statements: command statements , {
					   (String streamContents: [ :stream | stream << found << ' := ' << (command test ifNil: [ 'true' ]) ]).
					   (isBackward
						    ifTrue: [ 'limitBackward := ' , limit ]
						    ifFalse: [ 'limit := limit + ' , limit ]) }
			   test: found)
]

{ #category : 'commands' }
SnowballTranslator >> readSetMark [

	^ SnowballCode statement: (self nameAt: self readName) pharoName , ' := cursor'
]

{ #category : 'commands' }
SnowballTranslator >> readSliceTo [

	^ SnowballCode statement: (self nameAt: self readName) pharoName , ' := self slice'
]

{ #category : 'expressions' }
SnowballTranslator >> readStringExpression [

	| token declared |
	token := scanner next.
	token isString ifTrue: [ ^ token value printString ].
	declared := self nameAt: token value.
	declared isString ifFalse: [ self signalUnexpected: token ].
	^ declared pharoName
]

{ #category : 'amongs' }
SnowballTranslator >> readSubstring [

	pendingAmong ifNotNil: [ self signal: 'A substring waits already for its among' ].
	pendingAmong := self newTemporary: 'among'.
	^ SnowballCode
		  statements: { (pendingAmong , (isBackward
				    ifTrue: [ ' := self findBack: self ' ]
				    ifFalse: [ ' := self find: self ' ]) , self amongSelector) }
		  test: pendingAmong , ' > 0'
]

{ #category : 'expressions' }
SnowballTranslator >> readTerm [

	| source |
	source := self readFactor.
	[ (scanner peek is: '*') or: [ scanner peek is: '/' ] ] whileTrue: [
			source := String streamContents: [ :stream |
				          stream << '(' << source << (self class operators at: scanner next value) << self readFactor << ')' ] ].
	^ source
]

{ #category : 'commands' }
SnowballTranslator >> readTest [

	| cursor |
	cursor := self newTemporary: 'cursor'.
	^ ((self save: cursor) then: self readCommand) then: (self restore: cursor)
]

{ #category : 'commands' }
SnowballTranslator >> readToMark [

	^ SnowballCode test: (isBackward
			   ifTrue: [ 'self moveBackTo: ' ]
			   ifFalse: [ 'self moveTo: ' ]) , self readExpression
]

{ #category : 'commands' }
SnowballTranslator >> readTry [

	| cursor command |
	cursor := self newTemporary: 'cursor'.
	command := self readCommand.
	command alwaysSucceeds ifTrue: [ ^ command ].
	^ ((self save: cursor) then: command) else: (self restore: cursor)
]

{ #category : 'commands' }
SnowballTranslator >> readUnset [

	^ SnowballCode statement: (self nameAt: self readName) pharoName , ' := false'
]

{ #category : 'private' }
SnowballTranslator >> readingOf: aString [
	"aString is the source of an expression that answers a string."

	^ SnowballCode test: (isBackward
			   ifTrue: [ 'self readBack: ' ]
			   ifFalse: [ 'self read: ' ]) , aString
]

{ #category : 'private' }
SnowballTranslator >> restore: aTemporary [

	^ SnowballCode statement: (isBackward
			   ifTrue: [ 'cursor := limit - ' ]
			   ifFalse: [ 'cursor := ' ]) , aTemporary
]

{ #category : 'accessing' }
SnowballTranslator >> routineSources [

	^ routineSources
]

{ #category : 'private' }
SnowballTranslator >> save: aTemporary [
	"The end of the word can change before the cursor comes back, so the cursor is counted from there when the reading is backward."

	^ SnowballCode statement: aTemporary , (isBackward
			   ifTrue: [ ' := limit - cursor' ]
			   ifFalse: [ ' := cursor' ])
]

{ #category : 'initialization' }
SnowballTranslator >> setName: aString program: aProgram [

	name := aString.
	scanner := SnowballScanner on: aProgram
]

{ #category : 'errors' }
SnowballTranslator >> signal: aString [

	^ scanner signal: aString
]

{ #category : 'errors' }
SnowballTranslator >> signalUnexpected: aToken [

	^ SnowballSyntaxError signal: 'Cannot read ' , aToken value asString line: aToken line
]

{ #category : 'declarations' }
SnowballTranslator >> sourceOf: aCode [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: routine pharoName;
				  cr;
				  cr.
			  temporaries ifNotEmpty: [
					  stream nextPutAll: '| '.
					  temporaries do: [ :each |
							  stream
								  nextPutAll: each;
								  space ].
					  stream
						  nextPut: $|;
						  cr ].
			  stream nextPutAll: aCode source ]
]

{ #category : 'amongs' }
SnowballTranslator >> sourceOfAmong: aSelector strings: strings [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aSelector;
				  cr;
				  cr;
				  tab;
				  nextPutAll: '^ self among: ';
				  print: self newTable;
				  nextPutAll: (isBackward
						   ifTrue: [ ' endings: #(' ]
						   ifFalse: [ ' strings: #(' ]).
			  strings do: [ :each |
					  stream nextPutAll: ' #( '.
					  each do: [ :part |
							  stream
								  print: part;
								  space ].
					  stream nextPut: $) ].
			  stream nextPutAll: ' )' ]
]

{ #category : 'accessing' }
SnowballTranslator >> tableCount [

	^ tableCount
]

{ #category : 'accessing' }
SnowballTranslator >> tableSources [

	^ tableSources
]

{ #category : 'translating' }
SnowballTranslator >> translate [

	[ scanner peek isEnd ] whileFalse: [ self readDeclaration ]
]

{ #category : 'accessing' }
SnowballTranslator >> variableNames [

	^ (names values select: [ :each | each isVariable ] thenCollect: [ :each | each pharoName ]) sorted
]

{ #category : 'amongs' }
SnowballTranslator >> when: found is: anInteger do: aCode [

	aCode doesNothing ifTrue: [ ^ aCode ].
	aCode alwaysSucceeds ifTrue: [
			^ SnowballCode statement:
				  ('<1s> = <2p> ifTrue: [ <3s> ]' expandMacrosWith: found with: anInteger with: ('. ' join: aCode statements)) ].
	(aCode alwaysFails and: [ aCode statements isEmpty ]) ifTrue: [
		^ SnowballCode test: ('<1s> ~= <2p>' expandMacrosWith: found with: anInteger) ].
	^ SnowballCode test: ('<1s> ~= <2p> or: [ <3s> ]' expandMacrosWith: found with: anInteger with: aCode body)
]
