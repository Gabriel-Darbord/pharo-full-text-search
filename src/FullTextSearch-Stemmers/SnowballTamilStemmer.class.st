"
I am the algorithm `tamil` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'tamil') stem: 'சரவணபவ'. ""'சரவண'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/tamil.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballTamilStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'foundAMatch',
		'foundVetrumaiUrupu'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballTamilStemmer class >> languageCodes [

	^ #( 'tamil' 'ta' 'tam' )
]

{ #category : 'accessing' }
SnowballTamilStemmer class >> tableCount [

	^ 27
]

{ #category : 'routines' }
SnowballTamilStemmer >> fixEnding [

	| among1 cursor1 among2 cursor2 cursor3 among3 among4 among5 cursor4 among6 among7 cursor5 among8 cursor6 cursor7 |
	^ current size > 3 and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor7 := limit - cursor.
			  sliceEnd := cursor.
			  among1 := self findBack: self fixEndingAmong1.
			  ((among1 > 0 and: [
					    sliceStart := cursor.
					    among1 = 1 ifTrue: [ self replaceSlice: '' ].
					    (among1 ~= 2 or: [
							     cursor1 := limit - cursor.
							     among2 := self findBack: self fixEndingAmong2.
							     (among2 > 0 and: [
									      cursor := limit - cursor1.
									      true ]) and: [
									     self replaceSlice: ''.
									     true ] ]) and: [
							    among1 = 3 ifTrue: [ self replaceSlice: 'ள்' ].
							    among1 = 4 ifTrue: [ self replaceSlice: 'ல்' ].
							    among1 = 5 ifTrue: [ self replaceSlice: 'டு' ].
							    (among1 ~= 6 or: [
									     foundVetrumaiUrupu and: [
											     cursor2 := limit - cursor.
											     ((self readBack: 'ை') not and: [
													      cursor := limit - cursor2.
													      true ]) and: [
													     self replaceSlice: 'ம்'.
													     true ] ] ]) and: [
									    among1 = 7 ifTrue: [ self replaceSlice: '்' ].
									    (among1 ~= 8 or: [
											     cursor3 := limit - cursor.
											     among3 := self findBack: self fixEndingAmong3.
											     ((among3 > 0) not and: [
													      cursor := limit - cursor3.
													      true ]) and: [
													     self replaceSlice: ''.
													     true ] ]) and: [
											    among1 ~= 9 or: [
													    among4 := self findBack: self fixEndingAmong4.
													    among4 > 0 and: [
															    among4 = 1 ifTrue: [ self replaceSlice: '' ].
															    among4 = 2 ifTrue: [ self replaceSlice: 'ம்' ].
															    true ] ] ] ] ] ]) or: [
					   cursor := limit - cursor7.
					   sliceEnd := cursor.
					   (self readBack: '்') and: [
							   cursor6 := limit - cursor.
							   among5 := self findBack: self fixEndingAmong5.
							   (among5 > 0 and: [
									    cursor4 := limit - cursor.
									    (((self readBack: '்') and: [
											      among6 := self findBack: self fixEndingAmong6.
											      among6 > 0 ]) or: [
											     cursor := limit - cursor4.
											     true ]) and: [
											    sliceStart := cursor.
											    self replaceSlice: ''.
											    true ] ]) or: [
									   cursor := limit - cursor6.
									   among7 := self findBack: self fixEndingAmong7.
									   (among7 > 0 and: [
											    sliceStart := cursor.
											    (self readBack: '்') and: [
													    self replaceSlice: ''.
													    true ] ]) or: [
											   cursor := limit - cursor6.
											   cursor5 := limit - cursor.
											   among8 := self findBack: self fixEndingAmong8.
											   (among8 > 0 and: [
													    cursor := limit - cursor5.
													    true ]) and: [
													   sliceStart := cursor.
													   self replaceSlice: ''.
													   true ] ] ] ] ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'ந்' 1 ) #( 'ந்த' 1 ) #( 'ந்த்' 1 ) #( 'ய்' 2 ) #( 'ட்ப்' 3 ) #( 'ட்க்' 3 ) #( 'ன்ற்' 4 ) #( 'ற்க்' 4 ) #( 'ட்ட்'
			        5 ) #( 'த்த்' 6 ) #( 'ுக்' 7 ) #( 'ுக்க்' 7 ) #( 'வ' 1 ) #( 'ய' 1 ) #( 'வ்' 1 ) #( 'னு' 8 ) #( 'ங்' 9 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong2 [

	^ self among: 3 endings: #( #( 'ை' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong3 [

	^ self among: 4 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong4 [

	^ self among: 5 endings: #( #( 'ை' 1 ) #( '்' 1 ) #( '' 2 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong5 [

	^ self among: 7 endings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'ட' 1 ) #( 'த' 1 ) #( 'ப' 1 ) #( 'ற' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong6 [

	^ self among: 8 endings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'ட' 1 ) #( 'த' 1 ) #( 'ப' 1 ) #( 'ற' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong7 [

	^ self
		  among: 9
		  endings:
		  #( #( 'ய' 1 ) #( 'ர' 1 ) #( 'ல' 1 ) #( 'வ' 1 ) #( 'ழ' 1 ) #( 'ள' 1 ) #( 'ஞ' 1 ) #( 'ண' 1 ) #( 'ந' 1 ) #( 'ம' 1 ) #( 'ன' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixEndingAmong8 [

	^ self among: 10 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) #( '்' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> fixEndings [

	| cursor1 cursor2 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		self fixEnding ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballTamilStemmer >> fixVaStart [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self fixVaStartAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'ஓ' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'ஒ' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'உ' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'ஊ' ].
			  true ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> fixVaStartAmong1 [

	^ self among: 1 strings: #( #( 'வோ' 1 ) #( 'வொ' 2 ) #( 'வு' 3 ) #( 'வூ' 4 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> hasMinLength [

	^ current size > 4
]

{ #category : 'initialization' }
SnowballTamilStemmer >> initialize [

	super initialize.
	foundAMatch := false.
	foundVetrumaiUrupu := false
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeCommandSuffixes [

	| among1 |
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  sliceEnd := cursor.
			  among1 := self findBack: self removeCommandSuffixesAmong1.
			  (among1 > 0 and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   true ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeCommandSuffixesAmong1 [

	^ self among: 16 endings: #( #( 'பி' 1 ) #( 'வி' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeCommonWordEndings [

	| among1 cursor1 among2 cursor2 |
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  sliceEnd := cursor.
			  among1 := self findBack: self removeCommonWordEndingsAmong1.
			  ((among1 > 0 and: [
					    sliceStart := cursor.
					    among1 = 1 ifTrue: [ self replaceSlice: '்' ].
					    (among1 ~= 2 or: [
							     cursor1 := limit - cursor.
							     among2 := self findBack: self removeCommonWordEndingsAmong2.
							     ((among2 > 0) not and: [
									      cursor := limit - cursor1.
									      true ]) and: [
									     self replaceSlice: '்'.
									     true ] ]) and: [
							    among1 = 3 ifTrue: [ self replaceSlice: '' ].
							    true ] ]) and: [
					   cursor := limitBackward.
					   true ]) and: [
					  cursor2 := cursor.
					  self fixEndings.
					  cursor := cursor2.
					  true ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeCommonWordEndingsAmong1 [

	^ self
		  among: 18
		  endings:
			  #( #( 'ுடன்' 1 ) #( 'ில்லை' 1 ) #( 'ிடம்' 1 ) #( 'ின்றி' 1 ) #( 'ாகி' 1 ) #( 'ாகிய' 1 ) #( 'ென்று' 1 ) #( 'ுள்ள' 1 )
			     #( 'ுடைய' 1 ) #( 'ுடை' 1 ) #( 'ெனும்' 1 ) #( 'ென' 1 ) #( 'ல்ல' 2 ) #( 'படு' 3 ) #( 'பட்ட' 3 ) #( 'பட்டு' 3 )
			     #( 'பட்டது' 3 ) #( 'பட்டண' 3 ) #( 'குரிய' 3 ) #( 'பற்றி' 3 ) #( 'விடு' 3 ) #( 'விட்டு' 3 ) #( 'படிதான' 3 ) #( 'படி' 3 )
			     #( 'தான' 3 ) #( 'ெல்லாம்' 3 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeCommonWordEndingsAmong2 [

	^ self among: 17 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removePluralSuffix [

	| among1 among2 cursor1 |
	limitBackward := cursor.
	cursor := limit.
	sliceEnd := cursor.
	among1 := self findBack: self removePluralSuffixAmong1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   (among1 ~= 1 or: [
					    cursor1 := limit - cursor.
					    among2 := self findBack: self removePluralSuffixAmong2.
					    (among2 > 0 and: [
							     self replaceSlice: 'ுங்'.
							     true ]) or: [
							    cursor := limit - cursor1.
							    self replaceSlice: '்'.
							    true ] ]) and: [
					   among1 = 2 ifTrue: [ self replaceSlice: 'ல்' ].
					   among1 = 3 ifTrue: [ self replaceSlice: 'ள்' ].
					   among1 = 4 ifTrue: [ self replaceSlice: '' ].
					   true ] ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removePluralSuffixAmong1 [

	^ self among: 14 endings: #( #( 'ுங்கள்' 1 ) #( 'ற்கள்' 2 ) #( 'ட்கள்' 3 ) #( 'கள்' 4 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removePluralSuffixAmong2 [

	^ self among: 13 endings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'ட' 1 ) #( 'த' 1 ) #( 'ப' 1 ) #( 'ற' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removePronounPrefixes [

	| among1 among2 cursor1 |
	sliceStart := cursor.
	among1 := self find: self removePronounPrefixesAmong1.
	^ among1 > 0 and: [
			  among2 := self find: self removePronounPrefixesAmong2.
			  among2 > 0 and: [
					  (self read: '்') and: [
							  sliceEnd := cursor.
							  self replaceSlice: ''.
							  cursor1 := cursor.
							  self fixVaStart.
							  cursor := cursor1.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removePronounPrefixesAmong1 [

	^ self among: 11 strings: #( #( 'அ' 1 ) #( 'இ' 1 ) #( 'உ' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removePronounPrefixesAmong2 [

	^ self
		  among: 12
		  strings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'த' 1 ) #( 'வ' 1 ) #( 'ந' 1 ) #( 'ப' 1 ) #( 'ம' 1 ) #( 'ய' 1 ) #( 'ங' 1 ) #( 'ஞ' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeQuestionPrefixes [

	| among1 cursor1 |
	sliceStart := cursor.
	^ (self read: 'எ') and: [
			  among1 := self find: self removeQuestionPrefixesAmong1.
			  among1 > 0 and: [
					  (self read: '்') and: [
							  sliceEnd := cursor.
							  self replaceSlice: ''.
							  cursor1 := cursor.
							  self fixVaStart.
							  cursor := cursor1.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeQuestionPrefixesAmong1 [

	^ self
		  among: 2
		  strings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'த' 1 ) #( 'வ' 1 ) #( 'ந' 1 ) #( 'ப' 1 ) #( 'ம' 1 ) #( 'ய' 1 ) #( 'ங' 1 ) #( 'ஞ' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeQuestionSuffixes [

	| cursor1 among1 cursor2 |
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  among1 := self findBack: self removeQuestionSuffixesAmong1.
			  among1 > 0 and: [
					  sliceStart := cursor.
					  self replaceSlice: '்'.
					  true ].
			  cursor := limit - cursor1.
			  cursor := limitBackward.
			  cursor2 := cursor.
			  self fixEndings.
			  cursor := cursor2.
			  true ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeQuestionSuffixesAmong1 [

	^ self among: 15 endings: #( #( 'ோ' 1 ) #( 'ே' 1 ) #( 'ா' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeTenseSuffix [

	| cursor1 cursor2 among1 cursor3 among2 cursor4 among3 cursor5 cursor6 cursor7 among4 cursor8 |
	foundAMatch := false.
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  among1 := self findBack: self removeTenseSuffixAmong1.
			  (among1 > 0 and: [
					   sliceStart := cursor.
					   among1 = 1 ifTrue: [ self replaceSlice: '' ].
					   ((among1 ~= 2 or: [
							     cursor3 := limit - cursor.
							     among2 := self findBack: self removeTenseSuffixAmong2.
							     ((among2 > 0) not and: [
									      cursor := limit - cursor3.
									      true ]) and: [
									     self replaceSlice: ''.
									     true ] ]) and: [
							    (among1 ~= 3 or: [
									     cursor4 := limit - cursor.
									     among3 := self findBack: self removeTenseSuffixAmong3.
									     ((among3 > 0) not and: [
											      cursor := limit - cursor4.
											      true ]) and: [
											     self replaceSlice: ''.
											     true ] ]) and: [
									    (among1 ~= 4 or: [
											     cursor5 := limit - cursor.
											     ((self readBack: 'ச') not and: [
													      cursor := limit - cursor5.
													      true ]) and: [
													     self replaceSlice: '்'.
													     true ] ]) and: [
											    among1 = 5 ifTrue: [ self replaceSlice: '்' ].
											    among1 ~= 6 or: [
													    cursor6 := limit - cursor.
													    ((self readBack: '்') and: [
															     cursor := limit - cursor6.
															     true ]) and: [
															    self replaceSlice: ''.
															    true ] ] ] ] ]) and: [
							   foundAMatch := true.
							   true ] ]) and: [
					  cursor := limit - cursor2.
					  true ].
			  cursor := limit - cursor1.
			  cursor7 := limit - cursor.
			  sliceEnd := cursor.
			  among4 := self findBack: self removeTenseSuffixAmong4.
			  among4 > 0 and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  foundAMatch := true.
					  true ].
			  cursor := limit - cursor7.
			  cursor := limitBackward.
			  cursor8 := cursor.
			  self fixEndings.
			  cursor := cursor8.
			  foundAMatch ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeTenseSuffixAmong1 [

	^ self
		  among: 26
		  endings:
			  #( #( 'கொண்டிர்' 1 ) #( 'படு' 1 ) #( 'மார்' 1 ) #( 'மின்' 1 ) #( 'னன்' 1 ) #( 'னான்' 1 ) #( 'னாள்' 1 ) #( 'னார்' 1 )
			     #( 'னள்' 1 ) #( 'வள்' 1 ) #( 'னர்' 1 ) #( 'வர்' 1 ) #( 'ன' 1 ) #( 'ப' 1 ) #( 'க' 1 ) #( 'த' 1 ) #( 'ய' 1 ) #( 'பன்' 1 )
			     #( 'பள்' 1 ) #( 'பர்' 1 ) #( 'ிற்று' 1 ) #( 'பம்' 1 ) #( 'னம்' 1 ) #( 'தும்' 1 ) #( 'றும்' 1 ) #( 'கும்' 1 ) #( 'னென்'
			        1 ) #( 'னை' 1 ) #( 'வை' 1 ) #( 'வன்' 2 ) #( 'து' 3 ) #( 'ான்' 4 ) #( 'ாள்' 5 ) #( 'ார்' 5 ) #( 'ேன்' 5 ) #( 'ா' 5 )
			     #( 'ாம்' 5 ) #( 'ெம்' 5 ) #( 'ேம்' 5 ) #( 'ோம்' 5 ) #( 'டும்' 5 ) #( 'ாய்' 5 ) #( 'னிர்' 5 ) #( 'ீர்' 5 ) #( 'ீயர்' 5 )
			     #( 'கு' 6 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeTenseSuffixAmong2 [

	^ self
		  among: 24
		  endings:
			  #( #( 'அ' 1 ) #( 'ஆ' 1 ) #( 'இ' 1 ) #( 'ஈ' 1 ) #( 'உ' 1 ) #( 'ஊ' 1 ) #( 'எ' 1 ) #( 'ஏ' 1 ) #( 'ஐ' 1 ) #( 'ஒ' 1 ) #( 'ஓ' 1 )
			     #( 'ஔ' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeTenseSuffixAmong3 [

	^ self among: 25 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeTenseSuffixAmong4 [

	^ self among: 27 endings: #( #( 'ாநின்ற' 1 ) #( 'ாநின்ற்' 1 ) #( 'கின்ற' 1 ) #( 'கின்ற்' 1 ) #( 'கிற' 1 ) #( 'கிற்' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeTenseSuffixes [

	| cursor1 |
	[
		cursor1 := cursor.
		self removeTenseSuffix ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeUm [

	| cursor1 |
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  sliceEnd := cursor.
			  (((self readBack: 'ும்') and: [
					    sliceStart := cursor.
					    self replaceSlice: '்'.
					    true ]) and: [
					   cursor := limitBackward.
					   true ]) and: [
					  cursor1 := cursor.
					  self fixEnding.
					  cursor := cursor1.
					  true ] ]
]

{ #category : 'routines' }
SnowballTamilStemmer >> removeVetrumaiUrupukal [

	| cursor1 among1 cursor2 cursor3 among2 cursor4 among3 cursor5 cursor6 among4 cursor7 among5 cursor8 cursor9 cursor10 cursor11 |
	foundVetrumaiUrupu := false.
	^ self hasMinLength and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor9 := limit - cursor.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  among1 := self findBack: self removeVetrumaiUrupukalAmong1.
			  (((((among1 > 0 and: [
					       sliceStart := cursor.
					       among1 = 1 ifTrue: [ self replaceSlice: '' ].
					       among1 = 2 ifTrue: [ self replaceSlice: '்' ].
					       (among1 ~= 3 or: [
							        cursor2 := limit - cursor.
							        ((self readBack: 'ம') not and: [
									         cursor := limit - cursor2.
									         true ]) and: [
									        self replaceSlice: '்'.
									        true ] ]) and: [
							       (among1 ~= 4 or: [
									        current size >= 7 and: [
											        self replaceSlice: '்'.
											        true ] ]) and: [
									       (among1 ~= 5 or: [
											        cursor3 := limit - cursor.
											        among2 := self findBack: self removeVetrumaiUrupukalAmong2.
											        ((among2 > 0) not and: [
													         cursor := limit - cursor3.
													         true ]) and: [
													        self replaceSlice: '்'.
													        true ] ]) and: [
											       (among1 ~= 6 or: [
													        cursor4 := limit - cursor.
													        among3 := self findBack: self removeVetrumaiUrupukalAmong3.
													        ((among3 > 0) not and: [
															         cursor := limit - cursor4.
															         true ]) and: [
															        self replaceSlice: ''.
															        true ] ]) and: [
													       among1 = 7 ifTrue: [ self replaceSlice: 'ி' ].
													       true ] ] ] ] ]) and: [
					      cursor := limit - cursor1.
					      true ]) or: [
					     cursor := limit - cursor9.
					     cursor5 := limit - cursor.
					     sliceEnd := cursor.
					     ((self readBack: 'ை') and: [
							      cursor8 := limit - cursor.
							      cursor6 := limit - cursor.
							      among4 := self findBack: self removeVetrumaiUrupukalAmong4.
							      (((among4 > 0) not and: [
									        cursor := limit - cursor6.
									        true ]) or: [
									       cursor := limit - cursor8.
									       cursor7 := limit - cursor.
									       among5 := self findBack: self removeVetrumaiUrupukalAmong5.
									       (among5 > 0 and: [ self readBack: '்' ]) and: [
											       cursor := limit - cursor7.
											       true ] ]) and: [
									      sliceStart := cursor.
									      self replaceSlice: '்'.
									      true ] ]) and: [
							     cursor := limit - cursor5.
							     true ] ]) and: [
					    foundVetrumaiUrupu := true.
					    cursor10 := limit - cursor.
					    sliceEnd := cursor.
					    (self readBack: 'ின்') and: [
							    sliceStart := cursor.
							    self replaceSlice: '்'.
							    true ].
					    cursor := limit - cursor10.
					    true ]) and: [
					   cursor := limitBackward.
					   true ]) and: [
					  cursor11 := cursor.
					  self fixEndings.
					  cursor := cursor11.
					  true ] ]
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeVetrumaiUrupukalAmong1 [

	^ self
		  among: 21
		  endings:
			  #( #( 'னை' 1 ) #( 'ொடு' 2 ) #( 'ோடு' 2 ) #( 'ில்' 2 ) #( 'ிற்' 2 ) #( 'ின்று' 2 ) #( 'ிருந்து' 2 ) #( 'விட' 2 ) #( 'ால்'
			        2 ) #( 'ுடை' 2 ) #( 'ாமல்' 2 ) #( 'ுள்' 2 ) #( 'ின்' 3 ) #( 'ிடம்' 4 ) #( 'ல்' 5 ) #( 'கண்' 1 ) #( 'முன்' 1 )
			     #( 'மேல்' 1 ) #( 'மேற்' 1 ) #( 'கீழ்' 1 ) #( 'து' 6 ) #( 'ீ' 7 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeVetrumaiUrupukalAmong2 [

	^ self among: 19 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeVetrumaiUrupukalAmong3 [

	^ self among: 20 endings: #( #( 'ா' 1 ) #( 'ி' 1 ) #( 'ீ' 1 ) #( 'ெ' 1 ) #( 'ே' 1 ) #( 'ு' 1 ) #( 'ூ' 1 ) #( 'ை' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeVetrumaiUrupukalAmong4 [

	^ self among: 22 endings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'ட' 1 ) #( 'த' 1 ) #( 'ப' 1 ) #( 'ற' 1 ) )
]

{ #category : 'tables' }
SnowballTamilStemmer >> removeVetrumaiUrupukalAmong5 [

	^ self among: 23 endings: #( #( 'க' 1 ) #( 'ச' 1 ) #( 'ட' 1 ) #( 'த' 1 ) #( 'ப' 1 ) #( 'ற' 1 ) )
]

{ #category : 'routines' }
SnowballTamilStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 |
	foundVetrumaiUrupu := false.
	cursor1 := cursor.
	self fixEnding.
	cursor := cursor1.
	^ self hasMinLength and: [
			  cursor2 := cursor.
			  self removeQuestionPrefixes.
			  cursor := cursor2.
			  cursor3 := cursor.
			  self removePronounPrefixes.
			  cursor := cursor3.
			  cursor4 := cursor.
			  self removeQuestionSuffixes.
			  cursor := cursor4.
			  cursor5 := cursor.
			  self removeUm.
			  cursor := cursor5.
			  cursor6 := cursor.
			  self removeCommonWordEndings.
			  cursor := cursor6.
			  cursor7 := cursor.
			  self removeVetrumaiUrupukal.
			  cursor := cursor7.
			  cursor8 := cursor.
			  self removePluralSuffix.
			  cursor := cursor8.
			  cursor9 := cursor.
			  self removeCommandSuffixes.
			  cursor := cursor9.
			  cursor10 := cursor.
			  self removeTenseSuffixes.
			  cursor := cursor10.
			  true ]
]
