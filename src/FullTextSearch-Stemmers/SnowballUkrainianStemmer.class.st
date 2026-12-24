"
I am the algorithm `ukrainian` of Snowball 3.2.1.

```smalltalk
(SnowballStemmer forLanguage: 'ukrainian') stem: 'книжковому'. ""'книжков'""
```

`SnowballInstaller` wrote my methods from `data/snowball/algorithms/ukrainian.sbl`. Do not change them by hand. The words of `stopWords` come from the project snowball-stopwords.

Copyright (c) 2001, Dr Martin Porter; 2004-2005, Richard Boulton; 2013, Yoshiki Shibukawa; 2006-2026, Olly Betts. The BSD licence with 3 clauses is in `data/snowball/COPYING`.
"
Class {
	#name : 'SnowballUkrainianStemmer',
	#superclass : 'SnowballStemmer',
	#instVars : [
		'foundDiminutive',
		'foundIa',
		'foundLaNoun',
		'foundProfessional',
		'foundTyNoun',
		'foundVerb',
		'p2',
		'pV'
	],
	#category : 'FullTextSearch-Stemmers-Algorithms',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Algorithms'
}

{ #category : 'accessing' }
SnowballUkrainianStemmer class >> languageCodes [

	^ #( 'ukrainian' 'uk' 'ukr' )
]

{ #category : 'accessing' }
SnowballUkrainianStemmer class >> stopWords [

	^ #( 'а' 'або' 'аж' 'але' 'аніж' 'б' 'багато' 'багатьох' 'без' 'би' 'бо' 'був' 'бувши' 'буде' 'будемо' 'будете' 'будеш' 'буду'
	     'будуть' 'будучи' 'будь' 'була' 'були' 'було' 'бути' 'більш' 'більше' 'біля' 'в' 'вам' 'вами' 'вас' 'ваш' 'ваша' 'ваше'
	     'вашим' 'вашими' 'ваших' 'вашого' 'вашому' 'вашою' 'вашої' 'ваші' 'вашій' 'весь' 'вже' 'взагалі' 'вздовж' 'ви' 'внаслідок'
	     'вона' 'вони' 'воно' 'все' 'всупереч' 'всього' 'всьому' 'вся' 'всі' 'всій' 'всім' 'всіма' 'всіх' 'всією' 'всієї' 'від' 'він'
	     'два' 'двом' 'двома' 'двох' 'дві' 'де' 'декілька' 'десь' 'дещо' 'для' 'до' 'довкола' 'досить' 'досі' 'дуже' 'ж' 'же' 'з' 'за'
	     'завдяки' 'завжди' 'загалом' 'задля' 'замість' 'зараз' 'зате' 'звичайно' 'звідки' 'звідси' 'звідти' 'згодом' 'згідно'
	     'знову' 'зовсім' 'зокрема' 'зі' 'й' 'його' 'йому' 'ким' 'кого' 'коли' 'колись' 'коло' 'кому' 'котра' 'котре' 'котрий'
	     'котрі' 'крім' 'куди' 'кілька' 'кількох' 'ледве' 'лише' 'мабуть' 'мав' 'майже' 'мала' 'мали' 'мало' 'мати' 'маю' 'мають'
	     'має' 'маємо' 'маєте' 'маєш' 'мене' 'менш' 'менше' 'мені' 'ми' 'мною' 'могла' 'могли' 'могло' 'мого' 'може' 'можемо'
	     'можете' 'можливо' 'можна' 'можу' 'можуть' 'моя' 'моє' 'моєму' 'моєю' 'моєї' 'мої' 'моїй' 'моїм' 'моїми' 'моїх' 'міг' 'між'
	     'мій' 'на' 'навколо' 'навіть' 'над' 'найбільш' 'нам' 'нами' 'напевно' 'наприклад' 'нас' 'наш' 'наша' 'наше' 'нашим' 'нашими'
	     'наших' 'нашого' 'нашому' 'нашою' 'наші' 'нашій' 'не' 'небудь' 'нехай' 'нею' 'неї' 'ним' 'ними' 'них' 'нього' 'ньому'
	     'ні' 'ніде' 'ніж' 'ній' 'ніким' 'нікого' 'ніколи' 'нікому' 'нікуди' 'ніхто' 'нічим' 'нічого' 'ніщо' 'ніяк' 'ніякий' 'о' 'об'
	     'один' 'одна' 'однак' 'одне' 'одним' 'одних' 'одного' 'одному' 'одні' 'одній' 'однією' 'однієї' 'окрім' 'ось' 'от' 'отже'
	     'перед' 'по' 'поблизу' 'повинен' 'повинна' 'повинно' 'повинні' 'поза' 'попри' 'поруч' 'посеред' 'потрібно' 'потім' 'при'
	     'про' 'проте' 'протягом' 'під' 'після' 'сам' 'сама' 'саме' 'самим' 'самими' 'самих' 'самого' 'самому' 'самою' 'самої'
	     'самі' 'самій' 'свого' 'своя' 'своє' 'своєму' 'своєю' 'своєї' 'свої' 'своїй' 'своїм' 'своїми' 'своїх' 'свій' 'себе' 'серед'
	     'скільки' 'слід' 'собою' 'собі' 'справді' 'сюди' 'та' 'так' 'така' 'таке' 'таки' 'такий' 'таким' 'такими' 'таких' 'такого'
	     'також' 'такому' 'такою' 'такої' 'такі' 'такій' 'там' 'твоя' 'твоє' 'твої' 'твій' 'те' 'тебе' 'теж' 'тепер' 'ти' 'тим' 'тими'
	     'тих' 'тобою' 'тобто' 'тобі' 'того' 'тоді' 'тож' 'той' 'тому' 'треба' 'три' 'трохи' 'трьом' 'трьома' 'трьох' 'туди' 'тут'
	     'ті' 'тій' 'тільки' 'тією' 'тієї' 'у' 'увесь' 'уже' 'уздовж' 'усе' 'усього' 'усьому' 'уся' 'усі' 'усій' 'усім' 'усіма'
	     'усіх' 'усією' 'усієї' 'хай' 'хоч' 'хоча' 'хто' 'хтось' 'хіба' 'це' 'цей' 'цим' 'цими' 'цих' 'цього' 'цьому' 'ця' 'ці' 'цій'
	     'цілком' 'цією' 'цієї' 'часто' 'через' 'чи' 'чий' 'чим' 'чия' 'чиє' 'чиї' 'чого' 'чому' 'ще' 'що' 'щоб' 'щодо' 'щойно'
	     'щось' 'я' 'як' 'яка' 'якась' 'яке' 'якесь' 'який' 'якийсь' 'яким' 'якими' 'яких' 'якого' 'якому' 'якою' 'якої' 'якщо'
	     'які' 'якій' 'якісь' 'є' 'і' 'із' 'інакше' 'інколи' 'іноді' 'їй' 'їм' 'їх' 'її' )
]

{ #category : 'accessing' }
SnowballUkrainianStemmer class >> tableCount [

	^ 19
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> adjective [

	| among1 among2 cursor1 cursor2 |
	cursor2 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self adjectiveAmong1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   self r2 and: [
					   foundIa := true.
					   self replaceSlice: ''.
					   true ] ]) or: [
			  cursor := limit - cursor2.
			  sliceEnd := cursor.
			  among2 := self findBack: self adjectiveAmong2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  among2 = 1 ifTrue: [ self replaceSlice: '' ].
					  among2 ~= 2 or: [
							  cursor1 := limit - cursor.
							  ((self readBack: 'ж') or: [
									   cursor := limit - cursor1.
									   (self readBack: 'ч') or: [
											   cursor := limit - cursor1.
											   (self readBack: 'ш') or: [
													   cursor := limit - cursor1.
													   self readBack: 'щ' ] ] ]) and: [
									  self replaceSlice: ''.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> adjectiveAmong1 [

	^ self
		  among: 5
		  endings:
			  #( #( 'аційними' 1 ) #( 'аційного' 1 ) #( 'аційному' 1 ) #( 'аційною' 1 ) #( 'аційної' 1 ) #( 'аційних' 1 ) #( 'аційним'
			        1 ) #( 'аційний' 1 ) #( 'аційній' 1 ) #( 'аційна' 1 ) #( 'аційне' 1 ) #( 'аційні' 1 ) #( 'аційно' 1 ) #( 'аційну'
			        1 ) #( 'аційність' 1 ) #( 'аційності' 1 ) #( 'аційністю' 1 ) #( 'ічними' 1 ) #( 'ічного' 1 ) #( 'ічному' 1 )
			     #( 'ічною' 1 ) #( 'ічної' 1 ) #( 'ічних' 1 ) #( 'ічним' 1 ) #( 'ічний' 1 ) #( 'ічній' 1 ) #( 'ічна' 1 ) #( 'ічне' 1 )
			     #( 'ічні' 1 ) #( 'ічно' 1 ) #( 'ічну' 1 ) #( 'ічність' 1 ) #( 'ічності' 1 ) #( 'ічністю' 1 ) #( 'ичними' 1 )
			     #( 'ичного' 1 ) #( 'ичному' 1 ) #( 'ичною' 1 ) #( 'ичної' 1 ) #( 'ичних' 1 ) #( 'ичним' 1 ) #( 'ичний' 1 ) #( 'ичній'
			        1 ) #( 'ична' 1 ) #( 'ичне' 1 ) #( 'ичні' 1 ) #( 'ично' 1 ) #( 'ичну' 1 ) #( 'ичність' 1 ) #( 'ичності' 1 )
			     #( 'ичністю' 1 ) #( 'ичностей' 1 ) #( 'ійними' 1 ) #( 'ійного' 1 ) #( 'ійному' 1 ) #( 'ійною' 1 ) #( 'ійної' 1 )
			     #( 'ійних' 1 ) #( 'ійним' 1 ) #( 'ійний' 1 ) #( 'ійній' 1 ) #( 'ійна' 1 ) #( 'ійне' 1 ) #( 'ійні' 1 ) #( 'ійно' 1 )
			     #( 'ійну' 1 ) #( 'ійність' 1 ) #( 'ійності' 1 ) #( 'ійністю' 1 ) #( 'уальними' 1 ) #( 'уального' 1 ) #( 'уальному'
			        1 ) #( 'уальною' 1 ) #( 'уальної' 1 ) #( 'уальних' 1 ) #( 'уальним' 1 ) #( 'уальний' 1 ) #( 'уальній' 1 )
			     #( 'уальна' 1 ) #( 'уальне' 1 ) #( 'уальні' 1 ) #( 'уально' 1 ) #( 'уальну' 1 ) #( 'уальність' 1 ) #( 'уальності'
			        1 ) #( 'уальністю' 1 ) #( 'уальностей' 1 ) #( 'аціями' 1 ) #( 'аціях' 1 ) #( 'аціям' 1 ) #( 'ацією' 1 ) #( 'ацію'
			        1 ) #( 'ація' 1 ) #( 'ації' 1 ) #( 'ацій' 1 ) #( 'іями' 1 ) #( 'іях' 1 ) #( 'іям' 1 ) #( 'ією' 1 ) #( 'ієм' 1 )
			     #( 'ій' 1 ) #( 'ію' 1 ) #( 'ія' 1 ) #( 'ії' 1 ) #( 'іа' 1 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> adjectiveAmong2 [

	^ self
		  among: 6
		  endings:
			  #( #( 'ований' 1 ) #( 'уваний' 1 ) #( 'ована' 1 ) #( 'увана' 1 ) #( 'оване' 1 ) #( 'уване' 1 ) #( 'овані' 1 ) #( 'увані'
			        1 ) #( 'овано' 1 ) #( 'увано' 1 ) #( 'учий' 1 ) #( 'ючий' 1 ) #( 'уча' 1 ) #( 'юча' 1 ) #( 'уче' 1 ) #( 'юче' 1 )
			     #( 'учі' 1 ) #( 'ючі' 1 ) #( 'ішу' 1 ) #( 'їми' 1 ) #( 'іми' 1 ) #( 'ими' 1 ) #( 'ьої' 1 ) #( 'ього' 1 ) #( 'ьому' 1 )
			     #( 'ьою' 1 ) #( 'ого' 1 ) #( 'ої' 1 ) #( 'ому' 1 ) #( 'ою' 1 ) #( 'їх' 1 ) #( 'іх' 1 ) #( 'их' 1 ) #( 'їм' 1 ) #( 'ім'
			        1 ) #( 'им' 1 ) #( 'ій' 1 ) #( 'ий' 1 ) #( 'єю' 1 ) #( 'ею' 2 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> comparative [

	sliceEnd := cursor.
	^ (self readBack: 'іш') and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> derivational [

	| cursor1 limit1 found1 among1 cursor2 cursor3 cursor4 cursor5 |
	cursor1 := limit - cursor.
	^ (((self moveBackTo: p2) and: [
			    limit1 := limitBackward.
			    limitBackward := cursor.
			    cursor := limit - cursor1.
			    true ]) and: [
			   sliceEnd := cursor.
			   among1 := self findBack: self derivationalAmong1.
			   found1 := among1 > 0 and: [
					             sliceStart := cursor.
					             true ].
			   limitBackward := limit1.
			   found1 ]) and: [
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  (among1 ~= 2 or: [
					   cursor2 := limit - cursor.
					   ((self readBack: 'в') and: [
							    self replaceSlice: ''.
							    true ]) or: [
							   cursor := limit - cursor2.
							   self replaceSlice: 'ел'.
							   true ] ]) and: [
					  (among1 ~= 3 or: [
							   cursor4 := limit - cursor.
							   cursor3 := limit - cursor.
							   (((self readBack: 'ув') or: [
									     cursor := limit - cursor3.
									     self readBack: 'юв' ]) and: [
									    self replaceSlice: ''.
									    true ]) or: [
									   cursor := limit - cursor4.
									   self replaceSlice: 'ал'.
									   true ] ]) and: [
							  among1 ~= 4 or: [
									  cursor5 := limit - cursor.
									  ((self readBack: 'ув') or: [
											   cursor := limit - cursor5.
											   self readBack: 'юв' ]) and: [
											  self replaceSlice: ''.
											  true ] ] ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> derivationalAmong1 [

	^ self
		  among: 15
		  endings:
			  #( #( 'ован' 1 ) #( 'ьн' 1 ) #( 'ськ' 1 ) #( 'зьк' 1 ) #( 'уват' 1 ) #( 'івн' 1 ) #( 'ув' 1 ) #( 'юв' 1 ) #( 'овув' 1 )
			     #( 'уван' 1 ) #( 'юван' 1 ) #( 'ов' 1 ) #( 'ян' 1 ) #( 'ізм' 1 ) #( 'іст' 1 ) #( 'ищ' 1 ) #( 'ельн' 2 ) #( 'альн' 3 )
			     #( 'ан' 4 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> diminutive [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self diminutiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'к' ].
			  true ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> diminutiveAmong1 [

	^ self
		  among: 11
		  endings:
			  #( #( 'очечок' 1 ) #( 'очечка' 1 ) #( 'очечки' 1 ) #( 'очечко' 1 ) #( 'очечкі' 1 ) #( 'ітко' 1 ) #( 'ятко' 1 ) #( 'атко'
			        1 ) #( 'очок' 1 ) #( 'очка' 1 ) #( 'очки' 1 ) #( 'очко' 1 ) #( 'очкі' 1 ) #( 'ечок' 1 ) #( 'ечка' 1 ) #( 'ечки' 1 )
			     #( 'ечко' 1 ) #( 'ечкі' 1 ) #( 'ічок' 1 ) #( 'ічка' 1 ) #( 'ічки' 1 ) #( 'ічко' 1 ) #( 'ічкі' 1 ) #( 'есенька' 1 )
			     #( 'есеньки' 1 ) #( 'есенько' 1 ) #( 'есенькі' 1 ) #( 'ісінька' 1 ) #( 'ісіньки' 1 ) #( 'ісінько' 1 ) #( 'ісінькі'
			        1 ) #( 'юсінька' 1 ) #( 'юсіньки' 1 ) #( 'юсінько' 1 ) #( 'юсінькі' 1 ) #( 'онька' 1 ) #( 'оньки' 1 ) #( 'онько'
			        1 ) #( 'онькі' 1 ) #( 'еньку' 1 ) #( 'енька' 1 ) #( 'еньки' 1 ) #( 'енько' 1 ) #( 'енькі' 1 ) #( 'інька' 1 )
			     #( 'іньки' 1 ) #( 'інько' 1 ) #( 'інькі' 1 ) #( 'унь' 1 ) #( 'ок' 2 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> diminutiveStem [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self diminutiveStemAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> diminutiveStemAmong1 [

	^ self among: 12 endings: #( #( 'есеньк' 1 ) #( 'ісіньк' 1 ) #( 'юсіньк' 1 ) #( 'еньк' 1 ) #( 'оньк' 1 ) #( 'іньк' 1 ) )
]

{ #category : 'initialization' }
SnowballUkrainianStemmer >> initialize [

	super initialize.
	foundDiminutive := false.
	foundIa := false.
	foundLaNoun := false.
	foundProfessional := false.
	foundTyNoun := false.
	foundVerb := false.
	p2 := 0.
	pV := 0
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> markRegions [

	| cursor1 cursor2 cursor3 |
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
	cursor2 := cursor.
	^ ((self hop: 3) and: [
			   cursor3 := cursor.
			   pV < cursor and: [
					   pV := cursor.
					   true ].
			   cursor := cursor3.
			   true ]) and: [
			  cursor := cursor2.
			  true ]
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> noun [

	| among1 cursor1 among2 cursor2 |
	cursor2 := limit - cursor.
	sliceEnd := cursor.
	among1 := self findBack: self nounAmong1.
	^ (among1 > 0 and: [
			   sliceStart := cursor.
			   cursor1 := limit - cursor.
			   ((cursor <= limitBackward) not and: [
					    cursor := limit - cursor1.
					    true ]) and: [
					   self replaceSlice: ''.
					   true ] ]) or: [
			  cursor := limit - cursor2.
			  sliceEnd := cursor.
			  among2 := self findBack: self nounAmong2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  among2 = 1 ifTrue: [ self replaceSlice: 'ість' ].
					  among2 = 2 ifTrue: [ self replaceSlice: 'ц' ].
					  among2 = 3 ifTrue: [ self replaceSlice: '' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> nounAmong1 [

	^ self among: 8 endings: #( #( 'ості' 1 ) #( 'ість' 1 ) #( 'істю' 1 ) #( 'істі' 1 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> nounAmong2 [

	^ self
		  among: 9
		  endings:
			  #( #( 'істю' 1 ) #( 'ець' 2 ) #( 'ство' 3 ) #( 'тво' 3 ) #( 'ства' 3 ) #( 'ству' 3 ) #( 'стві' 3 ) #( 'ством' 3 )
			     #( 'ствам' 3 ) #( 'ствами' 3 ) #( 'ствах' 3 ) #( 'ств' 3 ) #( 'цтв' 2 ) #( 'цтва' 2 ) #( 'цтву' 2 ) #( 'цтві' 2 )
			     #( 'цтвом' 2 ) #( 'цтвам' 2 ) #( 'цтвами' 2 ) #( 'цтвах' 2 ) #( 'ями' 3 ) #( 'ами' 3 ) #( 'ях' 3 ) #( 'ах' 3 ) #( 'ям'
			        3 ) #( 'ам' 3 ) #( 'ові' 3 ) #( 'еві' 3 ) #( 'ем' 3 ) #( 'ом' 3 ) #( 'я' 3 ) #( 'а' 3 ) #( 'і' 3 ) #( 'ї' 3 )
			     #( 'и' 3 ) #( 'е' 3 ) #( 'о' 3 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> perfectiveGerund [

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
					  among1 = 3 ifTrue: [
							  foundVerb := true.
							  self replaceSlice: '' ].
					  among1 = 4 ifTrue: [
							  foundVerb := true.
							  self replaceSlice: 'ув' ].
					  among1 = 5 ifTrue: [
							  foundVerb := true.
							  self replaceSlice: 'юв' ].
					  true ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> perfectiveGerundAmong1 [

	^ self
		  among: 2
		  endings:
			  #( #( 'вши' 1 ) #( 'вшись' 1 ) #( 'ивши' 2 ) #( 'ившись' 2 ) #( 'аючи' 3 ) #( 'яючи' 3 ) #( 'іючи' 3 ) #( 'учи' 3 )
			     #( 'ячи' 3 ) #( 'ачи' 3 ) #( 'уючи' 4 ) #( 'юючи' 5 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> professional [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self professionalAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 ~= 2 or: [
					  (self readBack: 'к') and: [
							  self replaceSlice: ''.
							  true ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> professionalAmong1 [

	^ self among: 10 endings: #( #( 'івник' 1 ) #( 'альник' 1 ) #( 'ельник' 1 ) #( 'яр' 1 ) #( 'ник' 1 ) #( 'ач' 1 ) #( 'ар' 2 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> r2 [

	^ p2 <= cursor
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> reflexive [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self reflexiveAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  self replaceSlice: ''.
			  true ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> reflexiveAmong1 [

	^ self among: 4 endings: #( #( 'тися' 1 ) #( 'тись' 1 ) #( 'лась' 1 ) #( 'вся' 1 ) #( 'всь' 1 ) #( 'ся' 1 ) #( 'сь' 1 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> reflexiveFull [

	| among1 |
	sliceEnd := cursor.
	among1 := self findBack: self reflexiveFullAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  among1 = 1 ifTrue: [ self replaceSlice: '' ].
			  among1 = 2 ifTrue: [ self replaceSlice: 'ув' ].
			  among1 = 3 ifTrue: [ self replaceSlice: 'юв' ].
			  true ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> reflexiveFullAmong1 [

	^ self
		  among: 3
		  endings:
			  #( #( 'ається' 1 ) #( 'аються' 1 ) #( 'яється' 1 ) #( 'яються' 1 ) #( 'ється' 1 ) #( 'еться' 1 ) #( 'иться' 1 )
			     #( 'ується' 2 ) #( 'уються' 2 ) #( 'юється' 3 ) #( 'юються' 3 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> stem [

	| cursor1 cursor2 cursor3 among1 cursor4 among2 cursor5 cursor6 among3 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 limit1 found1 cursor15 cursor16 cursor17 cursor18 cursor19 cursor20 cursor21 cursor22 cursor23 cursor24 cursor25 cursor26 cursor27 cursor28 cursor29 cursor30 cursor31 cursor32 |
	cursor1 := cursor.
	sliceStart := cursor.
	(self read: 'най') and: [
			sliceEnd := cursor.
			cursor2 := cursor.
			((cursor >= limit) not and: [
					 cursor := cursor2.
					 true ]) and: [
					self replaceSlice: ''.
					true ] ].
	cursor := cursor1.
	cursor32 := cursor.
	cursor3 := cursor.
	^ ((((self read: 'окремо') and: [ cursor >= limit ]) and: [
			    cursor := cursor3.
			    true ]) and: [
			   limitBackward := cursor.
			   cursor := limit.
			   sliceEnd := cursor.
			   ((self readBack: 'о') and: [
					    sliceStart := cursor.
					    self replaceSlice: ''.
					    true ]) and: [
					   cursor := limitBackward.
					   true ] ]) or: [
			  cursor := cursor32.
			  sliceStart := cursor.
			  among1 := self find: self stemAmong1.
			  (among1 > 0 and: [
					   sliceEnd := cursor.
					   cursor >= limit and: [
							   among1 = 1 ifTrue: [ self replaceSlice: 'вартост' ].
							   among1 = 2 ifTrue: [ self replaceSlice: 'совіст' ].
							   among1 = 3 ifTrue: [ self replaceSlice: 'рок' ].
							   among1 = 4 ifTrue: [ self replaceSlice: 'києв' ].
							   among1 = 5 ifTrue: [ self replaceSlice: 'особ' ].
							   among1 = 6 ifTrue: [ self replaceSlice: 'люд' ].
							   among1 = 7 ifTrue: [ self replaceSlice: 'могил' ].
							   among1 = 8 ifTrue: [ self replaceSlice: 'кирил' ].
							   among1 = 9 ifTrue: [ self replaceSlice: 'данил' ].
							   among1 = 10 ifTrue: [ self replaceSlice: 'толст' ].
							   among1 = 11 ifTrue: [ self replaceSlice: 'чимало' ].
							   among1 = 12 ifTrue: [ self replaceSlice: 'замал' ].
							   among1 = 13 ifTrue: [ self replaceSlice: 'немал' ].
							   among1 = 14 ifTrue: [ self replaceSlice: 'невдал' ].
							   among1 = 15 ifTrue: [ self replaceSlice: 'досконал' ].
							   among1 = 16 ifTrue: [ self replaceSlice: 'генерал' ].
							   among1 = 17 ifTrue: [ self replaceSlice: 'адмірал' ].
							   among1 = 18 ifTrue: [ self replaceSlice: 'маршал' ].
							   among1 = 19 ifTrue: [ self replaceSlice: 'кардинал' ].
							   among1 = 20 ifTrue: [ self replaceSlice: 'фінал' ].
							   among1 = 21 ifTrue: [ self replaceSlice: 'півфінал' ].
							   among1 = 22 ifTrue: [ self replaceSlice: 'канал' ].
							   among1 = 23 ifTrue: [ self replaceSlice: 'журнал' ].
							   among1 = 24 ifTrue: [ self replaceSlice: 'сигнал' ].
							   among1 = 25 ifTrue: [ self replaceSlice: 'мінерал' ].
							   among1 = 26 ifTrue: [ self replaceSlice: 'кристал' ].
							   among1 = 27 ifTrue: [ self replaceSlice: 'метал' ].
							   among1 = 28 ifTrue: [ self replaceSlice: 'квартал' ].
							   among1 = 29 ifTrue: [ self replaceSlice: 'верств' ].
							   among1 = 30 ifTrue: [ self replaceSlice: 'мельник' ].
							   among1 = 31 ifTrue: [ self replaceSlice: 'матері' ].
							   among1 = 32 ifTrue: [ self replaceSlice: 'досить' ].
							   among1 = 33 ifTrue: [ self replaceSlice: 'втек' ].
							   among1 = 34 ifTrue: [ self replaceSlice: 'утек' ].
							   among1 = 35 ifTrue: [ self replaceSlice: 'помер' ].
							   among1 = 36 ifTrue: [ self replaceSlice: 'вимер' ].
							   among1 = 37 ifTrue: [ self replaceSlice: 'вдер' ].
							   among1 = 38 ifTrue: [ self replaceSlice: 'новел' ].
							   among1 = 39 ifTrue: [ self replaceSlice: 'альбом' ].
							   among1 = 40 ifTrue: [ self replaceSlice: 'мініальбом' ].
							   among1 = 41 ifTrue: [ self replaceSlice: 'геном' ].
							   among1 = 42 ifTrue: [ self replaceSlice: 'диплом' ].
							   among1 = 43 ifTrue: [ self replaceSlice: 'прийом' ].
							   among1 = 44 ifTrue: [ self replaceSlice: 'підйом' ].
							   among1 = 45 ifTrue: [ self replaceSlice: 'синдром' ].
							   among1 = 46 ifTrue: [ self replaceSlice: 'аеродром' ].
							   among1 = 47 ifTrue: [ self replaceSlice: 'шолом' ].
							   among1 = 48 ifTrue: [ self replaceSlice: 'астроном' ].
							   among1 = 49 ifTrue: [ self replaceSlice: 'агроном' ].
							   among1 = 50 ifTrue: [ self replaceSlice: 'режим' ].
							   among1 = 51 ifTrue: [ self replaceSlice: 'напрям' ].
							   among1 = 52 ifTrue: [ self replaceSlice: 'іслам' ].
							   among1 = 53 ifTrue: [ self replaceSlice: 'мадам' ].
							   among1 = 54 ifTrue: [ self replaceSlice: 'вільям' ].
							   among1 = 55 ifTrue: [ self replaceSlice: 'максим' ].
							   among1 = 56 ifTrue: [ self replaceSlice: 'вадим' ].
							   among1 = 57 ifTrue: [ self replaceSlice: 'артем' ].
							   among1 = 58 ifTrue: [ self replaceSlice: 'єрусалим' ].
							   among1 = 59 ifTrue: [ self replaceSlice: 'в''єтнам' ].
							   among1 = 60 ifTrue: [ self replaceSlice: 'амстердам' ].
							   among1 = 61 ifTrue: [ self replaceSlice: 'освіт' ].
							   among1 = 62 ifTrue: [ self replaceSlice: 'результат' ].
							   among1 = 63 ifTrue: [ self replaceSlice: 'втрат' ].
							   among1 = 64 ifTrue: [ self replaceSlice: 'палат' ].
							   among1 = 65 ifTrue: [ self replaceSlice: 'гармат' ].
							   among1 = 66 ifTrue: [ self replaceSlice: 'депутат' ].
							   among1 = 67 ifTrue: [ self replaceSlice: 'витрат' ].
							   among1 = 68 ifTrue: [ self replaceSlice: 'солдат' ].
							   among1 = 69 ifTrue: [ self replaceSlice: 'штат' ].
							   among1 = 70 ifTrue: [ self replaceSlice: 'орбіт' ].
							   among1 = 71 ifTrue: [ self replaceSlice: 'кімнат' ].
							   among1 = 72 ifTrue: [ self replaceSlice: 'просвіт' ].
							   among1 = 73 ifTrue: [ self replaceSlice: 'страт' ].
							   among1 = 74 ifTrue: [ self replaceSlice: 'координат' ].
							   among1 = 75 ifTrue: [ self replaceSlice: 'лауреат' ].
							   among1 = 76 ifTrue: [ self replaceSlice: 'кандидат' ].
							   among1 = 77 ifTrue: [ self replaceSlice: 'чемпіонат' ].
							   among1 = 78 ifTrue: [ self replaceSlice: 'плит' ].
							   among1 = 79 ifTrue: [ self replaceSlice: 'апарат' ].
							   among1 = 80 ifTrue: [ self replaceSlice: 'препарат' ].
							   among1 = 81 ifTrue: [ self replaceSlice: 'еліт' ].
							   among1 = 82 ifTrue: [ self replaceSlice: 'звіт' ].
							   among1 = 83 ifTrue: [ self replaceSlice: 'оплат' ].
							   among1 = 84 ifTrue: [ self replaceSlice: 'світ' ].
							   among1 = 85 ifTrue: [ self replaceSlice: 'сплат' ].
							   among1 = 86 ifTrue: [ self replaceSlice: 'виплат' ].
							   among1 = 87 ifTrue: [ self replaceSlice: 'експонат' ].
							   among1 = 88 ifTrue: [ self replaceSlice: 'іспит' ].
							   among1 = 89 ifTrue: [ self replaceSlice: 'цитат' ].
							   among1 = 90 ifTrue: [ self replaceSlice: 'маргарит' ].
							   among1 = 91 ifTrue: [ self replaceSlice: 'гранат' ].
							   among1 = 92 ifTrue: [ self replaceSlice: 'повіт' ].
							   among1 = 93 ifTrue: [ self replaceSlice: 'запит' ].
							   among1 = 94 ifTrue: [ self replaceSlice: 'демократ' ].
							   among1 = 95 ifTrue: [ self replaceSlice: 'формат' ].
							   among1 = 96 ifTrue: [ self replaceSlice: 'агрегат' ].
							   among1 = 97 ifTrue: [ self replaceSlice: 'статт' ].
							   among1 = 98 ifTrue: [ self replaceSlice: 'сім''' ].
							   among1 = 99 ifTrue: [ self replaceSlice: 'музе' ].
							   among1 = 100 ifTrue: [ self replaceSlice: 'ліце' ].
							   among1 = 101 ifTrue: [ self replaceSlice: 'хоке' ].
							   among1 = 102 ifTrue: [ self replaceSlice: 'євре' ].
							   among1 = 103 ifTrue: [ self replaceSlice: 'ієре' ].
							   among1 = 104 ifTrue: [ self replaceSlice: 'орфе' ].
							   among1 = 105 ifTrue: [ self replaceSlice: 'таде' ].
							   among1 = 106 ifTrue: [ self replaceSlice: 'маце' ].
							   among1 = 107 ifTrue: [ self replaceSlice: 'промете' ].
							   among1 = 108 ifTrue: [ self replaceSlice: 'мате' ].
							   among1 = 109 ifTrue: [ self replaceSlice: 'птолеме' ].
							   among1 = 110 ifTrue: [ self replaceSlice: 'сідне' ].
							   among1 = 111 ifTrue: [ self replaceSlice: 'дісне' ].
							   among1 = 112 ifTrue: [ self replaceSlice: 'бруне' ].
							   among1 = 113 ifTrue: [ self replaceSlice: 'ене' ].
							   among1 = 114 ifTrue: [ self replaceSlice: 'ірине' ].
							   among1 = 115 ifTrue: [ self replaceSlice: 'ювіле' ].
							   among1 = 116 ifTrue: [ self replaceSlice: 'привіле' ].
							   among1 = 117 ifTrue: [ self replaceSlice: 'кле' ].
							   among1 = 118 ifTrue: [ self replaceSlice: 'мавзоле' ].
							   among1 = 119 ifTrue: [ self replaceSlice: 'диспле' ].
							   among1 = 120 ifTrue: [ self replaceSlice: 'галіле' ].
							   among1 = 121 ifTrue: [ self replaceSlice: 'десят' ].
							   among1 = 122 ifTrue: [ self replaceSlice: 'січн' ].
							   among1 = 123 ifTrue: [ self replaceSlice: 'березн' ].
							   among1 = 124 ifTrue: [ self replaceSlice: 'квітн' ].
							   among1 = 125 ifTrue: [ self replaceSlice: 'травн' ].
							   among1 = 126 ifTrue: [ self replaceSlice: 'червн' ].
							   among1 = 127 ifTrue: [ self replaceSlice: 'липн' ].
							   among1 = 128 ifTrue: [ self replaceSlice: 'серпн' ].
							   among1 = 129 ifTrue: [ self replaceSlice: 'вересн' ].
							   among1 = 130 ifTrue: [ self replaceSlice: 'жовтн' ].
							   among1 = 131 ifTrue: [ self replaceSlice: 'грудн' ].
							   among1 = 132 ifTrue: [ self replaceSlice: 'рівн' ].
							   among1 = 133 ifTrue: [ self replaceSlice: 'учн' ].
							   among1 = 134 ifTrue: [ self replaceSlice: 'ступен' ].
							   among1 = 135 ifTrue: [ self replaceSlice: 'промен' ].
							   among1 = 136 ifTrue: [ self replaceSlice: 'камен' ].
							   among1 = 137 ifTrue: [ self replaceSlice: 'корен' ].
							   among1 = 138 ifTrue: [ self replaceSlice: 'п''ят' ].
							   among1 = 139 ifTrue: [ self replaceSlice: 'дев''ят' ].
							   among1 = 140 ifTrue: [ self replaceSlice: 'пророк' ].
							   among1 = 141 ifTrue: [ self replaceSlice: 'діт' ].
							   among1 = 142 ifTrue: [ self replaceSlice: 'дн' ].
							   among1 = 143 ifTrue: [ self replaceSlice: 'земл' ].
							   among1 = 144 ifTrue: [ self replaceSlice: 'будів' ].
							   among1 = 145 ifTrue: [ self replaceSlice: 'голов' ].
							   among1 = 146 ifTrue: [ self replaceSlice: 'євангел' ].
							   among1 = 147 ifTrue: [ self replaceSlice: 'осен' ].
							   among1 = 148 ifTrue: [ self replaceSlice: 'львов' ].
							   among1 = 149 ifTrue: [ self replaceSlice: 'харков' ].
							   among1 = 150 ifTrue: [ self replaceSlice: 'черніг' ].
							   among1 = 151 ifTrue: [ self replaceSlice: 'миколаєв' ].
							   among1 = 152 ifTrue: [ self replaceSlice: 'тернопол' ].
							   among1 = 153 ifTrue: [ self replaceSlice: 'бориспол' ].
							   among1 = 154 ifTrue: [ self replaceSlice: 'березан' ].
							   among1 = 155 ifTrue: [ self replaceSlice: 'астрахан' ].
							   among1 = 156 ifTrue: [ self replaceSlice: 'ботошан' ].
							   among1 = 157 ifTrue: [ self replaceSlice: 'остан' ].
							   among1 = 158 ifTrue: [ self replaceSlice: 'півден' ].
							   among1 = 159 ifTrue: [ self replaceSlice: 'щоден' ].
							   among1 = 160 ifTrue: [ self replaceSlice: 'священ' ].
							   among1 = 161 ifTrue: [ self replaceSlice: 'джован' ].
							   among1 = 162 ifTrue: [ self replaceSlice: 'лозан' ].
							   among1 = 163 ifTrue: [ self replaceSlice: 'відстан' ].
							   among1 = 164 ifTrue: [ self replaceSlice: 'тайван' ].
							   among1 = 165 ifTrue: [ self replaceSlice: 'гаван' ].
							   among1 = 166 ifTrue: [ self replaceSlice: 'бретан' ].
							   among1 = 167 ifTrue: [ self replaceSlice: 'кубан' ].
							   among1 = 168 ifTrue: [ self replaceSlice: 'пристан' ].
							   among1 = 169 ifTrue: [ self replaceSlice: 'познан' ].
							   among1 = 170 ifTrue: [ self replaceSlice: 'рязан' ].
							   among1 = 171 ifTrue: [ self replaceSlice: 'юньнан' ].
							   among1 = 172 ifTrue: [ self replaceSlice: 'хайнан' ].
							   among1 = 173 ifTrue: [ self replaceSlice: 'горбан' ].
							   among1 = 174 ifTrue: [ self replaceSlice: 'довган' ].
							   among1 = 175 ifTrue: [ self replaceSlice: 'мішен' ].
							   among1 = 176 ifTrue: [ self replaceSlice: 'домен' ].
							   among1 = 177 ifTrue: [ self replaceSlice: 'відан' ].
							   among1 = 178 ifTrue: [ self replaceSlice: 'притаман' ].
							   among1 = 179 ifTrue: [ self replaceSlice: 'нечислен' ].
							   among1 = 180 ifTrue: [ self replaceSlice: 'дорогоцін' ].
							   among1 = 181 ifTrue: [ self replaceSlice: 'нескінчен' ].
							   among1 = 182 ifTrue: [ self replaceSlice: 'барабан' ].
							   among1 = 183 ifTrue: [ self replaceSlice: 'фортепіан' ].
							   among1 = 184 ifTrue: [ self replaceSlice: 'повноцін' ].
							   among1 = 185 ifTrue: [ self replaceSlice: 'вік' ].
							   among1 = 186 ifTrue: [ self replaceSlice: 'округ' ].
							   among1 = 187 ifTrue: [ self replaceSlice: 'ліг' ].
							   among1 = 188 ifTrue: [ self replaceSlice: 'америк' ].
							   among1 = 189 ifTrue: [ self replaceSlice: 'річк' ].
							   among1 = 190 ifTrue: [ self replaceSlice: 'книг' ].
							   among1 = 191 ifTrue: [ self replaceSlice: 'африк' ].
							   among1 = 192 ifTrue: [ self replaceSlice: 'республік' ].
							   among1 = 193 ifTrue: [ self replaceSlice: 'смуг' ].
							   among1 = 194 ifTrue: [ self replaceSlice: 'бібліотек' ].
							   among1 = 195 ifTrue: [ self replaceSlice: 'присяг' ].
							   among1 = 196 ifTrue: [ self replaceSlice: 'дорог' ].
							   among1 = 197 ifTrue: [ self replaceSlice: 'ділянк' ].
							   among1 = 198 ifTrue: [ self replaceSlice: 'практик' ].
							   among1 = 199 ifTrue: [ self replaceSlice: 'футболк' ].
							   among1 = 200 ifTrue: [ self replaceSlice: 'ваг' ].
							   among1 = 201 ifTrue: [ self replaceSlice: 'виставк' ].
							   among1 = 202 ifTrue: [ self replaceSlice: 'мексик' ].
							   among1 = 203 ifTrue: [ self replaceSlice: 'праг' ].
							   among1 = 204 ifTrue: [ self replaceSlice: 'розробк' ].
							   among1 = 205 ifTrue: [ self replaceSlice: 'заток' ].
							   among1 = 206 ifTrue: [ self replaceSlice: 'точк' ].
							   among1 = 207 ifTrue: [ self replaceSlice: 'політик' ].
							   among1 = 208 ifTrue: [ self replaceSlice: 'музик' ].
							   among1 = 209 ifTrue: [ self replaceSlice: 'уваг' ].
							   among1 = 210 ifTrue: [ self replaceSlice: 'підготовк' ].
							   among1 = 211 ifTrue: [ self replaceSlice: 'гонк' ].
							   among1 = 212 ifTrue: [ self replaceSlice: 'трійк' ].
							   among1 = 213 ifTrue: [ self replaceSlice: 'сторінк' ].
							   among1 = 214 ifTrue: [ self replaceSlice: 'наук' ].
							   among1 = 215 ifTrue: [ self replaceSlice: 'підтримк' ].
							   among1 = 216 ifTrue: [ self replaceSlice: 'технік' ].
							   among1 = 217 ifTrue: [ self replaceSlice: 'низк' ].
							   among1 = 218 ifTrue: [ self replaceSlice: 'кладк' ].
							   among1 = 219 ifTrue: [ self replaceSlice: 'економік' ].
							   among1 = 220 ifTrue: [ self replaceSlice: 'стрічк' ].
							   among1 = 221 ifTrue: [ self replaceSlice: 'рук' ].
							   among1 = 222 ifTrue: [ self replaceSlice: 'збірк' ].
							   among1 = 223 ifTrue: [ self replaceSlice: 'черг' ].
							   among1 = 224 ifTrue: [ self replaceSlice: 'критик' ].
							   among1 = 225 ifTrue: [ self replaceSlice: 'фабрик' ].
							   among1 = 226 ifTrue: [ self replaceSlice: 'обкладинк' ].
							   among1 = 227 ifTrue: [ self replaceSlice: 'риг' ].
							   true ] ]) or: [
					  cursor := cursor32.
					  cursor4 := cursor.
					  limitBackward := cursor.
					  cursor := limit.
					  sliceEnd := cursor.
					  among2 := self findBack: self stemAmong2.
					  (among2 > 0 and: [
							   sliceStart := cursor.
							   among2 = 1 ifTrue: [ self replaceSlice: 'ход' ].
							   among2 = 2 ifTrue: [ self replaceSlice: 'бор' ].
							   among2 = 3 ifTrue: [ self replaceSlice: 'рост' ].
							   among2 = 4 ifTrue: [ self replaceSlice: 'ноч' ].
							   (among2 ~= 5 or: [
									    cursor <= limitBackward and: [
											    self replaceSlice: 'дом'.
											    true ] ]) and: [
									   (among2 ~= 6 or: [
											    cursor <= limitBackward and: [
													    self replaceSlice: 'стол'.
													    true ] ]) and: [
											   (among2 ~= 7 or: [
													    cursor <= limitBackward and: [
															    self replaceSlice: 'печ'.
															    true ] ]) and: [
													   (among2 ~= 8 or: [
															    cursor <= limitBackward and: [
																	    self replaceSlice: 'сол'.
																	    true ] ]) and: [
															   (among2 ~= 9 or: [
																	    cursor <= limitBackward and: [
																			    self replaceSlice: 'кон'.
																			    true ] ]) and: [
																	   (among2 ~= 10 or: [
																			    cursor <= limitBackward and: [
																					    self replaceSlice: 'гост'.
																					    true ] ]) and: [
																			   (among2 ~= 11 or: [
																					    cursor <= limitBackward and: [
																							    self replaceSlice: 'плод'.
																							    true ] ]) and: [
																					   (among2 ~= 12 or: [
																							    cursor <= limitBackward and: [
																									    self replaceSlice: 'род'.
																									    true ] ]) and: [
																							   (among2 ~= 13 or: [
																									    cursor <= limitBackward and: [
																											    self replaceSlice: 'бок'.
																											    true ] ]) and: [
																									   (among2 ~= 14 or: [
																											    cursor <= limitBackward and: [
																													    self replaceSlice: 'кот'.
																													    true ] ]) and: [
																											   (among2 ~= 15 or: [
																													    cursor <= limitBackward and: [
																															    self replaceSlice: 'рог'.
																															    true ] ]) and: [
																													   among2 ~= 16 or: [
																															   cursor <= limitBackward and: [
																																	   self replaceSlice: 'сок'.
																																	   true ] ] ] ] ] ] ] ] ] ] ] ] ] ]) and: [
							  cursor := limitBackward.
							  true ].
					  cursor := cursor4.
					  foundLaNoun := false.
					  foundTyNoun := false.
					  cursor5 := cursor.
					  limitBackward := cursor.
					  cursor := limit.
					  cursor6 := limit - cursor.
					  among3 := self findBack: self stemAmong3.
					  ((among3 > 0 or: [
							    cursor := limit - cursor6.
							    true ]) and: [
							   cursor13 := limit - cursor.
							   cursor7 := limit - cursor.
							   (((self readBack: 'ла') or: [
									     cursor := limit - cursor7.
									     (self readBack: 'ли') or: [
											     cursor := limit - cursor7.
											     self readBack: 'ло' ] ]) and: [
									    cursor11 := limit - cursor.
									    (((self readBack: 'о') and: [
											      cursor8 := limit - cursor.
											      (self readBack: 'р') not and: [
													      cursor := limit - cursor8.
													      true ] ]) or: [
											     cursor := limit - cursor11.
											     (self readBack: 'л') or: [
													     cursor := limit - cursor11.
													     ((self readBack: 'т') and: [
															      cursor9 := limit - cursor.
															      ((self readBack: 'с') and: [ cursor <= limitBackward ]) not and: [
																	      cursor := limit - cursor9.
																	      true ] ]) or: [
															     cursor := limit - cursor11.
															     (self readBack: 'д') or: [
																	     cursor := limit - cursor11.
																	     (self readBack: 'в') or: [
																			     cursor := limit - cursor11.
																			     (self readBack: 'й') or: [
																					     cursor := limit - cursor11.
																					     (self readBack: 'б') or: [
																							     cursor := limit - cursor11.
																							     (self readBack: 'п') or: [
																									     cursor := limit - cursor11.
																									     (self readBack: 'р') or: [
																											     cursor := limit - cursor11.
																											     (self readBack: 'е') and: [
																													     cursor10 := limit - cursor.
																													     (self readBack: 'в') not and: [
																															     cursor := limit - cursor10.
																															     true ] ] ] ] ] ] ] ] ] ] ]) and: [
											    foundLaNoun := true.
											    true ] ]) or: [
									   cursor := limit - cursor13.
									   (self readBack: 'ти') and: [
											   cursor12 := limit - cursor.
											   ((self readBack: 'н') or: [
													    cursor := limit - cursor12.
													    (self readBack: 'е') or: [
															    cursor := limit - cursor12.
															    (self readBack: 'о') or: [
																	    cursor := limit - cursor12.
																	    (self readBack: 'іс') or: [
																			    cursor := limit - cursor12.
																			    (self readBack: 'ис') or: [
																					    cursor := limit - cursor12.
																					    (self readBack: 'к') or: [
																							    cursor := limit - cursor12.
																							    (self readBack: 'р') or: [
																									    cursor := limit - cursor12.
																									    (self readBack: 'ш') or: [
																											    cursor := limit - cursor12.
																											    (self readBack: 'ф') or: [
																													    cursor := limit - cursor12.
																													    (self readBack: 'х') or: [
																															    cursor := limit - cursor12.
																															    (self readBack: 'п') or: [
																																	    cursor := limit - cursor12.
																																	    (self readBack: 'б') or: [
																																			    cursor := limit - cursor12.
																																			    (self readBack: 'в') or: [
																																					    cursor := limit - cursor12.
																																					    (self readBack: 'л') or: [
																																							    cursor := limit - cursor12.
																																							    (self readBack: 'м') or: [
																																									    cursor := limit - cursor12.
																																									    (self readBack: 'т') or: [
																																											    cursor := limit - cursor12.
																																											    (self readBack: 'ь') or: [
																																													    cursor := limit - cursor12.
																																													    (self readBack: 'ю') or: [
																																															    cursor := limit - cursor12.
																																															    self readBack: 'є' ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ] ]) and: [
													   foundTyNoun := true.
													   true ] ] ] ]) and: [
							  cursor := limitBackward.
							  true ].
					  cursor := cursor5.
					  foundDiminutive := false.
					  foundProfessional := false.
					  foundIa := false.
					  foundVerb := false.
					  self markRegions and: [
							  limitBackward := cursor.
							  cursor := limit.
							  cursor14 := limit - cursor.
							  (((self moveBackTo: pV) and: [
									    limit1 := limitBackward.
									    limitBackward := cursor.
									    cursor := limit - cursor14.
									    true ]) and: [
									   cursor15 := limit - cursor.
									   cursor22 := limit - cursor.
									   self perfectiveGerund or: [
											   cursor := limit - cursor22.
											   (self reflexiveFull and: [
													    foundVerb := true.
													    true ]) or: [
													   cursor := limit - cursor22.
													   cursor16 := limit - cursor.
													   ((self reflexive and: [
															     foundVerb := true.
															     true ]) or: [
															    cursor := limit - cursor16.
															    true ]) and: [
															   cursor21 := limit - cursor.
															   self verbalNoun or: [
																	   cursor := limit - cursor21.
																	   cursor17 := limit - cursor.
																	   cursor18 := limit - cursor.
																	   (self professional and: [
																			    foundProfessional := true.
																			    true ]) or: [
																			   cursor := limit - cursor18.
																			   self diminutive and: [
																					   foundDiminutive := true.
																					   true ] ].
																	   cursor := limit - cursor17.
																	   cursor19 := limit - cursor.
																	   (foundProfessional not and: [
																			    cursor := limit - cursor19.
																			    true ]) and: [
																			   cursor20 := limit - cursor.
																			   self adjective or: [
																					   cursor := limit - cursor20.
																					   (self verb and: [
																							    foundVerb := true.
																							    true ]) or: [
																							   cursor := limit - cursor20.
																							   self noun ] ] ] ] ] ] ].
									   cursor := limit - cursor15.
									   cursor23 := limit - cursor.
									   found1 := ((self diminutiveStem and: [
											               foundDiminutive := true.
											               true ]) or: [
											              cursor := limit - cursor23.
											              true ]) and: [
											             cursor24 := limit - cursor.
											             cursor25 := limit - cursor.
											             (foundDiminutive not and: [
													              cursor := limit - cursor25.
													              true ]) and: [
													             cursor26 := limit - cursor.
													             (foundProfessional not and: [
															              cursor := limit - cursor26.
															              true ]) and: [
															             cursor27 := limit - cursor.
															             (foundIa not and: [
																	              cursor := limit - cursor27.
																	              true ]) and: [ self professional ] ] ].
											             cursor := limit - cursor24.
											             cursor28 := limit - cursor.
											             cursor29 := limit - cursor.
											             (foundVerb not and: [
													              cursor := limit - cursor29.
													              true ]) and: [ self comparative ].
											             cursor := limit - cursor28.
											             cursor30 := limit - cursor.
											             self derivational.
											             cursor := limit - cursor30.
											             cursor31 := limit - cursor.
											             self tidyUp.
											             cursor := limit - cursor31.
											             true ].
									   limitBackward := limit1.
									   found1 ]) and: [
									  cursor := limitBackward.
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> stemAmong1 [

	^ self
		  among: 17
		  strings:
			  #( #( 'вартості' 1 ) #( 'вартостей' 1 ) #( 'вартість' 1 ) #( 'вартістю' 1 ) #( 'совість' 2 ) #( 'совісті' 2 )
			     #( 'совістю' 2 ) #( 'рік' 3 ) #( 'році' 3 ) #( 'київ' 4 ) #( 'осіб' 5 ) #( 'людей' 6 ) #( 'могила' 7 ) #( 'могили'
			        7 ) #( 'могилу' 7 ) #( 'могилі' 7 ) #( 'могилою' 7 ) #( 'кирило' 8 ) #( 'кирила' 8 ) #( 'кирилу' 8 ) #( 'кирилом'
			        8 ) #( 'данило' 9 ) #( 'данила' 9 ) #( 'данилу' 9 ) #( 'данилом' 9 ) #( 'данилі' 9 ) #( 'толстой' 10 )
			     #( 'чимало' 11 ) #( 'замало' 12 ) #( 'немало' 13 ) #( 'невдало' 14 ) #( 'досконало' 15 ) #( 'генерала' 16 )
			     #( 'генерали' 16 ) #( 'адмірала' 17 ) #( 'маршала' 18 ) #( 'кардинала' 19 ) #( 'фінали' 20 ) #( 'півфінали' 21 )
			     #( 'канали' 22 ) #( 'журнали' 23 ) #( 'сигнали' 24 ) #( 'мінерали' 25 ) #( 'кристали' 26 ) #( 'метали' 27 )
			     #( 'квартали' 28 ) #( 'верства' 29 ) #( 'верстви' 29 ) #( 'верству' 29 ) #( 'верстві' 29 ) #( 'верствою' 29 )
			     #( 'верств' 29 ) #( 'мельник' 30 ) #( 'мельника' 30 ) #( 'мельнику' 30 ) #( 'мельником' 30 ) #( 'мельники' 30 )
			     #( 'мельників' 30 ) #( 'кристала' 26 ) #( 'матерія' 31 ) #( 'матерії' 31 ) #( 'матерію' 31 ) #( 'матерією' 31 )
			     #( 'досить' 32 ) #( 'втекти' 33 ) #( 'утекти' 34 ) #( 'померти' 35 ) #( 'померла' 35 ) #( 'померли' 35 ) #( 'померло'
			        35 ) #( 'вимерла' 36 ) #( 'вимерли' 36 ) #( 'вдерлися' 37 ) #( 'новела' 38 ) #( 'новели' 38 ) #( 'альбом' 39 )
			     #( 'альбому' 39 ) #( 'мініальбом' 40 ) #( 'мініальбому' 40 ) #( 'геном' 41 ) #( 'геному' 41 ) #( 'диплом' 42 )
			     #( 'прийом' 43 ) #( 'прийому' 43 ) #( 'підйом' 44 ) #( 'підйому' 44 ) #( 'синдром' 45 ) #( 'синдрому' 45 )
			     #( 'аеродром' 46 ) #( 'аеродрому' 46 ) #( 'шолом' 47 ) #( 'астроном' 48 ) #( 'агроном' 49 ) #( 'режим' 50 )
			     #( 'режими' 50 ) #( 'напрям' 51 ) #( 'напрями' 51 ) #( 'іслам' 52 ) #( 'мадам' 53 ) #( 'вільям' 54 ) #( 'максим' 55 )
			     #( 'вадим' 56 ) #( 'артем' 57 ) #( 'єрусалим' 58 ) #( 'в''єтнам' 59 ) #( 'амстердам' 60 ) #( 'освіти' 61 )
			     #( 'результати' 62 ) #( 'втрати' 63 ) #( 'палати' 64 ) #( 'гармати' 65 ) #( 'депутати' 66 ) #( 'витрати' 67 )
			     #( 'солдати' 68 ) #( 'штати' 69 ) #( 'орбіти' 70 ) #( 'кімнати' 71 ) #( 'просвіти' 72 ) #( 'страти' 73 ) #( 'координати'
			        74 ) #( 'лауреати' 75 ) #( 'кандидати' 76 ) #( 'чемпіонати' 77 ) #( 'плити' 78 ) #( 'апарати' 79 ) #( 'препарати'
			        80 ) #( 'еліти' 81 ) #( 'звіти' 82 ) #( 'оплати' 83 ) #( 'світи' 84 ) #( 'сплати' 85 ) #( 'виплати' 86 )
			     #( 'експонати' 87 ) #( 'іспити' 88 ) #( 'цитати' 89 ) #( 'маргарити' 90 ) #( 'гранати' 91 ) #( 'повіти' 92 )
			     #( 'запити' 93 ) #( 'демократи' 94 ) #( 'формати' 95 ) #( 'агрегати' 96 ) #( 'статей' 97 ) #( 'сімей' 98 ) #( 'музей'
			        99 ) #( 'ліцей' 100 ) #( 'хокей' 101 ) #( 'єврей' 102 ) #( 'ієрей' 103 ) #( 'орфей' 104 ) #( 'тадей' 105 )
			     #( 'мацей' 106 ) #( 'прометей' 107 ) #( 'матей' 108 ) #( 'птолемей' 109 ) #( 'сідней' 110 ) #( 'дісней' 111 )
			     #( 'бруней' 112 ) #( 'еней' 113 ) #( 'іриней' 114 ) #( 'ювілей' 115 ) #( 'привілей' 116 ) #( 'клей' 117 ) #( 'мавзолей'
			        118 ) #( 'дисплей' 119 ) #( 'галілей' 120 ) #( 'десяти' 121 ) #( 'десять' 121 ) #( 'січень' 122 ) #( 'березень'
			        123 ) #( 'квітень' 124 ) #( 'травень' 125 ) #( 'червень' 126 ) #( 'липень' 127 ) #( 'серпень' 128 ) #( 'вересень'
			        129 ) #( 'жовтень' 130 ) #( 'грудень' 131 ) #( 'рівень' 132 ) #( 'учень' 133 ) #( 'ступінь' 134 ) #( 'промінь'
			        135 ) #( 'камінь' 136 ) #( 'корінь' 137 ) #( 'п''яти' 138 ) #( 'дев''яти' 139 ) #( 'пророк' 140 ) #( 'пророка'
			        140 ) #( 'пророку' 140 ) #( 'пророком' 140 ) #( 'пророки' 140 ) #( 'пророків' 140 ) #( 'людина' 6 ) #( 'людини'
			        6 ) #( 'людині' 6 ) #( 'людину' 6 ) #( 'людиною' 6 ) #( 'дитина' 141 ) #( 'дитини' 141 ) #( 'дитині' 141 )
			     #( 'дитину' 141 ) #( 'дитиною' 141 ) #( 'день' 142 ) #( 'дня' 142 ) #( 'дню' 142 ) #( 'днем' 142 ) #( 'дні' 142 )
			     #( 'днів' 142 ) #( 'дням' 142 ) #( 'днями' 142 ) #( 'днях' 142 ) #( 'земель' 143 ) #( 'будівель' 144 ) #( 'голів' 145 )
			     #( 'євангеліє' 146 ) #( 'осінь' 147 ) #( 'львів' 148 ) #( 'харків' 149 ) #( 'чернігів' 150 ) #( 'миколаїв' 151 )
			     #( 'тернопіль' 152 ) #( 'бориспіль' 153 ) #( 'березань' 154 ) #( 'астрахань' 155 ) #( 'ботошань' 156 ) #( 'остання'
			        157 ) #( 'останню' 157 ) #( 'останні' 157 ) #( 'південні' 158 ) #( 'щоденні' 159 ) #( 'священні' 160 )
			     #( 'джованні' 161 ) #( 'лозанні' 162 ) #( 'відстань' 163 ) #( 'відстанню' 163 ) #( 'тайвань' 164 ) #( 'гавань' 165 )
			     #( 'бретань' 166 ) #( 'кубань' 167 ) #( 'пристань' 168 ) #( 'познань' 169 ) #( 'рязань' 170 ) #( 'юньнань' 171 )
			     #( 'хайнань' 172 ) #( 'горбань' 173 ) #( 'довгань' 174 ) #( 'мішень' 175 ) #( 'мішенню' 175 ) #( 'доменні' 176 )
			     #( 'відання' 177 ) #( 'віданні' 177 ) #( 'притаманні' 178 ) #( 'нечисленні' 179 ) #( 'дорогоцінні' 180 )
			     #( 'нескінченні' 181 ) #( 'барабанні' 182 ) #( 'фортепіанні' 183 ) #( 'повноцінні' 184 ) #( 'віці' 185 ) #( 'окрузі'
			        186 ) #( 'лізі' 187 ) #( 'америці' 188 ) #( 'річці' 189 ) #( 'книзі' 190 ) #( 'африці' 191 ) #( 'республіці'
			        192 ) #( 'смузі' 193 ) #( 'бібліотеці' 194 ) #( 'присязі' 195 ) #( 'дорозі' 196 ) #( 'ділянці' 197 ) #( 'практиці'
			        198 ) #( 'футболці' 199 ) #( 'вазі' 200 ) #( 'виставці' 201 ) #( 'мексиці' 202 ) #( 'празі' 203 ) #( 'розробці'
			        204 ) #( 'затоці' 205 ) #( 'точці' 206 ) #( 'політиці' 207 ) #( 'музиці' 208 ) #( 'увазі' 209 ) #( 'підготовці'
			        210 ) #( 'гонці' 211 ) #( 'трійці' 212 ) #( 'сторінці' 213 ) #( 'науці' 214 ) #( 'підтримці' 215 ) #( 'техніці'
			        216 ) #( 'низці' 217 ) #( 'кладці' 218 ) #( 'економіці' 219 ) #( 'стрічці' 220 ) #( 'руці' 221 ) #( 'збірці' 222 )
			     #( 'черзі' 223 ) #( 'критиці' 224 ) #( 'фабриці' 225 ) #( 'обкладинці' 226 ) #( 'ризі' 227 ) #( 'біля' 228 )
			     #( 'проти' 228 ) #( 'коли' 228 ) #( 'далі' 228 ) #( 'разом' 228 ) #( 'саме' 228 ) #( 'мало' 228 ) #( 'потім' 228 )
			     #( 'тому' 228 ) #( 'лише' 228 ) #( 'дуже' 228 ) #( 'майже' 228 ) #( 'тоді' 228 ) #( 'себе' 228 ) #( 'знову' 228 )
			     #( 'замість' 228 ) #( 'поки' 228 ) #( 'окрім' 228 ) #( 'куди' 228 ) #( 'весь' 228 ) #( 'увесь' 228 ) #( 'треба' 228 )
			     #( 'кого' 228 ) #( 'кому' 228 ) #( 'тебе' 228 ) #( 'десь' 228 ) #( 'ледь' 228 ) #( 'туди' 228 ) #( 'нічого' 228 )
			     #( 'інакше' 228 ) #( 'чому' 228 ) #( 'досі' 228 ) #( 'звідки' 228 ) #( 'звідси' 228 ) #( 'звідти' 228 ) #( 'щойно' 228 )
			     #( 'справді' 228 ) #( 'завжди' 228 ) #( 'сьогодні' 228 ) #( 'згодом' 228 ) #( 'іноді' 228 ) #( 'інколи' 228 )
			     #( 'колись' 228 ) #( 'відтоді' 228 ) #( 'дотепер' 228 ) #( 'справ' 228 ) #( 'держав' 228 ) #( 'сибір' 228 )
			     #( 'вплив' 228 ) #( 'посів' 228 ) #( 'архів' 228 ) #( 'масив' 228 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> stemAmong2 [

	^ self
		  among: 18
		  endings:
			  #( #( 'хід' 1 ) #( 'бір' 2 ) #( 'ріст' 3 ) #( 'ніч' 4 ) #( 'дім' 5 ) #( 'стіл' 6 ) #( 'піч' 7 ) #( 'сіль' 8 ) #( 'кінь'
			        9 ) #( 'гість' 10 ) #( 'плід' 11 ) #( 'рід' 12 ) #( 'бік' 13 ) #( 'кіт' 14 ) #( 'ріг' 15 ) #( 'сік' 16 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> stemAmong3 [

	^ self among: 19 endings: #( #( 'тися' 1 ) #( 'тись' 1 ) #( 'лась' 1 ) #( 'вся' 1 ) #( 'всь' 1 ) #( 'ся' 1 ) #( 'сь' 1 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> tidyUp [

	| among1 cursor1 cursor2 |
	sliceEnd := cursor.
	among1 := self findBack: self tidyUpAmong1.
	^ among1 > 0 and: [
			  sliceStart := cursor.
			  (among1 ~= 1 or: [
					   cursor1 := limit - cursor.
					   (foundVerb not and: [
							    cursor := limit - cursor1.
							    true ]) and: [
							   self replaceSlice: ''.
							   sliceEnd := cursor.
							   (self readBack: 'н') and: [
									   sliceStart := cursor.
									   (self readBack: 'н') and: [
											   self replaceSlice: ''.
											   true ] ] ] ]) and: [
					  (among1 ~= 2 or: [
							   cursor2 := limit - cursor.
							   ((self readBack: 'б') or: [
									    cursor := limit - cursor2.
									    (self readBack: 'п') or: [
											    cursor := limit - cursor2.
											    (self readBack: 'в') or: [
													    cursor := limit - cursor2.
													    self readBack: 'м' ] ] ]) and: [
									   self replaceSlice: ''.
									   true ] ]) and: [
							  (among1 ~= 3 or: [
									   (self readBack: 'н') and: [
											   self replaceSlice: ''.
											   true ] ]) and: [
									  among1 = 4 ifTrue: [ self replaceSlice: '' ].
									  true ] ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> tidyUpAmong1 [

	^ self among: 16 endings: #( #( 'іш' 1 ) #( 'л' 2 ) #( 'н' 3 ) #( 'ь' 4 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> v [

	^ self grouping: 1 characters: 'аеиіоуєїюя'
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> verb [

	| cursor1 among1 cursor2 cursor3 cursor4 cursor5 cursor6 cursor7 cursor8 cursor9 cursor10 cursor11 cursor12 cursor13 cursor14 |
	cursor14 := limit - cursor.
	sliceEnd := cursor.
	^ ((self readBack: 'остей') and: [
			   sliceStart := cursor.
			   cursor1 := limit - cursor.
			   ((cursor <= limitBackward) not and: [
					    cursor := limit - cursor1.
					    true ]) and: [
					   self replaceSlice: ''.
					   true ] ]) or: [
			  cursor := limit - cursor14.
			  sliceEnd := cursor.
			  among1 := self findBack: self verbAmong1.
			  among1 > 0 and: [
					  sliceStart := cursor.
					  among1 = 1 ifTrue: [
							  foundIa := true.
							  self replaceSlice: '' ].
					  (among1 ~= 2 or: [
							   foundIa := true.
							   cursor3 := limit - cursor.
							   cursor2 := limit - cursor.
							   ((cursor <= limitBackward or: [
									     cursor := limit - cursor2.
									     (self readBack: 'т') or: [
											     cursor := limit - cursor2.
											     (self readBack: 'ч') or: [
													     cursor := limit - cursor2.
													     (self readBack: 'ш') or: [
															     cursor := limit - cursor2.
															     (self readBack: 'щ') or: [
																	     cursor := limit - cursor2.
																	     (self readBack: 'м') or: [
																			     cursor := limit - cursor2.
																			     (self readBack: 'н') or: [
																					     cursor := limit - cursor2.
																					     self readBack: 'л' ] ] ] ] ] ] ]) and: [
									    self replaceSlice: ''.
									    true ]) or: [
									   cursor := limit - cursor3.
									   self replaceSlice: 'е'.
									   true ] ]) and: [
							  among1 = 3 ifTrue: [ self replaceSlice: '' ].
							  (among1 ~= 4 or: [
									   cursor4 := limit - cursor.
									   ((self readBackIn: self v) not and: [
											    cursor := limit - cursor4.
											    true ]) and: [
											   foundIa := true.
											   self replaceSlice: ''.
											   true ] ]) and: [
									  (among1 ~= 5 or: [
											   cursor5 := limit - cursor.
											   cursor6 := limit - cursor.
											   (((self readBack: 'с') or: [
													     cursor := limit - cursor6.
													     (self readBack: 'ц') or: [
															     cursor := limit - cursor6.
															     self readBack: '''' ] ]) not and: [
													    cursor := limit - cursor5.
													    true ]) and: [
													   foundIa := true.
													   self replaceSlice: ''.
													   true ] ]) and: [
											  among1 = 6 ifTrue: [ self replaceSlice: 'ув' ].
											  among1 = 7 ifTrue: [ self replaceSlice: 'юв' ].
											  (among1 ~= 8 or: [
													   cursor7 := limit - cursor.
													   ((self readBack: 'о') not and: [
															    cursor := limit - cursor7.
															    true ]) and: [
															   cursor8 := limit - cursor.
															   (cursor <= limitBackward or: [
																	    cursor := limit - cursor8.
																	    self readBackIn: self v ]) and: [
																	   self replaceSlice: ''.
																	   true ] ] ]) and: [
													  (among1 ~= 9 or: [
															   cursor9 := limit - cursor.
															   cursor10 := limit - cursor.
															   (((self readBack: 'ств') or: [
																	     cursor := limit - cursor10.
																	     self readBack: 'цтв' ]) not and: [
																	    cursor := limit - cursor9.
																	    true ]) and: [
																	   self replaceSlice: ''.
																	   true ] ]) and: [
															  (among1 ~= 10 or: [
																	   cursor11 := limit - cursor.
																	   (foundLaNoun not and: [
																			    cursor := limit - cursor11.
																			    true ]) and: [
																			   self replaceSlice: ''.
																			   true ] ]) and: [
																	  (among1 ~= 11 or: [
																			   cursor12 := limit - cursor.
																			   ((self readBack: 'іст') not and: [
																					    cursor := limit - cursor12.
																					    true ]) and: [
																					   self replaceSlice: ''.
																					   true ] ]) and: [
																			  among1 ~= 12 or: [
																					  cursor13 := limit - cursor.
																					  (foundTyNoun not and: [
																							   cursor := limit - cursor13.
																							   true ]) and: [
																							  self replaceSlice: ''.
																							  true ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> verbAmong1 [

	^ self
		  among: 7
		  endings:
			  #( #( 'ати' 1 ) #( 'іти' 1 ) #( 'ити' 1 ) #( 'яв' 1 ) #( 'яла' 1 ) #( 'яли' 1 ) #( 'яло' 1 ) #( 'яє' 1 ) #( 'яють' 1 )
			     #( 'яємо' 1 ) #( 'яєте' 1 ) #( 'яєш' 1 ) #( 'атиме' 1 ) #( 'атимуть' 1 ) #( 'атимемо' 1 ) #( 'атиму' 1 ) #( 'итиме'
			        1 ) #( 'итимуть' 1 ) #( 'итиму' 1 ) #( 'ітиме' 1 ) #( 'ятиме' 1 ) #( 'ятимуть' 1 ) #( 'аю' 1 ) #( 'ють' 1 )
			     #( 'уть' 1 ) #( 'ають' 1 ) #( 'ємо' 1 ) #( 'імо' 1 ) #( 'емо' 1 ) #( 'имо' 1 ) #( 'єте' 1 ) #( 'іте' 1 ) #( 'ете' 1 )
			     #( 'ите' 1 ) #( 'йте' 1 ) #( 'єм' 1 ) #( 'ить' 1 ) #( 'їть' 1 ) #( 'єш' 1 ) #( 'еш' 1 ) #( 'иш' 1 ) #( 'ила' 1 )
			     #( 'или' 1 ) #( 'ило' 1 ) #( 'іла' 1 ) #( 'іли' 1 ) #( 'іло' 1 ) #( 'ає' 1 ) #( 'аємо' 1 ) #( 'аєте' 1 ) #( 'аєш' 1 )
			     #( 'є' 1 ) #( 'й' 1 ) #( 'ей' 2 ) #( 'ав' 3 ) #( 'ів' 3 ) #( 'ив' 3 ) #( 'ала' 4 ) #( 'али' 4 ) #( 'ало' 4 ) #( 'яти'
			        5 ) #( 'ять' 5 ) #( 'ує' 6 ) #( 'ують' 6 ) #( 'уємо' 6 ) #( 'уєте' 6 ) #( 'уєш' 6 ) #( 'ює' 7 ) #( 'юють' 7 )
			     #( 'юємо' 7 ) #( 'юєте' 7 ) #( 'юєш' 7 ) #( 'в' 8 ) #( 'у' 9 ) #( 'ла' 10 ) #( 'ли' 10 ) #( 'ло' 10 ) #( 'ю' 11 )
			     #( 'ти' 12 ) )
]

{ #category : 'routines' }
SnowballUkrainianStemmer >> verbalNoun [

	| cursor1 limit1 found1 among1 among2 cursor2 |
	cursor2 := limit - cursor.
	cursor1 := limit - cursor.
	^ ((((self moveBackTo: p2) and: [
			     limit1 := limitBackward.
			     limitBackward := cursor.
			     cursor := limit - cursor1.
			     true ]) and: [
			    sliceEnd := cursor.
			    among1 := self findBack: self verbalNounAmong1.
			    found1 := among1 > 0 and: [
					              sliceStart := cursor.
					              true ].
			    limitBackward := limit1.
			    found1 ]) and: [
			   foundIa := true.
			   foundVerb := true.
			   self replaceSlice: ''.
			   true ]) or: [
			  cursor := limit - cursor2.
			  sliceEnd := cursor.
			  among2 := self findBack: self verbalNounAmong2.
			  among2 > 0 and: [
					  sliceStart := cursor.
					  foundIa := true.
					  foundVerb := true.
					  self replaceSlice: ''.
					  true ] ]
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> verbalNounAmong1 [

	^ self
		  among: 13
		  endings: #( #( 'іння' 1 ) #( 'інню' 1 ) #( 'інні' 1 ) #( 'інням' 1 ) #( 'іннями' 1 ) #( 'іннях' 1 ) #( 'інь' 1 ) )
]

{ #category : 'tables' }
SnowballUkrainianStemmer >> verbalNounAmong2 [

	^ self
		  among: 14
		  endings:
			  #( #( 'ання' 1 ) #( 'яння' 1 ) #( 'ення' 1 ) #( 'анню' 1 ) #( 'анні' 1 ) #( 'анням' 1 ) #( 'аннями' 1 ) #( 'аннях' 1 )
			     #( 'янню' 1 ) #( 'янні' 1 ) #( 'янням' 1 ) #( 'яннями' 1 ) #( 'яннях' 1 ) #( 'енню' 1 ) #( 'енні' 1 ) #( 'енням' 1 )
			     #( 'еннями' 1 ) #( 'еннях' 1 ) #( 'ань' 1 ) #( 'ень' 1 ) #( 'янь' 1 ) )
]
