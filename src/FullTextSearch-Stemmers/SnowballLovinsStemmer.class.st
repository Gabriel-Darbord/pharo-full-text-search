"
I am the algorithm `lovins` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'lovins') stem: 'brotherhood'. ""'brother'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/lovins.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballLovinsStemmer',
	#superclass : 'SnowballStemmer',
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballLovinsStemmer class >> languageCodes [

	^ #( 'lovins' )
]

{ #category : 'accessing' }
SnowballLovinsStemmer class >> stopWords [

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
SnowballLovinsStemmer class >> tableCount [

	^ 4
]

{ #category : 'routines' }
SnowballLovinsStemmer >> a [

	^ self hopBack: 2
]

{ #category : 'routines' }
SnowballLovinsStemmer >> aa [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  among1 := self findBack: self aaAmong1.
			  among1 > 0 ]
]

{ #category : 'tables' }
SnowballLovinsStemmer >> aaAmong1 [

	^ self
		  among: 1
		  endings: #( #( 'd' 1 ) #( 'f' 1 ) #( 'ph' 1 ) #( 'th' 1 ) #( 'l' 1 ) #( 'er' 1 ) #( 'or' 1 ) #( 'es' 1 ) #( 't' 1 ) )
]

{ #category : 'routines' }
SnowballLovinsStemmer >> b [

	^ self hopBack: 3
]

{ #category : 'routines' }
SnowballLovinsStemmer >> bb [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 3) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'met') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self readBack: 'ryst') not and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> c [

	^ self hopBack: 4
]

{ #category : 'routines' }
SnowballLovinsStemmer >> cc [

	| cursor1 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [ self readBack: 'l' ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> d [

	^ self hopBack: 5
]

{ #category : 'routines' }
SnowballLovinsStemmer >> e [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'e') not and: [
					  cursor := limit - cursor2.
					  true ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> endings [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self endingsAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballLovinsStemmer >> endingsAmong1 [

	^ self
		  among: 2
		  endings:
			  #( #( 'alistically' 1 #b ) #( 'arizability' 1 #a ) #( 'izationally' 1 #b ) #( 'antialness' 1 #a ) #( 'arisations'
			        1 #a ) #( 'arizations' 1 #a ) #( 'entialness' 1 #a ) #( 'allically' 1 #c ) #( 'antaneous' 1 #a ) #( 'antiality'
			        1 #a ) #( 'arisation' 1 #a ) #( 'arization' 1 #a ) #( 'ationally' 1 #b ) #( 'ativeness' 1 #a ) #( 'eableness'
			        1 #e ) #( 'entations' 1 #a ) #( 'entiality' 1 #a ) #( 'entialize' 1 #a ) #( 'entiation' 1 #a ) #( 'ionalness'
			        1 #a ) #( 'istically' 1 #a ) #( 'itousness' 1 #a ) #( 'izability' 1 #a ) #( 'izational' 1 #a ) #( 'ableness' 1 #a )
			     #( 'arizable' 1 #a ) #( 'entation' 1 #a ) #( 'entially' 1 #a ) #( 'eousness' 1 #a ) #( 'ibleness' 1 #a )
			     #( 'icalness' 1 #a ) #( 'ionalism' 1 #a ) #( 'ionality' 1 #a ) #( 'ionalize' 1 #a ) #( 'iousness' 1 #a )
			     #( 'izations' 1 #a ) #( 'lessness' 1 #a ) #( 'ability' 1 #a ) #( 'aically' 1 #a ) #( 'alistic' 1 #b ) #( 'alities'
			        1 #a ) #( 'ariness' 1 #e ) #( 'aristic' 1 #a ) #( 'arizing' 1 #a ) #( 'ateness' 1 #a ) #( 'atingly' 1 #a )
			     #( 'ational' 1 #b ) #( 'atively' 1 #a ) #( 'ativism' 1 #a ) #( 'elihood' 1 #e ) #( 'encible' 1 #a ) #( 'entally' 1 #a )
			     #( 'entials' 1 #a ) #( 'entiate' 1 #a ) #( 'entness' 1 #a ) #( 'fulness' 1 #a ) #( 'ibility' 1 #a ) #( 'icalism' 1 #a )
			     #( 'icalist' 1 #a ) #( 'icality' 1 #a ) #( 'icalize' 1 #a ) #( 'ication' 1 #g ) #( 'icianry' 1 #a ) #( 'ination' 1 #a )
			     #( 'ingness' 1 #a ) #( 'ionally' 1 #a ) #( 'isation' 1 #a ) #( 'ishness' 1 #a ) #( 'istical' 1 #a ) #( 'iteness' 1 #a )
			     #( 'iveness' 1 #a ) #( 'ivistic' 1 #a ) #( 'ivities' 1 #a ) #( 'ization' 1 #f ) #( 'izement' 1 #a ) #( 'oidally' 1 #a )
			     #( 'ousness' 1 #a ) #( 'aceous' 1 #a ) #( 'acious' 1 #b ) #( 'action' 1 #g ) #( 'alness' 1 #a ) #( 'ancial' 1 #a )
			     #( 'ancies' 1 #a ) #( 'ancing' 1 #b ) #( 'ariser' 1 #a ) #( 'arized' 1 #a ) #( 'arizer' 1 #a ) #( 'atable' 1 #a )
			     #( 'ations' 1 #b ) #( 'atives' 1 #a ) #( 'eature' 1 #z ) #( 'efully' 1 #a ) #( 'encies' 1 #a ) #( 'encing' 1 #a )
			     #( 'ential' 1 #a ) #( 'enting' 1 #c ) #( 'entist' 1 #a ) #( 'eously' 1 #a ) #( 'ialist' 1 #a ) #( 'iality' 1 #a )
			     #( 'ialize' 1 #a ) #( 'ically' 1 #a ) #( 'icance' 1 #a ) #( 'icians' 1 #a ) #( 'icists' 1 #a ) #( 'ifully' 1 #a )
			     #( 'ionals' 1 #a ) #( 'ionate' 1 #d ) #( 'ioning' 1 #a ) #( 'ionist' 1 #a ) #( 'iously' 1 #a ) #( 'istics' 1 #a )
			     #( 'izable' 1 #e ) #( 'lessly' 1 #a ) #( 'nesses' 1 #a ) #( 'oidism' 1 #a ) #( 'acies' 1 #a ) #( 'acity' 1 #a )
			     #( 'aging' 1 #b ) #( 'aical' 1 #a ) #( 'alist' 1 #a ) #( 'alism' 1 #b ) #( 'ality' 1 #a ) #( 'alize' 1 #a )
			     #( 'allic' 1 #bb ) #( 'anced' 1 #b ) #( 'ances' 1 #b ) #( 'antic' 1 #c ) #( 'arial' 1 #a ) #( 'aries' 1 #a )
			     #( 'arily' 1 #a ) #( 'arity' 1 #b ) #( 'arize' 1 #a ) #( 'aroid' 1 #a ) #( 'ately' 1 #a ) #( 'ating' 1 #i )
			     #( 'ation' 1 #b ) #( 'ative' 1 #a ) #( 'ators' 1 #a ) #( 'atory' 1 #a ) #( 'ature' 1 #e ) #( 'early' 1 #y )
			     #( 'ehood' 1 #a ) #( 'eless' 1 #a ) #( 'elity' 1 #a ) #( 'ement' 1 #a ) #( 'enced' 1 #a ) #( 'ences' 1 #a )
			     #( 'eness' 1 #e ) #( 'ening' 1 #e ) #( 'ental' 1 #a ) #( 'ented' 1 #c ) #( 'ently' 1 #a ) #( 'fully' 1 #a )
			     #( 'ially' 1 #a ) #( 'icant' 1 #a ) #( 'ician' 1 #a ) #( 'icide' 1 #a ) #( 'icism' 1 #a ) #( 'icist' 1 #a )
			     #( 'icity' 1 #a ) #( 'idine' 1 #i ) #( 'iedly' 1 #a ) #( 'ihood' 1 #a ) #( 'inate' 1 #a ) #( 'iness' 1 #a )
			     #( 'ingly' 1 #b ) #( 'inism' 1 #j ) #( 'inity' 1 #cc ) #( 'ional' 1 #a ) #( 'ioned' 1 #a ) #( 'ished' 1 #a )
			     #( 'istic' 1 #a ) #( 'ities' 1 #a ) #( 'itous' 1 #a ) #( 'ively' 1 #a ) #( 'ivity' 1 #a ) #( 'izers' 1 #f )
			     #( 'izing' 1 #f ) #( 'oidal' 1 #a ) #( 'oides' 1 #a ) #( 'otide' 1 #a ) #( 'ously' 1 #a ) #( 'able' 1 #a )
			     #( 'ably' 1 #a ) #( 'ages' 1 #b ) #( 'ally' 1 #b ) #( 'ance' 1 #b ) #( 'ancy' 1 #b ) #( 'ants' 1 #b ) #( 'aric' 1 #a )
			     #( 'arly' 1 #k ) #( 'ated' 1 #i ) #( 'ates' 1 #a ) #( 'atic' 1 #b ) #( 'ator' 1 #a ) #( 'ealy' 1 #y ) #( 'edly' 1 #e )
			     #( 'eful' 1 #a ) #( 'eity' 1 #a ) #( 'ence' 1 #a ) #( 'ency' 1 #a ) #( 'ened' 1 #e ) #( 'enly' 1 #e ) #( 'eous' 1 #a )
			     #( 'hood' 1 #a ) #( 'ials' 1 #a ) #( 'ians' 1 #a ) #( 'ible' 1 #a ) #( 'ibly' 1 #a ) #( 'ical' 1 #a ) #( 'ides' 1 #l )
			     #( 'iers' 1 #a ) #( 'iful' 1 #a ) #( 'ines' 1 #m ) #( 'ings' 1 #n ) #( 'ions' 1 #b ) #( 'ious' 1 #a ) #( 'isms' 1 #b )
			     #( 'ists' 1 #a ) #( 'itic' 1 #h ) #( 'ized' 1 #f ) #( 'izer' 1 #f ) #( 'less' 1 #a ) #( 'lily' 1 #a ) #( 'ness' 1 #a )
			     #( 'ogen' 1 #a ) #( 'ward' 1 #a ) #( 'wise' 1 #a ) #( 'ying' 1 #b ) #( 'yish' 1 #a ) #( 'acy' 1 #a ) #( 'age' 1 #b )
			     #( 'aic' 1 #a ) #( 'als' 1 #bb ) #( 'ant' 1 #b ) #( 'ars' 1 #o ) #( 'ary' 1 #f ) #( 'ata' 1 #a ) #( 'ate' 1 #a )
			     #( 'eal' 1 #y ) #( 'ear' 1 #y ) #( 'ely' 1 #e ) #( 'ene' 1 #e ) #( 'ent' 1 #c ) #( 'ery' 1 #e ) #( 'ese' 1 #a )
			     #( 'ful' 1 #a ) #( 'ial' 1 #a ) #( 'ian' 1 #a ) #( 'ics' 1 #a ) #( 'ide' 1 #l ) #( 'ied' 1 #a ) #( 'ier' 1 #a )
			     #( 'ies' 1 #p ) #( 'ily' 1 #a ) #( 'ine' 1 #m ) #( 'ing' 1 #n ) #( 'ion' 1 #q ) #( 'ish' 1 #c ) #( 'ism' 1 #b )
			     #( 'ist' 1 #a ) #( 'ite' 1 #aa ) #( 'ity' 1 #a ) #( 'ium' 1 #a ) #( 'ive' 1 #a ) #( 'ize' 1 #f ) #( 'oid' 1 #a )
			     #( 'one' 1 #r ) #( 'ous' 1 #a ) #( 'ae' 1 #a ) #( 'al' 1 #bb ) #( 'ar' 1 #x ) #( 'as' 1 #b ) #( 'ed' 1 #e ) #( 'en' 1 #f )
			     #( 'es' 1 #e ) #( 'ia' 1 #a ) #( 'ic' 1 #a ) #( 'is' 1 #a ) #( 'ly' 1 #b ) #( 'on' 1 #s ) #( 'or' 1 #t ) #( 'um' 1 #u )
			     #( 'us' 1 #v ) #( 'yl' 1 #r ) #( '''s' 1 #a ) #( 's''' 1 #a ) #( 'a' 1 #a ) #( 'e' 1 #a ) #( 'i' 1 #a ) #( 'o' 1 #a )
			     #( 's' 1 #w ) #( 'y' 1 #b ) )
]

{ #category : 'routines' }
SnowballLovinsStemmer >> f [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 3) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'e') not and: [
					  cursor := limit - cursor2.
					  true ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> g [

	| cursor1 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 3) and: [
			   cursor := limit - cursor1.
			   true ]) and: [ self readBack: 'f' ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> h [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 't') or: [
					  cursor := limit - cursor2.
					  self readBack: 'll' ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> i [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'o') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self readBack: 'e') not and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'initialization' }
SnowballLovinsStemmer >> initialize [

	super initialize
]

{ #category : 'routines' }
SnowballLovinsStemmer >> j [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'a') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self readBack: 'e') not and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> k [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 3) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'l') or: [
					  cursor := limit - cursor2.
					  (self readBack: 'i') or: [
							  cursor := limit - cursor2.
							  (self readBack: 'e') and: [ self back and: [ self readBack: 'u' ] ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> l [

	| cursor1 cursor2 cursor3 cursor4 cursor5 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'u') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  ((self readBack: 'x') not and: [
							   cursor := limit - cursor3.
							   true ]) and: [
							  cursor4 := limit - cursor.
							  ((self readBack: 's') and: [
									   cursor5 := limit - cursor.
									   (self readBack: 'o') not and: [
											   cursor := limit - cursor5.
											   true ] ]) not and: [
									  cursor := limit - cursor4.
									  true ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> m [

	| cursor1 cursor2 cursor3 cursor4 cursor5 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 'a') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  ((self readBack: 'c') not and: [
							   cursor := limit - cursor3.
							   true ]) and: [
							  cursor4 := limit - cursor.
							  ((self readBack: 'e') not and: [
									   cursor := limit - cursor4.
									   true ]) and: [
									  cursor5 := limit - cursor.
									  (self readBack: 'm') not and: [
											  cursor := limit - cursor5.
											  true ] ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> n [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 3) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  (self hopBack: 2) and: [
					  cursor3 := limit - cursor.
					  cursor2 := limit - cursor.
					  ((self readBack: 's') not and: [
							   cursor := limit - cursor2.
							   true ]) or: [
							  cursor := limit - cursor3.
							  self hopBack: 2 ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> o [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'l') or: [
					  cursor := limit - cursor2.
					  self readBack: 'i' ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> p [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'c') not and: [
					  cursor := limit - cursor2.
					  true ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> q [

	| cursor1 cursor2 cursor3 cursor4 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self hopBack: 3) and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  ((self readBack: 'l') not and: [
							   cursor := limit - cursor3.
							   true ]) and: [
							  cursor4 := limit - cursor.
							  (self readBack: 'n') not and: [
									  cursor := limit - cursor4.
									  true ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> r [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'n') or: [
					  cursor := limit - cursor2.
					  self readBack: 'r' ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> respell [

	| among1 cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	sliceEnd := cursor.
	among1 := self findBack: self respellAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'ief' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'uc' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'um' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'rb' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'ur' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'ister' ].
			  among1 = 7 ifTrue: [ self replaceSlice: 'meter' ].
			  among1 = 8 ifTrue: [ self replaceSlice: 'olut' ].
			  (among1 ~= 9 or: [
					   cursor1 := limit - cursor.
					   ((self readBack: 'a') not and: [
							    cursor := limit - cursor1.
							    true ]) and: [
							   cursor2 := limit - cursor.
							   ((self readBack: 'i') not and: [
									    cursor := limit - cursor2.
									    true ]) and: [
									   cursor3 := limit - cursor.
									   ((self readBack: 'o') not and: [
											    cursor := limit - cursor3.
											    true ]) and: [
											   self replaceSlice: 'l'.
											   true ] ] ] ]) and: [
					  among1 = 10 ifTrue: [ self replaceSlice: 'bic' ].
					  among1 = 11 ifTrue: [ self replaceSlice: 'dic' ].
					  among1 = 12 ifTrue: [ self replaceSlice: 'pic' ].
					  among1 = 13 ifTrue: [ self replaceSlice: 'tic' ].
					  among1 = 14 ifTrue: [ self replaceSlice: 'ac' ].
					  among1 = 15 ifTrue: [ self replaceSlice: 'ec' ].
					  among1 = 16 ifTrue: [ self replaceSlice: 'ic' ].
					  among1 = 17 ifTrue: [ self replaceSlice: 'luc' ].
					  among1 = 18 ifTrue: [ self replaceSlice: 'uas' ].
					  among1 = 19 ifTrue: [ self replaceSlice: 'vas' ].
					  among1 = 20 ifTrue: [ self replaceSlice: 'cis' ].
					  among1 = 21 ifTrue: [ self replaceSlice: 'lis' ].
					  among1 = 22 ifTrue: [ self replaceSlice: 'eris' ].
					  among1 = 23 ifTrue: [ self replaceSlice: 'pans' ].
					  (among1 ~= 24 or: [
							   cursor4 := limit - cursor.
							   ((self readBack: 's') not and: [
									    cursor := limit - cursor4.
									    true ]) and: [
									   self replaceSlice: 'ens'.
									   true ] ]) and: [
							  among1 = 25 ifTrue: [ self replaceSlice: 'ons' ].
							  among1 = 26 ifTrue: [ self replaceSlice: 'lus' ].
							  among1 = 27 ifTrue: [ self replaceSlice: 'rus' ].
							  (among1 ~= 28 or: [
									   cursor5 := limit - cursor.
									   ((self readBack: 'p') not and: [
											    cursor := limit - cursor5.
											    true ]) and: [
											   cursor6 := limit - cursor.
											   ((self readBack: 't') not and: [
													    cursor := limit - cursor6.
													    true ]) and: [
													   self replaceSlice: 'hes'.
													   true ] ] ]) and: [
									  among1 = 29 ifTrue: [ self replaceSlice: 'mis' ].
									  (among1 ~= 30 or: [
											   cursor7 := limit - cursor.
											   ((self readBack: 'm') not and: [
													    cursor := limit - cursor7.
													    true ]) and: [
													   self replaceSlice: 'ens'.
													   true ] ]) and: [
											  among1 = 31 ifTrue: [ self replaceSlice: 'ers' ].
											  (among1 ~= 32 or: [
													   cursor8 := limit - cursor.
													   ((self readBack: 'n') not and: [
															    cursor := limit - cursor8.
															    true ]) and: [
															   self replaceSlice: 'es'.
															   true ] ]) and: [
													  among1 = 33 ifTrue: [ self replaceSlice: 'ys' ].
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballLovinsStemmer >> respellAmong1 [

	^ self
		  among: 4
		  endings:
			  #( #( 'iev' 1 ) #( 'uct' 2 ) #( 'umpt' 3 ) #( 'rpt' 4 ) #( 'urs' 5 ) #( 'istr' 6 ) #( 'metr' 7 ) #( 'olv' 8 ) #( 'ul' 9 )
			     #( 'bex' 10 ) #( 'dex' 11 ) #( 'pex' 12 ) #( 'tex' 13 ) #( 'ax' 14 ) #( 'ex' 15 ) #( 'ix' 16 ) #( 'lux' 17 ) #( 'uad'
			        18 ) #( 'vad' 19 ) #( 'cid' 20 ) #( 'lid' 21 ) #( 'erid' 22 ) #( 'pand' 23 ) #( 'end' 24 ) #( 'ond' 25 ) #( 'lud' 26 )
			     #( 'rud' 27 ) #( 'her' 28 ) #( 'mit' 29 ) #( 'ent' 30 ) #( 'ert' 31 ) #( 'et' 32 ) #( 'yt' 33 ) #( 'yz' 33 ) )
]

{ #category : 'routines' }
SnowballLovinsStemmer >> s [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor3 := limit - cursor.
			  (self readBack: 'dr') or: [
					  cursor := limit - cursor3.
					  (self readBack: 't') and: [
							  cursor2 := limit - cursor.
							  (self readBack: 't') not and: [
									  cursor := limit - cursor2.
									  true ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> stem [

	| cursor1 cursor2 cursor3 |
	limitBackward := cursor.
	cursor := limit.
	cursor1 := limit - cursor.
	self endings.
	cursor := limit - cursor1.
	cursor2 := limit - cursor.
	self undouble.
	cursor := limit - cursor2.
	cursor3 := limit - cursor.
	self respell.
	cursor := limit - cursor3.
	cursor := limitBackward.
	^ true
]

{ #category : 'routines' }
SnowballLovinsStemmer >> t [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor3 := limit - cursor.
			  (self readBack: 's') or: [
					  cursor := limit - cursor3.
					  (self readBack: 't') and: [
							  cursor2 := limit - cursor.
							  (self readBack: 'o') not and: [
									  cursor := limit - cursor2.
									  true ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> u [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'l') or: [
					  cursor := limit - cursor2.
					  (self readBack: 'm') or: [
							  cursor := limit - cursor2.
							  (self readBack: 'n') or: [
									  cursor := limit - cursor2.
									  self readBack: 'r' ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> undouble [

	| cursor1 among1 |
	cursor1 := limit - cursor.
	among1 := self findBack: self undoubleAmong1.
	^ (among1 > 0 and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  sliceEnd := cursor.
			  self back and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballLovinsStemmer >> undoubleAmong1 [

	^ self
		  among: 3
		  endings:
		  #( #( 'bb' 1 ) #( 'dd' 1 ) #( 'gg' 1 ) #( 'll' 1 ) #( 'mm' 1 ) #( 'nn' 1 ) #( 'pp' 1 ) #( 'rr' 1 ) #( 'ss' 1 ) #( 'tt' 1 ) )
]

{ #category : 'routines' }
SnowballLovinsStemmer >> v [

	| cursor1 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [ self readBack: 'c' ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> w [

	| cursor1 cursor2 cursor3 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  ((self readBack: 's') not and: [
					   cursor := limit - cursor2.
					   true ]) and: [
					  cursor3 := limit - cursor.
					  (self readBack: 'u') not and: [
							  cursor := limit - cursor3.
							  true ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> x [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'l') or: [
					  cursor := limit - cursor2.
					  (self readBack: 'i') or: [
							  cursor := limit - cursor2.
							  (self readBack: 'e') and: [ self back and: [ self readBack: 'u' ] ] ] ] ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> y [

	| cursor1 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [ self readBack: 'in' ]
]

{ #category : 'routines' }
SnowballLovinsStemmer >> z [

	| cursor1 cursor2 |
	cursor1 := limit - cursor.
	^ ((self hopBack: 2) and: [
			   cursor := limit - cursor1.
			   true ]) and: [
			  cursor2 := limit - cursor.
			  (self readBack: 'f') not and: [
					  cursor := limit - cursor2.
					  true ] ]
]
