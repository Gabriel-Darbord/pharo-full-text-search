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
  say little, such as *the*, and keeps the [stem](stemming.md) of each word. In
  a language without spaces, it [finds the words](#languages-without-spaces).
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
It works for all scripts. The rules have no dictionary. In a text without spaces,
such as Chinese, Japanese or Thai, they make a word of almost each character.

## Languages without spaces

`language:` has an analyzer for six languages that put no space between two
words. Five of them need a dictionary, which is in a group of the baseline:

| Language | Codes | What is a word | Group to load |
| --- | --- | --- | --- |
| `thai` | `th`, `tha` | a word of the dictionary | `Thai` |
| `lao` | `lo`, `lao` | a word of the dictionary | `Lao` |
| `khmer` | `km`, `khm` | a word of the dictionary | `Khmer` |
| `burmese` | `my`, `mya`, `bur` | a word of the dictionary | `Burmese` |
| `chinese` | `zh`, `zho`, `chi` | a word of the dictionary | `ChineseJapanese` |
| `japanese` | `ja`, `jpn` | a character, or a run of Katakana | none |

```smalltalk no example
Metacello new
	baseline: 'FullTextSearch';
	repository: 'github://Gabriel-Darbord/pharo-full-text-search:main/src';
	load: #( 'default' 'Thai' )
```

`default` loads no dictionary. The group `Dictionaries` loads all of them. When a
dictionary is not loaded, `language:` signals a `TextDictionaryError` that names
the group.

In Thai, a question needs no spaces either. It is cut as the text is:

```smalltalk
| index hit |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'thai';
	yourself.
index addAll: #( 'ประเทศไทยมีภาษาไทยเป็นภาษาราชการ' 'อาหารทะเลสดที่ตลาดเช้า' ).
hit := (index search: 'ตลาดอาหาร') first.
(hit excerpt markedFrom: '[' to: ']'). "'[อาหาร]ทะเลสดที่[ตลาด]เช้า'"
hit := (index search: '"อาหารทะเล"') first.
(hit excerpt markedFrom: '[' to: ']'). "'[อาหารทะเล]สดที่ตลาดเช้า'"
(index search: 'ประเท*') size. "1"
```

In Chinese, change the ranking too. With the ranking of a new index, the answers
are less good: see [the measures](#why-each-language-is-cut-this-way).

```smalltalk
| index hit |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'chinese';
	ranking: (TextBM25 k1: 0.9 b: 0.4);
	yourself.
index addAll: #( '北京大学是一所中国的大学' '我在上海学习中文' ).
hit := (index search: '中国大学') first.
(hit excerpt markedFrom: '[' to: ']'). "'北京[大学]是一所[中国]的[大学]'"
(index search: '"北京大学"') size. "1"
(index search: '学*') size. "1"
```

In Japanese, each character is a word, and characters that stand side by side in
the question are searched each for itself:

```smalltalk
| index hit |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'japanese';
	yourself.
index addAll: #( '京都で古いお寺を見ました' 'ﾗｰﾒﾝとコーヒー' ).
hit := (index search: '京都のお寺') first.
(hit excerpt markedFrom: '[' to: ']'). "'[京都]で古い[お寺]を見ました'"
(index search: 'ラーメン') size. "1"
```

What to know about them:

- The words that a person types without spaces are read as `requireAll` or
  `requireAny` of the parser says. In quotes, they are a phrase.
- After `-` or `NOT`, a text without spaces is a phrase. If not, each of its
  words alone would take documents away.
- A dictionary cuts a text by its neighbours, so a word can be cut in another
  way in the question than in the text. Then it is not found. This happens most
  with names that are not in the dictionary.
- With characters, a word is also found inside another one: `京都` finds `東京都`.
- A text in another language in the same field is cut as `TextWordBreaker` does.
  An English word keeps its form, as there are no stems.
- `TextWidthStep` is in the chains for Chinese and Japanese. It makes `ABC` of
  the wide letters `ＡＢＣ`, and `ラーメン` of the narrow `ﾗｰﾒﾝ`.

For a field with texts in several of these languages, give one breaker the
dictionaries of all of them. Give it to the text and to the question:

```smalltalk
| analyzer breaker |
breaker := TextDictionaryBreaker languages: #( 'thai' 'chinese' ).
analyzer := TextAnalyzer plain.
analyzer
	breaker: breaker;
	questionBreaker: breaker.
analyzer stringsIn: 'ภาษาไทย 北京大学'. "#('ภาษา' 'ไทย' '北京' '大学')"
```

The same two messages with `TextDictionaryBreaker language: 'japanese'` cut
Japanese into words of the dictionary. This needs the group `ChineseJapanese`.

An index that is [saved in a file](files.md) or is [on disk](disk-index.md) knows
its dictionary. When an image without this dictionary opens it, or one that has
another version of it, the error says so.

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
- `questionBreaker:` cuts what a person types without spaces. A new analyzer has
  none, and then such a text is a phrase.
- `maximumWordSize:` sets how many characters of a very long word are used.

The steps of this project are:

| Class | What it does |
| --- | --- |
| `TextWidthStep` | writes a wide or a narrow letter of Chinese and Japanese as the usual one |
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
