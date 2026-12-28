# Changelog

## Unreleased

- An index of objects by the words in their texts, with fields and weights.
  Objects can be added, changed and removed at any time. The index can hold
  them strongly, weakly, or by a key.
- A chain of steps from a text to its words, for texts in all scripts and for
  names in code.
- The words of Thai, Lao, Khmer, Burmese and Chinese, which have no spaces
  between them, from the dictionaries of ICU. Each dictionary is in a group that
  is loaded only by its name. Japanese is searched by its characters. Questions
  without spaces, phrases, starts of words and excerpts work in these languages.
- Stems for the 39 algorithms of Snowball 3.2.1, translated to Pharo by a
  program, and lists of common words for some of the languages.
- Questions with words, phrases, starts of words, words that are nearly right,
  fields, AND, OR, NOT and brackets, as a text or as messages.
- Scores by BM25, with an explanation of each score.
- Answers with pages, excerpts, places, counts by a property, and another order.
- `bestHits:for:` answers only the first hits of a question. It is exact, and it
  leaves out documents that cannot be among them. When this would take longer
  than to look at all the documents, it looks at all of them.
- `addAll:` reads many objects quicker than `add:` for each one, and an analyzer
  makes the words with less memory.
- An index can be saved to a file and opened again. A damaged file is refused.
- An index on disk, `TextDiskIndex`, that can be larger than the memory. It has
  the questions, the answers and the scores of the index in memory. It opens at
  once, and a commit writes only what is new. A commit is complete or did not
  happen. One image writes, and others can search meanwhile. `asDiskIndexOn:`
  and `importFile:` make it from an index in memory or from its file.
- A search in the classes and methods of the image, with a window, that follows
  the changes of the code. Tabs in the inspector for an index and a hit.
