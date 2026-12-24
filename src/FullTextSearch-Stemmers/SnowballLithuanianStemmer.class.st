"
I am the algorithm `lithuanian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'lithuanian') stem: 'kvadratui'. ""'kvadrat'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/lithuanian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballLithuanianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballLithuanianStemmer class >> languageCodes [

	^ #( 'lithuanian' 'lt' 'lit' )
]

{ #category : 'accessing' }
SnowballLithuanianStemmer class >> tableCount [

	^ 6
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> fixChdz [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self fixChdzAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 't' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'd' ].
			  true ]
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> fixChdzAmong1 [

	^ self among: 5 endings: #( #( 'č' 1 ) #( 'dž' 2 ) )
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> fixConflicts [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self fixConflictsAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'aitė' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'uotė' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'ėjimas' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'esys' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'asys' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'avimas' ].
			  among1 = 7 ifTrue: [ self replaceSlice: 'ojimas' ].
			  among1 = 8 ifTrue: [ self replaceSlice: 'okatė' ].
			  true ]
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> fixConflictsAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'aite' 1 ) #( 'aitės' 1 ) #( 'uotės' 2 ) #( 'uote' 2 ) #( 'ėjime' 3 ) #( 'esiu' 4 ) #( 'asius' 5 ) #( 'avime' 6 )
			     #( 'ojime' 7 ) #( 'okatės' 8 ) #( 'okate' 8 ) )
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> fixGd [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self fixGdAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: 'g'.
			  true ]
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> fixGdAmong1 [

	^ self among: 6 endings: #( #( 'gd' 1 ) )
]

{ #category : 'initialization' }
SnowballLithuanianStemmer >> initialize [

	super initialize.
	p1 := 0
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	p1 := limit.
	cursor1 := cursor.
	cursor2 := cursor.
	(((self read: 'a') and: [ current size > 6 ]) or: [
			 cursor := cursor2.
			 true ]) and: [
			(self goPastIn: self v) and: [
					(self goPastNotIn: self v) and: [
							p1 := cursor.
							true ] ] ].
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	self fixConflicts.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self step1.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	self fixChdz.
	cursor := limit - cursor5.
	cursor6 := limit - cursor.
	self step2.
	cursor := limit - cursor6.
	cursor7 := limit - cursor.
	self fixChdz.
	cursor := limit - cursor7.
	cursor8 := limit - cursor.
	self fixGd.
	cursor := limit - cursor8.
	sliceEnd := cursor.
	^ ((self readBack: '''') and: [
			   sliceStart := cursor.
			   self replaceSlice: ''.
			   true ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> step1 [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self step1Among1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> step1Among1 [

	^ self
		  among: 2
		  endings:
			  #( #( 'as' 1 ) #( 'ias' 1 ) #( 'is' 1 ) #( 'ys' 1 ) #( 'o' 1 ) #( 'io' 1 ) #( 'ui' 1 ) #( 'iui' 1 ) #( 'ą' 1 ) #( 'ią' 1 )
			     #( 'į' 1 ) #( 'u' 1 ) #( 'iu' 1 ) #( 'e' 1 ) #( 'yje' 1 ) #( 'y' 1 ) #( 'au' 1 ) #( 'i' 1 ) #( 'an' 1 ) #( 'ai' 1 )
			     #( 'iai' 1 ) #( 'ų' 1 ) #( 'ių' 1 ) #( 'ams' 1 ) #( 'am' 1 ) #( 'iams' 1 ) #( 'iam' 1 ) #( 'us' 1 ) #( 'ius' 1 )
			     #( 'ais' 1 ) #( 'iais' 1 ) #( 'uose' 1 ) #( 'iuose' 1 ) #( 'uos' 1 ) #( 'iuos' 1 ) #( 'uosna' 1 ) #( 'iuosna' 1 )
			     #( 'ysna' 1 ) #( 'asis' 1 ) #( 'aisi' 1 ) #( 'osi' 1 ) #( 'ųsi' 1 ) #( 'uisi' 1 ) #( 'ąsi' 1 ) #( 'usi' 1 ) #( 'esi' 1 )
			     #( 'uo' 1 ) #( 'a' 1 ) #( 'ia' 1 ) #( 'os' 1 ) #( 'ios' 1 ) #( 'oj' 1 ) #( 'oje' 1 ) #( 'ioje' 1 ) #( 'osna' 1 )
			     #( 'iosna' 1 ) #( 'om' 1 ) #( 'oms' 1 ) #( 'ioms' 1 ) #( 'omis' 1 ) #( 'iomis' 1 ) #( 'ose' 1 ) #( 'iose' 1 )
			     #( 'on' 1 ) #( 'ion' 1 ) #( 'ė' 1 ) #( 'ės' 1 ) #( 'ei' 1 ) #( 'ę' 1 ) #( 'ėj' 1 ) #( 'ėje' 1 ) #( 'ėms' 1 ) #( 'es' 1 )
			     #( 'ėmis' 1 ) #( 'ėse' 1 ) #( 'ėsna' 1 ) #( 'ėn' 1 ) #( 'aus' 1 ) #( 'iaus' 1 ) #( 'umi' 1 ) #( 'iumi' 1 ) #( 'uje' 1 )
			     #( 'iuje' 1 ) #( 'iau' 1 ) #( 'ūs' 1 ) #( 'ums' 1 ) #( 'umis' 1 ) #( 'un' 1 ) #( 'iun' 1 ) #( 'ies' 1 ) #( 'ens' 1 )
			     #( 'enio' 1 ) #( 'eniui' 1 ) #( 'enį' 1 ) #( 'imi' 1 ) #( 'eniu' 1 ) #( 'enyje' 1 ) #( 'ie' 1 ) #( 'enie' 1 )
			     #( 'enys' 1 ) #( 'ims' 1 ) #( 'enims' 1 ) #( 'enis' 1 ) #( 'imis' 1 ) #( 'enimis' 1 ) #( 'yse' 1 ) #( 'enyse' 1 )
			     #( 'iem' 1 ) #( 'iems' 1 ) #( 'ame' 1 ) #( 'iame' 1 ) #( 'uosi' 1 ) #( 'iuosi' 1 ) #( 'iesi' 1 ) #( 'asi' 1 ) #( 'iasi'
			        1 ) #( 'amės' 1 ) #( 'iamės' 1 ) #( 'at' 1 ) #( 'ate' 1 ) #( 'iat' 1 ) #( 'iate' 1 ) #( 'atės' 1 ) #( 'iatės' 1 )
			     #( 'isi' 1 ) #( 'im' 1 ) #( 'imės' 1 ) #( 'it' 1 ) #( 'ite' 1 ) #( 'ome' 1 ) #( 'ot' 1 ) #( 'ote' 1 ) #( 'ėjo' 1 )
			     #( 'ėjosi' 1 ) #( 'otės' 1 ) #( 'eisi' 1 ) #( 'ėsi' 1 ) #( 'ėm' 1 ) #( 'ėme' 1 ) #( 'ėmės' 1 ) #( 'ėt' 1 ) #( 'ėte' 1 )
			     #( 'ėtės' 1 ) #( 'ausi' 1 ) #( 'omės' 1 ) #( 'siu' 1 ) #( 'siuosi' 1 ) #( 'si' 1 ) #( 'siesi' 1 ) #( 's' 1 ) #( 'ysis'
			        1 ) #( 'sim' 1 ) #( 'sime' 1 ) #( 'sit' 1 ) #( 'site' 1 ) #( 'čiau' 1 ) #( 'čiausi' 1 ) #( 'tum' 1 ) #( 'tumei' 1 )
			     #( 'tumeis' 1 ) #( 'tumeisi' 1 ) #( 'tųsi' 1 ) #( 'tumėm' 1 ) #( 'tumėme' 1 ) #( 'tumėmės' 1 ) #( 'tute' 1 ) #( 'tumėt'
			        1 ) #( 'tumėte' 1 ) #( 'tumėtės' 1 ) #( 'k' 1 ) #( 'ki' 1 ) #( 'kimės' 1 ) #( 'uoti' 1 ) #( 'iuoti' 1 ) #( 'auti'
			        1 ) #( 'iauti' 1 ) #( 'oti' 1 ) #( 'ioti' 1 ) #( 'ėti' 1 ) #( 'yti' 1 ) #( 'inti' 1 ) #( 'inėti' 1 ) #( 'enti' 1 )
			     #( 'telėti' 1 ) #( 'terėti' 1 ) #( 'ti' 1 ) #( 'ąs' 1 ) #( 'iąs' 1 ) #( 'įs' 1 ) #( 'tųs' 1 ) #( 'simės' 1 )
			     #( 'sitės' 1 ) #( 'kite' 1 ) )
]

{ #category : 'routines' }
SnowballLithuanianStemmer >> step2 [

	| cursor1 cursor2 limit1 found1 among1 |
	[
		cursor1 := limit - cursor.
		cursor2 := limit - cursor.
		(((self moveBackTo: p1) and: [
				  limit1 := limitBackward.
				  limitBackward := cursor.
				  cursor := limit - cursor2.
				  true ]) and: [
				 sliceEnd := cursor.
				 among1 := self findBack: self step2Among1.
				 found1 := among1 > 0 and: [
						           sliceStart := cursor.
						           true ].
				 limitBackward := limit1.
				 found1 ]) and: [
				self replaceSlice: ''.
				true ] ] whileTrue.
	cursor := limit - cursor1.
	^ true
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> step2Among1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'ing' 1 ) #( 'išk' 1 ) #( 'ėt' 1 ) #( 'ot' 1 ) #( 'uot' 1 ) #( 'iuot' 1 ) #( 'yt' 1 ) #( 'iuk' 1 ) #( 'iul' 1 )
			     #( 'ėl' 1 ) #( 'yl' 1 ) #( 'učiuk' 1 ) #( 'uliuk' 1 ) #( 'utėait' 1 ) #( 'ok' 1 ) #( 'iok' 1 ) #( 'sv' 1 ) #( 'šv' 1 )
			     #( 'zgan' 1 ) #( 'op' 1 ) #( 'iop' 1 ) #( 'ain' 1 ) #( 'ykšt' 1 ) #( 'ykšč' 1 ) #( 'esn' 1 ) #( 'aus' 1 ) #( 'iaus' 1 )
			     #( 'ias' 1 ) #( 'oj' 1 ) #( 'ioj' 1 ) #( 'aj' 1 ) #( 'iaj' 1 ) #( 'ąj' 1 ) #( 'iąj' 1 ) #( 'uoj' 1 ) #( 'iuoj' 1 )
			     #( 'iej' 1 ) #( 'ųj' 1 ) #( 'iųj' 1 ) #( 'ies' 1 ) #( 'uos' 1 ) #( 'iuos' 1 ) #( 'ais' 1 ) #( 'iais' 1 ) #( 'os' 1 )
			     #( 'ios' 1 ) #( 'ąs' 1 ) #( 'iąs' 1 ) #( 'dav' 1 ) #( 'ant' 1 ) #( 'iant' 1 ) #( 'int' 1 ) #( 'ėj' 1 ) #( 'ę' 1 )
			     #( 'ėję' 1 ) #( 'ęs' 1 ) #( 'siant' 1 ) #( 'dam' 1 ) #( 'auj' 1 ) #( 'jam' 1 ) #( 'iau' 1 ) #( 'am' 1 ) )
]

{ #category : 'tables' }
SnowballLithuanianStemmer >> v [

	^ self grouping: 1 characters: 'aeiyouąęįųėū'
]
