"
I am the algorithm `catalan` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'catalan') stem: 'escalador'. ""'escal'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/catalan.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballCatalanStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'p2'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballCatalanStemmer class >> languageCodes [

	^ #( 'catalan' 'ca' 'cat' )
]

{ #category : 'accessing' }
SnowballCatalanStemmer class >> tableCount [

	^ 6
]

{ #category : 'routines' }
SnowballCatalanStemmer >> attachedPronoun [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self attachedPronounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballCatalanStemmer >> attachedPronounAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( '''s' 1 ) #( '''hi' 1 ) #( '''ho' 1 ) #( '''l' 1 ) #( '''ls' 1 ) #( '-ls' 1 ) #( '-la' 1 ) #( '-les' 1 ) #( '-li' 1 )
			     #( 'vos' 1 ) #( 'se' 1 ) #( 'nos' 1 ) #( '-nos' 1 ) #( '-us' 1 ) #( 'us' 1 ) #( '''n' 1 ) #( '''ns' 1 ) #( '-n' 1 )
			     #( '-ns' 1 ) #( '''m' 1 ) #( '-me' 1 ) #( '-m' 1 ) #( '-te' 1 ) #( '''t' 1 ) #( 'li' 1 ) #( 'lo' 1 ) #( 'los' 1 )
			     #( 'me' 1 ) #( 'sela' 1 ) #( 'selo' 1 ) #( 'selas' 1 ) #( 'selos' 1 ) #( 'le' 1 ) #( 'la' 1 ) #( 'las' 1 ) #( 'les' 1 )
			     #( 'ens' 1 ) #( 'ho' 1 ) #( 'hi' 1 ) )
]

{ #category : 'routines' }
SnowballCatalanStemmer >> cleaning [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self cleaningAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'i' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'o' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'u' ].
				among1 = 6 ifTrue: [ self replaceSlice: '.' ].
				among1 ~= 7 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballCatalanStemmer >> cleaningAmong1 [

	^ self
		  among: 2
		  strings:
			  #( #( 'á' 1 ) #( 'à' 1 ) #( 'é' 2 ) #( 'è' 2 ) #( 'í' 3 ) #( 'ì' 3 ) #( 'ó' 4 ) #( 'ò' 4 ) #( 'ú' 5 ) #( 'ü' 5 ) #( 'ï' 3 )
			     #( '·' 6 ) #( '' 7 ) )
]

{ #category : 'initialization' }
SnowballCatalanStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0
]

{ #category : 'routines' }
SnowballCatalanStemmer >> markRegions [

	| cursor1 |
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	(self goPastIn: self v) and: [
			(self goPastNotIn: self v) and: [
					p1 := cursor.
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballCatalanStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballCatalanStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballCatalanStemmer >> residualSuffix [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self residualSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r1 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self r1 and: [
									  self replaceSlice: 'ic'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballCatalanStemmer >> residualSuffixAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'os' 1 ) #( 'a' 1 ) #( 'o' 1 ) #( 'á' 1 ) #( 'à' 1 ) #( 'í' 1 ) #( 'ó' 1 ) #( 'e' 1 ) #( 'é' 1 ) #( 'eu' 1 )
			     #( 'iu' 1 ) #( 'is' 1 ) #( 'i' 1 ) #( 'ir' 1 ) #( 's' 1 ) #( 'ì' 1 ) #( 'itz' 1 ) #( 'ï' 1 ) #( 'ïn' 1 ) #( 'ïs' 1 )
			     #( 'it' 1 ) #( 'iqu' 2 ) )
]

{ #category : 'routines' }
SnowballCatalanStemmer >> standardSuffix [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r1 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   self r2 and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   self r2 and: [
											   self replaceSlice: 'log'.
											   true ] ]) and: [
									  (among1 ~= 4 or: [
											   self r2 and: [
													   self replaceSlice: 'ic'.
													   true ] ]) and: [
											  among1 ~= 5 or: [
													  self r1 and: [
															  self replaceSlice: 'c'.
															  true ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballCatalanStemmer >> standardSuffixAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'ar' 1 ) #( 'atge' 1 ) #( 'formes' 1 ) #( 'icte' 1 ) #( 'ictes' 1 ) #( 'ell' 1 ) #( 'ells' 1 ) #( 'ella' 1 )
			     #( 'és' 1 ) #( 'ès' 1 ) #( 'esc' 1 ) #( 'essa' 1 ) #( 'et' 1 ) #( 'ets' 1 ) #( 'eta' 1 ) #( 'eres' 1 ) #( 'eries' 1 )
			     #( 'ers' 1 ) #( 'ina' 1 ) #( 'ines' 1 ) #( 'able' 1 ) #( 'ls' 1 ) #( 'ió' 1 ) #( 'itat' 1 ) #( 'itats' 1 ) #( 'itzar'
			        1 ) #( 'iva' 1 ) #( 'ives' 1 ) #( 'ivisme' 1 ) #( 'ius' 1 ) #( 'fer' 1 ) #( 'ment' 1 ) #( 'amen' 1 ) #( 'ament' 1 )
			     #( 'aments' 1 ) #( 'ments' 1 ) #( 'ot' 1 ) #( 'sfera' 1 ) #( 'al' 1 ) #( 'als' 1 ) #( 'era' 1 ) #( 'ana' 1 ) #( 'iste'
			        1 ) #( 'aire' 1 ) #( 'eria' 1 ) #( 'esa' 1 ) #( 'eses' 1 ) #( 'esos' 1 ) #( 'or' 1 ) #( 'ícia' 1 ) #( 'ícies' 1 )
			     #( 'icis' 1 ) #( 'ici' 1 ) #( 'íci' 1 ) #( 'ícis' 1 ) #( 'ària' 1 ) #( 'àries' 1 ) #( 'alla' 1 ) #( 'ció' 1 ) #( 'cions'
			        1 ) #( 'nça' 1 ) #( 'nces' 1 ) #( 'ó' 1 ) #( 'dor' 1 ) #( 'all' 1 ) #( 'il' 1 ) #( 'ístic' 1 ) #( 'enc' 1 )
			     #( 'enca' 1 ) #( 'ís' 1 ) #( 'issa' 1 ) #( 'issos' 1 ) #( 'íssem' 1 ) #( 'íssiu' 1 ) #( 'issem' 1 ) #( 'isseu' 1 )
			     #( 'ísseu' 1 ) #( 'ós' 1 ) #( 'osa' 1 ) #( 'dora' 1 ) #( 'dores' 1 ) #( 'dors' 1 ) #( 'adura' 1 ) #( 'ble' 1 )
			     #( 'bles' 1 ) #( 'ívol' 1 ) #( 'ívola' 1 ) #( 'dís' 1 ) #( 'egar' 1 ) #( 'ejar' 1 ) #( 'ificar' 1 ) #( 'itar' 1 )
			     #( 'ables' 1 ) #( 'adors' 1 ) #( 'idores' 1 ) #( 'idors' 1 ) #( 'adora' 1 ) #( 'ació' 1 ) #( 'doras' 1 ) #( 'dur' 1 )
			     #( 'dures' 1 ) #( 'allengües' 1 ) #( 'ant' 1 ) #( 'ants' 1 ) #( 'ancia' 1 ) #( 'ancies' 1 ) #( 'atòria' 1 )
			     #( 'atòries' 1 ) #( 'tori' 1 ) #( 'toris' 1 ) #( 'ats' 1 ) #( 'ions' 1 ) #( 'ota' 1 ) #( 'isam' 1 ) #( 'ors' 1 )
			     #( 'ora' 1 ) #( 'ores' 1 ) #( 'isament' 1 ) #( 'bilitat' 1 ) #( 'bilitats' 1 ) #( 'ivitat' 1 ) #( 'ivitats' 1 )
			     #( 'ari' 1 ) #( 'aris' 1 ) #( 'ionisme' 1 ) #( 'ionista' 1 ) #( 'ionistes' 1 ) #( 'ialista' 1 ) #( 'ialistes' 1 )
			     #( 'ialisme' 1 ) #( 'ialismes' 1 ) #( 'ud' 1 ) #( 'uts' 1 ) #( 'uds' 1 ) #( 'encia' 1 ) #( 'encies' 1 ) #( 'ència' 1 )
			     #( 'ències' 1 ) #( 'ïtat' 1 ) #( 'ïtats' 1 ) #( 'atiu' 1 ) #( 'atius' 1 ) #( 'atives' 1 ) #( 'ativa' 1 ) #( 'ativitat'
			        1 ) #( 'ativitats' 1 ) #( 'ible' 1 ) #( 'ibles' 1 ) #( 'assa' 1 ) #( 'asses' 1 ) #( 'assos' 1 ) #( 'ent' 1 )
			     #( 'ents' 1 ) #( 'íssim' 1 ) #( 'íssima' 1 ) #( 'íssims' 1 ) #( 'íssimes' 1 ) #( 'ìssem' 1 ) #( 'ìsseu' 1 ) #( 'ìssin'
			        1 ) #( 'ims' 1 ) #( 'ima' 1 ) #( 'imes' 1 ) #( 'isme' 1 ) #( 'ista' 1 ) #( 'ismes' 1 ) #( 'istes' 1 ) #( 'inia' 1 )
			     #( 'inies' 1 ) #( 'íinia' 1 ) #( 'ínies' 1 ) #( 'ita' 1 ) #( 'ites' 1 ) #( 'triu' 1 ) #( 'trius' 1 ) #( 'oses' 1 )
			     #( 'osos' 1 ) #( 'ient' 1 ) #( 'otes' 1 ) #( 'ots' 1 ) #( 'acions' 2 ) #( 'ada' 2 ) #( 'ades' 2 ) #( 'logía' 3 )
			     #( 'logíes' 3 ) #( 'logia' 3 ) #( 'logies' 3 ) #( 'logi' 3 ) #( 'logis' 3 ) #( 'lógica' 3 ) #( 'lógics' 3 )
			     #( 'lógiques' 3 ) #( 'ic' 4 ) #( 'ica' 4 ) #( 'ics' 4 ) #( 'iques' 4 ) #( 'quíssim' 5 ) #( 'quíssims' 5 )
			     #( 'quíssimes' 5 ) #( 'quíssima' 5 ) )
]

{ #category : 'routines' }
SnowballCatalanStemmer >> stem [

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
			self verbSuffix ].
	cursor := limit - cursor3.
	cursor5 := limit - cursor.
	self residualSuffix.
	cursor := limit - cursor5.
	cursor := limitBackward.
	cursor6 := cursor.
	self cleaning.
	cursor := cursor6.
	^ true
]

{ #category : 'tables' }
SnowballCatalanStemmer >> v [

	^ self grouping: 1 characters: 'aeiouáàéèíïóòúü'
]

{ #category : 'routines' }
SnowballCatalanStemmer >> verbSuffix [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self verbSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r1 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self r2 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballCatalanStemmer >> verbSuffixAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'ador' 1 ) #( 'adora' 1 ) #( 'adors' 1 ) #( 'adores' 1 ) #( 're' 1 ) #( 'ie' 1 ) #( 'ent' 1 ) #( 'ents' 1 )
			     #( 'udes' 1 ) #( 'arà' 1 ) #( 'eren' 1 ) #( 'ará' 1 ) #( 'arían' 1 ) #( 'arías' 1 ) #( 'arán' 1 ) #( 'arás' 1 )
			     #( 'aríais' 1 ) #( 'aria' 1 ) #( 'arian' 1 ) #( 'arien' 1 ) #( 'aries' 1 ) #( 'aràs' 1 ) #( 'aría' 1 ) #( 'aréis' 1 )
			     #( 'aríamos' 1 ) #( 'aremos' 1 ) #( 'ara' 1 ) #( 'aré' 1 ) #( 'arés' 1 ) #( 'erían' 1 ) #( 'erías' 1 ) #( 'erán' 1 )
			     #( 'erás' 1 ) #( 'eríais' 1 ) #( 'ería' 1 ) #( 'eréis' 1 ) #( 'eríamos' 1 ) #( 'eremos' 1 ) #( 'erá' 1 ) #( 'eré' 1 )
			     #( 'er' 1 ) #( 'erau' 1 ) #( 'erass' 1 ) #( 'irían' 1 ) #( 'irías' 1 ) #( 'irán' 1 ) #( 'irás' 1 ) #( 'iríais' 1 )
			     #( 'iría' 1 ) #( 'iréis' 1 ) #( 'iríamos' 1 ) #( 'iremos' 1 ) #( 'irá' 1 ) #( 'iré' 1 ) #( 'írem' 1 ) #( 'íreu' 1 )
			     #( 'íeu' 1 ) #( 'ia' 1 ) #( 'ies' 1 ) #( 'íem' 1 ) #( 'ìeu' 1 ) #( 'ien' 1 ) #( 'at' 1 ) #( 'ut' 1 ) #( 'uda' 1 )
			     #( 'ava' 1 ) #( 'aves' 1 ) #( 'avem' 1 ) #( 'ávem' 1 ) #( 'àvem' 1 ) #( 'àveu' 1 ) #( 'áveu' 1 ) #( 'aven' 1 )
			     #( 'au' 1 ) #( 'ats' 1 ) #( 'asseu' 1 ) #( 'esseu' 1 ) #( 'eresseu' 1 ) #( 'àsseu' 1 ) #( 'àssem' 1 ) #( 'àssim' 1 )
			     #( 'àssiu' 1 ) #( 'essen' 1 ) #( 'esses' 1 ) #( 'assen' 1 ) #( 'asses' 1 ) #( 'assim' 1 ) #( 'assiu' 1 ) #( 'éssen'
			        1 ) #( 'ésseu' 1 ) #( 'éssim' 1 ) #( 'éssiu' 1 ) #( 'éssem' 1 ) #( 'í' 1 ) #( 'ares' 1 ) #( 'àrem' 1 ) #( 'àreu' 1 )
			     #( 'àren' 1 ) #( 'aríem' 1 ) #( 'aríeu' 1 ) #( 'areu' 1 ) #( 'aren' 1 ) #( 'ant' 1 ) #( 'ïm' 1 ) #( 'ïu' 1 ) #( 'és' 1 )
			     #( 'ïen' 1 ) #( 'en' 1 ) #( 'es' 1 ) #( 'em' 1 ) #( 'am' 1 ) #( 'ams' 1 ) #( 'ïa' 1 ) #( 'ïes' 1 ) #( 'dre' 1 )
			     #( 'eix' 1 ) #( 'eixer' 1 ) #( 'tzar' 1 ) #( 'eixes' 1 ) #( 'ides' 1 ) #( 'ïdes' 1 ) #( 'it' 1 ) #( 'ït' 1 ) #( 'ïda'
			        1 ) #( 'aba' 1 ) #( 'ada' 1 ) #( 'ades' 1 ) #( 'ida' 1 ) #( 'ía' 1 ) #( 'iera' 1 ) #( 'ad' 1 ) #( 'ed' 1 ) #( 'its'
			        1 ) #( 'id' 1 ) #( 'ids' 1 ) #( 'ase' 1 ) #( 'iese' 1 ) #( 'aste' 1 ) #( 'iste' 1 ) #( 'an' 1 ) #( 'aban' 1 )
			     #( 'ían' 1 ) #( 'aran' 1 ) #( 'ieran' 1 ) #( 'asen' 1 ) #( 'iesen' 1 ) #( 'aron' 1 ) #( 'ieron' 1 ) #( 'ado' 1 )
			     #( 'ido' 1 ) #( 'iendo' 1 ) #( 'ió' 1 ) #( 'ar' 1 ) #( 'ir' 1 ) #( 'as' 1 ) #( 'ieu' 1 ) #( 'ii' 1 ) #( 'io' 1 )
			     #( 'ià' 1 ) #( 'ess' 1 ) #( 'essin' 1 ) #( 'essis' 1 ) #( 'ass' 1 ) #( 'assin' 1 ) #( 'assis' 1 ) #( 'essim' 1 )
			     #( 'èssim' 1 ) #( 'èssiu' 1 ) #( 'abas' 1 ) #( 'adas' 1 ) #( 'idas' 1 ) #( 'ías' 1 ) #( 'aras' 1 ) #( 'ieras' 1 )
			     #( 'ases' 1 ) #( 'ieses' 1 ) #( 'ís' 1 ) #( 'áis' 1 ) #( 'abais' 1 ) #( 'íais' 1 ) #( 'arais' 1 ) #( 'ierais' 1 )
			     #( 'aseis' 1 ) #( 'ieseis' 1 ) #( 'asteis' 1 ) #( 'isteis' 1 ) #( 'ados' 1 ) #( 'idos' 1 ) #( 'amos' 1 ) #( 'ábamos'
			        1 ) #( 'íamos' 1 ) #( 'imos' 1 ) #( 'ques' 1 ) #( 'áramos' 1 ) #( 'iéramos' 1 ) #( 'iésemos' 1 ) #( 'ásemos' 1 )
			     #( 'ira' 1 ) #( 'iran' 1 ) #( 'irem' 1 ) #( 'iren' 1 ) #( 'ires' 1 ) #( 'ireu' 1 ) #( 'iria' 1 ) #( 'irien' 1 )
			     #( 'iries' 1 ) #( 'irà' 1 ) #( 'iràs' 1 ) #( 'irè' 1 ) #( 'irìem' 1 ) #( 'irìeu' 1 ) #( 'isquen' 1 ) #( 'iguem' 1 )
			     #( 'igueu' 1 ) #( 'esqui' 1 ) #( 'esquin' 1 ) #( 'esquis' 1 ) #( 'eixi' 1 ) #( 'eixin' 1 ) #( 'eixis' 1 ) #( 'eixen'
			        1 ) #( 'eixo' 1 ) #( 'isin' 1 ) #( 'isis' 1 ) #( 'esques' 1 ) #( 'sis' 1 ) #( 'sin' 1 ) #( 'int' 1 ) #( 'iríem' 1 )
			     #( 'iríeu' 1 ) #( 'isc' 1 ) #( 'atges' 1 ) #( 'esca' 1 ) #( 'esquen' 1 ) #( 'issen' 1 ) #( 'isses' 1 ) #( 'issin' 1 )
			     #( 'issis' 1 ) #( 'isca' 1 ) #( 'issiu' 1 ) #( 'issim' 1 ) #( 'ïsc' 1 ) #( 'ïsca' 1 ) #( 'ïssin' 1 ) #( 'íssiu' 1 )
			     #( 'íssim' 1 ) #( 'ïssis' 1 ) #( 'ïguem' 1 ) #( 'ïgueu' 1 ) #( 'ïra' 1 ) #( 'ïren' 1 ) #( 'ïres' 1 ) #( 'ïsquen' 1 )
			     #( 'ïsques' 1 ) #( 'ïssen' 1 ) #( 'ïsses' 1 ) #( 'ïxo' 1 ) #( 'ïxen' 1 ) #( 'ïxes' 1 ) #( 'ïx' 1 ) #( 'ixo' 1 )
			     #( 'ixen' 1 ) #( 'ixes' 1 ) #( 'ix' 1 ) #( 'ixa' 1 ) #( 'inin' 1 ) #( 'inis' 1 ) #( 'ini' 1 ) #( 'ineu' 1 ) #( 'itza'
			        1 ) #( 'itzi' 1 ) #( 'itzeu' 1 ) #( 'itzis' 1 ) #( 'itzo' 1 ) #( 'itz' 1 ) #( 'itzà' 1 ) #( 'arem' 1 ) #( 'in' 1 )
			     #( 'às' 1 ) #( 'iï' 1 ) #( 'iïn' 1 ) #( 'iïs' 1 ) #( 'ando' 2 ) )
]
