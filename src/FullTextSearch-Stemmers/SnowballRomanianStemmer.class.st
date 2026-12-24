"
I am the algorithm `romanian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'romanian') stem: 'hotarelor'. ""'hotar'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/romanian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballRomanianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'p2',
		'pV',
		'standardSuffixRemoved'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballRomanianStemmer class >> languageCodes [

	^ #( 'romanian' 'ro' 'rum' 'ron' )
]

{ #category : 'accessing' }
SnowballRomanianStemmer class >> tableCount [

	^ 8
]

{ #category : 'routines' }
SnowballRomanianStemmer >> comboSuffix [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self comboSuffixAmong1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   self r1 and: [
					   among1 = 1 ifTrue: [ self replaceSlice: 'abil' ].
					   among1 = 2 ifTrue: [ self replaceSlice: 'ibil' ].
					   among1 = 3 ifTrue: [ self replaceSlice: 'iv' ].
					   among1 = 4 ifTrue: [ self replaceSlice: 'ic' ].
					   among1 = 5 ifTrue: [ self replaceSlice: 'at' ].
					   among1 = 6 ifTrue: [ self replaceSlice: 'it' ].
					   standardSuffixRemoved := true.
					   true ] ]) and: [
			  cursor := limit - cursor1.
			  true ]
]

{ #category : 'tables' }
SnowballRomanianStemmer >> comboSuffixAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'abilitate' 1 ) #( 'abilitati' 1 ) #( 'abilităi' 1 ) #( 'abilități' 1 ) #( 'ibilitate' 2 ) #( 'ivitate' 3 )
			     #( 'ivitati' 3 ) #( 'ivităi' 3 ) #( 'ivități' 3 ) #( 'icitate' 4 ) #( 'icitati' 4 ) #( 'icităi' 4 ) #( 'icități' 4 )
			     #( 'icator' 4 ) #( 'icatori' 4 ) #( 'iciv' 4 ) #( 'iciva' 4 ) #( 'icive' 4 ) #( 'icivi' 4 ) #( 'icivă' 4 ) #( 'ical'
			        4 ) #( 'icala' 4 ) #( 'icale' 4 ) #( 'icali' 4 ) #( 'icală' 4 ) #( 'ativ' 5 ) #( 'ativa' 5 ) #( 'ative' 5 )
			     #( 'ativi' 5 ) #( 'ativă' 5 ) #( 'ațiune' 5 ) #( 'atoare' 5 ) #( 'ator' 5 ) #( 'atori' 5 ) #( 'ătoare' 5 ) #( 'ător'
			        5 ) #( 'ători' 5 ) #( 'itiv' 6 ) #( 'itiva' 6 ) #( 'itive' 6 ) #( 'itivi' 6 ) #( 'itivă' 6 ) #( 'ițiune' 6 )
			     #( 'itoare' 6 ) #( 'itor' 6 ) #( 'itori' 6 ) )
]

{ #category : 'initialization' }
SnowballRomanianStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0.
	standardSuffixRemoved := false
]

{ #category : 'routines' }
SnowballRomanianStemmer >> markRegions [

	| cursor1 cursor2 cursor3 cursor4 cursor5 |
	pV := limit.
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	cursor4 := cursor.
	(((self readIn: self v) and: [
			  cursor2 := cursor.
			  ((self readNotIn: self v) and: [ self goPastIn: self v ]) or: [
					  cursor := cursor2.
					  (self readIn: self v) and: [ self goPastNotIn: self v ] ] ]) or: [
			 cursor := cursor4.
			 (self readNotIn: self v) and: [
					 cursor3 := cursor.
					 ((self readNotIn: self v) and: [ self goPastIn: self v ]) or: [
							 cursor := cursor3.
							 (self readIn: self v) and: [ self next ] ] ] ]) and: [
			pV := cursor.
			true ].
	cursor := cursor1.
	cursor5 := cursor.
	(self goPastIn: self v) and: [
			(self goPastNotIn: self v) and: [
					p1 := cursor.
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor5.
	^ true
]

{ #category : 'routines' }
SnowballRomanianStemmer >> norm [

	| cursor1 cursor2 cursor3 found1 among1 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			sliceStart := cursor.
			among1 := self find: self normAmong1.
			(found1 := among1 > 0 and: [
					           sliceEnd := cursor.
					           among1 = 1 ifTrue: [ self replaceSlice: 'ș' ].
					           among1 = 2 ifTrue: [ self replaceSlice: 'ț' ].
					           true ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor3.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballRomanianStemmer >> normAmong1 [

	^ self among: 2 strings: #( #( 'ş' 1 ) #( 'ţ' 2 ) )
]

{ #category : 'routines' }
SnowballRomanianStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'u' ].
				among1 ~= 3 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballRomanianStemmer >> postludeAmong1 [

	^ self among: 3 strings: #( #( 'I' 1 ) #( 'U' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballRomanianStemmer >> prelude [

	| cursor1 cursor2 found1 cursor3 |
	[
		cursor1 := cursor.
		[
			cursor2 := cursor.
			(found1 := (self readIn: self v) and: [
					           sliceStart := cursor.
					           cursor3 := cursor.
					           ((self read: 'u') and: [
							            sliceEnd := cursor.
							            (self readIn: self v) and: [
									            self replaceSlice: 'U'.
									            true ] ]) or: [
							           cursor := cursor3.
							           (self read: 'i') and: [
									           sliceEnd := cursor.
									           (self readIn: self v) and: [
											           self replaceSlice: 'I'.
											           true ] ] ] ]) or: [
					cursor := cursor2.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor2.
				true ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballRomanianStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballRomanianStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballRomanianStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballRomanianStemmer >> standardSuffix [

	| cursor1 among1 |
	standardSuffixRemoved := false.
	[
		cursor1 := limit - cursor.
		self comboSuffix ] whileTrue.
	cursor := limit - cursor1.
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r2 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  ((among1 ~= 2 or: [
							    (self readBack: 'ț') and: [
									    sliceStart := cursor.
									    self replaceSlice: 't'.
									    true ] ]) and: [
							   among1 = 3 ifTrue: [ self replaceSlice: 'ist' ].
							   true ]) and: [
							  standardSuffixRemoved := true.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballRomanianStemmer >> standardSuffixAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'at' 1 ) #( 'ata' 1 ) #( 'ată' 1 ) #( 'ati' 1 ) #( 'ate' 1 ) #( 'ut' 1 ) #( 'uta' 1 ) #( 'ută' 1 ) #( 'uti' 1 )
			     #( 'ute' 1 ) #( 'it' 1 ) #( 'ita' 1 ) #( 'ită' 1 ) #( 'iti' 1 ) #( 'ite' 1 ) #( 'ic' 1 ) #( 'ica' 1 ) #( 'ice' 1 )
			     #( 'ici' 1 ) #( 'ică' 1 ) #( 'abil' 1 ) #( 'abila' 1 ) #( 'abile' 1 ) #( 'abili' 1 ) #( 'abilă' 1 ) #( 'ibil' 1 )
			     #( 'ibila' 1 ) #( 'ibile' 1 ) #( 'ibili' 1 ) #( 'ibilă' 1 ) #( 'oasa' 1 ) #( 'oasă' 1 ) #( 'oase' 1 ) #( 'os' 1 )
			     #( 'osi' 1 ) #( 'oși' 1 ) #( 'ant' 1 ) #( 'anta' 1 ) #( 'ante' 1 ) #( 'anti' 1 ) #( 'antă' 1 ) #( 'ator' 1 ) #( 'atori'
			        1 ) #( 'itate' 1 ) #( 'itati' 1 ) #( 'ităi' 1 ) #( 'ități' 1 ) #( 'iv' 1 ) #( 'iva' 1 ) #( 'ive' 1 ) #( 'ivi' 1 )
			     #( 'ivă' 1 ) #( 'iune' 2 ) #( 'iuni' 2 ) #( 'ism' 3 ) #( 'isme' 3 ) #( 'ist' 3 ) #( 'ista' 3 ) #( 'iste' 3 ) #( 'isti'
			        3 ) #( 'istă' 3 ) #( 'iști' 3 ) )
]

{ #category : 'routines' }
SnowballRomanianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 |
	cursor1 := cursor.
	self norm.
	cursor := cursor1.
	cursor2 := cursor.
	self prelude.
	cursor := cursor2.
	cursor3 := cursor.
	self markRegions.
	cursor := cursor3.
	limitBackward := cursor.
	cursor := limit.
	cursor4 := limit - cursor.
	self step0.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self standardSuffix.
	cursor := limit - cursor5.
	cursor6 := limit - cursor.
	cursor7 := limit - cursor.
	standardSuffixRemoved or: [
			cursor := limit - cursor7.
			self verbSuffix ].
	cursor := limit - cursor6.
	cursor8 := limit - cursor.
	self vowelSuffix.
	cursor := limit - cursor8.
	cursor := limitBackward.
	cursor9 := cursor.
	self postlude.
	cursor := cursor9.
	^ true
]

{ #category : 'routines' }
SnowballRomanianStemmer >> step0 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step0Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'i' ].
					  (among1 ~= 5 or: [
							   cursor1 := limit - cursor.
							   ((self readBack: 'ab') not and: [
									    cursor := limit - cursor1.
									    true ]) and: [
									   self replaceSlice: 'i'.
									   true ] ]) and: [
							  among1 = 6 ifTrue: [ self replaceSlice: 'at' ].
							  among1 = 7 ifTrue: [ self replaceSlice: 'ați' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballRomanianStemmer >> step0Among1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'ul' 1 ) #( 'ului' 1 ) #( 'aua' 2 ) #( 'ea' 3 ) #( 'ele' 3 ) #( 'elor' 3 ) #( 'ii' 4 ) #( 'iua' 4 ) #( 'iei' 4 )
			     #( 'iile' 4 ) #( 'iilor' 4 ) #( 'ilor' 4 ) #( 'ile' 5 ) #( 'atei' 6 ) #( 'ație' 7 ) #( 'ația' 7 ) )
]

{ #category : 'tables' }
SnowballRomanianStemmer >> v [

	^ self grouping: 1 characters: 'aeiouâîă'
]

{ #category : 'routines' }
SnowballRomanianStemmer >> verbSuffix [

	| cursor1 limit1 found1 among1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: pV) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among1 := self findBack: self verbSuffixAmong1.
			  found1 := among1 > 0 and: [
					            sliceStart := cursor.
					            (among1 ~= 1 or: [
							             cursor2 := limit - cursor.
							             ((self readBackNotIn: self v) or: [
									              cursor := limit - cursor2.
									              self readBack: 'u' ]) and: [
									             self replaceSlice: ''.
									             true ] ]) and: [
							            among1 = 2 ifTrue: [ self replaceSlice: '' ].
							            true ] ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballRomanianStemmer >> verbSuffixAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'are' 1 ) #( 'ere' 1 ) #( 'ire' 1 ) #( 'âre' 1 ) #( 'ind' 1 ) #( 'ând' 1 ) #( 'indu' 1 ) #( 'ându' 1 ) #( 'eze' 1 )
			     #( 'ească' 1 ) #( 'ez' 1 ) #( 'ezi' 1 ) #( 'ează' 1 ) #( 'esc' 1 ) #( 'ești' 1 ) #( 'ește' 1 ) #( 'ăsc' 1 ) #( 'ăști'
			        1 ) #( 'ăște' 1 ) #( 'am' 1 ) #( 'ai' 1 ) #( 'au' 1 ) #( 'eam' 1 ) #( 'eai' 1 ) #( 'ea' 1 ) #( 'eați' 1 ) #( 'eau'
			        1 ) #( 'iam' 1 ) #( 'iai' 1 ) #( 'ia' 1 ) #( 'iați' 1 ) #( 'iau' 1 ) #( 'ui' 1 ) #( 'ași' 1 ) #( 'arăm' 1 )
			     #( 'arăți' 1 ) #( 'ară' 1 ) #( 'uși' 1 ) #( 'urăm' 1 ) #( 'urăți' 1 ) #( 'ură' 1 ) #( 'iși' 1 ) #( 'irăm' 1 )
			     #( 'irăți' 1 ) #( 'iră' 1 ) #( 'âi' 1 ) #( 'âși' 1 ) #( 'ârăm' 1 ) #( 'ârăți' 1 ) #( 'âră' 1 ) #( 'asem' 1 ) #( 'aseși'
			        1 ) #( 'ase' 1 ) #( 'aserăm' 1 ) #( 'aserăți' 1 ) #( 'aseră' 1 ) #( 'isem' 1 ) #( 'iseși' 1 ) #( 'ise' 1 ) #( 'iserăm'
			        1 ) #( 'iserăți' 1 ) #( 'iseră' 1 ) #( 'âsem' 1 ) #( 'âseși' 1 ) #( 'âse' 1 ) #( 'âserăm' 1 ) #( 'âserăți' 1 )
			     #( 'âseră' 1 ) #( 'usem' 1 ) #( 'useși' 1 ) #( 'use' 1 ) #( 'userăm' 1 ) #( 'userăți' 1 ) #( 'useră' 1 ) #( 'ăm' 2 )
			     #( 'ați' 2 ) #( 'em' 2 ) #( 'eți' 2 ) #( 'im' 2 ) #( 'iți' 2 ) #( 'âm' 2 ) #( 'âți' 2 ) #( 'seși' 2 ) #( 'serăm' 2 )
			     #( 'serăți' 2 ) #( 'seră' 2 ) #( 'sei' 2 ) #( 'se' 2 ) #( 'sesem' 2 ) #( 'seseși' 2 ) #( 'sese' 2 ) #( 'seserăm' 2 )
			     #( 'seserăți' 2 ) #( 'seseră' 2 ) )
]

{ #category : 'routines' }
SnowballRomanianStemmer >> vowelSuffix [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self vowelSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self rv and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballRomanianStemmer >> vowelSuffixAmong1 [

	^ self among: 8 endings: #( #( 'a' 1 ) #( 'e' 1 ) #( 'i' 1 ) #( 'ie' 1 ) #( 'ă' 1 ) )
]
