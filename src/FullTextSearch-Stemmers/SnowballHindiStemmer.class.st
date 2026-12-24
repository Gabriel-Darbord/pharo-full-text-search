"
I am the algorithm `hindi` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'hindi') stem: 'आईएमईआई'. ""'आईएमई'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/hindi.sbl`. Do not change them by hand.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballHindiStemmer',
	#superclass : 'SnowballStemmer',
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballHindiStemmer class >> languageCodes [

	^ #( 'hindi' 'hi' 'hin' )
]

{ #category : 'accessing' }
SnowballHindiStemmer class >> tableCount [

	^ 2
]

{ #category : 'tables' }
SnowballHindiStemmer >> consonant [

	^ self grouping: 1 characters: 'कखगघङचछजझञटठडढणतथदधनपफबभमयरलवशषसहऴऩऱऴक़ख़ग़ज़ड़ढ़फ़य़'
]

{ #category : 'routines' }
SnowballHindiStemmer >> consonantRoutine [

	^ self readBackIn: self consonant
]

{ #category : 'initialization' }
SnowballHindiStemmer >> initialize [

	super initialize
]

{ #category : 'routines' }
SnowballHindiStemmer >> stem [

	| among1 |
	^ self next and: [
			  limitBackward := cursor.
			  cursor := limit.
			  sliceEnd := cursor.
			  among1 := self findBack: self stemAmong1.
			  (among1 > 0 and: [
					   sliceStart := cursor.
					   self replaceSlice: ''.
					   true ]) and: [
					  cursor := limitBackward.
					  true ] ]
]

{ #category : 'tables' }
SnowballHindiStemmer >> stemAmong1 [

	^ self
		  among: 2
		  endings:
			  #( #( '्' 1 ) #( 'अ' 1 ) #( 'आ' 1 ) #( 'इ' 1 ) #( 'ई' 1 ) #( 'उ' 1 ) #( 'ऊ' 1 ) #( 'ए' 1 ) #( 'ओ' 1 ) #( 'एं' 1 ) #( 'ओं'
			        1 ) #( 'आं' 1 ) #( 'उआं' 1 ) #( 'उएं' 1 ) #( 'उओं' 1 ) #( 'आएं' 1 ) #( 'आओं' 1 ) #( 'इयां' 1 ) #( 'इयों' 1 )
			     #( 'आइयां' 1 ) #( 'आइयों' 1 ) #( 'आँ' 1 ) #( 'इयाँ' 1 ) #( 'आइयाँ' 1 ) #( 'अताएं' 1 ) #( 'अताओं' 1 ) #( 'अनाएं' 1 )
			     #( 'अनाओं' 1 ) #( 'अता' 1 ) #( 'अती' 1 ) #( 'ईं' 1 ) #( 'अतीं' 1 ) #( 'अते' 1 ) #( 'आता' 1 ) #( 'आती' 1 ) #( 'आतीं' 1 )
			     #( 'आते' 1 ) #( 'अना' 1 ) #( 'अनी' 1 ) #( 'अने' 1 ) #( 'आना' 1 ) #( 'आने' 1 ) #( 'ऊंगा' 1 ) #( 'ऊंगी' 1 ) #( 'आऊंगा'
			        1 ) #( 'आऊंगी' 1 ) #( 'एंगे' 1 ) #( 'एंगी' 1 ) #( 'आएंगे' 1 ) #( 'आएंगी' 1 ) #( 'ओगे' 1 ) #( 'ओगी' 1 ) #( 'आओगे' 1 )
			     #( 'आओगी' 1 ) #( 'एगा' 1 ) #( 'एगी' 1 ) #( 'आएगा' 1 ) #( 'आएगी' 1 ) #( 'आया' 1 ) #( 'आए' 1 ) #( 'आई' 1 ) #( 'आईं' 1 )
			     #( 'इए' 1 ) #( 'आओ' 1 ) #( 'आइए' 1 ) #( 'अकर' 1 ) #( 'आकर' 1 ) #( 'ा' 1 ) #( 'ि' 1 ) #( 'ी' 1 ) #( 'ु' 1 ) #( 'ू' 1 )
			     #( 'े' 1 ) #( 'ो' 1 ) #( 'ें' 1 ) #( 'ों' 1 ) #( 'ां' 1 ) #( 'ुआं' 1 ) #( 'ुएं' 1 ) #( 'ुओं' 1 ) #( 'ाएं' 1 ) #( 'ाओं'
			        1 ) #( 'ियां' 1 ) #( 'ियों' 1 ) #( 'ाइयां' 1 ) #( 'ाइयों' 1 ) #( 'ाँ' 1 ) #( 'ियाँ' 1 ) #( 'ाइयाँ' 1 ) #( 'ीं' 1 )
			     #( 'ाता' 1 ) #( 'ाती' 1 ) #( 'ातीं' 1 ) #( 'ाते' 1 ) #( 'ाना' 1 ) #( 'ाने' 1 ) #( 'ूंगा' 1 ) #( 'ूंगी' 1 ) #( 'ाऊंगा'
			        1 ) #( 'ाऊंगी' 1 ) #( 'ेंगे' 1 ) #( 'ेंगी' 1 ) #( 'ाएंगे' 1 ) #( 'ाएंगी' 1 ) #( 'ोगे' 1 ) #( 'ोगी' 1 ) #( 'ाओगे' 1 )
			     #( 'ाओगी' 1 ) #( 'ेगा' 1 ) #( 'ेगी' 1 ) #( 'ाएगा' 1 ) #( 'ाएगी' 1 ) #( 'ाया' 1 ) #( 'ाए' 1 ) #( 'ाई' 1 ) #( 'ाईं' 1 )
			     #( 'िए' 1 ) #( 'ाओ' 1 ) #( 'ाइए' 1 ) #( 'ाकर' 1 ) #( 'ताएं' 1 #consonantRoutine ) #( 'ताओं' 1 #consonantRoutine )
			     #( 'नाएं' 1 #consonantRoutine ) #( 'नाओं' 1 #consonantRoutine ) #( 'ता' 1 #consonantRoutine )
			     #( 'ती' 1 #consonantRoutine ) #( 'तीं' 1 #consonantRoutine ) #( 'ते' 1 #consonantRoutine ) #( 'ना' 1 #consonantRoutine )
			     #( 'नी' 1 #consonantRoutine ) #( 'ने' 1 #consonantRoutine ) #( 'कर' 1 #consonantRoutine ) )
]
