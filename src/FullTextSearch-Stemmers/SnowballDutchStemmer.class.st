"
I am the algorithm `dutch` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'dutch') stem: 'lijdende'. ""'lijd'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/dutch.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballDutchStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'ch',
		'geRemoved',
		'p1',
		'p2',
		'stemmed'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballDutchStemmer class >> languageCodes [

	^ #( 'dutch' 'nl' 'dut' 'nld' 'kraaij_pohlmann' )
]

{ #category : 'accessing' }
SnowballDutchStemmer class >> stopWords [

	^ #( 'aan' 'al' 'alles' 'als' 'altijd' 'andere' 'ben' 'bij' 'daar' 'dan' 'dat' 'de' 'der' 'deze' 'die' 'dit' 'doch' 'doen' 'door'
	     'dus' 'een' 'eens' 'en' 'er' 'ge' 'geen' 'geweest' 'haar' 'had' 'heb' 'hebben' 'heeft' 'hem' 'het' 'hier' 'hij' 'hoe' 'hun'
	     'iemand' 'iets' 'ik' 'in' 'is' 'ja' 'je' 'kan' 'kon' 'kunnen' 'maar' 'me' 'meer' 'men' 'met' 'mij' 'mijn' 'moet' 'na' 'naar'
	     'niet' 'niets' 'nog' 'nu' 'of' 'om' 'omdat' 'onder' 'ons' 'ook' 'op' 'over' 'reeds' 'te' 'tegen' 'toch' 'toen' 'tot' 'u' 'uit'
	     'uw' 'van' 'veel' 'voor' 'want' 'waren' 'was' 'wat' 'werd' 'wezen' 'wie' 'wil' 'worden' 'wordt' 'zal' 'ze' 'zelf' 'zich'
	     'zij' 'zijn' 'zo' 'zonder' 'zou' )
]

{ #category : 'accessing' }
SnowballDutchStemmer class >> tableCount [

	^ 21
]

{ #category : 'tables' }
SnowballDutchStemmer >> a [

	^ self grouping: 1 characters: 'aäáàâ'
]

{ #category : 'tables' }
SnowballDutchStemmer >> aeiou [

	^ self grouping: 7 characters: 'aäáàâeëéèêiïíìîoöóòôuüúùû'
]

{ #category : 'tables' }
SnowballDutchStemmer >> aiou [

	^ self grouping: 6 characters: 'aäáàâiïíìîoöóòôuüúùû'
]

{ #category : 'routines' }
SnowballDutchStemmer >> c [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	cursor2 := limit - cursor.
	^ (((self readBack: 'ij') not and: [
			    cursor := limit - cursor2.
			    true ]) and: [ self readBackNotIn: self vLetters ]) and: [
			  cursor := limit - cursor1.
			  true ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> e [

	^ self grouping: 2 characters: 'eëéèê'
]

{ #category : 'tables' }
SnowballDutchStemmer >> i [

	^ self grouping: 3 characters: 'iïíìî'
]

{ #category : 'initialization' }
SnowballDutchStemmer >> initialize [

	super initialize.
	ch := ''.
	geRemoved := false.
	p1 := 0.
	p2 := 0.
	stemmed := false
]

{ #category : 'routines' }
SnowballDutchStemmer >> lengthenV [

	| cursor1 among1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	cursor1 := limit - cursor.
	(self readBackNotIn: self vWX) and: [
			sliceEnd := cursor.
			among1 := self findBack: self lengthenVAmong1.
			among1 > 0 and: [
					sliceStart := cursor.
					(among1 ~= 1 or: [
							 cursor2 := limit - cursor.
							 cursor3 := limit - cursor.
							 (((self readBackNotIn: self aeiou) or: [
									   cursor := limit - cursor3.
									   cursor <= limitBackward ]) and: [
									  cursor := limit - cursor2.
									  true ]) and: [
									 ch := self slice.
									 self attach: ch.
									 true ] ]) and: [
							(among1 ~= 2 or: [
									 cursor4 := limit - cursor.
									 cursor5 := limit - cursor.
									 ((((self readBackNotIn: self aeiou) or: [
											    cursor := limit - cursor5.
											    cursor <= limitBackward ]) and: [
											   cursor6 := limit - cursor.
											   cursor7 := limit - cursor.
											   (((self readBackIn: self aiou) or: [
													     cursor := limit - cursor7.
													     (self readBackIn: self e) and: [ cursor <= limitBackward ] ]) not and: [
													    cursor := limit - cursor6.
													    true ]) and: [
													   cursor8 := limit - cursor.
													   (self back and: [ (self readBackIn: self aiou) and: [ self readBackNotIn: self aeiou ] ]) not and: [
															   cursor := limit - cursor8.
															   true ] ] ]) and: [
											  cursor := limit - cursor4.
											  true ]) and: [
											 ch := self slice.
											 self attach: ch.
											 true ] ]) and: [
									among1 = 3 ifTrue: [ self replaceSlice: 'eëe' ].
									among1 = 4 ifTrue: [ self replaceSlice: 'iee' ].
									true ] ] ] ].
	cursor := limit - cursor1.
	^ true
]

{ #category : 'tables' }
SnowballDutchStemmer >> lengthenVAmong1 [

	^ self
		  among: 10
		  endings:
			  #( #( 'a' 1 ) #( 'ä' 1 ) #( 'á' 1 ) #( 'à' 1 ) #( 'â' 1 ) #( 'o' 1 ) #( 'ö' 1 ) #( 'ó' 1 ) #( 'ò' 1 ) #( 'ô' 1 ) #( 'u' 1 )
			     #( 'ü' 1 ) #( 'ú' 1 ) #( 'ù' 1 ) #( 'û' 1 ) #( 'e' 2 ) #( 'é' 2 ) #( 'è' 2 ) #( 'ê' 2 ) #( 'eë' 3 ) #( 'ië' 4 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> loseInfix [

	| cursor1 found1 cursor2 cursor3 cursor4 found2 cursor5 cursor6 cursor7 cursor8 cursor9 among1 |
	^ self next and: [
			  [
				  cursor1 := cursor.
				  sliceStart := cursor.
				  (found1 := (self read: 'ge') and: [
						             sliceEnd := cursor.
						             true ]) or: [
						  cursor := cursor1.
						  cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
			  found1 and: [
					  cursor2 := cursor.
					  ((self hop: 3) and: [
							   cursor := cursor2.
							   true ]) and: [
							  cursor3 := cursor.
							  [
								  cursor4 := cursor.
								  cursor5 := cursor.
								  (found2 := (self read: 'ij') or: [
										             cursor := cursor5.
										             self readIn: self vLetters ]) or: [
										  cursor := cursor4.
										  cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
							  ((found2 and: [
									    [
										    cursor6 := cursor.
										    cursor7 := cursor.
										    (self read: 'ij') or: [
												    cursor := cursor7.
												    self readIn: self vLetters ] ] whileTrue.
									    cursor := cursor6.
									    cursor8 := cursor.
									    (cursor >= limit) not and: [
											    cursor := cursor8.
											    true ] ]) and: [
									   cursor := cursor3.
									   true ]) and: [
									  geRemoved := true.
									  self replaceSlice: ''.
									  cursor9 := cursor.
									  sliceStart := cursor.
									  among1 := self find: self loseInfixAmong1.
									  among1 > 0 and: [
											  sliceEnd := cursor.
											  among1 = 1 ifTrue: [ self replaceSlice: 'e' ].
											  among1 = 2 ifTrue: [ self replaceSlice: 'i' ].
											  true ].
									  cursor := cursor9.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> loseInfixAmong1 [

	^ self among: 21 strings: #( #( 'ë' 1 ) #( 'ï' 2 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> losePrefix [

	| cursor1 cursor2 cursor3 found1 cursor4 cursor5 cursor6 cursor7 among1 cursor8 among2 |
	sliceStart := cursor.
	^ (self read: 'ge') and: [
			  sliceEnd := cursor.
			  cursor1 := cursor.
			  ((self hop: 3) and: [
					   cursor := cursor1.
					   true ]) and: [
					  cursor2 := cursor.
					  [
						  cursor3 := cursor.
						  cursor4 := cursor.
						  (found1 := (self read: 'ij') or: [
								             cursor := cursor4.
								             self readIn: self vLetters ]) or: [
								  cursor := cursor3.
								  cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
					  ((found1 and: [
							    [
								    cursor5 := cursor.
								    cursor6 := cursor.
								    (self read: 'ij') or: [
										    cursor := cursor6.
										    self readIn: self vLetters ] ] whileTrue.
							    cursor := cursor5.
							    cursor7 := cursor.
							    (cursor >= limit) not and: [
									    cursor := cursor7.
									    true ] ]) and: [
							   cursor := cursor2.
							   true ]) and: [
							  among1 := self find: self losePrefixAmong1.
							  (among1 > 0 and: [ among1 ~= 1 ]) and: [
									  geRemoved := true.
									  self replaceSlice: ''.
									  cursor8 := cursor.
									  sliceStart := cursor.
									  among2 := self find: self losePrefixAmong2.
									  among2 > 0 and: [
											  sliceEnd := cursor.
											  among2 = 1 ifTrue: [ self replaceSlice: 'e' ].
											  among2 = 2 ifTrue: [ self replaceSlice: 'i' ].
											  true ].
									  cursor := cursor8.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> losePrefixAmong1 [

	^ self among: 19 strings: #( #( 'eft' 1 ) #( 'val' 1 ) #( 'vali' 2 ) #( 'vaa' 1 ) #( 'vare' 1 ) #( '' 2 ) )
]

{ #category : 'tables' }
SnowballDutchStemmer >> losePrefixAmong2 [

	^ self among: 20 strings: #( #( 'ë' 1 ) #( 'ï' 2 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> measure [

	| cursor1 cursor2 cursor3 count1 cursor4 cursor5 cursor6 count2 cursor7 |
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	[
		cursor2 := cursor.
		self readNotIn: self vLetters ] whileTrue.
	cursor := cursor2.
	count1 := 1.
	[
		cursor3 := cursor.
		cursor4 := cursor.
		(self read: 'ij') or: [
				cursor := cursor4.
				self readIn: self vLetters ] ] whileTrue: [ count1 := count1 - 1 ].
	cursor := cursor3.
	count1 <= 0 and: [
			(self readNotIn: self vLetters) and: [
					p1 := cursor.
					[
						cursor5 := cursor.
						self readNotIn: self vLetters ] whileTrue.
					cursor := cursor5.
					count2 := 1.
					[
						cursor6 := cursor.
						cursor7 := cursor.
						(self read: 'ij') or: [
								cursor := cursor7.
								self readIn: self vLetters ] ] whileTrue: [ count2 := count2 - 1 ].
					cursor := cursor6.
					count2 <= 0 and: [
							(self readNotIn: self vLetters) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballDutchStemmer >> o [

	^ self grouping: 4 characters: 'oöóòô'
]

{ #category : 'routines' }
SnowballDutchStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballDutchStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballDutchStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 |
	stemmed := false.
	^ self measure and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  self step1 and: [
					  stemmed := true.
					  true ].
			  cursor := limit - cursor1.
			  cursor2 := limit - cursor.
			  self step2 and: [
					  stemmed := true.
					  true ].
			  cursor := limit - cursor2.
			  cursor3 := limit - cursor.
			  self step3 and: [
					  stemmed := true.
					  true ].
			  cursor := limit - cursor3.
			  cursor4 := limit - cursor.
			  self step4 and: [
					  stemmed := true.
					  true ].
			  cursor := limit - cursor4.
			  cursor := limitBackward.
			  geRemoved := false.
			  cursor5 := cursor.
			  cursor6 := cursor.
			  self losePrefix and: [
					  cursor := cursor6.
					  self measure ].
			  cursor := cursor5.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor7 := limit - cursor.
			  geRemoved and: [
					  stemmed := true.
					  self step1c ].
			  cursor := limit - cursor7.
			  cursor := limitBackward.
			  geRemoved := false.
			  cursor8 := cursor.
			  cursor9 := cursor.
			  self loseInfix and: [
					  cursor := cursor9.
					  self measure ].
			  cursor := cursor8.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor10 := limit - cursor.
			  geRemoved and: [
					  stemmed := true.
					  self step1c ].
			  cursor := limit - cursor10.
			  cursor := limitBackward.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor11 := limit - cursor.
			  self step7 and: [
					  stemmed := true.
					  true ].
			  cursor := limit - cursor11.
			  cursor12 := limit - cursor.
			  stemmed and: [ self step6 ].
			  cursor := limit - cursor12.
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballDutchStemmer >> step1 [

	| among1 cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	sliceEnd := cursor.
	among1 := self findBack: self step1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  (among1 ~= 2 or: [
					   self r1 and: [
							   cursor1 := limit - cursor.
							   (((self readBack: 't') and: [ self r1 ]) not and: [
									    cursor := limit - cursor1.
									    true ]) and: [
									   self c and: [
											   self replaceSlice: ''.
											   true ] ] ] ]) and: [
					  (among1 ~= 3 or: [
							   self r1 and: [
									   self replaceSlice: 'ie'.
									   true ] ]) and: [
							  (among1 ~= 4 or: [
									   cursor4 := limit - cursor.
									   cursor2 := limit - cursor.
									   ((((self readBack: 'ar') and: [ self r1 and: [ self c ] ]) and: [
											     cursor := limit - cursor2.
											     true ]) and: [
											    self replaceSlice: ''.
											    self lengthenV ]) or: [
											   cursor := limit - cursor4.
											   cursor3 := limit - cursor.
											   ((((self readBack: 'er') and: [ self r1 and: [ self c ] ]) and: [
													     cursor := limit - cursor3.
													     true ]) and: [
													    self replaceSlice: ''.
													    true ]) or: [
													   cursor := limit - cursor4.
													   self r1 and: [
															   self c and: [
																	   self replaceSlice: 'e'.
																	   true ] ] ] ] ]) and: [
									  (among1 ~= 5 or: [
											   self r1 and: [
													   self replaceSlice: 'é'.
													   true ] ]) and: [
											  (among1 ~= 6 or: [
													   self r1 and: [
															   self v and: [
																	   self replaceSlice: 'au'.
																	   true ] ] ]) and: [
													  (among1 ~= 7 or: [
															   cursor6 := limit - cursor.
															   ((self readBack: 'hed') and: [
																	    self r1 and: [
																			    sliceStart := cursor.
																			    self replaceSlice: 'heid'.
																			    true ] ]) or: [
																	   cursor := limit - cursor6.
																	   ((self readBack: 'nd') and: [
																			    self replaceSlice: ''.
																			    true ]) or: [
																			   cursor := limit - cursor6.
																			   ((self readBack: 'd') and: [
																					    self r1 and: [
																							    self c and: [
																									    sliceStart := cursor.
																									    self replaceSlice: ''.
																									    true ] ] ]) or: [
																					   cursor := limit - cursor6.
																					   cursor5 := limit - cursor.
																					   (((self readBack: 'i') or: [
																							     cursor := limit - cursor5.
																							     self readBack: 'j' ]) and: [
																							    self v and: [
																									    self replaceSlice: ''.
																									    true ] ]) or: [
																							   cursor := limit - cursor6.
																							   self r1 and: [
																									   self c and: [
																											   self replaceSlice: ''.
																											   self lengthenV ] ] ] ] ] ] ]) and: [
															  among1 = 8 ifTrue: [ self replaceSlice: 'nd' ].
															  true ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step1Among1 [

	^ self among: 11 endings: #( #( '''s' 1 ) #( 's' 2 ) #( 'ies' 3 ) #( 'es' 4 ) #( 'és' 5 ) #( 'aus' 6 ) #( 'en' 7 ) #( 'nde' 8 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step1c [

	| among1 cursor1 cursor2 cursor3 cursor4 |
	sliceEnd := cursor.
	among1 := self findBack: self step1cAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self c and: [
							  (among1 ~= 1 or: [
									   cursor1 := limit - cursor.
									   (((self readBack: 'n') and: [ self r1 ]) not and: [
											    cursor := limit - cursor1.
											    true ]) and: [
											   cursor2 := limit - cursor.
											   ((self readBack: 'in') and: [
													    cursor <= limitBackward and: [
															    self replaceSlice: 'n'.
															    true ] ]) or: [
													   cursor := limit - cursor2.
													   self replaceSlice: ''.
													   true ] ] ]) and: [
									  among1 ~= 2 or: [
											  cursor3 := limit - cursor.
											  (((self readBack: 'h') and: [ self r1 ]) not and: [
													   cursor := limit - cursor3.
													   true ]) and: [
													  cursor4 := limit - cursor.
													  (((self readBack: 'en') and: [ cursor <= limitBackward ]) not and: [
															   cursor := limit - cursor4.
															   true ]) and: [
															  self replaceSlice: ''.
															  true ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step1cAmong1 [

	^ self among: 18 endings: #( #( 'd' 1 ) #( 't' 2 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step2 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor1 := limit - cursor.
					   ((self readBack: '''t') and: [
							    sliceStart := cursor.
							    self replaceSlice: ''.
							    true ]) or: [
							   cursor := limit - cursor1.
							   ((self readBack: 'et') and: [
									    sliceStart := cursor.
									    self r1 and: [
											    self c and: [
													    self replaceSlice: ''.
													    true ] ] ]) or: [
									   cursor := limit - cursor1.
									   ((self readBack: 'rnt') and: [
											    sliceStart := cursor.
											    self replaceSlice: 'rn'.
											    true ]) or: [
											   cursor := limit - cursor1.
											   ((self readBack: 't') and: [
													    sliceStart := cursor.
													    self r1 and: [
															    self vx and: [
																	    self replaceSlice: ''.
																	    true ] ] ]) or: [
													   cursor := limit - cursor1.
													   ((self readBack: 'ink') and: [
															    sliceStart := cursor.
															    self replaceSlice: 'ing'.
															    true ]) or: [
															   cursor := limit - cursor1.
															   ((self readBack: 'mp') and: [
																	    sliceStart := cursor.
																	    self replaceSlice: 'm'.
																	    true ]) or: [
																	   cursor := limit - cursor1.
																	   ((self readBack: '''') and: [
																			    sliceStart := cursor.
																			    self r1 and: [
																					    self replaceSlice: ''.
																					    true ] ]) or: [
																			   cursor := limit - cursor1.
																			   sliceStart := cursor.
																			   self r1 and: [
																					   self c and: [
																							   self replaceSlice: ''.
																							   true ] ] ] ] ] ] ] ] ] ]) and: [
					  (among1 ~= 2 or: [
							   self r1 and: [
									   self replaceSlice: 'g'.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   self r1 and: [
											   self replaceSlice: 'lijk'.
											   true ] ]) and: [
									  (among1 ~= 4 or: [
											   self r1 and: [
													   self replaceSlice: 'isch'.
													   true ] ]) and: [
											  (among1 ~= 5 or: [
													   self r1 and: [
															   self c and: [
																	   self replaceSlice: ''.
																	   true ] ] ]) and: [
													  (among1 ~= 6 or: [
															   self r1 and: [
																	   self replaceSlice: 't'.
																	   true ] ]) and: [
															  (among1 ~= 7 or: [
																	   self r1 and: [
																			   self replaceSlice: 's'.
																			   true ] ]) and: [
																	  (among1 ~= 8 or: [
																			   self r1 and: [
																					   self replaceSlice: 'r'.
																					   true ] ]) and: [
																			  (among1 ~= 9 or: [
																					   self r1 and: [
																							   self replaceSlice: ''.
																							   self insert: 'l'.
																							   self lengthenV ] ]) and: [
																					  (among1 ~= 10 or: [
																							   self r1 and: [
																									   self c and: [
																											   self replaceSlice: ''.
																											   self insert: 'en'.
																											   self lengthenV ] ] ]) and: [
																							  among1 ~= 11 or: [
																									  self r1 and: [
																											  self c and: [
																													  self replaceSlice: 'ief'.
																													  true ] ] ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step2Among1 [

	^ self
		  among: 12
		  endings:
			  #( #( 'je' 1 ) #( 'ge' 2 ) #( 'lijke' 3 ) #( 'ische' 4 ) #( 'de' 5 ) #( 'te' 6 ) #( 'se' 7 ) #( 're' 8 ) #( 'le' 9 )
			     #( 'ene' 10 ) #( 'ieve' 11 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step3 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r1 and: [
							   self replaceSlice: 'eer'.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   self r1 and: [
									   self replaceSlice: ''.
									   self lengthenV ] ]) and: [
							  (among1 ~= 3 or: [
									   self r1 and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 = 4 ifTrue: [ self replaceSlice: 'r' ].
									  (among1 ~= 5 or: [
											   cursor1 := limit - cursor.
											   ((self readBack: 'ild') and: [
													    self replaceSlice: 'er'.
													    true ]) or: [
													   cursor := limit - cursor1.
													   self r1 and: [
															   self replaceSlice: ''.
															   self lengthenV ] ] ]) and: [
											  (among1 ~= 6 or: [
													   self r1 and: [
															   self c and: [
																	   self replaceSlice: 'aar'.
																	   true ] ] ]) and: [
													  (among1 ~= 7 or: [
															   self r2 and: [
																	   self replaceSlice: ''.
																	   self insert: 'f'.
																	   self lengthenV ] ]) and: [
															  (among1 ~= 8 or: [
																	   self r2 and: [
																			   self replaceSlice: ''.
																			   self insert: 'g'.
																			   self lengthenV ] ]) and: [
																	  (among1 ~= 9 or: [
																			   self r1 and: [
																					   self c and: [
																							   self replaceSlice: 't'.
																							   true ] ] ]) and: [
																			  among1 ~= 10 or: [
																					  self r1 and: [
																							  self c and: [
																									  self replaceSlice: 'd'.
																									  true ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step3Among1 [

	^ self
		  among: 13
		  endings:
			  #( #( 'atie' 1 ) #( 'iteit' 2 ) #( 'heid' 3 ) #( 'sel' 3 ) #( 'ster' 3 ) #( 'rder' 4 ) #( 'ing' 5 ) #( 'isme' 5 )
			     #( 'erij' 5 ) #( 'arij' 6 ) #( 'fie' 7 ) #( 'gie' 8 ) #( 'tst' 9 ) #( 'dst' 10 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step4 [

	| among1 among2 cursor1 cursor2 |
	cursor2 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step4Among1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   (among1 ~= 1 or: [
					    self r1 and: [
							    self replaceSlice: 'ie'.
							    true ] ]) and: [
					   (among1 ~= 2 or: [
							    self r1 and: [
									    self replaceSlice: 'eer'.
									    true ] ]) and: [
							   (among1 ~= 3 or: [
									    self r1 and: [
											    self replaceSlice: ''.
											    true ] ]) and: [
									   (among1 ~= 4 or: [
											    self r1 and: [
													    self v and: [
															    self replaceSlice: 'n'.
															    true ] ] ]) and: [
											   (among1 ~= 5 or: [
													    self r1 and: [
															    self v and: [
																	    self replaceSlice: 'l'.
																	    true ] ] ]) and: [
													   (among1 ~= 6 or: [
															    self r1 and: [
																	    self v and: [
																			    self replaceSlice: 'r'.
																			    true ] ] ]) and: [
															   (among1 ~= 7 or: [
																	    self r1 and: [
																			    self replaceSlice: 'teer'.
																			    true ] ]) and: [
																	   (among1 ~= 8 or: [
																			    self r1 and: [
																					    self replaceSlice: 'lijk'.
																					    true ] ]) and: [
																			   among1 ~= 9 or: [
																					   self r1 and: [
																							   self c and: [
																									   self replaceSlice: ''.
																									   self lengthenV ] ] ] ] ] ] ] ] ] ] ] ]) or: [
			  cursor := limit - cursor2.
			  sliceEnd := cursor.
			  among2 := self findBack: self step4Among2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  self r1 and: [
							  cursor1 := limit - cursor.
							  (((self readBack: 'inn') and: [ cursor <= limitBackward ]) not and: [
									   cursor := limit - cursor1.
									   true ]) and: [
									  self c and: [
											  self replaceSlice: ''.
											  self lengthenV ] ] ] ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step4Among1 [

	^ self
		  among: 14
		  endings:
			  #( #( 'ioneel' 1 ) #( 'atief' 2 ) #( 'baar' 3 ) #( 'naar' 4 ) #( 'laar' 5 ) #( 'raar' 6 ) #( 'tant' 7 ) #( 'lijker' 8 )
			     #( 'lijkst' 8 ) #( 'achtig' 3 ) #( 'achtiger' 3 ) #( 'achtigst' 3 ) #( 'eriger' 9 ) #( 'erigst' 9 ) #( 'erig' 9 )
			     #( 'end' 9 ) )
]

{ #category : 'tables' }
SnowballDutchStemmer >> step4Among2 [

	^ self among: 15 endings: #( #( 'iger' 1 ) #( 'igst' 1 ) #( 'ig' 1 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step6 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step6Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'b' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'c' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'd' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'f' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'g' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'h' ].
			  among1 = 7 ifTrue: [ self replaceSlice: 'j' ].
			  among1 = 8 ifTrue: [ self replaceSlice: 'k' ].
			  among1 = 9 ifTrue: [ self replaceSlice: 'l' ].
			  among1 = 10 ifTrue: [ self replaceSlice: 'm' ].
			  (among1 ~= 11 or: [
					   cursor1 := limit - cursor.
					   (((self readBack: 'i') and: [ cursor <= limitBackward ]) not and: [
							    cursor := limit - cursor1.
							    true ]) and: [
							   self replaceSlice: 'n'.
							   true ] ]) and: [
					  among1 = 12 ifTrue: [ self replaceSlice: 'p' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'q' ].
					  among1 = 14 ifTrue: [ self replaceSlice: 'r' ].
					  among1 = 15 ifTrue: [ self replaceSlice: 's' ].
					  among1 = 16 ifTrue: [ self replaceSlice: 't' ].
					  among1 = 17 ifTrue: [ self replaceSlice: 'v' ].
					  among1 = 18 ifTrue: [ self replaceSlice: 'w' ].
					  among1 = 19 ifTrue: [ self replaceSlice: 'x' ].
					  among1 = 20 ifTrue: [ self replaceSlice: 'z' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step6Among1 [

	^ self
		  among: 17
		  endings:
			  #( #( 'bb' 1 ) #( 'cc' 2 ) #( 'dd' 3 ) #( 'ff' 4 ) #( 'gg' 5 ) #( 'hh' 6 ) #( 'jj' 7 ) #( 'kk' 8 ) #( 'll' 9 ) #( 'mm' 10 )
			     #( 'nn' 11 ) #( 'pp' 12 ) #( 'qq' 13 ) #( 'rr' 14 ) #( 'ss' 15 ) #( 'tt' 16 ) #( 'vv' 17 ) #( 'ww' 18 ) #( 'xx' 19 )
			     #( 'zz' 20 ) #( 'v' 4 ) #( 'z' 15 ) )
]

{ #category : 'routines' }
SnowballDutchStemmer >> step7 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step7Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'k' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'f' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'p' ].
			  true ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> step7Among1 [

	^ self among: 16 endings: #( #( 'kt' 1 ) #( 'ft' 2 ) #( 'pt' 3 ) )
]

{ #category : 'tables' }
SnowballDutchStemmer >> u [

	^ self grouping: 5 characters: 'uüúùû'
]

{ #category : 'routines' }
SnowballDutchStemmer >> v [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	cursor2 := limit - cursor.
	^ ((self readBackIn: self vLetters) or: [
			   cursor := limit - cursor2.
			   self readBack: 'ij' ]) and: [
			  cursor := limit - cursor1.
			  true ]
]

{ #category : 'tables' }
SnowballDutchStemmer >> vLetters [

	^ self grouping: 8 characters: 'aäáàâeëéèêiïíìîoöóòôuüúùûy'
]

{ #category : 'tables' }
SnowballDutchStemmer >> vWX [

	^ self grouping: 9 characters: 'aäáàâeëéèêiïíìîoöóòôuüúùûywx'
]

{ #category : 'routines' }
SnowballDutchStemmer >> vx [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ (self back and: [
			   cursor2 := limit - cursor.
			   (self readBackIn: self vLetters) or: [
					   cursor := limit - cursor2.
					   self readBack: 'ij' ] ]) and: [
			  cursor := limit - cursor1.
			  true ]
]
