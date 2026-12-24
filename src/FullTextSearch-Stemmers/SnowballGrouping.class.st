"
I am a set of characters, such as the vowels of a language. Snowball calls it a grouping.

```smalltalk
((SnowballGrouping characters: 'aeiou') includes: $e). ""true""
```

first: the lowest code point of my characters.
flags: a byte for each code point from there, 1 for a character that is in the set.
"
Class {
	#name : 'SnowballGrouping',
	#superclass : 'Object',
	#instVars : [
		'first',
		'flags'
	],
	#category : 'FullTextSearch-Stemmers-Runtime',
	#package : 'FullTextSearch-Stemmers',
	#tag : 'Runtime'
}

{ #category : 'instance creation' }
SnowballGrouping class >> characters: aString [

	^ self new setCharacters: aString
]

{ #category : 'testing' }
SnowballGrouping >> includes: aCharacter [

	| index |
	index := aCharacter asInteger - first + 1.
	^ (index between: 1 and: flags size) and: [ (flags at: index) = 1 ]
]

{ #category : 'initialization' }
SnowballGrouping >> setCharacters: aString [

	| codePoints |
	codePoints := aString asArray collect: [ :each | each asInteger ].
	first := codePoints min.
	flags := ByteArray new: codePoints max - first + 1.
	codePoints do: [ :each | flags at: each - first + 1 put: 1 ]
]
