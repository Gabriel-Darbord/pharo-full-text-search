"
I am the algorithm `indonesian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'indonesian') stem: 'penyedap'. ""'sedap'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/indonesian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballIndonesianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'measure',
		'prefix'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballIndonesianStemmer class >> languageCodes [

	^ #( 'indonesian' 'id' 'ind' )
]

{ #category : 'accessing' }
SnowballIndonesianStemmer class >> stopWords [

	^ #( 'ada' 'adalah' 'akan' 'aku' 'anda' 'antara' 'apa' 'apabila' 'atau' 'ataupun' 'bagaimana' 'bagi' 'bahwa' 'banyak' 'beberapa'
	     'begitu' 'beliau' 'belum' 'bila' 'bisa' 'boleh' 'bukan' 'dalam' 'dan' 'dapat' 'dari' 'daripada' 'demikian' 'dengan' 'di'
	     'dia' 'hampir' 'hanya' 'harus' 'hingga' 'ia' 'ialah' 'ini' 'itu' 'jika' 'juga' 'kalau' 'kalian' 'kami' 'kamu' 'karena'
	     'ke' 'kemudian' 'kepada' 'ketika' 'kita' 'lebih' 'maka' 'maupun' 'melainkan' 'melalui' 'memiliki' 'mereka' 'meskipun'
	     'namun' 'oleh' 'pada' 'saja' 'sama' 'sana' 'satu' 'saya' 'sebagai' 'sebuah' 'secara' 'sedangkan' 'sehingga' 'selain'
	     'semua' 'sendiri' 'seorang' 'seperti' 'serta' 'seseorang' 'setelah' 'setiap' 'suatu' 'tanpa' 'tapi' 'telah' 'terlalu'
	     'tersebut' 'tetapi' 'tidak' 'untuk' 'yaitu' 'yakni' 'yang' )
]

{ #category : 'accessing' }
SnowballIndonesianStemmer class >> tableCount [

	^ 6
]

{ #category : 'initialization' }
SnowballIndonesianStemmer >> initialize [

	super initialize.
	measure := 0.
	prefix := 0
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> removeFirstOrderPrefix [

	| among1 cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 |
	sliceStart := cursor.
	among1 := self find: self removeFirstOrderPrefixAmong1.
	^ among1 > 0 and: [
			  sliceEnd := cursor.
			  among1 = 1 ifTrue: [
					  self replaceSlice: ''.
					  prefix := 1.
					  measure := measure - 1 ].
			  (among1 ~= 2 or: [
					   cursor2 := cursor.
					   ((self read: 'y') and: [
							    cursor1 := cursor.
							    ((self readIn: self vowel) and: [
									     cursor := cursor1.
									     true ]) and: [
									    sliceEnd := cursor.
									    self replaceSlice: 's'.
									    prefix := 1.
									    measure := measure - 1.
									    true ] ]) or: [
							   cursor := cursor2.
							   self replaceSlice: ''.
							   prefix := 1.
							   measure := measure - 1.
							   true ] ]) and: [
					  among1 = 3 ifTrue: [
							  self replaceSlice: ''.
							  prefix := 3.
							  measure := measure - 1 ].
					  (among1 ~= 4 or: [
							   cursor4 := cursor.
							   ((self read: 'y') and: [
									    cursor3 := cursor.
									    ((self readIn: self vowel) and: [
											     cursor := cursor3.
											     true ]) and: [
											    sliceEnd := cursor.
											    self replaceSlice: 's'.
											    prefix := 3.
											    measure := measure - 1.
											    true ] ]) or: [
									   cursor := cursor4.
									   self replaceSlice: ''.
									   prefix := 3.
									   measure := measure - 1.
									   true ] ]) and: [
							  (among1 ~= 5 or: [
									   prefix := 1.
									   measure := measure - 1.
									   cursor6 := cursor.
									   cursor5 := cursor.
									   ((self readIn: self vowel) and: [
											    cursor := cursor5.
											    self replaceSlice: 'p'.
											    true ]) or: [
											   cursor := cursor6.
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 ~= 6 or: [
											  prefix := 3.
											  measure := measure - 1.
											  cursor8 := cursor.
											  cursor7 := cursor.
											  ((self readIn: self vowel) and: [
													   cursor := cursor7.
													   self replaceSlice: 'p'.
													   true ]) or: [
													  cursor := cursor8.
													  self replaceSlice: ''.
													  true ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> removeFirstOrderPrefixAmong1 [

	^ self
		  among: 5
		  strings:
			  #( #( 'di' 1 ) #( 'meng' 1 ) #( 'me' 1 ) #( 'ter' 1 ) #( 'men' 2 ) #( 'ke' 3 ) #( 'peng' 3 ) #( 'pen' 4 ) #( 'mem' 5 )
			     #( 'pem' 6 ) )
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> removeParticle [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self removeParticleAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  measure := measure - 1.
			  true ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> removeParticleAmong1 [

	^ self among: 1 endings: #( #( 'kah' 1 ) #( 'lah' 1 ) #( 'pun' 1 ) )
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> removePossessivePronoun [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self removePossessivePronounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  measure := measure - 1.
			  true ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> removePossessivePronounAmong1 [

	^ self among: 2 endings: #( #( 'ku' 1 ) #( 'mu' 1 ) #( 'nya' 1 ) )
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> removeSecondOrderPrefix [

	| among1 cursor1 cursor2 |
	sliceStart := cursor.
	among1 := self find: self removeSecondOrderPrefixAmong1.
	^ (among1 > 0 and: [
			   (among1 ~= 1 or: [
					    cursor1 := cursor.
					    ((self read: 'r') and: [
							     sliceEnd := cursor.
							     prefix := 2.
							     true ]) or: [
							    cursor := cursor1.
							    ((self read: 'l') and: [
									     sliceEnd := cursor.
									     self read: 'ajar' ]) or: [
									    cursor := cursor1.
									    sliceEnd := cursor.
									    prefix := 2.
									    true ] ] ]) and: [
					   among1 ~= 2 or: [
							   cursor2 := cursor.
							   (((self read: 'r') and: [
									     sliceEnd := cursor.
									     true ]) or: [
									    cursor := cursor2.
									    ((self read: 'l') and: [
											     sliceEnd := cursor.
											     self read: 'ajar' ]) or: [
											    cursor := cursor2.
											    sliceEnd := cursor.
											    (self readNotIn: self vowel) and: [ self read: 'er' ] ] ]) and: [
									   prefix := 4.
									   true ] ] ] ]) and: [
			  measure := measure - 1.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> removeSecondOrderPrefixAmong1 [

	^ self among: 6 strings: #( #( 'pe' 1 ) #( 'be' 2 ) )
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> removeSuffix [

	| among1 cursor1 cursor2 cursor3 |
	sliceEnd := cursor.
	among1 := self findBack: self removeSuffixAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  ((among1 ~= 1 or: [
					    cursor2 := limit - cursor.
					    cursor1 := limit - cursor.
					    ((prefix ~= 3 and: [
							      cursor := limit - cursor1.
							      prefix ~= 2 ]) and: [
							     (self readBack: 'k') and: [
									     sliceStart := cursor.
									     true ] ]) or: [
							    cursor := limit - cursor2.
							    prefix ~= 1 ] ]) and: [
					   among1 ~= 2 or: [
							   prefix <= 2 and: [
									   cursor3 := limit - cursor.
									   (self readBack: 's') not and: [
											   cursor := limit - cursor3.
											   true ] ] ] ]) and: [
					  self replaceSlice: ''.
					  measure := measure - 1.
					  true ] ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> removeSuffixAmong1 [

	^ self among: 3 endings: #( #( 'an' 1 ) #( 'i' 2 ) )
]

{ #category : 'routines' }
SnowballIndonesianStemmer >> stem [

	| cursor1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 |
	measure := 0.
	cursor1 := cursor.
	[
		cursor2 := cursor.
		(self goPastIn: self vowel) and: [
				measure := measure + 1.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	^ measure > 2 and: [
			  prefix := 0.
			  limitBackward := cursor.
			  cursor := limit.
			  cursor3 := limit - cursor.
			  self removeParticle.
			  cursor := limit - cursor3.
			  ((measure > 2 and: [
					    cursor4 := limit - cursor.
					    self removePossessivePronoun.
					    cursor := limit - cursor4.
					    true ]) and: [
					   cursor := limitBackward.
					   true ]) and: [
					  measure > 2 and: [
							  cursor10 := cursor.
							  cursor5 := cursor.
							  ((self removeFirstOrderPrefix and: [
									    cursor6 := cursor.
									    cursor7 := cursor.
									    ((measure > 2 and: [
											      limitBackward := cursor.
											      cursor := limit.
											      self removeSuffix and: [
													      cursor := limitBackward.
													      true ] ]) and: [
											     cursor := cursor7.
											     true ]) and: [ measure > 2 and: [ self removeSecondOrderPrefix ] ].
									    cursor := cursor6.
									    true ]) and: [
									   cursor := cursor5.
									   true ]) or: [
									  cursor := cursor10.
									  cursor8 := cursor.
									  self removeSecondOrderPrefix.
									  cursor := cursor8.
									  cursor9 := cursor.
									  measure > 2 and: [
											  limitBackward := cursor.
											  cursor := limit.
											  self removeSuffix and: [
													  cursor := limitBackward.
													  true ] ].
									  cursor := cursor9.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballIndonesianStemmer >> vowel [

	^ self grouping: 4 characters: 'aeiou'
]
