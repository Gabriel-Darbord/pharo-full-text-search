"
I am the algorithm `irish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'irish') stem: 'giobarsach'. ""'giobars'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/irish.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballIrishStemmer',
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
SnowballIrishStemmer class >> languageCodes [

	^ #( 'irish' 'ga' 'gle' )
]

{ #category : 'accessing' }
SnowballIrishStemmer class >> stopWords [

	^ #( 'a' 'ach' 'ag' 'agus' 'an' 'aon' 'ar' 'arna' 'as' 'b''' 'ba' 'beirt' 'bhúr' 'caoga' 'ceathair' 'ceathrar' 'chomh' 'chtó'
	     'chuig' 'chun' 'cois' 'céad' 'cúig' 'cúigear' 'd''' 'daichead' 'dar' 'de' 'deich' 'deichniúr' 'den' 'dhá' 'do' 'don' 'dtí'
	     'dá' 'dár' 'dó' 'faoi' 'faoin' 'faoina' 'faoinár' 'fara' 'fiche' 'gach' 'gan' 'go' 'gur' 'haon' 'hocht' 'i' 'iad' 'idir'
	     'in' 'ina' 'ins' 'inár' 'is' 'le' 'leis' 'lena' 'lenár' 'm''' 'mar' 'mo' 'mé' 'na' 'nach' 'naoi' 'naonúr' 'ná' 'ní' 'níor'
	     'nó' 'nócha' 'ocht' 'ochtar' 'os' 'roimh' 'sa' 'seacht' 'seachtar' 'seachtó' 'seasca' 'seisear' 'siad' 'sibh' 'sinn' 'sna'
	     'sé' 'sí' 'tar' 'thar' 'thú' 'triúr' 'trí' 'trína' 'trínár' 'tríocha' 'tú' 'um' 'ár' 'é' 'éis' 'í' 'ó' 'ón' 'óna' 'ónár' )
]

{ #category : 'accessing' }
SnowballIrishStemmer class >> tableCount [

	^ 5
]

{ #category : 'routines' }
SnowballIrishStemmer >> deriv [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self derivAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r2 and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: 'arc' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'gin' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'graf' ].
					  among1 = 5 ifTrue: [ self replaceSlice: 'paite' ].
					  among1 = 6 ifTrue: [ self replaceSlice: 'óid' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballIrishStemmer >> derivAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'acht' 1 ) #( 'eacht' 1 ) #( 'ach' 1 ) #( 'each' 1 ) #( 'eachtúil' 1 ) #( 'eachta' 1 ) #( 'achtúil' 1 )
			     #( 'achta' 1 ) #( 'arcacht' 2 ) #( 'arcachtaí' 2 ) #( 'arcachta' 2 ) #( 'gineach' 3 ) #( 'gineas' 3 ) #( 'ginis' 3 )
			     #( 'grafaíoch' 4 ) #( 'grafaíocht' 4 ) #( 'grafaíochta' 4 ) #( 'grafaíochtaí' 4 ) #( 'paite' 5 ) #( 'patach' 5 )
			     #( 'pataigh' 5 ) #( 'patacha' 5 ) #( 'óideach' 6 ) #( 'óideacha' 6 ) #( 'óidigh' 6 ) )
]

{ #category : 'routines' }
SnowballIrishStemmer >> initialMorph [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self initialMorphAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'f' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 's' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'b' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'c' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'd' ].
			  among1 = 7 ifTrue: [ self replaceSlice: 'g' ].
			  among1 = 8 ifTrue: [ self replaceSlice: 'p' ].
			  among1 = 9 ifTrue: [ self replaceSlice: 't' ].
			  among1 = 10 ifTrue: [ self replaceSlice: 'm' ].
			  true ]
]

{ #category : 'tables' }
SnowballIrishStemmer >> initialMorphAmong1 [

	^ self
		  among: 2
		  strings:
			  #( #( 'h-' 1 ) #( 'n-' 1 ) #( 't-' 1 ) #( 'd''' 1 ) #( 'd''fh' 2 ) #( 'm''' 1 ) #( 'b''' 1 ) #( 'sh' 3 ) #( 'mb' 4 )
			     #( 'gc' 5 ) #( 'nd' 6 ) #( 'bhf' 2 ) #( 'ng' 7 ) #( 'bp' 8 ) #( 'ts' 3 ) #( 'dt' 9 ) #( 'bh' 4 ) #( 'ch' 5 ) #( 'dh' 6 )
			     #( 'fh' 2 ) #( 'gh' 7 ) #( 'mh' 10 ) #( 'ph' 8 ) #( 'th' 9 ) )
]

{ #category : 'initialization' }
SnowballIrishStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballIrishStemmer >> markRegions [

	| cursor1 |
	pV := limit.
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	(self goPastIn: self v) and: [
			pV := cursor.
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
SnowballIrishStemmer >> nounSfx [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self nounSfxAmong1.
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
SnowballIrishStemmer >> nounSfxAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'amh' 1 ) #( 'eamh' 1 ) #( 'abh' 1 ) #( 'eabh' 1 ) #( 'aibh' 1 ) #( 'ibh' 1 ) #( 'aimh' 1 ) #( 'imh' 1 ) #( 'aíocht'
			        1 ) #( 'íocht' 1 ) #( 'aíochta' 1 ) #( 'íochta' 1 ) #( 'ire' 2 ) #( 'irí' 2 ) #( 'aire' 2 ) #( 'airí' 2 ) )
]

{ #category : 'routines' }
SnowballIrishStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballIrishStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballIrishStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballIrishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 |
	cursor1 := cursor.
	self initialMorph.
	cursor := cursor1.
	cursor2 := cursor.
	self markRegions.
	cursor := cursor2.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	self nounSfx.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self deriv.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self verbSfx.
	cursor := limit - cursor5.
	cursor := limitBackward.
	^ true
]

{ #category : 'tables' }
SnowballIrishStemmer >> v [

	^ self grouping: 1 characters: 'aeiouáéíóú'
]

{ #category : 'routines' }
SnowballIrishStemmer >> verbSfx [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self verbSfxAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self r1 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballIrishStemmer >> verbSfxAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'imid' 1 ) #( 'aimid' 1 ) #( 'ímid' 1 ) #( 'aímid' 1 ) #( 'faidh' 1 ) #( 'fidh' 1 ) #( 'ain' 2 ) #( 'eadh' 2 )
			     #( 'adh' 2 ) #( 'áil' 2 ) #( 'tear' 2 ) #( 'tar' 2 ) )
]
