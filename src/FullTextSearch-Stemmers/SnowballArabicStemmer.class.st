"
I am the algorithm `arabic` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'arabic') stem: 'الكتابات'. ""'كتاب'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/arabic.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballArabicStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'isDefined',
		'isNoun',
		'isVerb'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballArabicStemmer class >> languageCodes [

	^ #( 'arabic' 'ar' 'ara' )
]

{ #category : 'accessing' }
SnowballArabicStemmer class >> tableCount [

	^ 22
]

{ #category : 'routines' }
SnowballArabicStemmer >> checks1 [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self checks1Among1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 1 or: [
					   current size > 4 and: [
							   isNoun := true.
							   isVerb := false.
							   isDefined := true.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  current size > 3 and: [
									  isNoun := true.
									  isVerb := false.
									  isDefined := true.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> checks1Among1 [

	^ self among: 4 strings: #( #( 'بال' 1 ) #( 'كال' 1 ) #( 'لل' 2 ) #( 'ال' 2 ) )
]

{ #category : 'initialization' }
SnowballArabicStemmer >> initialize [

	super initialize.
	isDefined := false.
	isNoun := false.
	isVerb := false
]

{ #category : 'routines' }
SnowballArabicStemmer >> normalizePost [

	| cursor1 among1 cursor2 cursor3 among2 cursor4 |
	cursor1 := cursor.
	limitBackward := cursor.
	cursor := limit.
	sliceEnd := cursor.
	among1 := self findBack: self normalizePostAmong1.
	(among1 > 0 and: [
			 sliceStart := cursor.
			 self replaceSlice: 'ء'.
			 true ]) and: [
			cursor := limitBackward.
			true ].
	cursor := cursor1.
	cursor2 := cursor.
	[
		cursor3 := cursor.
		cursor4 := cursor.
		sliceStart := cursor.
		among2 := self find: self normalizePostAmong2.
		(among2 > 0 and: [
				 sliceEnd := cursor.
				 among2 = 1 ifTrue: [ self replaceSlice: 'ا' ].
				 among2 = 2 ifTrue: [ self replaceSlice: 'و' ].
				 among2 = 3 ifTrue: [ self replaceSlice: 'ي' ].
				 true ]) or: [
				cursor := cursor4.
				self next ] ] whileTrue.
	cursor := cursor3.
	cursor := cursor2.
	^ true
]

{ #category : 'tables' }
SnowballArabicStemmer >> normalizePostAmong1 [

	^ self among: 2 endings: #( #( 'أ' 1 ) #( 'إ' 1 ) #( 'آ' 1 ) #( 'ؤ' 1 ) #( 'ئ' 1 ) )
]

{ #category : 'tables' }
SnowballArabicStemmer >> normalizePostAmong2 [

	^ self among: 3 strings: #( #( 'أ' 1 ) #( 'إ' 1 ) #( 'آ' 1 ) #( 'ؤ' 2 ) #( 'ئ' 3 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> normalizePre [

	| cursor1 cursor2 among1 cursor3 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		cursor3 := cursor.
		sliceStart := cursor.
		among1 := self find: self normalizePreAmong1.
		(among1 > 0 and: [
				 sliceEnd := cursor.
				 among1 = 1 ifTrue: [ self replaceSlice: '' ].
				 among1 = 2 ifTrue: [ self replaceSlice: '0' ].
				 among1 = 3 ifTrue: [ self replaceSlice: '1' ].
				 among1 = 4 ifTrue: [ self replaceSlice: '2' ].
				 among1 = 5 ifTrue: [ self replaceSlice: '3' ].
				 among1 = 6 ifTrue: [ self replaceSlice: '4' ].
				 among1 = 7 ifTrue: [ self replaceSlice: '5' ].
				 among1 = 8 ifTrue: [ self replaceSlice: '6' ].
				 among1 = 9 ifTrue: [ self replaceSlice: '7' ].
				 among1 = 10 ifTrue: [ self replaceSlice: '8' ].
				 among1 = 11 ifTrue: [ self replaceSlice: '9' ].
				 among1 = 12 ifTrue: [ self replaceSlice: 'ء' ].
				 among1 = 13 ifTrue: [ self replaceSlice: 'أ' ].
				 among1 = 14 ifTrue: [ self replaceSlice: 'إ' ].
				 among1 = 15 ifTrue: [ self replaceSlice: 'ئ' ].
				 among1 = 16 ifTrue: [ self replaceSlice: 'آ' ].
				 among1 = 17 ifTrue: [ self replaceSlice: 'ؤ' ].
				 among1 = 18 ifTrue: [ self replaceSlice: 'ا' ].
				 among1 = 19 ifTrue: [ self replaceSlice: 'ب' ].
				 among1 = 20 ifTrue: [ self replaceSlice: 'ة' ].
				 among1 = 21 ifTrue: [ self replaceSlice: 'ت' ].
				 among1 = 22 ifTrue: [ self replaceSlice: 'ث' ].
				 among1 = 23 ifTrue: [ self replaceSlice: 'ج' ].
				 among1 = 24 ifTrue: [ self replaceSlice: 'ح' ].
				 among1 = 25 ifTrue: [ self replaceSlice: 'خ' ].
				 among1 = 26 ifTrue: [ self replaceSlice: 'د' ].
				 among1 = 27 ifTrue: [ self replaceSlice: 'ذ' ].
				 among1 = 28 ifTrue: [ self replaceSlice: 'ر' ].
				 among1 = 29 ifTrue: [ self replaceSlice: 'ز' ].
				 among1 = 30 ifTrue: [ self replaceSlice: 'س' ].
				 among1 = 31 ifTrue: [ self replaceSlice: 'ش' ].
				 among1 = 32 ifTrue: [ self replaceSlice: 'ص' ].
				 among1 = 33 ifTrue: [ self replaceSlice: 'ض' ].
				 among1 = 34 ifTrue: [ self replaceSlice: 'ط' ].
				 among1 = 35 ifTrue: [ self replaceSlice: 'ظ' ].
				 among1 = 36 ifTrue: [ self replaceSlice: 'ع' ].
				 among1 = 37 ifTrue: [ self replaceSlice: 'غ' ].
				 among1 = 38 ifTrue: [ self replaceSlice: 'ف' ].
				 among1 = 39 ifTrue: [ self replaceSlice: 'ق' ].
				 among1 = 40 ifTrue: [ self replaceSlice: 'ك' ].
				 among1 = 41 ifTrue: [ self replaceSlice: 'ل' ].
				 among1 = 42 ifTrue: [ self replaceSlice: 'م' ].
				 among1 = 43 ifTrue: [ self replaceSlice: 'ن' ].
				 among1 = 44 ifTrue: [ self replaceSlice: 'ه' ].
				 among1 = 45 ifTrue: [ self replaceSlice: 'و' ].
				 among1 = 46 ifTrue: [ self replaceSlice: 'ى' ].
				 among1 = 47 ifTrue: [ self replaceSlice: 'ي' ].
				 among1 = 48 ifTrue: [ self replaceSlice: 'لا' ].
				 among1 = 49 ifTrue: [ self replaceSlice: 'لأ' ].
				 among1 = 50 ifTrue: [ self replaceSlice: 'لإ' ].
				 among1 = 51 ifTrue: [ self replaceSlice: 'لآ' ].
				 true ]) or: [
				cursor := cursor3.
				self next ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballArabicStemmer >> normalizePreAmong1 [

	^ self
		  among: 1
		  strings:
			  #( #( 'ً' 1 ) #( 'ٌ' 1 ) #( 'ٍ' 1 ) #( 'َ' 1 ) #( 'ُ' 1 ) #( 'ِ' 1 ) #( 'ْ' 1 ) #( 'ّ' 1 ) #( 'ـ' 1 ) #( '٠' 2 ) #( '١' 3 )
			     #( '٢' 4 ) #( '٣' 5 ) #( '٤' 6 ) #( '٥' 7 ) #( '٦' 8 ) #( '٧' 9 ) #( '٨' 10 ) #( '٩' 11 ) #( 'ﺀ' 12 ) #( 'ﺃ' 13 )
			     #( 'ﺄ' 13 ) #( 'ﺇ' 14 ) #( 'ﺈ' 14 ) #( 'ﺋ' 15 ) #( 'ﺌ' 15 ) #( 'ﺉ' 15 ) #( 'ﺊ' 15 ) #( 'ﺁ' 16 ) #( 'ﺂ' 16 ) #( 'ﺅ' 17 )
			     #( 'ﺆ' 17 ) #( 'ﺍ' 18 ) #( 'ﺎ' 18 ) #( 'ﺏ' 19 ) #( 'ﺐ' 19 ) #( 'ﺑ' 19 ) #( 'ﺒ' 19 ) #( 'ﺓ' 20 ) #( 'ﺔ' 20 ) #( 'ﺗ' 21 )
			     #( 'ﺘ' 21 ) #( 'ﺕ' 21 ) #( 'ﺖ' 21 ) #( 'ﺛ' 22 ) #( 'ﺜ' 22 ) #( 'ﺚ' 22 ) #( 'ﺙ' 22 ) #( 'ﺟ' 23 ) #( 'ﺠ' 23 ) #( 'ﺝ' 23 )
			     #( 'ﺞ' 23 ) #( 'ﺣ' 24 ) #( 'ﺤ' 24 ) #( 'ﺡ' 24 ) #( 'ﺢ' 24 ) #( 'ﺧ' 25 ) #( 'ﺨ' 25 ) #( 'ﺥ' 25 ) #( 'ﺦ' 25 ) #( 'ﺩ' 26 )
			     #( 'ﺪ' 26 ) #( 'ﺫ' 27 ) #( 'ﺬ' 27 ) #( 'ﺭ' 28 ) #( 'ﺮ' 28 ) #( 'ﺯ' 29 ) #( 'ﺰ' 29 ) #( 'ﺳ' 30 ) #( 'ﺴ' 30 ) #( 'ﺱ' 30 )
			     #( 'ﺲ' 30 ) #( 'ﺷ' 31 ) #( 'ﺸ' 31 ) #( 'ﺵ' 31 ) #( 'ﺶ' 31 ) #( 'ﺻ' 32 ) #( 'ﺼ' 32 ) #( 'ﺹ' 32 ) #( 'ﺺ' 32 ) #( 'ﺿ' 33 )
			     #( 'ﻀ' 33 ) #( 'ﺽ' 33 ) #( 'ﺾ' 33 ) #( 'ﻃ' 34 ) #( 'ﻄ' 34 ) #( 'ﻁ' 34 ) #( 'ﻂ' 34 ) #( 'ﻇ' 35 ) #( 'ﻈ' 35 ) #( 'ﻅ' 35 )
			     #( 'ﻆ' 35 ) #( 'ﻋ' 36 ) #( 'ﻌ' 36 ) #( 'ﻉ' 36 ) #( 'ﻊ' 36 ) #( 'ﻏ' 37 ) #( 'ﻐ' 37 ) #( 'ﻍ' 37 ) #( 'ﻎ' 37 ) #( 'ﻓ' 38 )
			     #( 'ﻔ' 38 ) #( 'ﻑ' 38 ) #( 'ﻒ' 38 ) #( 'ﻗ' 39 ) #( 'ﻘ' 39 ) #( 'ﻕ' 39 ) #( 'ﻖ' 39 ) #( 'ﻛ' 40 ) #( 'ﻜ' 40 ) #( 'ﻙ' 40 )
			     #( 'ﻚ' 40 ) #( 'ﻟ' 41 ) #( 'ﻠ' 41 ) #( 'ﻝ' 41 ) #( 'ﻞ' 41 ) #( 'ﻣ' 42 ) #( 'ﻤ' 42 ) #( 'ﻡ' 42 ) #( 'ﻢ' 42 ) #( 'ﻧ' 43 )
			     #( 'ﻨ' 43 ) #( 'ﻥ' 43 ) #( 'ﻦ' 43 ) #( 'ﻫ' 44 ) #( 'ﻬ' 44 ) #( 'ﻩ' 44 ) #( 'ﻪ' 44 ) #( 'ﻭ' 45 ) #( 'ﻮ' 45 ) #( 'ﻯ' 46 )
			     #( 'ﻰ' 46 ) #( 'ﻳ' 47 ) #( 'ﻴ' 47 ) #( 'ﻱ' 47 ) #( 'ﻲ' 47 ) #( 'ﻻ' 48 ) #( 'ﻼ' 48 ) #( 'ﻷ' 49 ) #( 'ﻸ' 49 ) #( 'ﻹ' 50 )
			     #( 'ﻺ' 50 ) #( 'ﻵ' 51 ) #( 'ﻶ' 51 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep1 [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep1Among1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 1 or: [
					   current size > 3 and: [
							   self replaceSlice: 'أ'.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   current size > 3 and: [
									   self replaceSlice: 'آ'.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   current size > 3 and: [
											   self replaceSlice: 'ا'.
											   true ] ]) and: [
									  among1 ~= 4 or: [
											  current size > 3 and: [
													  self replaceSlice: 'إ'.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep1Among1 [

	^ self among: 5 strings: #( #( 'أأ' 1 ) #( 'أآ' 2 ) #( 'أؤ' 1 ) #( 'أا' 3 ) #( 'أإ' 4 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep2 [

	| among1 cursor1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep2Among1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  current size > 3 and: [
					  cursor1 := cursor.
					  ((self read: 'ا') not and: [
							   cursor := cursor1.
							   true ]) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep2Among1 [

	^ self among: 6 strings: #( #( 'ف' 1 ) #( 'و' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep3Verb [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep3VerbAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 1 or: [
					   current size > 4 and: [
							   self replaceSlice: 'ي'.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   current size > 4 and: [
									   self replaceSlice: 'ت'.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   current size > 4 and: [
											   self replaceSlice: 'ن'.
											   true ] ]) and: [
									  among1 ~= 4 or: [
											  current size > 4 and: [
													  self replaceSlice: 'أ'.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep3VerbAmong1 [

	^ self among: 9 strings: #( #( 'سي' 1 ) #( 'ست' 2 ) #( 'سن' 3 ) #( 'سأ' 4 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep3aNoun [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep3aNounAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 1 or: [
					   current size > 5 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  current size > 4 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep3aNounAmong1 [

	^ self among: 7 strings: #( #( 'بال' 1 ) #( 'كال' 1 ) #( 'لل' 2 ) #( 'ال' 2 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep3bNoun [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep3bNounAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 2 or: [
					   current size > 3 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 3 or: [
							   current size > 3 and: [
									   self replaceSlice: 'ب'.
									   true ] ]) and: [
							  among1 ~= 4 or: [
									  current size > 3 and: [
											  self replaceSlice: 'ك'.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep3bNounAmong1 [

	^ self among: 8 strings: #( #( 'با' 1 ) #( 'ب' 2 ) #( 'بب' 3 ) #( 'كك' 4 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> prefixStep4Verb [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixStep4VerbAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  current size > 4 and: [
					  isVerb := true.
					  isNoun := false.
					  self replaceSlice: 'است'.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> prefixStep4VerbAmong1 [

	^ self among: 10 strings: #( #( 'يست' 1 ) #( 'نست' 1 ) #( 'تست' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 count1 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 cursor15 cursor16 cursor17 cursor18 cursor19 |
	isNoun := true.
	isVerb := true.
	isDefined := false.
	cursor1 := cursor.
	self checks1.
	cursor := cursor1.
	cursor2 := cursor.
	self normalizePre.
	cursor := cursor2.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	cursor13 := limit - cursor.
	(isVerb and: [
			 cursor6 := limit - cursor.
			 count1 := 1.
			 [
				 cursor4 := limit - cursor.
				 self suffixVerbStep1 ] whileTrue: [ count1 := count1 - 1 ].
			 cursor := limit - cursor4.
			 (count1 <= 0 and: [
					  cursor5 := limit - cursor.
					  self suffixVerbStep2a or: [
							  cursor := limit - cursor5.
							  self suffixVerbStep2c or: [
									  cursor := limit - cursor5.
									  self back ] ] ]) or: [
					 cursor := limit - cursor6.
					 self suffixVerbStep2b or: [
							 cursor := limit - cursor6.
							 self suffixVerbStep2a ] ] ]) or: [
			cursor := limit - cursor13.
			(isNoun and: [
					 cursor7 := limit - cursor.
					 cursor12 := limit - cursor.
					 ((self suffixNounStep2c2 or: [
							   cursor := limit - cursor12.
							   cursor8 := limit - cursor.
							   ((isDefined not and: [
									     cursor := limit - cursor8.
									     true ]) and: [
									    self suffixNounStep1a and: [
											    cursor9 := limit - cursor.
											    self suffixNounStep2a or: [
													    cursor := limit - cursor9.
													    self suffixNounStep2b or: [
															    cursor := limit - cursor9.
															    self suffixNounStep2c1 or: [
																	    cursor := limit - cursor9.
																	    self back ] ] ] ] ]) or: [
									   cursor := limit - cursor12.
									   (self suffixNounStep1b and: [
											    cursor10 := limit - cursor.
											    self suffixNounStep2a or: [
													    cursor := limit - cursor10.
													    self suffixNounStep2b or: [
															    cursor := limit - cursor10.
															    self suffixNounStep2c1 ] ] ]) or: [
											   cursor := limit - cursor12.
											   cursor11 := limit - cursor.
											   ((isDefined not and: [
													     cursor := limit - cursor11.
													     true ]) and: [ self suffixNounStep2a ]) or: [
													   cursor := limit - cursor12.
													   self suffixNounStep2b ] ] ] ]) or: [
							  cursor := limit - cursor7.
							  true ]) and: [ self suffixNounStep3 ] ]) or: [
					cursor := limit - cursor13.
					self suffixAllAlefMaqsura ] ].
	cursor := limit - cursor3.
	cursor := limitBackward.
	cursor14 := cursor.
	cursor15 := cursor.
	(self prefixStep1 or: [
			 cursor := cursor15.
			 true ]) and: [
			cursor16 := cursor.
			(self prefixStep2 or: [
					 cursor := cursor16.
					 true ]) and: [
					cursor18 := cursor.
					self prefixStep3aNoun or: [
							cursor := cursor18.
							(isNoun and: [ self prefixStep3bNoun ]) or: [
									cursor := cursor18.
									isVerb and: [
											cursor17 := cursor.
											(self prefixStep3Verb or: [
													 cursor := cursor17.
													 true ]) and: [ self prefixStep4Verb ] ] ] ] ] ].
	cursor := cursor14.
	cursor19 := cursor.
	self normalizePost.
	cursor := cursor19.
	^ true
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixAllAlefMaqsura [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixAllAlefMaqsuraAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: 'ي'.
			  true ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixAllAlefMaqsuraAmong1 [

	^ self among: 22 endings: #( #( 'ى' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep1a [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep1aAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   current size >= 4 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   current size >= 5 and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 ~= 3 or: [
									  current size >= 6 and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep1aAmong1 [

	^ self
		  among: 11
		  endings:
		  #( #( 'ي' 1 ) #( 'ك' 1 ) #( 'ه' 1 ) #( 'نا' 2 ) #( 'كم' 2 ) #( 'ها' 2 ) #( 'هن' 2 ) #( 'هم' 2 ) #( 'كما' 3 ) #( 'هما' 3 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep1b [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep1bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size > 5 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep1bAmong1 [

	^ self among: 12 endings: #( #( 'ن' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep2a [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep2aAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size > 4 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep2aAmong1 [

	^ self among: 13 endings: #( #( 'ا' 1 ) #( 'ي' 1 ) #( 'و' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep2b [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep2bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size >= 5 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep2bAmong1 [

	^ self among: 14 endings: #( #( 'ات' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep2c1 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep2c1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size >= 4 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep2c1Among1 [

	^ self among: 15 endings: #( #( 'ت' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep2c2 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep2c2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size >= 4 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep2c2Among1 [

	^ self among: 16 endings: #( #( 'ة' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixNounStep3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixNounStep3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size >= 3 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixNounStep3Among1 [

	^ self among: 17 endings: #( #( 'ي' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixVerbStep1 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixVerbStep1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   current size >= 4 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   current size >= 5 and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 ~= 3 or: [
									  current size >= 6 and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixVerbStep1Among1 [

	^ self
		  among: 18
		  endings:
			  #( #( 'ه' 1 ) #( 'ك' 1 ) #( 'ني' 2 ) #( 'نا' 2 ) #( 'ها' 2 ) #( 'هم' 2 ) #( 'هن' 2 ) #( 'كم' 2 ) #( 'كن' 2 ) #( 'هما' 3 )
			     #( 'كما' 3 ) #( 'كمو' 3 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixVerbStep2a [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixVerbStep2aAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   current size >= 4 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   current size >= 5 and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   current size > 5 and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 ~= 4 or: [
											  current size >= 6 and: [
													  self replaceSlice: ''.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixVerbStep2aAmong1 [

	^ self
		  among: 19
		  endings:
			  #( #( 'ت' 1 ) #( 'ا' 1 ) #( 'ن' 1 ) #( 'ي' 1 ) #( 'نا' 2 ) #( 'تا' 2 ) #( 'تن' 2 ) #( 'ان' 3 ) #( 'ون' 3 ) #( 'ين' 3 )
			     #( 'تما' 4 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixVerbStep2b [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixVerbStep2bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  current size >= 5 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixVerbStep2bAmong1 [

	^ self among: 20 endings: #( #( 'وا' 1 ) #( 'تم' 1 ) )
]

{ #category : 'routines' }
SnowballArabicStemmer >> suffixVerbStep2c [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self suffixVerbStep2cAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   current size >= 4 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  current size >= 6 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballArabicStemmer >> suffixVerbStep2cAmong1 [

	^ self among: 21 endings: #( #( 'و' 1 ) #( 'تمو' 2 ) )
]
