"
I am the algorithm `portuguese` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'portuguese') stem: 'reencontrar'. ""'reencontr'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/portuguese.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballPortugueseStemmer',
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
SnowballPortugueseStemmer class >> languageCodes [

	^ #( 'portuguese' 'pt' 'por' )
]

{ #category : 'accessing' }
SnowballPortugueseStemmer class >> stopWords [

	^ #( 'a' 'ao' 'aos' 'aquela' 'aquelas' 'aquele' 'aqueles' 'aquilo' 'as' 'até' 'com' 'como' 'da' 'das' 'de' 'dela' 'delas' 'dele'
	     'deles' 'depois' 'do' 'dos' 'e' 'ela' 'elas' 'ele' 'eles' 'em' 'entre' 'era' 'eram' 'essa' 'essas' 'esse' 'esses' 'esta'
	     'estamos' 'estas' 'estava' 'estavam' 'este' 'esteja' 'estejam' 'estejamos' 'estes' 'esteve' 'estive' 'estivemos' 'estiver'
	     'estivera' 'estiveram' 'estiverem' 'estivermos' 'estivesse' 'estivessem' 'estivéramos' 'estivéssemos' 'estou' 'está' 'estávamos'
	     'estão' 'eu' 'foi' 'fomos' 'for' 'fora' 'foram' 'forem' 'formos' 'fosse' 'fossem' 'fui' 'fôramos' 'fôssemos' 'haja' 'hajam'
	     'hajamos' 'havemos' 'hei' 'houve' 'houvemos' 'houver' 'houvera' 'houveram' 'houverei' 'houverem' 'houveremos' 'houveria'
	     'houveriam' 'houvermos' 'houverá' 'houverão' 'houveríamos' 'houvesse' 'houvessem' 'houvéramos' 'houvéssemos' 'há' 'hão'
	     'isso' 'isto' 'já' 'lhe' 'lhes' 'mais' 'mas' 'me' 'mesmo' 'meu' 'meus' 'minha' 'minhas' 'muito' 'na' 'nas' 'nem' 'no' 'nos'
	     'nossa' 'nossas' 'nosso' 'nossos' 'num' 'numa' 'não' 'nós' 'o' 'os' 'ou' 'para' 'pela' 'pelas' 'pelo' 'pelos' 'por' 'qual'
	     'quando' 'que' 'quem' 'se' 'seja' 'sejam' 'sejamos' 'sem' 'serei' 'seremos' 'seria' 'seriam' 'será' 'serão' 'seríamos'
	     'seu' 'seus' 'somos' 'sou' 'sua' 'suas' 'são' 'só' 'também' 'te' 'tem' 'temos' 'tenha' 'tenham' 'tenhamos' 'tenho' 'terei'
	     'teremos' 'teria' 'teriam' 'terá' 'terão' 'teríamos' 'teu' 'teus' 'teve' 'tinha' 'tinham' 'tive' 'tivemos' 'tiver' 'tivera'
	     'tiveram' 'tiverem' 'tivermos' 'tivesse' 'tivessem' 'tivéramos' 'tivéssemos' 'tu' 'tua' 'tuas' 'tém' 'tínhamos' 'um' 'uma'
	     'você' 'vocês' 'vos' 'à' 'às' 'éramos' )
]

{ #category : 'accessing' }
SnowballPortugueseStemmer class >> tableCount [

	^ 10
]

{ #category : 'initialization' }
SnowballPortugueseStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> markRegions [

	| cursor1 cursor2 cursor3 cursor4 cursor5 |
	pV := limit.
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	cursor4 := cursor.
	(((self readIn: self v) and: [
			  cursor2 := cursor.
			  ((self readNotIn: self v) and: [ self goPastIn: self v ]) or: [
					  cursor := cursor2.
					  (self readIn: self v) and: [ self goPastNotIn: self v ] ] ]) or: [
			 cursor := cursor4.
			 (self readNotIn: self v) and: [
					 cursor3 := cursor.
					 ((self readNotIn: self v) and: [ self goPastIn: self v ]) or: [
							 cursor := cursor3.
							 (self readIn: self v) and: [ self next ] ] ] ]) and: [
			pV := cursor.
			true ].
	cursor := cursor1.
	cursor5 := cursor.
	(self goPastIn: self v) and: [
			(self goPastNotIn: self v) and: [
					p1 := cursor.
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor5.
	^ true
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'ã' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'õ' ].
				among1 ~= 3 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> postludeAmong1 [

	^ self among: 3 strings: #( #( 'a~' 1 ) #( 'o~' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> prelude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self preludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'a~' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'o~' ].
				among1 ~= 3 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> preludeAmong1 [

	^ self among: 2 strings: #( #( 'ã' 1 ) #( 'õ' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> residualForm [

	| among1 cursor1 cursor2 cursor3 |
	sliceEnd := cursor.
	among1 := self findBack: self residualFormAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   sliceEnd := cursor.
							   cursor3 := limit - cursor.
							   (((self readBack: 'u') and: [
									     sliceStart := cursor.
									     cursor1 := limit - cursor.
									     (self readBack: 'g') and: [
											     cursor := limit - cursor1.
											     true ] ]) or: [
									    cursor := limit - cursor3.
									    (self readBack: 'i') and: [
											    sliceStart := cursor.
											    cursor2 := limit - cursor.
											    (self readBack: 'c') and: [
													    cursor := limit - cursor2.
													    true ] ] ]) and: [
									   self rv and: [
											   self replaceSlice: ''.
											   true ] ] ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: 'c' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> residualFormAmong1 [

	^ self among: 10 endings: #( #( 'e' 1 ) #( 'é' 1 ) #( 'ê' 1 ) #( 'ç' 2 ) )
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> residualSuffix [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self residualSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self rv and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> residualSuffixAmong1 [

	^ self among: 9 endings: #( #( 'os' 1 ) #( 'a' 1 ) #( 'i' 1 ) #( 'o' 1 ) #( 'á' 1 ) #( 'í' 1 ) #( 'ó' 1 ) )
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> standardSuffix [

	| among1 cursor1 among2 cursor2 among3 cursor3 among4 cursor4 |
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
									   self replaceSlice: 'log'.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   self r2 and: [
											   self replaceSlice: 'u'.
											   true ] ]) and: [
									  (among1 ~= 4 or: [
											   self r2 and: [
													   self replaceSlice: 'ente'.
													   true ] ]) and: [
											  (among1 ~= 5 or: [
													   self r1 and: [
															   self replaceSlice: ''.
															   cursor1 := limit - cursor.
															   sliceEnd := cursor.
															   among2 := self findBack: self standardSuffixAmong2.
															   (among2 > 0 and: [
																	    sliceStart := cursor.
																	    self r2 and: [
																			    self replaceSlice: ''.
																			    among2 ~= 1 or: [
																					    sliceEnd := cursor.
																					    (self readBack: 'at') and: [
																							    sliceStart := cursor.
																							    self r2 and: [
																									    self replaceSlice: ''.
																									    true ] ] ] ] ]) or: [
																	   cursor := limit - cursor1.
																	   true ] ] ]) and: [
													  (among1 ~= 6 or: [
															   self r2 and: [
																	   self replaceSlice: ''.
																	   cursor2 := limit - cursor.
																	   sliceEnd := cursor.
																	   among3 := self findBack: self standardSuffixAmong3.
																	   (among3 > 0 and: [
																			    sliceStart := cursor.
																			    self r2 and: [
																					    self replaceSlice: ''.
																					    true ] ]) or: [
																			   cursor := limit - cursor2.
																			   true ] ] ]) and: [
															  (among1 ~= 7 or: [
																	   self r2 and: [
																			   self replaceSlice: ''.
																			   cursor3 := limit - cursor.
																			   sliceEnd := cursor.
																			   among4 := self findBack: self standardSuffixAmong4.
																			   (among4 > 0 and: [
																					    sliceStart := cursor.
																					    self r2 and: [
																							    self replaceSlice: ''.
																							    true ] ]) or: [
																					   cursor := limit - cursor3.
																					   true ] ] ]) and: [
																	  (among1 ~= 8 or: [
																			   self r2 and: [
																					   self replaceSlice: ''.
																					   cursor4 := limit - cursor.
																					   sliceEnd := cursor.
																					   ((self readBack: 'at') and: [
																							    sliceStart := cursor.
																							    self r2 and: [
																									    self replaceSlice: ''.
																									    true ] ]) or: [
																							   cursor := limit - cursor4.
																							   true ] ] ]) and: [
																			  among1 ~= 9 or: [
																					  self rv and: [
																							  (self readBack: 'e') and: [
																									  self replaceSlice: 'ir'.
																									  true ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> standardSuffixAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'eza' 1 ) #( 'ezas' 1 ) #( 'ico' 1 ) #( 'ica' 1 ) #( 'icos' 1 ) #( 'icas' 1 ) #( 'ismo' 1 ) #( 'ismos' 1 )
			     #( 'ável' 1 ) #( 'ível' 1 ) #( 'ista' 1 ) #( 'istas' 1 ) #( 'oso' 1 ) #( 'osa' 1 ) #( 'osos' 1 ) #( 'osas' 1 )
			     #( 'amento' 1 ) #( 'amentos' 1 ) #( 'imento' 1 ) #( 'imentos' 1 ) #( 'adora' 1 ) #( 'ador' 1 ) #( 'aça~o' 1 )
			     #( 'adoras' 1 ) #( 'adores' 1 ) #( 'aço~es' 1 ) #( 'ante' 1 ) #( 'antes' 1 ) #( 'ância' 1 ) #( 'logia' 2 ) #( 'logias'
			        2 ) #( 'uça~o' 3 ) #( 'uço~es' 3 ) #( 'ência' 4 ) #( 'ências' 4 ) #( 'amente' 5 ) #( 'mente' 6 ) #( 'idade' 7 )
			     #( 'idades' 7 ) #( 'iva' 8 ) #( 'ivo' 8 ) #( 'ivas' 8 ) #( 'ivos' 8 ) #( 'ira' 9 ) #( 'iras' 9 ) )
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> standardSuffixAmong2 [

	^ self among: 4 endings: #( #( 'iv' 1 ) #( 'os' 2 ) #( 'ic' 2 ) #( 'ad' 2 ) )
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> standardSuffixAmong3 [

	^ self among: 5 endings: #( #( 'ante' 1 ) #( 'avel' 1 ) #( 'ível' 1 ) )
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> standardSuffixAmong4 [

	^ self among: 6 endings: #( #( 'abil' 1 ) #( 'ic' 1 ) #( 'iv' 1 ) )
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 |
	cursor1 := cursor.
	self prelude.
	cursor := cursor1.
	cursor2 := cursor.
	self markRegions.
	cursor := cursor2.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	cursor8 := limit - cursor.
	cursor7 := limit - cursor.
	cursor4 := limit - cursor.
	((self standardSuffix or: [
			  cursor := limit - cursor4.
			  self verbSuffix ]) and: [
			 cursor := limit - cursor7.
			 cursor5 := limit - cursor.
			 sliceEnd := cursor.
			 (self readBack: 'i') and: [
					 sliceStart := cursor.
					 cursor6 := limit - cursor.
					 ((self readBack: 'c') and: [
							  cursor := limit - cursor6.
							  true ]) and: [
							 self rv and: [
									 self replaceSlice: ''.
									 true ] ] ].
			 cursor := limit - cursor5.
			 true ]) or: [
			cursor := limit - cursor8.
			self residualSuffix ].
	cursor := limit - cursor3.
	cursor9 := limit - cursor.
	self residualForm.
	cursor := limit - cursor9.
	cursor := limitBackward.
	cursor10 := cursor.
	self postlude.
	cursor := cursor10.
	^ true
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> v [

	^ self grouping: 1 characters: 'aeiouáéíóúâêô'
]

{ #category : 'routines' }
SnowballPortugueseStemmer >> verbSuffix [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: pV) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among1 := self findBack: self verbSuffixAmong1.
			  found1 := among1 > 0 and: [
					            sliceStart := cursor.
					            self replaceSlice: ''.
					            true ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballPortugueseStemmer >> verbSuffixAmong1 [

	^ self
		  among: 8
		  endings:
			  #( #( 'ada' 1 ) #( 'ida' 1 ) #( 'ia' 1 ) #( 'aria' 1 ) #( 'eria' 1 ) #( 'iria' 1 ) #( 'ará' 1 ) #( 'ara' 1 ) #( 'erá' 1 )
			     #( 'era' 1 ) #( 'irá' 1 ) #( 'ava' 1 ) #( 'asse' 1 ) #( 'esse' 1 ) #( 'isse' 1 ) #( 'aste' 1 ) #( 'este' 1 ) #( 'iste'
			        1 ) #( 'ei' 1 ) #( 'arei' 1 ) #( 'erei' 1 ) #( 'irei' 1 ) #( 'am' 1 ) #( 'iam' 1 ) #( 'ariam' 1 ) #( 'eriam' 1 )
			     #( 'iriam' 1 ) #( 'aram' 1 ) #( 'eram' 1 ) #( 'iram' 1 ) #( 'avam' 1 ) #( 'em' 1 ) #( 'arem' 1 ) #( 'erem' 1 )
			     #( 'irem' 1 ) #( 'assem' 1 ) #( 'essem' 1 ) #( 'issem' 1 ) #( 'ado' 1 ) #( 'ido' 1 ) #( 'ando' 1 ) #( 'endo' 1 )
			     #( 'indo' 1 ) #( 'ara~o' 1 ) #( 'era~o' 1 ) #( 'ira~o' 1 ) #( 'ar' 1 ) #( 'er' 1 ) #( 'ir' 1 ) #( 'as' 1 ) #( 'adas'
			        1 ) #( 'idas' 1 ) #( 'ias' 1 ) #( 'arias' 1 ) #( 'erias' 1 ) #( 'irias' 1 ) #( 'arás' 1 ) #( 'aras' 1 ) #( 'erás'
			        1 ) #( 'eras' 1 ) #( 'irás' 1 ) #( 'avas' 1 ) #( 'es' 1 ) #( 'ardes' 1 ) #( 'erdes' 1 ) #( 'irdes' 1 ) #( 'ares' 1 )
			     #( 'eres' 1 ) #( 'ires' 1 ) #( 'asses' 1 ) #( 'esses' 1 ) #( 'isses' 1 ) #( 'astes' 1 ) #( 'estes' 1 ) #( 'istes' 1 )
			     #( 'is' 1 ) #( 'ais' 1 ) #( 'eis' 1 ) #( 'íeis' 1 ) #( 'aríeis' 1 ) #( 'eríeis' 1 ) #( 'iríeis' 1 ) #( 'áreis' 1 )
			     #( 'areis' 1 ) #( 'éreis' 1 ) #( 'ereis' 1 ) #( 'íreis' 1 ) #( 'ireis' 1 ) #( 'ásseis' 1 ) #( 'ésseis' 1 ) #( 'ísseis'
			        1 ) #( 'áveis' 1 ) #( 'ados' 1 ) #( 'idos' 1 ) #( 'ámos' 1 ) #( 'amos' 1 ) #( 'íamos' 1 ) #( 'aríamos' 1 )
			     #( 'eríamos' 1 ) #( 'iríamos' 1 ) #( 'áramos' 1 ) #( 'éramos' 1 ) #( 'íramos' 1 ) #( 'ávamos' 1 ) #( 'emos' 1 )
			     #( 'aremos' 1 ) #( 'eremos' 1 ) #( 'iremos' 1 ) #( 'ássemos' 1 ) #( 'êssemos' 1 ) #( 'íssemos' 1 ) #( 'imos' 1 )
			     #( 'armos' 1 ) #( 'ermos' 1 ) #( 'irmos' 1 ) #( 'eu' 1 ) #( 'iu' 1 ) #( 'ou' 1 ) #( 'ira' 1 ) #( 'iras' 1 ) )
]
