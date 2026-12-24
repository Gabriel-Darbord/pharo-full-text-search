"
I am the algorithm `nepali` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'nepali') stem: 'नेपालको'. ""'नेपाल'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/nepali.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballNepaliStemmer',
	#superclass : 'SnowballStemmer',
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballNepaliStemmer class >> languageCodes [

	^ #( 'nepali' 'ne' 'nep' )
]

{ #category : 'accessing' }
SnowballNepaliStemmer class >> tableCount [

	^ 3
]

{ #category : 'initialization' }
SnowballNepaliStemmer >> initialize [

	super initialize
]

{ #category : 'routines' }
SnowballNepaliStemmer >> removeCategory1 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self removeCategory1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 ~= 2 or: [
					  cursor1 := limit - cursor.
					  (self readBack: 'ए') or: [
							  cursor := limit - cursor1.
							  (self readBack: 'े') or: [
									  cursor := limit - cursor1.
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballNepaliStemmer >> removeCategory1Among1 [

	^ self
		  among: 1
		  endings:
			  #( #( 'मार्फत' 1 ) #( 'द्वारा' 1 ) #( 'सँगै' 1 ) #( 'संग' 1 ) #( 'सँग' 1 ) #( 'लाइ' 1 ) #( 'लाई' 1 ) #( 'पछि' 1 )
			     #( 'ले' 1 ) #( 'रत' 1 ) #( 'मै' 1 ) #( 'मा' 1 ) #( 'को' 2 ) #( 'का' 2 ) #( 'कि' 2 ) #( 'की' 2 ) #( 'कै' 2 ) )
]

{ #category : 'routines' }
SnowballNepaliStemmer >> removeCategory2 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self removeCategory2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor1 := limit - cursor.
					   ((self readBack: 'यौ') or: [
							    cursor := limit - cursor1.
							    (self readBack: 'छौ') or: [
									    cursor := limit - cursor1.
									    (self readBack: 'नौ') or: [
											    cursor := limit - cursor1.
											    self readBack: 'थे' ] ] ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  (self readBack: 'त्र') and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballNepaliStemmer >> removeCategory2Among1 [

	^ self among: 2 endings: #( #( 'ँ' 1 ) #( 'ं' 1 ) #( 'ै' 2 ) )
]

{ #category : 'routines' }
SnowballNepaliStemmer >> removeCategory3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self removeCategory3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballNepaliStemmer >> removeCategory3Among1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'थिइस्' 1 ) #( 'हुनेछ' 1 ) #( 'हुन्छ' 1 ) #( 'नेछस्' 1 ) #( 'नेछन्' 1 ) #( 'इएकी' 1 ) #( 'इएका' 1 ) #( 'इएको' 1 )
			     #( 'िएकी' 1 ) #( 'िएका' 1 ) #( 'िएको' 1 ) #( 'इछन्' 1 ) #( 'िछन्' 1 ) #( 'इछस्' 1 ) #( 'िछस्' 1 ) #( 'एछन्' 1 )
			     #( 'ेछन्' 1 ) #( 'एछस्' 1 ) #( 'ेछस्' 1 ) #( 'छिन्' 1 ) #( 'छेस्' 1 ) #( 'छ्यौ' 1 ) #( 'थिन्' 1 ) #( 'थियो' 1 )
			     #( 'थियौ' 1 ) #( 'थिस्' 1 ) #( 'थ्यो' 1 ) #( 'थ्यौ' 1 ) #( 'दियो' 1 ) #( 'देखि' 1 ) #( 'देखी' 1 ) #( 'लान्' 1 )
			     #( 'माथि' 1 ) #( 'नेकै' 1 ) #( 'नेका' 1 ) #( 'नेको' 1 ) #( 'नेछौ' 1 ) #( 'होस्' 1 ) #( 'इन्छ' 1 ) #( 'िन्छ' 1 )
			     #( 'नेछु' 1 ) #( 'इछौ' 1 ) #( 'िछौ' 1 ) #( 'इस्' 1 ) #( 'िस्' 1 ) #( 'ियो' 1 ) #( 'इयो' 1 ) #( 'एका' 1 ) #( 'ेका' 1 )
			     #( 'एकी' 1 ) #( 'ेकी' 1 ) #( 'एकै' 1 ) #( 'ेकै' 1 ) #( 'एको' 1 ) #( 'ेको' 1 ) #( 'एछु' 1 ) #( 'ेछु' 1 ) #( 'एछौ' 1 )
			     #( 'ेछौ' 1 ) #( 'छन्' 1 ) #( 'छस्' 1 ) #( 'थिए' 1 ) #( 'पर्' 1 ) #( 'भयो' 1 ) #( 'हरु' 1 ) #( 'हरू' 1 ) #( 'िदा' 1 )
			     #( 'इदा' 1 ) #( 'िदो' 1 ) #( 'इदो' 1 ) #( 'िदै' 1 ) #( 'इदै' 1 ) #( 'नेछ' 1 ) #( 'इछ' 1 ) #( 'िछ' 1 ) #( 'एछ' 1 )
			     #( 'ेछ' 1 ) #( 'छु' 1 ) #( 'छे' 1 ) #( 'छौ' 1 ) #( 'थी' 1 ) #( 'थे' 1 ) #( 'दा' 1 ) #( 'दी' 1 ) #( 'दै' 1 ) #( 'दो' 1 )
			     #( 'नु' 1 ) #( 'ने' 1 ) #( 'यो' 1 ) #( 'यौ' 1 ) #( 'छ' 1 ) )
]

{ #category : 'routines' }
SnowballNepaliStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	limitBackward := cursor.
	cursor := limit.
	cursor1 := limit - cursor.
	self removeCategory1.
	cursor := limit - cursor1.
	[
		cursor2 := limit - cursor.
		cursor3 := limit - cursor.
		self removeCategory2.
		cursor := limit - cursor3.
		self removeCategory3 ] whileTrue.
	cursor := limit - cursor2.
	cursor := limitBackward.
	^ true
]
