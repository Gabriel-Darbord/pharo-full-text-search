"
I am the algorithm `russian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'russian') stem: 'горестное'. ""'горестн'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/russian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballRussianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'p2',
		'pV'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballRussianStemmer class >> languageCodes [

	^ #( 'russian' 'ru' 'rus' )
]

{ #category : 'accessing' }
SnowballRussianStemmer class >> stopWords [

	^ #( 'а' 'без' 'более' 'больше' 'будет' 'будто' 'бы' 'был' 'была' 'были' 'было' 'быть' 'в' 'вам' 'вас' 'вдруг' 'ведь' 'во' 'вот'
	     'впрочем' 'все' 'всегда' 'всего' 'всех' 'всю' 'вы' 'где' 'говорил' 'да' 'даже' 'два' 'для' 'до' 'другой' 'его' 'ее' 'ей'
	     'ему' 'если' 'есть' 'еще' 'ж' 'же' 'жизнь' 'за' 'зачем' 'здесь' 'и' 'из' 'или' 'им' 'иногда' 'их' 'к' 'кажется' 'как' 'какая'
	     'какой' 'когда' 'конечно' 'кто' 'куда' 'ли' 'лучше' 'между' 'меня' 'мне' 'много' 'может' 'можно' 'мой' 'моя' 'мы' 'на' 'над'
	     'надо' 'наконец' 'нас' 'не' 'него' 'нее' 'ней' 'нельзя' 'нет' 'ни' 'нибудь' 'никогда' 'ним' 'них' 'ничего' 'но' 'ну' 'о' 'об'
	     'один' 'он' 'она' 'они' 'опять' 'от' 'перед' 'по' 'под' 'после' 'потом' 'потому' 'почти' 'при' 'про' 'раз' 'разве' 'с' 'сам'
	     'свою' 'себе' 'себя' 'сегодня' 'сейчас' 'сказал' 'сказала' 'сказать' 'со' 'совсем' 'так' 'такой' 'там' 'тебя' 'тем' 'теперь'
	     'то' 'тогда' 'того' 'тоже' 'только' 'том' 'тот' 'три' 'тут' 'ты' 'у' 'уж' 'уже' 'хорошо' 'хоть' 'чего' 'человек' 'чем' 'через'
	     'что' 'чтоб' 'чтобы' 'чуть' 'эти' 'этого' 'этой' 'этом' 'этот' 'эту' 'я' )
]

{ #category : 'accessing' }
SnowballRussianStemmer class >> tableCount [

	^ 9
]

{ #category : 'routines' }
SnowballRussianStemmer >> adjectival [

	| cursor1 among1 cursor2 |
	^ self adjective and: [
			  cursor1 := limit - cursor.
			  sliceEnd := cursor.
			  among1 := self findBack: self adjectivalAmong1.
			  (among1 > 0 and: [
					   sliceStart := cursor.
					   (among1 ~= 1 or: [
							    cursor2 := limit - cursor.
							    ((self readBack: 'а') or: [
									     cursor := limit - cursor2.
									     self readBack: 'я' ]) and: [
									    self replaceSlice: ''.
									    true ] ]) and: [
							   among1 = 2 ifTrue: [ self replaceSlice: '' ].
							   true ] ]) or: [
					  cursor := limit - cursor1.
					  true ] ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> adjectivalAmong1 [

	^ self among: 4 endings: #( #( 'ем' 1 ) #( 'нн' 1 ) #( 'вш' 1 ) #( 'ющ' 1 ) #( 'щ' 1 ) #( 'ивш' 2 ) #( 'ывш' 2 ) #( 'ующ' 2 ) )
]

{ #category : 'routines' }
SnowballRussianStemmer >> adjective [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self adjectiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> adjectiveAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'ее' 1 ) #( 'ие' 1 ) #( 'ые' 1 ) #( 'ое' 1 ) #( 'ими' 1 ) #( 'ыми' 1 ) #( 'ей' 1 ) #( 'ий' 1 ) #( 'ый' 1 ) #( 'ой' 1 )
			     #( 'ем' 1 ) #( 'им' 1 ) #( 'ым' 1 ) #( 'ом' 1 ) #( 'его' 1 ) #( 'ого' 1 ) #( 'ему' 1 ) #( 'ому' 1 ) #( 'их' 1 )
			     #( 'ых' 1 ) #( 'ую' 1 ) #( 'юю' 1 ) #( 'ая' 1 ) #( 'яя' 1 ) #( 'ою' 1 ) #( 'ею' 1 ) )
]

{ #category : 'routines' }
SnowballRussianStemmer >> derivational [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self derivationalAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self r2 and: [
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> derivationalAmong1 [

	^ self among: 8 endings: #( #( 'ост' 1 ) #( 'ость' 1 ) )
]

{ #category : 'initialization' }
SnowballRussianStemmer >> initialize [

	super initialize.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballRussianStemmer >> markRegions [

	| cursor1 |
	pV := limit.
	p2 := limit.
	cursor1 := cursor.
	(self goPastIn: self v) and: [
			pV := cursor.
			(self goPastNotIn: self v) and: [
					(self goPastIn: self v) and: [
							(self goPastNotIn: self v) and: [
									p2 := cursor.
									true ] ] ] ].
	cursor := cursor1.
	^ true
]

{ #category : 'routines' }
SnowballRussianStemmer >> noun [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self nounAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> nounAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'а' 1 ) #( 'ев' 1 ) #( 'ов' 1 ) #( 'ие' 1 ) #( 'ье' 1 ) #( 'е' 1 ) #( 'иями' 1 ) #( 'ями' 1 ) #( 'ами' 1 ) #( 'еи' 1 )
			     #( 'ии' 1 ) #( 'и' 1 ) #( 'ией' 1 ) #( 'ей' 1 ) #( 'ой' 1 ) #( 'ий' 1 ) #( 'й' 1 ) #( 'иям' 1 ) #( 'ям' 1 ) #( 'ием' 1 )
			     #( 'ем' 1 ) #( 'ам' 1 ) #( 'ом' 1 ) #( 'о' 1 ) #( 'у' 1 ) #( 'ах' 1 ) #( 'иях' 1 ) #( 'ях' 1 ) #( 'ы' 1 ) #( 'ь' 1 )
			     #( 'ию' 1 ) #( 'ью' 1 ) #( 'ю' 1 ) #( 'ия' 1 ) #( 'ья' 1 ) #( 'я' 1 ) )
]

{ #category : 'routines' }
SnowballRussianStemmer >> perfectiveGerund [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self perfectiveGerundAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor1 := limit - cursor.
					   ((self readBack: 'а') or: [
							    cursor := limit - cursor1.
							    self readBack: 'я' ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> perfectiveGerundAmong1 [

	^ self
		  among: 2
		  endings:
		  #( #( 'в' 1 ) #( 'вши' 1 ) #( 'вшись' 1 ) #( 'ив' 2 ) #( 'ивши' 2 ) #( 'ившись' 2 ) #( 'ыв' 2 ) #( 'ывши' 2 ) #( 'ывшись'
		        2 ) )
]

{ #category : 'routines' }
SnowballRussianStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballRussianStemmer >> reflexive [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self reflexiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> reflexiveAmong1 [

	^ self among: 5 endings: #( #( 'ся' 1 ) #( 'сь' 1 ) )
]

{ #category : 'routines' }
SnowballRussianStemmer >> stem [

	| cursor1 cursor2 cursor3 found1 cursor4 cursor5 limit1 found2 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 |
	cursor1 := cursor.
	[
		cursor2 := cursor.
		[
			cursor3 := cursor.
			sliceStart := cursor.
			(found1 := (self read: 'ё') and: [
					           sliceEnd := cursor.
					           true ]) or: [
					cursor := cursor3.
					cursor >= limit ] ] whileFalse: [ cursor := cursor + 1 ].
		(found1 and: [
				 cursor := cursor3.
				 true ]) and: [
				self replaceSlice: 'е'.
				true ] ] whileTrue.
	cursor := cursor2.
	cursor := cursor1.
	cursor4 := cursor.
	self markRegions.
	cursor := cursor4.
	limitBackward := cursor.
	cursor := limit.
	cursor5 := limit - cursor.
	^ (((self moveBackTo: pV) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor5.
			    true ]) and: [
			   cursor6 := limit - cursor.
			   cursor9 := limit - cursor.
			   self perfectiveGerund or: [
					   cursor := limit - cursor9.
					   cursor7 := limit - cursor.
					   (self reflexive or: [
							    cursor := limit - cursor7.
							    true ]) and: [
							   cursor8 := limit - cursor.
							   self adjectival or: [
									   cursor := limit - cursor8.
									   self verb or: [
											   cursor := limit - cursor8.
											   self noun ] ] ] ].
			   cursor := limit - cursor6.
			   cursor10 := limit - cursor.
			   sliceEnd := cursor.
			   found2 := (((self readBack: 'и') and: [
					               sliceStart := cursor.
					               self replaceSlice: ''.
					               true ]) or: [
					              cursor := limit - cursor10.
					              true ]) and: [
					             cursor11 := limit - cursor.
					             self derivational.
					             cursor := limit - cursor11.
					             cursor12 := limit - cursor.
					             self tidyUp.
					             cursor := limit - cursor12.
					             true ].
			   limitBackward := limit1.
			   found2 ]) and: [
			  cursor := limitBackward.
			  true ]
]

{ #category : 'routines' }
SnowballRussianStemmer >> tidyUp [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self tidyUpAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   self replaceSlice: ''.
					   sliceEnd := cursor.
					   (self readBack: 'н') and: [
							   sliceStart := cursor.
							   (self readBack: 'н') and: [
									   self replaceSlice: ''.
									   true ] ] ]) and: [
					  (among1 ~= 2 or: [
							   (self readBack: 'н') and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  among1 = 3 ifTrue: [ self replaceSlice: '' ].
							  true ] ] ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> tidyUpAmong1 [

	^ self among: 9 endings: #( #( 'ейш' 1 ) #( 'ейше' 1 ) #( 'н' 2 ) #( 'ь' 3 ) )
]

{ #category : 'tables' }
SnowballRussianStemmer >> v [

	^ self grouping: 1 characters: 'аеиоуыэюя'
]

{ #category : 'routines' }
SnowballRussianStemmer >> verb [

	| among1 cursor1 |
	sliceEnd := cursor.
	among1 := self findBack: self verbAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor1 := limit - cursor.
					   ((self readBack: 'а') or: [
							    cursor := limit - cursor1.
							    self readBack: 'я' ]) and: [
							   self replaceSlice: ''.
							   true ] ]) and: [
					  among1 = 2 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballRussianStemmer >> verbAmong1 [

	^ self
		  among: 6
		  endings:
			  #( #( 'ла' 1 ) #( 'на' 1 ) #( 'ете' 1 ) #( 'йте' 1 ) #( 'ли' 1 ) #( 'й' 1 ) #( 'л' 1 ) #( 'ем' 1 ) #( 'н' 1 ) #( 'ло' 1 )
			     #( 'но' 1 ) #( 'ет' 1 ) #( 'ют' 1 ) #( 'ны' 1 ) #( 'ть' 1 ) #( 'ешь' 1 ) #( 'нно' 1 ) #( 'ила' 2 ) #( 'ыла' 2 )
			     #( 'ена' 2 ) #( 'ейте' 2 ) #( 'уйте' 2 ) #( 'ите' 2 ) #( 'или' 2 ) #( 'ыли' 2 ) #( 'ей' 2 ) #( 'уй' 2 ) #( 'ил' 2 )
			     #( 'ыл' 2 ) #( 'им' 2 ) #( 'ым' 2 ) #( 'ен' 2 ) #( 'ило' 2 ) #( 'ыло' 2 ) #( 'ено' 2 ) #( 'ят' 2 ) #( 'ует' 2 )
			     #( 'уют' 2 ) #( 'ит' 2 ) #( 'ыт' 2 ) #( 'ены' 2 ) #( 'ить' 2 ) #( 'ыть' 2 ) #( 'ишь' 2 ) #( 'ую' 2 ) #( 'ю' 2 ) )
]
