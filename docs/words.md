# From text to words

A `TextAnalyzer` turns a text into the words of an index. First a word breaker
cuts the text. Then each word goes through a chain of small steps. A step
changes the word, leaves it out, or makes several words of it.

The words of a question go through the same chain, so that both sides meet.

## The chains that are ready

```smalltalk
(TextAnalyzer plain stringsIn: 'The Café was closed.'). "#('the' 'cafe' 'was' 'closed')"
((TextAnalyzer language: 'english') stringsIn: 'The Café was closed.'). "#('cafe' 'close')"
(TextAnalyzer code stringsIn: 'readStreamDo:'). "#('read' 'stream' 'do')"
((TextAnalyzer code: 'english') stringsIn: 'isReadingFonts'). "#('is' 'read' 'font')"
```

- `plain` is for a text in any language. It makes small letters and removes
  accents.
- `language:` is for a text in one language. It also leaves out the words that
  say little, such as *the*, and keeps the [stem](stemming.md) of each word.
- `code` is for the names of a program. It cuts them into their parts.
- `code:` does both: it cuts names, and keeps the stems of a language. It leaves
  out no word, because *do* and *at* say something in a name.

A field of an index takes a language or an analyzer:

```smalltalk
TextIndex new
	field: #name of: [ :class | class name ] analyzer: TextAnalyzer code;
	field: #comment of: [ :class | class comment ] language: 'english'
```

## Where a text is cut

`TextWordBreaker` follows the rules of Unicode for words, from the project
[UnicodeSegmentation](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation).
It works for all scripts. The rules have no dictionary, so a text in Chinese,
Japanese or Thai is not cut into real words.

## Change the chain

Change an analyzer before you give it the first text.

```smalltalk
| analyzer |
analyzer := TextAnalyzer language: 'english'.
analyzer removeSteps: TextStopWordStep.
analyzer addStep: (TextBlockStep named: 'no numbers' converting: [ :word |
	(word allSatisfy: [ :each | each isDigit ]) ifFalse: [ word ] ]).
analyzer stringsIn: 'The 14 fonts'. "#('the' 'font')"
```

- `addStep:` puts a step at the end, and `addStep:before:` puts it before the
  first step of a class.
- `removeSteps:` removes the steps of a class.
- `breaker:` replaces the word breaker.
- `maximumWordSize:` sets how many characters of a very long word are used.

The steps of this project are:

| Class | What it does |
| --- | --- |
| `TextCompositionStep` | writes a letter and its accent as one character |
| `TextNameSplittingStep` | cuts `readStreamDo:` into *read*, *Stream*, *Do* |
| `TextLowercaseStep` | makes small letters |
| `TextStopWordStep` | leaves out common words, from the list of a language or from yours |
| `TextStemStep` | keeps the stem of the word |
| `TextFoldingStep` | removes accents |
| `TextBlockStep` | does what your block says |

The order matters. The stems need the accents, so accents are removed after
them. The list of common words has small letters, so it comes after
`TextLowercaseStep`.

For a step of your own, make a subclass of `TextStep` and implement `convert:`,
or `wordsFrom:` when one word can become several. The result must depend on the
word only, because the analyzer remembers it.

## What an analyzer remembers

Most of the time to build an index goes into the words. The same words come
again and again, so an analyzer remembers what the steps made of the last ones,
up to 20,000. It looks for a word at its place in the text, and copies it only
when it is new. The memory for this stays small, and several processes can use
one analyzer. When you change the chain, it forgets the words.
