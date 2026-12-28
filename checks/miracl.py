"""Measure how good the answers to the questions of MIRACL are.

    python checks/miracl.py th zh ja

It reads every file of checks/results whose name starts with the language and
ends with ".run". Such a file has the best 100 passages of each question, from
the class MiraclCheck or from checks/lucene/Miracl.java. The measures are those
of MIRACL: nDCG of the first 10, and the recall of the first 100. A question
without an answer counts as 0.

The range beside a measure is where the mean falls in 95 of 100 draws, when the
questions are drawn again at random. When a second name comes after "against=",
the last columns are the mean difference from that run, with its range:

    python checks/miracl.py th against=th-pharo-characters
"""

import math
import pathlib
import sys

import numpy

import results

MIRACL = pathlib.Path(__file__).resolve().parent / "downloads/miracl"
DRAWS = 2000


def read_judgements(language):
    """Answer the numbers of the right passages, for each question."""
    judgements = {}
    file = MIRACL / f"qrels.miracl-v1.0-{language}-dev.tsv"
    for line in file.read_text(encoding="ascii").splitlines():
        question, _, passage, value = line.split()
        right = judgements.setdefault(question, set())
        if int(value) > 0:
            right.add(passage)
    return {question: right for question, right in judgements.items() if right}


def read_run(file):
    """Answer the passages of each question, the best one first."""
    found = {}
    for line in file.read_text(encoding="utf-8").splitlines():
        question, passage, _ = line.split("\t")
        found.setdefault(question, []).append(passage)
    return found


def measures(run, judgements):
    """Answer an array with a row for each question: nDCG@10 and recall@100."""
    rows = []
    for question, right in judgements.items():
        answer = run.get(question, [])
        gain = sum(1 / math.log2(place + 2) for place, each in enumerate(answer[:10]) if each in right)
        best = sum(1 / math.log2(place + 2) for place in range(min(10, len(right))))
        rows.append((gain / best, len(right.intersection(answer[:100])) / len(right)))
    return numpy.array(rows)


def describe(rows):
    random = numpy.random.default_rng(1)
    draws = random.integers(len(rows), size=(DRAWS, len(rows)))
    low, high = numpy.percentile(rows[draws].mean(axis=1), [2.5, 97.5], axis=0)
    mean = rows.mean(axis=0)
    return "".join(
        f"{mean[i]:9.4f} ({low[i]:7.4f} to {high[i]:7.4f})" for i in range(2)
    )


def report(language, against):
    judgements = read_judgements(language)
    files = sorted(results.RESULTS.glob(f"{language}-*.run"))
    runs = {file.stem: measures(read_run(file), judgements) for file in files}
    print(f"{language}: {len(judgements)} questions. nDCG@10, recall@100")
    for name, rows in runs.items():
        line = f"{name:36}{describe(rows)}"
        if against in runs and name != against:
            line += "  |" + describe(rows - runs[against])
        print(line)


if __name__ == "__main__":
    languages = [each for each in sys.argv[1:] if "=" not in each]
    options = dict(each.split("=", 1) for each in sys.argv[1:] if "=" in each)
    if not languages:
        sys.exit(__doc__)
    for language in languages:
        report(language, options.get("against"))
