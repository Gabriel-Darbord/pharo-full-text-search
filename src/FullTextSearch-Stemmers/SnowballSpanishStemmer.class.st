"
I am the algorithm `spanish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'spanish') stem: 'bosques'. ""'bosqu'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/spanish.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballSpanishStemmer',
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
SnowballSpanishStemmer class >> languageCodes [

	^ #( 'spanish' 'es' 'esl' 'spa' )
]

{ #category : 'accessing' }
SnowballSpanishStemmer class >> stopWords [

	^ #( 'a' 'al' 'algo' 'algunas' 'algunos' 'ante' 'antes' 'como' 'con' 'contra' 'cual' 'cuando' 'de' 'del' 'desde' 'donde' 'durante'
	     'e' 'el' 'ella' 'ellas' 'ellos' 'en' 'entre' 'era' 'erais' 'eran' 'eras' 'eres' 'es' 'esa' 'esas' 'ese' 'eso' 'esos' 'esta'
	     'estaba' 'estabais' 'estaban' 'estabas' 'estad' 'estada' 'estadas' 'estado' 'estados' 'estamos' 'estando' 'estar' 'estaremos'
	     'estará' 'estarán' 'estarás' 'estaré' 'estaréis' 'estaría' 'estaríais' 'estaríamos' 'estarían' 'estarías' 'estas' 'este'
	     'estemos' 'esto' 'estos' 'estoy' 'estuve' 'estuviera' 'estuvierais' 'estuvieran' 'estuvieras' 'estuvieron' 'estuviese'
	     'estuvieseis' 'estuviesen' 'estuvieses' 'estuvimos' 'estuviste' 'estuvisteis' 'estuviéramos' 'estuviésemos' 'estuvo'
	     'está' 'estábamos' 'estáis' 'están' 'estás' 'esté' 'estéis' 'estén' 'estés' 'fue' 'fuera' 'fuerais' 'fueran' 'fueras'
	     'fueron' 'fuese' 'fueseis' 'fuesen' 'fueses' 'fui' 'fuimos' 'fuiste' 'fuisteis' 'fuéramos' 'fuésemos' 'ha' 'habida' 'habidas'
	     'habido' 'habidos' 'habiendo' 'habremos' 'habrá' 'habrán' 'habrás' 'habré' 'habréis' 'habría' 'habríais' 'habríamos'
	     'habrían' 'habrías' 'habéis' 'había' 'habíais' 'habíamos' 'habían' 'habías' 'han' 'has' 'hasta' 'hay' 'haya' 'hayamos'
	     'hayan' 'hayas' 'hayáis' 'he' 'hemos' 'hube' 'hubiera' 'hubierais' 'hubieran' 'hubieras' 'hubieron' 'hubiese' 'hubieseis'
	     'hubiesen' 'hubieses' 'hubimos' 'hubiste' 'hubisteis' 'hubiéramos' 'hubiésemos' 'hubo' 'la' 'las' 'le' 'les' 'lo' 'los'
	     'me' 'mi' 'mis' 'mucho' 'muchos' 'muy' 'más' 'mí' 'mía' 'mías' 'mío' 'míos' 'nada' 'ni' 'no' 'nos' 'nosotras' 'nosotros'
	     'nuestra' 'nuestras' 'nuestro' 'nuestros' 'o' 'os' 'otra' 'otras' 'otro' 'otros' 'para' 'pero' 'poco' 'por' 'porque'
	     'que' 'quien' 'quienes' 'qué' 'se' 'sea' 'seamos' 'sean' 'seas' 'seremos' 'será' 'serán' 'serás' 'seré' 'seréis' 'sería'
	     'seríais' 'seríamos' 'serían' 'serías' 'seáis' 'sido' 'siendo' 'sin' 'sobre' 'sois' 'somos' 'son' 'soy' 'su' 'sus' 'suya'
	     'suyas' 'suyo' 'suyos' 'sí' 'también' 'tanto' 'te' 'tendremos' 'tendrá' 'tendrán' 'tendrás' 'tendré' 'tendréis' 'tendría'
	     'tendríais' 'tendríamos' 'tendrían' 'tendrías' 'tened' 'tenemos' 'tenga' 'tengamos' 'tengan' 'tengas' 'tengo' 'tengáis'
	     'tenida' 'tenidas' 'tenido' 'tenidos' 'teniendo' 'tenéis' 'tenía' 'teníais' 'teníamos' 'tenían' 'tenías' 'ti' 'tiene'
	     'tienen' 'tienes' 'todo' 'todos' 'tu' 'tus' 'tuve' 'tuviera' 'tuvierais' 'tuvieran' 'tuvieras' 'tuvieron' 'tuviese'
	     'tuvieseis' 'tuviesen' 'tuvieses' 'tuvimos' 'tuviste' 'tuvisteis' 'tuviéramos' 'tuviésemos' 'tuvo' 'tuya' 'tuyas' 'tuyo'
	     'tuyos' 'tú' 'un' 'una' 'uno' 'unos' 'vosotras' 'vosotros' 'vuestra' 'vuestras' 'vuestro' 'vuestros' 'y' 'ya' 'yo' 'él' 'éramos' )
]

{ #category : 'accessing' }
SnowballSpanishStemmer class >> tableCount [

	^ 11
]

{ #category : 'routines' }
SnowballSpanishStemmer >> attachedPronoun [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self attachedPronounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among2 := self findBack: self attachedPronounAmong2.
			  among2 > 0 and: [
					  self rv and: [
							  among2 = 1 ifTrue: [
									  sliceStart := cursor.
									  self replaceSlice: 'iendo' ].
							  among2 = 2 ifTrue: [
									  sliceStart := cursor.
									  self replaceSlice: 'ando' ].
							  among2 = 3 ifTrue: [
									  sliceStart := cursor.
									  self replaceSlice: 'ar' ].
							  among2 = 4 ifTrue: [
									  sliceStart := cursor.
									  self replaceSlice: 'er' ].
							  among2 = 5 ifTrue: [
									  sliceStart := cursor.
									  self replaceSlice: 'ir' ].
							  among2 = 6 ifTrue: [ self replaceSlice: '' ].
							  among2 ~= 7 or: [
									  (self readBack: 'u') and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballSpanishStemmer >> attachedPronounAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'me' 1 ) #( 'se' 1 ) #( 'sela' 1 ) #( 'selo' 1 ) #( 'selas' 1 ) #( 'selos' 1 ) #( 'la' 1 ) #( 'le' 1 ) #( 'lo' 1 )
			     #( 'las' 1 ) #( 'les' 1 ) #( 'los' 1 ) #( 'nos' 1 ) )
]

{ #category : 'tables' }
SnowballSpanishStemmer >> attachedPronounAmong2 [

	^ self
		  among: 4
		  endings:
			  #( #( 'iéndo' 1 ) #( 'ándo' 2 ) #( 'ár' 3 ) #( 'ér' 4 ) #( 'ír' 5 ) #( 'ando' 6 ) #( 'iendo' 6 ) #( 'ar' 6 ) #( 'er' 6 )
			     #( 'ir' 6 ) #( 'yendo' 7 ) )
]

{ #category : 'initialization' }
SnowballSpanishStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballSpanishStemmer >> markRegions [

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
SnowballSpanishStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'o' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'u' ].
				among1 ~= 6 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballSpanishStemmer >> postludeAmong1 [

	^ self among: 2 strings: #( #( 'á' 1 ) #( 'é' 2 ) #( 'í' 3 ) #( 'ó' 4 ) #( 'ú' 5 ) #( '' 6 ) )
]

{ #category : 'routines' }
SnowballSpanishStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballSpanishStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballSpanishStemmer >> residualSuffix [

	| among1 cursor1 cursor2 |
	sliceEnd := cursor.
	among1 := self findBack: self residualSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self rv and: [
									  self replaceSlice: ''.
									  cursor1 := limit - cursor.
									  sliceEnd := cursor.
									  ((self readBack: 'u') and: [
											   sliceStart := cursor.
											   cursor2 := limit - cursor.
											   ((self readBack: 'g') and: [
													    cursor := limit - cursor2.
													    true ]) and: [
													   self rv and: [
															   self replaceSlice: ''.
															   true ] ] ]) or: [
											  cursor := limit - cursor1.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballSpanishStemmer >> residualSuffixAmong1 [

	^ self among: 11 endings: #( #( 'os' 1 ) #( 'a' 1 ) #( 'o' 1 ) #( 'á' 1 ) #( 'í' 1 ) #( 'ó' 1 ) #( 'e' 2 ) #( 'é' 2 ) )
]

{ #category : 'routines' }
SnowballSpanishStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballSpanishStemmer >> standardSuffix [

	| among1 cursor1 cursor2 among2 cursor3 among3 cursor4 among4 cursor5 |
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
											    self r2 and: [
													    self replaceSlice: ''.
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
															   self replaceSlice: 'ente'.
															   true ] ]) and: [
													  (among1 ~= 6 or: [
															   self r1 and: [
																	   self replaceSlice: ''.
																	   cursor2 := limit - cursor.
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
																			   cursor := limit - cursor2.
																			   true ] ] ]) and: [
															  (among1 ~= 7 or: [
																	   self r2 and: [
																			   self replaceSlice: ''.
																			   cursor3 := limit - cursor.
																			   sliceEnd := cursor.
																			   among3 := self findBack: self standardSuffixAmong3.
																			   (among3 > 0 and: [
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
																					   among4 := self findBack: self standardSuffixAmong4.
																					   (among4 > 0 and: [
																							    sliceStart := cursor.
																							    self r2 and: [
																									    self replaceSlice: ''.
																									    true ] ]) or: [
																							   cursor := limit - cursor4.
																							   true ] ] ]) and: [
																			  among1 ~= 9 or: [
																					  self r2 and: [
																							  self replaceSlice: ''.
																							  cursor5 := limit - cursor.
																							  sliceEnd := cursor.
																							  ((self readBack: 'at') and: [
																									   sliceStart := cursor.
																									   self r2 and: [
																											   self replaceSlice: ''.
																											   true ] ]) or: [
																									  cursor := limit - cursor5.
																									  true ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballSpanishStemmer >> standardSuffixAmong1 [

	^ self
		  among: 8
		  endings:
			  #( #( 'anza' 1 ) #( 'anzas' 1 ) #( 'ico' 1 ) #( 'ica' 1 ) #( 'icos' 1 ) #( 'icas' 1 ) #( 'ismo' 1 ) #( 'ismos' 1 )
			     #( 'able' 1 ) #( 'ables' 1 ) #( 'ible' 1 ) #( 'ibles' 1 ) #( 'ista' 1 ) #( 'istas' 1 ) #( 'oso' 1 ) #( 'osa' 1 )
			     #( 'osos' 1 ) #( 'osas' 1 ) #( 'amiento' 1 ) #( 'amientos' 1 ) #( 'imiento' 1 ) #( 'imientos' 1 ) #( 'adora' 2 )
			     #( 'ador' 2 ) #( 'ación' 2 ) #( 'adoras' 2 ) #( 'adores' 2 ) #( 'aciones' 2 ) #( 'ante' 2 ) #( 'antes' 2 ) #( 'ancia'
			        2 ) #( 'ancias' 2 ) #( 'acion' 2 ) #( 'logía' 3 ) #( 'logías' 3 ) #( 'ución' 4 ) #( 'uciones' 4 ) #( 'ucion' 4 )
			     #( 'encia' 5 ) #( 'encias' 5 ) #( 'amente' 6 ) #( 'mente' 7 ) #( 'idad' 8 ) #( 'idades' 8 ) #( 'iva' 9 ) #( 'ivo' 9 )
			     #( 'ivas' 9 ) #( 'ivos' 9 ) )
]

{ #category : 'tables' }
SnowballSpanishStemmer >> standardSuffixAmong2 [

	^ self among: 5 endings: #( #( 'iv' 1 ) #( 'os' 2 ) #( 'ic' 2 ) #( 'ad' 2 ) )
]

{ #category : 'tables' }
SnowballSpanishStemmer >> standardSuffixAmong3 [

	^ self among: 6 endings: #( #( 'ante' 1 ) #( 'able' 1 ) #( 'ible' 1 ) )
]

{ #category : 'tables' }
SnowballSpanishStemmer >> standardSuffixAmong4 [

	^ self among: 7 endings: #( #( 'abil' 1 ) #( 'ic' 1 ) #( 'iv' 1 ) )
]

{ #category : 'routines' }
SnowballSpanishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	cursor2 := limit - cursor.
	self attachedPronoun.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	cursor4 := limit - cursor.
	self standardSuffix or: [
			cursor := limit - cursor4.
			self yVerbSuffix or: [
					cursor := limit - cursor4.
					self verbSuffix ] ].
	cursor := limit - cursor3.
	cursor5 := limit - cursor.
	self residualSuffix.
	cursor := limit - cursor5.
	cursor := limitBackward.
	cursor6 := cursor.
	self postlude.
	cursor := cursor6.
	^ true
]

{ #category : 'tables' }
SnowballSpanishStemmer >> v [

	^ self grouping: 1 characters: 'aeiouáéíóúü'
]

{ #category : 'routines' }
SnowballSpanishStemmer >> verbSuffix [

	| cursor1 limit1 found1 among1 cursor2 cursor3 |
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
					   cursor2 := limit - cursor.
					   (((self readBack: 'u') and: [
							     cursor3 := limit - cursor.
							     (self readBack: 'g') and: [
									     cursor := limit - cursor3.
									     true ] ]) or: [
							    cursor := limit - cursor2.
							    true ]) and: [
							   sliceStart := cursor.
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballSpanishStemmer >> verbSuffixAmong1 [

	^ self
		  among: 10
		  endings:
			  #( #( 'en' 1 ) #( 'es' 1 ) #( 'éis' 1 ) #( 'emos' 1 ) #( 'arían' 2 ) #( 'arías' 2 ) #( 'arán' 2 ) #( 'arás' 2 ) #( 'aríais'
			        2 ) #( 'aría' 2 ) #( 'aréis' 2 ) #( 'aríamos' 2 ) #( 'aremos' 2 ) #( 'ará' 2 ) #( 'aré' 2 ) #( 'erían' 2 )
			     #( 'erías' 2 ) #( 'erán' 2 ) #( 'erás' 2 ) #( 'eríais' 2 ) #( 'ería' 2 ) #( 'eréis' 2 ) #( 'eríamos' 2 ) #( 'eremos'
			        2 ) #( 'erá' 2 ) #( 'eré' 2 ) #( 'irían' 2 ) #( 'irías' 2 ) #( 'irán' 2 ) #( 'irás' 2 ) #( 'iríais' 2 ) #( 'iría'
			        2 ) #( 'iréis' 2 ) #( 'iríamos' 2 ) #( 'iremos' 2 ) #( 'irá' 2 ) #( 'iré' 2 ) #( 'aba' 2 ) #( 'ada' 2 ) #( 'ida' 2 )
			     #( 'ía' 2 ) #( 'ara' 2 ) #( 'iera' 2 ) #( 'ad' 2 ) #( 'ed' 2 ) #( 'id' 2 ) #( 'ase' 2 ) #( 'iese' 2 ) #( 'aste' 2 )
			     #( 'iste' 2 ) #( 'an' 2 ) #( 'aban' 2 ) #( 'ían' 2 ) #( 'aran' 2 ) #( 'ieran' 2 ) #( 'asen' 2 ) #( 'iesen' 2 )
			     #( 'aron' 2 ) #( 'ieron' 2 ) #( 'ado' 2 ) #( 'ido' 2 ) #( 'ando' 2 ) #( 'iendo' 2 ) #( 'ió' 2 ) #( 'ar' 2 ) #( 'er' 2 )
			     #( 'ir' 2 ) #( 'as' 2 ) #( 'abas' 2 ) #( 'adas' 2 ) #( 'idas' 2 ) #( 'ías' 2 ) #( 'aras' 2 ) #( 'ieras' 2 ) #( 'ases'
			        2 ) #( 'ieses' 2 ) #( 'ís' 2 ) #( 'áis' 2 ) #( 'abais' 2 ) #( 'íais' 2 ) #( 'arais' 2 ) #( 'ierais' 2 ) #( 'aseis'
			        2 ) #( 'ieseis' 2 ) #( 'asteis' 2 ) #( 'isteis' 2 ) #( 'ados' 2 ) #( 'idos' 2 ) #( 'amos' 2 ) #( 'ábamos' 2 )
			     #( 'íamos' 2 ) #( 'imos' 2 ) #( 'áramos' 2 ) #( 'iéramos' 2 ) #( 'iésemos' 2 ) #( 'ásemos' 2 ) )
]

{ #category : 'routines' }
SnowballSpanishStemmer >> yVerbSuffix [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: pV) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self yVerbSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (self readBack: 'u') and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballSpanishStemmer >> yVerbSuffixAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'ya' 1 ) #( 'ye' 1 ) #( 'yan' 1 ) #( 'yen' 1 ) #( 'yeron' 1 ) #( 'yendo' 1 ) #( 'yo' 1 ) #( 'yó' 1 ) #( 'yas' 1 )
			     #( 'yes' 1 ) #( 'yais' 1 ) #( 'yamos' 1 ) )
]
