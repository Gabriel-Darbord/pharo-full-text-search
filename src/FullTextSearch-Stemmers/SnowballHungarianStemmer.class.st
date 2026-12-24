"
I am the algorithm `hungarian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'hungarian') stem: 'beírjuk'. ""'beír'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/hungarian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballHungarianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballHungarianStemmer class >> languageCodes [

	^ #( 'hungarian' 'hu' 'hun' )
]

{ #category : 'accessing' }
SnowballHungarianStemmer class >> stopWords [

	^ #( 'a' 'abban' 'ahhoz' 'ahogy' 'ahol' 'aki' 'akik' 'akkor' 'alatt' 'amely' 'amelyek' 'amelyekben' 'amelyeket' 'amelyet'
	     'amelynek' 'ami' 'amikor' 'amit' 'amolyan' 'amíg' 'annak' 'arra' 'arról' 'az' 'azok' 'azon' 'azonban' 'azt' 'aztán' 'azután'
	     'azzal' 'azért' 'be' 'belül' 'benne' 'bár' 'cikk' 'cikkek' 'cikkeket' 'csak' 'de' 'e' 'ebben' 'eddig' 'egy' 'egyes' 'egyetlen'
	     'egyik' 'egyre' 'egyéb' 'egész' 'ehhez' 'ekkor' 'el' 'ellen' 'első' 'elég' 'elő' 'először' 'előtt' 'emilyen' 'ennek' 'erre'
	     'ez' 'ezek' 'ezen' 'ezt' 'ezzel' 'ezért' 'fel' 'felé' 'hanem' 'hiszen' 'hogy' 'hogyan' 'igen' 'ill' 'ill.' 'illetve'
	     'ilyen' 'ilyenkor' 'ismét' 'ison' 'itt' 'jobban' 'jó' 'jól' 'kell' 'kellett' 'keressünk' 'keresztül' 'ki' 'kívül' 'között'
	     'közül' 'legalább' 'legyen' 'lehet' 'lehetett' 'lenne' 'lenni' 'lesz' 'lett' 'maga' 'magát' 'majd' 'meg' 'mellett' 'mely'
	     'melyek' 'mert' 'mi' 'mikor' 'milyen' 'minden' 'mindenki' 'mindent' 'mindig' 'mint' 'mintha' 'mit' 'mivel' 'miért' 'most'
	     'már' 'más' 'másik' 'még' 'míg' 'nagy' 'nagyobb' 'nagyon' 'ne' 'nekem' 'neki' 'nem' 'nincs' 'néha' 'néhány' 'nélkül'
	     'olyan' 'ott' 'pedig' 'persze' 'rá' 's' 'saját' 'sem' 'semmi' 'sok' 'sokat' 'sokkal' 'szemben' 'szerint' 'szinte' 'számára'
	     'talán' 'tehát' 'teljes' 'tovább' 'továbbá' 'több' 'ugyanis' 'utolsó' 'után' 'utána' 'vagy' 'vagyis' 'vagyok' 'valaki'
	     'valami' 'valamint' 'való' 'van' 'vannak' 'vele' 'vissza' 'viszont' 'volna' 'volt' 'voltak' 'voltam' 'voltunk' 'által'
	     'általában' 'át' 'én' 'éppen' 'és' 'így' 'össze' 'úgy' 'új' 'újabb' 'újra' 'ő' 'ők' 'őket' )
]

{ #category : 'accessing' }
SnowballHungarianStemmer class >> tableCount [

	^ 12
]

{ #category : 'routines' }
SnowballHungarianStemmer >> case [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self caseAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self replaceSlice: ''.
					  self vEnding ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> caseAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'ban' 1 ) #( 'ben' 1 ) #( 'ba' 1 ) #( 'be' 1 ) #( 'ra' 1 ) #( 're' 1 ) #( 'nak' 1 ) #( 'nek' 1 ) #( 'val' 1 )
			     #( 'vel' 1 ) #( 'tól' 1 ) #( 'től' 1 ) #( 'ról' 1 ) #( 'ről' 1 ) #( 'ból' 1 ) #( 'ből' 1 ) #( 'hoz' 1 ) #( 'hez' 1 )
			     #( 'höz' 1 ) #( 'nál' 1 ) #( 'nél' 1 ) #( 'ig' 1 ) #( 'at' 1 ) #( 'et' 1 ) #( 'ot' 1 ) #( 'öt' 1 ) #( 'ért' 1 )
			     #( 'képp' 1 ) #( 'képpen' 1 ) #( 'kor' 1 ) #( 'ul' 1 ) #( 'ül' 1 ) #( 'vá' 1 ) #( 'vé' 1 ) #( 'onként' 1 ) #( 'enként'
			        1 ) #( 'anként' 1 ) #( 'ként' 1 ) #( 'en' 1 ) #( 'on' 1 ) #( 'an' 1 ) #( 'ön' 1 ) #( 'n' 1 ) #( 't' 1 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> caseOther [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self caseOtherAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'e' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> caseOtherAmong1 [

	^ self among: 7 endings: #( #( 'astul' 1 ) #( 'estül' 1 ) #( 'stul' 1 ) #( 'stül' 1 ) #( 'ástul' 2 ) #( 'éstül' 3 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> caseSpecial [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self caseSpecialAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> caseSpecialAmong1 [

	^ self among: 6 endings: #( #( 'én' 1 ) #( 'án' 2 ) #( 'ánként' 2 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> double [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	among1 := self findBack: self doubleAmong1.
	^ among1 > 0 and: [
			  cursor := limit - cursor1.
			  true ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> doubleAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'bb' 1 ) #( 'cc' 1 ) #( 'ccs' 1 ) #( 'dd' 1 ) #( 'ff' 1 ) #( 'gg' 1 ) #( 'ggy' 1 ) #( 'jj' 1 ) #( 'kk' 1 ) #( 'll' 1 )
			     #( 'lly' 1 ) #( 'mm' 1 ) #( 'nn' 1 ) #( 'nny' 1 ) #( 'pp' 1 ) #( 'rr' 1 ) #( 'ss' 1 ) #( 'ssz' 1 ) #( 'tt' 1 ) #( 'tty'
			        1 ) #( 'vv' 1 ) #( 'zz' 1 ) #( 'zzs' 1 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> factive [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self factiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self double and: [
							  self replaceSlice: ''.
							  self undouble ] ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> factiveAmong1 [

	^ self among: 8 endings: #( #( 'á' 1 ) #( 'é' 1 ) )
]

{ #category : 'initialization' }
SnowballHungarianStemmer >> initialize [

	super initialize.
	p1 := 0
]

{ #category : 'routines' }
SnowballHungarianStemmer >> instrum [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self instrumAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self double and: [
							  self replaceSlice: ''.
							  self undouble ] ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> instrumAmong1 [

	^ self among: 4 endings: #( #( 'al' 1 ) #( 'el' 1 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> markRegions [

	| cursor1 cursor2 |
	p1 := limit.
	cursor2 := cursor.
	^ ((self readIn: self v) and: [
			   cursor1 := cursor.
			   (self goPastNotIn: self v) and: [
					   p1 := cursor.
					   true ].
			   cursor := cursor1.
			   true ]) or: [
			  cursor := cursor2.
			  (self goPastIn: self v) and: [
					  p1 := cursor.
					  true ] ]
]

{ #category : 'routines' }
SnowballHungarianStemmer >> owned [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self ownedAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'a' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> ownedAmong1 [

	^ self
		  among: 10
		  endings:
			  #( #( 'oké' 1 ) #( 'öké' 1 ) #( 'aké' 1 ) #( 'eké' 1 ) #( 'éké' 2 ) #( 'áké' 3 ) #( 'ké' 1 ) #( 'ééi' 2 ) #( 'áéi' 3 )
			     #( 'éi' 1 ) #( 'éé' 2 ) #( 'é' 1 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> plurOwner [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self plurOwnerAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'e' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> plurOwnerAmong1 [

	^ self
		  among: 12
		  endings:
			  #( #( 'jaim' 1 ) #( 'jeim' 1 ) #( 'áim' 2 ) #( 'éim' 3 ) #( 'aim' 1 ) #( 'eim' 1 ) #( 'im' 1 ) #( 'jaid' 1 ) #( 'jeid' 1 )
			     #( 'áid' 2 ) #( 'éid' 3 ) #( 'aid' 1 ) #( 'eid' 1 ) #( 'id' 1 ) #( 'jai' 1 ) #( 'jei' 1 ) #( 'ái' 2 ) #( 'éi' 3 )
			     #( 'ai' 1 ) #( 'ei' 1 ) #( 'i' 1 ) #( 'jaink' 1 ) #( 'jeink' 1 ) #( 'eink' 1 ) #( 'aink' 1 ) #( 'áink' 2 ) #( 'éink'
			        3 ) #( 'ink' 1 ) #( 'jaitok' 1 ) #( 'jeitek' 1 ) #( 'aitok' 1 ) #( 'eitek' 1 ) #( 'áitok' 2 ) #( 'éitek' 3 )
			     #( 'itek' 1 ) #( 'jeik' 1 ) #( 'jaik' 1 ) #( 'aik' 1 ) #( 'eik' 1 ) #( 'áik' 2 ) #( 'éik' 3 ) #( 'ik' 1 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> plural [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self pluralAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 3 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> pluralAmong1 [

	^ self among: 9 endings: #( #( 'ák' 1 ) #( 'ék' 2 ) #( 'ök' 3 ) #( 'ak' 3 ) #( 'ok' 3 ) #( 'ek' 3 ) #( 'k' 3 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballHungarianStemmer >> singOwner [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self singOwnerAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'e' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> singOwnerAmong1 [

	^ self
		  among: 11
		  endings:
			  #( #( 'ünk' 1 ) #( 'unk' 1 ) #( 'ánk' 2 ) #( 'énk' 3 ) #( 'nk' 1 ) #( 'ájuk' 2 ) #( 'éjük' 3 ) #( 'juk' 1 ) #( 'jük' 1 )
			     #( 'uk' 1 ) #( 'ük' 1 ) #( 'em' 1 ) #( 'om' 1 ) #( 'am' 1 ) #( 'ám' 2 ) #( 'ém' 3 ) #( 'm' 1 ) #( 'od' 1 ) #( 'ed' 1 )
			     #( 'ad' 1 ) #( 'öd' 1 ) #( 'ád' 2 ) #( 'éd' 3 ) #( 'd' 1 ) #( 'ja' 1 ) #( 'je' 1 ) #( 'a' 1 ) #( 'e' 1 ) #( 'o' 1 )
			     #( 'á' 2 ) #( 'é' 3 ) )
]

{ #category : 'routines' }
SnowballHungarianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	cursor2 := limit - cursor.
	self instrum.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	self case.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self caseSpecial.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self caseOther.
	cursor := limit - cursor5.
	cursor6 := limit - cursor.
	self factive.
	cursor := limit - cursor6.
	cursor7 := limit - cursor.
	self owned.
	cursor := limit - cursor7.
	cursor8 := limit - cursor.
	self singOwner.
	cursor := limit - cursor8.
	cursor9 := limit - cursor.
	self plurOwner.
	cursor := limit - cursor9.
	cursor10 := limit - cursor.
	self plural.
	cursor := limit - cursor10.
	cursor := limitBackward.
	^ true
]

{ #category : 'routines' }
SnowballHungarianStemmer >> undouble [

	^ self back and: [
			  sliceEnd := cursor.
			  (self hopBack: 1) and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> v [

	^ self grouping: 1 characters: 'aeiouáéíóöőúüű'
]

{ #category : 'routines' }
SnowballHungarianStemmer >> vEnding [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self vEndingAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'e' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballHungarianStemmer >> vEndingAmong1 [

	^ self among: 2 endings: #( #( 'á' 1 ) #( 'é' 2 ) )
]
