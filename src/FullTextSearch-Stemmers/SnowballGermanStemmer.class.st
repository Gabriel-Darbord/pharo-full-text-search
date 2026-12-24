"
I am the algorithm `german` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'german') stem: 'handschuhen'. ""'handschuh'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/german.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballGermanStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'p2',
		'x'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballGermanStemmer class >> languageCodes [

	^ #( 'german' 'de' 'ger' 'deu' )
]

{ #category : 'accessing' }
SnowballGermanStemmer class >> stopWords [

	^ #( 'aber' 'alle' 'allem' 'allen' 'aller' 'alles' 'als' 'also' 'am' 'an' 'ander' 'andere' 'anderem' 'anderen' 'anderer'
	     'anderes' 'anderm' 'andern' 'anderr' 'anders' 'auch' 'auf' 'aus' 'bei' 'bin' 'bis' 'bist' 'da' 'damit' 'dann' 'das' 'dasselbe'
	     'dazu' 'daß' 'dein' 'deine' 'deinem' 'deinen' 'deiner' 'deines' 'dem' 'demselben' 'den' 'denn' 'denselben' 'der' 'derer'
	     'derselbe' 'derselben' 'des' 'desselben' 'dessen' 'dich' 'die' 'dies' 'diese' 'dieselbe' 'dieselben' 'diesem' 'diesen'
	     'dieser' 'dieses' 'dir' 'doch' 'dort' 'du' 'durch' 'ein' 'eine' 'einem' 'einen' 'einer' 'eines' 'einig' 'einige' 'einigem'
	     'einigen' 'einiger' 'einiges' 'einmal' 'er' 'es' 'etwas' 'euch' 'euer' 'eure' 'eurem' 'euren' 'eurer' 'eures' 'für' 'gegen'
	     'gewesen' 'hab' 'habe' 'haben' 'hat' 'hatte' 'hatten' 'hier' 'hin' 'hinter' 'ich' 'ihm' 'ihn' 'ihnen' 'ihr' 'ihre' 'ihrem'
	     'ihren' 'ihrer' 'ihres' 'im' 'in' 'indem' 'ins' 'ist' 'jede' 'jedem' 'jeden' 'jeder' 'jedes' 'jene' 'jenem' 'jenen' 'jener'
	     'jenes' 'jetzt' 'kann' 'kein' 'keine' 'keinem' 'keinen' 'keiner' 'keines' 'können' 'könnte' 'machen' 'man' 'manche' 'manchem'
	     'manchen' 'mancher' 'manches' 'mein' 'meine' 'meinem' 'meinen' 'meiner' 'meines' 'mich' 'mir' 'mit' 'muss' 'musste' 'nach'
	     'nicht' 'nichts' 'noch' 'nun' 'nur' 'ob' 'oder' 'ohne' 'sehr' 'sein' 'seine' 'seinem' 'seinen' 'seiner' 'seines' 'selbst'
	     'sich' 'sie' 'sind' 'so' 'solche' 'solchem' 'solchen' 'solcher' 'solches' 'soll' 'sollte' 'sondern' 'sonst' 'um' 'und' 'uns'
	     'unse' 'unsem' 'unsen' 'unser' 'unses' 'unter' 'viel' 'vom' 'von' 'vor' 'war' 'waren' 'warst' 'was' 'weg' 'weil' 'weiter'
	     'welche' 'welchem' 'welchen' 'welcher' 'welches' 'wenn' 'werde' 'werden' 'wie' 'wieder' 'will' 'wir' 'wird' 'wirst' 'wo'
	     'wollen' 'wollte' 'während' 'würde' 'würden' 'zu' 'zum' 'zur' 'zwar' 'zwischen' 'über' )
]

{ #category : 'accessing' }
SnowballGermanStemmer class >> tableCount [

	^ 12
]

{ #category : 'tables' }
SnowballGermanStemmer >> etEnding [

	^ self grouping: 2 characters: 'dfgklmnrstUzä'
]

{ #category : 'initialization' }
SnowballGermanStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	x := 0
]

{ #category : 'routines' }
SnowballGermanStemmer >> markRegions [

	| cursor1 cursor2 |
	p1 := limit.
	p2 := limit.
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
							  ((p1 < x and: [
									    p1 := x.
									    true ]) or: [
									   cursor := cursor2.
									   true ]) and: [
									  (self goPastIn: self v) and: [
											  (self goPastNotIn: self v) and: [
													  p2 := cursor.
													  true ] ] ] ] ] ]
]

{ #category : 'routines' }
SnowballGermanStemmer >> postlude [

	| cursor1 among1 |
	[
		cursor1 := cursor.
		sliceStart := cursor.
		among1 := self find: self postludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'y' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'u' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'a' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'o' ].
				among1 ~= 5 or: [ self next ] ] ] whileTrue.
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballGermanStemmer >> postludeAmong1 [

	^ self among: 6 strings: #( #( 'Y' 1 ) #( 'U' 2 ) #( 'ä' 3 ) #( 'ö' 4 ) #( 'ü' 2 ) #( '' 5 ) )
]

{ #category : 'routines' }
SnowballGermanStemmer >> prelude [

	| cursor1 cursor2 cursor3 found1 cursor4 cursor5 among1 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			(found1 := (self readIn: self v) and: [
					           sliceStart := cursor.
					           cursor4 := cursor.
					           ((self read: 'u') and: [
							            sliceEnd := cursor.
							            (self readIn: self v) and: [
									            self replaceSlice: 'U'.
									            true ] ]) or: [
							           cursor := cursor4.
							           (self read: 'y') and: [
									           sliceEnd := cursor.
									           (self readIn: self v) and: [
											           self replaceSlice: 'Y'.
											           true ] ] ] ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		found1 and: [
				cursor := cursor3.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	[
		cursor5 := cursor.
		sliceStart := cursor.
		among1 := self find: self preludeAmong1.
		among1 > 0 and: [
				sliceEnd := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'ss' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'ä' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'ö' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'ü' ].
				among1 ~= 6 or: [ self next ] ] ] whileTrue.
	cursor := cursor5.
	^ true
]

{ #category : 'tables' }
SnowballGermanStemmer >> preludeAmong1 [

	^ self among: 5 strings: #( #( 'ß' 1 ) #( 'ae' 2 ) #( 'oe' 3 ) #( 'ue' 4 ) #( 'qu' 5 ) #( '' 6 ) )
]

{ #category : 'routines' }
SnowballGermanStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballGermanStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'tables' }
SnowballGermanStemmer >> sEnding [

	^ self grouping: 3 characters: 'bdfghklmnrt'
]

{ #category : 'tables' }
SnowballGermanStemmer >> stEnding [

	^ self grouping: 4 characters: 'bdfghklmnt'
]

{ #category : 'routines' }
SnowballGermanStemmer >> standardSuffix [

	| cursor1 among1 cursor2 cursor3 cursor4 among2 cursor5 cursor6 among3 cursor7 among4 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 among5 cursor14 among6 cursor15 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self standardSuffixAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			self r1 and: [
					(among1 ~= 1 or: [
							 cursor2 := limit - cursor.
							 ((self readBack: 'syst') not and: [
									  cursor := limit - cursor2.
									  true ]) and: [
									 self replaceSlice: ''.
									 true ] ]) and: [
							among1 = 2 ifTrue: [ self replaceSlice: '' ].
							(among1 ~= 3 or: [
									 self replaceSlice: ''.
									 cursor3 := limit - cursor.
									 sliceEnd := cursor.
									 ((self readBack: 's') and: [
											  sliceStart := cursor.
											  (self readBack: 'nis') and: [
													  self replaceSlice: ''.
													  true ] ]) or: [
											 cursor := limit - cursor3.
											 true ] ]) and: [
									(among1 ~= 4 or: [
											 (self readBackIn: self sEnding) and: [
													 self replaceSlice: ''.
													 true ] ]) and: [
											among1 = 5 ifTrue: [ self replaceSlice: 'l' ].
											true ] ] ] ] ].
	cursor := limit - cursor1.
	cursor4 := limit - cursor.
	sliceEnd := cursor.
	among2 := self findBack: self standardSuffixAmong2.
	among2 > 0 and: [
			sliceStart := cursor.
			self r1 and: [
					among2 = 1 ifTrue: [ self replaceSlice: '' ].
					(among2 ~= 2 or: [
							 (self readBackIn: self stEnding) and: [
									 (self hopBack: 3) and: [
											 self replaceSlice: ''.
											 true ] ] ]) and: [
							among2 ~= 3 or: [
									cursor5 := limit - cursor.
									((self readBackIn: self etEnding) and: [
											 cursor := limit - cursor5.
											 true ]) and: [
											cursor6 := limit - cursor.
											among3 := self findBack: self standardSuffixAmong3.
											((among3 > 0) not and: [
													 cursor := limit - cursor6.
													 true ]) and: [
													self replaceSlice: ''.
													true ] ] ] ] ] ].
	cursor := limit - cursor4.
	cursor7 := limit - cursor.
	sliceEnd := cursor.
	among4 := self findBack: self standardSuffixAmong4.
	among4 > 0 and: [
			sliceStart := cursor.
			self r2 and: [
					(among4 ~= 1 or: [
							 self replaceSlice: ''.
							 cursor8 := limit - cursor.
							 sliceEnd := cursor.
							 ((self readBack: 'ig') and: [
									  sliceStart := cursor.
									  cursor9 := limit - cursor.
									  ((self readBack: 'e') not and: [
											   cursor := limit - cursor9.
											   true ]) and: [
											  self r2 and: [
													  self replaceSlice: ''.
													  true ] ] ]) or: [
									 cursor := limit - cursor8.
									 true ] ]) and: [
							(among4 ~= 2 or: [
									 cursor10 := limit - cursor.
									 ((self readBack: 'e') not and: [
											  cursor := limit - cursor10.
											  true ]) and: [
											 self replaceSlice: ''.
											 true ] ]) and: [
									(among4 ~= 3 or: [
											 self replaceSlice: ''.
											 cursor11 := limit - cursor.
											 sliceEnd := cursor.
											 cursor12 := limit - cursor.
											 (((self readBack: 'er') or: [
													   cursor := limit - cursor12.
													   self readBack: 'en' ]) and: [
													  sliceStart := cursor.
													  self r1 and: [
															  self replaceSlice: ''.
															  true ] ]) or: [
													 cursor := limit - cursor11.
													 true ] ]) and: [
											among4 ~= 4 or: [
													self replaceSlice: ''.
													cursor13 := limit - cursor.
													sliceEnd := cursor.
													among5 := self findBack: self standardSuffixAmong5.
													(among5 > 0 and: [
															 sliceStart := cursor.
															 self r2 and: [
																	 self replaceSlice: ''.
																	 true ] ]) or: [
															cursor := limit - cursor13.
															true ] ] ] ] ] ] ].
	cursor := limit - cursor7.
	cursor14 := limit - cursor.
	sliceEnd := cursor.
	among6 := self findBack: self standardSuffixAmong6.
	among6 > 0 and: [
			sliceStart := cursor.
			self back and: [
					cursor15 := limit - cursor.
					((cursor <= limitBackward) not and: [
							 cursor := limit - cursor15.
							 true ]) and: [
							self replaceSlice: ''.
							true ] ] ].
	cursor := limit - cursor14.
	^ true
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'em' 1 ) #( 'ern' 2 ) #( 'er' 2 ) #( 'erin' 2 ) #( 'erinnen' 2 ) #( 'e' 3 ) #( 'en' 3 ) #( 'es' 3 ) #( 's' 4 )
			     #( 'ln' 5 ) #( 'lns' 5 ) )
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong2 [

	^ self among: 9 endings: #( #( 'en' 1 ) #( 'er' 1 ) #( 'est' 1 ) #( 'st' 2 ) #( 'et' 3 ) )
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong3 [

	^ self among: 8 endings: #( #( 'geordn' 1 ) #( 'intern' 1 ) #( 'plan' 1 ) #( 'tick' 1 ) #( 'tr' 1 ) )
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong4 [

	^ self
		  among: 11
		  endings: #( #( 'end' 1 ) #( 'ung' 1 ) #( 'ig' 2 ) #( 'ik' 2 ) #( 'isch' 2 ) #( 'lich' 3 ) #( 'heit' 3 ) #( 'keit' 4 ) )
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong5 [

	^ self among: 10 endings: #( #( 'lich' 1 ) #( 'ig' 1 ) )
]

{ #category : 'tables' }
SnowballGermanStemmer >> standardSuffixAmong6 [

	^ self among: 12 endings: #( #( '''s' 1 ) #( '''sch' 1 ) #( '''' 1 ) )
]

{ #category : 'routines' }
SnowballGermanStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor1 := cursor.
	self prelude.
	cursor := cursor1.
	cursor2 := cursor.
	self markRegions.
	cursor := cursor2.
	limitBackward := cursor.
	cursor := limit.
	cursor3 := limit - cursor.
	self standardSuffix.
	cursor := limit - cursor3.
	cursor := limitBackward.
	cursor4 := cursor.
	self postlude.
	cursor := cursor4.
	^ true
]

{ #category : 'tables' }
SnowballGermanStemmer >> v [

	^ self grouping: 1 characters: 'aeiouyäöü'
]
