"
I am the algorithm `norwegian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'norwegian') stem: 'drøftingen'. ""'drøfting'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/norwegian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballNorwegianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballNorwegianStemmer class >> languageCodes [

	^ #( 'norwegian' 'no' 'nor' )
]

{ #category : 'accessing' }
SnowballNorwegianStemmer class >> stopWords [

	^ #( 'alle' 'at' 'av' 'bare' 'begge' 'ble' 'blei' 'bli' 'blir' 'blitt' 'både' 'båe' 'da' 'de' 'deg' 'dei' 'deim' 'deira' 'deires'
	     'dem' 'den' 'denne' 'der' 'dere' 'deres' 'det' 'dette' 'di' 'din' 'disse' 'ditt' 'du' 'dykk' 'dykkar' 'då' 'eg' 'ein' 'eit'
	     'eitt' 'eller' 'elles' 'en' 'enn' 'er' 'et' 'ett' 'etter' 'for' 'fordi' 'fra' 'før' 'ha' 'hadde' 'han' 'hans' 'har' 'hennar'
	     'henne' 'hennes' 'her' 'hjå' 'ho' 'hoe' 'honom' 'hoss' 'hossen' 'hun' 'hva' 'hvem' 'hver' 'hvilke' 'hvilken' 'hvis' 'hvor'
	     'hvordan' 'hvorfor' 'i' 'ikke' 'ikkje' 'ingen' 'ingi' 'inkje' 'inn' 'inni' 'ja' 'jeg' 'kan' 'kom' 'korleis' 'korso' 'kun'
	     'kunne' 'kva' 'kvar' 'kvarhelst' 'kven' 'kvi' 'kvifor' 'man' 'mange' 'me' 'med' 'medan' 'meg' 'meget' 'mellom' 'men' 'mi'
	     'min' 'mine' 'mitt' 'mot' 'mykje' 'ned' 'no' 'noe' 'noen' 'noka' 'noko' 'nokon' 'nokor' 'nokre' 'nå' 'når' 'og' 'også'
	     'om' 'opp' 'oss' 'over' 'på' 'samme' 'seg' 'selv' 'si' 'sia' 'sidan' 'siden' 'sin' 'sine' 'sitt' 'sjøl' 'skal' 'skulle'
	     'slik' 'so' 'som' 'somme' 'somt' 'så' 'sånn' 'til' 'um' 'upp' 'ut' 'uten' 'var' 'vart' 'varte' 'ved' 'vere' 'verte' 'vi'
	     'vil' 'ville' 'vore' 'vors' 'vort' 'vår' 'være' 'vært' 'å' )
]

{ #category : 'accessing' }
SnowballNorwegianStemmer class >> tableCount [

	^ 6
]

{ #category : 'routines' }
SnowballNorwegianStemmer >> consonantPair [

	| cursor1 cursor2 limit1 found1 among1 |
	cursor1 := limit - cursor.
	cursor2 := limit - cursor.
	^ ((((self moveBackTo: p1) and: [
			     limit1 := limitBackward.
			     limitBackward := cursor.
			     cursor := limit - cursor2.
			     true ]) and: [
			    sliceEnd := cursor.
			    among1 := self findBack: self consonantPairAmong1.
			    found1 := among1 > 0 and: [
					              sliceStart := cursor.
					              true ].
			    limitBackward := limit1.
			    found1 ]) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  self back and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> consonantPairAmong1 [

	^ self among: 5 endings: #( #( 'dt' 1 ) #( 'vt' 1 ) )
]

{ #category : 'initialization' }
SnowballNorwegianStemmer >> initialize [

	super initialize.
	p1 := 0
]

{ #category : 'routines' }
SnowballNorwegianStemmer >> mainSuffix [

	| cursor1 limit1 found1 among1 among2 cursor2 cursor3 |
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
					   among2 := self findBack: self mainSuffixAmong2.
					   among2 > 0 and: [
							   among2 = 2 ifTrue: [ self replaceSlice: '' ].
							   true ] ]) and: [
					  (among1 ~= 3 or: [
							   cursor3 := limit - cursor.
							   ((self readBackIn: self sEnding) or: [
									    cursor := limit - cursor3.
									    ((self readBack: 'r') and: [
											     cursor2 := limit - cursor.
											     (self readBack: 'e') not and: [
													     cursor := limit - cursor2.
													     true ] ]) or: [
											    cursor := limit - cursor3.
											    (self readBack: 'k') and: [ self readBackNotIn: self v ] ] ]) and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 = 4 ifTrue: [ self replaceSlice: 'er' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> mainSuffixAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'a' 1 ) #( 'e' 1 ) #( 'ede' 1 ) #( 'ande' 1 ) #( 'ende' 1 ) #( 'ane' 1 ) #( 'ene' 1 ) #( 'hetene' 1 ) #( 'en' 1 )
			     #( 'heten' 1 ) #( 'ar' 1 ) #( 'er' 1 ) #( 'heter' 1 ) #( 'as' 1 ) #( 'es' 1 ) #( 'edes' 1 ) #( 'endes' 1 ) #( 'enes'
			        1 ) #( 'hetenes' 1 ) #( 'ens' 1 ) #( 'hetens' 1 ) #( 'ets' 1 ) #( 'et' 1 ) #( 'het' 1 ) #( 'ast' 1 ) #( 'ers' 2 )
			     #( 's' 3 ) #( 'erte' 4 ) #( 'ert' 4 ) )
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> mainSuffixAmong2 [

	^ self
		  among: 3
		  endings:
			  #( #( 'amm' 1 ) #( 'ast' 1 ) #( 'ind' 1 ) #( 'kap' 1 ) #( 'kk' 1 ) #( 'lt' 1 ) #( 'nk' 1 ) #( 'omm' 1 ) #( 'pp' 1 )
			     #( 'v' 1 ) #( 'øst' 1 ) #( 'giv' 2 ) #( 'hav' 2 ) #( 'skap' 2 ) #( '' 2 ) )
]

{ #category : 'routines' }
SnowballNorwegianStemmer >> markRegions [

	| cursor1 cursor2 found1 cursor3 cursor4 cursor5 |
	p1 := limit.
	cursor1 := cursor.
	cursor3 := cursor.
	[
		cursor2 := cursor.
		(found1 := self read: '''') or: [
				cursor := cursor2.
				cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
	(found1 or: [
			 cursor := cursor3.
			 (self goPastIn: self v) and: [ self goPastNotIn: self v ] ]) and: [
			p1 := cursor.
			true ].
	cursor := cursor1.
	cursor4 := cursor.
	^ ((self hop: 3) and: [
			   cursor5 := cursor.
			   p1 < cursor and: [
					   p1 := cursor.
					   true ].
			   cursor := cursor5.
			   true ]) and: [
			  cursor := cursor4.
			  true ]
]

{ #category : 'routines' }
SnowballNorwegianStemmer >> otherSuffix [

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
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> otherSuffixAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'leg' 1 ) #( 'eleg' 1 ) #( 'ig' 1 ) #( 'eig' 1 ) #( 'lig' 1 ) #( 'elig' 1 ) #( 'els' 1 ) #( 'lov' 1 ) #( 'elov' 1 )
			     #( 'slov' 1 ) #( 'hetslov' 1 ) )
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> sEnding [

	^ self grouping: 2 characters: 'bcdfghjlmnoptvyz'
]

{ #category : 'routines' }
SnowballNorwegianStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	^ self markRegions and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  self mainSuffix.
			  cursor := limit - cursor1.
			  cursor2 := limit - cursor.
			  self consonantPair.
			  cursor := limit - cursor2.
			  cursor3 := limit - cursor.
			  self otherSuffix.
			  cursor := limit - cursor3.
			  sliceEnd := cursor.
			  ((self readBack: '''') and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   true ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'tables' }
SnowballNorwegianStemmer >> v [

	^ self grouping: 1 characters: 'aeêioòóôuyæåø'
]
