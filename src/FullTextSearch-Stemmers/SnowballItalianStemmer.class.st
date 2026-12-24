"
I am the algorithm `italian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'italian') stem: 'nasconderla'. ""'nascond'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/italian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballItalianStemmer',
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
SnowballItalianStemmer class >> languageCodes [

	^ #( 'italian' 'it' 'ita' )
]

{ #category : 'accessing' }
SnowballItalianStemmer class >> stopWords [

	^ #( 'a' 'abbia' 'abbiamo' 'abbiano' 'abbiate' 'ad' 'agl' 'agli' 'ai' 'al' 'all' 'alla' 'alle' 'allo' 'anche' 'avemmo' 'avendo'
	     'avesse' 'avessero' 'avessi' 'avessimo' 'aveste' 'avesti' 'avete' 'aveva' 'avevamo' 'avevano' 'avevate' 'avevi' 'avevo'
	     'avrai' 'avranno' 'avrebbe' 'avrebbero' 'avrei' 'avremmo' 'avremo' 'avreste' 'avresti' 'avrete' 'avrà' 'avrò' 'avuta'
	     'avute' 'avuti' 'avuto' 'c' 'che' 'chi' 'ci' 'coi' 'col' 'come' 'con' 'contro' 'cui' 'da' 'dagl' 'dagli' 'dai' 'dal' 'dall'
	     'dalla' 'dalle' 'dallo' 'degl' 'degli' 'dei' 'del' 'dell' 'della' 'delle' 'dello' 'di' 'dov' 'dove' 'e' 'ebbe' 'ebbero'
	     'ebbi' 'ed' 'era' 'erano' 'eravamo' 'eravate' 'eri' 'ero' 'essendo' 'faccia' 'facciamo' 'facciano' 'facciate' 'faccio'
	     'facemmo' 'facendo' 'facesse' 'facessero' 'facessi' 'facessimo' 'faceste' 'facesti' 'faceva' 'facevamo' 'facevano'
	     'facevate' 'facevi' 'facevo' 'fai' 'fanno' 'farai' 'faranno' 'farebbe' 'farebbero' 'farei' 'faremmo' 'faremo' 'fareste'
	     'faresti' 'farete' 'farà' 'farò' 'fece' 'fecero' 'feci' 'fosse' 'fossero' 'fossi' 'fossimo' 'foste' 'fosti' 'fu' 'fui' 'fummo'
	     'furono' 'gli' 'ha' 'hai' 'hanno' 'ho' 'i' 'il' 'in' 'io' 'l' 'la' 'le' 'lei' 'li' 'lo' 'loro' 'lui' 'ma' 'mi' 'mia' 'mie'
	     'miei' 'mio' 'ne' 'negl' 'negli' 'nei' 'nel' 'nell' 'nella' 'nelle' 'nello' 'noi' 'non' 'nostra' 'nostre' 'nostri' 'nostro'
	     'o' 'per' 'perché' 'più' 'quale' 'quanta' 'quante' 'quanti' 'quanto' 'quella' 'quelle' 'quelli' 'quello' 'questa' 'queste'
	     'questi' 'questo' 'sarai' 'saranno' 'sarebbe' 'sarebbero' 'sarei' 'saremmo' 'saremo' 'sareste' 'saresti' 'sarete' 'sarà'
	     'sarò' 'se' 'sei' 'si' 'sia' 'siamo' 'siano' 'siate' 'siete' 'sono' 'sta' 'stai' 'stando' 'stanno' 'starai' 'staranno'
	     'starebbe' 'starebbero' 'starei' 'staremmo' 'staremo' 'stareste' 'staresti' 'starete' 'starà' 'starò' 'stava' 'stavamo'
	     'stavano' 'stavate' 'stavi' 'stavo' 'stemmo' 'stesse' 'stessero' 'stessi' 'stessimo' 'steste' 'stesti' 'stette' 'stettero'
	     'stetti' 'stia' 'stiamo' 'stiano' 'stiate' 'sto' 'su' 'sua' 'sue' 'sugl' 'sugli' 'sui' 'sul' 'sull' 'sulla' 'sulle' 'sullo'
	     'suo' 'suoi' 'ti' 'tra' 'tu' 'tua' 'tue' 'tuo' 'tuoi' 'tutti' 'tutto' 'un' 'una' 'uno' 'vi' 'voi' 'vostra' 'vostre' 'vostri'
	     'vostro' 'è' )
]

{ #category : 'accessing' }
SnowballItalianStemmer class >> tableCount [

	^ 12
]

{ #category : 'tables' }
SnowballItalianStemmer >> aeio [

	^ self grouping: 11 characters: 'aeioàèìò'
]

{ #category : 'routines' }
SnowballItalianStemmer >> attachedPronoun [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self attachedPronounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among2 := self findBack: self attachedPronounAmong2.
			  among2 > 0 and: [
					  self rv and: [
							  among2 = 1 ifTrue: [ self replaceSlice: '' ].
							  among2 = 2 ifTrue: [ self replaceSlice: 'e' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballItalianStemmer >> attachedPronounAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'ci' 1 ) #( 'gli' 1 ) #( 'la' 1 ) #( 'le' 1 ) #( 'li' 1 ) #( 'lo' 1 ) #( 'mi' 1 ) #( 'ne' 1 ) #( 'si' 1 ) #( 'ti' 1 )
			     #( 'vi' 1 ) #( 'sene' 1 ) #( 'gliela' 1 ) #( 'gliele' 1 ) #( 'glieli' 1 ) #( 'glielo' 1 ) #( 'gliene' 1 ) #( 'mela' 1 )
			     #( 'mele' 1 ) #( 'meli' 1 ) #( 'melo' 1 ) #( 'mene' 1 ) #( 'tela' 1 ) #( 'tele' 1 ) #( 'teli' 1 ) #( 'telo' 1 )
			     #( 'tene' 1 ) #( 'cela' 1 ) #( 'cele' 1 ) #( 'celi' 1 ) #( 'celo' 1 ) #( 'cene' 1 ) #( 'vela' 1 ) #( 'vele' 1 )
			     #( 'veli' 1 ) #( 'velo' 1 ) #( 'vene' 1 ) )
]

{ #category : 'tables' }
SnowballItalianStemmer >> attachedPronounAmong2 [

	^ self among: 6 endings: #( #( 'ando' 1 ) #( 'endo' 1 ) #( 'ar' 2 ) #( 'er' 2 ) #( 'ir' 2 ) )
]

{ #category : 'tables' }
SnowballItalianStemmer >> cg [

	^ self grouping: 12 characters: 'cg'
]

{ #category : 'routines' }
SnowballItalianStemmer >> elisions [

	| among1 cursor1 |
	sliceStart := cursor.
	among1 := self find: self elisionsAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  cursor1 := cursor.
			  ((cursor >= limit) not and: [
					   cursor := cursor1.
					   true ]) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballItalianStemmer >> elisionsAmong1 [

	^ self
		  among: 2
		  strings:
			  #( #( 'd''' 1 ) #( 'l''' 1 ) #( 'm''' 1 ) #( 's''' 1 ) #( 't''' 1 ) #( 'v''' 1 ) #( 'all''' 1 ) #( 'dall''' 1 )
			     #( 'dell''' 1 ) #( 'gl''' 1 ) #( 'nell''' 1 ) #( 'quell''' 1 ) #( 'quest''' 1 ) #( 'sull''' 1 ) #( 'tutt''' 1 )
			     #( 'un''' 1 ) )
]

{ #category : 'initialization' }
SnowballItalianStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballItalianStemmer >> markRegions [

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
			 (self read: 'divan') or: [
					 cursor := cursor4.
					 (self readNotIn: self v) and: [
							 cursor3 := cursor.
							 ((self readNotIn: self v) and: [ self goPastIn: self v ]) or: [
									 cursor := cursor3.
									 (self readIn: self v) and: [ self next ] ] ] ] ]) and: [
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
SnowballItalianStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'u' ].
				among1 ~= 3 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballItalianStemmer >> postludeAmong1 [

	^ self among: 4 strings: #( #( 'I' 1 ) #( 'U' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballItalianStemmer >> prelude [

	| cursor1 cursor2 among1 cursor3 cursor4 found1 cursor5 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		sliceStart := cursor.
		among1 := self find: self preludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'à' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'è' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'ì' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'ò' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'ù' ].
				among1 = 6 ifTrue: [ self replaceSlice: 'qU' ].
				among1 ~= 7 or: [ self next ] ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	[
		cursor3 := cursor.
		[
			cursor4 := cursor.
			(found1 := (self readIn: self v) and: [
					           sliceStart := cursor.
					           cursor5 := cursor.
					           ((self read: 'u') and: [
							            sliceEnd := cursor.
							            (self readIn: self v) and: [
									            self replaceSlice: 'U'.
									            true ] ]) or: [
							           cursor := cursor5.
							           (self read: 'i') and: [
									           sliceEnd := cursor.
									           (self readIn: self v) and: [
											           self replaceSlice: 'I'.
											           true ] ] ] ]) or: [
					cursor := cursor4.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor4.
				true ] ] whileTrue.
	cursor := cursor3.
	^ true
]

{ #category : 'tables' }
SnowballItalianStemmer >> preludeAmong1 [

	^ self among: 3 strings: #( #( 'á' 1 ) #( 'é' 2 ) #( 'í' 3 ) #( 'ó' 4 ) #( 'ú' 5 ) #( 'qu' 6 ) #( '' 7 ) )
]

{ #category : 'routines' }
SnowballItalianStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballItalianStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballItalianStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballItalianStemmer >> standardSuffix [

	| among1 cursor1 cursor2 among2 cursor3 among3 cursor4 |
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
															   self rv and: [
																	   self replaceSlice: ''.
																	   true ] ]) and: [
															  (among1 ~= 7 or: [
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
																	  (among1 ~= 8 or: [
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
																			  among1 ~= 9 or: [
																					  self r2 and: [
																							  self replaceSlice: ''.
																							  cursor4 := limit - cursor.
																							  sliceEnd := cursor.
																							  ((self readBack: 'at') and: [
																									   sliceStart := cursor.
																									   self r2 and: [
																											   self replaceSlice: ''.
																											   sliceEnd := cursor.
																											   (self readBack: 'ic') and: [
																													   sliceStart := cursor.
																													   self r2 and: [
																															   self replaceSlice: ''.
																															   true ] ] ] ]) or: [
																									  cursor := limit - cursor4.
																									  true ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballItalianStemmer >> standardSuffixAmong1 [

	^ self
		  among: 9
		  endings:
			  #( #( 'anza' 1 ) #( 'anze' 1 ) #( 'ico' 1 ) #( 'ici' 1 ) #( 'ica' 1 ) #( 'ice' 1 ) #( 'iche' 1 ) #( 'ichi' 1 ) #( 'ismo'
			        1 ) #( 'ismi' 1 ) #( 'abile' 1 ) #( 'abili' 1 ) #( 'ibile' 1 ) #( 'ibili' 1 ) #( 'ista' 1 ) #( 'iste' 1 ) #( 'isti'
			        1 ) #( 'istà' 1 ) #( 'istè' 1 ) #( 'istì' 1 ) #( 'oso' 1 ) #( 'osi' 1 ) #( 'osa' 1 ) #( 'ose' 1 ) #( 'mente' 1 )
			     #( 'atrice' 1 ) #( 'atrici' 1 ) #( 'ante' 1 ) #( 'anti' 1 ) #( 'azione' 2 ) #( 'azioni' 2 ) #( 'atore' 2 ) #( 'atori'
			        2 ) #( 'logia' 3 ) #( 'logie' 3 ) #( 'uzione' 4 ) #( 'uzioni' 4 ) #( 'usione' 4 ) #( 'usioni' 4 ) #( 'enza' 5 )
			     #( 'enze' 5 ) #( 'amento' 6 ) #( 'amenti' 6 ) #( 'imento' 6 ) #( 'imenti' 6 ) #( 'amente' 7 ) #( 'ità' 8 ) #( 'ivo' 9 )
			     #( 'ivi' 9 ) #( 'iva' 9 ) #( 'ive' 9 ) )
]

{ #category : 'tables' }
SnowballItalianStemmer >> standardSuffixAmong2 [

	^ self among: 7 endings: #( #( 'iv' 1 ) #( 'os' 2 ) #( 'ic' 2 ) #( 'abil' 2 ) )
]

{ #category : 'tables' }
SnowballItalianStemmer >> standardSuffixAmong3 [

	^ self among: 8 endings: #( #( 'abil' 1 ) #( 'ic' 1 ) #( 'iv' 1 ) )
]

{ #category : 'routines' }
SnowballItalianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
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
	self attachedPronoun.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	cursor6 := limit - cursor.
	self standardSuffix or: [
			cursor := limit - cursor6.
			self verbSuffix ].
	cursor := limit - cursor5.
	cursor7 := limit - cursor.
	self vowelSuffix.
	cursor := limit - cursor7.
	cursor := limitBackward.
	cursor8 := cursor.
	self postlude.
	cursor := cursor8.
	^ true
]

{ #category : 'tables' }
SnowballItalianStemmer >> v [

	^ self grouping: 1 characters: 'aeiouàèìòù'
]

{ #category : 'routines' }
SnowballItalianStemmer >> verbSuffix [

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
SnowballItalianStemmer >> verbSuffixAmong1 [

	^ self
		  among: 10
		  endings:
			  #( #( 'ammo' 1 ) #( 'ando' 1 ) #( 'ano' 1 ) #( 'are' 1 ) #( 'arono' 1 ) #( 'asse' 1 ) #( 'assero' 1 ) #( 'assi' 1 )
			     #( 'assimo' 1 ) #( 'ata' 1 ) #( 'ate' 1 ) #( 'ati' 1 ) #( 'ato' 1 ) #( 'ava' 1 ) #( 'avamo' 1 ) #( 'avano' 1 )
			     #( 'avate' 1 ) #( 'avi' 1 ) #( 'avo' 1 ) #( 'emmo' 1 ) #( 'enda' 1 ) #( 'ende' 1 ) #( 'endi' 1 ) #( 'endo' 1 )
			     #( 'erà' 1 ) #( 'erai' 1 ) #( 'eranno' 1 ) #( 'ere' 1 ) #( 'erebbe' 1 ) #( 'erebbero' 1 ) #( 'erei' 1 ) #( 'eremmo'
			        1 ) #( 'eremo' 1 ) #( 'ereste' 1 ) #( 'eresti' 1 ) #( 'erete' 1 ) #( 'erò' 1 ) #( 'erono' 1 ) #( 'essero' 1 )
			     #( 'ete' 1 ) #( 'eva' 1 ) #( 'evamo' 1 ) #( 'evano' 1 ) #( 'evate' 1 ) #( 'evi' 1 ) #( 'evo' 1 ) #( 'Yamo' 1 )
			     #( 'iamo' 1 ) #( 'immo' 1 ) #( 'irà' 1 ) #( 'irai' 1 ) #( 'iranno' 1 ) #( 'ire' 1 ) #( 'irebbe' 1 ) #( 'irebbero'
			        1 ) #( 'irei' 1 ) #( 'iremmo' 1 ) #( 'iremo' 1 ) #( 'ireste' 1 ) #( 'iresti' 1 ) #( 'irete' 1 ) #( 'irò' 1 )
			     #( 'irono' 1 ) #( 'isca' 1 ) #( 'iscano' 1 ) #( 'isce' 1 ) #( 'isci' 1 ) #( 'isco' 1 ) #( 'iscono' 1 ) #( 'issero'
			        1 ) #( 'ita' 1 ) #( 'ite' 1 ) #( 'iti' 1 ) #( 'ito' 1 ) #( 'iva' 1 ) #( 'ivamo' 1 ) #( 'ivano' 1 ) #( 'ivate' 1 )
			     #( 'ivi' 1 ) #( 'ivo' 1 ) #( 'ono' 1 ) #( 'uta' 1 ) #( 'ute' 1 ) #( 'uti' 1 ) #( 'uto' 1 ) #( 'ar' 1 ) #( 'ir' 1 ) )
]

{ #category : 'routines' }
SnowballItalianStemmer >> vowelSuffix [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	^ (((self readBackIn: self aeio) and: [
			    sliceStart := cursor.
			    self rv and: [
					    self replaceSlice: ''.
					    sliceEnd := cursor.
					    (self readBack: 'i') and: [
							    sliceStart := cursor.
							    self rv and: [
									    self replaceSlice: ''.
									    true ] ] ] ]) or: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  ((self readBack: 'h') and: [
					   sliceStart := cursor.
					   (self readBackIn: self cg) and: [
							   self rv and: [
									   self replaceSlice: ''.
									   true ] ] ]) or: [
					  cursor := limit - cursor2.
					  true ] ]
]
