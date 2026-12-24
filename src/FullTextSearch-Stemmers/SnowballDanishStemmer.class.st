"
I am the algorithm `danish` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'danish') stem: 'græshoppen'. ""'græshop'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/danish.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballDanishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'ch',
		'p1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballDanishStemmer class >> languageCodes [

	^ #( 'danish' 'da' 'dan' )
]

{ #category : 'accessing' }
SnowballDanishStemmer class >> stopWords [

	^ #( 'ad' 'af' 'alle' 'alt' 'anden' 'at' 'blev' 'blive' 'bliver' 'da' 'de' 'dem' 'den' 'denne' 'der' 'deres' 'det' 'dette'
	     'dig' 'din' 'disse' 'dog' 'du' 'efter' 'eller' 'en' 'end' 'er' 'et' 'for' 'fra' 'ham' 'han' 'hans' 'har' 'havde' 'have'
	     'hende' 'hendes' 'her' 'hos' 'hun' 'hvad' 'hvis' 'hvor' 'i' 'ikke' 'ind' 'jeg' 'jer' 'jo' 'kunne' 'man' 'mange' 'med' 'meget'
	     'men' 'mig' 'min' 'mine' 'mit' 'mod' 'ned' 'noget' 'nogle' 'nu' 'når' 'og' 'også' 'om' 'op' 'os' 'over' 'på' 'selv' 'sig'
	     'sin' 'sine' 'sit' 'skal' 'skulle' 'som' 'sådan' 'thi' 'til' 'ud' 'under' 'var' 'vi' 'vil' 'ville' 'vor' 'være' 'været' )
]

{ #category : 'accessing' }
SnowballDanishStemmer class >> tableCount [

	^ 6
]

{ #category : 'routines' }
SnowballDanishStemmer >> consonantPair [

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
SnowballDanishStemmer >> consonantPairAmong1 [

	^ self among: 5 endings: #( #( 'gd' 1 ) #( 'dt' 1 ) #( 'gt' 1 ) #( 'kt' 1 ) )
]

{ #category : 'initialization' }
SnowballDanishStemmer >> initialize [

	super initialize.
	ch := ''.
	p1 := 0
]

{ #category : 'routines' }
SnowballDanishStemmer >> mainSuffix [

	| cursor1 limit1 found1 among1 |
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
			  among1 ~= 2 or: [
					  (self readBackIn: self sEnding) and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballDanishStemmer >> mainSuffixAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'hed' 1 ) #( 'ethed' 1 ) #( 'ered' 1 ) #( 'e' 1 ) #( 'erede' 1 ) #( 'ende' 1 ) #( 'erende' 1 ) #( 'ene' 1 )
			     #( 'erne' 1 ) #( 'ere' 1 ) #( 'en' 1 ) #( 'heden' 1 ) #( 'eren' 1 ) #( 'er' 1 ) #( 'heder' 1 ) #( 'erer' 1 ) #( 'heds'
			        1 ) #( 'es' 1 ) #( 'endes' 1 ) #( 'erendes' 1 ) #( 'enes' 1 ) #( 'ernes' 1 ) #( 'eres' 1 ) #( 'ens' 1 ) #( 'hedens'
			        1 ) #( 'erens' 1 ) #( 'ers' 1 ) #( 'ets' 1 ) #( 'erets' 1 ) #( 'et' 1 ) #( 'eret' 1 ) #( 's' 2 ) )
]

{ #category : 'routines' }
SnowballDanishStemmer >> markRegions [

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
SnowballDanishStemmer >> otherSuffix [

	| cursor1 cursor2 limit1 found1 among1 cursor3 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	(self readBack: 'st') and: [
			sliceStart := cursor.
			(self readBack: 'ig') and: [
					self replaceSlice: ''.
					true ] ].
	cursor := limit - cursor1.
	cursor2 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor2.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self otherSuffixAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [
					  self replaceSlice: ''.
					  cursor3 := limit - cursor.
					  self consonantPair.
					  cursor := limit - cursor3 ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'løs' ].
			  true ]
]

{ #category : 'tables' }
SnowballDanishStemmer >> otherSuffixAmong1 [

	^ self among: 6 endings: #( #( 'ig' 1 ) #( 'lig' 1 ) #( 'elig' 1 ) #( 'els' 1 ) #( 'løst' 2 ) )
]

{ #category : 'tables' }
SnowballDanishStemmer >> sEnding [

	^ self grouping: 3 characters: 'abcdfghjklmnoprtvyzå'''
]

{ #category : 'routines' }
SnowballDanishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 |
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
			  cursor4 := limit - cursor.
			  self undouble.
			  cursor := limit - cursor4.
			  sliceEnd := cursor.
			  ((self readBack: '''') and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   true ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'routines' }
SnowballDanishStemmer >> undouble [

	| cursor1 limit1 found1 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p1) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   found1 := (self readBackIn: self undoubleC) and: [
					             sliceStart := cursor.
					             ch := self slice.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  (self readBack: ch) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballDanishStemmer >> undoubleC [

	^ self grouping: 1 characters: 'bdfgklmnprst'
]

{ #category : 'tables' }
SnowballDanishStemmer >> v [

	^ self grouping: 2 characters: 'aeiouyæåø'
]
