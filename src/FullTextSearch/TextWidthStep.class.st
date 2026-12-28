"
I give one form to the letters of Chinese and Japanese texts that can be written in two. A Latin letter or a digit can be as wide as a Chinese character. A Katakana can be half as wide, with its sound mark as a character of its own.

```smalltalk
TextWidthStep new convert: 'Ｐｈａｒｏ１３'. ""'Pharo13'""
(TextWidthStep new convert: 'ﾀﾞﾝｽ') = 'ダンス'. ""true""
```

I answer what the normalization form KC of Unicode answers for these letters. I leave all other characters as they are.
"
Class {
	#name : 'TextWidthStep',
	#superclass : 'TextStep',
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'private' }
TextWidthStep >> compose: aCharacter with: aMark [
	"Answer the Kana with its sound mark, or nil when there is none."

	| letters index |
	letters := aMark = 16r3099
		           ifTrue: [ self voicedKana ]
		           ifFalse: [ self plosiveKana ].
	index := letters first indexOf: aCharacter.
	^ index = 0 ifFalse: [ letters second at: index ]
]

{ #category : 'converting' }
TextWidthStep >> convert: aString [
	"Most words have none of these characters."

	^ (aString isWideString and: [ aString anySatisfy: [ :each | self isChanged: each asInteger ] ])
		  ifTrue: [ self convertAll: aString ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
TextWidthStep >> convertAll: aString [

	| characters |
	characters := OrderedCollection new: aString size.
	aString do: [ :each |
			| codePoint composite |
			codePoint := self usualFormOf: each asInteger.
			composite := ((codePoint between: 16r3099 and: 16r309A) and: [ characters isNotEmpty ]) ifTrue: [
				             self compose: characters last with: codePoint ].
			composite ifNil: [ characters add: codePoint asCharacter ] ifNotNil: [ characters at: characters size put: composite ] ].
	^ String withAll: characters
]

{ #category : 'testing' }
TextWidthStep >> isChanged: aCodePoint [
	"The sound marks of Kana. The wide forms of ASCII. The narrow forms of Katakana."

	aCodePoint < 16r3099 ifTrue: [ ^ false ].
	^ aCodePoint <= 16r309A or: [ (aCodePoint between: 16rFF01 and: 16rFF5E) or: [ aCodePoint between: 16rFF65 and: 16rFF9F ] ]
]

{ #category : 'accessing' }
TextWidthStep >> narrowKatakana [
	"Answer the usual forms of the characters from 16rFF65 to 16rFF9D, in their order."

	^ '・ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン'
]

{ #category : 'accessing' }
TextWidthStep >> plosiveKana [
	"Answer the letters without the round sound mark, and those with it."

	^ #( 'はひふへほハヒフヘホ' 'ぱぴぷぺぽパピプペポ' )
]

{ #category : 'private' }
TextWidthStep >> usualFormOf: aCodePoint [

	(aCodePoint between: 16rFF01 and: 16rFF5E) ifTrue: [ ^ aCodePoint - 16rFEE0 ].
	(aCodePoint between: 16rFF65 and: 16rFF9D) ifTrue: [ ^ (self narrowKatakana at: aCodePoint - 16rFF64) asInteger ].
	^ (aCodePoint between: 16rFF9E and: 16rFF9F)
		  ifTrue: [ aCodePoint - 16rFF9E + 16r3099 ]
		  ifFalse: [ aCodePoint ]
]

{ #category : 'accessing' }
TextWidthStep >> voicedKana [
	"Answer the letters without the double sound mark, and those with it."

	^ #( 'うかきくけこさしすせそたちつてとはひふへほゝウカキクケコサシスセソタチツテトハヒフヘホワヰヱヲヽ' 'ゔがぎぐげござじずぜぞだぢづでどばびぶべぼゞヴガギグゲゴザジズゼゾダヂヅデドバビブベボヷヸヹヺヾ' )
]
