"
I am the algorithm `polish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'polish') stem: 'handlować'. ""'handlow'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/polish.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballPolishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballPolishStemmer class >> languageCodes [

	^ #( 'polish' 'pl' 'pol' )
]

{ #category : 'accessing' }
SnowballPolishStemmer class >> tableCount [

	^ 5
]

{ #category : 'initialization' }
SnowballPolishStemmer >> initialize [

	super initialize.
	p1 := 0
]

{ #category : 'routines' }
SnowballPolishStemmer >> markRegions [

	p1 := limit.
	^ (self goPastIn: self v) and: [
			  (self goPastNotIn: self v) and: [
					  p1 := cursor.
					  true ] ]
]

{ #category : 'routines' }
SnowballPolishStemmer >> normalizeConsonant [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self normalizeConsonantAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  cursor1 := limit - cursor.
			  ((cursor <= limitBackward) not and: [
					   cursor := limit - cursor1.
					   true ]) and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'c' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'n' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 's' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'z' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballPolishStemmer >> normalizeConsonantAmong1 [

	^ self among: 5 endings: #( #( 'ć' 1 ) #( 'ń' 2 ) #( 'ś' 3 ) #( 'ź' 4 ) )
]

{ #category : 'routines' }
SnowballPolishStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballPolishStemmer >> removeEndings [

	| cursor1 cursor2 limit1 found1 among1 among2 cursor3 cursor4 cursor5 among3 cursor6 |
	cursor1 := limit - cursor.
	cursor2 := limit - cursor.
	(((self moveBackTo: p1) and: [
			  limit1 := limitBackward.
			  limitBackward := cursor.
			  cursor := limit - cursor2.
			  true ]) and: [
			 sliceEnd := cursor.
			 among1 := self findBack: self removeEndingsAmong1.
			 found1 := among1 > 0 and: [
					           sliceStart := cursor.
					           true ].
			 limitBackward := limit1.
			 found1 ]) and: [
			self replaceSlice: ''.
			true ].
	cursor := limit - cursor1.
	sliceEnd := cursor.
	among2 := self findBack: self removeEndingsAmong2.
	^ among2 > 0 and: [
			  sliceStart := cursor.
			  among2 = 1 ifTrue: [ self replaceSlice: '' ].
			  among2 = 2 ifTrue: [ self replaceSlice: 's' ].
			  ((among2 ~= 3 or: [
					    cursor4 := limit - cursor.
					    cursor3 := limit - cursor.
					    (self r1 and: [
							     cursor := limit - cursor3.
							     self replaceSlice: ''.
							     true ]) or: [
							    cursor := limit - cursor4.
							    self replaceSlice: 's'.
							    true ] ]) and: [
					   among2 = 4 ifTrue: [ self replaceSlice: 'ł' ].
					   among2 ~= 5 or: [
							   self replaceSlice: ''.
							   cursor5 := limit - cursor.
							   sliceEnd := cursor.
							   among3 := self findBack: self removeEndingsAmong3.
							   (among3 > 0 and: [
									    sliceStart := cursor.
									    among3 = 1 ifTrue: [ self replaceSlice: '' ].
									    among3 = 2 ifTrue: [ self replaceSlice: 's' ].
									    true ]) or: [
									   cursor := limit - cursor5.
									   true ] ] ]) and: [
					  cursor6 := limit - cursor.
					  sliceEnd := cursor.
					  ((self readBack: '''') and: [
							   sliceStart := cursor.
							   self replaceSlice: ''.
							   true ]) or: [
							  cursor := limit - cursor6.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballPolishStemmer >> removeEndingsAmong1 [

	^ self among: 2 endings: #( #( 'bym' 1 ) #( 'byś' 1 ) #( 'byśmy' 1 ) #( 'byście' 1 ) #( 'by' 1 ) )
]

{ #category : 'tables' }
SnowballPolishStemmer >> removeEndingsAmong2 [

	^ self
		  among: 4
		  endings:
			  #( #( 'asz' 1 ) #( 'esz' 1 ) #( 'isz' 1 ) #( 'amy' 1 ) #( 'emy' 1 ) #( 'imy' 1 ) #( 'acie' 1 ) #( 'ecie' 1 ) #( 'icie' 1 )
			     #( 'ają' 1 ) #( 'eść' 1 ) #( 'aść' 1 ) #( 'ać' 1 ) #( 'ieć' 1 ) #( 'ić' 1 ) #( 'ąć' 1 ) #( 'ając' 1 ) #( 'ąc' 1 )
			     #( 'ałem' 1 ) #( 'iałem' 1 ) #( 'iłem' 1 ) #( 'ałam' 1 ) #( 'iałam' 1 ) #( 'iłam' 1 ) #( 'am' 1 ) #( 'ałeś' 1 )
			     #( 'iałeś' 1 ) #( 'iłeś' 1 ) #( 'ałaś' 1 ) #( 'iałaś' 1 ) #( 'iłaś' 1 ) #( 'ał' 1 ) #( 'iał' 1 ) #( 'ił' 1 ) #( 'ała'
			        1 ) #( 'iała' 1 ) #( 'iła' 1 ) #( 'ało' 1 ) #( 'iało' 1 ) #( 'iło' 1 ) #( 'aliśmy' 1 ) #( 'ieliśmy' 1 )
			     #( 'iliśmy' 1 ) #( 'ałyśmy' 1 ) #( 'iałyśmy' 1 ) #( 'iłyśmy' 1 ) #( 'aliście' 1 ) #( 'ieliście' 1 ) #( 'iliście' 1 )
			     #( 'ałyście' 1 ) #( 'iałyście' 1 ) #( 'iłyście' 1 ) #( 'ali' 1 ) #( 'ieli' 1 ) #( 'ili' 1 ) #( 'ały' 1 ) #( 'iały' 1 )
			     #( 'iły' 1 ) #( 'aj' 1 ) #( 'ajcie' 1 ) #( 'cie' 1 ) #( 'ę' 1 ) #( 'szę' 2 ) #( 'szą' 3 ) #( 'łeś' 4 ) #( 'łaś' 4 )
			     #( 'liśmy' 4 ) #( 'łyśmy' 4 ) #( 'liście' 4 ) #( 'łyście' 4 ) #( 'y' 5 ) #( 'ego' 5 ) #( 'iego' 5 ) #( 'emu' 5 )
			     #( 'iemu' 5 ) #( 'ym' 5 ) #( 'im' 5 ) #( 'ej' 5 ) #( 'iej' 5 ) #( 'ych' 5 ) #( 'ich' 5 ) #( 'ymi' 5 ) #( 'imi' 5 )
			     #( 'ająca' 1 ) #( 'ąca' 1 ) #( 'iejsza' 1 ) #( 'sza' 1 ) #( 'ającą' 1 ) #( 'ącą' 1 ) #( 'iejszą' 1 ) #( 'ające' 1 )
			     #( 'ące' 1 ) #( 'iejsze' 1 ) #( 'sze' 1 ) #( 'sząca' 2 ) #( 'szącą' 2 ) #( 'szące' 2 ) #( 'a' 1 #r1 ) #( 'o' 1 #r1 )
			     #( 'i' 1 #r1 ) #( 'u' 1 #r1 ) #( 'ia' 1 #r1 ) #( 'owi' 1 #r1 ) #( 'iowi' 1 #r1 ) #( 'ą' 1 #r1 ) #( 'ią' 1 #r1 )
			     #( 'em' 1 #r1 ) #( 'iem' 1 #r1 ) #( 'e' 1 #r1 ) #( 'iu' 1 #r1 ) #( 'ie' 1 #r1 ) #( 'ów' 1 #r1 ) #( 'om' 1 #r1 )
			     #( 'iom' 1 #r1 ) #( 'ami' 1 #r1 ) #( 'iami' 1 #r1 ) #( 'ach' 1 #r1 ) #( 'iach' 1 #r1 ) )
]

{ #category : 'tables' }
SnowballPolishStemmer >> removeEndingsAmong3 [

	^ self among: 3 endings: #( #( 'ając' 1 ) #( 'ąc' 1 ) #( 'iejsz' 1 ) #( 'sz' 1 ) #( 'sząc' 2 ) )
]

{ #category : 'routines' }
SnowballPolishStemmer >> stem [

	| cursor1 cursor2 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	cursor2 := cursor.
	^ ((self hop: 2) and: [
			   limitBackward := cursor.
			   cursor := limit.
			   self removeEndings and: [
					   cursor := limitBackward.
					   true ] ]) or: [
			  cursor := cursor2.
			  limitBackward := cursor.
			  cursor := limit.
			  self normalizeConsonant and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'tables' }
SnowballPolishStemmer >> v [

	^ self grouping: 1 characters: 'aąeęioóuy'
]
