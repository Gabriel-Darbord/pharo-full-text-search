"
I am the algorithm `estonian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'estonian') stem: 'piirdega'. ""'piirde'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/estonian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballEstonianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballEstonianStemmer class >> languageCodes [

	^ #( 'estonian' 'et' 'est' )
]

{ #category : 'accessing' }
SnowballEstonianStemmer class >> tableCount [

	^ 16
]

{ #category : 'routines' }
SnowballEstonianStemmer >> caseEnding [

	| cursor1 limit1 found1 among1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self caseEndingAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  ((among1 ~= 1 or: [
					    cursor2 := limit - cursor.
					    (self readBackIn: self rv) or: [
							    cursor := limit - cursor2.
							    self longv ] ]) and: [
					   (among1 ~= 2 or: [
							    cursor3 := limit - cursor.
							    (self readBackIn: self rv) or: [
									    cursor := limit - cursor3.
									    self longv ] ]) and: [
							   (among1 ~= 3 or: [
									    cursor4 := limit - cursor.
									    (self readBackIn: self rv) or: [
											    cursor := limit - cursor4.
											    self longv ] ]) and: [
									   (among1 ~= 4 or: [
											    cursor5 := limit - cursor.
											    (self readBackIn: self rv) or: [
													    cursor := limit - cursor5.
													    self longv ] ]) and: [
											   (among1 ~= 5 or: [
													    cursor6 := limit - cursor.
													    (self readBackIn: self rv) or: [
															    cursor := limit - cursor6.
															    self longv ] ]) and: [
													   (among1 ~= 6 or: [
															    cursor7 := limit - cursor.
															    (self readBackIn: self rv) or: [
																	    cursor := limit - cursor7.
																	    self longv ] ]) and: [
															   (among1 ~= 7 or: [
																	    cursor8 := limit - cursor.
																	    (self readBackIn: self rv) or: [
																			    cursor := limit - cursor8.
																			    self longv ] ]) and: [
																	   (among1 ~= 8 or: [
																			    cursor9 := limit - cursor.
																			    (self hopBack: 4) and: [
																					    cursor := limit - cursor9.
																					    true ] ]) and: [
																			   (among1 ~= 9 or: [
																					    cursor10 := limit - cursor.
																					    (self readBackIn: self rv) or: [
																							    cursor := limit - cursor10.
																							    self longv ] ]) and: [
																					   among1 ~= 10 or: [
																							   cursor11 := limit - cursor.
																							   (self readBackIn: self rv) or: [
																									   cursor := limit - cursor11.
																									   self longv ] ] ] ] ] ] ] ] ] ] ]) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> caseEndingAmong1 [

	^ self
		  among: 10
		  endings:
		  #( #( 'sse' 1 ) #( 'st' 2 ) #( 'le' 3 ) #( 'lt' 4 ) #( 'ga' 5 ) #( 'ks' 6 ) #( 'ta' 7 ) #( 't' 8 ) #( 's' 9 ) #( 'l' 10 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> degrees [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self degreesAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (among1 ~= 1 or: [
					   (self readBackIn: self rv) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> degreesAmong1 [

	^ self among: 15 endings: #( #( 'mai' 1 ) #( 'ma' 2 ) #( 'm' 1 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> emphasis [

	| cursor1 limit1 found1 among1 cursor2 cursor3 cursor4 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self emphasisAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  cursor2 := limit - cursor.
			  ((self hopBack: 4) and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  (among1 ~= 1 or: [
							   cursor4 := limit - cursor.
							   ((self readBackIn: self gi) and: [
									    cursor := limit - cursor4.
									    cursor3 := limit - cursor.
									    self longv not and: [
											    cursor := limit - cursor3.
											    true ] ]) and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 ~= 2 or: [
									  (self readBackIn: self ki) and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> emphasisAmong1 [

	^ self among: 5 endings: #( #( 'gi' 1 ) #( 'ki' 2 ) )
]

{ #category : 'tables' }
SnowballEstonianStemmer >> gi [

	^ self grouping: 4 characters: 'cjlmnqrvwxaeiouõäöü'
]

{ #category : 'routines' }
SnowballEstonianStemmer >> iPlural [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self iPluralAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (self readBackIn: self rv) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> iPluralAmong1 [

	^ self among: 8 endings: #( #( 'i' 1 ) )
]

{ #category : 'initialization' }
SnowballEstonianStemmer >> initialize [

	super initialize.
	p1 := 0
]

{ #category : 'tables' }
SnowballEstonianStemmer >> ki [

	^ self grouping: 3 characters: 'kptgbdshfšzž'
]

{ #category : 'routines' }
SnowballEstonianStemmer >> longv [

	| among1 |
	among1 := self findBack: self longvAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballEstonianStemmer >> longvAmong1 [

	^ self
		  among: 7
		  endings: #( #( 'aa' 1 ) #( 'ee' 1 ) #( 'ii' 1 ) #( 'oo' 1 ) #( 'uu' 1 ) #( 'ää' 1 ) #( 'öö' 1 ) #( 'üü' 1 ) #( 'õõ' 1 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> markRegions [

	| cursor1 found1 cursor2 |
	p1 := limit.
	cursor2 := cursor.
	^ (((self hop: 2) and: [
			    [
				    cursor1 := cursor.
				    (found1 := self read: '''') or: [
						    cursor := cursor1.
						    cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
			    found1 ]) or: [
			   cursor := cursor2.
			   (self goPastIn: self v1) and: [ self goPastNotIn: self v1 ] ]) and: [
			  p1 := cursor.
			  true ]
]

{ #category : 'routines' }
SnowballEstonianStemmer >> nu [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self nuAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> nuAmong1 [

	^ self among: 13 endings: #( #( 'nu' 1 ) #( 'tu' 1 ) #( 'du' 1 ) #( 'va' 1 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> pluralThreeFirstCases [

	| cursor1 limit1 found1 among1 cursor2 cursor3 among2 cursor4 cursor5 cursor6 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self pluralThreeFirstCasesAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: 'iku' ].
			  (among1 ~= 2 or: [
					   cursor2 := limit - cursor.
					   (self longv not and: [
							    cursor := limit - cursor2.
							    true ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 3 or: [
							   cursor4 := limit - cursor.
							   cursor3 := limit - cursor.
							   (((self hopBack: 4) and: [
									     cursor := limit - cursor3.
									     true ]) and: [
									    among2 := self findBack: self pluralThreeFirstCasesAmong2.
									    among2 > 0 and: [
											    among2 = 1 ifTrue: [ self replaceSlice: 'e' ].
											    among2 = 3 ifTrue: [ self replaceSlice: '' ].
											    true ] ]) or: [
									   cursor := limit - cursor4.
									   self replaceSlice: 't'.
									   true ] ]) and: [
							  (among1 ~= 4 or: [
									   cursor5 := limit - cursor.
									   ((self readBackIn: self rv) or: [
											    cursor := limit - cursor5.
											    self longv ]) and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 ~= 5 or: [
											  cursor6 := limit - cursor.
											  ((self readBackIn: self rv) or: [
													   cursor := limit - cursor6.
													   self longv ]) and: [
													  self replaceSlice: ''.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> pluralThreeFirstCasesAmong1 [

	^ self among: 12 endings: #( #( 'ikkude' 1 ) #( 'ikke' 1 ) #( 'ike' 1 ) #( 'sid' 2 ) #( 'te' 3 ) #( 'de' 4 ) #( 'd' 5 ) )
]

{ #category : 'tables' }
SnowballEstonianStemmer >> pluralThreeFirstCasesAmong2 [

	^ self among: 11 endings: #( #( 'mis' 1 ) #( 'las' 1 ) #( 'lis' 1 ) #( 't' 2 ) #( '' 3 ) )
]

{ #category : 'tables' }
SnowballEstonianStemmer >> rv [

	^ self grouping: 2 characters: 'aeiuo'''
]

{ #category : 'routines' }
SnowballEstonianStemmer >> specialNounEndings [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self specialNounEndingsAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: 'lase' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'mise' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'lise' ].
			  true ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> specialNounEndingsAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'lasse' 1 ) #( 'last' 1 ) #( 'lane' 1 ) #( 'lasi' 1 ) #( 'misse' 2 ) #( 'mist' 2 ) #( 'mine' 2 ) #( 'misi' 2 )
			     #( 'lisse' 3 ) #( 'list' 3 ) #( 'line' 3 ) #( 'lisi' 3 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	cursor1 := cursor.
	^ (self verbExceptions not and: [
			   cursor := cursor1.
			   true ]) and: [
			  cursor2 := cursor.
			  self markRegions.
			  cursor := cursor2.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor3 := limit - cursor.
			  self emphasis.
			  cursor := limit - cursor3.
			  cursor4 := limit - cursor.
			  cursor5 := limit - cursor.
			  self verb or: [
					  cursor := limit - cursor5.
					  self substantive ].
			  cursor := limit - cursor4.
			  cursor6 := limit - cursor.
			  self undoubleKpt.
			  cursor := limit - cursor6.
			  sliceEnd := cursor.
			  ((self readBack: '''') and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   true ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'routines' }
SnowballEstonianStemmer >> substantive [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	cursor1 := limit - cursor.
	self specialNounEndings.
	cursor := limit - cursor1.
	cursor2 := limit - cursor.
	self caseEnding.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	self pluralThreeFirstCases.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self degrees.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self iPlural.
	cursor := limit - cursor5.
	cursor6 := limit - cursor.
	self nu.
	cursor := limit - cursor6.
	^ true
]

{ #category : 'routines' }
SnowballEstonianStemmer >> undoubleKpt [

	| among1 |
	^ (self readBackIn: self v1) and: [
			  p1 <= cursor and: [
					  sliceEnd := cursor.
					  among1 := self findBack: self undoubleKptAmong1.
					  among1 > 0 and: [
							  sliceStart := cursor.
							  among1 = 1 ifTrue: [ self replaceSlice: 'k' ].
							  among1 = 2 ifTrue: [ self replaceSlice: 'p' ].
							  among1 = 3 ifTrue: [ self replaceSlice: 't' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> undoubleKptAmong1 [

	^ self among: 14 endings: #( #( 'kk' 1 ) #( 'pp' 2 ) #( 'tt' 3 ) )
]

{ #category : 'tables' }
SnowballEstonianStemmer >> v1 [

	^ self grouping: 1 characters: 'aeiouõäöü'
]

{ #category : 'routines' }
SnowballEstonianStemmer >> verb [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self verbAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
			  among1 ~= 3 or: [
					  (self readBackIn: self v1) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> verbAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'nuksin' 1 ) #( 'nuksime' 1 ) #( 'nuksid' 1 ) #( 'nuksite' 1 ) #( 'ksin' 1 ) #( 'ksid' 1 ) #( 'ksime' 1 )
			     #( 'ksite' 1 ) #( 'mata' 1 ) #( 'takse' 1 ) #( 'dakse' 1 ) #( 'taks' 1 ) #( 'daks' 1 ) #( 'akse' 2 ) #( 'sime' 1 )
			     #( 'site' 1 ) #( 'sin' 1 ) #( 'me' 3 ) #( 'da' 3 ) #( 'n' 3 ) #( 'b' 3 ) )
]

{ #category : 'routines' }
SnowballEstonianStemmer >> verbExceptions [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self verbExceptionsAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  cursor >= limit and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'joo' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'saa' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'viima' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'keesi' ].
					  among1 = 5 ifTrue: [ self replaceSlice: 'löö' ].
					  among1 = 6 ifTrue: [ self replaceSlice: 'lõi' ].
					  among1 = 7 ifTrue: [ self replaceSlice: 'loo' ].
					  among1 = 8 ifTrue: [ self replaceSlice: 'käisi' ].
					  among1 = 9 ifTrue: [ self replaceSlice: 'söö' ].
					  among1 = 10 ifTrue: [ self replaceSlice: 'too' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'võisi' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'jääma' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'müüsi' ].
					  among1 = 14 ifTrue: [ self replaceSlice: 'luge' ].
					  among1 = 15 ifTrue: [ self replaceSlice: 'põde' ].
					  among1 = 16 ifTrue: [ self replaceSlice: 'ladu' ].
					  among1 = 17 ifTrue: [ self replaceSlice: 'tegi' ].
					  among1 = 18 ifTrue: [ self replaceSlice: 'nägi' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballEstonianStemmer >> verbExceptionsAmong1 [

	^ self
		  among: 16
		  strings:
			  #( #( 'joon' 1 ) #( 'jood' 1 ) #( 'joob' 1 ) #( 'joote' 1 ) #( 'joome' 1 ) #( 'joovad' 1 ) #( 'jõin' 1 ) #( 'jõid' 1 )
			     #( 'jõi' 1 ) #( 'jõime' 1 ) #( 'jõite' 1 ) #( 'joomata' 1 ) #( 'juuakse' 1 ) #( 'joodakse' 1 ) #( 'juua' 1 ) #( 'jooma'
			        1 ) #( 'saan' 2 ) #( 'saad' 2 ) #( 'saab' 2 ) #( 'saate' 2 ) #( 'saame' 2 ) #( 'saavad' 2 ) #( 'saaksin' 2 )
			     #( 'saaksid' 2 ) #( 'saaks' 2 ) #( 'saaksite' 2 ) #( 'saaksime' 2 ) #( 'sain' 2 ) #( 'said' 2 ) #( 'sai' 2 ) #( 'saite'
			        2 ) #( 'saime' 2 ) #( 'saamata' 2 ) #( 'saadakse' 2 ) #( 'saadi' 2 ) #( 'saama' 2 ) #( 'saada' 2 ) #( 'viin' 3 )
			     #( 'viid' 3 ) #( 'viib' 3 ) #( 'viite' 3 ) #( 'viime' 3 ) #( 'viivad' 3 ) #( 'viiksin' 3 ) #( 'viiksid' 3 )
			     #( 'viiks' 3 ) #( 'viiksite' 3 ) #( 'viiksime' 3 ) #( 'viisin' 3 ) #( 'viisite' 3 ) #( 'viisime' 3 ) #( 'viimata'
			        3 ) #( 'viiakse' 3 ) #( 'viidi' 3 ) #( 'viima' 3 ) #( 'viia' 3 ) #( 'keen' 4 ) #( 'keeb' 4 ) #( 'keed' 4 )
			     #( 'kees' 4 ) #( 'keeme' 4 ) #( 'keete' 4 ) #( 'keevad' 4 ) #( 'keeksin' 4 ) #( 'keeks' 4 ) #( 'keeksid' 4 )
			     #( 'keeksime' 4 ) #( 'keeksite' 4 ) #( 'keemata' 4 ) #( 'keema' 4 ) #( 'keeta' 4 ) #( 'keedakse' 4 ) #( 'löön' 5 )
			     #( 'lööd' 5 ) #( 'lööb' 5 ) #( 'lööme' 5 ) #( 'lööte' 5 ) #( 'löövad' 5 ) #( 'lööksin' 5 ) #( 'lööksid' 5 )
			     #( 'lööks' 5 ) #( 'lööksime' 5 ) #( 'lööksite' 5 ) #( 'löömata' 5 ) #( 'lüüakse' 5 ) #( 'löödakse' 5 ) #( 'löödi' 5 )
			     #( 'lööma' 5 ) #( 'lüüa' 5 ) #( 'lõin' 6 ) #( 'lõid' 6 ) #( 'lõi' 6 ) #( 'lõime' 6 ) #( 'lõite' 6 ) #( 'loon' 7 )
			     #( 'lood' 7 ) #( 'loob' 7 ) #( 'loome' 7 ) #( 'loote' 7 ) #( 'loovad' 7 ) #( 'looksin' 7 ) #( 'looksid' 7 )
			     #( 'looks' 7 ) #( 'looksime' 7 ) #( 'looksite' 7 ) #( 'loomata' 7 ) #( 'luuakse' 7 ) #( 'loodi' 7 ) #( 'luua' 7 )
			     #( 'looma' 7 ) #( 'käin' 8 ) #( 'käib' 8 ) #( 'käid' 8 ) #( 'käis' 8 ) #( 'käime' 8 ) #( 'käite' 8 ) #( 'käivad' 8 )
			     #( 'käiksin' 8 ) #( 'käiks' 8 ) #( 'käiksid' 8 ) #( 'käiksime' 8 ) #( 'käiksite' 8 ) #( 'käimata' 8 ) #( 'käiakse'
			        8 ) #( 'käidi' 8 ) #( 'käia' 8 ) #( 'käima' 8 ) #( 'söön' 9 ) #( 'sööb' 9 ) #( 'sööd' 9 ) #( 'sööme' 9 ) #( 'sööte'
			        9 ) #( 'söövad' 9 ) #( 'sööksin' 9 ) #( 'sööks' 9 ) #( 'sööksid' 9 ) #( 'sööksime' 9 ) #( 'sööksite' 9 )
			     #( 'sõin' 9 ) #( 'sõi' 9 ) #( 'sõid' 9 ) #( 'sõime' 9 ) #( 'sõite' 9 ) #( 'söömata' 9 ) #( 'süüakse' 9 ) #( 'söödakse'
			        9 ) #( 'söödi' 9 ) #( 'sööma' 9 ) #( 'süüa' 9 ) #( 'toon' 10 ) #( 'tood' 10 ) #( 'toob' 10 ) #( 'toote' 10 )
			     #( 'toome' 10 ) #( 'toovad' 10 ) #( 'tooksin' 10 ) #( 'tooksid' 10 ) #( 'tooks' 10 ) #( 'tooksite' 10 ) #( 'tooksime'
			        10 ) #( 'tõin' 10 ) #( 'tõid' 10 ) #( 'tõi' 10 ) #( 'tõime' 10 ) #( 'tõite' 10 ) #( 'toomata' 10 ) #( 'tuuakse'
			        10 ) #( 'toodi' 10 ) #( 'tooma' 10 ) #( 'tuua' 10 ) #( 'võin' 11 ) #( 'võid' 11 ) #( 'võib' 11 ) #( 'võime' 11 )
			     #( 'võis' 11 ) #( 'võite' 11 ) #( 'võivad' 11 ) #( 'võiksin' 11 ) #( 'võiksid' 11 ) #( 'võiks' 11 ) #( 'võiksime'
			        11 ) #( 'võiksite' 11 ) #( 'võimata' 11 ) #( 'võidakse' 11 ) #( 'võidi' 11 ) #( 'võida' 11 ) #( 'võima' 11 )
			     #( 'jään' 12 ) #( 'jääd' 12 ) #( 'jääb' 12 ) #( 'jääme' 12 ) #( 'jääte' 12 ) #( 'jäävad' 12 ) #( 'jääksin' 12 )
			     #( 'jääksid' 12 ) #( 'jääks' 12 ) #( 'jääksime' 12 ) #( 'jääksite' 12 ) #( 'jäime' 12 ) #( 'jäite' 12 ) #( 'jäin' 12 )
			     #( 'jäid' 12 ) #( 'jäi' 12 ) #( 'jäämata' 12 ) #( 'jäädakse' 12 ) #( 'jääda' 12 ) #( 'jääma' 12 ) #( 'jäädi' 12 )
			     #( 'müün' 13 ) #( 'müüd' 13 ) #( 'müüb' 13 ) #( 'müüs' 13 ) #( 'müüme' 13 ) #( 'müüte' 13 ) #( 'müüvad' 13 )
			     #( 'müüksin' 13 ) #( 'müüksid' 13 ) #( 'müüks' 13 ) #( 'müüksime' 13 ) #( 'müüksite' 13 ) #( 'müümata' 13 )
			     #( 'müüakse' 13 ) #( 'müüdi' 13 ) #( 'müüa' 13 ) #( 'müüma' 13 ) #( 'loeb' 14 ) #( 'loen' 14 ) #( 'loed' 14 )
			     #( 'loeme' 14 ) #( 'loete' 14 ) #( 'loevad' 14 ) #( 'loeks' 14 ) #( 'loeksin' 14 ) #( 'loeksid' 14 ) #( 'loeksime'
			        14 ) #( 'loeksite' 14 ) #( 'põen' 15 ) #( 'põeb' 15 ) #( 'põed' 15 ) #( 'põeme' 15 ) #( 'põete' 15 ) #( 'põevad'
			        15 ) #( 'põeksin' 15 ) #( 'põeks' 15 ) #( 'põeksid' 15 ) #( 'põeksime' 15 ) #( 'põeksite' 15 ) #( 'laon' 16 )
			     #( 'laob' 16 ) #( 'laod' 16 ) #( 'laome' 16 ) #( 'laote' 16 ) #( 'laovad' 16 ) #( 'laoksin' 16 ) #( 'laoks' 16 )
			     #( 'laoksid' 16 ) #( 'laoksime' 16 ) #( 'laoksite' 16 ) #( 'teeksin' 17 ) #( 'teeks' 17 ) #( 'teeksid' 17 )
			     #( 'teeksime' 17 ) #( 'teeksite' 17 ) #( 'teen' 17 ) #( 'teeb' 17 ) #( 'teed' 17 ) #( 'teeme' 17 ) #( 'teete' 17 )
			     #( 'teevad' 17 ) #( 'tegemata' 17 ) #( 'tehakse' 17 ) #( 'tehti' 17 ) #( 'tegema' 17 ) #( 'teha' 17 ) #( 'näen' 18 )
			     #( 'näeb' 18 ) #( 'näed' 18 ) #( 'näeme' 18 ) #( 'näete' 18 ) #( 'näevad' 18 ) #( 'näeksin' 18 ) #( 'näeks' 18 )
			     #( 'näeksid' 18 ) #( 'näeksime' 18 ) #( 'näeksite' 18 ) #( 'nägemata' 18 ) #( 'nähakse' 18 ) #( 'nähti' 18 )
			     #( 'näha' 18 ) #( 'nägema' 18 ) )
]
