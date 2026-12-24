"
I am the algorithm `sesotho` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'sesotho') stem: 'bolaileng'. ""'bolail'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/sesotho.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballSesothoStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'pV'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballSesothoStemmer class >> languageCodes [

	^ #( 'sesotho' 'st' 'sot' )
]

{ #category : 'accessing' }
SnowballSesothoStemmer class >> stopWords [

	^ #( 'a' 'ba' 'bao' 'be' 'bo' 'bona' 'e' 'ea' 'empa' 'ena' 'eo' 'eona' 'esita' 'feela' 'ha' 'haeba' 'hape' 'ho' 'hobane' 'hona'
	     'hore' 'jwale' 'ka' 'kahoo' 'kamora' 'kapa' 'ke' 'la' 'le' 'li' 'lona' 'ma' 'me' 'mme' 'mo' 'na' 'ne' 'ntle' 'o' 'oa' 'pele'
	     're' 'rona' 'sa' 'se' 'seo' 'teng' 'tsa' 'tseo' 'wa' 'ya' 'yeo' 'yona' )
]

{ #category : 'accessing' }
SnowballSesothoStemmer class >> tableCount [

	^ 4
]

{ #category : 'initialization' }
SnowballSesothoStemmer >> initialize [

	super initialize.
	pV := 0
]

{ #category : 'routines' }
SnowballSesothoStemmer >> markRegions [

	| cursor1 cursor2 cursor3 |
	cursor1 := cursor.
	^ (((self goPastIn: self v) and: [
			    pV := cursor.
			    true ]) and: [
			   cursor := cursor1.
			   true ]) and: [
			  cursor2 := cursor.
			  ((self hop: 2) and: [
					   cursor3 := cursor.
					   cursor > pV and: [
							   pV := cursor.
							   true ].
					   cursor := cursor3.
					   true ]) and: [
					  cursor := cursor2.
					  true ] ]
]

{ #category : 'routines' }
SnowballSesothoStemmer >> removeNominalSuffixes [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: pV) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among1 := self findBack: self removeNominalSuffixesAmong1.
			  found1 := among1 > 0 and: [
					            sliceStart := cursor.
					            self replaceSlice: ''.
					            true ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballSesothoStemmer >> removeNominalSuffixesAmong1 [

	^ self among: 4 endings: #( #( 'nyana' 1 ) #( 'ana' 1 ) #( 'ano' 1 ) #( 'oa' 1 ) #( 'i' 1 ) )
]

{ #category : 'routines' }
SnowballSesothoStemmer >> removeNounPrefixes [

	| among1 cursor1 cursor2 |
	sliceStart := cursor.
	among1 := self find: self removeNounPrefixesAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  cursor1 := cursor.
			  ((self next and: [
					    cursor2 := cursor.
					    (cursor >= limit) not and: [
							    cursor := cursor2.
							    true ] ]) and: [
					   cursor := cursor1.
					   true ]) and: [
					  (self goPastIn: self v) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballSesothoStemmer >> removeNounPrefixesAmong1 [

	^ self among: 2 strings: #( #( 'mo' 1 ) #( 'ba' 1 ) #( 'me' 1 ) #( 'le' 1 ) #( 'ma' 1 ) #( 'se' 1 ) #( 'boi' 1 ) #( 'li' 1 ) )
]

{ #category : 'routines' }
SnowballSesothoStemmer >> removeVerbSuffixes [

	| cursor1 limit1 found1 among1 |
	cursor1 := limit - cursor.
	^ ((self moveBackTo: pV) and: [
			   limit1 := limitBackward.
			   limitBackward := cursor.
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among1 := self findBack: self removeVerbSuffixesAmong1.
			  found1 := among1 > 0 and: [
					            sliceStart := cursor.
					            self replaceSlice: ''.
					            true ].
			  limitBackward := limit1.
			  found1 ]
]

{ #category : 'tables' }
SnowballSesothoStemmer >> removeVerbSuffixesAmong1 [

	^ self
		  among: 3
		  endings:
		  #( #( 'ile' 1 ) #( 'isa' 1 ) #( 'etse' 1 ) #( 'ela' 1 ) #( 'ang' 1 ) #( 'ong' 1 ) #( 'eng' 1 ) #( 'wa' 1 ) #( 'a' 1 ) )
]

{ #category : 'routines' }
SnowballSesothoStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	^ self markRegions and: [
			  limitBackward := cursor.
			  cursor := limit.
			  cursor1 := limit - cursor.
			  self removeNominalSuffixes.
			  cursor := limit - cursor1.
			  cursor2 := limit - cursor.
			  self removeVerbSuffixes.
			  cursor := limit - cursor2.
			  cursor := limitBackward.
			  cursor3 := cursor.
			  self removeNounPrefixes.
			  cursor := cursor3.
			  true ]
]

{ #category : 'tables' }
SnowballSesothoStemmer >> v [

	^ self grouping: 1 characters: 'aeiou'
]
