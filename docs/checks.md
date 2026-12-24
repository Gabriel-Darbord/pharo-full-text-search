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
| `TextRandomCheck` | the answers to random questions with those of a slow and simple search, which reads every text again; an index after random changes with a new index; damaged files |
| `TextScoresCheck` | the scores of random questions with those of [bm25s](https://github.com/xhluca/bm25s) |
| `CranfieldCheck` | the scores for the Cranfield collection with those of bm25s, and how good the answers are beside [Tantivy](https://github.com/quickwit-oss/tantivy) |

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

With the group `Checks`, evaluate `TextSpeed imageMethods report` and
`TextSpeed randomTexts report`. This measures the time to build an index of the
classes and methods of the image, and of random texts, with the memory, the
file, and the time of questions. Then `python checks/speed.py methods random`
does the same with Tantivy. The numbers depend on the machine, so no check has a
limit for them.

## On GitHub

`ci.yml` runs the tests and all the checks that need only files from GitHub, on
each version of Pharo that is stable. A merge waits for them. `optional.yml`
runs the same on the version of Pharo that is in development, and it runs the
Cranfield comparison, because that download comes from another server. A merge
does not wait for these.

All of them run on Linux.
