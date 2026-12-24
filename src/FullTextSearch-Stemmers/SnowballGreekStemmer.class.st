"
I am the algorithm `greek` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'greek') stem: 'προσωπικής'. ""'προσωπικ'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/greek.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballGreekStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'test1'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballGreekStemmer class >> languageCodes [

	^ #( 'greek' 'el' 'gre' 'ell' )
]

{ #category : 'accessing' }
SnowballGreekStemmer class >> tableCount [

	^ 70
]

{ #category : 'routines' }
SnowballGreekStemmer >> hasMinLength [

	^ current size >= 3
]

{ #category : 'initialization' }
SnowballGreekStemmer >> initialize [

	super initialize.
	test1 := false
]

{ #category : 'routines' }
SnowballGreekStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 cursor15 cursor16 cursor17 cursor18 cursor19 cursor20 cursor21 cursor22 cursor23 cursor24 cursor25 cursor26 cursor27 cursor28 cursor29 cursor30 cursor31 cursor32 cursor33 |
	limitBackward := cursor.
	cursor := limit.
	cursor1 := limit - cursor.
	self tolower.
	cursor := limit - cursor1.
	^ (self hasMinLength and: [
			   test1 := true.
			   cursor2 := limit - cursor.
			   self step1.
			   cursor := limit - cursor2.
			   cursor3 := limit - cursor.
			   self stepS1.
			   cursor := limit - cursor3.
			   cursor4 := limit - cursor.
			   self stepS2.
			   cursor := limit - cursor4.
			   cursor5 := limit - cursor.
			   self stepS3.
			   cursor := limit - cursor5.
			   cursor6 := limit - cursor.
			   self stepS4.
			   cursor := limit - cursor6.
			   cursor7 := limit - cursor.
			   self stepS5.
			   cursor := limit - cursor7.
			   cursor8 := limit - cursor.
			   self stepS6.
			   cursor := limit - cursor8.
			   cursor9 := limit - cursor.
			   self stepS7.
			   cursor := limit - cursor9.
			   cursor10 := limit - cursor.
			   self stepS8.
			   cursor := limit - cursor10.
			   cursor11 := limit - cursor.
			   self stepS9.
			   cursor := limit - cursor11.
			   cursor12 := limit - cursor.
			   self stepS10.
			   cursor := limit - cursor12.
			   cursor13 := limit - cursor.
			   self step2a.
			   cursor := limit - cursor13.
			   cursor14 := limit - cursor.
			   self step2b.
			   cursor := limit - cursor14.
			   cursor15 := limit - cursor.
			   self step2c.
			   cursor := limit - cursor15.
			   cursor16 := limit - cursor.
			   self step2d.
			   cursor := limit - cursor16.
			   cursor17 := limit - cursor.
			   self step3.
			   cursor := limit - cursor17.
			   cursor18 := limit - cursor.
			   self step4.
			   cursor := limit - cursor18.
			   cursor19 := limit - cursor.
			   self step5a.
			   cursor := limit - cursor19.
			   cursor20 := limit - cursor.
			   self step5b.
			   cursor := limit - cursor20.
			   cursor21 := limit - cursor.
			   self step5c.
			   cursor := limit - cursor21.
			   cursor22 := limit - cursor.
			   self step5d.
			   cursor := limit - cursor22.
			   cursor23 := limit - cursor.
			   self step5e.
			   cursor := limit - cursor23.
			   cursor24 := limit - cursor.
			   self step5f.
			   cursor := limit - cursor24.
			   cursor25 := limit - cursor.
			   self step5g.
			   cursor := limit - cursor25.
			   cursor26 := limit - cursor.
			   self step5h.
			   cursor := limit - cursor26.
			   cursor27 := limit - cursor.
			   self step5j.
			   cursor := limit - cursor27.
			   cursor28 := limit - cursor.
			   self step5i.
			   cursor := limit - cursor28.
			   cursor29 := limit - cursor.
			   self step5k.
			   cursor := limit - cursor29.
			   cursor30 := limit - cursor.
			   self step5l.
			   cursor := limit - cursor30.
			   cursor31 := limit - cursor.
			   self step5m.
			   cursor := limit - cursor31.
			   cursor32 := limit - cursor.
			   self step6.
			   cursor := limit - cursor32.
			   cursor33 := limit - cursor.
			   self step7.
			   cursor := limit - cursor33.
			   true ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballGreekStemmer >> step1 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: 'φα' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'σκα' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'ολο' ].
			  among1 = 4 ifTrue: [ self replaceSlice: 'σο' ].
			  among1 = 5 ifTrue: [ self replaceSlice: 'τατο' ].
			  among1 = 6 ifTrue: [ self replaceSlice: 'κρε' ].
			  among1 = 7 ifTrue: [ self replaceSlice: 'περ' ].
			  among1 = 8 ifTrue: [ self replaceSlice: 'τερ' ].
			  among1 = 9 ifTrue: [ self replaceSlice: 'φω' ].
			  among1 = 10 ifTrue: [ self replaceSlice: 'καθεστ' ].
			  among1 = 11 ifTrue: [ self replaceSlice: 'γεγον' ].
			  test1 := false.
			  true ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step1Among1 [

	^ self
		  among: 4
		  endings: #( #( 'φαγια' 1 ) #( 'φαγιου' 1 ) #( 'φαγιων' 1 ) #( 'σκαγια' 2 ) #( 'σκαγιου' 2 ) #( 'σκαγιων' 2 ) #( 'ολογιου'
			        3 ) #( 'ολογια' 3 ) #( 'ολογιων' 3 ) #( 'σογιου' 4 ) #( 'σογια' 4 ) #( 'σογιων' 4 ) #( 'τατογια' 5 ) #( 'τατογιου'
			        5 ) #( 'τατογιων' 5 ) #( 'κρεασ' 6 ) #( 'κρεατοσ' 6 ) #( 'κρεατα' 6 ) #( 'κρεατων' 6 ) #( 'περασ' 7 ) #( 'περατοσ'
			        7 ) #( 'περατη' 7 ) #( 'περατα' 7 ) #( 'περατων' 7 ) #( 'τερασ' 8 ) #( 'τερατοσ' 8 ) #( 'τερατα' 8 ) #( 'τερατων'
			        8 ) #( 'φωσ' 9 ) #( 'φωτοσ' 9 ) #( 'φωτα' 9 ) #( 'φωτων' 9 ) #( 'καθεστωσ' 10 ) #( 'καθεστωτοσ' 10 )
			     #( 'καθεστωτα' 10 ) #( 'καθεστωτων' 10 ) #( 'γεγονοσ' 11 ) #( 'γεγονοτοσ' 11 ) #( 'γεγονοτα' 11 ) #( 'γεγονοτων'
			        11 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step2a [

	| among1 cursor1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step2aAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  cursor1 := limit - cursor.
			  among2 := self findBack: self step2aAmong2.
			  ((among2 > 0) not and: [
					   cursor := limit - cursor1.
					   true ]) and: [
					  self attach: 'αδ'.
					  true ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2aAmong1 [

	^ self among: 27 endings: #( #( 'αδεσ' 1 ) #( 'αδων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2aAmong2 [

	^ self
		  among: 28
		  endings:
			  #( #( 'οκ' 1 ) #( 'μαμ' 1 ) #( 'μαν' 1 ) #( 'μπαμπ' 1 ) #( 'πατερ' 1 ) #( 'γιαγι' 1 ) #( 'νταντ' 1 ) #( 'κυρ' 1 )
			     #( 'θει' 1 ) #( 'πεθερ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step2b [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step2bAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step2bAmong2.
			  among2 > 0 and: [
					  self replaceSlice: 'εδ'.
					  true ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2bAmong1 [

	^ self among: 29 endings: #( #( 'εδεσ' 1 ) #( 'εδων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2bAmong2 [

	^ self
		  among: 30
		  endings: #( #( 'οπ' 1 ) #( 'ιπ' 1 ) #( 'εμπ' 1 ) #( 'υπ' 1 ) #( 'γηπ' 1 ) #( 'δαπ' 1 ) #( 'κρασπ' 1 ) #( 'μιλ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step2c [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step2cAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step2cAmong2.
			  among2 > 0 and: [
					  self replaceSlice: 'ουδ'.
					  true ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2cAmong1 [

	^ self among: 31 endings: #( #( 'ουδεσ' 1 ) #( 'ουδων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2cAmong2 [

	^ self
		  among: 32
		  endings:
			  #( #( 'αρκ' 1 ) #( 'καλιακ' 1 ) #( 'πεταλ' 1 ) #( 'λιχ' 1 ) #( 'πλεξ' 1 ) #( 'σκ' 1 ) #( 'σ' 1 ) #( 'φλ' 1 ) #( 'φρ' 1 )
			     #( 'βελ' 1 ) #( 'λουλ' 1 ) #( 'χν' 1 ) #( 'σπ' 1 ) #( 'τραγ' 1 ) #( 'φε' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step2d [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step2dAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step2dAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ε'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2dAmong1 [

	^ self among: 33 endings: #( #( 'εωσ' 1 ) #( 'εων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step2dAmong2 [

	^ self among: 34 endings: #( #( 'θ' 1 ) #( 'δ' 1 ) #( 'ελ' 1 ) #( 'γαλ' 1 ) #( 'ν' 1 ) #( 'π' 1 ) #( 'ιδ' 1 ) #( 'παρ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step3 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step3Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  (self readBackIn: self v) and: [
					  self replaceSlice: 'ι'.
					  true ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step3Among1 [

	^ self among: 35 endings: #( #( 'ια' 1 ) #( 'ιου' 1 ) #( 'ιων' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step4 [

	| among1 cursor1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step4Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  (((self readBackIn: self v) and: [
					    self replaceSlice: 'ικ'.
					    true ]) or: [
					   cursor := limit - cursor1.
					   sliceEnd := cursor.
					   true ]) and: [
					  sliceStart := cursor.
					  among2 := self findBack: self step4Among2.
					  among2 > 0 and: [
							  cursor <= limitBackward and: [
									  self replaceSlice: 'ικ'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step4Among1 [

	^ self among: 36 endings: #( #( 'ικα' 1 ) #( 'ικο' 1 ) #( 'ικου' 1 ) #( 'ικων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step4Among2 [

	^ self
		  among: 37
		  endings:
			  #( #( 'αλ' 1 ) #( 'αδ' 1 ) #( 'ενδ' 1 ) #( 'αμαν' 1 ) #( 'αμμοχαλ' 1 ) #( 'ηθ' 1 ) #( 'ανηθ' 1 ) #( 'αντιδ' 1 )
			     #( 'φυσ' 1 ) #( 'βρωμ' 1 ) #( 'γερ' 1 ) #( 'εξωδ' 1 ) #( 'καλπ' 1 ) #( 'καλλιν' 1 ) #( 'καταδ' 1 ) #( 'μουλ' 1 )
			     #( 'μπαν' 1 ) #( 'μπαγιατ' 1 ) #( 'μπολ' 1 ) #( 'μποσ' 1 ) #( 'νιτ' 1 ) #( 'ξικ' 1 ) #( 'συνομηλ' 1 ) #( 'πετσ' 1 )
			     #( 'πιτσ' 1 ) #( 'πικαντ' 1 ) #( 'πλιατσ' 1 ) #( 'ποστελν' 1 ) #( 'πρωτοδ' 1 ) #( 'σερτ' 1 ) #( 'συναδ' 1 ) #( 'τσαμ'
			        1 ) #( 'υποδ' 1 ) #( 'φιλον' 1 ) #( 'φυλοδ' 1 ) #( 'χασ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5a [

	| cursor1 cursor2 among1 among2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	(self readBack: 'αγαμε') and: [
			sliceStart := cursor.
			cursor <= limitBackward and: [
					self replaceSlice: 'αγαμ'.
					true ] ].
	cursor := limit - cursor1.
	cursor2 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step5aAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			self replaceSlice: ''.
			test1 := false.
			true ].
	cursor := limit - cursor2.
	sliceEnd := cursor.
	^ (self readBack: 'αμε') and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5aAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'αμ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5aAmong1 [

	^ self among: 38 endings: #( #( 'αγαμε' 1 ) #( 'ησαμε' 1 ) #( 'ουσαμε' 1 ) #( 'ηκαμε' 1 ) #( 'ηθηκαμε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5aAmong2 [

	^ self
		  among: 39
		  endings:
			  #( #( 'αναπ' 1 ) #( 'αποθ' 1 ) #( 'αποκ' 1 ) #( 'αποστ' 1 ) #( 'βουβ' 1 ) #( 'ξεθ' 1 ) #( 'ουλ' 1 ) #( 'πεθ' 1 ) #( 'πικρ'
			        1 ) #( 'ποτ' 1 ) #( 'σιχ' 1 ) #( 'χ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5b [

	| cursor1 among1 among2 cursor2 among3 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step5bAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			self replaceSlice: ''.
			test1 := false.
			sliceEnd := cursor.
			sliceStart := cursor.
			among2 := self findBack: self step5bAmong2.
			among2 > 0 and: [
					cursor <= limitBackward and: [
							self replaceSlice: 'αγαν'.
							true ] ] ].
	cursor := limit - cursor1.
	sliceEnd := cursor.
	^ (self readBack: 'ανε') and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  (((self readBackIn: self v2) and: [
					    self replaceSlice: 'αν'.
					    true ]) or: [
					   cursor := limit - cursor2.
					   sliceEnd := cursor.
					   true ]) and: [
					  sliceStart := cursor.
					  among3 := self findBack: self step5bAmong3.
					  among3 > 0 and: [
							  cursor <= limitBackward and: [
									  self replaceSlice: 'αν'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5bAmong1 [

	^ self
		  among: 41
		  endings: #( #( 'αγανε' 1 ) #( 'ησανε' 1 ) #( 'ουσανε' 1 ) #( 'ιοντανε' 1 ) #( 'ιοτανε' 1 ) #( 'ιουντανε' 1 ) #( 'οντανε'
			        1 ) #( 'οτανε' 1 ) #( 'ουντανε' 1 ) #( 'ηκανε' 1 ) #( 'ηθηκανε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5bAmong2 [

	^ self among: 40 endings: #( #( 'τρ' 1 ) #( 'τσ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5bAmong3 [

	^ self
		  among: 42
		  endings:
			  #( #( 'βετερ' 1 ) #( 'βουλκ' 1 ) #( 'βραχμ' 1 ) #( 'γ' 1 ) #( 'δραδουμ' 1 ) #( 'θ' 1 ) #( 'καλπουζ' 1 ) #( 'καστελ' 1 )
			     #( 'κορμορ' 1 ) #( 'λαοπλ' 1 ) #( 'μωαμεθ' 1 ) #( 'μ' 1 ) #( 'μουσουλμ' 1 ) #( 'ν' 1 ) #( 'ουλ' 1 ) #( 'π' 1 ) #( 'πελεκ'
			        1 ) #( 'πλ' 1 ) #( 'πολισ' 1 ) #( 'πορτολ' 1 ) #( 'σαρακατσ' 1 ) #( 'σουλτ' 1 ) #( 'τσαρλατ' 1 ) #( 'ορφ' 1 )
			     #( 'τσιγγ' 1 ) #( 'τσοπ' 1 ) #( 'φωτοστεφ' 1 ) #( 'χ' 1 ) #( 'ψυχοπλ' 1 ) #( 'αγ' 1 ) #( 'γαλ' 1 ) #( 'γερ' 1 )
			     #( 'δεκ' 1 ) #( 'διπλ' 1 ) #( 'αμερικαν' 1 ) #( 'ουρ' 1 ) #( 'πιθ' 1 ) #( 'πουριτ' 1 ) #( 'σ' 1 ) #( 'ζωντ' 1 )
			     #( 'ικ' 1 ) #( 'καστ' 1 ) #( 'κοπ' 1 ) #( 'λιχ' 1 ) #( 'λουθηρ' 1 ) #( 'μαιντ' 1 ) #( 'μελ' 1 ) #( 'σιγ' 1 ) #( 'σπ' 1 )
			     #( 'στεγ' 1 ) #( 'τραγ' 1 ) #( 'τσαγ' 1 ) #( 'φ' 1 ) #( 'ερ' 1 ) #( 'αδαπ' 1 ) #( 'αθιγγ' 1 ) #( 'αμηχ' 1 ) #( 'ανικ'
			        1 ) #( 'ανοργ' 1 ) #( 'απηγ' 1 ) #( 'απιθ' 1 ) #( 'ατσιγγ' 1 ) #( 'βασ' 1 ) #( 'βασκ' 1 ) #( 'βαθυγαλ' 1 )
			     #( 'βιομηχ' 1 ) #( 'βραχυκ' 1 ) #( 'διατ' 1 ) #( 'διαφ' 1 ) #( 'ενοργ' 1 ) #( 'θυσ' 1 ) #( 'καπνοβιομηχ' 1 )
			     #( 'καταγαλ' 1 ) #( 'κλιβ' 1 ) #( 'κοιλαρφ' 1 ) #( 'λιβ' 1 ) #( 'μεγλοβιομηχ' 1 ) #( 'μικροβιομηχ' 1 )
			     #( 'νταβ' 1 ) #( 'ξηροκλιβ' 1 ) #( 'ολιγοδαμ' 1 ) #( 'ολογαλ' 1 ) #( 'πενταρφ' 1 ) #( 'περηφ' 1 ) #( 'περιτρ' 1 )
			     #( 'πλατ' 1 ) #( 'πολυδαπ' 1 ) #( 'πολυμηχ' 1 ) #( 'στεφ' 1 ) #( 'ταβ' 1 ) #( 'τετ' 1 ) #( 'υπερηφ' 1 ) #( 'υποκοπ'
			        1 ) #( 'χαμηλοδαπ' 1 ) #( 'ψηλοταβ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5c [

	| cursor1 among1 among2 cursor2 among3 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step5cAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			self replaceSlice: ''.
			test1 := false.
			true ].
	cursor := limit - cursor1.
	sliceEnd := cursor.
	^ (self readBack: 'ετε') and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  (((self readBackIn: self v2) and: [
					    self replaceSlice: 'ετ'.
					    true ]) or: [
					   cursor := limit - cursor2.
					   sliceEnd := cursor.
					   sliceStart := cursor.
					   among2 := self findBack: self step5cAmong2.
					   (among2 > 0 and: [
							    self replaceSlice: 'ετ'.
							    true ]) or: [
							   cursor := limit - cursor2.
							   sliceEnd := cursor.
							   true ] ]) and: [
					  sliceStart := cursor.
					  among3 := self findBack: self step5cAmong3.
					  among3 > 0 and: [
							  cursor <= limitBackward and: [
									  self replaceSlice: 'ετ'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5cAmong1 [

	^ self among: 43 endings: #( #( 'ησετε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5cAmong2 [

	^ self
		  among: 44
		  endings:
			  #( #( 'οδ' 1 ) #( 'αιρ' 1 ) #( 'φορ' 1 ) #( 'ταθ' 1 ) #( 'διαθ' 1 ) #( 'σχ' 1 ) #( 'ενδ' 1 ) #( 'ευρ' 1 ) #( 'τιθ' 1 )
			     #( 'υπερθ' 1 ) #( 'ραθ' 1 ) #( 'ενθ' 1 ) #( 'ροθ' 1 ) #( 'σθ' 1 ) #( 'πυρ' 1 ) #( 'αιν' 1 ) #( 'συνδ' 1 ) #( 'συν' 1 )
			     #( 'συνθ' 1 ) #( 'χωρ' 1 ) #( 'πον' 1 ) #( 'βρ' 1 ) #( 'καθ' 1 ) #( 'ευθ' 1 ) #( 'εκθ' 1 ) #( 'νετ' 1 ) #( 'ρον' 1 )
			     #( 'αρκ' 1 ) #( 'βαρ' 1 ) #( 'βολ' 1 ) #( 'ωφελ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5cAmong3 [

	^ self
		  among: 45
		  endings:
			  #( #( 'αβαρ' 1 ) #( 'βεν' 1 ) #( 'εναρ' 1 ) #( 'αβρ' 1 ) #( 'αδ' 1 ) #( 'αθ' 1 ) #( 'αν' 1 ) #( 'απλ' 1 ) #( 'βαρον' 1 )
			     #( 'ντρ' 1 ) #( 'σκ' 1 ) #( 'κοπ' 1 ) #( 'μπορ' 1 ) #( 'νιφ' 1 ) #( 'παγ' 1 ) #( 'παρακαλ' 1 ) #( 'σερπ' 1 ) #( 'σκελ'
			        1 ) #( 'συρφ' 1 ) #( 'τοκ' 1 ) #( 'υ' 1 ) #( 'δ' 1 ) #( 'εμ' 1 ) #( 'θαρρ' 1 ) #( 'θ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5d [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step5dAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  ((self readBack: 'αρχ') and: [
					   cursor <= limitBackward and: [
							   self replaceSlice: 'οντ'.
							   true ] ]) or: [
					  cursor := limit - cursor1.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  (self readBack: 'κρε') and: [
							  self replaceSlice: 'ωντ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5dAmong1 [

	^ self among: 46 endings: #( #( 'οντασ' 1 ) #( 'ωντασ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5e [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step5eAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  (self readBack: 'ον') and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ομαστ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5eAmong1 [

	^ self among: 47 endings: #( #( 'ομαστε' 1 ) #( 'ιομαστε' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5f [

	| cursor1 among1 among2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	(self readBack: 'ιεστε') and: [
			sliceStart := cursor.
			self replaceSlice: ''.
			test1 := false.
			sliceEnd := cursor.
			sliceStart := cursor.
			among1 := self findBack: self step5fAmong1.
			among1 > 0 and: [
					cursor <= limitBackward and: [
							self replaceSlice: 'ιεστ'.
							true ] ] ].
	cursor := limit - cursor1.
	sliceEnd := cursor.
	^ (self readBack: 'εστε') and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5fAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ιεστ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5fAmong1 [

	^ self among: 48 endings: #( #( 'π' 1 ) #( 'απ' 1 ) #( 'συμπ' 1 ) #( 'ασυμπ' 1 ) #( 'ακαταπ' 1 ) #( 'αμεταμφ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5fAmong2 [

	^ self
		  among: 49
		  endings:
		  #( #( 'αλ' 1 ) #( 'αρ' 1 ) #( 'εκτελ' 1 ) #( 'ζ' 1 ) #( 'μ' 1 ) #( 'ξ' 1 ) #( 'παρακαλ' 1 ) #( 'προ' 1 ) #( 'νισ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5g [

	| cursor1 among1 among2 among3 among4 cursor2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step5gAmong1.
	among1 > 0 and: [
			sliceStart := cursor.
			self replaceSlice: ''.
			test1 := false.
			true ].
	cursor := limit - cursor1.
	sliceEnd := cursor.
	among2 := self findBack: self step5gAmong2.
	^ among2 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among3 := self findBack: self step5gAmong3.
			  (among3 > 0 and: [
					   self replaceSlice: 'ηκ'.
					   true ]) or: [
					  cursor := limit - cursor2.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  among4 := self findBack: self step5gAmong4.
					  among4 > 0 and: [
							  cursor <= limitBackward and: [
									  self replaceSlice: 'ηκ'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5gAmong1 [

	^ self among: 50 endings: #( #( 'ηθηκα' 1 ) #( 'ηθηκεσ' 1 ) #( 'ηθηκε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5gAmong2 [

	^ self among: 53 endings: #( #( 'ηκα' 1 ) #( 'ηκεσ' 1 ) #( 'ηκε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5gAmong3 [

	^ self among: 51 endings: #( #( 'σκωλ' 1 ) #( 'σκουλ' 1 ) #( 'ναρθ' 1 ) #( 'σφ' 1 ) #( 'οθ' 1 ) #( 'πιθ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5gAmong4 [

	^ self among: 52 endings: #( #( 'διαθ' 1 ) #( 'θ' 1 ) #( 'παρακαταθ' 1 ) #( 'προσθ' 1 ) #( 'συνθ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5h [

	| among1 among2 among3 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self step5hAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5hAmong2.
			  (among2 > 0 and: [
					   self replaceSlice: 'ουσ'.
					   true ]) or: [
					  cursor := limit - cursor1.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  among3 := self findBack: self step5hAmong3.
					  among3 > 0 and: [
							  cursor <= limitBackward and: [
									  self replaceSlice: 'ουσ'.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5hAmong1 [

	^ self among: 56 endings: #( #( 'ουσα' 1 ) #( 'ουσεσ' 1 ) #( 'ουσε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5hAmong2 [

	^ self
		  among: 54
		  endings:
			  #( #( 'ποδαρ' 1 ) #( 'βλεπ' 1 ) #( 'πανταχ' 1 ) #( 'φρυδ' 1 ) #( 'μαντιλ' 1 ) #( 'μαλλ' 1 ) #( 'κυματ' 1 ) #( 'λαχ' 1 )
			     #( 'ληγ' 1 ) #( 'φαγ' 1 ) #( 'ομ' 1 ) #( 'πρωτ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5hAmong3 [

	^ self
		  among: 55
		  endings:
			  #( #( 'φαρμακ' 1 ) #( 'χαδ' 1 ) #( 'αγκ' 1 ) #( 'αναρρ' 1 ) #( 'βρομ' 1 ) #( 'εκλιπ' 1 ) #( 'λαμπιδ' 1 ) #( 'λεχ' 1 )
			     #( 'μ' 1 ) #( 'πατ' 1 ) #( 'ρ' 1 ) #( 'λ' 1 ) #( 'μεδ' 1 ) #( 'μεσαζ' 1 ) #( 'υποτειν' 1 ) #( 'αμ' 1 ) #( 'αιθ' 1 )
			     #( 'ανηκ' 1 ) #( 'δεσποζ' 1 ) #( 'ενδιαφερ' 1 ) #( 'δε' 1 ) #( 'δευτερευ' 1 ) #( 'καθαρευ' 1 ) #( 'πλε' 1 ) #( 'τσα' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5i [

	| among1 among2 among3 cursor1 cursor2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5iAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor2 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  ((self readBack: 'κολλ') and: [
					   self replaceSlice: 'αγ'.
					   true ]) or: [
					  cursor := limit - cursor2.
					  cursor1 := limit - cursor.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  among2 := self findBack: self step5iAmong2.
					  (among2 > 0 and: [
							   among2 = 2 ifTrue: [ self replaceSlice: 'αγ' ].
							   true ]) or: [
							  cursor := limit - cursor1.
							  sliceEnd := cursor.
							  sliceStart := cursor.
							  among3 := self findBack: self step5iAmong3.
							  among3 > 0 and: [
									  cursor <= limitBackward and: [
											  self replaceSlice: 'αγ'.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5iAmong1 [

	^ self among: 59 endings: #( #( 'αγα' 1 ) #( 'αγεσ' 1 ) #( 'αγε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5iAmong2 [

	^ self
		  among: 57
		  endings:
			  #( #( 'ψοφ' 1 ) #( 'ναυλοχ' 1 ) #( 'οφ' 2 ) #( 'πελ' 2 ) #( 'χορτ' 2 ) #( 'λλ' 2 ) #( 'σφ' 2 ) #( 'ρπ' 2 ) #( 'φρ' 2 )
			     #( 'πρ' 2 ) #( 'λοχ' 2 ) #( 'σμην' 2 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5iAmong3 [

	^ self
		  among: 58
		  endings:
			  #( #( 'αβαστ' 1 ) #( 'πολυφ' 1 ) #( 'αδηφ' 1 ) #( 'παμφ' 1 ) #( 'ρ' 1 ) #( 'ασπ' 1 ) #( 'αφ' 1 ) #( 'αμαλ' 1 ) #( 'αμαλλι'
			        1 ) #( 'ανυστ' 1 ) #( 'απερ' 1 ) #( 'ασπαρ' 1 ) #( 'αχαρ' 1 ) #( 'δερβεν' 1 ) #( 'δροσοπ' 1 ) #( 'ξεφ' 1 ) #( 'νεοπ'
			        1 ) #( 'νομοτ' 1 ) #( 'ολοπ' 1 ) #( 'ομοτ' 1 ) #( 'προστ' 1 ) #( 'προσωποπ' 1 ) #( 'συμπ' 1 ) #( 'συντ' 1 )
			     #( 'τ' 1 ) #( 'υποτ' 1 ) #( 'χαρ' 1 ) #( 'αειπ' 1 ) #( 'αιμοστ' 1 ) #( 'ανυπ' 1 ) #( 'αποτ' 1 ) #( 'αρτιπ' 1 )
			     #( 'διατ' 1 ) #( 'εν' 1 ) #( 'επιτ' 1 ) #( 'κροκαλοπ' 1 ) #( 'σιδηροπ' 1 ) #( 'λ' 1 ) #( 'ναυ' 1 ) #( 'ουλαμ' 1 )
			     #( 'ουρ' 1 ) #( 'π' 1 ) #( 'τρ' 1 ) #( 'μ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5j [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5jAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5jAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ησ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5jAmong1 [

	^ self among: 60 endings: #( #( 'ησε' 1 ) #( 'ησου' 1 ) #( 'ησα' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5jAmong2 [

	^ self among: 61 endings: #( #( 'ν' 1 ) #( 'χερσον' 1 ) #( 'δωδεκαν' 1 ) #( 'ερημον' 1 ) #( 'μεγαλον' 1 ) #( 'επταν' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5k [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5kAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5kAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ηστ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5kAmong1 [

	^ self among: 62 endings: #( #( 'ηστε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5kAmong2 [

	^ self
		  among: 63
		  endings:
			  #( #( 'ασβ' 1 ) #( 'σβ' 1 ) #( 'αχρ' 1 ) #( 'χρ' 1 ) #( 'απλ' 1 ) #( 'αειμν' 1 ) #( 'δυσχρ' 1 ) #( 'ευχρ' 1 ) #( 'κοινοχρ'
			        1 ) #( 'παλιμψ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5l [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5lAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5lAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ουν'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5lAmong1 [

	^ self among: 64 endings: #( #( 'ουνε' 1 ) #( 'ησουνε' 1 ) #( 'ηθουνε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5lAmong2 [

	^ self among: 65 endings: #( #( 'ν' 1 ) #( 'ρ' 1 ) #( 'σπι' 1 ) #( 'στραβομουτσ' 1 ) #( 'κακομουτσ' 1 ) #( 'εξων' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step5m [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self step5mAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self step5mAmong2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ουμ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5mAmong1 [

	^ self among: 66 endings: #( #( 'ουμε' 1 ) #( 'ησουμε' 1 ) #( 'ηθουμε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step5mAmong2 [

	^ self
		  among: 67
		  endings: #( #( 'παρασουσ' 1 ) #( 'φ' 1 ) #( 'χ' 1 ) #( 'ωριοπλ' 1 ) #( 'αζ' 1 ) #( 'αλλοσουσ' 1 ) #( 'ασουσ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step6 [

	| cursor1 among1 among2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self step6Among1.
	among1 > 0 and: [
			sliceStart := cursor.
			self replaceSlice: 'μα'.
			true ].
	cursor := limit - cursor1.
	^ test1 and: [
			  sliceEnd := cursor.
			  among2 := self findBack: self step6Among2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step6Among1 [

	^ self among: 68 endings: #( #( 'ματα' 1 ) #( 'ματων' 1 ) #( 'ματοσ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> step6Among2 [

	^ self
		  among: 69
		  endings:
			  #( #( 'α' 1 ) #( 'αγατε' 1 ) #( 'αγαν' 1 ) #( 'αει' 1 ) #( 'αμαι' 1 ) #( 'αν' 1 ) #( 'ασ' 1 ) #( 'ασαι' 1 ) #( 'αται' 1 )
			     #( 'αω' 1 ) #( 'ε' 1 ) #( 'ει' 1 ) #( 'εισ' 1 ) #( 'ειτε' 1 ) #( 'εσαι' 1 ) #( 'εσ' 1 ) #( 'εται' 1 ) #( 'ι' 1 )
			     #( 'ιεμαι' 1 ) #( 'ιεμαστε' 1 ) #( 'ιεται' 1 ) #( 'ιεσαι' 1 ) #( 'ιεσαστε' 1 ) #( 'ιομασταν' 1 ) #( 'ιομουν' 1 )
			     #( 'ιομουνα' 1 ) #( 'ιονταν' 1 ) #( 'ιοντουσαν' 1 ) #( 'ιοσασταν' 1 ) #( 'ιοσαστε' 1 ) #( 'ιοσουν' 1 ) #( 'ιοσουνα'
			        1 ) #( 'ιοταν' 1 ) #( 'ιουμα' 1 ) #( 'ιουμαστε' 1 ) #( 'ιουνται' 1 ) #( 'ιουνταν' 1 ) #( 'η' 1 ) #( 'ηδεσ' 1 )
			     #( 'ηδων' 1 ) #( 'ηθει' 1 ) #( 'ηθεισ' 1 ) #( 'ηθειτε' 1 ) #( 'ηθηκατε' 1 ) #( 'ηθηκαν' 1 ) #( 'ηθουν' 1 ) #( 'ηθω' 1 )
			     #( 'ηκατε' 1 ) #( 'ηκαν' 1 ) #( 'ησ' 1 ) #( 'ησαν' 1 ) #( 'ησατε' 1 ) #( 'ησει' 1 ) #( 'ησεσ' 1 ) #( 'ησουν' 1 )
			     #( 'ησω' 1 ) #( 'ο' 1 ) #( 'οι' 1 ) #( 'ομαι' 1 ) #( 'ομασταν' 1 ) #( 'ομουν' 1 ) #( 'ομουνα' 1 ) #( 'ονται' 1 )
			     #( 'ονταν' 1 ) #( 'οντουσαν' 1 ) #( 'οσ' 1 ) #( 'οσασταν' 1 ) #( 'οσαστε' 1 ) #( 'οσουν' 1 ) #( 'οσουνα' 1 )
			     #( 'οταν' 1 ) #( 'ου' 1 ) #( 'ουμαι' 1 ) #( 'ουμαστε' 1 ) #( 'ουν' 1 ) #( 'ουνται' 1 ) #( 'ουνταν' 1 ) #( 'ουσ' 1 )
			     #( 'ουσαν' 1 ) #( 'ουσατε' 1 ) #( 'υ' 1 ) #( 'υσ' 1 ) #( 'ω' 1 ) #( 'ων' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> step7 [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self step7Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> step7Among1 [

	^ self
		  among: 70
		  endings:
		  #( #( 'εστερ' 1 ) #( 'εστατ' 1 ) #( 'οτερ' 1 ) #( 'οτατ' 1 ) #( 'υτερ' 1 ) #( 'υτατ' 1 ) #( 'ωτερ' 1 ) #( 'ωτατ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS1 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS1Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS1Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  among2 = 1 ifTrue: [ self replaceSlice: 'ι' ].
							  among2 = 2 ifTrue: [ self replaceSlice: 'ιζ' ].
							  true ] ] ]
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS10 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS10Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS10Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ισκ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS10Among1 [

	^ self among: 26 endings: #( #( 'ισκοσ' 1 ) #( 'ισκου' 1 ) #( 'ισκο' 1 ) #( 'ισκε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS10Among2 [

	^ self among: 25 endings: #( #( 'δ' 1 ) #( 'ιβ' 1 ) #( 'μην' 1 ) #( 'ρ' 1 ) #( 'φραγκ' 1 ) #( 'λυκ' 1 ) #( 'οβελ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS1Among1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'ιζα' 1 ) #( 'ιζεσ' 1 ) #( 'ιζε' 1 ) #( 'ιζαμε' 1 ) #( 'ιζατε' 1 ) #( 'ιζαν' 1 ) #( 'ιζανε' 1 ) #( 'ιζω' 1 )
			     #( 'ιζεισ' 1 ) #( 'ιζει' 1 ) #( 'ιζουμε' 1 ) #( 'ιζετε' 1 ) #( 'ιζουν' 1 ) #( 'ιζουνε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS1Among2 [

	^ self
		  among: 5
		  endings:
			  #( #( 'αναμπα' 1 ) #( 'εμπα' 1 ) #( 'επα' 1 ) #( 'ξαναπα' 1 ) #( 'πα' 1 ) #( 'περιπα' 1 ) #( 'αθρο' 1 ) #( 'συναθρο'
			        1 ) #( 'δανε' 1 ) #( 'μαρκ' 2 ) #( 'κορν' 2 ) #( 'αμπαρ' 2 ) #( 'αρρ' 2 ) #( 'βαθυρι' 2 ) #( 'βαρκ' 2 ) #( 'β' 2 )
			     #( 'βολβορ' 2 ) #( 'γκρ' 2 ) #( 'γλυκορ' 2 ) #( 'γλυκυρ' 2 ) #( 'ιμπ' 2 ) #( 'λ' 2 ) #( 'λου' 2 ) #( 'μαρ' 2 )
			     #( 'μ' 2 ) #( 'πρ' 2 ) #( 'μπρ' 2 ) #( 'πολυρ' 2 ) #( 'π' 2 ) #( 'ρ' 2 ) #( 'πιπερορ' 2 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS2 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS2Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS2Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ων'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS2Among1 [

	^ self
		  among: 8
		  endings: #( #( 'ωθηκα' 1 ) #( 'ωθηκεσ' 1 ) #( 'ωθηκε' 1 ) #( 'ωθηκαμε' 1 ) #( 'ωθηκατε' 1 ) #( 'ωθηκαν' 1 ) #( 'ωθηκανε'
		        1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS2Among2 [

	^ self among: 7 endings: #( #( 'αλ' 1 ) #( 'βι' 1 ) #( 'εν' 1 ) #( 'υψ' 1 ) #( 'λι' 1 ) #( 'ζω' 1 ) #( 'σ' 1 ) #( 'χ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS3 [

	| cursor1 among1 among2 |
	cursor1 := limit - cursor.
	sliceEnd := cursor.
	^ (((self readBack: 'ισα') and: [
			    sliceStart := cursor.
			    cursor <= limitBackward and: [
					    self replaceSlice: 'ισ'.
					    true ] ]) or: [
			   cursor := limit - cursor1.
			   sliceEnd := cursor.
			   true ]) and: [
			  among1 := self findBack: self stepS3Among1.
			  among1 > 0 and: [
					  sliceStart := cursor.
					  self replaceSlice: ''.
					  test1 := false.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  among2 := self findBack: self stepS3Among2.
					  among2 > 0 and: [
							  cursor <= limitBackward and: [
									  among2 = 1 ifTrue: [ self replaceSlice: 'ι' ].
									  among2 = 2 ifTrue: [ self replaceSlice: 'ισ' ].
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS3Among1 [

	^ self among: 10 endings: #( #( 'ισα' 1 ) #( 'ισεσ' 1 ) #( 'ισε' 1 ) #( 'ισαμε' 1 ) #( 'ισατε' 1 ) #( 'ισαν' 1 ) #( 'ισανε'
	        1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS3Among2 [

	^ self
		  among: 9
		  endings:
			  #( #( 'αναμπα' 1 ) #( 'αθρο' 1 ) #( 'εμπα' 1 ) #( 'εσε' 1 ) #( 'εσωκλε' 1 ) #( 'επα' 1 ) #( 'ξαναπα' 1 ) #( 'επε' 1 )
			     #( 'περιπα' 1 ) #( 'συναθρο' 1 ) #( 'δανε' 1 ) #( 'κλε' 1 ) #( 'χαρτοπα' 1 ) #( 'εξαρχα' 1 ) #( 'μετεπε' 1 )
			     #( 'αποκλε' 1 ) #( 'απεκλε' 1 ) #( 'εκλε' 1 ) #( 'πε' 1 ) #( 'αν' 2 ) #( 'αφ' 2 ) #( 'γε' 2 ) #( 'γιγαντοαφ' 2 )
			     #( 'γκε' 2 ) #( 'δημοκρατ' 2 ) #( 'κομ' 2 ) #( 'γκ' 2 ) #( 'μ' 2 ) #( 'π' 2 ) #( 'πουκαμ' 2 ) #( 'ολο' 2 ) #( 'λαρ' 2 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS4 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS4Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS4Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'ι'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS4Among1 [

	^ self
		  among: 12
		  endings: #( #( 'ισω' 1 ) #( 'ισεισ' 1 ) #( 'ισει' 1 ) #( 'ισουμε' 1 ) #( 'ισετε' 1 ) #( 'ισουν' 1 ) #( 'ισουνε' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS4Among2 [

	^ self
		  among: 11
		  endings:
			  #( #( 'αναμπα' 1 ) #( 'εμπα' 1 ) #( 'εσε' 1 ) #( 'εσωκλε' 1 ) #( 'επα' 1 ) #( 'ξαναπα' 1 ) #( 'επε' 1 ) #( 'περιπα' 1 )
			     #( 'αθρο' 1 ) #( 'συναθρο' 1 ) #( 'δανε' 1 ) #( 'κλε' 1 ) #( 'χαρτοπα' 1 ) #( 'εξαρχα' 1 ) #( 'μετεπε' 1 ) #( 'αποκλε'
			        1 ) #( 'απεκλε' 1 ) #( 'εκλε' 1 ) #( 'πε' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS5 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS5Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS5Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  among2 = 1 ifTrue: [ self replaceSlice: 'ι' ].
							  among2 = 2 ifTrue: [ self replaceSlice: 'ιστ' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS5Among1 [

	^ self
		  among: 14
		  endings:
			  #( #( 'ιστοσ' 1 ) #( 'ιστου' 1 ) #( 'ιστο' 1 ) #( 'ιστε' 1 ) #( 'ιστοι' 1 ) #( 'ιστων' 1 ) #( 'ιστουσ' 1 ) #( 'ιστη' 1 )
			     #( 'ιστησ' 1 ) #( 'ιστα' 1 ) #( 'ιστεσ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS5Among2 [

	^ self
		  among: 13
		  endings:
			  #( #( 'δανε' 1 ) #( 'συναθρο' 1 ) #( 'κλε' 1 ) #( 'σε' 1 ) #( 'εσωκλε' 1 ) #( 'ασε' 1 ) #( 'πλε' 1 ) #( 'μ' 2 ) #( 'π' 2 )
			     #( 'απ' 2 ) #( 'αρ' 2 ) #( 'ηδ' 2 ) #( 'κτ' 2 ) #( 'σκ' 2 ) #( 'σχ' 2 ) #( 'υψ' 2 ) #( 'φα' 2 ) #( 'χρ' 2 ) #( 'χτ' 2 )
			     #( 'ακτ' 2 ) #( 'αορ' 2 ) #( 'ασχ' 2 ) #( 'ατα' 2 ) #( 'αχν' 2 ) #( 'αχτ' 2 ) #( 'γεμ' 2 ) #( 'γυρ' 2 ) #( 'εμπ' 2 )
			     #( 'ευπ' 2 ) #( 'εχθ' 2 ) #( 'ηφα' 2 ) #( 'καθ' 2 ) #( 'κακ' 2 ) #( 'κυλ' 2 ) #( 'λυγ' 2 ) #( 'μακ' 2 ) #( 'μεγ' 2 )
			     #( 'ταχ' 2 ) #( 'φιλ' 2 ) #( 'χωρ' 2 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS6 [

	| among1 among2 among3 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS6Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS6Among2.
			  (among2 > 0 and: [
					   cursor <= limitBackward and: [
							   among2 = 1 ifTrue: [ self replaceSlice: 'ισμ' ].
							   among2 = 2 ifTrue: [ self replaceSlice: 'ι' ].
							   true ] ]) or: [
					  cursor := limit - cursor1.
					  sliceEnd := cursor.
					  among3 := self findBack: self stepS6Among3.
					  among3 > 0 and: [
							  sliceStart := cursor.
							  among3 = 1 ifTrue: [ self replaceSlice: 'αγνωστ' ].
							  among3 = 2 ifTrue: [ self replaceSlice: 'ατομ' ].
							  among3 = 3 ifTrue: [ self replaceSlice: 'γνωστ' ].
							  among3 = 4 ifTrue: [ self replaceSlice: 'εθν' ].
							  among3 = 5 ifTrue: [ self replaceSlice: 'εκλεκτ' ].
							  among3 = 6 ifTrue: [ self replaceSlice: 'σκεπτ' ].
							  among3 = 7 ifTrue: [ self replaceSlice: 'τοπ' ].
							  among3 = 8 ifTrue: [ self replaceSlice: 'αλεξανδρ' ].
							  among3 = 9 ifTrue: [ self replaceSlice: 'βυζαντ' ].
							  among3 = 10 ifTrue: [ self replaceSlice: 'θεατρ' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS6Among1 [

	^ self among: 17 endings: #( #( 'ισμο' 1 ) #( 'ισμοι' 1 ) #( 'ισμοσ' 1 ) #( 'ισμου' 1 ) #( 'ισμουσ' 1 ) #( 'ισμων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS6Among2 [

	^ self
		  among: 15
		  endings: #( #( 'σε' 1 ) #( 'μετασε' 1 ) #( 'μικροσε' 1 ) #( 'εγκλε' 1 ) #( 'αποκλε' 1 ) #( 'δανε' 2 ) #( 'αντιδανε' 2 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS6Among3 [

	^ self
		  among: 16
		  endings:
			  #( #( 'αγνωστικ' 1 ) #( 'ατομικ' 2 ) #( 'γνωστικ' 3 ) #( 'εθνικ' 4 ) #( 'εκλεκτικ' 5 ) #( 'σκεπτικ' 6 ) #( 'τοπικ' 7 )
			     #( 'αλεξανδριν' 8 ) #( 'βυζαντιν' 9 ) #( 'θεατριν' 10 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS7 [

	| among1 among2 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS7Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS7Among2.
			  among2 > 0 and: [
					  cursor <= limitBackward and: [
							  self replaceSlice: 'αρακ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS7Among1 [

	^ self among: 19 endings: #( #( 'αρακι' 1 ) #( 'αρακια' 1 ) #( 'ουδακι' 1 ) #( 'ουδακια' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS7Among2 [

	^ self among: 18 endings: #( #( 'σ' 1 ) #( 'χ' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS8 [

	| among1 among2 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS8Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS8Among2.
			  (among2 > 0 and: [
					   cursor <= limitBackward and: [
							   among2 = 1 ifTrue: [ self replaceSlice: 'ακ' ].
							   among2 = 2 ifTrue: [ self replaceSlice: 'ιτσ' ].
							   true ] ]) or: [
					  cursor := limit - cursor1.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  (self readBack: 'κορ') and: [
							  self replaceSlice: 'ιτσ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS8Among1 [

	^ self
		  among: 21
		  endings:
		  #( #( 'ακι' 1 ) #( 'ακια' 1 ) #( 'ιτσα' 1 ) #( 'ιτσασ' 1 ) #( 'ιτσεσ' 1 ) #( 'ιτσων' 1 ) #( 'αρακι' 1 ) #( 'αρακια' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS8Among2 [

	^ self
		  among: 20
		  endings:
			  #( #( 'βαμβ' 1 ) #( 'βρ' 1 ) #( 'καιμ' 1 ) #( 'κον' 1 ) #( 'κορ' 1 ) #( 'λαβρ' 1 ) #( 'λουλ' 1 ) #( 'μερ' 1 ) #( 'μουστ'
			        1 ) #( 'ναγκασ' 1 ) #( 'πλ' 1 ) #( 'ρ' 1 ) #( 'ρυ' 1 ) #( 'σ' 1 ) #( 'σκ' 1 ) #( 'σοκ' 1 ) #( 'σπαν' 1 ) #( 'τζ' 1 )
			     #( 'φαρμ' 1 ) #( 'χ' 1 ) #( 'καπακ' 1 ) #( 'αλισφ' 1 ) #( 'αμβρ' 1 ) #( 'ανθρ' 1 ) #( 'κ' 1 ) #( 'φυλ' 1 ) #( 'κατραπ'
			        1 ) #( 'κλιμ' 1 ) #( 'μαλ' 1 ) #( 'σλοβ' 1 ) #( 'φ' 1 ) #( 'σφ' 1 ) #( 'τσεχοσλοβ' 1 ) #( 'β' 2 ) #( 'βαλ' 2 )
			     #( 'γιαν' 2 ) #( 'γλ' 2 ) #( 'ζ' 2 ) #( 'ηγουμεν' 2 ) #( 'καρδ' 2 ) #( 'μακρυν' 2 ) #( 'νυφ' 2 ) #( 'πατερ' 2 )
			     #( 'π' 2 ) #( 'τοσ' 2 ) #( 'τριπολ' 2 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> stepS9 [

	| among1 among2 among3 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self stepS9Among1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  test1 := false.
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  sliceStart := cursor.
			  among2 := self findBack: self stepS9Among2.
			  (among2 > 0 and: [
					   cursor <= limitBackward and: [
							   self replaceSlice: 'ιδ'.
							   true ] ]) or: [
					  cursor := limit - cursor1.
					  sliceEnd := cursor.
					  sliceStart := cursor.
					  among3 := self findBack: self stepS9Among3.
					  among3 > 0 and: [
							  self replaceSlice: 'ιδ'.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS9Among1 [

	^ self among: 24 endings: #( #( 'ιδιο' 1 ) #( 'ιδια' 1 ) #( 'ιδιων' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS9Among2 [

	^ self among: 22 endings: #( #( 'αιφν' 1 ) #( 'ιρ' 1 ) #( 'ολο' 1 ) #( 'ψαλ' 1 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> stepS9Among3 [

	^ self among: 23 endings: #( #( 'ε' 1 ) #( 'παιχν' 1 ) )
]

{ #category : 'routines' }
SnowballGreekStemmer >> tolower [

	| cursor1 among1 |
	[
		cursor1 := limit - cursor.
		sliceEnd := cursor.
		among1 := self findBack: self tolowerAmong1.
		among1 > 0 and: [
				sliceStart := cursor.
				among1 = 1 ifTrue: [ self replaceSlice: 'α' ].
				among1 = 2 ifTrue: [ self replaceSlice: 'β' ].
				among1 = 3 ifTrue: [ self replaceSlice: 'γ' ].
				among1 = 4 ifTrue: [ self replaceSlice: 'δ' ].
				among1 = 5 ifTrue: [ self replaceSlice: 'ε' ].
				among1 = 6 ifTrue: [ self replaceSlice: 'ζ' ].
				among1 = 7 ifTrue: [ self replaceSlice: 'η' ].
				among1 = 8 ifTrue: [ self replaceSlice: 'θ' ].
				among1 = 9 ifTrue: [ self replaceSlice: 'ι' ].
				among1 = 10 ifTrue: [ self replaceSlice: 'κ' ].
				among1 = 11 ifTrue: [ self replaceSlice: 'λ' ].
				among1 = 12 ifTrue: [ self replaceSlice: 'μ' ].
				among1 = 13 ifTrue: [ self replaceSlice: 'ν' ].
				among1 = 14 ifTrue: [ self replaceSlice: 'ξ' ].
				among1 = 15 ifTrue: [ self replaceSlice: 'ο' ].
				among1 = 16 ifTrue: [ self replaceSlice: 'π' ].
				among1 = 17 ifTrue: [ self replaceSlice: 'ρ' ].
				among1 = 18 ifTrue: [ self replaceSlice: 'σ' ].
				among1 = 19 ifTrue: [ self replaceSlice: 'τ' ].
				among1 = 20 ifTrue: [ self replaceSlice: 'υ' ].
				among1 = 21 ifTrue: [ self replaceSlice: 'φ' ].
				among1 = 22 ifTrue: [ self replaceSlice: 'χ' ].
				among1 = 23 ifTrue: [ self replaceSlice: 'ψ' ].
				among1 = 24 ifTrue: [ self replaceSlice: 'ω' ].
				among1 ~= 25 or: [ self back ] ] ] whileTrue.
	cursor := limit - cursor1.
	^ true
]

{ #category : 'tables' }
SnowballGreekStemmer >> tolowerAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'Α' 1 ) #( 'Β' 2 ) #( 'Γ' 3 ) #( 'Δ' 4 ) #( 'Ε' 5 ) #( 'Ζ' 6 ) #( 'Η' 7 ) #( 'Θ' 8 ) #( 'Ι' 9 ) #( 'Κ' 10 ) #( 'Λ' 11 )
			     #( 'Μ' 12 ) #( 'Ν' 13 ) #( 'Ξ' 14 ) #( 'Ο' 15 ) #( 'Π' 16 ) #( 'Ρ' 17 ) #( 'Σ' 18 ) #( 'Τ' 19 ) #( 'Υ' 20 ) #( 'Φ' 21 )
			     #( 'Χ' 22 ) #( 'Ψ' 23 ) #( 'Ω' 24 ) #( 'Ϊ' 9 ) #( 'Ϋ' 20 ) #( 'ά' 1 ) #( 'έ' 5 ) #( 'ή' 7 ) #( 'ί' 9 ) #( 'ό' 15 )
			     #( 'ύ' 20 ) #( 'ώ' 24 ) #( 'ΐ' 7 ) #( 'ΰ' 20 ) #( 'ϊ' 7 ) #( 'ϋ' 20 ) #( 'Ά' 1 ) #( 'Έ' 5 ) #( 'Ή' 7 ) #( 'Ί' 9 )
			     #( 'Ό' 15 ) #( 'Ύ' 20 ) #( 'Ώ' 24 ) #( 'ς' 18 ) #( '' 25 ) )
]

{ #category : 'tables' }
SnowballGreekStemmer >> v [

	^ self grouping: 1 characters: 'αεηιουω'
]

{ #category : 'tables' }
SnowballGreekStemmer >> v2 [

	^ self grouping: 2 characters: 'αεηιοω'
]
