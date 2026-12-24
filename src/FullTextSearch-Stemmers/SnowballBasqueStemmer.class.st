"
I am the algorithm `basque` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'basque') stem: 'gailuetan'. ""'gailu'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/basque.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballBasqueStemmer',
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
SnowballBasqueStemmer class >> languageCodes [

	^ #( 'basque' 'eu' 'eus' 'baq' )
]

{ #category : 'accessing' }
SnowballBasqueStemmer class >> tableCount [

	^ 4
]

{ #category : 'routines' }
SnowballBasqueStemmer >> aditzak [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self aditzakAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self r2 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballBasqueStemmer >> aditzakAmong1 [

	^ self
		  among: 2
		  endings:
			  #( #( 'le' 1 ) #( 'la' 1 ) #( 'tzaile' 1 ) #( 'aldatu' 1 ) #( 'atu' 1 ) #( 'tzailea' 1 ) #( 'taile' 1 ) #( 'tailea' 1 )
			     #( 'pera' 1 ) #( 'gale' 1 ) #( 'galea' 1 ) #( 'gura' 1 ) #( 'kura' 1 ) #( 'kor' 1 ) #( 'korra' 1 ) #( 'or' 1 ) #( 'orra'
			        1 ) #( 'tun' 1 ) #( 'tuna' 1 ) #( 'gaitz' 1 ) #( 'gaitza' 1 ) #( 'kaitz' 1 ) #( 'kaitza' 1 ) #( 'ezin' 1 )
			     #( 'ezina' 1 ) #( 'tezin' 1 ) #( 'tezina' 1 ) #( 'errez' 1 ) #( 'erreza' 1 ) #( 'karri' 1 ) #( 'karria' 1 )
			     #( 'tzaga' 1 ) #( 'tzaka' 1 ) #( 'tzake' 1 ) #( 'tzeke' 1 ) #( 'ez' 1 ) #( 'eza' 1 ) #( 'tzez' 1 ) #( 'keta' 1 )
			     #( 'eta' 1 ) #( 'etan' 1 ) #( 'pen' 1 ) #( 'pena' 1 ) #( 'tze' 1 ) #( 'atze' 1 ) #( 'kuntza' 1 ) #( 'kunde' 1 )
			     #( 'kundea' 1 ) #( 'kune' 1 ) #( 'kunea' 1 ) #( 'kuna' 1 ) #( 'kera' 1 ) #( 'era' 1 ) #( 'kizun' 1 ) #( 'kizuna' 1 )
			     #( 'dura' 1 ) #( 'tura' 1 ) #( 'men' 1 ) #( 'mena' 1 ) #( 'go' 1 ) #( 'ago' 1 ) #( 'tio' 1 ) #( 'taldi' 1 ) #( 'taldia'
			        1 ) #( 'aldi' 1 ) #( 'aldia' 1 ) #( 'gune' 1 ) #( 'gunea' 1 ) #( 'bide' 1 ) #( 'bidea' 1 ) #( 'pide' 1 ) #( 'pidea'
			        1 ) #( 'gai' 1 ) #( 'gaia' 1 ) #( 'ki' 1 ) #( 'kin' 1 ) #( 'rekin' 1 ) #( 'kina' 1 ) #( 'kari' 1 ) #( 'karia' 1 )
			     #( 'ari' 1 ) #( 'tari' 1 ) #( 'etari' 1 ) #( 'gailu' 1 ) #( 'gailua' 1 ) #( 'kide' 1 ) #( 'kidea' 1 ) #( 'ide' 1 )
			     #( 'idea' 1 ) #( 'du' 1 ) #( 'ka' 1 ) #( 'kan' 1 ) #( 'an' 1 ) #( 'ean' 1 ) #( 'tu' 1 ) #( 'lari' 1 ) #( 'tatu' 1 )
			     #( 'rean' 1 ) #( 'tarazi' 1 ) #( 'arazi' 1 ) #( 'tzat' 1 ) #( 'bera' 1 ) #( 'dako' 1 ) #( 'garri' 2 ) #( 'garria' 2 )
			     #( 'tza' 2 ) #( 'atseden' 3 ) #( 'arabera' 3 ) #( 'baditu' 3 ) )
]

{ #category : 'routines' }
SnowballBasqueStemmer >> adjetiboak [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self adjetiboakAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: 'z' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballBasqueStemmer >> adjetiboakAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'era' 1 ) #( 'ero' 1 ) #( 'go' 1 ) #( 'tate' 1 ) #( 'tade' 1 ) #( 'date' 1 ) #( 'dade' 1 ) #( 'keria' 1 )
			     #( 'ki' 1 ) #( 'to' 1 ) #( 'ro' 1 ) #( 'la' 1 ) #( 'gi' 1 ) #( 'larik' 1 ) #( 'lanik' 1 ) #( 'ik' 1 ) #( 'ztik' 1 )
			     #( 'rik' 1 ) #( 'zlea' 2 ) )
]

{ #category : 'initialization' }
SnowballBasqueStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballBasqueStemmer >> izenak [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self izenakAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self rv and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  (among1 ~= 2 or: [
							   self r2 and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 = 3 ifTrue: [ self replaceSlice: 'jok' ].
							  (among1 ~= 4 or: [
									   self r1 and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 = 5 ifTrue: [ self replaceSlice: 'tra' ].
									  among1 = 6 ifTrue: [ self replaceSlice: 'minutu' ].
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballBasqueStemmer >> izenakAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'ari' 1 ) #( 'aria' 1 ) #( 'bizia' 1 ) #( 'kari' 1 ) #( 'karia' 1 ) #( 'lari' 1 ) #( 'laria' 1 ) #( 'tari' 1 )
			     #( 'taria' 1 ) #( 'zain' 1 ) #( 'zaina' 1 ) #( 'tzain' 1 ) #( 'tzaina' 1 ) #( 'zale' 1 ) #( 'zalea' 1 ) #( 'tzale' 1 )
			     #( 'tzalea' 1 ) #( 'aizun' 1 ) #( 'orde' 1 ) #( 'ordea' 1 ) #( 'burua' 1 ) #( 'ohi' 1 ) #( 'ohia' 1 ) #( 'kintza' 1 )
			     #( 'gintzo' 1 ) #( 'gintzu' 1 ) #( 'tzu' 1 ) #( 'tzua' 1 ) #( 'tzo' 1 ) #( 'tzoa' 1 ) #( 'kuntza' 1 ) #( 'talde' 1 )
			     #( 'taldea' 1 ) #( 'eria' 1 ) #( 'keria' 1 ) #( 'teria' 1 ) #( 'di' 1 ) #( 'za' 1 ) #( 'ada' 1 ) #( 'tara' 1 )
			     #( 'etara' 1 ) #( 'tra' 1 ) #( 'ta' 1 ) #( 'tegi' 1 ) #( 'tegia' 1 ) #( 'keta' 1 ) #( 'z' 1 ) #( 'zko' 1 ) #( 'zkoa'
			        1 ) #( 'ti' 1 ) #( 'tia' 1 ) #( 'tsu' 1 ) #( 'tsua' 1 ) #( 'zu' 1 ) #( 'zua' 1 ) #( 'bera' 1 ) #( 'pera' 1 )
			     #( 'zto' 1 ) #( 'ztoa' 1 ) #( 'asi' 1 ) #( 'asia' 1 ) #( 'gile' 1 ) #( 'gilea' 1 ) #( 'estu' 1 ) #( 'estua' 1 )
			     #( 'larri' 1 ) #( 'larria' 1 ) #( 'nahi' 1 ) #( 'nahia' 1 ) #( 'koi' 1 ) #( 'koia' 1 ) #( 'oi' 1 ) #( 'oia' 1 )
			     #( 'goi' 1 ) #( 'min' 1 ) #( 'mina' 1 ) #( 'dun' 1 ) #( 'duna' 1 ) #( 'duru' 1 ) #( 'durua' 1 ) #( 'duri' 1 )
			     #( 'duria' 1 ) #( 'os' 1 ) #( 'osa' 1 ) #( 'oso' 1 ) #( 'osoa' 1 ) #( 'ar' 1 ) #( 'ara' 1 ) #( 'tar' 1 ) #( 'dar' 1 )
			     #( 'dara' 1 ) #( 'tiar' 1 ) #( 'tiara' 1 ) #( 'liar' 1 ) #( 'liara' 1 ) #( 'gabe' 1 ) #( 'gabea' 1 ) #( 'kabe' 1 )
			     #( 'kabea' 1 ) #( 'ga' 1 ) #( 'ge' 1 ) #( 'kada' 1 ) #( 'tasun' 1 ) #( 'tasuna' 1 ) #( 'asun' 1 ) #( 'asuna' 1 )
			     #( 'go' 1 ) #( 'mendu' 1 ) #( 'mendua' 1 ) #( 'mentu' 1 ) #( 'mentua' 1 ) #( 'mendi' 1 ) #( 'mendia' 1 ) #( 'zio' 1 )
			     #( 'zioa' 1 ) #( 'zino' 1 ) #( 'zinoa' 1 ) #( 'zione' 1 ) #( 'zionea' 1 ) #( 'ezia' 1 ) #( 'degi' 1 ) #( 'degia' 1 )
			     #( 'egi' 1 ) #( 'egia' 1 ) #( 'toki' 1 ) #( 'tokia' 1 ) #( 'leku' 1 ) #( 'lekua' 1 ) #( 'gintza' 1 ) #( 'alde' 1 )
			     #( 'aldea' 1 ) #( 'kalde' 1 ) #( 'kaldea' 1 ) #( 'gune' 1 ) #( 'gunea' 1 ) #( 'une' 1 ) #( 'unea' 1 ) #( 'una' 1 )
			     #( 'pe' 1 ) #( 'pea' 1 ) #( 'gibel' 1 ) #( 'gibela' 1 ) #( 'ondo' 1 ) #( 'ondoa' 1 ) #( 'arte' 1 ) #( 'artea' 1 )
			     #( 'aurre' 1 ) #( 'aurrea' 1 ) #( 'etxe' 1 ) #( 'etxea' 1 ) #( 'ola' 1 ) #( 'ontzi' 1 ) #( 'ontzia' 1 ) #( 'gela' 1 )
			     #( 'denda' 1 ) #( 'taldi' 1 ) #( 'taldia' 1 ) #( 'aldi' 1 ) #( 'aldia' 1 ) #( 'te' 1 ) #( 'tea' 1 ) #( 'zaro' 1 )
			     #( 'zaroa' 1 ) #( 'taro' 1 ) #( 'taroa' 1 ) #( 'oro' 1 ) #( 'oroa' 1 ) #( 'aro' 1 ) #( 'aroa' 1 ) #( 'ero' 1 )
			     #( 'eroa' 1 ) #( 'eroz' 1 ) #( 'eroza' 1 ) #( 'ka' 1 ) #( 'kan' 1 ) #( 'kana' 1 ) #( 'tako' 1 ) #( 'etako' 1 )
			     #( 'takoa' 1 ) #( 'kote' 1 ) #( 'kotea' 1 ) #( 'tzar' 1 ) #( 'tzarra' 1 ) #( 'handi' 1 ) #( 'handia' 1 ) #( 'kondo'
			        1 ) #( 'kondoa' 1 ) #( 'skila' 1 ) #( 'no' 1 ) #( 'noa' 1 ) #( 'ño' 1 ) #( 'ñoa' 1 ) #( 'ska' 1 ) #( 'xka' 1 )
			     #( 'zka' 1 ) #( 'tila' 1 ) #( 'to' 1 ) #( 'toa' 1 ) #( 'tto' 1 ) #( 'ttoa' 1 ) #( 'txo' 1 ) #( 'txoa' 1 ) #( 'txu' 1 )
			     #( 'txua' 1 ) #( 'anda' 1 ) #( 'anga' 1 ) #( 'urren' 1 ) #( 'urrena' 1 ) #( 'gai' 1 ) #( 'gaia' 1 ) #( 'gei' 1 )
			     #( 'geia' 1 ) #( 'eme' 1 ) #( 'emea' 1 ) #( 'kume' 1 ) #( 'kumea' 1 ) #( 'sa' 1 ) #( 'ko' 1 ) #( 'eko' 1 ) #( 'koa' 1 )
			     #( 'ena' 1 ) #( 'enea' 1 ) #( 'ne' 1 ) #( 'nea' 1 ) #( 'kor' 1 ) #( 'korra' 1 ) #( 'ez' 1 ) #( 'eza' 1 ) #( 'eta' 1 )
			     #( 'etan' 1 ) #( 'ki' 1 ) #( 'kia' 1 ) #( 'kin' 1 ) #( 'kina' 1 ) #( 'tu' 1 ) #( 'tua' 1 ) #( 'du' 1 ) #( 'dua' 1 )
			     #( 'ek' 1 ) #( 'tarik' 1 ) #( 'tariko' 1 ) #( 'tan' 1 ) #( 'ordu' 1 ) #( 'ordua' 1 ) #( 'oste' 1 ) #( 'ostea' 1 )
			     #( 'tzara' 1 ) #( 'ra' 1 ) #( 'antza' 1 ) #( 'behar' 1 ) #( 'ro' 1 ) #( 'giro' 1 ) #( 'ak' 1 ) #( 'zp' 1 ) #( 'ket' 1 )
			     #( 'kail' 1 ) #( 'kaila' 1 ) #( 'ail' 1 ) #( 'kirri' 1 ) #( 'kirria' 1 ) #( 'ngo' 1 ) #( 'ngoa' 1 ) #( 'ñi' 1 )
			     #( 'sko' 1 ) #( 'sta' 1 ) #( 'koitz' 1 ) #( 'koitza' 1 ) #( 'na' 1 ) #( 'garren' 1 ) #( 'garrena' 1 ) #( 'kera' 1 )
			     #( 'gerren' 1 ) #( 'gerrena' 1 ) #( 'garna' 1 ) #( 'kide' 1 ) #( 'tz' 1 ) #( 'tuko' 1 ) #( 'ora' 2 ) #( 'garri' 2 )
			     #( 'garria' 2 ) #( 'or' 2 ) #( 'buru' 2 ) #( 'ren' 2 ) #( 'tza' 2 ) #( 'joka' 3 ) #( 'tzen' 4 ) #( 'ten' 4 ) #( 'en' 4 )
			     #( 'tatu' 4 ) #( 'trako' 5 ) #( 'minutuko' 6 ) #( 'zehar' 7 ) #( 'geldi' 7 ) #( 'igaro' 7 ) #( 'aurka' 7 ) )
]

{ #category : 'routines' }
SnowballBasqueStemmer >> markRegions [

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
SnowballBasqueStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballBasqueStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballBasqueStemmer >> rv [

	^ pV <= cursor
]

{ #category : 'routines' }
SnowballBasqueStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	[
		cursor2 := limit - cursor.
		self aditzak ] whileTrue.
	cursor := limit - cursor2.
	[
		cursor3 := limit - cursor.
		self izenak ] whileTrue.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self adjetiboak.
	cursor := limit - cursor4.
	cursor := limitBackward.
	^ true
]

{ #category : 'tables' }
SnowballBasqueStemmer >> v [

	^ self grouping: 1 characters: 'aeiou'
]
