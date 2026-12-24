"
I am the algorithm `dutch_porter` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'dutch_porter') stem: 'bespreking'. ""'besprek'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/dutch_porter.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballDutchPorterStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'eFound',
		'p1',
		'p2',
		'x'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballDutchPorterStemmer class >> languageCodes [

	^ #( 'dutch_porter' )
]

{ #category : 'accessing' }
SnowballDutchPorterStemmer class >> stopWords [

	^ #( 'aan' 'al' 'alles' 'als' 'altijd' 'andere' 'ben' 'bij' 'daar' 'dan' 'dat' 'de' 'der' 'deze' 'die' 'dit' 'doch' 'doen' 'door'
	     'dus' 'een' 'eens' 'en' 'er' 'ge' 'geen' 'geweest' 'haar' 'had' 'heb' 'hebben' 'heeft' 'hem' 'het' 'hier' 'hij' 'hoe' 'hun'
	     'iemand' 'iets' 'ik' 'in' 'is' 'ja' 'je' 'kan' 'kon' 'kunnen' 'maar' 'me' 'meer' 'men' 'met' 'mij' 'mijn' 'moet' 'na' 'naar'
	     'niet' 'niets' 'nog' 'nu' 'of' 'om' 'omdat' 'onder' 'ons' 'ook' 'op' 'over' 'reeds' 'te' 'tegen' 'toch' 'toen' 'tot' 'u' 'uit'
	     'uw' 'van' 'veel' 'voor' 'want' 'waren' 'was' 'wat' 'werd' 'wezen' 'wie' 'wil' 'worden' 'wordt' 'zal' 'ze' 'zelf' 'zich'
	     'zij' 'zijn' 'zo' 'zonder' 'zou' )
]

{ #category : 'accessing' }
SnowballDutchPorterStemmer class >> tableCount [

	^ 9
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> eEnding [

	| cursor1 |
	eFound := false.
	sliceEnd := cursor.
	^ (self readBack: 'e') and: [
			  sliceStart := cursor.
			  self r1 and: [
					  cursor1 := limit - cursor.
					  ((self readBackNotIn: self v) and: [
							   cursor := limit - cursor1.
							   true ]) and: [
							  self replaceSlice: ''.
							  eFound := true.
							  self undouble ] ] ]
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> enEnding [

	| cursor1 cursor2 |
	^ self r1 and: [
			  cursor2 := limit - cursor.
			  ((self readBackNotIn: self v) and: [
					   cursor := limit - cursor2.
					   cursor1 := limit - cursor.
					   (self readBack: 'gem') not and: [
							   cursor := limit - cursor1.
							   true ] ]) and: [
					  self replaceSlice: ''.
					  self undouble ] ]
]

{ #category : 'initialization' }
SnowballDutchPorterStemmer >> initialize [

	super initialize.
	eFound := false.
	p1 := 0.
	p2 := 0.
	x := 0
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> markRegions [

	| cursor1 cursor2 |
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	^ (((self hop: 3) and: [
			    x := cursor.
			    true ]) and: [
			   cursor := cursor1.
			   true ]) and: [
			  (self goPastIn: self v) and: [
					  (self goPastNotIn: self v) and: [
							  p1 := cursor.
							  cursor2 := cursor.
							  ((p1 < x and: [
									    p1 := x.
									    true ]) or: [
									   cursor := cursor2.
									   true ]) and: [
									  (self goPastIn: self v) and: [
											  (self goPastNotIn: self v) and: [
													  p2 := cursor.
													  true ] ] ] ] ] ]
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'y' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'i' ].
				among1 ~= 3 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> postludeAmong1 [

	^ self among: 5 strings: #( #( 'Y' 1 ) #( 'I' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> prelude [

	| cursor1 cursor2 among1 cursor3 cursor4 cursor5 cursor6 cursor7 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		sliceStart := cursor.
		among1 := self find: self preludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'o' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'u' ].
				among1 ~= 6 or: [ self next ] ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	cursor3 := cursor.
	sliceStart := cursor.
	^ (((self read: 'y') and: [
			    sliceEnd := cursor.
			    self replaceSlice: 'Y'.
			    true ]) or: [
			   cursor := cursor3.
			   true ]) and: [
			  [
				  cursor4 := cursor.
				  (self goPastIn: self v) and: [
						  cursor5 := cursor.
						  sliceStart := cursor.
						  cursor7 := cursor.
						  (((self read: 'i') and: [
								    sliceEnd := cursor.
								    cursor6 := cursor.
								    (self readIn: self v) and: [
										    self replaceSlice: 'I'.
										    true ].
								    cursor := cursor6.
								    true ]) or: [
								   cursor := cursor7.
								   (self read: 'y') and: [
										   sliceEnd := cursor.
										   self replaceSlice: 'Y'.
										   true ] ]) or: [
								  cursor := cursor5.
								  true ] ] ] whileTrue.
			  cursor := cursor4.
			  true ]
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> preludeAmong1 [

	^ self
		  among: 4
		  strings:
		  #( #( 'ä' 1 ) #( 'á' 1 ) #( 'ë' 2 ) #( 'é' 2 ) #( 'ï' 3 ) #( 'í' 3 ) #( 'ö' 4 ) #( 'ó' 4 ) #( 'ü' 5 ) #( 'ú' 5 ) #( '' 6 ) )
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> standardSuffix [

	| cursor1 among1 cursor2 cursor3 cursor4 cursor5 among2 cursor6 cursor7 cursor8 cursor9 cursor10 among3 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			(among1 ~= 1 or: [
					 self r1 and: [
							 self replaceSlice: 'heid'.
							 true ] ]) and: [
					(among1 ~= 2 or: [ self enEnding ]) and: [
							among1 ~= 3 or: [
									self r1 and: [
											(self readBackNotIn: self vJ) and: [
													self replaceSlice: ''.
													true ] ] ] ] ] ].
	cursor := limit - cursor1.
	cursor2 := limit - cursor.
	self eEnding.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	sliceEnd := cursor.
	(self readBack: 'heid') and: [
			sliceStart := cursor.
			self r2 and: [
					cursor4 := limit - cursor.
					((self readBack: 'c') not and: [
							 cursor := limit - cursor4.
							 true ]) and: [
							self replaceSlice: ''.
							sliceEnd := cursor.
							(self readBack: 'en') and: [
									sliceStart := cursor.
									self enEnding ] ] ] ].
	cursor := limit - cursor3.
	cursor5 := limit - cursor.
	sliceEnd := cursor.
	among2 := self findBack: self standardSuffixAmong2.
	among2 > 0 and: [
			sliceStart := cursor.
			(among2 ~= 1 or: [
					 self r2 and: [
							 self replaceSlice: ''.
							 cursor7 := limit - cursor.
							 sliceEnd := cursor.
							 ((self readBack: 'ig') and: [
									  sliceStart := cursor.
									  self r2 and: [
											  cursor6 := limit - cursor.
											  ((self readBack: 'e') not and: [
													   cursor := limit - cursor6.
													   true ]) and: [
													  self replaceSlice: ''.
													  true ] ] ]) or: [
									 cursor := limit - cursor7.
									 self undouble ] ] ]) and: [
					(among2 ~= 2 or: [
							 self r2 and: [
									 cursor8 := limit - cursor.
									 ((self readBack: 'e') not and: [
											  cursor := limit - cursor8.
											  true ]) and: [
											 self replaceSlice: ''.
											 true ] ] ]) and: [
							(among2 ~= 3 or: [
									 self r2 and: [
											 self replaceSlice: ''.
											 self eEnding ] ]) and: [
									(among2 ~= 4 or: [
											 self r2 and: [
													 self replaceSlice: ''.
													 true ] ]) and: [
											among2 ~= 5 or: [
													self r2 and: [
															eFound and: [
																	self replaceSlice: ''.
																	true ] ] ] ] ] ] ] ].
	cursor := limit - cursor5.
	cursor9 := limit - cursor.
	(self readBackNotIn: self vI) and: [
			cursor10 := limit - cursor.
			among3 := self findBack: self standardSuffixAmong3.
			((among3 > 0 and: [ self readBackNotIn: self v ]) and: [
					 cursor := limit - cursor10.
					 true ]) and: [
					sliceEnd := cursor.
					self back and: [
							sliceStart := cursor.
							self replaceSlice: ''.
							true ] ] ].
	cursor := limit - cursor9.
	^ true
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> standardSuffixAmong1 [

	^ self among: 7 endings: #( #( 'heden' 1 ) #( 'en' 2 ) #( 'ene' 2 ) #( 's' 3 ) #( 'se' 3 ) )
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> standardSuffixAmong2 [

	^ self among: 8 endings: #( #( 'end' 1 ) #( 'ing' 1 ) #( 'ig' 2 ) #( 'lijk' 3 ) #( 'baar' 4 ) #( 'bar' 5 ) )
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> standardSuffixAmong3 [

	^ self among: 9 endings: #( #( 'aa' 1 ) #( 'ee' 1 ) #( 'oo' 1 ) #( 'uu' 1 ) )
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 |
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
	cursor4 := cursor.
	self postlude.
	cursor := cursor4.
	^ true
]

{ #category : 'routines' }
SnowballDutchPorterStemmer >> undouble [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	among1 := self findBack: self undoubleAmong1.
	^ (among1 > 0 and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  self back and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> undoubleAmong1 [

	^ self among: 6 endings: #( #( 'kk' 1 ) #( 'dd' 1 ) #( 'tt' 1 ) )
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> v [

	^ self grouping: 1 characters: 'aeiouyè'
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> vI [

	^ self grouping: 2 characters: 'aeiouyèI'
]

{ #category : 'tables' }
SnowballDutchPorterStemmer >> vJ [

	^ self grouping: 3 characters: 'aeiouyèj'
]
