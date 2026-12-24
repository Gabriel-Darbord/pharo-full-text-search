"""Compare the scores of FullTextSearch with those of bm25s.

    python checks/scores.py random cranfield

Both programs get the same words, and use the same formula with the same
parameters. Every text that has a word of the question must be a hit of both,
and no score may differ by more than 0.000000001.

The best 1, 10 and 100 hits must be the first ones when the scores of bm25s are
put in order here, with the text that was read first before one with the same
score. The two programs do not add in the same order, so two texts can be equal
in one and not in the last digit of the other. Such a pair is counted, and it
is no mistake.

A last file has the best hits of a search that is wrong on purpose. The
comparison has to find this.
"""

import sys

import bm25s
import numpy

import results

LIMIT = 1e-9
SIZES = (1, 10, 100)


class BestHits:
    """Counts what is right and wrong in one file of best hits."""

    def __init__(self, name):
        self.lists = results.read_hits(name)
        self.answered = self.wrong = self.ties = 0

    def compare(self, expected):
        """Look at the next question. expected has the score of each text."""
        found = numpy.flatnonzero(expected)
        order = found[numpy.lexsort((found, -expected[found]))]
        for size in SIZES:
            texts, scores = next(self.lists)
            self.answered += 1
            best = order[:size]
            if len(texts) != len(best) or len(set(texts)) != len(texts):
                self.wrong += 1
            elif numpy.array_equal(texts, best):
                self.wrong += not numpy.all(numpy.abs(scores - expected[best]) <= LIMIT)
            else:
                near = numpy.abs(expected[texts] - expected[best]) <= LIMIT
                right = numpy.abs(scores - expected[texts]) <= LIMIT
                if near.all() and right.all() and in_order(texts, scores):
                    self.ties += 1
                else:
                    self.wrong += 1

    def is_at_end(self):
        return next(self.lists, None) is None


def in_order(texts, scores):
    """Tell whether the best is first, and of two equal ones the first text."""
    higher = scores[:-1] > scores[1:]
    equal = scores[:-1] == scores[1:]
    return bool((higher | (equal & (texts[:-1] < texts[1:]))).all())


def compare(name):
    texts = results.read_words(f"{name}-texts.txt")
    questions = results.read_words(f"{name}-questions.txt")
    program = bm25s.BM25(method="lucene", k1=1.2, b=0.75, dtype="float64")
    program.index(texts, show_progress=False)
    best = BestHits(f"{name}-best.bin")
    low = BestHits(f"{name}-low.bin")
    answered = hits = wrong = 0
    largest = 0.0
    for question, (found, scores) in zip(
        questions, results.read_hits(f"{name}-scores.bin"), strict=True
    ):
        known = [word for word in question if word in program.vocab_dict]
        expected = program.get_scores(known) if known else numpy.zeros(len(texts))
        given = numpy.zeros(len(texts))
        given[found] = scores
        difference = float(numpy.abs(given - expected).max())
        largest = max(largest, difference)
        same_hits = numpy.array_equal(numpy.sort(found), numpy.flatnonzero(expected))
        wrong += not (same_hits and in_order(found, scores) and difference <= LIMIT)
        answered += 1
        hits += len(found)
        best.compare(expected)
        low.compare(expected)
    print(
        f"{name}: {len(texts)} texts, {answered} questions, {hits} hits, "
        f"{wrong} questions with a difference, largest difference {largest:.3g}"
    )
    print(
        f"{name}, best {', '.join(map(str, SIZES))}: {best.answered} lists, "
        f"{best.wrong} wrong, {best.ties} with a tie in the last digits"
    )
    print(f"{name}, bounds that are too low: {low.wrong} of {low.answered} lists wrong")
    return (
        answered > 0
        and wrong == 0
        and best.wrong == 0
        and low.wrong > 0
        and best.is_at_end()
        and low.is_at_end()
    )


if __name__ == "__main__":
    if not sys.argv[1:]:
        sys.exit(__doc__)
    if not all([compare(name) for name in sys.argv[1:]]):
        sys.exit(1)
