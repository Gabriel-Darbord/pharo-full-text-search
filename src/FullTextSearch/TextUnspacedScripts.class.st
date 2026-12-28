"
I know the scripts that put no space between two words: Thai, Lao, Khmer, Burmese, and those of Chinese and Japanese.

```smalltalk
TextUnspacedScripts includes: $a. ""false""
TextUnspacedScripts areIn: 'font 北京'. ""true""
```

A text in one of them needs a `TextDictionaryBreaker` to be cut into words. So a question or an excerpt with such a text is not cut at its spaces only.

Korean has spaces between its words, so it is not one of them.
"
Class {
	#name : 'TextUnspacedScripts',
	#superclass : 'Object',
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'testing' }
TextUnspacedScripts class >> areIn: aString [
	"Tell whether aString has at least one character of these scripts."

	^ aString isWideString and: [ aString anySatisfy: [ :each | self includes: each ] ]
]

{ #category : 'testing' }
TextUnspacedScripts class >> includes: aCharacter [

	| codePoint |
	codePoint := aCharacter asInteger.
	codePoint < 16r0E00 ifTrue: [ ^ false ].
	^ self ranges anySatisfy: [ :each | codePoint between: each first and: each last ]
]

{ #category : 'testing' }
TextUnspacedScripts class >> ranges [
	"Thai and Lao. Burmese. Khmer. Burmese for other languages, in two parts. From the Chinese radicals to the last Chinese character of the first plane, with the signs of Japanese in between. Characters for older standards. The narrow signs of Japanese. The older signs of Japanese. The rarer Chinese characters."

	^ #( #( 16r0E00 16r0EFF ) #( 16r1000 16r109F ) #( 16r1780 16r17FF ) #( 16rA9E0 16rA9FF ) #( 16rAA60 16rAA7F )
	     #( 16r2E80 16r9FFF ) #( 16rF900 16rFAFF ) #( 16rFF66 16rFF9F ) #( 16r1AFF0 16r1B16F ) #( 16r20000 16r3FFFF ) )
]
