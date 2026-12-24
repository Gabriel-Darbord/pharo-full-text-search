"
I am the algorithm `french` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'french') stem: 'barbares'. ""'barbar'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/french.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballFrenchStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'p2',
		'pV'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballFrenchStemmer class >> languageCodes [

	^ #( 'french' 'fr' 'fre' 'fra' )
]

{ #category : 'accessing' }
SnowballFrenchStemmer class >> stopWords [

	^ #( 'ai' 'aie' 'aient' 'aies' 'ait' 'au' 'aurai' 'auraient' 'aurais' 'aurait' 'aurez' 'auriez' 'aurions' 'aurons' 'auront'
	     'aux' 'avaient' 'avais' 'avait' 'avec' 'avez' 'aviez' 'avons' 'ayant' 'ayez' 'ayons' 'c' 'ce' 'ceci' 'cela' 'celà' 'ces'
	     'cet' 'cette' 'd' 'dans' 'de' 'des' 'du' 'elle' 'en' 'es' 'et' 'eu' 'eue' 'eues' 'eurent' 'eus' 'eusse' 'eussent' 'eusses'
	     'eussiez' 'eussions' 'eut' 'eux' 'eûmes' 'eût' 'eûtes' 'furent' 'fus' 'fusse' 'fussent' 'fusses' 'fussiez' 'fussions'
	     'fut' 'fûmes' 'fûtes' 'ici' 'il' 'ils' 'j' 'je' 'l' 'la' 'le' 'les' 'leur' 'leurs' 'lui' 'm' 'ma' 'mais' 'me' 'mes' 'moi'
	     'mon' 'même' 'n' 'ne' 'nos' 'notre' 'nous' 'on' 'ont' 'ou' 'par' 'pas' 'pour' 'qu' 'que' 'quel' 'quelle' 'quelles' 'quels'
	     'qui' 's' 'sa' 'sans' 'se' 'sera' 'serai' 'seraient' 'serais' 'serait' 'seras' 'serez' 'seriez' 'serions' 'serons' 'seront'
	     'ses' 'soi' 'soient' 'sois' 'soit' 'sont' 'soyez' 'soyons' 'suis' 'sur' 't' 'ta' 'te' 'tes' 'toi' 'ton' 'tu' 'un' 'une'
	     'vos' 'votre' 'vous' 'y' 'à' 'étaient' 'étais' 'était' 'étant' 'étiez' 'étions' 'étée' 'étées' 'êtes' )
]

{ #category : 'accessing' }
SnowballFrenchStemmer class >> tableCount [

	^ 14
]

{ #category : 'tables' }
SnowballFrenchStemmer >> elisionChar [

	^ self grouping: 3 characters: 'cdjlmnstz'
]

{ #category : 'routines' }
SnowballFrenchStemmer >> elisions [

	| cursor1 cursor2 |
	sliceStart := cursor.
	cursor1 := cursor.
	^ ((self readIn: self elisionChar) or: [
			   cursor := cursor1.
			   self read: 'qu' ]) and: [
			  (self read: '''') and: [
					  sliceEnd := cursor.
					  cursor2 := cursor.
					  ((cursor >= limit) not and: [
							   cursor := cursor2.
							   true ]) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballFrenchStemmer >> iVerbSuffix [

	| cursor1 limit1 found1 among1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: pV) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among1 := self findBack: self iVerbSuffixAmong1.
			  found1 := among1 > 0 and: [
					            sliceStart := cursor.
					            cursor2 := limit - cursor.
					            ((self readBack: 'H') not and: [
							             cursor := limit - cursor2.
							             true ]) and: [
							            (self readBackNotIn: self v) and: [
									            self replaceSlice: ''.
									            true ] ] ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballFrenchStemmer >> iVerbSuffixAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'îmes' 1 ) #( 'ît' 1 ) #( 'îtes' 1 ) #( 'i' 1 ) #( 'ie' 1 ) #( 'ies' 1 ) #( 'ir' 1 ) #( 'ira' 1 ) #( 'irai' 1 )
			     #( 'iraIent' 1 ) #( 'irais' 1 ) #( 'irait' 1 ) #( 'iras' 1 ) #( 'irent' 1 ) #( 'irez' 1 ) #( 'iriez' 1 ) #( 'irions'
			        1 ) #( 'irons' 1 ) #( 'iront' 1 ) #( 'is' 1 ) #( 'issaIent' 1 ) #( 'issais' 1 ) #( 'issait' 1 ) #( 'issant' 1 )
			     #( 'issante' 1 ) #( 'issantes' 1 ) #( 'issants' 1 ) #( 'isse' 1 ) #( 'issent' 1 ) #( 'isses' 1 ) #( 'issez' 1 )
			     #( 'issiez' 1 ) #( 'issions' 1 ) #( 'issons' 1 ) #( 'it' 1 ) )
]

{ #category : 'initialization' }
SnowballFrenchStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'tables' }
SnowballFrenchStemmer >> keepWithS [

	^ self grouping: 12 characters: 'aiouès'
]

{ #category : 'routines' }
SnowballFrenchStemmer >> markRegions [

	| cursor1 among1 cursor2 cursor3 |
	pV := limit.
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	cursor2 := cursor.
	(((self readIn: self v) and: [ (self readIn: self v) and: [ self next ] ]) or: [
			 cursor := cursor2.
			 among1 := self find: self markRegionsAmong1.
			 (among1 > 0 and: [ among1 ~= 2 or: [ self readIn: self v ] ]) or: [
					 cursor := cursor2.
					 self next and: [ self goPastIn: self v ] ] ]) and: [
			pV := cursor.
			true ].
	cursor := cursor1.
	cursor3 := cursor.
	(self goPastIn: self v) and: [
			(self goPastNotIn: self v) and: [
					p1 := cursor.
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor3.
	^ true
]

{ #category : 'tables' }
SnowballFrenchStemmer >> markRegionsAmong1 [

	^ self among: 4 strings: #( #( 'par' 1 ) #( 'col' 1 ) #( 'tap' 1 ) #( 'ni' 2 ) )
]

{ #category : 'tables' }
SnowballFrenchStemmer >> ouxEnding [

	^ self grouping: 2 characters: 'bhjlnp'
]

{ #category : 'routines' }
SnowballFrenchStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'u' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'y' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'ë' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'ï' ].
				among1 = 6 ifTrue: [ self replaceSlice: '' ].
				among1 ~= 7 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballFrenchStemmer >> postludeAmong1 [

	^ self among: 5 strings: #( #( 'I' 1 ) #( 'U' 2 ) #( 'Y' 3 ) #( 'He' 4 ) #( 'Hi' 5 ) #( 'H' 6 ) #( '' 7 ) )
]

{ #category : 'routines' }
SnowballFrenchStemmer >> prelude [

	| cursor1 cursor2 found1 cursor3 cursor4 |
	[
		cursor1 := cursor.
		[
			cursor2 := cursor.
			cursor4 := cursor.
			(found1 := ((self readIn: self v) and: [
					            sliceStart := cursor.
					            cursor3 := cursor.
					            ((self read: 'u') and: [
							             sliceEnd := cursor.
							             (self readIn: self v) and: [
									             self replaceSlice: 'U'.
									             true ] ]) or: [
							            cursor := cursor3.
							            ((self read: 'i') and: [
									             sliceEnd := cursor.
									             (self readIn: self v) and: [
											             self replaceSlice: 'I'.
											             true ] ]) or: [
									            cursor := cursor3.
									            (self read: 'y') and: [
											            sliceEnd := cursor.
											            self replaceSlice: 'Y'.
											            true ] ] ] ]) or: [
					           cursor := cursor4.
					           sliceStart := cursor.
					           ((self read: 'ë') and: [
							            sliceEnd := cursor.
							            self replaceSlice: 'He'.
							            true ]) or: [
							           cursor := cursor4.
							           sliceStart := cursor.
							           ((self read: 'ï') and: [
									            sliceEnd := cursor.
									            self replaceSlice: 'Hi'.
									            true ]) or: [
									           cursor := cursor4.
									           sliceStart := cursor.
									           ((self read: 'y') and: [
											            sliceEnd := cursor.
											            (self readIn: self v) and: [
													            self replaceSlice: 'Y'.
													            true ] ]) or: [
											           cursor := cursor4.
											           (self read: 'q') and: [
													           sliceStart := cursor.
													           (self read: 'u') and: [
															           sliceEnd := cursor.
															           self replaceSlice: 'U'.
															           true ] ] ] ] ] ]) or: [
					cursor := cursor2.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor2.
				true ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballFrenchStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballFrenchStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballFrenchStemmer >> residualSuffix [

	| cursor1 cursor2 cursor3 cursor4 limit1 found1 among1 cursor5 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	^ (((self readBack: 's') and: [
			    sliceStart := cursor.
			    cursor2 := limit - cursor.
			    cursor3 := limit - cursor.
			    (((self readBack: 'Hi') or: [
					      cursor := limit - cursor3.
					      self readBackNotIn: self keepWithS ]) and: [
					     cursor := limit - cursor2.
					     true ]) and: [
					    self replaceSlice: ''.
					    true ] ]) or: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor4 := limit - cursor.
			  ((self moveBackTo: pV) and: [
					   limit1 := limitBackward.
					   limitBackward := cursor.
					   cursor := limit - cursor4.
					   true ]) and: [
					  sliceEnd := cursor.
					  among1 := self findBack: self residualSuffixAmong1.
					  found1 := among1 > 0 and: [
							            sliceStart := cursor.
							            (among1 ~= 1 or: [
									             self r2 and: [
											             cursor5 := limit - cursor.
											             ((self readBack: 's') or: [
													              cursor := limit - cursor5.
													              self readBack: 't' ]) and: [
													             self replaceSlice: ''.
													             true ] ] ]) and: [
									            among1 = 2 ifTrue: [ self replaceSlice: 'i' ].
									            among1 = 3 ifTrue: [ self replaceSlice: '' ].
									            true ] ].
					  limitBackward := limit1.
					  found1 ] ]
]

{ #category : 'tables' }
SnowballFrenchStemmer >> residualSuffixAmong1 [

	^ self among: 13 endings: #( #( 'ion' 1 ) #( 'ier' 2 ) #( 'ière' 2 ) #( 'Ier' 2 ) #( 'Ière' 2 ) #( 'e' 3 ) )
]

{ #category : 'routines' }
SnowballFrenchStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballFrenchStemmer >> standardSuffix [

	| among1 cursor1 cursor2 cursor3 among2 cursor4 cursor5 among3 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 |
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r2 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   self r2 and: [
									   self replaceSlice: ''.
									   cursor1 := limit - cursor.
									   sliceEnd := cursor.
									   ((self readBack: 'ic') and: [
											    sliceStart := cursor.
											    cursor2 := limit - cursor.
											    (self r2 and: [
													     self replaceSlice: ''.
													     true ]) or: [
													    cursor := limit - cursor2.
													    self replaceSlice: 'iqU'.
													    true ] ]) or: [
											   cursor := limit - cursor1.
											   true ] ] ]) and: [
							  (among1 ~= 3 or: [
									   self r2 and: [
											   self replaceSlice: 'log'.
											   true ] ]) and: [
									  (among1 ~= 4 or: [
											   self r2 and: [
													   self replaceSlice: 'u'.
													   true ] ]) and: [
											  (among1 ~= 5 or: [
													   self r2 and: [
															   self replaceSlice: 'ent'.
															   true ] ]) and: [
													  (among1 ~= 6 or: [
															   self rv and: [
																	   self replaceSlice: ''.
																	   cursor3 := limit - cursor.
																	   sliceEnd := cursor.
																	   among2 := self findBack: self standardSuffixAmong2.
																	   (among2 > 0 and: [
																			    sliceStart := cursor.
																			    (among2 ~= 1 or: [
																					     self r2 and: [
																							     self replaceSlice: ''.
																							     sliceEnd := cursor.
																							     (self readBack: 'at') and: [
																									     sliceStart := cursor.
																									     self r2 and: [
																											     self replaceSlice: ''.
																											     true ] ] ] ]) and: [
																					    (among2 ~= 2 or: [
																							     cursor4 := limit - cursor.
																							     (self r2 and: [
																									      self replaceSlice: ''.
																									      true ]) or: [
																									     cursor := limit - cursor4.
																									     self r1 and: [
																											     self replaceSlice: 'eux'.
																											     true ] ] ]) and: [
																							    (among2 ~= 3 or: [
																									     self r2 and: [
																											     self replaceSlice: ''.
																											     true ] ]) and: [
																									    among2 ~= 4 or: [
																											    self rv and: [
																													    self replaceSlice: 'i'.
																													    true ] ] ] ] ] ]) or: [
																			   cursor := limit - cursor3.
																			   true ] ] ]) and: [
															  (among1 ~= 7 or: [
																	   self r2 and: [
																			   self replaceSlice: ''.
																			   cursor5 := limit - cursor.
																			   sliceEnd := cursor.
																			   among3 := self findBack: self standardSuffixAmong3.
																			   (among3 > 0 and: [
																					    sliceStart := cursor.
																					    (among3 ~= 1 or: [
																							     cursor6 := limit - cursor.
																							     (self r2 and: [
																									      self replaceSlice: ''.
																									      true ]) or: [
																									     cursor := limit - cursor6.
																									     self replaceSlice: 'abl'.
																									     true ] ]) and: [
																							    (among3 ~= 2 or: [
																									     cursor7 := limit - cursor.
																									     (self r2 and: [
																											      self replaceSlice: ''.
																											      true ]) or: [
																											     cursor := limit - cursor7.
																											     self replaceSlice: 'iqU'.
																											     true ] ]) and: [
																									    among3 ~= 3 or: [
																											    self r2 and: [
																													    self replaceSlice: ''.
																													    true ] ] ] ] ]) or: [
																					   cursor := limit - cursor5.
																					   true ] ] ]) and: [
																	  (among1 ~= 8 or: [
																			   self r2 and: [
																					   self replaceSlice: ''.
																					   cursor8 := limit - cursor.
																					   sliceEnd := cursor.
																					   ((self readBack: 'at') and: [
																							    sliceStart := cursor.
																							    self r2 and: [
																									    self replaceSlice: ''.
																									    sliceEnd := cursor.
																									    (self readBack: 'ic') and: [
																											    sliceStart := cursor.
																											    cursor9 := limit - cursor.
																											    (self r2 and: [
																													     self replaceSlice: ''.
																													     true ]) or: [
																													    cursor := limit - cursor9.
																													    self replaceSlice: 'iqU'.
																													    true ] ] ] ]) or: [
																							   cursor := limit - cursor8.
																							   true ] ] ]) and: [
																			  among1 = 9 ifTrue: [ self replaceSlice: 'eau' ].
																			  (among1 ~= 10 or: [
																					   self r1 and: [
																							   self replaceSlice: 'al'.
																							   true ] ]) and: [
																					  (among1 ~= 11 or: [
																							   (self readBackIn: self ouxEnding) and: [
																									   self replaceSlice: 'ou'.
																									   true ] ]) and: [
																							  (among1 ~= 12 or: [
																									   cursor10 := limit - cursor.
																									   (self r2 and: [
																											    self replaceSlice: ''.
																											    true ]) or: [
																											   cursor := limit - cursor10.
																											   self r1 and: [
																													   self replaceSlice: 'eux'.
																													   true ] ] ]) and: [
																									  (among1 ~= 13 or: [
																											   self r1 and: [
																													   (self readBackNotIn: self v) and: [
																															   self replaceSlice: ''.
																															   true ] ] ]) and: [
																											  (among1 ~= 14 or: [
																													   self rv and: [
																															   self replaceSlice: 'ant'.
																															   false ] ]) and: [
																													  (among1 ~= 15 or: [
																															   self rv and: [
																																	   self replaceSlice: 'ent'.
																																	   false ] ]) and: [
																															  among1 ~= 16 or: [
																																	  cursor11 := limit - cursor.
																																	  (((self readBackIn: self v) and: [ self rv ]) and: [
																																			   cursor := limit - cursor11.
																																			   true ]) and: [
																																			  self replaceSlice: ''.
																																			  false ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballFrenchStemmer >> standardSuffixAmong1 [

	^ self
		  among: 8
		  endings:
			  #( #( 'ance' 1 ) #( 'iqUe' 1 ) #( 'isme' 1 ) #( 'able' 1 ) #( 'iste' 1 ) #( 'eux' 1 ) #( 'ances' 1 ) #( 'iqUes' 1 )
			     #( 'ismes' 1 ) #( 'ables' 1 ) #( 'istes' 1 ) #( 'atrice' 2 ) #( 'ateur' 2 ) #( 'ation' 2 ) #( 'atrices' 2 )
			     #( 'ateurs' 2 ) #( 'ations' 2 ) #( 'logie' 3 ) #( 'logies' 3 ) #( 'usion' 4 ) #( 'ution' 4 ) #( 'usions' 4 )
			     #( 'utions' 4 ) #( 'ence' 5 ) #( 'ences' 5 ) #( 'ement' 6 ) #( 'ements' 6 ) #( 'ité' 7 ) #( 'ités' 7 ) #( 'if' 8 )
			     #( 'ive' 8 ) #( 'ifs' 8 ) #( 'ives' 8 ) #( 'eaux' 9 ) #( 'aux' 10 ) #( 'oux' 11 ) #( 'euse' 12 ) #( 'euses' 12 )
			     #( 'issement' 13 ) #( 'issements' 13 ) #( 'amment' 14 ) #( 'emment' 15 ) #( 'ment' 16 ) #( 'ments' 16 ) )
]

{ #category : 'tables' }
SnowballFrenchStemmer >> standardSuffixAmong2 [

	^ self among: 6 endings: #( #( 'iv' 1 ) #( 'eus' 2 ) #( 'abl' 3 ) #( 'iqU' 3 ) #( 'ièr' 4 ) #( 'Ièr' 4 ) )
]

{ #category : 'tables' }
SnowballFrenchStemmer >> standardSuffixAmong3 [

	^ self among: 7 endings: #( #( 'abil' 1 ) #( 'ic' 2 ) #( 'iv' 3 ) )
]

{ #category : 'routines' }
SnowballFrenchStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 |
	cursor1 := cursor.
	self elisions.
	cursor := cursor1.
	cursor2 := cursor.
	self prelude.
	cursor := cursor2.
	cursor3 := cursor.
	self markRegions.
	cursor := cursor3.
	limitBackward := cursor.
	cursor := limit.
	cursor4 := limit - cursor.
	cursor9 := limit - cursor.
	cursor8 := limit - cursor.
	cursor5 := limit - cursor.
	((self standardSuffix or: [
			  cursor := limit - cursor5.
			  self iVerbSuffix or: [
					  cursor := limit - cursor5.
					  self verbSuffix ] ]) and: [
			 cursor := limit - cursor8.
			 cursor6 := limit - cursor.
			 sliceEnd := cursor.
			 cursor7 := limit - cursor.
			 (((self readBack: 'Y') and: [
					   sliceStart := cursor.
					   self replaceSlice: 'i'.
					   true ]) or: [
					  cursor := limit - cursor7.
					  (self readBack: 'ç') and: [
							  sliceStart := cursor.
							  self replaceSlice: 'c'.
							  true ] ]) or: [
					 cursor := limit - cursor6.
					 true ] ]) or: [
			cursor := limit - cursor9.
			self residualSuffix ].
	cursor := limit - cursor4.
	cursor10 := limit - cursor.
	self unDouble.
	cursor := limit - cursor10.
	cursor11 := limit - cursor.
	self unAccent.
	cursor := limit - cursor11.
	cursor := limitBackward.
	cursor12 := cursor.
	self postlude.
	cursor := cursor12.
	^ true
]

{ #category : 'routines' }
SnowballFrenchStemmer >> unAccent [

	| cursor1 count1 cursor2 |
	count1 := 1.
	[
		cursor1 := limit - cursor.
		self readBackNotIn: self v ] whileTrue: [ count1 := count1 - 1 ].
	cursor := limit - cursor1.
	^ count1 <= 0 and: [
			  sliceEnd := cursor.
			  cursor2 := limit - cursor.
			  ((self readBack: 'é') or: [
					   cursor := limit - cursor2.
					   self readBack: 'è' ]) and: [
					  sliceStart := cursor.
					  self replaceSlice: 'e'.
					  true ] ]
]

{ #category : 'routines' }
SnowballFrenchStemmer >> unDouble [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	among1 := self findBack: self unDoubleAmong1.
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
SnowballFrenchStemmer >> unDoubleAmong1 [

	^ self among: 14 endings: #( #( 'enn' 1 ) #( 'onn' 1 ) #( 'ett' 1 ) #( 'ell' 1 ) #( 'eill' 1 ) )
]

{ #category : 'tables' }
SnowballFrenchStemmer >> v [

	^ self grouping: 1 characters: 'aeiouyâàëéêèïîôûù'
]

{ #category : 'routines' }
SnowballFrenchStemmer >> verbSuffix [

	| cursor1 limit1 found1 among1 cursor2 cursor3 among2 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: pV) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self verbSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (among1 ~= 1 or: [
					   self r2 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: '' ].
					  (among1 ~= 3 or: [
							   cursor2 := limit - cursor.
							   (((self readBack: 'e') and: [
									     self rv and: [
											     sliceStart := cursor.
											     true ] ]) or: [
									    cursor := limit - cursor2.
									    true ]) and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 ~= 4 or: [
									  cursor3 := limit - cursor.
									  among2 := self findBack: self verbSuffixAmong2.
									  ((among2 > 0 and: [ among2 ~= 1 or: [ self back and: [ cursor <= limitBackward ] ] ]) not and: [
											   cursor := limit - cursor3.
											   true ]) and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballFrenchStemmer >> verbSuffixAmong1 [

	^ self
		  among: 11
		  endings:
			  #( #( 'ions' 1 ) #( 'é' 2 ) #( 'ée' 2 ) #( 'ées' 2 ) #( 'és' 2 ) #( 'èrent' 2 ) #( 'er' 2 ) #( 'era' 2 ) #( 'erai' 2 )
			     #( 'eraIent' 2 ) #( 'erais' 2 ) #( 'erait' 2 ) #( 'eras' 2 ) #( 'erez' 2 ) #( 'eriez' 2 ) #( 'erions' 2 ) #( 'erons'
			        2 ) #( 'eront' 2 ) #( 'ez' 2 ) #( 'iez' 2 ) #( 'âmes' 3 ) #( 'ât' 3 ) #( 'âtes' 3 ) #( 'a' 3 ) #( 'ai' 3 ) #( 'aIent'
			        3 ) #( 'ait' 3 ) #( 'ant' 3 ) #( 'ante' 3 ) #( 'antes' 3 ) #( 'ants' 3 ) #( 'as' 3 ) #( 'asse' 3 ) #( 'assent' 3 )
			     #( 'asses' 3 ) #( 'assiez' 3 ) #( 'assions' 3 ) #( 'ais' 4 ) #( 'aise' 4 ) #( 'aises' 4 ) #( 'eais' 2 ) )
]

{ #category : 'tables' }
SnowballFrenchStemmer >> verbSuffixAmong2 [

	^ self among: 10 endings: #( #( 'al' 1 ) #( 'auv' 2 ) #( 'épl' 2 ) )
]
