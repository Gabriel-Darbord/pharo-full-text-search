"
I am the algorithm `armenian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'armenian') stem: 'եղջյուրավոր'. ""'եղջյուր'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/armenian.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballArmenianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p2',
		'pV'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballArmenianStemmer class >> languageCodes [

	^ #( 'armenian' 'hy' 'hye' 'arm' )
]

{ #category : 'accessing' }
SnowballArmenianStemmer class >> tableCount [

	^ 5
]

{ #category : 'routines' }
SnowballArmenianStemmer >> adjective [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self adjectiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballArmenianStemmer >> adjectiveAmong1 [

	^ self
		  among: 2
		  endings:
			  #( #( 'բար' 1 ) #( 'պես' 1 ) #( 'որէն' 1 ) #( 'ովին' 1 ) #( 'ակի' 1 ) #( 'լայն' 1 ) #( 'րորդ' 1 ) #( 'երորդ' 1 )
			     #( 'ական' 1 ) #( 'ալի' 1 ) #( 'կոտ' 1 ) #( 'եկեն' 1 ) #( 'որակ' 1 ) #( 'եղ' 1 ) #( 'վուն' 1 ) #( 'երեն' 1 ) #( 'արան'
			        1 ) #( 'են' 1 ) #( 'ավետ' 1 ) #( 'գին' 1 ) #( 'իվ' 1 ) #( 'ատ' 1 ) #( 'ին' 1 ) )
]

{ #category : 'routines' }
SnowballArmenianStemmer >> ending [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self endingAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r2 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballArmenianStemmer >> endingAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'ները' 1 ) #( 'ներն' 1 ) #( 'ների' 1 ) #( 'ներդ' 1 ) #( 'երից' 1 ) #( 'ներից' 1 ) #( 'երի' 1 ) #( 'երդ' 1 )
			     #( 'երն' 1 ) #( 'երը' 1 ) #( 'ներին' 1 ) #( 'ությանն' 1 ) #( 'ությանը' 1 ) #( 'ությանս' 1 ) #( 'ությանդ' 1 )
			     #( 'ության' 1 ) #( 'երին' 1 ) #( 'ին' 1 ) #( 'սա' 1 ) #( 'ոջ' 1 ) #( 'ից' 1 ) #( 'երով' 1 ) #( 'ներով' 1 ) #( 'երում'
			        1 ) #( 'ներում' 1 ) #( 'ուն' 1 ) #( 'ուդ' 1 ) #( 'վանս' 1 ) #( 'վանը' 1 ) #( 'վանդ' 1 ) #( 'անը' 1 ) #( 'անդ' 1 )
			     #( 'վան' 1 ) #( 'ոջը' 1 ) #( 'ոջս' 1 ) #( 'ոջդ' 1 ) #( 'ոց' 1 ) #( 'ուց' 1 ) #( 'ոջից' 1 ) #( 'ցից' 1 ) #( 'վից' 1 )
			     #( 'վի' 1 ) #( 'վով' 1 ) #( 'ով' 1 ) #( 'անով' 1 ) #( 'անում' 1 ) #( 'վանից' 1 ) #( 'ամբ' 1 ) #( 'ան' 1 ) #( 'ներ' 1 )
			     #( 'եր' 1 ) #( 'վա' 1 ) #( 'ը' 1 ) #( 'ն' 1 ) #( 'դ' 1 ) #( 'ց' 1 ) #( 'ի' 1 ) )
]

{ #category : 'initialization' }
SnowballArmenianStemmer >> initialize [

	super initialize.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballArmenianStemmer >> markRegions [

	| cursor1 |
	pV := limit.
	p2 := limit.
	cursor1 := cursor.
	(self goPastIn: self v) and: [
			pV := cursor.
			(self goPastNotIn: self v) and: [
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballArmenianStemmer >> noun [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self nounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballArmenianStemmer >> nounAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'ածո' 1 ) #( 'անակ' 1 ) #( 'անօց' 1 ) #( 'արան' 1 ) #( 'արք' 1 ) #( 'պան' 1 ) #( 'ստան' 1 ) #( 'եղէն' 1 ) #( 'ենք'
			        1 ) #( 'իկ' 1 ) #( 'իչ' 1 ) #( 'իք' 1 ) #( 'մունք' 1 ) #( 'յակ' 1 ) #( 'յուն' 1 ) #( 'ոնք' 1 ) #( 'որդ' 1 )
			     #( 'ոց' 1 ) #( 'չեք' 1 ) #( 'վածք' 1 ) #( 'վոր' 1 ) #( 'ավոր' 1 ) #( 'ություն' 1 ) #( 'ուկ' 1 ) #( 'ուհի' 1 )
			     #( 'ույթ' 1 ) #( 'ույք' 1 ) #( 'ուստ' 1 ) #( 'ուս' 1 ) #( 'ցի' 1 ) #( 'ալիք' 1 ) #( 'անիք' 1 ) #( 'իլ' 1 ) #( 'իչք' 1 )
			     #( 'ունք' 1 ) #( 'գար' 1 ) #( 'ու' 1 ) #( 'ակ' 1 ) #( 'ան' 1 ) #( 'ք' 1 ) )
]

{ #category : 'routines' }
SnowballArmenianStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballArmenianStemmer >> stem [

	| cursor1 cursor2 limit1 found1 cursor3 cursor4 cursor5 cursor6 |
	cursor1 := cursor.
	self markRegions.
	cursor := cursor1.
	limitBackward := cursor.
	cursor := limit.
	cursor2 := limit - cursor.
	^ (((self moveBackTo: pV) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor2.
			    true ]) and: [
			   cursor3 := limit - cursor.
			   self ending.
			   cursor := limit - cursor3.
			   cursor4 := limit - cursor.
			   self verb.
			   cursor := limit - cursor4.
			   cursor5 := limit - cursor.
			   self adjective.
			   cursor := limit - cursor5.
			   cursor6 := limit - cursor.
			   self noun.
			   cursor := limit - cursor6.
			   found1 := true.
			   limitBackward := limit1.
			   found1 ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'tables' }
SnowballArmenianStemmer >> v [

	^ self grouping: 1 characters: 'աէիօւեոը'
]

{ #category : 'routines' }
SnowballArmenianStemmer >> verb [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self verbAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballArmenianStemmer >> verbAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'ում' 1 ) #( 'վում' 1 ) #( 'ալու' 1 ) #( 'ելու' 1 ) #( 'վել' 1 ) #( 'անալ' 1 ) #( 'ելուց' 1 ) #( 'ալուց' 1 )
			     #( 'ըալ' 1 ) #( 'ըել' 1 ) #( 'ալով' 1 ) #( 'ելով' 1 ) #( 'ալիս' 1 ) #( 'ելիս' 1 ) #( 'ենալ' 1 ) #( 'ացնալ' 1 )
			     #( 'եցնել' 1 ) #( 'ցնել' 1 ) #( 'նել' 1 ) #( 'ատել' 1 ) #( 'ոտել' 1 ) #( 'կոտել' 1 ) #( 'տել' 1 ) #( 'ված' 1 )
			     #( 'եցվել' 1 ) #( 'ացվել' 1 ) #( 'եցիր' 1 ) #( 'ացիր' 1 ) #( 'եցինք' 1 ) #( 'ացինք' 1 ) #( 'վեցիր' 1 ) #( 'վեցինք'
			        1 ) #( 'վեցիք' 1 ) #( 'վեցին' 1 ) #( 'ացրիր' 1 ) #( 'ացրեց' 1 ) #( 'ացրինք' 1 ) #( 'ացրիք' 1 ) #( 'ացրին' 1 )
			     #( 'եցիք' 1 ) #( 'ացիք' 1 ) #( 'եցին' 1 ) #( 'ացին' 1 ) #( 'ացար' 1 ) #( 'ացավ' 1 ) #( 'ացանք' 1 ) #( 'ացաք' 1 )
			     #( 'ացան' 1 ) #( 'վեցի' 1 ) #( 'ացրի' 1 ) #( 'եցար' 1 ) #( 'եցավ' 1 ) #( 'ցանք' 1 ) #( 'ցաք' 1 ) #( 'ցան' 1 ) #( 'ացա'
			        1 ) #( 'ացի' 1 ) #( 'եցա' 1 ) #( 'չել' 1 ) #( 'եցի' 1 ) #( 'ար' 1 ) #( 'ավ' 1 ) #( 'անք' 1 ) #( 'աք' 1 ) #( 'ան' 1 )
			     #( 'ալ' 1 ) #( 'ել' 1 ) #( 'եց' 1 ) #( 'աց' 1 ) #( 'վե' 1 ) #( 'ա' 1 ) )
]
