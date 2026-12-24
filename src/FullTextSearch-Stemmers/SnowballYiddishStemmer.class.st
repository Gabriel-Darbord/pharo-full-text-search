"
I am the algorithm `yiddish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'yiddish') stem: 'װיכטיקס'. ""'װיכט'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/yiddish.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballYiddishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'x'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballYiddishStemmer class >> languageCodes [

	^ #( 'yiddish' 'yi' 'yid' )
]

{ #category : 'accessing' }
SnowballYiddishStemmer class >> tableCount [

	^ 11
]

{ #category : 'tables' }
SnowballYiddishStemmer >> alefBeys [

	^ self grouping: 2 characters: 'אבגדהוזחטיךכלםמןנסעףפץצקרשתװױײ'
]

{ #category : 'tables' }
SnowballYiddishStemmer >> consonant [

	^ self grouping: 4 characters: 'בגדהזחטךכלםמןנסףפץצקרשתװ'
]

{ #category : 'initialization' }
SnowballYiddishStemmer >> initialize [

	super initialize.
	p1 := 0.
	x := 0
]

{ #category : 'routines' }
SnowballYiddishStemmer >> markRegions [

	| cursor1 cursor2 cursor3 cursor4 among1 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 among2 cursor11 cursor12 |
	p1 := limit.
	cursor1 := cursor.
	sliceStart := cursor.
	^ (((self read: 'גע') and: [
			    sliceEnd := cursor.
			    cursor2 := cursor.
			    cursor3 := cursor.
			    (((self read: 'לט') or: [
					      cursor := cursor3.
					      (self read: 'בנ') or: [
							      cursor := cursor3.
							      cursor >= limit ] ]) not and: [
					     cursor := cursor2.
					     true ]) and: [
					    self replaceSlice: 'GE'.
					    true ] ]) or: [
			   cursor := cursor1.
			   true ]) and: [
			  cursor4 := cursor.
			  among1 := self find: self markRegionsAmong1.
			  ((among1 > 0 and: [
					    cursor8 := cursor.
					    cursor5 := cursor.
					    cursor6 := cursor.
					    ((((self read: 'צוגנ') or: [
							       cursor := cursor6.
							       (self read: 'צוקט') or: [
									       cursor := cursor6.
									       self read: 'צוקנ' ] ]) and: [ cursor >= limit ]) and: [
							     cursor := cursor5.
							     true ]) or: [
							    cursor := cursor8.
							    cursor7 := cursor.
							    ((self read: 'געבנ') and: [
									     cursor := cursor7.
									     true ]) or: [
									    cursor := cursor8.
									    sliceStart := cursor.
									    ((self read: 'גע') and: [
											     sliceEnd := cursor.
											     self replaceSlice: 'GE'.
											     true ]) or: [
											    cursor := cursor8.
											    sliceStart := cursor.
											    (self read: 'צו') and: [
													    sliceEnd := cursor.
													    self replaceSlice: 'TSU'.
													    true ] ] ] ] ]) or: [
					   cursor := cursor4.
					   true ]) and: [
					  cursor9 := cursor.
					  (((self hop: 3) and: [
							    x := cursor.
							    true ]) and: [
							   cursor := cursor9.
							   true ]) and: [
							  cursor10 := cursor.
							  among2 := self find: self markRegionsAmong2.
							  (among2 > 0 or: [
									   cursor := cursor10.
									   true ]) and: [
									  cursor11 := cursor.
									  ((((self readIn: self consonant) and: [
											     (self readIn: self consonant) and: [
													     (self readIn: self consonant) and: [
															     p1 := cursor.
															     true ] ] ]) not and: [
											    cursor := cursor11.
											    true ]) and: [
											   (self goPastIn: self vowel) and: [
													   (self goToNotIn: self vowel) and: [
															   p1 := cursor.
															   true ] ] ]) and: [
											  cursor12 := cursor.
											  (p1 < x and: [
													   p1 := x.
													   true ]) or: [
													  cursor := cursor12.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballYiddishStemmer >> markRegionsAmong1 [

	^ self
		  among: 6
		  strings:
			  #( #( 'אדורכ' 1 ) #( 'דורכ' 1 ) #( 'אהינ' 1 ) #( 'אהער' 1 ) #( 'אװעק' 1 ) #( 'מיט' 1 ) #( 'אנטקעגנ' 1 ) #( 'אקעגנ' 1 )
			     #( 'אנידער' 1 ) #( 'אראפ' 1 ) #( 'ארױס' 1 ) #( 'ארױפ' 1 ) #( 'ארומ' 1 ) #( 'ארײנ' 1 ) #( 'ארונטער' 1 ) #( 'אריבער'
			        1 ) #( 'נאכ' 1 ) #( 'פארבײ' 1 ) #( 'אהײמ' 1 ) #( 'אפיר' 1 ) #( 'פארױס' 1 ) #( 'פונאנדער' 1 ) #( 'צוזאמענ' 1 )
			     #( 'צונױפ' 1 ) #( 'צוריק' 1 ) #( 'אױס' 1 ) #( 'אױפ' 1 ) #( 'אומ' 1 ) #( 'אונטער' 1 ) #( 'איבער' 1 ) #( 'אײנ' 1 )
			     #( 'אנ' 1 ) #( 'אפ' 1 ) #( 'בײ' 1 ) #( 'פאר' 1 ) #( 'צו' 1 ) #( 'אנט' 1 ) #( 'בא' 1 ) #( 'דער' 1 ) #( 'צע' 1 ) )
]

{ #category : 'tables' }
SnowballYiddishStemmer >> markRegionsAmong2 [

	^ self among: 7 strings: #( #( 'שפר' 1 ) #( 'שטר' 1 ) #( 'שטש' 1 ) #( 'דזש' 1 ) )
]

{ #category : 'tables' }
SnowballYiddishStemmer >> niked [

	^ self grouping: 1 characters: 'ְֱֲֳִֵֶַָֹֻּֿׁׂ'
]

{ #category : 'routines' }
SnowballYiddishStemmer >> prelude [

	| cursor1 cursor2 cursor3 found1 among1 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 found2 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			sliceStart := cursor.
			among1 := self find: self preludeAmong1.
			(found1 := among1 > 0 and: [
					           sliceEnd := cursor.
					           (among1 ~= 1 or: [
							            cursor4 := cursor.
							            ((self read: 'ּ') not and: [
									             cursor := cursor4.
									             true ]) and: [
									            self replaceSlice: 'װ'.
									            true ] ]) and: [
							           (among1 ~= 2 or: [
									            cursor5 := cursor.
									            ((self read: 'ִ') not and: [
											             cursor := cursor5.
											             true ]) and: [
											            self replaceSlice: 'ױ'.
											            true ] ]) and: [
									           (among1 ~= 3 or: [
											            cursor6 := cursor.
											            ((self read: 'ִ') not and: [
													             cursor := cursor6.
													             true ]) and: [
													            self replaceSlice: 'ײ'.
													            true ] ]) and: [
											           among1 = 4 ifTrue: [ self replaceSlice: 'כ' ].
											           among1 = 5 ifTrue: [ self replaceSlice: 'מ' ].
											           among1 = 6 ifTrue: [ self replaceSlice: 'נ' ].
											           among1 = 7 ifTrue: [ self replaceSlice: 'פ' ].
											           among1 = 8 ifTrue: [ self replaceSlice: 'צ' ].
											           true ] ] ] ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor3.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	cursor7 := cursor.
	[
		cursor8 := cursor.
		[
			cursor9 := cursor.
			sliceStart := cursor.
			(found2 := (self readIn: self niked) and: [
					           sliceEnd := cursor.
					           self replaceSlice: ''.
					           true ]) or: [
					cursor := cursor9.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found2 and: [
				cursor := cursor9.
				true ] ] whileTrue.
	cursor := cursor8.
	cursor := cursor7.
	^ true
]

{ #category : 'tables' }
SnowballYiddishStemmer >> preludeAmong1 [

	^ self among: 5 strings: #( #( 'וו' 1 ) #( 'וי' 2 ) #( 'יי' 3 ) #( 'ך' 4 ) #( 'ם' 5 ) #( 'ן' 6 ) #( 'ף' 7 ) #( 'ץ' 8 ) )
]

{ #category : 'routines' }
SnowballYiddishStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballYiddishStemmer >> r1plus3 [

	^ p1 <= (cursor + 'גיס' size)
]

{ #category : 'routines' }
SnowballYiddishStemmer >> standardSuffix [

	| cursor1 among1 among2 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 among3 cursor8 among4 cursor9 cursor10 cursor11 found1 cursor12 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			(among1 ~= 1 or: [
					 self r1 and: [
							 self replaceSlice: ''.
							 true ] ]) and: [
					(among1 ~= 3 or: [
							 self r1 and: [
									 self replaceSlice: 'יע'.
									 true ] ]) and: [
							(among1 ~= 4 or: [
									 self r1 and: [
											 self replaceSlice: ''.
											 sliceEnd := cursor.
											 among2 := self findBack: self standardSuffixAmong2.
											 among2 > 0 and: [
													 sliceStart := cursor.
													 among2 = 1 ifTrue: [ self replaceSlice: 'גײ' ].
													 among2 = 2 ifTrue: [ self replaceSlice: 'נעמ' ].
													 among2 = 3 ifTrue: [ self replaceSlice: 'מײד' ].
													 among2 = 4 ifTrue: [ self replaceSlice: 'בײט' ].
													 among2 = 5 ifTrue: [ self replaceSlice: 'בײס' ].
													 among2 = 6 ifTrue: [ self replaceSlice: 'װײז' ].
													 among2 = 7 ifTrue: [ self replaceSlice: 'טרײב' ].
													 among2 = 8 ifTrue: [ self replaceSlice: 'לײט' ].
													 among2 = 9 ifTrue: [ self replaceSlice: 'קלײב' ].
													 among2 = 10 ifTrue: [ self replaceSlice: 'רײב' ].
													 among2 = 11 ifTrue: [ self replaceSlice: 'רײס' ].
													 among2 = 12 ifTrue: [ self replaceSlice: 'שװײג' ].
													 among2 = 13 ifTrue: [ self replaceSlice: 'שמײס' ].
													 among2 = 14 ifTrue: [ self replaceSlice: 'שנײד' ].
													 among2 = 15 ifTrue: [ self replaceSlice: 'שרײב' ].
													 among2 = 16 ifTrue: [ self replaceSlice: 'בינד' ].
													 among2 = 17 ifTrue: [ self replaceSlice: 'װיטש' ].
													 among2 = 18 ifTrue: [ self replaceSlice: 'זינג' ].
													 among2 = 19 ifTrue: [ self replaceSlice: 'טרינק' ].
													 among2 = 20 ifTrue: [ self replaceSlice: 'צװינג' ].
													 among2 = 21 ifTrue: [ self replaceSlice: 'שלינג' ].
													 among2 = 22 ifTrue: [ self replaceSlice: 'בײג' ].
													 among2 = 23 ifTrue: [ self replaceSlice: 'הײב' ].
													 among2 = 24 ifTrue: [ self replaceSlice: 'פארליר' ].
													 among2 = 25 ifTrue: [ self replaceSlice: 'שטײ' ].
													 among2 = 26 ifTrue: [ self replaceSlice: 'שװער' ].
													 true ] ] ]) and: [
									(among1 ~= 5 or: [
											 cursor2 := limit - cursor.
											 ((self r1 and: [
													   self replaceSlice: ''.
													   true ]) or: [
													  cursor := limit - cursor2.
													  self replaceSlice: 'ט'.
													  true ]) and: [
													 sliceEnd := cursor.
													 (self readBack: 'בראכ') and: [
															 cursor3 := limit - cursor.
															 ((self readBack: 'גע') or: [
																	  cursor := limit - cursor3.
																	  true ]) and: [
																	 sliceStart := cursor.
																	 self replaceSlice: 'ברענג'.
																	 true ] ] ] ]) and: [
											among1 = 6 ifTrue: [ self replaceSlice: 'גײ' ].
											among1 = 7 ifTrue: [ self replaceSlice: 'נעמ' ].
											among1 = 8 ifTrue: [ self replaceSlice: 'שרײב' ].
											among1 = 9 ifTrue: [ self replaceSlice: 'מײד' ].
											among1 = 10 ifTrue: [ self replaceSlice: 'בײט' ].
											among1 = 11 ifTrue: [ self replaceSlice: 'בײס' ].
											among1 = 12 ifTrue: [ self replaceSlice: 'װײז' ].
											among1 = 13 ifTrue: [ self replaceSlice: 'טרײב' ].
											among1 = 14 ifTrue: [ self replaceSlice: 'לײט' ].
											among1 = 15 ifTrue: [ self replaceSlice: 'קלײב' ].
											among1 = 16 ifTrue: [ self replaceSlice: 'רײב' ].
											among1 = 17 ifTrue: [ self replaceSlice: 'רײס' ].
											among1 = 18 ifTrue: [ self replaceSlice: 'שװײג' ].
											among1 = 19 ifTrue: [ self replaceSlice: 'שמײס' ].
											among1 = 20 ifTrue: [ self replaceSlice: 'שנײד' ].
											among1 = 21 ifTrue: [ self replaceSlice: 'בינד' ].
											among1 = 22 ifTrue: [ self replaceSlice: 'װיטש' ].
											among1 = 23 ifTrue: [ self replaceSlice: 'זינג' ].
											among1 = 24 ifTrue: [ self replaceSlice: 'טרינק' ].
											among1 = 25 ifTrue: [ self replaceSlice: 'צװינג' ].
											among1 = 26 ifTrue: [ self replaceSlice: 'שלינג' ].
											among1 = 27 ifTrue: [ self replaceSlice: 'בײג' ].
											among1 = 28 ifTrue: [ self replaceSlice: 'הײב' ].
											among1 = 29 ifTrue: [ self replaceSlice: 'פארליר' ].
											among1 = 30 ifTrue: [ self replaceSlice: 'שטײ' ].
											among1 = 31 ifTrue: [ self replaceSlice: 'שװער' ].
											among1 = 32 ifTrue: [ self replaceSlice: 'ברענג' ].
											(among1 ~= 33 or: [
													 self r1 and: [
															 self replaceSlice: 'ה'.
															 true ] ]) and: [
													among1 ~= 34 or: [
															cursor6 := limit - cursor.
															cursor4 := limit - cursor.
															(((self readBack: 'ג') or: [
																	  cursor := limit - cursor4.
																	  self readBack: 'ש' ]) and: [
																	 cursor5 := limit - cursor.
																	 (self r1plus3 and: [
																			  self replaceSlice: 'יס'.
																			  true ]) or: [
																			 cursor := limit - cursor5.
																			 true ] ]) or: [
																	cursor := limit - cursor6.
																	self r1 and: [
																			self replaceSlice: ''.
																			true ] ] ] ] ] ] ] ] ].
	cursor := limit - cursor1.
	cursor7 := limit - cursor.
	sliceEnd := cursor.
	among3 := self findBack: self standardSuffixAmong3.
	among3 > 0 and: [
			sliceStart := cursor.
			(among3 ~= 1 or: [
					 self r1 and: [
							 self replaceSlice: ''.
							 true ] ]) and: [
					among3 ~= 2 or: [
							self r1 and: [
									(self readBackIn: self consonant) and: [
											self replaceSlice: ''.
											true ] ] ] ] ].
	cursor := limit - cursor7.
	cursor8 := limit - cursor.
	sliceEnd := cursor.
	among4 := self findBack: self standardSuffixAmong4.
	among4 > 0 and: [
			sliceStart := cursor.
			among4 ~= 1 or: [
					self r1 and: [
							self replaceSlice: ''.
							true ] ] ].
	cursor := limit - cursor8.
	cursor9 := limit - cursor.
	[
		cursor10 := limit - cursor.
		[
			cursor11 := limit - cursor.
			sliceEnd := cursor.
			cursor12 := limit - cursor.
			(found1 := ((self readBack: 'GE') or: [
					            cursor := limit - cursor12.
					            self readBack: 'TSU' ]) and: [
					           sliceStart := cursor.
					           self replaceSlice: ''.
					           true ]) or: [
					cursor := limit - cursor11.
					cursor <= limitBackward ] ] whileFalse: [ cursor := cursor - 1 ].
		found1 and: [
				cursor := limit - cursor11.
				true ] ] whileTrue.
	cursor := limit - cursor10.
	cursor := limit - cursor9.
	^ true
]

{ #category : 'tables' }
SnowballYiddishStemmer >> standardSuffixAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'ערס' 1 ) #( 'ענ' 1 ) #( 'נס' 1 ) #( 'ענערס' 1 ) #( 'עס' 1 ) #( 'ע' 1 ) #( 'נ' 1 ) #( 'ס' 1 ) #( 'עמ' 1 ) #( 'ער' 1 )
			     #( 'יע' 2 ) #( 'יעס' 3 ) #( 'ענע' 4 ) #( 'ענעמ' 4 ) #( 'ענער' 4 ) #( 'ענס' 4 ) #( 'ט' 1 ) #( 'טנ' 5 ) #( 'טע' 5 )
			     #( 'טער' 5 ) #( 'טס' 5 ) #( 'טנס' 5 ) #( 'טענע' 5 ) #( 'טענעמ' 5 ) #( 'טענער' 5 ) #( 'עט' 1 ) #( 'עטנ' 1 ) #( 'עטס' 1 )
			     #( 'עטע' 1 ) #( 'עטער' 1 ) #( 'גײנ' 6 ) #( 'גאנגענ' 6 ) #( 'נומענ' 7 ) #( 'שריבנ' 8 ) #( 'GEמיטנ' 9 ) #( 'GEביטנ' 10 )
			     #( 'GEביסנ' 11 ) #( 'װיזנ' 12 ) #( 'טריבנ' 13 ) #( 'GEליטנ' 14 ) #( 'קליבנ' 15 ) #( 'ריבנ' 16 ) #( 'GEריסנ' 17 )
			     #( 'שװיגנ' 18 ) #( 'שמיסנ' 19 ) #( 'שניטנ' 20 ) #( 'בונדנ' 21 ) #( 'װוטשנ' 22 ) #( 'זונגנ' 23 ) #( 'טרונקנ' 24 )
			     #( 'צװונגנ' 25 ) #( 'שלונגנ' 26 ) #( 'בױגנ' 27 ) #( 'הױבנ' 28 ) #( 'פארלױרנ' 29 ) #( 'שטאנענ' 30 ) #( 'שװױרנ' 31 )
			     #( 'בראכט' 32 ) #( 'ונג' 1 ) #( 'הײט' 1 ) #( 'קײט' 1 ) #( 'יקײט' 1 ) #( 'שאפט' 1 ) #( 'יזמ' 1 ) #( 'יזמענ' 1 )
			     #( 'ימ' 1 ) #( 'ות' 33 ) #( 'עלעכ' 1 ) #( 'עלע' 1 ) #( 'לעכ' 1 ) #( 'עלעס' 1 ) #( 'עלענ' 1 ) #( 'יסט' 34 ) #( 'יסטנ'
			        1 ) #( 'סטו' 1 ) #( 'סטער' 1 ) #( 'סטע' 1 ) #( 'סטנ' 1 ) #( 'סט' 1 ) )
]

{ #category : 'tables' }
SnowballYiddishStemmer >> standardSuffixAmong2 [

	^ self
		  among: 8
		  endings:
			  #( #( 'גאנג' 1 ) #( 'נומ' 2 ) #( 'מיט' 3 ) #( 'ביט' 4 ) #( 'ביס' 5 ) #( 'װיז' 6 ) #( 'טריב' 7 ) #( 'ליט' 8 ) #( 'קליב' 9 )
			     #( 'ריב' 10 ) #( 'ריס' 11 ) #( 'שװיג' 12 ) #( 'שמיס' 13 ) #( 'שניט' 14 ) #( 'שריב' 15 ) #( 'בונד' 16 ) #( 'װוטש' 17 )
			     #( 'זונג' 18 ) #( 'טרונק' 19 ) #( 'צװונג' 20 ) #( 'שלונג' 21 ) #( 'בױג' 22 ) #( 'הױב' 23 ) #( 'פארלױר' 24 )
			     #( 'שטאנ' 25 ) #( 'שװױר' 26 ) )
]

{ #category : 'tables' }
SnowballYiddishStemmer >> standardSuffixAmong3 [

	^ self among: 10 endings: #( #( 'ונג' 1 ) #( 'הײט' 1 ) #( 'קײט' 1 ) #( 'יקײט' 1 ) #( 'שאפט' 1 ) #( 'ל' 2 ) )
]

{ #category : 'tables' }
SnowballYiddishStemmer >> standardSuffixAmong4 [

	^ self
		  among: 11
		  endings:
		  #( #( 'יג' 1 ) #( 'יק' 1 ) #( 'יש' 1 ) #( 'ניק' 1 ) #( 'דיק' 1 ) #( 'בליק' 2 ) #( 'גליק' 2 ) #( 'נדיק' 1 ) #( 'ענדיק' 1 ) )
]

{ #category : 'routines' }
SnowballYiddishStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	cursor1 := cursor.
	self prelude.
	cursor := cursor1.
	cursor2 := cursor.
	self markRegions.
	cursor := cursor2.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	self standardSuffix.
	cursor := limit - cursor3.
	cursor := limitBackward.
	^ true
]

{ #category : 'tables' }
SnowballYiddishStemmer >> vowel [

	^ self grouping: 3 characters: 'אויעױײ'
]
