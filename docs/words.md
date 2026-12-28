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
- Before `*`, the last word is not finished, so the dictionary could cut the words
  before it in the wrong place. Each place where the last word can start is tried:
  `ร้านอาห*` finds `ร้านอาหาร`.
- With a dictionary, a word ends where a number or a word of another script
  starts. `ช่อง3` is `ช่อง` and `3`, and `ใช้iPhone` is `ใช้` and `iphone`. Letters
  and digits of other scripts stay together, as in `3G`.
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

## Why each language is cut this way

There are three usual ways to cut a text without spaces: into the words of a
dictionary, into characters, and into pairs of neighbours, as the `CJKAnalyzer`
of Lucene does. The way was chosen for each language with the questions of the
set `dev` of [MIRACL](https://huggingface.co/datasets/miracl/miracl). They are
asked to passages of Wikipedia, and people have judged the answers.

- nDCG@10 says how good the first ten answers are.
- Recall@100 says how many of the right passages are among the first 100.

Both go from 0 to 1. Each way was measured with the ranking of a new index, `k1`
1.2 and `b` 0.75, and with `TextBM25 k1: 0.9 b: 0.4`, which
[Anserini](https://github.com/castorini/anserini) uses. The rows of Lucene are
from the same passages and questions, with the version 10.6.1. The way that
`language:` takes is in bold.

### Thai: words of the dictionary

733 questions, all 542,166 passages. Anserini publishes 0.484 and 0.887.

| Way | nDCG@10, 1.2 and 0.75 | recall@100 | nDCG@10, 0.9 and 0.4 | recall@100 |
| --- | --- | --- | --- | --- |
| **words of the dictionary** | 0.454 | 0.877 | 0.507 | 0.902 |
| characters | 0.239 | 0.558 | 0.225 | 0.535 |
| pairs | 0.440 | 0.830 | 0.426 | 0.808 |
| Lucene, `ICUTokenizer` | 0.460 | 0.884 | 0.509 | 0.903 |
| Lucene, `StandardAnalyzer` | 0.187 | 0.461 | 0.243 | 0.474 |
| Lucene, `CJKAnalyzer` | 0.187 | 0.461 | 0.242 | 0.474 |
| Lucene, `ThaiAnalyzer` | 0.443 | 0.867 | 0.501 | 0.893 |

The words are the best of the three ways in all four columns. With the ranking of
a new index, pairs come near, but they need twice the memory, and a question
takes more than ten times as long. The two analyzers of Lucene that have no
dictionary for Thai keep the text between two spaces as one word. They find
nothing for about one question in three.

Lao, Khmer and Burmese follow Thai. They were not measured.

### Chinese: words of the dictionary

393 questions, 496,185 passages: every passage that was judged, and a fixed
tenth of the others.

| Way | nDCG@10, 1.2 and 0.75 | recall@100 | nDCG@10, 0.9 and 0.4 | recall@100 |
| --- | --- | --- | --- | --- |
| **words of the dictionary** | 0.322 | 0.744 | 0.380 | 0.774 |
| characters | 0.336 | 0.792 | 0.342 | 0.780 |
| pairs | 0.276 | 0.741 | 0.332 | 0.775 |
| Lucene, `ICUTokenizer` | 0.325 | 0.748 | 0.380 | 0.775 |
| Lucene, `StandardAnalyzer` | 0.341 | 0.794 | 0.337 | 0.777 |
| Lucene, `CJKAnalyzer` | 0.280 | 0.743 | 0.331 | 0.772 |
| Lucene, `SmartChineseAnalyzer` | 0.319 | 0.761 | 0.369 | 0.766 |

The words with `k1: 0.9 b: 0.4` have the best first answers of the three ways.
With the ranking of a new index, the characters find more of the right passages
than the words do. So set the ranking when an index has Chinese texts. The
ranking is that of the whole index, so `language:` cannot set it for one field.

### Japanese: characters

860 questions, 504,031 passages: every passage that was judged, and a fixed
fourteenth of the others.

| Way | nDCG@10, 1.2 and 0.75 | recall@100 | nDCG@10, 0.9 and 0.4 | recall@100 |
| --- | --- | --- | --- | --- |
| words of the dictionary | 0.484 | 0.909 | 0.521 | 0.924 |
| **characters** | 0.523 | 0.913 | 0.546 | 0.928 |
| pairs | 0.442 | 0.872 | 0.483 | 0.895 |
| Lucene, `ICUTokenizer` | 0.485 | 0.910 | 0.519 | 0.923 |
| Lucene, `StandardAnalyzer` | 0.525 | 0.913 | 0.542 | 0.926 |
| Lucene, `CJKAnalyzer` | 0.447 | 0.876 | 0.484 | 0.901 |
| Lucene, `JapaneseAnalyzer` | 0.485 | 0.916 | 0.533 | 0.937 |

With both rankings, the characters have better first answers than the words of
the dictionary, and find as many of the right passages. Many Japanese words have
one or two characters, and a run of Katakana is one word without a dictionary
too. With `k1: 0.9 b: 0.4`, the `JapaneseAnalyzer` of Lucene finds a few more of
the right passages. It knows the grammar and the basic form of a word, which a
list of words does not.

### How to read these numbers

- The passages in Chinese and Japanese are a sample. With fewer wrong passages
  every number is higher, so compare them only with each other.
- When other questions are drawn, a mean moves by 0.02 to 0.04. Two ways are
  compared on the same questions, which is more exact: `checks/miracl.py` prints
  the range of each difference.
- With the same words, this project and Lucene differ a little. Lucene keeps the
  length of a text in one byte, and its `ICUTokenizer` was used without a step
  that removes accents.

[Checks](checks.md#languages-without-spaces) says how to measure again.

## What a dictionary costs

An image that loads no group of a language has nothing of this. The numbers are
rounded.

| Group | Added to the image | Added to the memory when it is used |
| --- | --- | --- |
| `Thai` | 0.1 MB | 0.2 MB |
| `Lao` | 0.2 MB | 0.2 MB |
| `Khmer` | 0.5 MB | 0.5 MB |
| `Burmese` | 0.2 MB | 0.3 MB |
| `ChineseJapanese` | 1.4 MB | 2.8 MB |

- The first group also brings the code that all of them share, which is less than
  1 MB.
- A dictionary is unpacked when it is used for the first time. This takes less
  than a fifth of a second.
- To read texts takes longer than with single characters: up to a third longer in
  Thai, and two to three times as long in Chinese.
- To answer a question takes less time, as a word is in fewer texts than a
  character. Among the passages above, it was about 3 times faster in Chinese, and
  more than 20 times faster in Thai.
