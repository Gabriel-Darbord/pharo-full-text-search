"
I cut a program in the Snowball language into tokens. I leave out the comments, and I obey `stringescapes` and `stringdef`, which change how the strings after them are read.

```smalltalk
| scanner |
scanner := SnowballScanner on: 'stringescapes {} stringdef e'' ''{U+00E9}'' // acute
	delete ''{e''}t'''.
scanner next value. ""'delete'""
scanner next value. ""'ét'""
```

stream: the characters of the program.
line: the number of the current line.
escapes: the two characters around a macro in a string, or nil.
definitions: the macros by name.
peeked: a token that was looked at and not taken yet.
"
Class {
	#name : 'SnowballScanner',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'line',
		'escapes',
		'definitions',
		'peeked'
	],
	#category : 'FullTextSearch-Snowball-Translator',
	#package : 'FullTextSearch-Snowball',
	#tag : 'Translator'
}

{ #category : 'instance creation' }
SnowballScanner class >> on: aString [

	^ self new setString: aString
]

{ #category : 'accessing' }
SnowballScanner >> next [
	"Answer the next token. After the last one, answer tokens of the kind #end."

	| token |
	token := self peek.
	peeked := nil.
	^ token
]

{ #category : 'private' }
SnowballScanner >> nextCharacter [

	| character |
	character := stream next.
	character = Character lf ifTrue: [ line := line + 1 ].
	^ character
]

{ #category : 'accessing' }
SnowballScanner >> peek [

	^ peeked ifNil: [ peeked := self readToken ]
]

{ #category : 'private' }
SnowballScanner >> readDefinition [

	| name token |
	self skipBlanks.
	name := self readWhile: [ :each | each isSeparator not ].
	token := self readRawToken.
	token isString ifFalse: [ self signal: 'stringdef needs a string' ].
	definitions at: name put: token value
]

{ #category : 'private' }
SnowballScanner >> readEscapes [

	self skipBlanks.
	escapes := Array new: 2.
	escapes at: 1 put: stream next.
	self skipBlanks.
	escapes at: 2 put: stream next
]

{ #category : 'private' }
SnowballScanner >> readMacro [
	"A macro can also be blank with a line end in it, to write a long string on several lines."

	| macro |
	macro := String streamContents: [ :result |
			         | character |
			         [
				         stream atEnd ifTrue: [ self signal: 'A macro has no end' ].
				         (character := self nextCharacter) = escapes second ] whileFalse: [ result nextPut: character ] ].
	^ definitions at: macro ifAbsent: [
			  (macro beginsWith: 'U+')
				  ifTrue: [ (Integer readFrom: (macro allButFirst: 2) base: 16) asCharacter asString ]
				  ifFalse: [
						  (macro = '''' or: [ macro = escapes first asString ])
							  ifTrue: [ macro ]
							  ifFalse: [
									  (macro includes: Character lf)
										  ifTrue: [ '' ]
										  ifFalse: [ self signal: 'There is no stringdef for ' , macro ] ] ] ]
]

{ #category : 'private' }
SnowballScanner >> readRawToken [

	| character |
	self skipBlanks.
	stream atEnd ifTrue: [ ^ self tokenOf: #end with: '' ].
	character := stream peek.
	character isLetter ifTrue: [ ^ self tokenOf: #name with: (self readWhile: [ :each | each isAlphaNumeric or: [ each = $_ ] ]) ].
	character isDigit ifTrue: [ ^ self tokenOf: #number with: (self readWhile: [ :each | each isDigit ]) asInteger ].
	character = $' ifTrue: [ ^ self tokenOf: #string with: self readString ].
	^ self tokenOf: #symbol with: self readSymbol
]

{ #category : 'private' }
SnowballScanner >> readString [

	stream next.
	^ String streamContents: [ :result |
			  | character |
			  [
				  stream atEnd ifTrue: [ self signal: 'A string has no end' ].
				  (character := self nextCharacter) = $' ] whileFalse: [
					  (escapes isNotNil and: [ character = escapes first ])
						  ifTrue: [ result nextPutAll: self readMacro ]
						  ifFalse: [ result nextPut: character ] ] ]
]

{ #category : 'private' }
SnowballScanner >> readSymbol [

	| first pair |
	first := stream next.
	stream atEnd ifTrue: [ ^ first asString ].
	pair := String with: first with: stream peek.
	(#( '!=' '*=' '+=' '-=' '->' '/=' '<-' '<=' '<+' '==' '=>' '>=' ) includes: pair) ifFalse: [ ^ first asString ].
	stream next.
	^ pair
]

{ #category : 'private' }
SnowballScanner >> readToken [

	| token |
	[
		token := self readRawToken.
		(token is: 'stringescapes') or: [ token is: 'stringdef' ] ] whileTrue: [
			(token is: 'stringdef')
				ifTrue: [ self readDefinition ]
				ifFalse: [ self readEscapes ] ].
	^ token
]

{ #category : 'private' }
SnowballScanner >> readWhile: aBlock [

	^ String streamContents: [ :result |
		  [ stream atEnd not and: [ aBlock value: stream peek ] ] whileTrue: [ result nextPut: stream next ] ]
]

{ #category : 'initialization' }
SnowballScanner >> setString: aString [

	stream := aString withUnixLineEndings readStream.
	line := 1.
	definitions := Dictionary new
]

{ #category : 'errors' }
SnowballScanner >> signal: aString [

	^ SnowballSyntaxError signal: aString line: line
]

{ #category : 'private' }
SnowballScanner >> skipBlanks [

	[ stream atEnd ] whileFalse: [
			stream peek isSeparator
				ifTrue: [ self nextCharacter ]
				ifFalse: [ self skipComment ifFalse: [ ^ self ] ] ]
]

{ #category : 'private' }
SnowballScanner >> skipComment [
	"Tell whether there was a comment."

	| rest |
	stream peek = $/ ifFalse: [ ^ false ].
	rest := stream contents.
	(rest at: stream position + 2 ifAbsent: nil) = $/ ifTrue: [
			[ stream atEnd or: [ stream peek = Character lf ] ] whileFalse: [ stream next ].
			^ true ].
	(rest at: stream position + 2 ifAbsent: nil) = $* ifFalse: [ ^ false ].
	stream skip: 2.
	[
		stream atEnd ifTrue: [ self signal: 'A comment has no end' ].
		self nextCharacter = $* and: [ stream peek = $/ ] ] whileFalse.
	stream next.
	^ true
]

{ #category : 'private' }
SnowballScanner >> tokenOf: aSymbol with: anObject [

	^ SnowballToken kind: aSymbol value: anObject line: line
]
