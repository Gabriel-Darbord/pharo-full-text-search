"
I am the algorithm `serbian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'serbian') stem: 'obostranog'. ""'obostran'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/serbian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballSerbianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'noDiacritics',
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballSerbianStemmer class >> languageCodes [

	^ #( 'serbian' 'sr' 'srp' )
]

{ #category : 'accessing' }
SnowballSerbianStemmer class >> tableCount [

	^ 8
]

{ #category : 'tables' }
SnowballSerbianStemmer >> ca [

	^ self grouping: 3 characters: 'bvgdzjklmnprstfhcčćžšđ'
]

{ #category : 'routines' }
SnowballSerbianStemmer >> cyrToLat [

	| cursor1 cursor2 cursor3 found1 among1 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			sliceStart := cursor.
			among1 := self find: self cyrToLatAmong1.
			(found1 := among1 > 0 and: [
					           sliceEnd := cursor.
					           among1 = 1 ifTrue: [ self replaceSlice: 'a' ].
					           among1 = 2 ifTrue: [ self replaceSlice: 'b' ].
					           among1 = 3 ifTrue: [ self replaceSlice: 'v' ].
					           among1 = 4 ifTrue: [ self replaceSlice: 'g' ].
					           among1 = 5 ifTrue: [ self replaceSlice: 'd' ].
					           among1 = 6 ifTrue: [ self replaceSlice: 'đ' ].
					           among1 = 7 ifTrue: [ self replaceSlice: 'e' ].
					           among1 = 8 ifTrue: [ self replaceSlice: 'ž' ].
					           among1 = 9 ifTrue: [ self replaceSlice: 'z' ].
					           among1 = 10 ifTrue: [ self replaceSlice: 'i' ].
					           among1 = 11 ifTrue: [ self replaceSlice: 'j' ].
					           among1 = 12 ifTrue: [ self replaceSlice: 'k' ].
					           among1 = 13 ifTrue: [ self replaceSlice: 'l' ].
					           among1 = 14 ifTrue: [ self replaceSlice: 'lj' ].
					           among1 = 15 ifTrue: [ self replaceSlice: 'm' ].
					           among1 = 16 ifTrue: [ self replaceSlice: 'n' ].
					           among1 = 17 ifTrue: [ self replaceSlice: 'nj' ].
					           among1 = 18 ifTrue: [ self replaceSlice: 'o' ].
					           among1 = 19 ifTrue: [ self replaceSlice: 'p' ].
					           among1 = 20 ifTrue: [ self replaceSlice: 'r' ].
					           among1 = 21 ifTrue: [ self replaceSlice: 's' ].
					           among1 = 22 ifTrue: [ self replaceSlice: 't' ].
					           among1 = 23 ifTrue: [ self replaceSlice: 'ć' ].
					           among1 = 24 ifTrue: [ self replaceSlice: 'u' ].
					           among1 = 25 ifTrue: [ self replaceSlice: 'f' ].
					           among1 = 26 ifTrue: [ self replaceSlice: 'h' ].
					           among1 = 27 ifTrue: [ self replaceSlice: 'c' ].
					           among1 = 28 ifTrue: [ self replaceSlice: 'č' ].
					           among1 = 29 ifTrue: [ self replaceSlice: 'dž' ].
					           among1 = 30 ifTrue: [ self replaceSlice: 'š' ].
					           true ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor3.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballSerbianStemmer >> cyrToLatAmong1 [

	^ self
		  among: 5
		  strings:
			  #( #( 'а' 1 ) #( 'б' 2 ) #( 'в' 3 ) #( 'г' 4 ) #( 'д' 5 ) #( 'ђ' 6 ) #( 'е' 7 ) #( 'ж' 8 ) #( 'з' 9 ) #( 'и' 10 ) #( 'ј' 11 )
			     #( 'к' 12 ) #( 'л' 13 ) #( 'љ' 14 ) #( 'м' 15 ) #( 'н' 16 ) #( 'њ' 17 ) #( 'о' 18 ) #( 'п' 19 ) #( 'р' 20 ) #( 'с' 21 )
			     #( 'т' 22 ) #( 'ћ' 23 ) #( 'у' 24 ) #( 'ф' 25 ) #( 'х' 26 ) #( 'ц' 27 ) #( 'ч' 28 ) #( 'џ' 29 ) #( 'ш' 30 ) )
]

{ #category : 'initialization' }
SnowballSerbianStemmer >> initialize [

	super initialize.
	noDiacritics := false.
	p1 := 0
]

{ #category : 'routines' }
SnowballSerbianStemmer >> markRegions [

	| cursor1 cursor2 cursor3 cursor4 found1 cursor5 |
	noDiacritics := true.
	cursor1 := cursor.
	(self goPastIn: self sa) and: [
			noDiacritics := false.
			true ].
	cursor := cursor1.
	p1 := limit.
	cursor2 := cursor.
	(self goPastIn: self v) and: [
			p1 := cursor.
			p1 < 2 and: [
					(self goPastNotIn: self v) and: [
							p1 := cursor.
							true ] ] ].
	cursor := cursor2.
	cursor3 := cursor.
	[
		cursor4 := cursor.
		(found1 := self read: 'r') or: [
				cursor := cursor4.
				cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
	found1 and: [
			cursor5 := cursor.
			(cursor >= 2 or: [
					 cursor := cursor5.
					 self goPastNotIn: self rg ]) and: [
					p1 - cursor > 1 and: [
							p1 := cursor.
							true ] ] ].
	cursor := cursor3.
	^ true
]

{ #category : 'routines' }
SnowballSerbianStemmer >> prelude [

	| cursor1 cursor2 cursor3 found1 cursor4 cursor5 cursor6 found2 cursor7 cursor8 cursor9 found3 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			(found1 := (self readIn: self ca) and: [
					           sliceStart := cursor.
					           (self read: 'ije') and: [
							           sliceEnd := cursor.
							           (self readIn: self ca) and: [
									           self replaceSlice: 'e'.
									           true ] ] ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor3.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	cursor4 := cursor.
	[
		cursor5 := cursor.
		[
			cursor6 := cursor.
			(found2 := (self readIn: self ca) and: [
					           sliceStart := cursor.
					           (self read: 'je') and: [
							           sliceEnd := cursor.
							           (self readIn: self ca) and: [
									           self replaceSlice: 'e'.
									           true ] ] ]) or: [
					cursor := cursor6.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found2 and: [
				cursor := cursor6.
				true ] ] whileTrue.
	cursor := cursor5.
	cursor := cursor4.
	cursor7 := cursor.
	[
		cursor8 := cursor.
		[
			cursor9 := cursor.
			sliceStart := cursor.
			(found3 := (self read: 'dj') and: [
					           sliceEnd := cursor.
					           self replaceSlice: 'đ'.
					           true ]) or: [
					cursor := cursor9.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found3 and: [
				cursor := cursor9.
				true ] ] whileTrue.
	cursor := cursor8.
	cursor := cursor7.
	^ true
]

{ #category : 'routines' }
SnowballSerbianStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'tables' }
SnowballSerbianStemmer >> rg [

	^ self grouping: 4 characters: 'r'
]

{ #category : 'tables' }
SnowballSerbianStemmer >> sa [

	^ self grouping: 2 characters: 'čćžšđ'
]

{ #category : 'routines' }
SnowballSerbianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 |
	cursor1 := cursor.
	self cyrToLat.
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
	self step1.
	cursor := limit - cursor4.
	cursor5 := limit - cursor.
	cursor6 := limit - cursor.
	self step2 or: [
			cursor := limit - cursor6.
			self step3 ].
	cursor := limit - cursor5.
	cursor := limitBackward.
	^ true
]

{ #category : 'routines' }
SnowballSerbianStemmer >> step1 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'loga' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'peh' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'vojka' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'bojka' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'jak' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'čajni' ].
			  (among1 ~= 7 or: [
					   noDiacritics and: [
							   self replaceSlice: 'cajni'.
							   true ] ]) and: [
					  among1 = 8 ifTrue: [ self replaceSlice: 'erni' ].
					  among1 = 9 ifTrue: [ self replaceSlice: 'larni' ].
					  among1 = 10 ifTrue: [ self replaceSlice: 'esni' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'anjca' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'ajca' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'ljca' ].
					  among1 = 14 ifTrue: [ self replaceSlice: 'ejca' ].
					  among1 = 15 ifTrue: [ self replaceSlice: 'ojca' ].
					  among1 = 16 ifTrue: [ self replaceSlice: 'ajka' ].
					  among1 = 17 ifTrue: [ self replaceSlice: 'ojka' ].
					  among1 = 18 ifTrue: [ self replaceSlice: 'šca' ].
					  among1 = 19 ifTrue: [ self replaceSlice: 'ing' ].
					  among1 = 20 ifTrue: [ self replaceSlice: 'tvenik' ].
					  among1 = 21 ifTrue: [ self replaceSlice: 'tetika' ].
					  among1 = 22 ifTrue: [ self replaceSlice: 'nstva' ].
					  among1 = 23 ifTrue: [ self replaceSlice: 'nik' ].
					  among1 = 24 ifTrue: [ self replaceSlice: 'tik' ].
					  among1 = 25 ifTrue: [ self replaceSlice: 'zik' ].
					  among1 = 26 ifTrue: [ self replaceSlice: 'snik' ].
					  among1 = 27 ifTrue: [ self replaceSlice: 'kusi' ].
					  among1 = 28 ifTrue: [ self replaceSlice: 'kusni' ].
					  among1 = 29 ifTrue: [ self replaceSlice: 'kustva' ].
					  among1 = 30 ifTrue: [ self replaceSlice: 'dušni' ].
					  (among1 ~= 31 or: [
							   noDiacritics and: [
									   self replaceSlice: 'dusni'.
									   true ] ]) and: [
							  among1 = 32 ifTrue: [ self replaceSlice: 'antni' ].
							  among1 = 33 ifTrue: [ self replaceSlice: 'bilni' ].
							  among1 = 34 ifTrue: [ self replaceSlice: 'tilni' ].
							  among1 = 35 ifTrue: [ self replaceSlice: 'avilni' ].
							  among1 = 36 ifTrue: [ self replaceSlice: 'silni' ].
							  among1 = 37 ifTrue: [ self replaceSlice: 'gilni' ].
							  among1 = 38 ifTrue: [ self replaceSlice: 'rilni' ].
							  among1 = 39 ifTrue: [ self replaceSlice: 'nilni' ].
							  among1 = 40 ifTrue: [ self replaceSlice: 'alni' ].
							  among1 = 41 ifTrue: [ self replaceSlice: 'ozni' ].
							  among1 = 42 ifTrue: [ self replaceSlice: 'ravi' ].
							  among1 = 43 ifTrue: [ self replaceSlice: 'stavni' ].
							  among1 = 44 ifTrue: [ self replaceSlice: 'pravni' ].
							  among1 = 45 ifTrue: [ self replaceSlice: 'tivni' ].
							  among1 = 46 ifTrue: [ self replaceSlice: 'sivni' ].
							  among1 = 47 ifTrue: [ self replaceSlice: 'atni' ].
							  among1 = 48 ifTrue: [ self replaceSlice: 'enta' ].
							  among1 = 49 ifTrue: [ self replaceSlice: 'tetni' ].
							  among1 = 50 ifTrue: [ self replaceSlice: 'pletni' ].
							  among1 = 51 ifTrue: [ self replaceSlice: 'šavi' ].
							  (among1 ~= 52 or: [
									   noDiacritics and: [
											   self replaceSlice: 'savi'.
											   true ] ]) and: [
									  among1 = 53 ifTrue: [ self replaceSlice: 'anta' ].
									  among1 = 54 ifTrue: [ self replaceSlice: 'ačka' ].
									  (among1 ~= 55 or: [
											   noDiacritics and: [
													   self replaceSlice: 'acka'.
													   true ] ]) and: [
											  among1 = 56 ifTrue: [ self replaceSlice: 'uška' ].
											  (among1 ~= 57 or: [
													   noDiacritics and: [
															   self replaceSlice: 'uska'.
															   true ] ]) and: [
													  among1 = 58 ifTrue: [ self replaceSlice: 'atka' ].
													  among1 = 59 ifTrue: [ self replaceSlice: 'etka' ].
													  among1 = 60 ifTrue: [ self replaceSlice: 'itka' ].
													  among1 = 61 ifTrue: [ self replaceSlice: 'otka' ].
													  among1 = 62 ifTrue: [ self replaceSlice: 'utka' ].
													  among1 = 63 ifTrue: [ self replaceSlice: 'eskna' ].
													  among1 = 64 ifTrue: [ self replaceSlice: 'tični' ].
													  (among1 ~= 65 or: [
															   noDiacritics and: [
																	   self replaceSlice: 'ticni'.
																	   true ] ]) and: [
															  among1 = 66 ifTrue: [ self replaceSlice: 'ojska' ].
															  among1 = 67 ifTrue: [ self replaceSlice: 'esma' ].
															  among1 = 68 ifTrue: [ self replaceSlice: 'metra' ].
															  among1 = 69 ifTrue: [ self replaceSlice: 'centra' ].
															  among1 = 70 ifTrue: [ self replaceSlice: 'istra' ].
															  among1 = 71 ifTrue: [ self replaceSlice: 'osti' ].
															  (among1 ~= 72 or: [
																	   noDiacritics and: [
																			   self replaceSlice: 'osti'.
																			   true ] ]) and: [
																	  among1 = 73 ifTrue: [ self replaceSlice: 'dba' ].
																	  among1 = 74 ifTrue: [ self replaceSlice: 'čka' ].
																	  among1 = 75 ifTrue: [ self replaceSlice: 'mca' ].
																	  among1 = 76 ifTrue: [ self replaceSlice: 'nca' ].
																	  among1 = 77 ifTrue: [ self replaceSlice: 'voljni' ].
																	  among1 = 78 ifTrue: [ self replaceSlice: 'anki' ].
																	  among1 = 79 ifTrue: [ self replaceSlice: 'vca' ].
																	  among1 = 80 ifTrue: [ self replaceSlice: 'sca' ].
																	  among1 = 81 ifTrue: [ self replaceSlice: 'rca' ].
																	  among1 = 82 ifTrue: [ self replaceSlice: 'alca' ].
																	  among1 = 83 ifTrue: [ self replaceSlice: 'elca' ].
																	  among1 = 84 ifTrue: [ self replaceSlice: 'olca' ].
																	  among1 = 85 ifTrue: [ self replaceSlice: 'njca' ].
																	  among1 = 86 ifTrue: [ self replaceSlice: 'ekta' ].
																	  among1 = 87 ifTrue: [ self replaceSlice: 'izma' ].
																	  among1 = 88 ifTrue: [ self replaceSlice: 'jebi' ].
																	  among1 = 89 ifTrue: [ self replaceSlice: 'baci' ].
																	  among1 = 90 ifTrue: [ self replaceSlice: 'ašni' ].
																	  among1 ~= 91 or: [
																			  noDiacritics and: [
																					  self replaceSlice: 'asni'.
																					  true ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballSerbianStemmer >> step1Among1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'lozi' 1 ) #( 'lozima' 1 ) #( 'pesi' 2 ) #( 'pesima' 2 ) #( 'vojci' 3 ) #( 'bojci' 4 ) #( 'jaci' 5 ) #( 'jacima'
			        5 ) #( 'čajan' 6 ) #( 'cajan' 7 ) #( 'eran' 8 ) #( 'laran' 9 ) #( 'esan' 10 ) #( 'anjac' 11 ) #( 'ajac' 12 )
			     #( 'ajaca' 12 ) #( 'ljaca' 13 ) #( 'ljac' 13 ) #( 'ejac' 14 ) #( 'ejaca' 14 ) #( 'ojac' 15 ) #( 'ojaca' 15 )
			     #( 'ajaka' 16 ) #( 'ojaka' 17 ) #( 'šaca' 18 ) #( 'šac' 18 ) #( 'inzima' 19 ) #( 'inzi' 19 ) #( 'tvenici' 20 )
			     #( 'tetici' 21 ) #( 'teticima' 21 ) #( 'nstava' 22 ) #( 'nicima' 23 ) #( 'ticima' 24 ) #( 'zicima' 25 ) #( 'snici' 26 )
			     #( 'kuse' 27 ) #( 'kusan' 28 ) #( 'kustava' 29 ) #( 'dušan' 30 ) #( 'dusan' 31 ) #( 'antan' 32 ) #( 'bilan' 33 )
			     #( 'tilan' 34 ) #( 'avilan' 35 ) #( 'silan' 36 ) #( 'gilan' 37 ) #( 'rilan' 38 ) #( 'nilan' 39 ) #( 'alan' 40 )
			     #( 'ozan' 41 ) #( 'rave' 42 ) #( 'stavan' 43 ) #( 'pravan' 44 ) #( 'tivan' 45 ) #( 'sivan' 46 ) #( 'atan' 47 )
			     #( 'enat' 48 ) #( 'tetan' 49 ) #( 'pletan' 50 ) #( 'šave' 51 ) #( 'save' 52 ) #( 'anata' 53 ) #( 'ačak' 54 )
			     #( 'ačaka' 54 ) #( 'acak' 55 ) #( 'acaka' 55 ) #( 'ušak' 56 ) #( 'usak' 57 ) #( 'atak' 58 ) #( 'ataka' 58 )
			     #( 'atci' 58 ) #( 'atcima' 58 ) #( 'etak' 59 ) #( 'etaka' 59 ) #( 'itak' 60 ) #( 'itaka' 60 ) #( 'itci' 60 )
			     #( 'otak' 61 ) #( 'otaka' 61 ) #( 'utak' 62 ) #( 'utaka' 62 ) #( 'utci' 62 ) #( 'utcima' 62 ) #( 'eskan' 63 )
			     #( 'tičan' 64 ) #( 'tican' 65 ) #( 'ojsci' 66 ) #( 'esama' 67 ) #( 'metar' 68 ) #( 'metara' 68 ) #( 'centar' 69 )
			     #( 'centara' 69 ) #( 'istar' 70 ) #( 'istara' 70 ) #( 'ošću' 71 ) #( 'oscu' 72 ) #( 'daba' 73 ) #( 'čcima' 74 )
			     #( 'čci' 74 ) #( 'mac' 75 ) #( 'maca' 75 ) #( 'naca' 76 ) #( 'nac' 76 ) #( 'voljan' 77 ) #( 'anaka' 78 ) #( 'vac' 79 )
			     #( 'vaca' 79 ) #( 'saca' 80 ) #( 'sac' 80 ) #( 'raca' 81 ) #( 'rac' 81 ) #( 'aoca' 82 ) #( 'alaca' 82 ) #( 'alac' 82 )
			     #( 'elaca' 83 ) #( 'elac' 83 ) #( 'olaca' 84 ) #( 'olac' 84 ) #( 'olce' 84 ) #( 'njac' 85 ) #( 'njaca' 85 )
			     #( 'ekata' 86 ) #( 'ekat' 86 ) #( 'izam' 87 ) #( 'izama' 87 ) #( 'jebe' 88 ) #( 'baci' 89 ) #( 'ašan' 90 ) #( 'asan'
			        91 ) )
]

{ #category : 'routines' }
SnowballSerbianStemmer >> step2 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'sk' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'šk' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'stv' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'štv' ].
					  among1 = 5 ifTrue: [ self replaceSlice: 'tanij' ].
					  among1 = 6 ifTrue: [ self replaceSlice: 'manij' ].
					  among1 = 7 ifTrue: [ self replaceSlice: 'panij' ].
					  among1 = 8 ifTrue: [ self replaceSlice: 'ranij' ].
					  among1 = 9 ifTrue: [ self replaceSlice: 'ganij' ].
					  among1 = 10 ifTrue: [ self replaceSlice: 'an' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'in' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'on' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'n' ].
					  among1 = 14 ifTrue: [ self replaceSlice: 'ać' ].
					  among1 = 15 ifTrue: [ self replaceSlice: 'eć' ].
					  among1 = 16 ifTrue: [ self replaceSlice: 'uć' ].
					  among1 = 17 ifTrue: [ self replaceSlice: 'ugov' ].
					  among1 = 18 ifTrue: [ self replaceSlice: 'ug' ].
					  among1 = 19 ifTrue: [ self replaceSlice: 'log' ].
					  among1 = 20 ifTrue: [ self replaceSlice: 'g' ].
					  among1 = 21 ifTrue: [ self replaceSlice: 'rari' ].
					  among1 = 22 ifTrue: [ self replaceSlice: 'oti' ].
					  among1 = 23 ifTrue: [ self replaceSlice: 'si' ].
					  among1 = 24 ifTrue: [ self replaceSlice: 'li' ].
					  among1 = 25 ifTrue: [ self replaceSlice: 'uj' ].
					  among1 = 26 ifTrue: [ self replaceSlice: 'caj' ].
					  among1 = 27 ifTrue: [ self replaceSlice: 'čaj' ].
					  among1 = 28 ifTrue: [ self replaceSlice: 'ćaj' ].
					  among1 = 29 ifTrue: [ self replaceSlice: 'đaj' ].
					  among1 = 30 ifTrue: [ self replaceSlice: 'laj' ].
					  among1 = 31 ifTrue: [ self replaceSlice: 'raj' ].
					  among1 = 32 ifTrue: [ self replaceSlice: 'bij' ].
					  among1 = 33 ifTrue: [ self replaceSlice: 'cij' ].
					  among1 = 34 ifTrue: [ self replaceSlice: 'dij' ].
					  among1 = 35 ifTrue: [ self replaceSlice: 'lij' ].
					  among1 = 36 ifTrue: [ self replaceSlice: 'nij' ].
					  among1 = 37 ifTrue: [ self replaceSlice: 'mij' ].
					  among1 = 38 ifTrue: [ self replaceSlice: 'žij' ].
					  among1 = 39 ifTrue: [ self replaceSlice: 'gij' ].
					  among1 = 40 ifTrue: [ self replaceSlice: 'fij' ].
					  among1 = 41 ifTrue: [ self replaceSlice: 'pij' ].
					  among1 = 42 ifTrue: [ self replaceSlice: 'rij' ].
					  among1 = 43 ifTrue: [ self replaceSlice: 'sij' ].
					  among1 = 44 ifTrue: [ self replaceSlice: 'tij' ].
					  among1 = 45 ifTrue: [ self replaceSlice: 'zij' ].
					  among1 = 46 ifTrue: [ self replaceSlice: 'nal' ].
					  among1 = 47 ifTrue: [ self replaceSlice: 'ijal' ].
					  among1 = 48 ifTrue: [ self replaceSlice: 'ozil' ].
					  among1 = 49 ifTrue: [ self replaceSlice: 'olov' ].
					  among1 = 50 ifTrue: [ self replaceSlice: 'ol' ].
					  among1 = 51 ifTrue: [ self replaceSlice: 'lem' ].
					  among1 = 52 ifTrue: [ self replaceSlice: 'ram' ].
					  among1 = 53 ifTrue: [ self replaceSlice: 'ar' ].
					  among1 = 54 ifTrue: [ self replaceSlice: 'dr' ].
					  among1 = 55 ifTrue: [ self replaceSlice: 'er' ].
					  among1 = 56 ifTrue: [ self replaceSlice: 'or' ].
					  among1 = 57 ifTrue: [ self replaceSlice: 'es' ].
					  among1 = 58 ifTrue: [ self replaceSlice: 'is' ].
					  among1 = 59 ifTrue: [ self replaceSlice: 'taš' ].
					  among1 = 60 ifTrue: [ self replaceSlice: 'naš' ].
					  among1 = 61 ifTrue: [ self replaceSlice: 'jaš' ].
					  among1 = 62 ifTrue: [ self replaceSlice: 'kaš' ].
					  among1 = 63 ifTrue: [ self replaceSlice: 'baš' ].
					  among1 = 64 ifTrue: [ self replaceSlice: 'gaš' ].
					  among1 = 65 ifTrue: [ self replaceSlice: 'vaš' ].
					  among1 = 66 ifTrue: [ self replaceSlice: 'eš' ].
					  among1 = 67 ifTrue: [ self replaceSlice: 'iš' ].
					  among1 = 68 ifTrue: [ self replaceSlice: 'ikat' ].
					  among1 = 69 ifTrue: [ self replaceSlice: 'lat' ].
					  among1 = 70 ifTrue: [ self replaceSlice: 'et' ].
					  among1 = 71 ifTrue: [ self replaceSlice: 'est' ].
					  among1 = 72 ifTrue: [ self replaceSlice: 'ist' ].
					  among1 = 73 ifTrue: [ self replaceSlice: 'kst' ].
					  among1 = 74 ifTrue: [ self replaceSlice: 'ost' ].
					  among1 = 75 ifTrue: [ self replaceSlice: 'išt' ].
					  among1 = 76 ifTrue: [ self replaceSlice: 'ova' ].
					  among1 = 77 ifTrue: [ self replaceSlice: 'av' ].
					  among1 = 78 ifTrue: [ self replaceSlice: 'ev' ].
					  among1 = 79 ifTrue: [ self replaceSlice: 'iv' ].
					  among1 = 80 ifTrue: [ self replaceSlice: 'ov' ].
					  among1 = 81 ifTrue: [ self replaceSlice: 'mov' ].
					  among1 = 82 ifTrue: [ self replaceSlice: 'lov' ].
					  among1 = 83 ifTrue: [ self replaceSlice: 'el' ].
					  among1 = 84 ifTrue: [ self replaceSlice: 'anj' ].
					  among1 = 85 ifTrue: [ self replaceSlice: 'enj' ].
					  among1 = 86 ifTrue: [ self replaceSlice: 'šnj' ].
					  among1 = 87 ifTrue: [ self replaceSlice: 'en' ].
					  among1 = 88 ifTrue: [ self replaceSlice: 'šn' ].
					  among1 = 89 ifTrue: [ self replaceSlice: 'čin' ].
					  among1 = 90 ifTrue: [ self replaceSlice: 'roši' ].
					  among1 = 91 ifTrue: [ self replaceSlice: 'oš' ].
					  among1 = 92 ifTrue: [ self replaceSlice: 'evit' ].
					  among1 = 93 ifTrue: [ self replaceSlice: 'ovit' ].
					  among1 = 94 ifTrue: [ self replaceSlice: 'ast' ].
					  among1 = 95 ifTrue: [ self replaceSlice: 'k' ].
					  among1 = 96 ifTrue: [ self replaceSlice: 'eva' ].
					  among1 = 97 ifTrue: [ self replaceSlice: 'ava' ].
					  among1 = 98 ifTrue: [ self replaceSlice: 'iva' ].
					  among1 = 99 ifTrue: [ self replaceSlice: 'uva' ].
					  among1 = 100 ifTrue: [ self replaceSlice: 'ir' ].
					  among1 = 101 ifTrue: [ self replaceSlice: 'ač' ].
					  among1 = 102 ifTrue: [ self replaceSlice: 'ača' ].
					  among1 = 103 ifTrue: [ self replaceSlice: 'ni' ].
					  among1 = 104 ifTrue: [ self replaceSlice: 'a' ].
					  among1 = 105 ifTrue: [ self replaceSlice: 'ur' ].
					  among1 = 106 ifTrue: [ self replaceSlice: 'astaj' ].
					  among1 = 107 ifTrue: [ self replaceSlice: 'istaj' ].
					  among1 = 108 ifTrue: [ self replaceSlice: 'ostaj' ].
					  among1 = 109 ifTrue: [ self replaceSlice: 'aj' ].
					  among1 = 110 ifTrue: [ self replaceSlice: 'asta' ].
					  among1 = 111 ifTrue: [ self replaceSlice: 'ista' ].
					  among1 = 112 ifTrue: [ self replaceSlice: 'osta' ].
					  among1 = 113 ifTrue: [ self replaceSlice: 'ta' ].
					  among1 = 114 ifTrue: [ self replaceSlice: 'inj' ].
					  among1 = 115 ifTrue: [ self replaceSlice: 'as' ].
					  among1 = 116 ifTrue: [ self replaceSlice: 'i' ].
					  among1 = 117 ifTrue: [ self replaceSlice: 'luč' ].
					  among1 = 118 ifTrue: [ self replaceSlice: 'jeti' ].
					  among1 = 119 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 120 ifTrue: [ self replaceSlice: 'at' ].
					  (among1 ~= 121 or: [
							   noDiacritics and: [
									   self replaceSlice: 'luc'.
									   true ] ]) and: [
							  (among1 ~= 122 or: [
									   noDiacritics and: [
											   self replaceSlice: 'snj'.
											   true ] ]) and: [
									  (among1 ~= 123 or: [
											   noDiacritics and: [
													   self replaceSlice: 'os'.
													   true ] ]) and: [
											  (among1 ~= 124 or: [
													   noDiacritics and: [
															   self replaceSlice: 'ac'.
															   true ] ]) and: [
													  (among1 ~= 125 or: [
															   noDiacritics and: [
																	   self replaceSlice: 'ec'.
																	   true ] ]) and: [
															  (among1 ~= 126 or: [
																	   noDiacritics and: [
																			   self replaceSlice: 'uc'.
																			   true ] ]) and: [
																	  (among1 ~= 127 or: [
																			   noDiacritics and: [
																					   self replaceSlice: 'rosi'.
																					   true ] ]) and: [
																			  (among1 ~= 128 or: [
																					   noDiacritics and: [
																							   self replaceSlice: 'aca'.
																							   true ] ]) and: [
																					  (among1 ~= 129 or: [
																							   noDiacritics and: [
																									   self replaceSlice: 'jas'.
																									   true ] ]) and: [
																							  (among1 ~= 130 or: [
																									   noDiacritics and: [
																											   self replaceSlice: 'tas'.
																											   true ] ]) and: [
																									  (among1 ~= 131 or: [
																											   noDiacritics and: [
																													   self replaceSlice: 'gas'.
																													   true ] ]) and: [
																											  (among1 ~= 132 or: [
																													   noDiacritics and: [
																															   self replaceSlice: 'nas'.
																															   true ] ]) and: [
																													  (among1 ~= 133 or: [
																															   noDiacritics and: [
																																	   self replaceSlice: 'kas'.
																																	   true ] ]) and: [
																															  (among1 ~= 134 or: [
																																	   noDiacritics and: [
																																			   self replaceSlice: 'vas'.
																																			   true ] ]) and: [
																																	  (among1 ~= 135 or: [
																																			   noDiacritics and: [
																																					   self replaceSlice: 'bas'.
																																					   true ] ]) and: [
																																			  (among1 ~= 136 or: [
																																					   noDiacritics and: [
																																							   self replaceSlice: 'as'.
																																							   true ] ]) and: [
																																					  (among1 ~= 137 or: [
																																							   noDiacritics and: [
																																									   self replaceSlice: 'cin'.
																																									   true ] ]) and: [
																																							  (among1 ~= 138 or: [
																																									   noDiacritics and: [
																																											   self replaceSlice: 'astaj'.
																																											   true ] ]) and: [
																																									  (among1 ~= 139 or: [
																																											   noDiacritics and: [
																																													   self replaceSlice: 'istaj'.
																																													   true ] ]) and: [
																																											  (among1 ~= 140 or: [
																																													   noDiacritics and: [
																																															   self replaceSlice: 'ostaj'.
																																															   true ] ]) and: [
																																													  (among1 ~= 141 or: [
																																															   noDiacritics and: [
																																																	   self replaceSlice: 'asta'.
																																																	   true ] ]) and: [
																																															  (among1 ~= 142 or: [
																																																	   noDiacritics and: [
																																																			   self replaceSlice: 'ista'.
																																																			   true ] ]) and: [
																																																	  (among1 ~= 143 or: [
																																																			   noDiacritics and: [
																																																					   self replaceSlice: 'osta'.
																																																					   true ] ]) and: [
																																																			  (among1 ~= 144 or: [
																																																					   noDiacritics and: [
																																																							   self replaceSlice: 'ava'.
																																																							   true ] ]) and: [
																																																					  (among1 ~= 145 or: [
																																																							   noDiacritics and: [
																																																									   self replaceSlice: 'eva'.
																																																									   true ] ]) and: [
																																																							  (among1 ~= 146 or: [
																																																									   noDiacritics and: [
																																																											   self replaceSlice: 'iva'.
																																																											   true ] ]) and: [
																																																									  (among1 ~= 147 or: [
																																																											   noDiacritics and: [
																																																													   self replaceSlice: 'uva'.
																																																													   true ] ]) and: [
																																																											  (among1 ~= 148 or: [
																																																													   noDiacritics and: [
																																																															   self replaceSlice: 'ova'.
																																																															   true ] ]) and: [
																																																													  (among1 ~= 149 or: [
																																																															   noDiacritics and: [
																																																																	   self replaceSlice: 'jeti'.
																																																																	   true ] ]) and: [
																																																															  (among1 ~= 150 or: [
																																																																	   noDiacritics and: [
																																																																			   self replaceSlice: 'inj'.
																																																																			   true ] ]) and: [
																																																																	  (among1 ~= 151 or: [
																																																																			   noDiacritics and: [
																																																																					   self replaceSlice: 'ist'.
																																																																					   true ] ]) and: [
																																																																			  (among1 ~= 152 or: [
																																																																					   noDiacritics and: [
																																																																							   self replaceSlice: 'es'.
																																																																							   true ] ]) and: [
																																																																					  (among1 ~= 153 or: [
																																																																							   noDiacritics and: [
																																																																									   self replaceSlice: 'et'.
																																																																									   true ] ]) and: [
																																																																							  (among1 ~= 154 or: [
																																																																									   noDiacritics and: [
																																																																											   self replaceSlice: 'is'.
																																																																											   true ] ]) and: [
																																																																									  (among1 ~= 155 or: [
																																																																											   noDiacritics and: [
																																																																													   self replaceSlice: 'ir'.
																																																																													   true ] ]) and: [
																																																																											  (among1 ~= 156 or: [
																																																																													   noDiacritics and: [
																																																																															   self replaceSlice: 'ur'.
																																																																															   true ] ]) and: [
																																																																													  (among1 ~= 157 or: [
																																																																															   noDiacritics and: [
																																																																																	   self replaceSlice: 'uj'.
																																																																																	   true ] ]) and: [
																																																																															  (among1 ~= 158 or: [
																																																																																	   noDiacritics and: [
																																																																																			   self replaceSlice: 'ni'.
																																																																																			   true ] ]) and: [
																																																																																	  (among1 ~= 159 or: [
																																																																																			   noDiacritics and: [
																																																																																					   self replaceSlice: 'sn'.
																																																																																					   true ] ]) and: [
																																																																																			  (among1 ~= 160 or: [
																																																																																					   noDiacritics and: [
																																																																																							   self replaceSlice: 'ta'.
																																																																																							   true ] ]) and: [
																																																																																					  (among1 ~= 161 or: [
																																																																																							   noDiacritics and: [
																																																																																									   self replaceSlice: 'a'.
																																																																																									   true ] ]) and: [
																																																																																							  (among1 ~= 162 or: [
																																																																																									   noDiacritics and: [
																																																																																											   self replaceSlice: 'i'.
																																																																																											   true ] ]) and: [
																																																																																									  (among1 ~= 163 or: [
																																																																																											   noDiacritics and: [
																																																																																													   self replaceSlice: 'e'.
																																																																																													   true ] ]) and: [
																																																																																											  among1 ~= 164 or: [
																																																																																													  noDiacritics and: [
																																																																																															  self replaceSlice: 'n'.
																																																																																															  true ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballSerbianStemmer >> step2Among1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'skijima' 1 ) #( 'skijega' 1 ) #( 'skijemu' 1 ) #( 'skijem' 1 ) #( 'skega' 1 ) #( 'skemu' 1 ) #( 'skem' 1 )
			     #( 'skijim' 1 ) #( 'skijih' 1 ) #( 'skijoj' 1 ) #( 'skijeg' 1 ) #( 'skiji' 1 ) #( 'skije' 1 ) #( 'skija' 1 )
			     #( 'skoga' 1 ) #( 'skome' 1 ) #( 'skomu' 1 ) #( 'skima' 1 ) #( 'skog' 1 ) #( 'skom' 1 ) #( 'skim' 1 ) #( 'skih' 1 )
			     #( 'skoj' 1 ) #( 'ski' 1 ) #( 'ske' 1 ) #( 'sko' 1 ) #( 'ska' 1 ) #( 'sku' 1 ) #( 'škijima' 2 ) #( 'škijega' 2 )
			     #( 'škijemu' 2 ) #( 'škijem' 2 ) #( 'škega' 2 ) #( 'škemu' 2 ) #( 'škem' 2 ) #( 'škijim' 2 ) #( 'škijih' 2 )
			     #( 'škijoj' 2 ) #( 'škijeg' 2 ) #( 'škiji' 2 ) #( 'škije' 2 ) #( 'škija' 2 ) #( 'škoga' 2 ) #( 'škome' 2 ) #( 'škomu'
			        2 ) #( 'škima' 2 ) #( 'škog' 2 ) #( 'škom' 2 ) #( 'škim' 2 ) #( 'ških' 2 ) #( 'škoj' 2 ) #( 'ški' 2 ) #( 'ške' 2 )
			     #( 'ško' 2 ) #( 'ška' 2 ) #( 'šku' 2 ) #( 'stvima' 3 ) #( 'stvom' 3 ) #( 'stvo' 3 ) #( 'stva' 3 ) #( 'stvu' 3 )
			     #( 'štvima' 4 ) #( 'štvom' 4 ) #( 'štvo' 4 ) #( 'štva' 4 ) #( 'štvu' 4 ) #( 'tanijama' 5 ) #( 'tanijima' 5 )
			     #( 'tanijom' 5 ) #( 'tanija' 5 ) #( 'taniju' 5 ) #( 'tanije' 5 ) #( 'taniji' 5 ) #( 'manijama' 6 ) #( 'manijima'
			        6 ) #( 'manijom' 6 ) #( 'manija' 6 ) #( 'maniju' 6 ) #( 'manije' 6 ) #( 'maniji' 6 ) #( 'panijama' 7 )
			     #( 'panijima' 7 ) #( 'panijom' 7 ) #( 'panija' 7 ) #( 'paniju' 7 ) #( 'panije' 7 ) #( 'paniji' 7 ) #( 'ranijama'
			        8 ) #( 'ranijima' 8 ) #( 'ranijom' 8 ) #( 'ranija' 8 ) #( 'raniju' 8 ) #( 'ranije' 8 ) #( 'raniji' 8 ) #( 'ganijama'
			        9 ) #( 'ganijima' 9 ) #( 'ganijom' 9 ) #( 'ganija' 9 ) #( 'ganiju' 9 ) #( 'ganije' 9 ) #( 'ganiji' 9 ) #( 'aninom'
			        10 ) #( 'anina' 10 ) #( 'aninu' 10 ) #( 'anine' 10 ) #( 'anima' 10 ) #( 'anin' 10 ) #( 'anom' 10 ) #( 'anu' 10 )
			     #( 'ani' 10 ) #( 'ana' 10 ) #( 'ane' 10 ) #( 'inima' 11 ) #( 'inama' 11 ) #( 'inom' 11 ) #( 'ina' 11 ) #( 'ine' 11 )
			     #( 'ini' 11 ) #( 'inu' 11 ) #( 'ino' 11 ) #( 'onovima' 12 ) #( 'onova' 12 ) #( 'onove' 12 ) #( 'onovi' 12 )
			     #( 'onima' 12 ) #( 'onom' 12 ) #( 'ona' 12 ) #( 'one' 12 ) #( 'oni' 12 ) #( 'onu' 12 ) #( 'nijima' 13 ) #( 'nijega'
			        13 ) #( 'nijemu' 13 ) #( 'nijeg' 13 ) #( 'nijem' 13 ) #( 'nega' 13 ) #( 'nemu' 13 ) #( 'neg' 13 ) #( 'nem' 13 )
			     #( 'nijim' 13 ) #( 'nijih' 13 ) #( 'nijoj' 13 ) #( 'niji' 13 ) #( 'nije' 13 ) #( 'nija' 13 ) #( 'niju' 13 ) #( 'nima'
			        13 ) #( 'nome' 13 ) #( 'nomu' 13 ) #( 'noga' 13 ) #( 'noj' 13 ) #( 'nom' 13 ) #( 'nih' 13 ) #( 'nim' 13 ) #( 'nog'
			        13 ) #( 'no' 13 ) #( 'ne' 13 ) #( 'na' 13 ) #( 'nu' 13 ) #( 'ni' 13 ) #( 'aćoga' 14 ) #( 'aćome' 14 ) #( 'aćomu'
			        14 ) #( 'aćega' 14 ) #( 'aćemu' 14 ) #( 'aćima' 14 ) #( 'aćoj' 14 ) #( 'aćih' 14 ) #( 'aćom' 14 ) #( 'aćeg' 14 )
			     #( 'aćem' 14 ) #( 'aćog' 14 ) #( 'aćuh' 14 ) #( 'aćim' 14 ) #( 'aće' 14 ) #( 'aća' 14 ) #( 'ećoga' 15 ) #( 'ećome' 15 )
			     #( 'ećomu' 15 ) #( 'ećega' 15 ) #( 'ećemu' 15 ) #( 'ećima' 15 ) #( 'ećoj' 15 ) #( 'ećih' 15 ) #( 'ećom' 15 )
			     #( 'ećeg' 15 ) #( 'ećem' 15 ) #( 'ećog' 15 ) #( 'ećuh' 15 ) #( 'ećim' 15 ) #( 'eće' 15 ) #( 'eća' 15 ) #( 'ućoga' 16 )
			     #( 'ućome' 16 ) #( 'ućomu' 16 ) #( 'ućega' 16 ) #( 'ućemu' 16 ) #( 'ućima' 16 ) #( 'ućoj' 16 ) #( 'ućih' 16 )
			     #( 'ućom' 16 ) #( 'ućeg' 16 ) #( 'ućem' 16 ) #( 'ućog' 16 ) #( 'ućuh' 16 ) #( 'ućim' 16 ) #( 'uće' 16 ) #( 'uća' 16 )
			     #( 'ugovima' 17 ) #( 'ugovi' 17 ) #( 'ugove' 17 ) #( 'ugova' 17 ) #( 'ugama' 18 ) #( 'ugom' 18 ) #( 'uga' 18 )
			     #( 'uge' 18 ) #( 'ugi' 18 ) #( 'ugu' 18 ) #( 'ugo' 18 ) #( 'logama' 19 ) #( 'logom' 19 ) #( 'loga' 19 ) #( 'logu' 19 )
			     #( 'loge' 19 ) #( 'govima' 20 ) #( 'gama' 20 ) #( 'govi' 20 ) #( 'gove' 20 ) #( 'gova' 20 ) #( 'gom' 20 ) #( 'ga' 20 )
			     #( 'ge' 20 ) #( 'gi' 20 ) #( 'gu' 20 ) #( 'go' 20 ) #( 'rarijem' 21 ) #( 'rarija' 21 ) #( 'rariju' 21 ) #( 'rario' 21 )
			     #( 'otijem' 22 ) #( 'otija' 22 ) #( 'otiju' 22 ) #( 'otio' 22 ) #( 'sijem' 23 ) #( 'sija' 23 ) #( 'siju' 23 )
			     #( 'sio' 23 ) #( 'lijem' 24 ) #( 'lija' 24 ) #( 'liju' 24 ) #( 'lio' 24 ) #( 'ujući' 25 ) #( 'ujemo' 25 ) #( 'ujete'
			        25 ) #( 'ujmo' 25 ) #( 'ujem' 25 ) #( 'uješ' 25 ) #( 'uje' 25 ) #( 'uju' 25 ) #( 'cajevima' 26 ) #( 'cajevi' 26 )
			     #( 'cajeva' 26 ) #( 'cajeve' 26 ) #( 'cajama' 26 ) #( 'cajima' 26 ) #( 'cajem' 26 ) #( 'caja' 26 ) #( 'caje' 26 )
			     #( 'caji' 26 ) #( 'caju' 26 ) #( 'čajevima' 27 ) #( 'čajevi' 27 ) #( 'čajeva' 27 ) #( 'čajeve' 27 ) #( 'čajama' 27 )
			     #( 'čajima' 27 ) #( 'čajem' 27 ) #( 'čaja' 27 ) #( 'čaje' 27 ) #( 'čaji' 27 ) #( 'čaju' 27 ) #( 'ćajevima' 28 )
			     #( 'ćajevi' 28 ) #( 'ćajeva' 28 ) #( 'ćajeve' 28 ) #( 'ćajama' 28 ) #( 'ćajima' 28 ) #( 'ćajem' 28 ) #( 'ćaja' 28 )
			     #( 'ćaje' 28 ) #( 'ćaji' 28 ) #( 'ćaju' 28 ) #( 'đajevima' 29 ) #( 'đajevi' 29 ) #( 'đajeva' 29 ) #( 'đajeve' 29 )
			     #( 'đajama' 29 ) #( 'đajima' 29 ) #( 'đajem' 29 ) #( 'đaja' 29 ) #( 'đaje' 29 ) #( 'đaji' 29 ) #( 'đaju' 29 )
			     #( 'lajevima' 30 ) #( 'lajevi' 30 ) #( 'lajeva' 30 ) #( 'lajeve' 30 ) #( 'lajama' 30 ) #( 'lajima' 30 ) #( 'lajem' 30 )
			     #( 'laja' 30 ) #( 'laje' 30 ) #( 'laji' 30 ) #( 'laju' 30 ) #( 'rajevima' 31 ) #( 'rajevi' 31 ) #( 'rajeva' 31 )
			     #( 'rajeve' 31 ) #( 'rajama' 31 ) #( 'rajima' 31 ) #( 'rajem' 31 ) #( 'raja' 31 ) #( 'raje' 31 ) #( 'raji' 31 )
			     #( 'raju' 31 ) #( 'bijima' 32 ) #( 'bijama' 32 ) #( 'bijom' 32 ) #( 'bija' 32 ) #( 'bije' 32 ) #( 'biji' 32 )
			     #( 'biju' 32 ) #( 'bijo' 32 ) #( 'cijima' 33 ) #( 'cijama' 33 ) #( 'cijom' 33 ) #( 'cija' 33 ) #( 'cije' 33 )
			     #( 'ciji' 33 ) #( 'ciju' 33 ) #( 'cijo' 33 ) #( 'dijima' 34 ) #( 'dijama' 34 ) #( 'dijom' 34 ) #( 'dija' 34 )
			     #( 'dije' 34 ) #( 'diji' 34 ) #( 'diju' 34 ) #( 'dijo' 34 ) #( 'lijima' 35 ) #( 'lijama' 35 ) #( 'lijom' 35 )
			     #( 'lije' 35 ) #( 'liji' 35 ) #( 'lijo' 35 ) #( 'nijama' 36 ) #( 'nijom' 36 ) #( 'nijo' 36 ) #( 'mijima' 37 )
			     #( 'mijama' 37 ) #( 'mijom' 37 ) #( 'mija' 37 ) #( 'mije' 37 ) #( 'miji' 37 ) #( 'miju' 37 ) #( 'mijo' 37 ) #( 'žijima'
			        38 ) #( 'žijama' 38 ) #( 'žijom' 38 ) #( 'žija' 38 ) #( 'žije' 38 ) #( 'žiji' 38 ) #( 'žiju' 38 ) #( 'žijo' 38 )
			     #( 'gijima' 39 ) #( 'gijama' 39 ) #( 'gijom' 39 ) #( 'gija' 39 ) #( 'gije' 39 ) #( 'giji' 39 ) #( 'giju' 39 )
			     #( 'gijo' 39 ) #( 'fijima' 40 ) #( 'fijama' 40 ) #( 'fijom' 40 ) #( 'fija' 40 ) #( 'fije' 40 ) #( 'fiji' 40 )
			     #( 'fiju' 40 ) #( 'fijo' 40 ) #( 'pijima' 41 ) #( 'pijama' 41 ) #( 'pijom' 41 ) #( 'pija' 41 ) #( 'pije' 41 )
			     #( 'piji' 41 ) #( 'piju' 41 ) #( 'pijo' 41 ) #( 'rijima' 42 ) #( 'rijama' 42 ) #( 'rijom' 42 ) #( 'rija' 42 )
			     #( 'rije' 42 ) #( 'riji' 42 ) #( 'riju' 42 ) #( 'rijo' 42 ) #( 'sijima' 43 ) #( 'sijama' 43 ) #( 'sijom' 43 )
			     #( 'sije' 43 ) #( 'siji' 43 ) #( 'sijo' 43 ) #( 'tijima' 44 ) #( 'tijama' 44 ) #( 'tijom' 44 ) #( 'tija' 44 )
			     #( 'tije' 44 ) #( 'tiji' 44 ) #( 'tiju' 44 ) #( 'tijo' 44 ) #( 'zijima' 45 ) #( 'zijama' 45 ) #( 'zijom' 45 )
			     #( 'zija' 45 ) #( 'zije' 45 ) #( 'ziji' 45 ) #( 'ziju' 45 ) #( 'zijo' 45 ) #( 'nalima' 46 ) #( 'nalama' 46 )
			     #( 'nalom' 46 ) #( 'nala' 46 ) #( 'nale' 46 ) #( 'nali' 46 ) #( 'nalu' 46 ) #( 'nalo' 46 ) #( 'ijalima' 47 )
			     #( 'ijalama' 47 ) #( 'ijalom' 47 ) #( 'ijala' 47 ) #( 'ijale' 47 ) #( 'ijali' 47 ) #( 'ijalu' 47 ) #( 'ijalo' 47 )
			     #( 'ozilima' 48 ) #( 'ozilom' 48 ) #( 'ozila' 48 ) #( 'ozile' 48 ) #( 'ozilu' 48 ) #( 'ozili' 48 ) #( 'olovima' 49 )
			     #( 'olovi' 49 ) #( 'olova' 49 ) #( 'olove' 49 ) #( 'olima' 50 ) #( 'olom' 50 ) #( 'ola' 50 ) #( 'olu' 50 ) #( 'ole' 50 )
			     #( 'oli' 50 ) #( 'lemama' 51 ) #( 'lemima' 51 ) #( 'lemom' 51 ) #( 'lema' 51 ) #( 'leme' 51 ) #( 'lemi' 51 )
			     #( 'lemu' 51 ) #( 'lemo' 51 ) #( 'ramama' 52 ) #( 'ramom' 52 ) #( 'rama' 52 ) #( 'rame' 52 ) #( 'rami' 52 ) #( 'ramu'
			        52 ) #( 'ramo' 52 ) #( 'arama' 53 ) #( 'arima' 53 ) #( 'arom' 53 ) #( 'aru' 53 ) #( 'ara' 53 ) #( 'are' 53 )
			     #( 'ari' 53 ) #( 'drama' 54 ) #( 'drima' 54 ) #( 'drom' 54 ) #( 'dru' 54 ) #( 'dra' 54 ) #( 'dre' 54 ) #( 'dri' 54 )
			     #( 'erama' 55 ) #( 'erima' 55 ) #( 'erom' 55 ) #( 'eru' 55 ) #( 'era' 55 ) #( 'ere' 55 ) #( 'eri' 55 ) #( 'orama' 56 )
			     #( 'orima' 56 ) #( 'orom' 56 ) #( 'oru' 56 ) #( 'ora' 56 ) #( 'ore' 56 ) #( 'ori' 56 ) #( 'esima' 57 ) #( 'esom' 57 )
			     #( 'ese' 57 ) #( 'esa' 57 ) #( 'esu' 57 ) #( 'isima' 58 ) #( 'isom' 58 ) #( 'ise' 58 ) #( 'isa' 58 ) #( 'isu' 58 )
			     #( 'tašama' 59 ) #( 'tašima' 59 ) #( 'tašom' 59 ) #( 'tašem' 59 ) #( 'taša' 59 ) #( 'tašu' 59 ) #( 'taši' 59 )
			     #( 'taše' 59 ) #( 'našama' 60 ) #( 'našima' 60 ) #( 'našom' 60 ) #( 'našem' 60 ) #( 'naša' 60 ) #( 'našu' 60 )
			     #( 'naši' 60 ) #( 'naše' 60 ) #( 'jašama' 61 ) #( 'jašima' 61 ) #( 'jašom' 61 ) #( 'jašem' 61 ) #( 'jaša' 61 )
			     #( 'jašu' 61 ) #( 'jaši' 61 ) #( 'jaše' 61 ) #( 'kašama' 62 ) #( 'kašima' 62 ) #( 'kašom' 62 ) #( 'kašem' 62 )
			     #( 'kaša' 62 ) #( 'kašu' 62 ) #( 'kaši' 62 ) #( 'kaše' 62 ) #( 'bašama' 63 ) #( 'bašima' 63 ) #( 'bašom' 63 )
			     #( 'bašem' 63 ) #( 'baša' 63 ) #( 'bašu' 63 ) #( 'baši' 63 ) #( 'baše' 63 ) #( 'gašama' 64 ) #( 'gašima' 64 )
			     #( 'gašom' 64 ) #( 'gašem' 64 ) #( 'gaša' 64 ) #( 'gašu' 64 ) #( 'gaši' 64 ) #( 'gaše' 64 ) #( 'vašama' 65 )
			     #( 'vašima' 65 ) #( 'vašom' 65 ) #( 'vašem' 65 ) #( 'vaša' 65 ) #( 'vašu' 65 ) #( 'vaši' 65 ) #( 'vaše' 65 )
			     #( 'ešima' 66 ) #( 'ešama' 66 ) #( 'ešom' 66 ) #( 'ešem' 66 ) #( 'eši' 66 ) #( 'eše' 66 ) #( 'eša' 66 ) #( 'ešu' 66 )
			     #( 'išima' 67 ) #( 'išama' 67 ) #( 'išom' 67 ) #( 'išem' 67 ) #( 'iši' 67 ) #( 'iše' 67 ) #( 'iša' 67 ) #( 'išu' 67 )
			     #( 'ikatima' 68 ) #( 'ikatom' 68 ) #( 'ikata' 68 ) #( 'ikate' 68 ) #( 'ikati' 68 ) #( 'ikatu' 68 ) #( 'ikato' 68 )
			     #( 'latima' 69 ) #( 'latom' 69 ) #( 'lata' 69 ) #( 'late' 69 ) #( 'lati' 69 ) #( 'latu' 69 ) #( 'lato' 69 ) #( 'etama'
			        70 ) #( 'etima' 70 ) #( 'etom' 70 ) #( 'eta' 70 ) #( 'ete' 70 ) #( 'eti' 70 ) #( 'etu' 70 ) #( 'eto' 70 ) #( 'estima'
			        71 ) #( 'estama' 71 ) #( 'estom' 71 ) #( 'esta' 71 ) #( 'este' 71 ) #( 'esti' 71 ) #( 'estu' 71 ) #( 'esto' 71 )
			     #( 'istima' 72 ) #( 'istama' 72 ) #( 'istom' 72 ) #( 'ista' 72 ) #( 'iste' 72 ) #( 'isti' 72 ) #( 'istu' 72 )
			     #( 'isto' 72 ) #( 'kstima' 73 ) #( 'kstama' 73 ) #( 'kstom' 73 ) #( 'ksta' 73 ) #( 'kste' 73 ) #( 'ksti' 73 )
			     #( 'kstu' 73 ) #( 'ksto' 73 ) #( 'ostima' 74 ) #( 'ostama' 74 ) #( 'ostom' 74 ) #( 'osta' 74 ) #( 'oste' 74 )
			     #( 'osti' 74 ) #( 'ostu' 74 ) #( 'osto' 74 ) #( 'ištima' 75 ) #( 'ištem' 75 ) #( 'išta' 75 ) #( 'ište' 75 ) #( 'ištu'
			        75 ) #( 'ovasmo' 76 ) #( 'ovaste' 76 ) #( 'ovahu' 76 ) #( 'ovati' 76 ) #( 'ovaše' 76 ) #( 'ovali' 76 ) #( 'ovala'
			        76 ) #( 'ovale' 76 ) #( 'ovalo' 76 ) #( 'ovat' 76 ) #( 'ovah' 76 ) #( 'ovao' 76 ) #( 'avijemu' 77 ) #( 'avijima'
			        77 ) #( 'avijega' 77 ) #( 'avijeg' 77 ) #( 'avijem' 77 ) #( 'avemu' 77 ) #( 'avega' 77 ) #( 'aveg' 77 ) #( 'avem'
			        77 ) #( 'avijim' 77 ) #( 'avijih' 77 ) #( 'avijoj' 77 ) #( 'avoga' 77 ) #( 'avome' 77 ) #( 'avomu' 77 ) #( 'avima'
			        77 ) #( 'avama' 77 ) #( 'aviji' 77 ) #( 'avije' 77 ) #( 'avija' 77 ) #( 'aviju' 77 ) #( 'avim' 77 ) #( 'avih' 77 )
			     #( 'avoj' 77 ) #( 'avom' 77 ) #( 'avog' 77 ) #( 'avi' 77 ) #( 'ava' 77 ) #( 'avu' 77 ) #( 'ave' 77 ) #( 'avo' 77 )
			     #( 'evijemu' 78 ) #( 'evijima' 78 ) #( 'evijega' 78 ) #( 'evijeg' 78 ) #( 'evijem' 78 ) #( 'evemu' 78 ) #( 'evega' 78 )
			     #( 'eveg' 78 ) #( 'evem' 78 ) #( 'evijim' 78 ) #( 'evijih' 78 ) #( 'evijoj' 78 ) #( 'evoga' 78 ) #( 'evome' 78 )
			     #( 'evomu' 78 ) #( 'evima' 78 ) #( 'evama' 78 ) #( 'eviji' 78 ) #( 'evije' 78 ) #( 'evija' 78 ) #( 'eviju' 78 )
			     #( 'evim' 78 ) #( 'evih' 78 ) #( 'evoj' 78 ) #( 'evom' 78 ) #( 'evog' 78 ) #( 'evi' 78 ) #( 'eva' 78 ) #( 'evu' 78 )
			     #( 'eve' 78 ) #( 'evo' 78 ) #( 'ivijemu' 79 ) #( 'ivijima' 79 ) #( 'ivijega' 79 ) #( 'ivijeg' 79 ) #( 'ivijem' 79 )
			     #( 'ivemu' 79 ) #( 'ivega' 79 ) #( 'iveg' 79 ) #( 'ivem' 79 ) #( 'ivijim' 79 ) #( 'ivijih' 79 ) #( 'ivijoj' 79 )
			     #( 'ivoga' 79 ) #( 'ivome' 79 ) #( 'ivomu' 79 ) #( 'ivima' 79 ) #( 'ivama' 79 ) #( 'iviji' 79 ) #( 'ivije' 79 )
			     #( 'ivija' 79 ) #( 'iviju' 79 ) #( 'ivim' 79 ) #( 'ivih' 79 ) #( 'ivoj' 79 ) #( 'ivom' 79 ) #( 'ivog' 79 ) #( 'ivi' 79 )
			     #( 'iva' 79 ) #( 'ivu' 79 ) #( 'ive' 79 ) #( 'ivo' 79 ) #( 'ovijemu' 80 ) #( 'ovijima' 80 ) #( 'ovijega' 80 )
			     #( 'ovijeg' 80 ) #( 'ovijem' 80 ) #( 'ovemu' 80 ) #( 'ovega' 80 ) #( 'oveg' 80 ) #( 'ovijim' 80 ) #( 'ovijih' 80 )
			     #( 'ovijoj' 80 ) #( 'ovoga' 80 ) #( 'ovome' 80 ) #( 'ovomu' 80 ) #( 'ovima' 80 ) #( 'oviji' 80 ) #( 'ovije' 80 )
			     #( 'ovija' 80 ) #( 'oviju' 80 ) #( 'ovim' 80 ) #( 'ovih' 80 ) #( 'ovoj' 80 ) #( 'ovom' 80 ) #( 'ovog' 80 ) #( 'ovi' 80 )
			     #( 'ova' 80 ) #( 'ovu' 80 ) #( 'ove' 80 ) #( 'ovo' 80 ) #( 'movima' 81 ) #( 'movom' 81 ) #( 'mova' 81 ) #( 'movu' 81 )
			     #( 'move' 81 ) #( 'movi' 81 ) #( 'lovima' 82 ) #( 'lovom' 82 ) #( 'lova' 82 ) #( 'lovu' 82 ) #( 'love' 82 ) #( 'lovi'
			        82 ) #( 'elijemu' 83 ) #( 'elijima' 83 ) #( 'elijega' 83 ) #( 'elijeg' 83 ) #( 'elijem' 83 ) #( 'elemu' 83 )
			     #( 'elega' 83 ) #( 'eleg' 83 ) #( 'elem' 83 ) #( 'elijim' 83 ) #( 'elijih' 83 ) #( 'elijoj' 83 ) #( 'eloga' 83 )
			     #( 'elome' 83 ) #( 'elomu' 83 ) #( 'elima' 83 ) #( 'eliji' 83 ) #( 'elije' 83 ) #( 'elija' 83 ) #( 'eliju' 83 )
			     #( 'elim' 83 ) #( 'elih' 83 ) #( 'eloj' 83 ) #( 'elom' 83 ) #( 'elog' 83 ) #( 'eli' 83 ) #( 'ela' 83 ) #( 'elu' 83 )
			     #( 'ele' 83 ) #( 'elo' 83 ) #( 'anjijemu' 84 ) #( 'anjijima' 84 ) #( 'anjijega' 84 ) #( 'anjijeg' 84 ) #( 'anjijem'
			        84 ) #( 'anjemu' 84 ) #( 'anjega' 84 ) #( 'anjeg' 84 ) #( 'anjem' 84 ) #( 'anjijim' 84 ) #( 'anjijih' 84 )
			     #( 'anjijoj' 84 ) #( 'anjoga' 84 ) #( 'anjome' 84 ) #( 'anjomu' 84 ) #( 'anjima' 84 ) #( 'anjiji' 84 ) #( 'anjije'
			        84 ) #( 'anjija' 84 ) #( 'anjiju' 84 ) #( 'anjim' 84 ) #( 'anjih' 84 ) #( 'anjoj' 84 ) #( 'anjom' 84 ) #( 'anjog'
			        84 ) #( 'anja' 84 ) #( 'anje' 84 ) #( 'anji' 84 ) #( 'anjo' 84 ) #( 'anju' 84 ) #( 'enjijemu' 85 ) #( 'enjijima'
			        85 ) #( 'enjijega' 85 ) #( 'enjijeg' 85 ) #( 'enjijem' 85 ) #( 'enjemu' 85 ) #( 'enjega' 85 ) #( 'enjeg' 85 )
			     #( 'enjem' 85 ) #( 'enjijim' 85 ) #( 'enjijih' 85 ) #( 'enjijoj' 85 ) #( 'enjoga' 85 ) #( 'enjome' 85 ) #( 'enjomu'
			        85 ) #( 'enjima' 85 ) #( 'enjiji' 85 ) #( 'enjije' 85 ) #( 'enjija' 85 ) #( 'enjiju' 85 ) #( 'enjim' 85 )
			     #( 'enjih' 85 ) #( 'enjoj' 85 ) #( 'enjom' 85 ) #( 'enjog' 85 ) #( 'enja' 85 ) #( 'enje' 85 ) #( 'enji' 85 )
			     #( 'enjo' 85 ) #( 'enju' 85 ) #( 'šnjijemu' 86 ) #( 'šnjijima' 86 ) #( 'šnjijega' 86 ) #( 'šnjijeg' 86 ) #( 'šnjijem'
			        86 ) #( 'šnjemu' 86 ) #( 'šnjega' 86 ) #( 'šnjeg' 86 ) #( 'šnjem' 86 ) #( 'šnjijim' 86 ) #( 'šnjijih' 86 )
			     #( 'šnjijoj' 86 ) #( 'šnjoga' 86 ) #( 'šnjome' 86 ) #( 'šnjomu' 86 ) #( 'šnjima' 86 ) #( 'šnjiji' 86 ) #( 'šnjije'
			        86 ) #( 'šnjija' 86 ) #( 'šnjiju' 86 ) #( 'šnjim' 86 ) #( 'šnjih' 86 ) #( 'šnjoj' 86 ) #( 'šnjom' 86 ) #( 'šnjog'
			        86 ) #( 'šnja' 86 ) #( 'šnje' 86 ) #( 'šnji' 86 ) #( 'šnjo' 86 ) #( 'šnju' 86 ) #( 'anemu' 10 ) #( 'anega' 10 )
			     #( 'aneg' 10 ) #( 'anem' 10 ) #( 'enemu' 87 ) #( 'enega' 87 ) #( 'eneg' 87 ) #( 'enem' 87 ) #( 'šnemu' 88 )
			     #( 'šnega' 88 ) #( 'šneg' 88 ) #( 'šnem' 88 ) #( 'činama' 89 ) #( 'činome' 89 ) #( 'činomu' 89 ) #( 'činoga' 89 )
			     #( 'činima' 89 ) #( 'činog' 89 ) #( 'činom' 89 ) #( 'činim' 89 ) #( 'činih' 89 ) #( 'činoj' 89 ) #( 'čina' 89 )
			     #( 'činu' 89 ) #( 'čini' 89 ) #( 'čino' 89 ) #( 'čine' 89 ) #( 'rošivši' 90 ) #( 'rošismo' 90 ) #( 'rošiste' 90 )
			     #( 'rošiše' 90 ) #( 'rošimo' 90 ) #( 'rošite' 90 ) #( 'rošiti' 90 ) #( 'rošili' 90 ) #( 'rošila' 90 ) #( 'rošilo' 90 )
			     #( 'rošile' 90 ) #( 'rošim' 90 ) #( 'rošiš' 90 ) #( 'rošit' 90 ) #( 'roših' 90 ) #( 'rošio' 90 ) #( 'ošijemu' 91 )
			     #( 'ošijima' 91 ) #( 'ošijega' 91 ) #( 'ošijeg' 91 ) #( 'ošijem' 91 ) #( 'ošemu' 91 ) #( 'ošega' 91 ) #( 'ošeg' 91 )
			     #( 'ošem' 91 ) #( 'ošijim' 91 ) #( 'ošijih' 91 ) #( 'ošijoj' 91 ) #( 'ošoga' 91 ) #( 'ošome' 91 ) #( 'ošomu' 91 )
			     #( 'ošima' 91 ) #( 'ošiji' 91 ) #( 'ošije' 91 ) #( 'ošija' 91 ) #( 'ošiju' 91 ) #( 'ošim' 91 ) #( 'oših' 91 )
			     #( 'ošoj' 91 ) #( 'ošom' 91 ) #( 'ošog' 91 ) #( 'oši' 91 ) #( 'oša' 91 ) #( 'ošu' 91 ) #( 'oše' 91 ) #( 'evitijima'
			        92 ) #( 'evitijega' 92 ) #( 'evitijemu' 92 ) #( 'evitijem' 92 ) #( 'evitega' 92 ) #( 'evitemu' 92 ) #( 'evitem'
			        92 ) #( 'evitijim' 92 ) #( 'evitijih' 92 ) #( 'evitijoj' 92 ) #( 'evitijeg' 92 ) #( 'evitiji' 92 ) #( 'evitije'
			        92 ) #( 'evitija' 92 ) #( 'evitoga' 92 ) #( 'evitome' 92 ) #( 'evitomu' 92 ) #( 'evitima' 92 ) #( 'evitog' 92 )
			     #( 'evitom' 92 ) #( 'evitim' 92 ) #( 'evitih' 92 ) #( 'evitoj' 92 ) #( 'eviti' 92 ) #( 'evite' 92 ) #( 'evito' 92 )
			     #( 'evita' 92 ) #( 'evitu' 92 ) #( 'ovitijima' 93 ) #( 'ovitijega' 93 ) #( 'ovitijemu' 93 ) #( 'ovitijem' 93 )
			     #( 'ovitega' 93 ) #( 'ovitemu' 93 ) #( 'ovitem' 93 ) #( 'ovitijim' 93 ) #( 'ovitijih' 93 ) #( 'ovitijoj' 93 )
			     #( 'ovitijeg' 93 ) #( 'ovitiji' 93 ) #( 'ovitije' 93 ) #( 'ovitija' 93 ) #( 'ovitoga' 93 ) #( 'ovitome' 93 )
			     #( 'ovitomu' 93 ) #( 'ovitima' 93 ) #( 'ovitog' 93 ) #( 'ovitom' 93 ) #( 'ovitim' 93 ) #( 'ovitih' 93 ) #( 'ovitoj'
			        93 ) #( 'oviti' 93 ) #( 'ovite' 93 ) #( 'ovito' 93 ) #( 'ovita' 93 ) #( 'ovitu' 93 ) #( 'astijima' 94 )
			     #( 'astijega' 94 ) #( 'astijemu' 94 ) #( 'astijem' 94 ) #( 'astega' 94 ) #( 'astemu' 94 ) #( 'astem' 94 ) #( 'astijim'
			        94 ) #( 'astijih' 94 ) #( 'astijoj' 94 ) #( 'astijeg' 94 ) #( 'astiji' 94 ) #( 'astije' 94 ) #( 'astija' 94 )
			     #( 'astoga' 94 ) #( 'astome' 94 ) #( 'astomu' 94 ) #( 'astima' 94 ) #( 'astog' 94 ) #( 'astom' 94 ) #( 'astim' 94 )
			     #( 'astih' 94 ) #( 'astoj' 94 ) #( 'asti' 94 ) #( 'aste' 94 ) #( 'asto' 94 ) #( 'asta' 94 ) #( 'astu' 94 ) #( 'kijemu'
			        95 ) #( 'kijima' 95 ) #( 'kijega' 95 ) #( 'kijeg' 95 ) #( 'kijem' 95 ) #( 'kemu' 95 ) #( 'kega' 95 ) #( 'keg' 95 )
			     #( 'kem' 95 ) #( 'kijim' 95 ) #( 'kijih' 95 ) #( 'kijoj' 95 ) #( 'koga' 95 ) #( 'kome' 95 ) #( 'komu' 95 ) #( 'kima'
			        95 ) #( 'kiji' 95 ) #( 'kije' 95 ) #( 'kija' 95 ) #( 'kiju' 95 ) #( 'kim' 95 ) #( 'kih' 95 ) #( 'koj' 95 )
			     #( 'kom' 95 ) #( 'kog' 95 ) #( 'kov' 95 ) #( 'ki' 95 ) #( 'ka' 95 ) #( 'ku' 95 ) #( 'ke' 95 ) #( 'ko' 95 ) #( 'evajući'
			        96 ) #( 'evasmo' 96 ) #( 'evaste' 96 ) #( 'evajmo' 96 ) #( 'evajte' 96 ) #( 'evaju' 96 ) #( 'evala' 96 )
			     #( 'evale' 96 ) #( 'evali' 96 ) #( 'evalo' 96 ) #( 'evamo' 96 ) #( 'evana' 96 ) #( 'evane' 96 ) #( 'evani' 96 )
			     #( 'evano' 96 ) #( 'evate' 96 ) #( 'evati' 96 ) #( 'evaše' 96 ) #( 'evahu' 96 ) #( 'evah' 96 ) #( 'evaj' 96 )
			     #( 'evam' 96 ) #( 'evan' 96 ) #( 'evao' 96 ) #( 'evat' 96 ) #( 'evav' 96 ) #( 'evaš' 96 ) #( 'avajući' 97 )
			     #( 'avasmo' 97 ) #( 'avaste' 97 ) #( 'avajmo' 97 ) #( 'avajte' 97 ) #( 'avaju' 97 ) #( 'avala' 97 ) #( 'avale' 97 )
			     #( 'avali' 97 ) #( 'avalo' 97 ) #( 'avamo' 97 ) #( 'avana' 97 ) #( 'avane' 97 ) #( 'avani' 97 ) #( 'avano' 97 )
			     #( 'avate' 97 ) #( 'avati' 97 ) #( 'avaše' 97 ) #( 'avahu' 97 ) #( 'avah' 97 ) #( 'avaj' 97 ) #( 'avam' 97 )
			     #( 'avan' 97 ) #( 'avao' 97 ) #( 'avat' 97 ) #( 'avav' 97 ) #( 'avaš' 97 ) #( 'ivajući' 98 ) #( 'ivasmo' 98 )
			     #( 'ivaste' 98 ) #( 'ivajmo' 98 ) #( 'ivajte' 98 ) #( 'ivaju' 98 ) #( 'ivala' 98 ) #( 'ivale' 98 ) #( 'ivali' 98 )
			     #( 'ivalo' 98 ) #( 'ivamo' 98 ) #( 'ivana' 98 ) #( 'ivane' 98 ) #( 'ivani' 98 ) #( 'ivano' 98 ) #( 'ivate' 98 )
			     #( 'ivati' 98 ) #( 'ivaše' 98 ) #( 'ivahu' 98 ) #( 'ivah' 98 ) #( 'ivaj' 98 ) #( 'ivam' 98 ) #( 'ivan' 98 ) #( 'ivao'
			        98 ) #( 'ivat' 98 ) #( 'ivav' 98 ) #( 'ivaš' 98 ) #( 'uvajući' 99 ) #( 'uvasmo' 99 ) #( 'uvaste' 99 ) #( 'uvajmo'
			        99 ) #( 'uvajte' 99 ) #( 'uvaju' 99 ) #( 'uvala' 99 ) #( 'uvale' 99 ) #( 'uvali' 99 ) #( 'uvalo' 99 ) #( 'uvamo'
			        99 ) #( 'uvana' 99 ) #( 'uvane' 99 ) #( 'uvani' 99 ) #( 'uvano' 99 ) #( 'uvate' 99 ) #( 'uvati' 99 ) #( 'uvaše' 99 )
			     #( 'uvahu' 99 ) #( 'uvah' 99 ) #( 'uvaj' 99 ) #( 'uvam' 99 ) #( 'uvan' 99 ) #( 'uvao' 99 ) #( 'uvat' 99 ) #( 'uvav' 99 )
			     #( 'uvaš' 99 ) #( 'irujemo' 100 ) #( 'irujete' 100 ) #( 'irujući' 100 ) #( 'irajući' 100 ) #( 'irivat' 100 )
			     #( 'irujem' 100 ) #( 'iruješ' 100 ) #( 'irujmo' 100 ) #( 'irujte' 100 ) #( 'iravši' 100 ) #( 'irasmo' 100 )
			     #( 'iraste' 100 ) #( 'irati' 100 ) #( 'iramo' 100 ) #( 'irate' 100 ) #( 'iraju' 100 ) #( 'iraše' 100 ) #( 'irahu' 100 )
			     #( 'irala' 100 ) #( 'iralo' 100 ) #( 'irali' 100 ) #( 'irale' 100 ) #( 'iruje' 100 ) #( 'iruju' 100 ) #( 'iruj' 100 )
			     #( 'iral' 100 ) #( 'iran' 100 ) #( 'iram' 100 ) #( 'iraš' 100 ) #( 'irat' 100 ) #( 'irah' 100 ) #( 'irao' 100 )
			     #( 'ačismo' 101 ) #( 'ačiste' 101 ) #( 'ačiti' 101 ) #( 'ačimo' 101 ) #( 'ačite' 101 ) #( 'ačiše' 101 ) #( 'ačeći' 101 )
			     #( 'ačila' 101 ) #( 'ačilo' 101 ) #( 'ačili' 101 ) #( 'ačile' 101 ) #( 'ačena' 101 ) #( 'ačeno' 101 ) #( 'ačeni' 101 )
			     #( 'ačene' 101 ) #( 'ačio' 101 ) #( 'ačim' 101 ) #( 'ačiš' 101 ) #( 'ačit' 101 ) #( 'ačih' 101 ) #( 'ačen' 101 )
			     #( 'ači' 101 ) #( 'ače' 101 ) #( 'ačavši' 102 ) #( 'ačasmo' 102 ) #( 'ačaste' 102 ) #( 'ačahu' 102 ) #( 'ačati' 102 )
			     #( 'ačamo' 102 ) #( 'ačate' 102 ) #( 'ačaše' 102 ) #( 'ačala' 102 ) #( 'ačalo' 102 ) #( 'ačali' 102 ) #( 'ačale' 102 )
			     #( 'ačaju' 102 ) #( 'ačana' 102 ) #( 'ačano' 102 ) #( 'ačani' 102 ) #( 'ačane' 102 ) #( 'ačao' 102 ) #( 'ačam' 102 )
			     #( 'ačaš' 102 ) #( 'ačat' 102 ) #( 'ačah' 102 ) #( 'ačan' 102 ) #( 'nuvši' 13 ) #( 'nusmo' 13 ) #( 'nuste' 13 )
			     #( 'nući' 13 ) #( 'nimo' 13 ) #( 'nite' 13 ) #( 'nemo' 13 ) #( 'nete' 13 ) #( 'nula' 13 ) #( 'nulo' 13 ) #( 'nule' 13 )
			     #( 'nuli' 13 ) #( 'nuto' 13 ) #( 'nuti' 13 ) #( 'nuta' 13 ) #( 'neš' 13 ) #( 'nuo' 13 ) #( 'nut' 13 ) #( 'nivši' 103 )
			     #( 'nismo' 103 ) #( 'niste' 103 ) #( 'niti' 103 ) #( 'nila' 103 ) #( 'nilo' 103 ) #( 'nile' 103 ) #( 'nili' 103 )
			     #( 'niš' 103 ) #( 'nio' 103 ) #( 'ajući' 104 ) #( 'avši' 104 ) #( 'asmo' 104 ) #( 'ajmo' 104 ) #( 'ajte' 104 )
			     #( 'ajem' 104 ) #( 'aloj' 104 ) #( 'amo' 104 ) #( 'ate' 104 ) #( 'aje' 104 ) #( 'aju' 104 ) #( 'ati' 104 ) #( 'aše' 104 )
			     #( 'ahu' 104 ) #( 'ala' 104 ) #( 'ali' 104 ) #( 'ale' 104 ) #( 'alo' 104 ) #( 'ano' 104 ) #( 'at' 104 ) #( 'ah' 104 )
			     #( 'ao' 104 ) #( 'aj' 104 ) #( 'an' 104 ) #( 'am' 104 ) #( 'aš' 104 ) #( 'urajući' 105 ) #( 'urasmo' 105 )
			     #( 'uraste' 105 ) #( 'urajmo' 105 ) #( 'urajte' 105 ) #( 'uramo' 105 ) #( 'urate' 105 ) #( 'uraju' 105 ) #( 'urati'
			        105 ) #( 'uraše' 105 ) #( 'urahu' 105 ) #( 'urala' 105 ) #( 'urali' 105 ) #( 'urale' 105 ) #( 'uralo' 105 )
			     #( 'urana' 105 ) #( 'urano' 105 ) #( 'urani' 105 ) #( 'urane' 105 ) #( 'ural' 105 ) #( 'urat' 105 ) #( 'urah' 105 )
			     #( 'urao' 105 ) #( 'uraj' 105 ) #( 'uran' 105 ) #( 'uram' 105 ) #( 'uraš' 105 ) #( 'astajasmo' 106 ) #( 'astajaste'
			        106 ) #( 'astajahu' 106 ) #( 'astajati' 106 ) #( 'astajemo' 106 ) #( 'astajete' 106 ) #( 'astajaše' 106 )
			     #( 'astajali' 106 ) #( 'astajući' 106 ) #( 'astajala' 106 ) #( 'astajalo' 106 ) #( 'astajale' 106 ) #( 'astajmo' 106 )
			     #( 'astajao' 106 ) #( 'astajem' 106 ) #( 'astaješ' 106 ) #( 'astajat' 106 ) #( 'astajah' 106 ) #( 'astajte' 106 )
			     #( 'astaje' 106 ) #( 'astaju' 106 ) #( 'istajasmo' 107 ) #( 'istajaste' 107 ) #( 'istajahu' 107 ) #( 'istajati' 107 )
			     #( 'istajemo' 107 ) #( 'istajete' 107 ) #( 'istajaše' 107 ) #( 'istajali' 107 ) #( 'istajući' 107 ) #( 'istajala'
			        107 ) #( 'istajalo' 107 ) #( 'istajale' 107 ) #( 'istajmo' 107 ) #( 'istajao' 107 ) #( 'istajem' 107 )
			     #( 'istaješ' 107 ) #( 'istajat' 107 ) #( 'istajah' 107 ) #( 'istajte' 107 ) #( 'istaje' 107 ) #( 'istaju' 107 )
			     #( 'ostajasmo' 108 ) #( 'ostajaste' 108 ) #( 'ostajahu' 108 ) #( 'ostajati' 108 ) #( 'ostajemo' 108 ) #( 'ostajete'
			        108 ) #( 'ostajaše' 108 ) #( 'ostajali' 108 ) #( 'ostajući' 108 ) #( 'ostajala' 108 ) #( 'ostajalo' 108 )
			     #( 'ostajale' 108 ) #( 'ostajmo' 108 ) #( 'ostajao' 108 ) #( 'ostajem' 108 ) #( 'ostaješ' 108 ) #( 'ostajat' 108 )
			     #( 'ostajah' 108 ) #( 'ostajte' 108 ) #( 'ostaje' 108 ) #( 'ostaju' 108 ) #( 'alama' 104 ) #( 'alima' 104 )
			     #( 'alom' 104 ) #( 'alu' 104 ) #( 'al' 104 ) #( 'ajevima' 109 ) #( 'ajevi' 109 ) #( 'ajeva' 109 ) #( 'ajeve' 109 )
			     #( 'ajama' 109 ) #( 'ajima' 109 ) #( 'aja' 109 ) #( 'aji' 109 ) #( 'astadosmo' 110 ) #( 'astadoste' 110 )
			     #( 'astadoše' 110 ) #( 'astanemo' 110 ) #( 'astademo' 110 ) #( 'astanete' 110 ) #( 'astadete' 110 ) #( 'astanimo'
			        110 ) #( 'astanite' 110 ) #( 'astanila' 110 ) #( 'astavši' 110 ) #( 'astanem' 110 ) #( 'astadem' 110 )
			     #( 'astaneš' 110 ) #( 'astadeš' 110 ) #( 'astadoh' 110 ) #( 'astade' 110 ) #( 'astati' 110 ) #( 'astane' 110 )
			     #( 'astanu' 110 ) #( 'astadu' 110 ) #( 'astala' 110 ) #( 'astali' 110 ) #( 'astalo' 110 ) #( 'astale' 110 )
			     #( 'astat' 110 ) #( 'astao' 110 ) #( 'istadosmo' 111 ) #( 'istadoste' 111 ) #( 'istadoše' 111 ) #( 'istanemo' 111 )
			     #( 'istademo' 111 ) #( 'istanete' 111 ) #( 'istadete' 111 ) #( 'istanimo' 111 ) #( 'istanite' 111 ) #( 'istanila'
			        111 ) #( 'istavši' 111 ) #( 'istanem' 111 ) #( 'istadem' 111 ) #( 'istaneš' 111 ) #( 'istadeš' 111 ) #( 'istadoh'
			        111 ) #( 'istade' 111 ) #( 'istati' 111 ) #( 'istane' 111 ) #( 'istanu' 111 ) #( 'istadu' 111 ) #( 'istala' 111 )
			     #( 'istali' 111 ) #( 'istalo' 111 ) #( 'istale' 111 ) #( 'istat' 111 ) #( 'istao' 111 ) #( 'ostadosmo' 112 )
			     #( 'ostadoste' 112 ) #( 'ostadoše' 112 ) #( 'ostanemo' 112 ) #( 'ostademo' 112 ) #( 'ostanete' 112 ) #( 'ostadete'
			        112 ) #( 'ostanimo' 112 ) #( 'ostanite' 112 ) #( 'ostanila' 112 ) #( 'ostavši' 112 ) #( 'ostanem' 112 )
			     #( 'ostadem' 112 ) #( 'ostaneš' 112 ) #( 'ostadeš' 112 ) #( 'ostadoh' 112 ) #( 'ostade' 112 ) #( 'ostati' 112 )
			     #( 'ostane' 112 ) #( 'ostanu' 112 ) #( 'ostadu' 112 ) #( 'ostala' 112 ) #( 'ostali' 112 ) #( 'ostalo' 112 )
			     #( 'ostale' 112 ) #( 'ostat' 112 ) #( 'ostao' 112 ) #( 'tasmo' 113 ) #( 'taste' 113 ) #( 'tajmo' 113 ) #( 'tajte' 113 )
			     #( 'tavši' 113 ) #( 'tati' 113 ) #( 'tamo' 113 ) #( 'tate' 113 ) #( 'taju' 113 ) #( 'tala' 113 ) #( 'talo' 113 )
			     #( 'tale' 113 ) #( 'tali' 113 ) #( 'tana' 113 ) #( 'tano' 113 ) #( 'tani' 113 ) #( 'tane' 113 ) #( 'tan' 113 )
			     #( 'taj' 113 ) #( 'tao' 113 ) #( 'tam' 113 ) #( 'taš' 113 ) #( 'tat' 113 ) #( 'tah' 113 ) #( 'injasmo' 114 )
			     #( 'injaste' 114 ) #( 'injati' 114 ) #( 'injemo' 114 ) #( 'injete' 114 ) #( 'injali' 114 ) #( 'injala' 114 )
			     #( 'injalo' 114 ) #( 'injale' 114 ) #( 'injaše' 114 ) #( 'injahu' 114 ) #( 'injem' 114 ) #( 'inješ' 114 ) #( 'injat'
			        114 ) #( 'injah' 114 ) #( 'injao' 114 ) #( 'astemo' 115 ) #( 'astete' 115 ) #( 'astimo' 115 ) #( 'astite' 115 )
			     #( 'astući' 115 ) #( 'asteš' 115 ) #( 'asli' 115 ) #( 'asla' 115 ) #( 'aslo' 115 ) #( 'asle' 115 ) #( 'ivši' 116 )
			     #( 'ieći' 116 ) #( 'ismo' 116 ) #( 'imo' 116 ) #( 'ite' 116 ) #( 'iti' 116 ) #( 'ili' 116 ) #( 'ila' 116 ) #( 'ilo' 116 )
			     #( 'ile' 116 ) #( 'im' 116 ) #( 'iš' 116 ) #( 'it' 116 ) #( 'ih' 116 ) #( 'io' 116 ) #( 'ijemo' 116 ) #( 'ijete' 116 )
			     #( 'ijem' 116 ) #( 'iješ' 116 ) #( 'ijmo' 116 ) #( 'ijte' 116 ) #( 'iju' 116 ) #( 'ije' 116 ) #( 'ij' 116 ) #( 'ilu' 116 )
			     #( 'lučujete' 117 ) #( 'lučujući' 117 ) #( 'lučujemo' 117 ) #( 'lučujem' 117 ) #( 'lučuješ' 117 ) #( 'lučismo' 117 )
			     #( 'lučiste' 117 ) #( 'lučujmo' 117 ) #( 'lučujte' 117 ) #( 'lučuje' 117 ) #( 'lučuju' 117 ) #( 'lučiše' 117 )
			     #( 'lučiti' 117 ) #( 'lučimo' 117 ) #( 'lučite' 117 ) #( 'lučila' 117 ) #( 'lučilo' 117 ) #( 'lučili' 117 )
			     #( 'lučile' 117 ) #( 'lučena' 117 ) #( 'lučeno' 117 ) #( 'lučeni' 117 ) #( 'lučene' 117 ) #( 'lučuj' 117 )
			     #( 'lučio' 117 ) #( 'lučen' 117 ) #( 'lučim' 117 ) #( 'lučiš' 117 ) #( 'lučit' 117 ) #( 'lučih' 117 ) #( 'luče' 117 )
			     #( 'luči' 117 ) #( 'jetismo' 118 ) #( 'jetiste' 118 ) #( 'jetiše' 118 ) #( 'jetimo' 118 ) #( 'jetite' 118 )
			     #( 'jetiti' 118 ) #( 'jetili' 118 ) #( 'jetila' 118 ) #( 'jetilo' 118 ) #( 'jetile' 118 ) #( 'jetim' 118 )
			     #( 'jetiš' 118 ) #( 'jetit' 118 ) #( 'jetih' 118 ) #( 'jetio' 118 ) #( 'emo' 119 ) #( 'em' 119 ) #( 'eš' 119 )
			     #( 'elama' 119 ) #( 'el' 119 ) #( 'ilama' 116 ) #( 'ilima' 116 ) #( 'ilom' 116 ) #( 'il' 116 ) #( 'atijega' 120 )
			     #( 'atijemu' 120 ) #( 'atijima' 120 ) #( 'atijeg' 120 ) #( 'atijem' 120 ) #( 'atega' 120 ) #( 'atemu' 120 )
			     #( 'ateg' 120 ) #( 'atem' 120 ) #( 'atijih' 120 ) #( 'atijim' 120 ) #( 'atima' 120 ) #( 'atoga' 120 ) #( 'atome' 120 )
			     #( 'atomu' 120 ) #( 'atiji' 120 ) #( 'atije' 120 ) #( 'atija' 120 ) #( 'atiju' 120 ) #( 'atoj' 120 ) #( 'atog' 120 )
			     #( 'atom' 120 ) #( 'atim' 120 ) #( 'atih' 120 ) #( 'ata' 120 ) #( 'atu' 120 ) #( 'ato' 120 ) #( 'etavši' 70 )
			     #( 'etući' 70 ) #( 'etemo' 70 ) #( 'etimo' 70 ) #( 'etem' 70 ) #( 'eteš' 70 ) #( 'lucujuci' 121 ) #( 'lucujemo' 121 )
			     #( 'lucujete' 121 ) #( 'lucujem' 121 ) #( 'lucujes' 121 ) #( 'lucujmo' 121 ) #( 'lucujte' 121 ) #( 'lucismo' 121 )
			     #( 'luciste' 121 ) #( 'luciti' 121 ) #( 'lucite' 121 ) #( 'lucise' 121 ) #( 'lucuje' 121 ) #( 'lucuju' 121 )
			     #( 'lucila' 121 ) #( 'lucile' 121 ) #( 'lucili' 121 ) #( 'lucilo' 121 ) #( 'lucena' 121 ) #( 'luceni' 121 )
			     #( 'lucene' 121 ) #( 'luceno' 121 ) #( 'lucimo' 121 ) #( 'lucim' 121 ) #( 'lucis' 121 ) #( 'lucih' 121 ) #( 'lucit'
			        121 ) #( 'lucio' 121 ) #( 'lucuj' 121 ) #( 'lucen' 121 ) #( 'luce' 121 ) #( 'luci' 121 ) #( 'snjijima' 122 )
			     #( 'snjijemu' 122 ) #( 'snjijega' 122 ) #( 'snjijim' 122 ) #( 'snjijih' 122 ) #( 'snjijeg' 122 ) #( 'snjijoj' 122 )
			     #( 'snjiji' 122 ) #( 'snjija' 122 ) #( 'snjije' 122 ) #( 'snjiju' 122 ) #( 'snjima' 122 ) #( 'snjemu' 122 )
			     #( 'snjomu' 122 ) #( 'snjome' 122 ) #( 'snjega' 122 ) #( 'snjoga' 122 ) #( 'snjih' 122 ) #( 'snjim' 122 ) #( 'snjem'
			        122 ) #( 'snjom' 122 ) #( 'snjeg' 122 ) #( 'snjog' 122 ) #( 'snjoj' 122 ) #( 'snja' 122 ) #( 'snje' 122 )
			     #( 'snji' 122 ) #( 'snjo' 122 ) #( 'snju' 122 ) #( 'osijima' 123 ) #( 'osijemu' 123 ) #( 'osijega' 123 )
			     #( 'snjijem' 123 ) #( 'osijih' 123 ) #( 'osijim' 123 ) #( 'osijem' 123 ) #( 'osijeg' 123 ) #( 'osijoj' 123 )
			     #( 'osima' 123 ) #( 'osemu' 123 ) #( 'osomu' 123 ) #( 'osome' 123 ) #( 'osega' 123 ) #( 'osoga' 123 ) #( 'osija' 123 )
			     #( 'osije' 123 ) #( 'osiji' 123 ) #( 'osiju' 123 ) #( 'osih' 123 ) #( 'osim' 123 ) #( 'osem' 123 ) #( 'osom' 123 )
			     #( 'oseg' 123 ) #( 'osog' 123 ) #( 'osoj' 123 ) #( 'osa' 123 ) #( 'ose' 123 ) #( 'osi' 123 ) #( 'osu' 123 ) #( 'acismo'
			        124 ) #( 'aciste' 124 ) #( 'acima' 124 ) #( 'acimo' 124 ) #( 'acome' 124 ) #( 'acomu' 124 ) #( 'acite' 124 )
			     #( 'aciti' 124 ) #( 'acise' 124 ) #( 'acila' 124 ) #( 'acile' 124 ) #( 'acili' 124 ) #( 'acilo' 124 ) #( 'acega' 124 )
			     #( 'acene' 124 ) #( 'aceci' 124 ) #( 'aceni' 124 ) #( 'acemu' 124 ) #( 'acena' 124 ) #( 'aceno' 124 ) #( 'acoga' 124 )
			     #( 'acoj' 124 ) #( 'acih' 124 ) #( 'acem' 124 ) #( 'acom' 124 ) #( 'acen' 124 ) #( 'acog' 124 ) #( 'acit' 124 )
			     #( 'acio' 124 ) #( 'aceg' 124 ) #( 'acim' 124 ) #( 'acuh' 124 ) #( 'acis' 124 ) #( 'ace' 124 ) #( 'aca' 124 )
			     #( 'aci' 124 ) #( 'ecome' 125 ) #( 'ecoga' 125 ) #( 'ecemu' 125 ) #( 'ecima' 125 ) #( 'ecega' 125 ) #( 'ecomu' 125 )
			     #( 'ecoj' 125 ) #( 'ecuh' 125 ) #( 'ecom' 125 ) #( 'ecog' 125 ) #( 'eceg' 125 ) #( 'ecih' 125 ) #( 'ecem' 125 )
			     #( 'ecim' 125 ) #( 'eca' 125 ) #( 'ece' 125 ) #( 'ucomu' 126 ) #( 'ucome' 126 ) #( 'ucima' 126 ) #( 'ucoga' 126 )
			     #( 'ucega' 126 ) #( 'ucemu' 126 ) #( 'ucih' 126 ) #( 'ucog' 126 ) #( 'uceg' 126 ) #( 'ucom' 126 ) #( 'ucem' 126 )
			     #( 'ucim' 126 ) #( 'ucuh' 126 ) #( 'ucoj' 126 ) #( 'uca' 126 ) #( 'uce' 126 ) #( 'rosismo' 127 ) #( 'rosivsi' 127 )
			     #( 'rosiste' 127 ) #( 'rositi' 127 ) #( 'rosili' 127 ) #( 'rosise' 127 ) #( 'rosite' 127 ) #( 'rosilo' 127 )
			     #( 'rosimo' 127 ) #( 'rosile' 127 ) #( 'rosila' 127 ) #( 'rosit' 127 ) #( 'rosis' 127 ) #( 'rosio' 127 ) #( 'rosim'
			        127 ) #( 'rosih' 127 ) #( 'acavsi' 128 ) #( 'acaste' 128 ) #( 'acasmo' 128 ) #( 'acaju' 128 ) #( 'acane' 128 )
			     #( 'acate' 128 ) #( 'acali' 128 ) #( 'acani' 128 ) #( 'acati' 128 ) #( 'acale' 128 ) #( 'acahu' 128 ) #( 'acase' 128 )
			     #( 'acano' 128 ) #( 'acamo' 128 ) #( 'acalo' 128 ) #( 'acana' 128 ) #( 'acala' 128 ) #( 'acam' 128 ) #( 'acan' 128 )
			     #( 'acao' 128 ) #( 'acas' 128 ) #( 'acat' 128 ) #( 'acah' 128 ) #( 'jasima' 129 ) #( 'jasama' 129 ) #( 'jasem' 129 )
			     #( 'jasom' 129 ) #( 'jase' 129 ) #( 'jasi' 129 ) #( 'jasa' 129 ) #( 'jasu' 129 ) #( 'tasima' 130 ) #( 'tasama' 130 )
			     #( 'tasem' 130 ) #( 'tasom' 130 ) #( 'tase' 130 ) #( 'tasa' 130 ) #( 'tasu' 130 ) #( 'tasi' 130 ) #( 'gasima' 131 )
			     #( 'gasama' 131 ) #( 'gasem' 131 ) #( 'gasom' 131 ) #( 'gasi' 131 ) #( 'gasu' 131 ) #( 'gase' 131 ) #( 'gasa' 131 )
			     #( 'nasama' 132 ) #( 'nasima' 132 ) #( 'nasem' 132 ) #( 'nasom' 132 ) #( 'nasu' 132 ) #( 'nasi' 132 ) #( 'nase' 132 )
			     #( 'nasa' 132 ) #( 'kasama' 133 ) #( 'kasima' 133 ) #( 'kasom' 133 ) #( 'kasem' 133 ) #( 'kasi' 133 ) #( 'kasu' 133 )
			     #( 'kase' 133 ) #( 'kasa' 133 ) #( 'vasama' 134 ) #( 'vasima' 134 ) #( 'vasom' 134 ) #( 'vasem' 134 ) #( 'vasi' 134 )
			     #( 'vase' 134 ) #( 'vasa' 134 ) #( 'vasu' 134 ) #( 'basama' 135 ) #( 'basima' 135 ) #( 'basom' 135 ) #( 'basem' 135 )
			     #( 'basi' 135 ) #( 'base' 135 ) #( 'basu' 135 ) #( 'basa' 135 ) #( 'astuci' 136 ) #( 'astes' 136 ) #( 'cinima' 137 )
			     #( 'cinome' 137 ) #( 'cinama' 137 ) #( 'cinomu' 137 ) #( 'cinoga' 137 ) #( 'cinom' 137 ) #( 'cinih' 137 ) #( 'cinim'
			        137 ) #( 'cinog' 137 ) #( 'cinoj' 137 ) #( 'cino' 137 ) #( 'cini' 137 ) #( 'cinu' 137 ) #( 'cine' 137 ) #( 'cina'
			        137 ) #( 'astajase' 138 ) #( 'astajuci' 138 ) #( 'astajes' 138 ) #( 'istajase' 139 ) #( 'istajuci' 139 )
			     #( 'istajes' 139 ) #( 'ostajase' 140 ) #( 'ostajuci' 140 ) #( 'ostajes' 140 ) #( 'astadose' 141 ) #( 'astades' 141 )
			     #( 'astanes' 141 ) #( 'astavsi' 141 ) #( 'istadose' 142 ) #( 'istades' 142 ) #( 'istanes' 142 ) #( 'istavsi' 142 )
			     #( 'ostadose' 143 ) #( 'ostades' 143 ) #( 'ostanes' 143 ) #( 'ostavsi' 143 ) #( 'avajuci' 144 ) #( 'avase' 144 )
			     #( 'avas' 144 ) #( 'evajuci' 145 ) #( 'evase' 145 ) #( 'evas' 145 ) #( 'ivajuci' 146 ) #( 'ivase' 146 ) #( 'ivas' 146 )
			     #( 'uvajuci' 147 ) #( 'uvase' 147 ) #( 'uvas' 147 ) #( 'ovase' 148 ) #( 'jetise' 149 ) #( 'jetis' 149 ) #( 'injase'
			        150 ) #( 'injes' 150 ) #( 'istem' 151 ) #( 'esama' 152 ) #( 'esem' 152 ) #( 'esi' 152 ) #( 'etavsi' 153 )
			     #( 'etuci' 153 ) #( 'etes' 153 ) #( 'isama' 154 ) #( 'isem' 154 ) #( 'isi' 154 ) #( 'irajuci' 155 ) #( 'irujuci' 155 )
			     #( 'irujes' 155 ) #( 'iravsi' 155 ) #( 'irase' 155 ) #( 'iras' 155 ) #( 'urajuci' 156 ) #( 'urase' 156 ) #( 'uras' 156 )
			     #( 'ujuci' 157 ) #( 'ujes' 157 ) #( 'nivsi' 158 ) #( 'nis' 158 ) #( 'snega' 159 ) #( 'snemu' 159 ) #( 'snem' 159 )
			     #( 'sneg' 159 ) #( 'tavsi' 160 ) #( 'tas' 160 ) #( 'ajuci' 161 ) #( 'avsi' 161 ) #( 'ase' 161 ) #( 'as' 161 )
			     #( 'ijes' 162 ) #( 'ivsi' 162 ) #( 'ieci' 162 ) #( 'is' 162 ) #( 'es' 163 ) #( 'nuvsi' 164 ) #( 'nuci' 164 )
			     #( 'nes' 164 ) )
]

{ #category : 'routines' }
SnowballSerbianStemmer >> step3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballSerbianStemmer >> step3Among1 [

	^ self
		  among: 8
		  endings:
			  #( #( 'enom' 1 ) #( 'enoj' 1 ) #( 'enog' 1 ) #( 'enim' 1 ) #( 'enih' 1 ) #( 'anoj' 1 ) #( 'anog' 1 ) #( 'anim' 1 )
			     #( 'anih' 1 ) #( 'ost' 1 ) #( 'eno' 1 ) #( 'eni' 1 ) #( 'oga' 1 ) #( 'ima' 1 ) #( 'enu' 1 ) #( 'ena' 1 ) #( 'ama' 1 )
			     #( 'ano' 1 ) #( 'ani' 1 ) #( 'om' 1 ) #( 'og' 1 ) #( 'u' 1 ) #( 'o' 1 ) #( 'i' 1 ) #( 'e' 1 ) #( 'a' 1 ) )
]

{ #category : 'tables' }
SnowballSerbianStemmer >> v [

	^ self grouping: 1 characters: 'aeiou'
]
