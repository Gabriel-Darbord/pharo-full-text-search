"
I cut a run of characters of a script without spaces into pairs of neighbours, as the `CJKAnalyzer` of Lucene does. No analyzer of this project uses me. I am here to be measured beside the other ways to cut.

```smalltalk
| analyzer |
analyzer := TextAnalyzer plain.
analyzer breaker: TextPairBreaker new.
analyzer stringsIn: '北京大学 Pharo'. ""#('北京' '京大' '大学' 'pharo')""
```

Lucene does this for Chinese, Japanese and Korean. I do it for Thai too.
"
Class {
	#name : 'TextPairBreaker',
	#superclass : 'TextWordBreaker',
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'private' }
TextPairBreaker >> isPair: aString [
	"A question gives me each of its pairs again, one by one. Such a pair can start with a vowel sign, which is no word when it stands alone."

	^ aString size = 2 and: [ aString allSatisfy: [ :each | self isPaired: each asInteger ] ]
]

{ #category : 'private' }
TextPairBreaker >> isPaired: aCodePoint [
	"Han, Hiragana, Katakana and Hangul as in Lucene, and Thai."

	aCodePoint < 16r0E00 ifTrue: [ ^ false ].
	aCodePoint <= 16r0E7F ifTrue: [ ^ true ].
	aCodePoint < 16r1100 ifTrue: [ ^ false ].
	aCodePoint <= 16r11FF ifTrue: [ ^ true ].
	aCodePoint < 16r2E80 ifTrue: [ ^ false ].
	aCodePoint <= 16r9FFF ifTrue: [ ^ true ].
	(aCodePoint between: 16rAC00 and: 16rD7FF) ifTrue: [ ^ true ].
	(aCodePoint between: 16rF900 and: 16rFAFF) ifTrue: [ ^ true ].
	(aCodePoint between: 16rFF66 and: 16rFFDC) ifTrue: [ ^ true ].
	^ aCodePoint between: 16r20000 and: 16r3FFFF
]

{ #category : 'private' }
TextPairBreaker >> pairsFrom: first to: last do: aBlock [

	first = 0 ifTrue: [ ^ self ].
	first = last ifTrue: [ ^ aBlock value: first value: first ].
	first to: last - 1 do: [ :index | aBlock value: index value: index + 1 ]
]

{ #category : 'enumerating' }
TextPairBreaker >> wordsIn: aString do: aBlock [

	| first last |
	(self isPair: aString) ifTrue: [ ^ aBlock value: 1 value: 2 ].
	first := last := 0.
	super wordsIn: aString do: [ :start :stop |
			(self isPaired: (aString at: start) asInteger)
				ifTrue: [
						(first > 0 and: [ last = (start - 1) ]) ifFalse: [
								self pairsFrom: first to: last do: aBlock.
								first := start ].
						last := stop ]
				ifFalse: [
						self pairsFrom: first to: last do: aBlock.
						first := last := 0.
						aBlock value: start value: stop ] ].
	self pairsFrom: first to: last do: aBlock
]
