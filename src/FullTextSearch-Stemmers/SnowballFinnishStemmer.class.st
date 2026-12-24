"
I am the algorithm `finnish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'finnish') stem: 'aroille'. ""'aro'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/finnish.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballFinnishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'endingRemoved',
		'p1',
		'p2',
		'x'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballFinnishStemmer class >> languageCodes [

	^ #( 'finnish' 'fi' 'fin' )
]

{ #category : 'accessing' }
SnowballFinnishStemmer class >> stopWords [

	^ #( 'ei' 'eivät' 'emme' 'en' 'et' 'ette' 'että' 'he' 'heidän' 'heidät' 'heihin' 'heille' 'heillä' 'heiltä' 'heissä' 'heistä'
	     'heitä' 'hän' 'häneen' 'hänelle' 'hänellä' 'häneltä' 'hänen' 'hänessä' 'hänestä' 'hänet' 'häntä' 'itse' 'ja' 'johon' 'joiden'
	     'joihin' 'joiksi' 'joilla' 'joille' 'joilta' 'joina' 'joissa' 'joista' 'joita' 'joka' 'joksi' 'jolla' 'jolle' 'jolta'
	     'jona' 'jonka' 'jos' 'jossa' 'josta' 'jota' 'joten' 'jotka' 'kanssa' 'keiden' 'keihin' 'keiksi' 'keille' 'keillä' 'keiltä'
	     'keinä' 'keissä' 'keistä' 'keitä' 'keneen' 'keneksi' 'kenelle' 'kenellä' 'keneltä' 'kenen' 'kenenä' 'kenessä' 'kenestä'
	     'kenet' 'ketkä' 'ketä' 'koska' 'kuin' 'kuka' 'kun' 'me' 'meidän' 'meidät' 'meihin' 'meille' 'meillä' 'meiltä' 'meissä'
	     'meistä' 'meitä' 'mihin' 'miksi' 'mikä' 'mille' 'millä' 'miltä' 'minkä' 'minua' 'minulla' 'minulle' 'minulta' 'minun'
	     'minussa' 'minusta' 'minut' 'minuun' 'minä' 'missä' 'mistä' 'mitkä' 'mitä' 'mukaan' 'mutta' 'ne' 'niiden' 'niihin' 'niiksi'
	     'niille' 'niillä' 'niiltä' 'niin' 'niinä' 'niissä' 'niistä' 'niitä' 'noiden' 'noihin' 'noiksi' 'noilla' 'noille' 'noilta'
	     'noin' 'noina' 'noissa' 'noista' 'noita' 'nuo' 'nyt' 'näiden' 'näihin' 'näiksi' 'näille' 'näillä' 'näiltä' 'näinä' 'näissä'
	     'näistä' 'näitä' 'nämä' 'ole' 'olemme' 'olen' 'olet' 'olette' 'oli' 'olimme' 'olin' 'olisi' 'olisimme' 'olisin' 'olisit'
	     'olisitte' 'olisivat' 'olit' 'olitte' 'olivat' 'olla' 'olleet' 'ollut' 'on' 'ovat' 'poikki' 'se' 'sekä' 'sen' 'siihen'
	     'siinä' 'siitä' 'siksi' 'sille' 'sillä' 'siltä' 'sinua' 'sinulla' 'sinulle' 'sinulta' 'sinun' 'sinussa' 'sinusta' 'sinut'
	     'sinuun' 'sinä' 'sitä' 'tai' 'te' 'teidän' 'teidät' 'teihin' 'teille' 'teillä' 'teiltä' 'teissä' 'teistä' 'teitä' 'tuo'
	     'tuohon' 'tuoksi' 'tuolla' 'tuolle' 'tuolta' 'tuon' 'tuona' 'tuossa' 'tuosta' 'tuota' 'tähän' 'täksi' 'tälle' 'tällä'
	     'tältä' 'tämä' 'tämän' 'tänä' 'tässä' 'tästä' 'tätä' 'vaan' 'vai' 'vaikka' 'yli' )
]

{ #category : 'accessing' }
SnowballFinnishStemmer class >> tableCount [

	^ 15
]

{ #category : 'routines' }
SnowballFinnishStemmer >> a [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'a') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> aRoutine [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'ä') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> aei [

	^ self grouping: 1 characters: 'aäei'
]

{ #category : 'tables' }
SnowballFinnishStemmer >> c [

	^ self grouping: 2 characters: 'bcdfghjklmnpqrstvwxz'
]

{ #category : 'routines' }
SnowballFinnishStemmer >> caseEnding [

	| cursor1 limit1 found1 among1 cursor2 cursor3 cursor4 |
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
			  ((among1 ~= 2 or: [
					    cursor2 := limit - cursor.
					    cursor4 := limit - cursor.
					    cursor3 := limit - cursor.
					    (((self lv or: [
							       cursor := limit - cursor3.
							       self readBack: 'ie' ]) and: [
							      cursor := limit - cursor4.
							      self back ]) and: [
							     sliceStart := cursor.
							     true ]) or: [
							    cursor := limit - cursor2.
							    true ] ]) and: [
				   (among1 ~= 3 or: [ (self readBackIn: self v) and: [ self readBackIn: self c ] ]) and: [
					   among1 ~= 4 or: [ self readBack: 'e' ] ] ]) and: [
					  self replaceSlice: ''.
					  endingRemoved := true.
					  true ] ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> caseEndingAmong1 [

	^ self
		  among: 12
		  endings:
			  #( #( 'hän' 1 #aRoutine ) #( 'hön' 1 #oRoutine ) #( 'han' 1 #a ) #( 'hen' 1 #e ) #( 'hin' 1 #i ) #( 'hon' 1 #o )
			     #( 'hun' 1 #u ) #( 'siin' 1 #vi ) #( 'seen' 1 #lv ) #( 'den' 1 #vi ) #( 'tten' 1 #vi ) #( 'n' 2 ) #( 'a' 3 ) #( 'ä' 3 )
			     #( 'tta' 4 ) #( 'ttä' 4 ) #( 'ta' 5 ) #( 'tä' 5 ) #( 'ssa' 5 ) #( 'ssä' 5 ) #( 'sta' 5 ) #( 'stä' 5 ) #( 'lla' 5 )
			     #( 'llä' 5 ) #( 'lta' 5 ) #( 'ltä' 5 ) #( 'lle' 5 ) #( 'na' 5 ) #( 'nä' 5 ) #( 'ksi' 5 ) #( 'ine' 5 ) )
]

{ #category : 'routines' }
SnowballFinnishStemmer >> e [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'e') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> i [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'i') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> iPlural [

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
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> iPluralAmong1 [

	^ self among: 14 endings: #( #( 'i' 1 ) #( 'j' 1 ) )
]

{ #category : 'initialization' }
SnowballFinnishStemmer >> initialize [

	super initialize.
	endingRemoved := false.
	p1 := 0.
	p2 := 0.
	x := ''
]

{ #category : 'routines' }
SnowballFinnishStemmer >> lv [

	| among1 |
	among1 := self findBack: self lvAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballFinnishStemmer >> lvAmong1 [

	^ self among: 10 endings: #( #( 'aa' 1 ) #( 'ee' 1 ) #( 'ii' 1 ) #( 'oo' 1 ) #( 'uu' 1 ) #( 'ää' 1 ) #( 'öö' 1 ) )
]

{ #category : 'routines' }
SnowballFinnishStemmer >> markRegions [

	p1 := limit.
	p2 := limit.
	^ (self goPastIn: self v) and: [
			  (self goPastNotIn: self v) and: [
					  p1 := cursor.
					  (self goPastIn: self v) and: [
							  (self goPastNotIn: self v) and: [
									  p2 := cursor.
									  true ] ] ] ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> o [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'o') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> oRoutine [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'ö') or: [
			  cursor := limit - cursor1.
			  (self readBack: 'ø') or: [
					  cursor := limit - cursor1.
					  self readBack: '''' ] ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> otherEndings [

	| cursor1 limit1 found1 among1 cursor2 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p2) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self otherEndingsAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (among1 ~= 1 or: [
					   cursor2 := limit - cursor.
					   (self readBack: 'po') not and: [
							   cursor := limit - cursor2.
							   true ] ]) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> otherEndingsAmong1 [

	^ self
		  among: 13
		  endings:
			  #( #( 'mpi' 1 ) #( 'mpa' 1 ) #( 'mpä' 1 ) #( 'mmi' 1 ) #( 'mma' 1 ) #( 'mmä' 1 ) #( 'impi' 2 ) #( 'impa' 2 ) #( 'impä' 2 )
			     #( 'immi' 2 ) #( 'imma' 2 ) #( 'immä' 2 ) #( 'eja' 2 ) #( 'ejä' 2 ) )
]

{ #category : 'tables' }
SnowballFinnishStemmer >> particleEnd [

	^ self grouping: 4 characters: 'aeiouyäönt'
]

{ #category : 'routines' }
SnowballFinnishStemmer >> particleEtc [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self particleEtcAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  ((among1 ~= 1 or: [ self readBackIn: self particleEnd ]) and: [ among1 ~= 2 or: [ self r2 ] ]) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> particleEtcAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'kin' 1 ) #( 'kaan' 1 ) #( 'kään' 1 ) #( 'ko' 1 ) #( 'kö' 1 ) #( 'han' 1 ) #( 'hän' 1 ) #( 'pa' 1 ) #( 'pä' 1 )
			     #( 'sti' 2 ) )
]

{ #category : 'routines' }
SnowballFinnishStemmer >> possessive [

	| cursor1 limit1 found1 among1 cursor2 among2 among3 among4 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self possessiveAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (among1 ~= 1 or: [
					   cursor2 := limit - cursor.
					   ((self readBack: 'k') not and: [
							    cursor := limit - cursor2.
							    true ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   self replaceSlice: ''.
							   sliceEnd := cursor.
							   (self readBack: 'kse') and: [
									   sliceStart := cursor.
									   self replaceSlice: 'ksi'.
									   true ] ]) and: [
							  among1 = 3 ifTrue: [ self replaceSlice: '' ].
							  (among1 ~= 4 or: [
									   among2 := self findBack: self possessiveAmong2.
									   among2 > 0 and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  (among1 ~= 5 or: [
											   among3 := self findBack: self possessiveAmong3.
											   among3 > 0 and: [
													   self replaceSlice: ''.
													   true ] ]) and: [
											  among1 ~= 6 or: [
													  among4 := self findBack: self possessiveAmong4.
													  among4 > 0 and: [
															  self replaceSlice: ''.
															  true ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> possessiveAmong1 [

	^ self
		  among: 9
		  endings: #( #( 'si' 1 ) #( 'ni' 2 ) #( 'nsa' 3 ) #( 'nsä' 3 ) #( 'mme' 3 ) #( 'nne' 3 ) #( 'an' 4 ) #( 'än' 5 ) #( 'en' 6 ) )
]

{ #category : 'tables' }
SnowballFinnishStemmer >> possessiveAmong2 [

	^ self among: 6 endings: #( #( 'ta' 1 ) #( 'ssa' 1 ) #( 'sta' 1 ) #( 'lla' 1 ) #( 'lta' 1 ) #( 'na' 1 ) )
]

{ #category : 'tables' }
SnowballFinnishStemmer >> possessiveAmong3 [

	^ self among: 7 endings: #( #( 'tä' 1 ) #( 'ssä' 1 ) #( 'stä' 1 ) #( 'llä' 1 ) #( 'ltä' 1 ) #( 'nä' 1 ) )
]

{ #category : 'tables' }
SnowballFinnishStemmer >> possessiveAmong4 [

	^ self among: 8 endings: #( #( 'lle' 1 ) #( 'ine' 1 ) )
]

{ #category : 'routines' }
SnowballFinnishStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballFinnishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	endingRemoved := false.
	limitBackward := cursor.
	cursor := limit.
	cursor2 := limit - cursor.
	self particleEtc.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	self possessive.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self caseEnding.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self otherEndings.
	cursor := limit - cursor5.
	cursor8 := limit - cursor.
	^ (((endingRemoved and: [
			     cursor6 := limit - cursor.
			     self iPlural.
			     cursor := limit - cursor6.
			     true ]) or: [
			    cursor := limit - cursor8.
			    cursor7 := limit - cursor.
			    self tPlural.
			    cursor := limit - cursor7.
			    true ]) and: [
			   cursor9 := limit - cursor.
			   self tidy.
			   cursor := limit - cursor9.
			   true ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> tPlural [

	| cursor1 limit1 found1 cursor2 cursor3 limit2 found2 among1 cursor4 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   found1 := (self readBack: 't') and: [
					             sliceStart := cursor.
					             cursor2 := limit - cursor.
					             ((self readBackIn: self v) and: [
							              cursor := limit - cursor2.
							              true ]) and: [
							             self replaceSlice: ''.
							             true ] ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  cursor3 := limit - cursor.
			  (((self moveBackTo: p2) and: [
					    limit2 := limitBackward.
					    limitBackward := cursor.
					    cursor := limit - cursor3.
					    true ]) and: [
					   sliceEnd := cursor.
					   among1 := self findBack: self tPluralAmong1.
					   found2 := among1 > 0 and: [
							             sliceStart := cursor.
							             true ].
					   limitBackward := limit2.
					   found2 ]) and: [
					  (among1 ~= 1 or: [
							   cursor4 := limit - cursor.
							   (self readBack: 'po') not and: [
									   cursor := limit - cursor4.
									   true ] ]) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> tPluralAmong1 [

	^ self among: 15 endings: #( #( 'mma' 1 ) #( 'imma' 2 ) )
]

{ #category : 'routines' }
SnowballFinnishStemmer >> tidy [

	| cursor1 limit1 found1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   cursor2 := limit - cursor.
			   cursor3 := limit - cursor.
			   self lv and: [
					   cursor := limit - cursor3.
					   sliceEnd := cursor.
					   self back and: [
							   sliceStart := cursor.
							   self replaceSlice: ''.
							   true ] ].
			   cursor := limit - cursor2.
			   cursor4 := limit - cursor.
			   sliceEnd := cursor.
			   (self readBackIn: self aei) and: [
					   sliceStart := cursor.
					   (self readBackIn: self c) and: [
							   self replaceSlice: ''.
							   true ] ].
			   cursor := limit - cursor4.
			   cursor5 := limit - cursor.
			   sliceEnd := cursor.
			   (self readBack: 'j') and: [
					   sliceStart := cursor.
					   cursor6 := limit - cursor.
					   ((self readBack: 'o') or: [
							    cursor := limit - cursor6.
							    self readBack: 'u' ]) and: [
							   self replaceSlice: ''.
							   true ] ].
			   cursor := limit - cursor5.
			   cursor7 := limit - cursor.
			   sliceEnd := cursor.
			   (self readBack: 'o') and: [
					   sliceStart := cursor.
					   (self readBack: 'j') and: [
							   self replaceSlice: ''.
							   true ] ].
			   cursor := limit - cursor7.
			   found1 := true.
			   limitBackward := limit1.
			   found1 ]) and: [
			  cursor8 := limit - cursor.
			  (self goBackToNotIn: self v) and: [
					  sliceEnd := cursor.
					  (self readBackIn: self c) and: [
							  sliceStart := cursor.
							  x := self slice.
							  (self readBack: x) and: [
									  self replaceSlice: ''.
									  true ] ] ].
			  cursor := limit - cursor8.
			  sliceEnd := cursor.
			  (self readBack: '''') and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'routines' }
SnowballFinnishStemmer >> u [

	| cursor1 |
	cursor1 := limit - cursor.
	^ (self readBack: 'u') or: [
			  cursor := limit - cursor1.
			  self readBack: '''' ]
]

{ #category : 'tables' }
SnowballFinnishStemmer >> v [

	^ self grouping: 3 characters: 'aeiouyäö'
]

{ #category : 'routines' }
SnowballFinnishStemmer >> vi [

	| among1 |
	among1 := self findBack: self viAmong1.
	^ among1 > 0
]

{ #category : 'tables' }
SnowballFinnishStemmer >> viAmong1 [

	^ self among: 11 endings: #( #( 'ai' 1 ) #( 'ei' 1 ) #( 'ii' 1 ) #( 'oi' 1 ) #( 'ui' 1 ) #( 'äi' 1 ) #( 'öi' 1 ) #( '''' 1 ) )
]
