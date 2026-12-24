"
I am the algorithm `persian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'persian') stem: 'خورنده'. ""'خور'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/persian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballPersianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'removeVerbPersonEndings',
		'sawPresentPrefix'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballPersianStemmer class >> languageCodes [

	^ #( 'persian' 'fa' 'fas' 'per' )
]

{ #category : 'accessing' }
SnowballPersianStemmer class >> tableCount [

	^ 8
]

{ #category : 'routines' }
SnowballPersianStemmer >> anException [

	| among1 |
	among1 := self findBack: self anExceptionAmong1.
	^ among1 > 0 and: [ cursor <= limitBackward ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> anExceptionAmong1 [

	^ self
		  among: 4
		  endings: #( #( 'آلمان' 1 ) #( 'آسمان' 1 ) #( 'ایمان' 1 ) #( 'ایشان' 1 ) #( 'امکان' 1 ) #( 'اصفهان' 1 ) #( 'آذربایجان'
			        1 ) #( 'بیان' 1 ) #( 'پایان' 1 ) #( 'پیمان' 1 ) #( 'جریان' 1 ) #( 'درمان' 1 ) #( 'رمان' 1 ) #( 'زندان' 1 )
			     #( 'سازمان' 1 ) #( 'سلطان' 1 ) #( 'گیلان' 1 ) #( 'قهرمان' 1 ) #( 'کرمان' 1 ) #( 'خاندان' 1 ) #( 'لبنان' 1 ) #( 'میزان'
			        1 ) #( 'مسلمان' 1 ) #( 'نشان' 1 ) #( 'همدان' 1 ) #( 'یونان' 1 ) #( 'کهکشان' 1 ) #( 'آتشفشان' 1 ) #( 'پریشان' 1 )
			     #( 'درخشان' 1 ) #( 'همزمان' 1 ) #( 'ساختمان' 1 ) #( 'سلیمان' 1 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> deleteZWNJ [

	| cursor1 cursor2 found1 |
	[
		cursor1 := cursor.
		[
			cursor2 := cursor.
			sliceStart := cursor.
			(found1 := (self read: '‌') and: [
					           sliceEnd := cursor.
					           self replaceSlice: ''.
					           true ]) or: [
					cursor := cursor2.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor2.
				true ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'initialization' }
SnowballPersianStemmer >> initialize [

	super initialize.
	p1 := 0.
	removeVerbPersonEndings := false.
	sawPresentPrefix := false
]

{ #category : 'routines' }
SnowballPersianStemmer >> irregularNoun [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self irregularNounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'خبر' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'استاد' ].
			  true ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> irregularNounAmong1 [

	^ self among: 5 endings: #( #( 'اخبار' 1 ) #( 'اساتید' 2 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> normalizeCharacters [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self normalizeCharactersAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'ک' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'ی' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'ه' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'ا' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'و' ].
				among1 = 6 ifTrue: [ self replaceSlice: '' ].
				among1 ~= 7 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballPersianStemmer >> normalizeCharactersAmong1 [

	^ self
		  among: 1
		  strings:
		  #( #( 'ك' 1 ) #( 'ي' 2 ) #( 'ئ' 2 ) #( 'ة' 3 ) #( 'ہ' 3 ) #( 'أ' 4 ) #( 'إ' 4 ) #( 'ؤ' 5 ) #( '‍' 6 ) #( ' ' 6 ) #( '' 7 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> prefixes [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self prefixesAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  (among1 ~= 1 or: [
					   (self hop: 2) and: [
							   sawPresentPrefix := true.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  (self hop: 2) and: [
									  self replaceSlice: ''.
									  sawPresentPrefix := true.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> prefixesAmong1 [

	^ self among: 2 strings: #( #( 'نمی‌' 1 ) #( 'می‌' 2 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> protectLexicalAN [

	| cursor1 cursor2 among1 |
	cursor1 := limit - cursor.
	^ (self anException not and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  among1 := self findBack: self protectLexicalANAmong1.
			  (among1 > 0) not and: [
					  cursor := limit - cursor2.
					  true ] ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> protectLexicalANAmong1 [

	^ self among: 3 endings: #( #( 'ستان' 1 ) #( 'سان' 1 ) #( 'ران' 1 ) #( 'وان' 1 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballPersianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	sawPresentPrefix := false.
	cursor1 := cursor.
	self normalizeCharacters.
	cursor := cursor1.
	cursor2 := cursor.
	self prefixes.
	cursor := cursor2.
	cursor3 := cursor.
	self deleteZWNJ.
	cursor := cursor3.
	p1 := limit.
	cursor4 := cursor.
	(self hop: 3) and: [
			p1 := cursor.
			true ].
	cursor := cursor4.
	limitBackward := cursor.
	cursor := limit.
	[
		cursor5 := limit - cursor.
		cursor6 := limit - cursor.
		removeVerbPersonEndings := false.
		cursor7 := limit - cursor.
		(((sawPresentPrefix and: [
				   removeVerbPersonEndings := true.
				   true ]) or: [
				  cursor := limit - cursor7.
				  true ]) and: [
				 self protectLexicalAN and: [
						 cursor8 := limit - cursor.
						 self stemNounOrAdjective or: [
								 cursor := limit - cursor8.
								 self stemVerb ] ] ]) and: [
				cursor := limit - cursor6.
				true ] ] whileTrue.
	cursor := limit - cursor5.
	cursor := limitBackward.
	^ true
]

{ #category : 'routines' }
SnowballPersianStemmer >> stemNounOrAdjective [

	| cursor1 limit1 found1 among1 cursor2 cursor3 |
	cursor3 := limit - cursor.
	^ self irregularNoun or: [
			  cursor := limit - cursor3.
			  cursor1 := limit - cursor.
			  ((self moveBackTo: p1) and: [
					   limit1 := limitBackward.
					   limitBackward := cursor.
					   cursor := limit - cursor1.
					   true ]) and: [
					  sliceEnd := cursor.
					  among1 := self findBack: self stemNounOrAdjectiveAmong1.
					  found1 := among1 > 0 and: [
							            sliceStart := cursor.
							            among1 = 1 ifTrue: [ self replaceSlice: '' ].
							            among1 ~= 2 or: [
									            cursor2 := limit - cursor.
									            ((cursor <= limitBackward) not and: [
											             cursor := limit - cursor2.
											             true ]) and: [
											            self replaceSlice: ''.
											            true ] ] ].
					  limitBackward := limit1.
					  found1 ] ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> stemNounOrAdjectiveAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'ام' 1 ) #( 'اش' 1 ) #( 'یان' 1 ) #( 'گان' 1 ) #( 'های' 1 ) #( 'انی' 1 ) #( 'ها' 1 ) #( 'ات' 1 ) #( 'ان' 1 )
			     #( 'ین' 1 ) #( 'گاه' 1 ) #( 'بان' 1 ) #( 'گی' 1 ) #( 'یت' 1 ) #( 'یی' 1 ) #( 'ترین' 1 ) #( 'تر' 2 ) #( 'انه' 1 )
			     #( 'مند' 1 ) #( 'وار' 1 ) #( 'ناک' 1 ) #( 'گار' 1 ) )
]

{ #category : 'routines' }
SnowballPersianStemmer >> stemVerb [

	| among1 among2 cursor1 cursor2 cursor3 |
	cursor3 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self stemVerbAmong1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   self r1 and: [
					   self replaceSlice: ''.
					   true ] ]) or: [
			  cursor := limit - cursor3.
			  sliceEnd := cursor.
			  among2 := self findBack: self stemVerbAmong2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  (among2 ~= 1 or: [
							   removeVerbPersonEndings and: [
									   self r1 and: [
											   self replaceSlice: ''.
											   true ] ] ]) and: [
							  among2 = 2 ifTrue: [ self replaceSlice: 'رفت' ].
							  (among2 ~= 3 or: [
									   self r1 and: [
											   self replaceSlice: ''.
											   removeVerbPersonEndings := true.
											   true ] ]) and: [
									  (among2 ~= 4 or: [
											   cursor1 := limit - cursor.
											   ((cursor <= limitBackward) not and: [
													    cursor := limit - cursor1.
													    true ]) and: [
													   self replaceSlice: 'د'.
													   removeVerbPersonEndings := true.
													   true ] ]) and: [
											  among2 ~= 5 or: [
													  cursor2 := limit - cursor.
													  ((cursor <= limitBackward) not and: [
															   cursor := limit - cursor2.
															   true ]) and: [
															  self replaceSlice: 'ت'.
															  removeVerbPersonEndings := true.
															  true ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballPersianStemmer >> stemVerbAmong1 [

	^ self among: 7 endings: #( #( 'اید' 1 ) #( 'ایم' 1 ) #( 'اند' 1 ) #( 'است' 1 ) #( 'اس' 1 ) #( 'ای' 1 ) #( 'ید' 1 ) #( 'یم' 1 ) )
]

{ #category : 'tables' }
SnowballPersianStemmer >> stemVerbAmong2 [

	^ self
		  among: 8
		  endings: #( #( 'اند' 1 ) #( 'ید' 1 ) #( 'یم' 1 ) #( 'ام' 1 ) #( 'د' 1 ) #( 'م' 1 ) #( 'رفتم' 2 ) #( 'رفتی' 2 ) #( 'رفتیم'
			        2 ) #( 'رفتید' 2 ) #( 'رفتاند' 2 ) #( 'نده' 3 ) #( 'ان' 3 ) #( 'ده' 4 ) #( 'ته' 5 ) )
]
