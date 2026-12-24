"
I am the algorithm `swedish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'swedish') stem: 'egypterna'. ""'egypt'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/swedish.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballSwedishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'x'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballSwedishStemmer class >> languageCodes [

	^ #( 'swedish' 'sv' 'swe' )
]

{ #category : 'accessing' }
SnowballSwedishStemmer class >> stopWords [

	^ #( 'alla' 'allt' 'att' 'av' 'blev' 'bli' 'blir' 'blivit' 'de' 'dem' 'den' 'denna' 'deras' 'dess' 'dessa' 'det' 'detta' 'dig'
	     'din' 'dina' 'ditt' 'du' 'där' 'då' 'efter' 'ej' 'eller' 'en' 'er' 'era' 'ert' 'ett' 'från' 'för' 'ha' 'hade' 'han' 'hans'
	     'har' 'henne' 'hennes' 'hon' 'honom' 'hur' 'här' 'i' 'icke' 'ingen' 'inom' 'inte' 'jag' 'ju' 'kan' 'kunde' 'man' 'med' 'mellan'
	     'men' 'mig' 'min' 'mina' 'mitt' 'mot' 'mycket' 'ni' 'nu' 'när' 'någon' 'något' 'några' 'och' 'om' 'oss' 'på' 'samma' 'sedan'
	     'sig' 'sin' 'sina' 'sitt' 'själv' 'skulle' 'som' 'så' 'sådan' 'sådana' 'sådant' 'till' 'under' 'upp' 'ut' 'utan' 'vad' 'var'
	     'vara' 'varför' 'varit' 'varje' 'vars' 'vart' 'vem' 'vi' 'vid' 'vilka' 'vilkas' 'vilken' 'vilket' 'vår' 'våra' 'vårt' 'än'
	     'är' 'åt' 'över' )
]

{ #category : 'accessing' }
SnowballSwedishStemmer class >> tableCount [

	^ 7
]

{ #category : 'routines' }
SnowballSwedishStemmer >> consonantPair [

	| cursor1 limit1 found1 among1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: p1) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  among1 := self findBack: self consonantPairAmong1.
			  found1 := among1 > 0 and: [
					            cursor := limit - cursor2.
					            sliceEnd := cursor.
					            self back and: [
							            sliceStart := cursor.
							            self replaceSlice: ''.
							            true ] ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballSwedishStemmer >> consonantPairAmong1 [

	^ self among: 6 endings: #( #( 'dd' 1 ) #( 'gd' 1 ) #( 'nn' 1 ) #( 'dt' 1 ) #( 'gt' 1 ) #( 'kt' 1 ) #( 'tt' 1 ) )
]

{ #category : 'routines' }
SnowballSwedishStemmer >> etCondition [

	| cursor1 cursor2 among1 cursor3 |
	cursor3 := limit - cursor.
	^ ((self readBackNotIn: self v) and: [
			   (self readBackIn: self v) and: [
					   cursor1 := limit - cursor.
					   (cursor <= limitBackward) not and: [
							   cursor := limit - cursor1.
							   true ] ] ]) and: [
			  cursor := limit - cursor3.
			  cursor2 := limit - cursor.
			  among1 := self findBack: self etConditionAmong1.
			  (among1 > 0) not and: [
					  cursor := limit - cursor2.
					  true ] ]
]

{ #category : 'tables' }
SnowballSwedishStemmer >> etConditionAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'h' 1 ) #( 'iet' 1 ) #( 'uit' 1 ) #( 'fab' 1 ) #( 'cit' 1 ) #( 'dit' 1 ) #( 'alit' 1 ) #( 'ilit' 1 ) #( 'mit' 1 )
			     #( 'nit' 1 ) #( 'pit' 1 ) #( 'rit' 1 ) #( 'sit' 1 ) #( 'tit' 1 ) #( 'ivit' 1 ) #( 'kvit' 1 ) #( 'xit' 1 ) #( 'kom' 1 )
			     #( 'rak' 1 ) #( 'pak' 1 ) #( 'stak' 1 ) )
]

{ #category : 'initialization' }
SnowballSwedishStemmer >> initialize [

	super initialize.
	p1 := 0.
	x := 0
]

{ #category : 'routines' }
SnowballSwedishStemmer >> mainSuffix [

	| cursor1 limit1 found1 among1 cursor2 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self mainSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  (among1 ~= 2 or: [
					   cursor2 := limit - cursor.
					   (((self readBack: 'et') and: [
							     self etCondition and: [
									     sliceStart := cursor.
									     true ] ]) or: [
							    cursor := limit - cursor2.
							    self readBackIn: self sEnding ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 3 or: [
							  self etCondition and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballSwedishStemmer >> mainSuffixAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'a' 1 ) #( 'arna' 1 ) #( 'erna' 1 ) #( 'heterna' 1 ) #( 'orna' 1 ) #( 'ad' 1 ) #( 'e' 1 ) #( 'ade' 1 ) #( 'ande' 1 )
			     #( 'arne' 1 ) #( 'are' 1 ) #( 'aste' 1 ) #( 'en' 1 ) #( 'anden' 1 ) #( 'aren' 1 ) #( 'heten' 1 ) #( 'ern' 1 ) #( 'ar' 1 )
			     #( 'er' 1 ) #( 'heter' 1 ) #( 'or' 1 ) #( 'as' 1 ) #( 'arnas' 1 ) #( 'ernas' 1 ) #( 'ornas' 1 ) #( 'es' 1 ) #( 'ades'
			        1 ) #( 'andes' 1 ) #( 'ens' 1 ) #( 'arens' 1 ) #( 'hetens' 1 ) #( 'erns' 1 ) #( 'at' 1 ) #( 'andet' 1 ) #( 'het' 1 )
			     #( 'ast' 1 ) #( 's' 2 ) #( 'et' 3 ) )
]

{ #category : 'routines' }
SnowballSwedishStemmer >> markRegions [

	| cursor1 cursor2 |
	p1 := limit.
	cursor1 := cursor.
	^ (((self hop: 3) and: [
			    x := cursor.
			    true ]) and: [
			   cursor := cursor1.
			   true ]) and: [
			  (self goPastIn: self v) and: [
					  (self goPastNotIn: self v) and: [
							  p1 := cursor.
							  cursor2 := cursor.
							  (p1 < x and: [
									   p1 := x.
									   true ]) or: [
									  cursor := cursor2.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballSwedishStemmer >> ostEnding [

	^ self grouping: 3 characters: 'iklnprtuv'
]

{ #category : 'routines' }
SnowballSwedishStemmer >> otherSuffix [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self otherSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  (among1 ~= 2 or: [
					   (self readBackIn: self ostEnding) and: [
							   self replaceSlice: 'ös'.
							   true ] ]) and: [
					  among1 = 3 ifTrue: [ self replaceSlice: 'full' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballSwedishStemmer >> otherSuffixAmong1 [

	^ self among: 7 endings: #( #( 'lig' 1 ) #( 'ig' 1 ) #( 'els' 1 ) #( 'öst' 2 ) #( 'fullt' 3 ) )
]

{ #category : 'tables' }
SnowballSwedishStemmer >> sEnding [

	^ self grouping: 2 characters: 'bcdfghjklmnoprtvy'
]

{ #category : 'routines' }
SnowballSwedishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	cursor2 := limit - cursor.
	self mainSuffix.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	self consonantPair.
	cursor := limit - cursor3.
	cursor4 := limit - cursor.
	self otherSuffix.
	cursor := limit - cursor4.
	cursor := limitBackward.
	^ true
]

{ #category : 'tables' }
SnowballSwedishStemmer >> v [

	^ self grouping: 1 characters: 'aeiouyäåö'
]
