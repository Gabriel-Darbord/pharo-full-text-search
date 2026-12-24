"
I am the algorithm `esperanto` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'esperanto') stem: 'servilojn'. ""'servil'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/esperanto.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballEsperantoStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'foreign'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballEsperantoStemmer class >> languageCodes [

	^ #( 'esperanto' 'eo' 'epo' )
]

{ #category : 'accessing' }
SnowballEsperantoStemmer class >> tableCount [

	^ 13
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> aou [

	^ self grouping: 2 characters: 'aou'
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> canonicalForm [

	| cursor1 among1 cursor2 |
	foreign := false.
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self canonicalFormAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'ĉ' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'ĝ' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'ĥ' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'ĵ' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'ŝ' ].
				among1 = 6 ifTrue: [ self replaceSlice: 'ŭ' ].
				among1 = 7 ifTrue: [
						self replaceSlice: 'a'.
						foreign := true ].
				among1 = 8 ifTrue: [
						self replaceSlice: 'e'.
						foreign := true ].
				among1 = 9 ifTrue: [
						self replaceSlice: 'i'.
						foreign := true ].
				among1 = 10 ifTrue: [
						self replaceSlice: 'o'.
						foreign := true ].
				among1 = 11 ifTrue: [
						self replaceSlice: 'u'.
						foreign := true ].
				among1 = 12 ifTrue: [ foreign := true ].
				among1 = 13 ifTrue: [ foreign := false ].
				among1 ~= 14 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	cursor2 := cursor.
	^ foreign not and: [
			  cursor := cursor2.
			  true ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> canonicalFormAmong1 [

	^ self
		  among: 4
		  strings:
			  #( #( 'cx' 1 ) #( 'gx' 2 ) #( 'hx' 3 ) #( 'jx' 4 ) #( 'sx' 5 ) #( 'ux' 6 ) #( 'á' 7 ) #( 'é' 8 ) #( 'í' 9 ) #( 'ó' 10 )
			     #( 'ú' 11 ) #( 'q' 12 ) #( 'w' 12 ) #( 'x' 12 ) #( 'y' 12 ) #( '-' 13 ) #( '' 14 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> correlative [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 among1 cursor7 |
	sliceEnd := cursor.
	sliceStart := cursor.
	cursor1 := limit - cursor.
	cursor5 := limit - cursor.
	cursor2 := limit - cursor.
	^ ((((((self readBack: 'n') or: [
			       cursor := limit - cursor2.
			       true ]) and: [
			      sliceStart := cursor.
			      self readBack: 'e' ]) or: [
			     cursor := limit - cursor5.
			     cursor3 := limit - cursor.
			     ((self readBack: 'n') or: [
					      cursor := limit - cursor3.
					      true ]) and: [
					     cursor4 := limit - cursor.
					     ((self readBack: 'j') or: [
							      cursor := limit - cursor4.
							      true ]) and: [
							     sliceStart := cursor.
							     self readBackIn: self aou ] ] ]) and: [
			    (self readBack: 'i') and: [
					    cursor6 := limit - cursor.
					    among1 := self findBack: self correlativeAmong1.
					    (among1 > 0 or: [
							     cursor := limit - cursor6.
							     true ]) and: [
							    cursor7 := limit - cursor.
							    cursor <= limitBackward or: [
									    cursor := limit - cursor7.
									    self readBack: '-' ] ] ] ]) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> correlativeAmong1 [

	^ self among: 12 endings: #( #( 'ĉ' 1 ) #( 'k' 1 ) #( 'kelk' 1 ) #( 'mult' 1 ) #( 'nen' 1 ) #( 'samt' 1 ) #( 't' 1 ) )
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> digit [

	^ self grouping: 3 characters: '0123456789'
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> finalApostrophe [

	| among1 cursor1 cursor2 |
	sliceEnd := cursor.
	^ (self readBack: '''') and: [
			  sliceStart := cursor.
			  cursor2 := limit - cursor.
			  ((self readBack: 'l') and: [
					   cursor <= limitBackward and: [
							   self replaceSlice: 'a'.
							   true ] ]) or: [
					  cursor := limit - cursor2.
					  ((self readBack: 'un') and: [
							   cursor <= limitBackward and: [
									   self replaceSlice: 'u'.
									   true ] ]) or: [
							  cursor := limit - cursor2.
							  among1 := self findBack: self finalApostropheAmong1.
							  (among1 > 0 and: [
									   cursor1 := limit - cursor.
									   (cursor <= limitBackward or: [
											    cursor := limit - cursor1.
											    self readBack: '-' ]) and: [
											   self replaceSlice: 'aŭ'.
											   true ] ]) or: [
									  cursor := limit - cursor2.
									  self replaceSlice: 'o'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> finalApostropheAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'adi' 1 ) #( 'almen' 1 ) #( 'amb' 1 ) #( 'ank' 1 ) #( 'ankor' 1 ) #( 'anstat' 1 ) #( 'antaŭhier' 1 ) #( 'apen' 1 )
			     #( 'bald' 1 ) #( 'ĉirk' 1 ) #( 'hier' 1 ) #( 'hodi' 1 ) #( 'kontr' 1 ) #( 'kvaz' 1 ) #( 'malbald' 1 ) #( 'malgr' 1 )
			     #( 'morg' 1 ) #( 'postmorg' 1 ) #( 'presk' 1 ) #( 'tutĉirk' 1 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> initialApostrophe [

	| among1 |
	sliceStart := cursor.
	^ (self read: '''') and: [
			  sliceEnd := cursor.
			  (self read: 'st') and: [
					  among1 := self find: self initialApostropheAmong1.
					  among1 > 0 and: [
							  cursor >= limit and: [
									  self replaceSlice: 'e'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> initialApostropheAmong1 [

	^ self among: 5 strings: #( #( 'as' 1 ) #( 'i' 1 ) #( 'is' 1 ) #( 'os' 1 ) #( 'u' 1 ) #( 'us' 1 ) )
]

{ #category : 'initialization' }
SnowballEsperantoStemmer >> initialize [

	super initialize.
	foreign := false
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> longWord [

	| count1 cursor1 found1 cursor2 |
	cursor2 := limit - cursor.
	count1 := 2.
	[ count1 > 0 and: [ self goBackPastIn: self vowel ] ] whileTrue: [ count1 := count1 - 1 ].
	^ count1 <= 0 or: [
			  cursor := limit - cursor2.
			  [
				  cursor1 := limit - cursor.
				  (found1 := self readBack: '-') or: [
						  cursor := limit - cursor1.
						  cursor <= limitBackward ] ] whileFalse: [ cursor := cursor - 1 ].
			  (found1 and: [ self back ]) or: [
					  cursor := limit - cursor2.
					  self goBackPastIn: self digit ] ]
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> mergedNumeral [

	| among1 among2 |
	among1 := self findBack: self mergedNumeralAmong1.
	^ among1 > 0 and: [
			  among2 := self findBack: self mergedNumeralAmong2.
			  among2 > 0 ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> mergedNumeralAmong1 [

	^ self among: 10 endings: #( #( 'du' 1 ) #( 'tri' 1 ) #( 'unu' 1 ) )
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> mergedNumeralAmong2 [

	^ self among: 11 endings: #( #( 'cent' 1 ) #( 'dek' 1 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> pronoun [

	| cursor1 among1 cursor2 |
	sliceEnd := cursor.
	cursor1 := limit - cursor.
	^ ((self readBack: 'n') or: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceStart := cursor.
			  among1 := self findBack: self pronounAmong1.
			  among1 > 0 and: [
					  cursor2 := limit - cursor.
					  (cursor <= limitBackward or: [
							   cursor := limit - cursor2.
							   self readBack: '-' ]) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> pronounAmong1 [

	^ self
		  among: 6
		  endings: #( #( 'ci' 1 ) #( 'gi' 1 ) #( 'ĝi' 1 ) #( 'hi' 1 ) #( 'ili' 1 ) #( 'iŝi' 1 ) #( 'ivi' 1 ) #( 'li' 1 ) #( 'malŝi'
			        1 ) #( 'mi' 1 ) #( 'ni' 1 ) #( 'oni' 1 ) #( 'ri' 1 ) #( 'si' 1 ) #( 'ŝi' 1 ) #( 'ŝli' 1 ) #( 'vi' 1 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> standardSuffix [

	| among1 cursor1 cursor2 cursor3 |
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	^ (among1 > 0 and: [
			   among1 ~= 2 or: [
					   cursor1 := limit - cursor.
					   cursor2 := limit - cursor.
					   ((self readBack: '-') or: [
							    cursor := limit - cursor2.
							    self readBackIn: self digit ]) and: [
							   cursor := limit - cursor1.
							   true ] ] ]) and: [
			  cursor3 := limit - cursor.
			  ((self readBack: '-') or: [
					   cursor := limit - cursor3.
					   true ]) and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> standardSuffixAmong1 [

	^ self
		  among: 13
		  endings:
			  #( #( 'a' 1 ) #( 'aj' 1 ) #( 'ajn' 1 ) #( 'an' 1 ) #( 'e' 1 ) #( 'en' 1 ) #( 'i' 1 ) #( 'as' 1 ) #( 'is' 1 ) #( 'os' 1 )
			     #( 'u' 1 ) #( 'us' 1 ) #( 'o' 1 ) #( 'oj' 1 ) #( 'ojn' 1 ) #( 'on' 1 ) #( 'j' 2 ) #( 'jn' 2 ) #( 'n' 2 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 |
	cursor1 := cursor.
	^ (self canonicalForm and: [
			   cursor := cursor1.
			   true ]) and: [
			  cursor2 := cursor.
			  self initialApostrophe.
			  cursor := cursor2.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor3 := limit - cursor.
			  ((self pronoun not and: [
					    cursor := limit - cursor3.
					    true ]) and: [
					   cursor4 := limit - cursor.
					   self finalApostrophe.
					   cursor := limit - cursor4.
					   cursor5 := limit - cursor.
					   (self correlative not and: [
							    cursor := limit - cursor5.
							    true ]) and: [
							   cursor6 := limit - cursor.
							   (self uninflected not and: [
									    cursor := limit - cursor6.
									    true ]) and: [
									   cursor7 := limit - cursor.
									   (self mergedNumeral not and: [
											    cursor := limit - cursor7.
											    true ]) and: [
											   cursor8 := limit - cursor.
											   (self ujnSuffix not and: [
													    cursor := limit - cursor8.
													    true ]) and: [
													   cursor9 := limit - cursor.
													   (self longWord and: [
															    cursor := limit - cursor9.
															    true ]) and: [ self standardSuffix ] ] ] ] ] ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> ujnSuffix [

	| cursor1 cursor2 among1 cursor3 |
	sliceEnd := cursor.
	cursor1 := limit - cursor.
	^ ((self readBack: 'n') or: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'j') or: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  sliceStart := cursor.
					  among1 := self findBack: self ujnSuffixAmong1.
					  among1 > 0 and: [
							  cursor3 := limit - cursor.
							  (cursor <= limitBackward or: [
									   cursor := limit - cursor3.
									   self readBack: '-' ]) and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> ujnSuffixAmong1 [

	^ self among: 8 endings: #( #( 'aliu' 1 ) #( 'unu' 1 ) )
]

{ #category : 'routines' }
SnowballEsperantoStemmer >> uninflected [

	| among1 cursor1 |
	among1 := self findBack: self uninflectedAmong1.
	^ among1 > 0 and: [
			  cursor1 := limit - cursor.
			  cursor <= limitBackward or: [
					  cursor := limit - cursor1.
					  self readBack: '-' ] ]
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> uninflectedAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'aha' 1 ) #( 'amen' 1 ) #( 'dirlididi' 1 ) #( 'disde' 1 ) #( 'ehe' 1 ) #( 'ekde' 1 ) #( 'elde' 1 ) #( 'haha' 1 )
			     #( 'haleluja' 1 ) #( 'hola' 1 ) #( 'hosana' 1 ) #( 'hura' 1 ) #( 'ĥaĥa' 1 ) #( 'malĉi' 1 ) #( 'malkaj' 1 ) #( 'malpli'
			        1 ) #( 'maltra' 1 ) #( 'maltre' 1 ) #( 'maltro' 1 ) #( 'minus' 1 ) #( 'muu' 1 ) #( 'oho' 1 ) #( 'tamen' 1 )
			     #( 'uhu' 1 ) )
]

{ #category : 'tables' }
SnowballEsperantoStemmer >> vowel [

	^ self grouping: 1 characters: 'aeiou'
]
