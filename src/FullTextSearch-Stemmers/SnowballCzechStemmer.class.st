"
I am the algorithm `czech` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'czech') stem: 'estetickou'. ""'estetick'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/czech.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballCzechStemmer',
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
SnowballCzechStemmer class >> languageCodes [

	^ #( 'czech' 'cs' 'ces' 'cze' )
]

{ #category : 'accessing' }
SnowballCzechStemmer class >> tableCount [

	^ 11
]

{ #category : 'routines' }
SnowballCzechStemmer >> caseSuffix [

	| cursor1 limit1 found1 among1 cursor2 among2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 among3 cursor9 among4 cursor10 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self caseSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  (among1 ~= 2 or: [
					   self replaceSlice: ''.
					   cursor2 := limit - cursor.
					   self palataliseE or: [
							   cursor := limit - cursor2.
							   true ] ]) and: [
					  (among1 ~= 3 or: [
							   among2 := self findBack: self caseSuffixAmong2.
							   among2 > 0 and: [
									   among2 = 1 ifTrue: [ self replaceSlice: '' ].
									   among2 = 2 ifTrue: [ self replaceSlice: 'et' ].
									   true ] ]) and: [
							  (among1 ~= 4 or: [
									   cursor3 := limit - cursor.
									   ((self readBackNotIn: self v) and: [
											    cursor := limit - cursor3.
											    true ]) and: [
											   cursor4 := limit - cursor.
											   ((self readBack: 'tř') not and: [
													    cursor := limit - cursor4.
													    true ]) and: [
													   self replaceSlice: 'b'.
													   true ] ] ]) and: [
									  (among1 ~= 5 or: [
											   cursor5 := limit - cursor.
											   ((self readBackNotIn: self v) and: [
													    cursor := limit - cursor5.
													    true ]) and: [
													   self replaceSlice: ''.
													   self insert: 'c'.
													   cursor6 := limit - cursor.
													   self palataliseE or: [
															   cursor := limit - cursor6.
															   true ] ] ]) and: [
											  (among1 ~= 6 or: [
													   cursor7 := limit - cursor.
													   ((self readBackNotIn: self v) and: [
															    cursor := limit - cursor7.
															    true ]) and: [
															   cursor8 := limit - cursor.
															   among3 := self findBack: self caseSuffixAmong3.
															   ((among3 > 0) not and: [
																	    cursor := limit - cursor8.
																	    true ]) and: [
																	   self replaceSlice: 'k'.
																	   true ] ] ]) and: [
													  (among1 ~= 7 or: [
															   (self readBack: 'n') and: [
																	   sliceStart := cursor.
																	   self replaceSlice: 'ňk'.
																	   true ] ]) and: [
															  (among1 ~= 8 or: [
																	   cursor9 := limit - cursor.
																	   ((self readBackIn: self envEnding) and: [
																			    cursor := limit - cursor9.
																			    true ]) and: [
																			   self replaceSlice: 'n'.
																			   true ] ]) and: [
																	  (among1 ~= 9 or: [
																			   among4 := self findBack: self caseSuffixAmong4.
																			   among4 > 0 and: [
																					   self replaceSlice: 't'.
																					   true ] ]) and: [
																			  (among1 ~= 10 or: [
																					   (self readBackIn: self evEnding) and: [
																							   self replaceSlice: 'v'.
																							   true ] ]) and: [
																					  among1 = 11 ifTrue: [ self replaceSlice: 't' ].
																					  among1 ~= 12 or: [
																							  self replaceSlice: ''.
																							  cursor10 := limit - cursor.
																							  self palataliseI or: [
																									  cursor := limit - cursor10.
																									  true ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballCzechStemmer >> caseSuffixAmong1 [

	^ self
		  among: 11
		  endings:
			  #( #( 'atech' 1 ) #( 'atům' 1 ) #( 'ách' 1 ) #( 'ých' 1 ) #( 'ové' 1 ) #( 'ými' 1 ) #( 'ata' 1 ) #( 'aty' 1 ) #( 'ama' 1 )
			     #( 'ami' 1 ) #( 'ovi' 1 ) #( 'at' 1 ) #( 'ám' 1 ) #( 'us' 1 ) #( 'ům' 1 ) #( 'ým' 1 ) #( 'mi' 1 ) #( 'ou' 1 ) #( 'ého'
			        1 ) #( 'ém' 1 ) #( 'ému' 1 ) #( 'u' 1 ) #( 'y' 1 ) #( 'ů' 1 ) #( 'a' 1 ) #( 'o' 1 ) #( 'á' 1 ) #( 'é' 1 ) #( 'ý' 1 )
			     #( 'ě' 1 ) #( 'ětem' 1 ) #( 'ěmi' 1 ) #( 'ěte' 1 ) #( 'ěti' 1 ) #( 'ěm' 1 ) #( 'e' 2 ) #( 'ech' 2 ) #( 'em' 2 )
			     #( 'emi' 2 ) #( 'ete' 3 ) #( 'eti' 3 ) #( 'etem' 3 ) #( 'eb' 4 ) #( 'ec' 5 ) #( 'ek' 6 ) #( 'ěk' 7 ) #( 'eň' 8 )
			     #( 'et' 9 ) #( 'ev' 10 ) #( 'ť' 11 ) #( 'ťmi' 11 ) #( 'i' 12 ) #( 'í' 12 ) #( 'ích' 12 ) #( 'ího' 12 ) #( 'ím' 12 )
			     #( 'ími' 12 ) #( 'ímu' 12 ) )
]

{ #category : 'tables' }
SnowballCzechStemmer >> caseSuffixAmong2 [

	^ self
		  among: 8
		  endings: #( #( 'č' 1 ) #( 'l' 1 ) #( 'ř' 1 ) #( 's' 1 ) #( 'ž' 1 ) #( 'eč' 2 ) #( 'tl' 2 ) #( 'es' 2 ) #( '' 2 ) )
]

{ #category : 'tables' }
SnowballCzechStemmer >> caseSuffixAmong3 [

	^ self among: 9 endings: #( #( 'dot' 1 ) #( 'obl' 1 ) #( 'sn' 1 ) )
]

{ #category : 'tables' }
SnowballCzechStemmer >> caseSuffixAmong4 [

	^ self among: 10 endings: #( #( 'uc' 1 ) #( 'č' 1 ) #( 'h' 1 ) #( 'ok' 1 ) #( 'kar' 1 ) )
]

{ #category : 'tables' }
SnowballCzechStemmer >> envEnding [

	^ self grouping: 4 characters: 'bcčdhkprsštvzž'
]

{ #category : 'tables' }
SnowballCzechStemmer >> evEnding [

	^ self grouping: 3 characters: 'hknrtz'
]

{ #category : 'initialization' }
SnowballCzechStemmer >> initialize [

	super initialize.
	p1 := 0.
	x := 0
]

{ #category : 'routines' }
SnowballCzechStemmer >> markRegions [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor1 := cursor.
	^ (((self hop: 3) and: [
			    x := cursor.
			    true ]) and: [
			   cursor := cursor1.
			   true ]) and: [
			  p1 := limit.
			  cursor2 := cursor.
			  cursor3 := cursor.
			  ((self readIn: self v) or: [
					   cursor := cursor3.
					   self next and: [ self goPastIn: self vOrSyllabicC ] ]) and: [
					  (self goPastNotIn: self v) and: [
							  p1 := cursor.
							  cursor4 := cursor.
							  (p1 < x and: [
									   p1 := x.
									   true ]) or: [
									  cursor := cursor4.
									  true ] ] ].
			  cursor := cursor2.
			  true ]
]

{ #category : 'routines' }
SnowballCzechStemmer >> palataliseE [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self palataliseEAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'k' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'ínk' ].
			  true ]
]

{ #category : 'tables' }
SnowballCzechStemmer >> palataliseEAmong1 [

	^ self among: 5 endings: #( #( 'c' 1 ) #( 'nc' 2 ) #( 'avc' 2 ) #( 'ovc' 2 ) #( 'ínc' 3 ) )
]

{ #category : 'routines' }
SnowballCzechStemmer >> palataliseI [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self palataliseIAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'k' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'ínk' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'ck' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'sk' ].
			  true ]
]

{ #category : 'tables' }
SnowballCzechStemmer >> palataliseIAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'c' 1 ) #( 'nc' 2 ) #( 'avc' 2 ) #( 'ovc' 2 ) #( 'ínc' 3 ) #( 'čt' 4 ) #( 'št' 5 ) #( 'ášt' 2 ) #( 'dešt' 2 )
			     #( 'išt' 2 ) #( 'íšt' 2 ) #( 'lešt' 2 ) #( 'poušt' 2 ) )
]

{ #category : 'routines' }
SnowballCzechStemmer >> possessiveSuffix [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self possessiveSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 ~= 2 or: [
							  self replaceSlice: ''.
							  cursor1 := limit - cursor.
							  self palataliseI or: [
									  cursor := limit - cursor1.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballCzechStemmer >> possessiveSuffixAmong1 [

	^ self among: 7 endings: #( #( 'ov' 1 ) #( 'ův' 1 ) #( 'in' 2 ) )
]

{ #category : 'routines' }
SnowballCzechStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballCzechStemmer >> stem [

	| cursor1 cursor2 |
	^ self markRegions and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  self caseSuffix.
			  cursor := limit - cursor1.
			  cursor2 := limit - cursor.
			  self possessiveSuffix.
			  cursor := limit - cursor2.
			  cursor := limitBackward.
			  true ]
]

{ #category : 'tables' }
SnowballCzechStemmer >> v [

	^ self grouping: 1 characters: 'aeiouyáěéíóúůý'
]

{ #category : 'tables' }
SnowballCzechStemmer >> vOrSyllabicC [

	^ self grouping: 2 characters: 'aeiouyáěéíóúůýlr'
]
