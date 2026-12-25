# Checks

## The tests

Load the group `Tests` and run the package `FullTextSearch-Tests`:

```smalltalk
Metacello new
	baseline: 'FullTextSearch';
	repository: 'tonel://path/to/pharo-full-text-search/src';
	load: 'Tests'
```

The tests read `data`, `README.md` and `docs` in the repository that the package
was loaded from. When it is somewhere else, say where:

```smalltalk
FullTextSearchFiles repositoryDirectory: 'path/to/pharo-full-text-search' asFileReference
```

They also run the examples of the class comments, of the README and of these
pages. In an example, the comment at the end of a line is what the expression
prints.

## The comparisons

The group `Checks` has the package `FullTextSearch-Checks`. It compares this
project with other programs. It takes minutes, and it needs files that are not
in the repository. The programs in `checks` are in Python:

```
python -m pip install -r checks/requirements.txt
python checks/download.py snowball cranfield
```

Then run the test classes of the package in the image. They read
`checks/downloads` and write to `checks/results`. After them, run the
comparisons that are in Python:

```
python checks/scores.py random cranfield
python checks/cranfield.py
```

| Class | What it compares |
| --- | --- |
| `SnowballDataCheck` | the stem of every word in the lists of the Snowball project |
| `TextBestHitsCheck` | the best hits of 10,000 random questions with those of a search in all the documents, while the index changes; a search with bounds that are too low, which must give wrong answers |
| `TextRandomCheck` | the answers to random questions with those of a slow and simple search, which reads every text again; an index after random changes with a new index; damaged files |
| `TextScoresCheck` | the scores of random questions with those of [bm25s](https://github.com/xhluca/bm25s) |
| `CranfieldCheck` | the scores for the Cranfield collection with those of bm25s, and how good the answers are beside [Tantivy](https://github.com/quickwit-oss/tantivy) |

`checks/scores.py` puts the scores of bm25s in order itself, and compares the
best 1, 10 and 100 hits too. It also reads the answers of a search that is wrong
on purpose, and fails when it finds no mistake there. `TextBestHitsCheck` writes
in `checks/results/best-hits.txt` how many questions took each
[path](best-hits.md#where-documents-can-be-left-out). `wentOver` is how many
began with the ranges and then looked at all the documents.

The other programs get the words that this project made of the texts. So the
comparison is about the index and the scores, and not about how a text is cut.

The random numbers start from a fixed number. A run on one version of Pharo is
the same each time.

## How good the answers are

The Cranfield collection has 1,400 short texts about flight, 225 questions, and
the judgement of people which texts answer each question. `checks/cranfield.py`
prints three usual measures: how many of the first ten hits are right, nDCG of
the first ten, and the mean average precision. In the collection, the best
judgement is 1 and the lowest is 4. The value of a text is 5 minus its
judgement. Some lines have the judgement -1, which is not explained. They count
as wrong.

The collection does not name a licence. So it is not in this repository, and
`checks/download.py` compares its checksum.

## Speed

With the group `Checks`, evaluate these lines:

```smalltalk no example
TextSpeed imageMethods report.
TextSpeed randomTexts report.
TextSpeed evenTexts report.
TextSpeed codeSearch reportWords
```

Each of the first three builds an index and answers a report. It has the time
and the allocated bytes of three things: to read only the words, to build with
`add:` for each text, and to build with `addAll:`. Then come the memory, the file, and the time
of each group of questions, with `search:limit:` and with `bestHits:for:`. A
group has a median, and the time that 95 of 100 questions stay under. Then `python checks/speed.py even methods random` does the same with
Tantivy, with the same texts and questions.

| Texts | What they are |
| --- | --- |
| `imageMethods` | the source of each method in the image |
| `randomTexts` | 100,000 texts of up to 200 words. A few words are in most of them, as in a language |
| `evenTexts` | 100,000 texts that are all as long and as good as each other. No text can be left out early |

The group `common` asks for the words that are in the most texts.

`reportStages` in the place of `report` shows where the time of a question goes:
the words of the question, the postings, the scores, the keys, the order, the
excerpts, and the way from a key on the keyboard to the rows of the window. For
each stage it shows the time, the memory that was allocated, and the time in the
garbage collector.

`reportWords` compares `search:limit:` and `bestHits:for:` for questions of 1 to
20 common words, with 10 hits and with the 200 hits of a window. It also says for
how many questions `bestHits:for:` was slower. `codeSearch` is the index of the
window for the code, with its five fields. The other texts have one field.

`reportLeftOut` shows how many blocks and scores a search for the best 10 hits
leaves out, how many of its answers are wrong, which must be 0, and how much
memory the blocks take. The numbers for `randomTexts` and `evenTexts` are the
same on each machine. The methods are not the same in each image.

The other numbers depend on the machine, so no check has a limit for them.

## On GitHub

`ci.yml` runs the tests and all the checks that need only files from GitHub, on
each version of Pharo that is stable. A merge waits for them. `optional.yml`
runs the same on the version of Pharo that is in development, and it runs the
Cranfield comparison, because that download comes from another server. A merge
does not wait for these.

All of them run on Linux.
