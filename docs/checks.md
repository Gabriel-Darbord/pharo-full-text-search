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
python checks/scores.py random random-disk cranfield cranfield-disk
python checks/cranfield.py
```

| Class | What it compares |
| --- | --- |
| `SnowballDataCheck` | the stem of every word in the lists of the Snowball project |
| `TextBestHitsCheck` | the best hits of 10,000 random questions with those of a search in all the documents, while the index changes; a search with bounds that are too low, which must give wrong answers |
| `TextRandomCheck` | the answers to random questions with those of a slow and simple search, which reads every text again; an index after random changes with a new index; damaged files |
| `TextScoresCheck` | the scores of random questions with those of [bm25s](https://github.com/xhluca/bm25s) |
| `CranfieldCheck` | the scores for the Cranfield collection with those of bm25s, and how good the answers are beside [Tantivy](https://github.com/quickwit-oss/tantivy) |
| `DictionaryWordsCheck` | the words of Thai, Chinese and Japanese with those of [Lucene](https://lucene.apache.org): see [below](#languages-without-spaces) |
| `MiraclCheck` | how good the answers are in these languages, beside Lucene |
| `TextDiskCheck` | the index on disk with the one in memory: see [below](#the-index-on-disk) |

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

## The index on disk

`TextScoresCheck` and `CranfieldCheck` write the scores two times, from the
index in memory and from one on disk. The two files must have the same bytes, so
the hits, their order and every bit of the scores are the same. `scores.py`
compares both with bm25s. The index on disk was made in ten commits, with other
documents that were removed again.

`TextDiskCheck` makes 5,000 random changes, with commits, merges and new
openings between them, and compares the answers with those of an index in memory.
With other changes it opens the folder again at each moment at which the image
could die: before a commit gets its name, after it, and after each file that is
deleted. The last commit must be there, and all of it. Some of these commits
fail, as on a full disk, and the writer goes on after that.

It changes or cuts bytes in 2,000 files. Each time, the answers must be right, or
a `TextIndexFileError` must name the file. Then it puts faults in the
code: a removed document comes back after a merge, a commit is without its last
write, a commit forgets the removed documents, a commit writes again a file that
the last one needs, and the scores count the wrong number of documents. The
check has to find each of them.

Some checks need processes that die, or several at the same time.
`checks/disk.py` starts them. It needs a virtual machine, and an image in which
the group `Checks` is loaded:

```
python checks/disk.py kills faults readers large --vm path/to/pharo --image path/to/Pharo.image
```

- `kills` ends a process at 300 random moments of its changes, commits and
  merges. Each time, the next process must find the last commit that was
  complete, or the one that was under way, and all of it. It prints how many
  kills hit a commit, a merge, and so on.
- `faults` does the same with a commit that is written in two parts under its
  last name. It must find mistakes.
- `readers` has one process that writes and three that search, for five minutes.
  Every answer must belong to one commit. Another process tries to write from
  time to time, and must be refused.
- `large` builds an index that is five times as large as the memory that the
  virtual machine may take, searches in it, and prints the highest memory. It
  takes some minutes and some space on the disk.

A kill ends the process, not the computer. The writer waits for the disk at each
step of a commit, but no check here takes the power away.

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

## Languages without spaces

The passages are from Wikipedia. They come from
[MIRACL](https://huggingface.co/datasets/miracl/miracl), which is under the
licence Apache 2.0. They are not in this repository. `checks/download.py` names
the versions and compares the checksums. Lucene needs Java 21.

`DictionaryWordsCheck` cuts 10,000 passages of each language with the
dictionaries. `checks/lucene/Words.java` does the same with the `ICUTokenizer` of
Lucene. It gives Lucene the version of ICU that the dictionaries here come from,
because Lucene brings an older one. `checks/words.py` compares the place of
every word. Each difference must have one of the four reasons that the program
explains.

```
python checks/download.py miracl-words lucene
javac -d checks/results/classes -cp "checks/downloads/lucene/*" checks/lucene/*.java
java -cp "checks/results/classes:checks/downloads/lucene/*" Words checks th zh ja
python checks/words.py th zh ja
python checks/scores.py th th-disk zh zh-disk ja ja-disk
```

On Windows, the separator in the class path is `;`. The last line compares the
scores for the same passages with those of bm25s, from the index in memory and
from the one on disk.

`MiraclCheck` answers the questions of the set `dev` of MIRACL with the analyzer
of each language. `checks/lucene/Miracl.java` does the same with several
analyzers of Lucene. People have judged which passages answer each question, and
`checks/miracl.py` prints nDCG of the first ten and the recall of the first 100:

```
python checks/download.py miracl lucene
java -Xmx4g -cp "checks/results/classes:checks/downloads/lucene/*" Miracl checks th
python checks/miracl.py th zh ja
```

The Thai passages are all there. For Chinese and Japanese, the corpus has 5 and 7
million passages, so `checks/download.py` keeps every judged passage and a fixed
sample of the others. With fewer wrong passages the measures are higher, so
compare them only with those of the same sample.

`MiraclCheck` runs only by hand. It takes some minutes for a language, and the
download is large. `MiraclRun` measures the other ways to cut a text. The
results are in [From text to words](words.md#why-each-language-is-cut-this-way).

## Speed

With the group `Checks`, evaluate these lines:

```smalltalk no example
TextSpeed imageMethods report.
TextSpeed randomTexts report.
TextSpeed evenTexts report.
TextSpeed codeSearch reportWords.
TextSpeed randomTexts reportDisk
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

`reportDisk` measures the index in memory, and then one on disk with the same
texts: to open it with a tenth of the texts and with all, to answer the
questions, to add 1,000 texts and one text, to commit, and to merge.

The other numbers depend on the machine, so no check has a limit for them.

## On GitHub

`ci.yml` runs the tests and all the checks that need only files from GitHub, on
each version of Pharo that is stable. A merge waits for them. `optional.yml`
runs the same on the version of Pharo that is in development. It also runs the
Cranfield comparison and `DictionaryWordsCheck`, because their downloads come
from other servers. A merge does not wait for these.

All of them run on Linux. `large` and `MiraclCheck` run only by hand. On Windows, where an open
file cannot be deleted, the checks run by hand too.
