"""Compare the scores of FullTextSearch with those of bm25s.

    python checks/scores.py random cranfield

Both programs get the same words, and use the same formula with the same
parameters. Every text that has a word of the question must be a hit of both,
and no score may differ by more than 0.000000001.
"""

import sys

import bm25s
import numpy

import results

LIMIT = 1e-9


def compare(name):
    texts = results.read_words(f"{name}-texts.txt")
    questions = results.read_words(f"{name}-questions.txt")
    program = bm25s.BM25(method="lucene", k1=1.2, b=0.75, dtype="float64")
    program.index(texts, show_progress=False)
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
        ordered = bool((scores[:-1] >= scores[1:]).all())
        wrong += not (same_hits and ordered and difference <= LIMIT)
        answered += 1
        hits += len(found)
    print(
        f"{name}: {len(texts)} texts, {answered} questions, {hits} hits, "
        f"{wrong} questions with a difference, largest difference {largest:.3g}"
    )
    return answered > 0 and wrong == 0


if __name__ == "__main__":
    if not sys.argv[1:]:
        sys.exit(__doc__)
    if not all([compare(name) for name in sys.argv[1:]]):
        sys.exit(1)
