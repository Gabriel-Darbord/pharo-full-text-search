"
I am the algorithm `porter` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'porter') stem: 'enchanting'. ""'enchant'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/porter.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballPorterStemmer',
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
SnowballPorterStemmer class >> languageCodes [

	^ #( 'porter' )
]

{ #category : 'accessing' }
SnowballPorterStemmer class >> stopWords [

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
SnowballPorterStemmer class >> tableCount [

	^ 8
]

{ #category : 'initialization' }
SnowballPorterStemmer >> initialize [

	super initialize.
	p1 := 0.
	p2 := 0.
	yFound := false
]

{ #category : 'routines' }
SnowballPorterStemmer >> r1 [

	^ p1 <= cursor
]

{ #category : 'routines' }
SnowballPorterStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballPorterStemmer >> shortv [

	^ (self readBackNotIn: self vWXY) and: [ (self readBackIn: self v) and: [ self readBackNotIn: self v ] ]
]

{ #category : 'routines' }
SnowballPorterStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 found1 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 cursor15 cursor16 found2 |
	yFound := false.
	cursor1 := cursor.
	sliceStart := cursor.
	(self read: 'y') and: [
			sliceEnd := cursor.
			self replaceSlice: 'Y'.
			yFound := true.
			true ].
	cursor := cursor1.
	cursor2 := cursor.
	[
		cursor3 := cursor.
		[
			cursor4 := cursor.
			(found1 := (self readIn: self v) and: [
					           sliceStart := cursor.
					           (self read: 'y') and: [
							           sliceEnd := cursor.
							           true ] ]) or: [
					cursor := cursor4.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		(found1 and: [
				 cursor := cursor4.
				 true ]) and: [
				self replaceSlice: 'Y'.
				yFound := true.
				true ] ] whileTrue.
	cursor := cursor3.
	cursor := cursor2.
	p1 := limit.
	p2 := limit.
	cursor5 := cursor.
	(self goPastIn: self v) and: [
			(self goPastNotIn: self v) and: [
					p1 := cursor.
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor5.
	limitBackward := cursor.
	cursor := limit.
	cursor6 := limit - cursor.
	self step1a.
	cursor := limit - cursor6.
	cursor7 := limit - cursor.
	self step1b.
	cursor := limit - cursor7.
	cursor8 := limit - cursor.
	self step1c.
	cursor := limit - cursor8.
	cursor9 := limit - cursor.
	self step2.
	cursor := limit - cursor9.
	cursor10 := limit - cursor.
	self step3.
	cursor := limit - cursor10.
	cursor11 := limit - cursor.
	self step4.
	cursor := limit - cursor11.
	cursor12 := limit - cursor.
	self step5a.
	cursor := limit - cursor12.
	cursor13 := limit - cursor.
	self step5b.
	cursor := limit - cursor13.
	cursor := limitBackward.
	cursor14 := cursor.
	yFound and: [
			[
				cursor15 := cursor.
				[
					cursor16 := cursor.
					sliceStart := cursor.
					(found2 := (self read: 'Y') and: [
							           sliceEnd := cursor.
							           true ]) or: [
							cursor := cursor16.
							cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
				(found2 and: [
						 cursor := cursor16.
						 true ]) and: [
						self replaceSlice: 'y'.
						true ] ] whileTrue.
			cursor := cursor15.
			true ].
	cursor := cursor14.
	^ true
]

{ #category : 'routines' }
SnowballPorterStemmer >> step1a [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step1aAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'ss' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'i' ].
			  among1 = 4 ifTrue: [ self replaceSlice: '' ].
			  true ]
]

{ #category : 'tables' }
SnowballPorterStemmer >> step1aAmong1 [

	^ self among: 3 endings: #( #( 'sses' 1 ) #( 'ies' 2 ) #( 'ss' 3 ) #( 's' 4 ) )
]

{ #category : 'routines' }
SnowballPorterStemmer >> step1b [

	| among1 cursor1 cursor2 among2 cursor3 |
	sliceEnd := cursor.
	among1 := self findBack: self step1bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self r1 and: [
							   self replaceSlice: 'ee'.
							   true ] ]) and: [
					  among1 ~= 2 or: [
							  cursor1 := limit - cursor.
							  ((self goBackPastIn: self v) and: [
									   cursor := limit - cursor1.
									   true ]) and: [
									  self replaceSlice: ''.
									  cursor2 := limit - cursor.
									  among2 := self findBack: self step1bAmong2.
									  (among2 > 0 and: [
											   cursor := limit - cursor2.
											   true ]) and: [
											  among2 = 1 ifTrue: [ self attach: 'e' ].
											  (among2 ~= 2 or: [
													   sliceEnd := cursor.
													   self back and: [
															   sliceStart := cursor.
															   self replaceSlice: ''.
															   true ] ]) and: [
													  among2 ~= 3 or: [
															  cursor = p1 and: [
																	  cursor3 := limit - cursor.
																	  (self shortv and: [
																			   cursor := limit - cursor3.
																			   true ]) and: [
																			  self attach: 'e'.
																			  true ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballPorterStemmer >> step1bAmong1 [

	^ self among: 5 endings: #( #( 'eed' 1 ) #( 'ed' 2 ) #( 'ing' 2 ) )
]

{ #category : 'tables' }
SnowballPorterStemmer >> step1bAmong2 [

	^ self
		  among: 4
		  endings:
			  #( #( 'at' 1 ) #( 'bl' 1 ) #( 'iz' 1 ) #( 'bb' 2 ) #( 'dd' 2 ) #( 'ff' 2 ) #( 'gg' 2 ) #( 'mm' 2 ) #( 'nn' 2 ) #( 'pp' 2 )
			     #( 'rr' 2 ) #( 'tt' 2 ) #( '' 3 ) )
]

{ #category : 'routines' }
SnowballPorterStemmer >> step1c [

	| cursor1 |
	sliceEnd := cursor.
	cursor1 := limit - cursor.
	^ ((self readBack: 'y') or: [
			   cursor := limit - cursor1.
			   self readBack: 'Y' ]) and: [
			  sliceStart := cursor.
			  (self goBackPastIn: self v) and: [
					  self replaceSlice: 'i'.
					  true ] ]
]

{ #category : 'routines' }
SnowballPorterStemmer >> step2 [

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
					  among1 = 6 ifTrue: [ self replaceSlice: 'e' ].
					  among1 = 7 ifTrue: [ self replaceSlice: 'ize' ].
					  among1 = 8 ifTrue: [ self replaceSlice: 'ate' ].
					  among1 = 9 ifTrue: [ self replaceSlice: 'al' ].
					  among1 = 10 ifTrue: [ self replaceSlice: 'ful' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'ous' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'ive' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'ble' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballPorterStemmer >> step2Among1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'tional' 1 ) #( 'enci' 2 ) #( 'anci' 3 ) #( 'abli' 4 ) #( 'entli' 5 ) #( 'eli' 6 ) #( 'izer' 7 ) #( 'ization' 7 )
			     #( 'ational' 8 ) #( 'ation' 8 ) #( 'ator' 8 ) #( 'alli' 9 ) #( 'alism' 9 ) #( 'aliti' 9 ) #( 'fulness' 10 )
			     #( 'ousli' 11 ) #( 'ousness' 11 ) #( 'iveness' 12 ) #( 'iviti' 12 ) #( 'biliti' 13 ) )
]

{ #category : 'routines' }
SnowballPorterStemmer >> step3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r1 and: [
					  among1 = 1 ifTrue: [ self replaceSlice: 'al' ].
					  among1 = 2 ifTrue: [ self replaceSlice: 'ic' ].
					  among1 = 3 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballPorterStemmer >> step3Among1 [

	^ self
		  among: 7
		  endings: #( #( 'alize' 1 ) #( 'icate' 2 ) #( 'iciti' 2 ) #( 'ical' 2 ) #( 'ative' 3 ) #( 'ful' 3 ) #( 'ness' 3 ) )
]

{ #category : 'routines' }
SnowballPorterStemmer >> step4 [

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
SnowballPorterStemmer >> step4Among1 [

	^ self
		  among: 8
		  endings:
			  #( #( 'al' 1 ) #( 'ance' 1 ) #( 'ence' 1 ) #( 'er' 1 ) #( 'ic' 1 ) #( 'able' 1 ) #( 'ible' 1 ) #( 'ant' 1 ) #( 'ement'
			        1 ) #( 'ment' 1 ) #( 'ent' 1 ) #( 'ou' 1 ) #( 'ism' 1 ) #( 'ate' 1 ) #( 'iti' 1 ) #( 'ous' 1 ) #( 'ive' 1 )
			     #( 'ize' 1 ) #( 'ion' 2 ) )
]

{ #category : 'routines' }
SnowballPorterStemmer >> step5a [

	| cursor1 cursor2 |
	sliceEnd := cursor.
	^ (self readBack: 'e') and: [
			  sliceStart := cursor.
			  cursor2 := limit - cursor.
			  (self r2 or: [
					   cursor := limit - cursor2.
					   self r1 and: [
							   cursor1 := limit - cursor.
							   self shortv not and: [
									   cursor := limit - cursor1.
									   true ] ] ]) and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'routines' }
SnowballPorterStemmer >> step5b [

	sliceEnd := cursor.
	^ (self readBack: 'l') and: [
			  sliceStart := cursor.
			  self r2 and: [
					  (self readBack: 'l') and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballPorterStemmer >> v [

	^ self grouping: 1 characters: 'aeiouy'
]

{ #category : 'tables' }
SnowballPorterStemmer >> vWXY [

	^ self grouping: 2 characters: 'aeiouywxY'
]
