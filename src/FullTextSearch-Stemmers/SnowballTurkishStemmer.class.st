"
I am the algorithm `turkish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'turkish') stem: 'kolaylıklar'. ""'kolaylık'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/turkish.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballTurkishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'continueStemmingNounSuffixes'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballTurkishStemmer class >> languageCodes [

	^ #( 'turkish' 'tr' 'tur' )
]

{ #category : 'accessing' }
SnowballTurkishStemmer class >> tableCount [

	^ 32
]

{ #category : 'routines' }
SnowballTurkishStemmer >> appendUToStemsEndingWithDOrG [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	sliceEnd := cursor.
	sliceStart := cursor.
	cursor1 := limit - cursor.
	^ ((self readBack: 'd') or: [
			   cursor := limit - cursor1.
			   self readBack: 'g' ]) and: [
			  (self goBackToIn: self vowel) and: [
					  cursor6 := limit - cursor.
					  cursor2 := limit - cursor.
					  (((self readBack: 'a') or: [
							    cursor := limit - cursor2.
							    self readBack: 'ı' ]) and: [
							   self replaceSlice: 'ı'.
							   true ]) or: [
							  cursor := limit - cursor6.
							  cursor3 := limit - cursor.
							  (((self readBack: 'e') or: [
									    cursor := limit - cursor3.
									    self readBack: 'i' ]) and: [
									   self replaceSlice: 'i'.
									   true ]) or: [
									  cursor := limit - cursor6.
									  cursor4 := limit - cursor.
									  (((self readBack: 'o') or: [
											    cursor := limit - cursor4.
											    self readBack: 'u' ]) and: [
											   self replaceSlice: 'u'.
											   true ]) or: [
											  cursor := limit - cursor6.
											  cursor5 := limit - cursor.
											  ((self readBack: 'ö') or: [
													   cursor := limit - cursor5.
													   self readBack: 'ü' ]) and: [
													  self replaceSlice: 'ü'.
													  true ] ] ] ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> checkVowelHarmony [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self goBackToIn: self vowel) and: [
			   cursor2 := limit - cursor.
			   ((self readBack: 'a') and: [ self goBackToIn: self vowel1 ]) or: [
					   cursor := limit - cursor2.
					   ((self readBack: 'e') and: [ self goBackToIn: self vowel2 ]) or: [
							   cursor := limit - cursor2.
							   ((self readBack: 'ı') and: [ self goBackToIn: self vowel3 ]) or: [
									   cursor := limit - cursor2.
									   ((self readBack: 'i') and: [ self goBackToIn: self vowel4 ]) or: [
											   cursor := limit - cursor2.
											   ((self readBack: 'o') and: [ self goBackToIn: self vowel5 ]) or: [
													   cursor := limit - cursor2.
													   ((self readBack: 'ö') and: [ self goBackToIn: self vowel6 ]) or: [
															   cursor := limit - cursor2.
															   ((self readBack: 'u') and: [ self goBackToIn: self vowel5 ]) or: [
																	   cursor := limit - cursor2.
																	   (self readBack: 'ü') and: [ self goBackToIn: self vowel6 ] ] ] ] ] ] ] ] ]) and: [
			  cursor := limit - cursor1.
			  true ]
]

{ #category : 'initialization' }
SnowballTurkishStemmer >> initialize [

	super initialize.
	continueStemmingNounSuffixes := false
]

{ #category : 'routines' }
SnowballTurkishStemmer >> isReservedWord [

	| cursor1 |
	^ (self readBack: 'ad') and: [
			  cursor1 := limit - cursor.
			  ((self readBack: 'soy') or: [
					   cursor := limit - cursor1.
					   true ]) and: [ cursor <= limitBackward ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markCAsInA [

	| among1 |
	among1 := self findBack: self markCAsInAAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markCAsInAAmong1 [

	^ self among: 28 endings: #( #( 'casına' 1 ) #( 'cesine' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markDA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markDAAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markDAAmong1 [

	^ self among: 15 endings: #( #( 'da' 1 ) #( 'de' 1 ) #( 'ta' 1 ) #( 'te' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markDAn [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markDAnAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markDAnAmong1 [

	^ self among: 17 endings: #( #( 'dan' 1 ) #( 'den' 1 ) #( 'tan' 1 ) #( 'ten' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markDUr [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markDUrAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markDUrAmong1 [

	^ self
		  among: 27
		  endings: #( #( 'tır' 1 ) #( 'tir' 1 ) #( 'tur' 1 ) #( 'tür' 1 ) #( 'dır' 1 ) #( 'dir' 1 ) #( 'dur' 1 ) #( 'dür' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markKi [

	^ self readBack: 'ki'
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markLAr [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markLArAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markLArAmong1 [

	^ self among: 25 endings: #( #( 'ler' 1 ) #( 'lar' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markLArI [

	| among1 |
	among1 := self findBack: self markLArIAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markLArIAmong1 [

	^ self among: 10 endings: #( #( 'leri' 1 ) #( 'ları' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNAAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNAAmong1 [

	^ self among: 14 endings: #( #( 'na' 1 ) #( 'ne' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNU [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNUAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNUAmong1 [

	^ self among: 11 endings: #( #( 'nı' 1 ) #( 'ni' 1 ) #( 'nu' 1 ) #( 'nü' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNUn [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNUnAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalNConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNUnAmong1 [

	^ self among: 12 endings: #( #( 'ın' 1 ) #( 'in' 1 ) #( 'un' 1 ) #( 'ün' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNUz [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNUzAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNUzAmong1 [

	^ self among: 26 endings: #( #( 'nız' 1 ) #( 'niz' 1 ) #( 'nuz' 1 ) #( 'nüz' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNcA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNcAAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalNConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNcAAmong1 [

	^ self among: 20 endings: #( #( 'ca' 1 ) #( 'ce' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNdA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNdAAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNdAAmong1 [

	^ self among: 16 endings: #( #( 'nda' 1 ) #( 'nde' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markNdAn [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markNdAnAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markNdAnAmong1 [

	^ self among: 18 endings: #( #( 'ndan' 1 ) #( 'nden' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markPossessives [

	| among1 |
	among1 := self findBack: self markPossessivesAmong1.
	^ among1 > 0 and: [ self markSuffixWithOptionalUVowel ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markPossessivesAmong1 [

	^ self
		  among: 9
		  endings:
		  #( #( 'mız' 1 ) #( 'miz' 1 ) #( 'muz' 1 ) #( 'müz' 1 ) #( 'nız' 1 ) #( 'niz' 1 ) #( 'nuz' 1 ) #( 'nüz' 1 ) #( 'm' 1 )
		     #( 'n' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSU [

	^ self checkVowelHarmony and: [ (self readBackIn: self u) and: [ self markSuffixWithOptionalSConsonant ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSUn [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markSUnAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markSUnAmong1 [

	^ self among: 22 endings: #( #( 'sın' 1 ) #( 'sin' 1 ) #( 'sun' 1 ) #( 'sün' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSUnUz [

	| among1 |
	among1 := self findBack: self markSUnUzAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markSUnUzAmong1 [

	^ self among: 24 endings: #( #( 'sınız' 1 ) #( 'siniz' 1 ) #( 'sunuz' 1 ) #( 'sünüz' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSuffixWithOptionalNConsonant [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor4 := limit - cursor.
	^ ((self readBack: 'n') and: [
			   cursor1 := limit - cursor.
			   (self readBackIn: self vowel) and: [
					   cursor := limit - cursor1.
					   true ] ]) or: [
			  cursor := limit - cursor4.
			  cursor2 := limit - cursor.
			  ((self readBack: 'n') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self back and: [ self readBackIn: self vowel ]) and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSuffixWithOptionalSConsonant [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor4 := limit - cursor.
	^ ((self readBack: 's') and: [
			   cursor1 := limit - cursor.
			   (self readBackIn: self vowel) and: [
					   cursor := limit - cursor1.
					   true ] ]) or: [
			  cursor := limit - cursor4.
			  cursor2 := limit - cursor.
			  ((self readBack: 's') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self back and: [ self readBackIn: self vowel ]) and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSuffixWithOptionalUVowel [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor4 := limit - cursor.
	^ ((self readBackIn: self u) and: [
			   cursor1 := limit - cursor.
			   (self readBackNotIn: self vowel) and: [
					   cursor := limit - cursor1.
					   true ] ]) or: [
			  cursor := limit - cursor4.
			  cursor2 := limit - cursor.
			  ((self readBackIn: self u) not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self back and: [ self readBackNotIn: self vowel ]) and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markSuffixWithOptionalYConsonant [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor4 := limit - cursor.
	^ ((self readBack: 'y') and: [
			   cursor1 := limit - cursor.
			   (self readBackIn: self vowel) and: [
					   cursor := limit - cursor1.
					   true ] ]) or: [
			  cursor := limit - cursor4.
			  cursor2 := limit - cursor.
			  ((self readBack: 'y') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self back and: [ self readBackIn: self vowel ]) and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYAAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYAAmong1 [

	^ self among: 13 endings: #( #( 'a' 1 ) #( 'e' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYDU [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYDUAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYDUAmong1 [

	^ self
		  among: 29
		  endings:
			  #( #( 'tım' 1 ) #( 'tim' 1 ) #( 'tum' 1 ) #( 'tüm' 1 ) #( 'dım' 1 ) #( 'dim' 1 ) #( 'dum' 1 ) #( 'düm' 1 ) #( 'tın' 1 )
			     #( 'tin' 1 ) #( 'tun' 1 ) #( 'tün' 1 ) #( 'dın' 1 ) #( 'din' 1 ) #( 'dun' 1 ) #( 'dün' 1 ) #( 'tık' 1 ) #( 'tik' 1 )
			     #( 'tuk' 1 ) #( 'tük' 1 ) #( 'dık' 1 ) #( 'dik' 1 ) #( 'duk' 1 ) #( 'dük' 1 ) #( 'tı' 1 ) #( 'ti' 1 ) #( 'tu' 1 )
			     #( 'tü' 1 ) #( 'dı' 1 ) #( 'di' 1 ) #( 'du' 1 ) #( 'dü' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYU [

	^ self checkVowelHarmony and: [ (self readBackIn: self u) and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYUm [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYUmAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYUmAmong1 [

	^ self among: 21 endings: #( #( 'ım' 1 ) #( 'im' 1 ) #( 'um' 1 ) #( 'üm' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYUz [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYUzAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYUzAmong1 [

	^ self among: 23 endings: #( #( 'ız' 1 ) #( 'iz' 1 ) #( 'uz' 1 ) #( 'üz' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYken [

	^ (self readBack: 'ken') and: [ self markSuffixWithOptionalYConsonant ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYlA [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYlAAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYlAAmong1 [

	^ self among: 19 endings: #( #( 'la' 1 ) #( 'le' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYmUs [

	| among1 |
	^ self checkVowelHarmony and: [
			  among1 := self findBack: self markYmUsAmong1.
			  among1 > 0 and: [ self markSuffixWithOptionalYConsonant ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYmUsAmong1 [

	^ self among: 31 endings: #( #( 'mış' 1 ) #( 'miş' 1 ) #( 'muş' 1 ) #( 'müş' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> markYsA [

	| among1 |
	among1 := self findBack: self markYsAAmong1.
	^ among1 > 0 and: [ self markSuffixWithOptionalYConsonant ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> markYsAAmong1 [

	^ self
		  among: 30
		  endings: #( #( 'sam' 1 ) #( 'san' 1 ) #( 'sak' 1 ) #( 'sem' 1 ) #( 'sen' 1 ) #( 'sek' 1 ) #( 'sa' 1 ) #( 'se' 1 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> moreThanOneSyllableWord [

	| cursor1 count1 |
	cursor1 := cursor.
	count1 := 2.
	[ count1 > 0 and: [ self goPastIn: self vowel ] ] whileTrue: [ count1 := count1 - 1 ].
	^ count1 <= 0 and: [
			  cursor := cursor1.
			  true ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> postProcessLastConsonants [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self postProcessLastConsonantsAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'p' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'ç' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 't' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'k' ].
			  true ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> postProcessLastConsonantsAmong1 [

	^ self among: 32 endings: #( #( 'b' 1 ) #( 'c' 2 ) #( 'd' 3 ) #( 'ğ' 4 ) )
]

{ #category : 'routines' }
SnowballTurkishStemmer >> postlude [

	| cursor1 cursor2 cursor3 |
	limitBackward := cursor.
	cursor := limit.
	cursor1 := limit - cursor.
	^ ((self isReservedWord not and: [
			    cursor := limit - cursor1.
			    true ]) and: [
			   cursor2 := limit - cursor.
			   self appendUToStemsEndingWithDOrG.
			   cursor := limit - cursor2.
			   cursor3 := limit - cursor.
			   self postProcessLastConsonants.
			   cursor := limit - cursor3.
			   true ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> removeProperNounSuffix [

	| cursor1 cursor2 found1 cursor3 cursor4 cursor5 found2 |
	cursor1 := cursor.
	sliceStart := cursor.
	[
		cursor2 := cursor.
		cursor3 := cursor.
		(found1 := (self read: '''') not and: [
				           cursor := cursor3.
				           true ]) or: [
				cursor := cursor2.
				cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
	(found1 and: [
			 cursor := cursor2.
			 true ]) and: [
			sliceEnd := cursor.
			self replaceSlice: ''.
			true ].
	cursor := cursor1.
	cursor4 := cursor.
	(self hop: 2) and: [
			[
				cursor5 := cursor.
				(found2 := self read: '''') or: [
						cursor := cursor5.
						cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
			(found2 and: [
					 cursor := cursor5.
					 true ]) and: [
					sliceStart := cursor.
					cursor := limit.
					sliceEnd := cursor.
					self replaceSlice: ''.
					true ] ].
	cursor := cursor4.
	^ true
]

{ #category : 'routines' }
SnowballTurkishStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	cursor1 := cursor.
	self removeProperNounSuffix.
	cursor := cursor1.
	^ self moreThanOneSyllableWord and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor2 := limit - cursor.
			  self stemNominalVerbSuffixes.
			  cursor := limit - cursor2.
			  ((continueStemmingNounSuffixes and: [
					    cursor3 := limit - cursor.
					    self stemNounSuffixes.
					    cursor := limit - cursor3.
					    true ]) and: [
					   cursor := limitBackward.
					   true ]) and: [ self postlude ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> stemNominalVerbSuffixes [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 |
	sliceEnd := cursor.
	continueStemmingNounSuffixes := true.
	cursor10 := limit - cursor.
	cursor1 := limit - cursor.
	^ ((self markYmUs or: [
			    cursor := limit - cursor1.
			    self markYDU or: [
					    cursor := limit - cursor1.
					    self markYsA or: [
							    cursor := limit - cursor1.
							    self markYken ] ] ]) or: [
			   cursor := limit - cursor10.
			   (self markCAsInA and: [
					    cursor2 := limit - cursor.
					    (self markSUnUz or: [
							     cursor := limit - cursor2.
							     self markLAr or: [
									     cursor := limit - cursor2.
									     self markYUm or: [
											     cursor := limit - cursor2.
											     self markSUn or: [
													     cursor := limit - cursor2.
													     self markYUz or: [
															     cursor := limit - cursor2.
															     true ] ] ] ] ]) and: [ self markYmUs ] ]) or: [
					   cursor := limit - cursor10.
					   (self markLAr and: [
							    sliceStart := cursor.
							    self replaceSlice: ''.
							    cursor3 := limit - cursor.
							    sliceEnd := cursor.
							    cursor4 := limit - cursor.
							    ((self markDUr or: [
									      cursor := limit - cursor4.
									      self markYDU or: [
											      cursor := limit - cursor4.
											      self markYsA or: [
													      cursor := limit - cursor4.
													      self markYmUs ] ] ]) or: [
									     cursor := limit - cursor3.
									     true ]) and: [
									    continueStemmingNounSuffixes := false.
									    true ] ]) or: [
							   cursor := limit - cursor10.
							   (self markNUz and: [
									    cursor5 := limit - cursor.
									    self markYDU or: [
											    cursor := limit - cursor5.
											    self markYsA ] ]) or: [
									   cursor := limit - cursor10.
									   cursor6 := limit - cursor.
									   ((self markSUnUz or: [
											     cursor := limit - cursor6.
											     self markYUz or: [
													     cursor := limit - cursor6.
													     self markSUn or: [
															     cursor := limit - cursor6.
															     self markYUm ] ] ]) and: [
											    sliceStart := cursor.
											    self replaceSlice: ''.
											    cursor7 := limit - cursor.
											    sliceEnd := cursor.
											    self markYmUs or: [
													    cursor := limit - cursor7.
													    true ] ]) or: [
											   cursor := limit - cursor10.
											   self markDUr and: [
													   sliceStart := cursor.
													   self replaceSlice: ''.
													   cursor8 := limit - cursor.
													   sliceEnd := cursor.
													   cursor9 := limit - cursor.
													   ((self markSUnUz or: [
															     cursor := limit - cursor9.
															     self markLAr or: [
																	     cursor := limit - cursor9.
																	     self markYUm or: [
																			     cursor := limit - cursor9.
																			     self markSUn or: [
																					     cursor := limit - cursor9.
																					     self markYUz or: [
																							     cursor := limit - cursor9.
																							     true ] ] ] ] ]) and: [ self markYmUs ]) or: [
															   cursor := limit - cursor8.
															   true ] ] ] ] ] ] ]) and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> stemNounSuffixes [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 cursor15 cursor16 cursor17 cursor18 cursor19 cursor20 cursor21 cursor22 cursor23 cursor24 cursor25 cursor26 cursor27 |
	cursor27 := limit - cursor.
	sliceEnd := cursor.
	^ (self markLAr and: [
			   sliceStart := cursor.
			   self replaceSlice: ''.
			   cursor1 := limit - cursor.
			   self stemSuffixChainBeforeKi or: [
					   cursor := limit - cursor1.
					   true ] ]) or: [
			  cursor := limit - cursor27.
			  sliceEnd := cursor.
			  (self markNcA and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   cursor2 := limit - cursor.
					   cursor5 := limit - cursor.
					   sliceEnd := cursor.
					   ((self markLArI and: [
							     sliceStart := cursor.
							     self replaceSlice: ''.
							     true ]) or: [
							    cursor := limit - cursor5.
							    sliceEnd := cursor.
							    cursor3 := limit - cursor.
							    ((self markPossessives or: [
									      cursor := limit - cursor3.
									      self markSU ]) and: [
									     sliceStart := cursor.
									     self replaceSlice: ''.
									     cursor4 := limit - cursor.
									     sliceEnd := cursor.
									     (self markLAr and: [
											      sliceStart := cursor.
											      self replaceSlice: ''.
											      self stemSuffixChainBeforeKi ]) or: [
											     cursor := limit - cursor4.
											     true ] ]) or: [
									    cursor := limit - cursor5.
									    sliceEnd := cursor.
									    self markLAr and: [
											    sliceStart := cursor.
											    self replaceSlice: ''.
											    self stemSuffixChainBeforeKi ] ] ]) or: [
							   cursor := limit - cursor2.
							   true ] ]) or: [
					  cursor := limit - cursor27.
					  sliceEnd := cursor.
					  cursor6 := limit - cursor.
					  ((self markNdA or: [
							    cursor := limit - cursor6.
							    self markNA ]) and: [
							   cursor8 := limit - cursor.
							   (self markLArI and: [
									    sliceStart := cursor.
									    self replaceSlice: ''.
									    true ]) or: [
									   cursor := limit - cursor8.
									   (self markSU and: [
											    sliceStart := cursor.
											    self replaceSlice: ''.
											    cursor7 := limit - cursor.
											    sliceEnd := cursor.
											    (self markLAr and: [
													     sliceStart := cursor.
													     self replaceSlice: ''.
													     self stemSuffixChainBeforeKi ]) or: [
													    cursor := limit - cursor7.
													    true ] ]) or: [
											   cursor := limit - cursor8.
											   self stemSuffixChainBeforeKi ] ] ]) or: [
							  cursor := limit - cursor27.
							  sliceEnd := cursor.
							  cursor9 := limit - cursor.
							  ((self markNdAn or: [
									    cursor := limit - cursor9.
									    self markNU ]) and: [
									   cursor11 := limit - cursor.
									   (self markSU and: [
											    sliceStart := cursor.
											    self replaceSlice: ''.
											    cursor10 := limit - cursor.
											    sliceEnd := cursor.
											    (self markLAr and: [
													     sliceStart := cursor.
													     self replaceSlice: ''.
													     self stemSuffixChainBeforeKi ]) or: [
													    cursor := limit - cursor10.
													    true ] ]) or: [
											   cursor := limit - cursor11.
											   self markLArI ] ]) or: [
									  cursor := limit - cursor27.
									  sliceEnd := cursor.
									  (self markDAn and: [
											   sliceStart := cursor.
											   self replaceSlice: ''.
											   cursor12 := limit - cursor.
											   sliceEnd := cursor.
											   cursor15 := limit - cursor.
											   ((self markPossessives and: [
													     sliceStart := cursor.
													     self replaceSlice: ''.
													     cursor13 := limit - cursor.
													     sliceEnd := cursor.
													     (self markLAr and: [
															      sliceStart := cursor.
															      self replaceSlice: ''.
															      self stemSuffixChainBeforeKi ]) or: [
															     cursor := limit - cursor13.
															     true ] ]) or: [
													    cursor := limit - cursor15.
													    (self markLAr and: [
															     sliceStart := cursor.
															     self replaceSlice: ''.
															     cursor14 := limit - cursor.
															     self stemSuffixChainBeforeKi or: [
																	     cursor := limit - cursor14.
																	     true ] ]) or: [
															    cursor := limit - cursor15.
															    self stemSuffixChainBeforeKi ] ]) or: [
													   cursor := limit - cursor12.
													   true ] ]) or: [
											  cursor := limit - cursor27.
											  sliceEnd := cursor.
											  cursor16 := limit - cursor.
											  ((self markNUn or: [
													    cursor := limit - cursor16.
													    self markYlA ]) and: [
													   sliceStart := cursor.
													   self replaceSlice: ''.
													   cursor17 := limit - cursor.
													   cursor20 := limit - cursor.
													   sliceEnd := cursor.
													   ((self markLAr and: [
															     sliceStart := cursor.
															     self replaceSlice: ''.
															     self stemSuffixChainBeforeKi ]) or: [
															    cursor := limit - cursor20.
															    sliceEnd := cursor.
															    cursor18 := limit - cursor.
															    ((self markPossessives or: [
																	      cursor := limit - cursor18.
																	      self markSU ]) and: [
																	     sliceStart := cursor.
																	     self replaceSlice: ''.
																	     cursor19 := limit - cursor.
																	     sliceEnd := cursor.
																	     (self markLAr and: [
																			      sliceStart := cursor.
																			      self replaceSlice: ''.
																			      self stemSuffixChainBeforeKi ]) or: [
																			     cursor := limit - cursor19.
																			     true ] ]) or: [
																	    cursor := limit - cursor20.
																	    self stemSuffixChainBeforeKi ] ]) or: [
															   cursor := limit - cursor17.
															   true ] ]) or: [
													  cursor := limit - cursor27.
													  sliceEnd := cursor.
													  (self markLArI and: [
															   sliceStart := cursor.
															   self replaceSlice: ''.
															   true ]) or: [
															  cursor := limit - cursor27.
															  self stemSuffixChainBeforeKi or: [
																	  cursor := limit - cursor27.
																	  sliceEnd := cursor.
																	  cursor21 := limit - cursor.
																	  ((self markDA or: [
																			    cursor := limit - cursor21.
																			    self markYU or: [
																					    cursor := limit - cursor21.
																					    self markYA ] ]) and: [
																			   sliceStart := cursor.
																			   self replaceSlice: ''.
																			   cursor22 := limit - cursor.
																			   sliceEnd := cursor.
																			   cursor24 := limit - cursor.
																			   (((self markPossessives and: [
																					      sliceStart := cursor.
																					      self replaceSlice: ''.
																					      cursor23 := limit - cursor.
																					      sliceEnd := cursor.
																					      self markLAr or: [
																							      cursor := limit - cursor23.
																							      true ] ]) or: [
																					     cursor := limit - cursor24.
																					     self markLAr ]) and: [
																					    sliceStart := cursor.
																					    self replaceSlice: ''.
																					    sliceEnd := cursor.
																					    self stemSuffixChainBeforeKi ]) or: [
																					   cursor := limit - cursor22.
																					   true ] ]) or: [
																			  cursor := limit - cursor27.
																			  sliceEnd := cursor.
																			  cursor25 := limit - cursor.
																			  (self markPossessives or: [
																					   cursor := limit - cursor25.
																					   self markSU ]) and: [
																					  sliceStart := cursor.
																					  self replaceSlice: ''.
																					  cursor26 := limit - cursor.
																					  sliceEnd := cursor.
																					  (self markLAr and: [
																							   sliceStart := cursor.
																							   self replaceSlice: ''.
																							   self stemSuffixChainBeforeKi ]) or: [
																							  cursor := limit - cursor26.
																							  true ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'routines' }
SnowballTurkishStemmer >> stemSuffixChainBeforeKi [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 |
	sliceEnd := cursor.
	^ self markKi and: [
			  cursor11 := limit - cursor.
			  (self markDA and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   cursor1 := limit - cursor.
					   sliceEnd := cursor.
					   cursor4 := limit - cursor.
					   ((self markLAr and: [
							     sliceStart := cursor.
							     self replaceSlice: ''.
							     cursor2 := limit - cursor.
							     self stemSuffixChainBeforeKi or: [
									     cursor := limit - cursor2.
									     true ] ]) or: [
							    cursor := limit - cursor4.
							    self markPossessives and: [
									    sliceStart := cursor.
									    self replaceSlice: ''.
									    cursor3 := limit - cursor.
									    sliceEnd := cursor.
									    (self markLAr and: [
											     sliceStart := cursor.
											     self replaceSlice: ''.
											     self stemSuffixChainBeforeKi ]) or: [
											    cursor := limit - cursor3.
											    true ] ] ]) or: [
							   cursor := limit - cursor1.
							   true ] ]) or: [
					  cursor := limit - cursor11.
					  (self markNUn and: [
							   sliceStart := cursor.
							   self replaceSlice: ''.
							   cursor5 := limit - cursor.
							   sliceEnd := cursor.
							   cursor8 := limit - cursor.
							   ((self markLArI and: [
									     sliceStart := cursor.
									     self replaceSlice: ''.
									     true ]) or: [
									    cursor := limit - cursor8.
									    sliceEnd := cursor.
									    cursor6 := limit - cursor.
									    ((self markPossessives or: [
											      cursor := limit - cursor6.
											      self markSU ]) and: [
											     sliceStart := cursor.
											     self replaceSlice: ''.
											     cursor7 := limit - cursor.
											     sliceEnd := cursor.
											     (self markLAr and: [
													      sliceStart := cursor.
													      self replaceSlice: ''.
													      self stemSuffixChainBeforeKi ]) or: [
													     cursor := limit - cursor7.
													     true ] ]) or: [
											    cursor := limit - cursor8.
											    self stemSuffixChainBeforeKi ] ]) or: [
									   cursor := limit - cursor5.
									   true ] ]) or: [
							  cursor := limit - cursor11.
							  self markNdA and: [
									  cursor10 := limit - cursor.
									  (self markLArI and: [
											   sliceStart := cursor.
											   self replaceSlice: ''.
											   true ]) or: [
											  cursor := limit - cursor10.
											  (self markSU and: [
													   sliceStart := cursor.
													   self replaceSlice: ''.
													   cursor9 := limit - cursor.
													   sliceEnd := cursor.
													   (self markLAr and: [
															    sliceStart := cursor.
															    self replaceSlice: ''.
															    self stemSuffixChainBeforeKi ]) or: [
															   cursor := limit - cursor9.
															   true ] ]) or: [
													  cursor := limit - cursor10.
													  self stemSuffixChainBeforeKi ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballTurkishStemmer >> u [

	^ self grouping: 2 characters: 'ıiuü'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel [

	^ self grouping: 1 characters: 'aeıioöuü'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel1 [

	^ self grouping: 3 characters: 'aıou'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel2 [

	^ self grouping: 4 characters: 'eiöü'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel3 [

	^ self grouping: 5 characters: 'aı'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel4 [

	^ self grouping: 6 characters: 'ei'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel5 [

	^ self grouping: 7 characters: 'ou'
]

{ #category : 'tables' }
SnowballTurkishStemmer >> vowel6 [

	^ self grouping: 8 characters: 'öü'
]
