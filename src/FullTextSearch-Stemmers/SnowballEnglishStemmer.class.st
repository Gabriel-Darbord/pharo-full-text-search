"
I am the algorithm `english` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'english') stem: 'fractures'. ""'fractur'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/english.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballEnglishStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p1',
		'p2',
		'yFound'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballEnglishStemmer class >> languageCodes [

	^ #( 'english' 'en' 'eng' )
]

{ #category : 'accessing' }
SnowballEnglishStemmer class >> stopWords [

	^ #( 'a' 'about' 'above' 'after' 'again' 'against' 'all' 'am' 'an' 'and' 'any' 'are' 'aren''t' 'as' 'at' 'be' 'because' 'been'
	     'before' 'being' 'below' 'between' 'both' 'but' 'by' 'can''t' 'cannot' 'could' 'couldn''t' 'did' 'didn''t' 'do' 'does'
	     'doesn''t' 'doing' 'don''t' 'down' 'during' 'each' 'few' 'for' 'from' 'further' 'had' 'hadn''t' 'has' 'hasn''t' 'have'
	     'haven''t' 'having' 'he' 'he''d' 'he''ll' 'he''s' 'her' 'here' 'here''s' 'hers' 'herself' 'him' 'himself' 'his' 'how' 'how''s'
	     'i' 'i''d' 'i''ll' 'i''m' 'i''ve' 'if' 'in' 'into' 'is' 'isn''t' 'it' 'it''s' 'its' 'itself' 'let''s' 'me' 'more' 'most'
	     'mustn''t' 'my' 'myself' 'no' 'nor' 'not' 'of' 'off' 'on' 'once' 'only' 'or' 'other' 'ought' 'our' 'ours' 'ourselves'
	     'out' 'over' 'own' 'same' 'shan''t' 'she' 'she''d' 'she''ll' 'she''s' 'should' 'shouldn''t' 'so' 'some' 'such' 'than' 'that'
	     'that''s' 'the' 'their' 'theirs' 'them' 'themselves' 'then' 'there' 'there''s' 'these' 'they' 'they''d' 'they''ll'
	     'they''re' 'they''ve' 'this' 'those' 'through' 'to' 'too' 'under' 'until' 'up' 'very' 'was' 'wasn''t' 'we' 'we''d' 'we''ll'
	     'we''re' 'we''ve' 'were' 'weren''t' 'what' 'what''s' 'when' 'when''s' 'where' 'where''s' 'which' 'while' 'who' 'who''s'
	     'whom' 'why' 'why''s' 'with' 'won''t' 'would' 'wouldn''t' 'you' 'you''d' 'you''ll' 'you''re' 'you''ve' 'your' 'yours'
	     'yourself' 'yourselves' )
]

{ #category : 'accessing' }
SnowballEnglishStemmer class >> tableCount [

	^ 16
]

{ #category : 'tables' }
SnowballEnglishStemmer >> aeo [

	^ self grouping: 1 characters: 'aeo'
]

{ #category : 'routines' }
SnowballEnglishStemmer >> exception1 [

	| among1 |
	sliceStart := cursor.
	among1 := self find: self exception1Among1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  cursor >= limit and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'ski' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'sky' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'idl' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'gentl' ].
					  among1 = 5 ifTrue: [ self replaceSlice: 'ugli' ].
					  among1 = 6 ifTrue: [ self replaceSlice: 'earli' ].
					  among1 = 7 ifTrue: [ self replaceSlice: 'onli' ].
					  among1 = 8 ifTrue: [ self replaceSlice: 'singl' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> exception1Among1 [

	^ self
		  among: 16
		  strings:
			  #( #( 'skis' 1 ) #( 'skies' 2 ) #( 'idly' 3 ) #( 'gently' 4 ) #( 'ugly' 5 ) #( 'early' 6 ) #( 'only' 7 ) #( 'singly' 8 )
			     #( 'sky' 9 ) #( 'news' 9 ) #( 'howe' 9 ) #( 'atlas' 9 ) #( 'cosmos' 9 ) #( 'bias' 9 ) #( 'andes' 9 ) )
]

{ #category : 'initialization' }
SnowballEnglishStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	yFound := false
]

{ #category : 'routines' }
SnowballEnglishStemmer >> markRegions [

	| cursor1 among1 cursor2 |
	p1 := limit.
	p2 := limit.
	cursor1 := cursor.
	cursor2 := cursor.
	among1 := self find: self markRegionsAmong1.
	(among1 > 0 or: [
			 cursor := cursor2.
			 (self goPastIn: self v) and: [ self goPastNotIn: self v ] ]) and: [
			p1 := cursor.
			(self goPastIn: self v) and: [
					(self goPastNotIn: self v) and: [
							p2 := cursor.
							true ] ] ].
	cursor := cursor1.
	^ true
]

{ #category : 'tables' }
SnowballEnglishStemmer >> markRegionsAmong1 [

	^ self
		  among: 5
		  strings:
			  #( #( 'gener' 1 ) #( 'commun' 1 ) #( 'arsen' 1 ) #( 'past' 1 ) #( 'univers' 1 ) #( 'later' 1 ) #( 'emerg' 1 ) #( 'organ'
			        1 ) #( 'inter' 1 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> postlude [

	| cursor1 cursor2 found1 |
	^ yFound and: [
			  [
				  cursor1 := cursor.
				  [
					  cursor2 := cursor.
					  sliceStart := cursor.
					  (found1 := (self read: 'Y') and: [
							             sliceEnd := cursor.
							             true ]) or: [
							  cursor := cursor2.
							  cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
				  (found1 and: [
						   cursor := cursor2.
						   true ]) and: [
						  self replaceSlice: 'y'.
						  true ] ] whileTrue.
			  cursor := cursor1.
			  true ]
]

{ #category : 'routines' }
SnowballEnglishStemmer >> prelude [

	| cursor1 cursor2 cursor3 cursor4 cursor5 found1 |
	yFound := false.
	cursor1 := cursor.
	sliceStart := cursor.
	(self read: '''') and: [
			sliceEnd := cursor.
			self replaceSlice: ''.
			true ].
	cursor := cursor1.
	cursor2 := cursor.
	sliceStart := cursor.
	(self read: 'y') and: [
			sliceEnd := cursor.
			self replaceSlice: 'Y'.
			yFound := true.
			true ].
	cursor := cursor2.
	cursor3 := cursor.
	[
		cursor4 := cursor.
		[
			cursor5 := cursor.
			(found1 := (self readIn: self v) and: [
					           sliceStart := cursor.
					           (self read: 'y') and: [
							           sliceEnd := cursor.
							           true ] ]) or: [
					cursor := cursor5.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		(found1 and: [
				 cursor := cursor5.
				 true ]) and: [
				self replaceSlice: 'Y'.
				yFound := true.
				true ] ] whileTrue.
	cursor := cursor4.
	cursor := cursor3.
	^ true
]

{ #category : 'routines' }
SnowballEnglishStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballEnglishStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballEnglishStemmer >> shortv [

	| cursor1 |
	cursor1 := limit - cursor.
	^ ((self readBackNotIn: self vWXY) and: [ (self readBackIn: self v) and: [ self readBackNotIn: self v ] ]) or: [
			  cursor := limit - cursor1.
			  ((self readBackNotIn: self v) and: [ (self readBackIn: self v) and: [ cursor <= limitBackward ] ]) or: [
					  cursor := limit - cursor1.
					  self readBack: 'past' ] ]
]

{ #category : 'routines' }
SnowballEnglishStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 |
	cursor12 := cursor.
	^ self exception1 or: [
			  cursor := cursor12.
			  cursor1 := cursor.
			  ((self hop: 3) not and: [
					   cursor := cursor1.
					   true ]) or: [
					  cursor := cursor12.
					  cursor2 := cursor.
					  self prelude.
					  cursor := cursor2.
					  cursor3 := cursor.
					  self markRegions.
					  cursor := cursor3.
					  limitBackward := cursor.
					  cursor := limit.
					  cursor4 := limit - cursor.
					  self step1a.
					  cursor := limit - cursor4.
					  cursor5 := limit - cursor.
					  self step1b.
					  cursor := limit - cursor5.
					  cursor6 := limit - cursor.
					  self step1c.
					  cursor := limit - cursor6.
					  cursor7 := limit - cursor.
					  self step2.
					  cursor := limit - cursor7.
					  cursor8 := limit - cursor.
					  self step3.
					  cursor := limit - cursor8.
					  cursor9 := limit - cursor.
					  self step4.
					  cursor := limit - cursor9.
					  cursor10 := limit - cursor.
					  self step5.
					  cursor := limit - cursor10.
					  cursor := limitBackward.
					  cursor11 := cursor.
					  self postlude.
					  cursor := cursor11.
					  true ] ]
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step1a [

	| cursor1 among1 among2 cursor2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step1aAmong1.
	^ ((among1 > 0 and: [
			    sliceStart := cursor.
			    self replaceSlice: ''.
			    true ]) or: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  among2 := self findBack: self step1aAmong2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  among2 = 1 ifTrue: [ self replaceSlice: 'ss' ].
					  (among2 ~= 2 or: [
							   cursor2 := limit - cursor.
							   ((self hopBack: 2) and: [
									    self replaceSlice: 'i'.
									    true ]) or: [
									   cursor := limit - cursor2.
									   self replaceSlice: 'ie'.
									   true ] ]) and: [
							  among2 ~= 3 or: [
									  self back and: [
											  (self goBackPastIn: self v) and: [
													  self replaceSlice: ''.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1aAmong1 [

	^ self among: 6 endings: #( #( '''' 1 ) #( '''s' 1 ) #( '''s''' 1 ) )
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1aAmong2 [

	^ self among: 7 endings: #( #( 'sses' 1 ) #( 'ied' 2 ) #( 'ies' 2 ) #( 's' 3 ) #( 'us' 4 ) #( 'ss' 4 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step1b [

	| among1 cursor1 among2 cursor2 among3 cursor3 cursor4 cursor5 among4 cursor6 cursor7 cursor8 |
	sliceEnd := cursor.
	among1 := self findBack: self step1bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  cursor8 := limit - cursor.
			  among1 = 1 ifTrue: [
					  cursor1 := limit - cursor.
					  self r1 and: [
							  cursor2 := limit - cursor.
							  among2 := self findBack: self step1bAmong2.
							  (among2 > 0 and: [ cursor <= limitBackward ]) or: [
									  cursor := limit - cursor2.
									  self replaceSlice: 'ee'.
									  true ] ].
					  cursor := limit - cursor1 ].
			  (among1 ~= 2 and: [
					   among1 ~= 3 or: [
							   among3 := self findBack: self step1bAmong3.
							   among3 > 0 and: [
									   (among3 ~= 1 or: [
											    cursor3 := limit - cursor.
											    (((self readBackNotIn: self v) and: [ cursor <= limitBackward ]) and: [
													     cursor := limit - cursor3.
													     true ]) and: [
													    sliceStart := cursor.
													    self replaceSlice: 'ie'.
													    true ] ]) and: [ among3 ~= 2 or: [ cursor <= limitBackward ] ] ] ] ]) or: [
					  cursor := limit - cursor8.
					  cursor4 := limit - cursor.
					  ((self goBackPastIn: self v) and: [
							   cursor := limit - cursor4.
							   true ]) and: [
							  self replaceSlice: ''.
							  sliceEnd := cursor.
							  sliceStart := cursor.
							  cursor5 := limit - cursor.
							  among4 := self findBack: self step1bAmong4.
							  ((among4 > 0 and: [
									    (among4 ~= 1 or: [
											     self replaceSlice: 'e'.
											     false ]) and: [
											    (among4 ~= 2 or: [
													     cursor6 := limit - cursor.
													     ((self readBackIn: self aeo) and: [ cursor <= limitBackward ]) not and: [
															     cursor := limit - cursor6.
															     true ] ]) and: [
													    among4 ~= 3 or: [
															    cursor = p1 and: [
																	    cursor7 := limit - cursor.
																	    (self shortv and: [
																			     cursor := limit - cursor7.
																			     true ]) and: [
																			    self replaceSlice: 'e'.
																			    true ] ].
															    false ] ] ] ]) and: [
									   cursor := limit - cursor5.
									   true ]) and: [
									  sliceEnd := cursor.
									  self back and: [
											  sliceStart := cursor.
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1bAmong1 [

	^ self among: 10 endings: #( #( 'eed' 1 ) #( 'eedly' 1 ) #( 'ed' 2 ) #( 'edly' 2 ) #( 'ingly' 2 ) #( 'ing' 3 ) #( '' 4 ) )
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1bAmong2 [

	^ self among: 8 endings: #( #( 'proc' 1 ) #( 'exc' 1 ) #( 'succ' 1 ) )
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1bAmong3 [

	^ self among: 9 endings: #( #( 'y' 1 ) #( 'inn' 2 ) #( 'out' 2 ) #( 'cann' 2 ) #( 'herr' 2 ) #( 'earr' 2 ) #( 'even' 2 ) )
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step1bAmong4 [

	^ self
		  among: 11
		  endings:
			  #( #( 'at' 1 ) #( 'bl' 1 ) #( 'iz' 1 ) #( 'bb' 2 ) #( 'dd' 2 ) #( 'ff' 2 ) #( 'gg' 2 ) #( 'mm' 2 ) #( 'nn' 2 ) #( 'pp' 2 )
			     #( 'rr' 2 ) #( 'tt' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step1c [

	| cursor1 cursor2 |
	sliceEnd := cursor.
	cursor1 := limit - cursor.
	^ ((self readBack: 'y') or: [
			   cursor := limit - cursor1.
			   self readBack: 'Y' ]) and: [
			  sliceStart := cursor.
			  (self readBackNotIn: self v) and: [
					  cursor2 := limit - cursor.
					  ((cursor <= limitBackward) not and: [
							   cursor := limit - cursor2.
							   true ]) and: [
							  self replaceSlice: 'i'.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step2 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'tion' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'ence' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'ance' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'able' ].
					  among1 = 5 ifTrue: [ self replaceSlice: 'ent' ].
					  among1 = 6 ifTrue: [ self replaceSlice: 'ize' ].
					  among1 = 7 ifTrue: [ self replaceSlice: 'ate' ].
					  among1 = 8 ifTrue: [ self replaceSlice: 'al' ].
					  among1 = 9 ifTrue: [ self replaceSlice: 'ful' ].
					  among1 = 10 ifTrue: [ self replaceSlice: 'ous' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'ive' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'ble' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'og' ].
					  (among1 ~= 14 or: [
							   (self readBack: 'l') and: [
									   self replaceSlice: 'og'.
									   true ] ]) and: [
							  among1 = 15 ifTrue: [ self replaceSlice: 'less' ].
							  among1 ~= 16 or: [
									  (self readBackIn: self validLI) and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step2Among1 [

	^ self
		  among: 12
		  endings:
			  #( #( 'tional' 1 ) #( 'enci' 2 ) #( 'anci' 3 ) #( 'abli' 4 ) #( 'entli' 5 ) #( 'izer' 6 ) #( 'ization' 6 ) #( 'ational'
			        7 ) #( 'ation' 7 ) #( 'ator' 7 ) #( 'alism' 8 ) #( 'aliti' 8 ) #( 'alli' 8 ) #( 'fulness' 9 ) #( 'ousli' 10 )
			     #( 'ousness' 10 ) #( 'iveness' 11 ) #( 'iviti' 11 ) #( 'biliti' 12 ) #( 'bli' 12 ) #( 'ogist' 13 ) #( 'ogi' 14 )
			     #( 'fulli' 9 ) #( 'lessli' 15 ) #( 'li' 16 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'tion' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'ate' ].
					  among1 = 3 ifTrue: [ self replaceSlice: 'al' ].
					  among1 = 4 ifTrue: [ self replaceSlice: 'ic' ].
					  among1 = 5 ifTrue: [ self replaceSlice: '' ].
					  among1 ~= 6 or: [
							  self r2 and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step3Among1 [

	^ self
		  among: 13
		  endings:
			  #( #( 'tional' 1 ) #( 'ational' 2 ) #( 'alize' 3 ) #( 'icate' 4 ) #( 'iciti' 4 ) #( 'ical' 4 ) #( 'ful' 5 ) #( 'ness' 5 )
			     #( 'ative' 6 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step4 [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step4Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r2 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: '' ].
					  among1 ~= 2 or: [
							  cursor1 := limit - cursor.
							  ((self readBack: 's') or: [
									   cursor := limit - cursor1.
									   self readBack: 't' ]) and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step4Among1 [

	^ self
		  among: 14
		  endings:
			  #( #( 'al' 1 ) #( 'ance' 1 ) #( 'ence' 1 ) #( 'er' 1 ) #( 'ic' 1 ) #( 'able' 1 ) #( 'ible' 1 ) #( 'ant' 1 ) #( 'ement'
			        1 ) #( 'ment' 1 ) #( 'ent' 1 ) #( 'ism' 1 ) #( 'ate' 1 ) #( 'iti' 1 ) #( 'ous' 1 ) #( 'ive' 1 ) #( 'ize' 1 )
			     #( 'ion' 2 ) )
]

{ #category : 'routines' }
SnowballEnglishStemmer >> step5 [

	| among1 cursor1 cursor2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor2 := limit - cursor.
					   (self r2 or: [
							    cursor := limit - cursor2.
							    self r1 and: [
									    cursor1 := limit - cursor.
									    self shortv not and: [
											    cursor := limit - cursor1.
											    true ] ] ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  self r2 and: [
									  (self readBack: 'l') and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballEnglishStemmer >> step5Among1 [

	^ self among: 15 endings: #( #( 'e' 1 ) #( 'l' 2 ) )
]

{ #category : 'tables' }
SnowballEnglishStemmer >> v [

	^ self grouping: 2 characters: 'aeiouy'
]

{ #category : 'tables' }
SnowballEnglishStemmer >> vWXY [

	^ self grouping: 3 characters: 'aeiouywxY'
]

{ #category : 'tables' }
SnowballEnglishStemmer >> validLI [

	^ self grouping: 4 characters: 'cdeghkmnrt'
]
