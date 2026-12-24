"""Compare how good the answers of FullTextSearch and of Tantivy are.

    python checks/cranfield.py

Both programs get the same words of the Cranfield collection, and answer its
225 questions. The measures are the usual ones: the precision of the first 10
hits, nDCG of the first 10, and the mean average precision. It is an error when
FullTextSearch is worse by more than 0.005 in one of them.
"""

import math
import pathlib
import sys

import tantivy

import results

JUDGEMENTS = pathlib.Path(__file__).resolve().parent / "downloads/cranfield/cranqrel"
LIMIT = 0.005


def read_judgements():
    """Answer, for each question from 0, how much each relevant text is worth.

    In the file, 1 is a complete answer and 4 is of minimum interest. The code
    -1 is not explained there: it counts as of no interest.
    """
    judgements = {}
    for line in JUDGEMENTS.read_text(encoding="ascii").splitlines():
        if line.strip():
            question, text, code = map(int, line.split())
            if code > 0:
                judgements.setdefault(question - 1, {})[text - 1] = 5 - code
    return judgements


def answers_of_tantivy(texts, questions):
    builder = tantivy.SchemaBuilder()
    builder.add_unsigned_field("number", stored=True)
    builder.add_text_field("text", tokenizer_name="words")
    schema = builder.build()
    index = tantivy.Index(schema)
    words = tantivy.TextAnalyzerBuilder(tantivy.Tokenizer.whitespace()).build()
    index.register_tokenizer("words", words)
    writer = index.writer(num_threads=1)
    for number, text in enumerate(texts):
        writer.add_document(tantivy.Document(number=number, text=" ".join(text)))
    writer.commit()
    writer.wait_merging_threads()
    index.reload()
    searcher = index.searcher()
    for question in questions:
        parts = [
            (tantivy.Occur.Should, tantivy.Query.term_query(schema, "text", word))
            for word in question
        ]
        found = searcher.search(tantivy.Query.boolean_query(parts), len(texts))
        yield [searcher.doc(place)["number"][0] for _, place in found.hits]


def gain(values):
    return sum(value / math.log2(place + 2) for place, value in enumerate(values))


def measure(answers, judgements):
    """Answer the mean of each measure, over the questions with judgements."""
    precision = ndcg = average = 0.0
    for question, answer in enumerate(answers):
        worth = judgements.get(question)
        if not worth:
            continue
        values = [worth.get(text, 0) for text in answer]
        precision += sum(value > 0 for value in values[:10]) / 10
        best = sorted(worth.values(), reverse=True)
        ndcg += gain(values[:10]) / gain(best[:10])
        good = 0
        for place, value in enumerate(values, 1):
            if value > 0:
                good += 1
                average += good / place / len(worth)
    count = len(judgements)
    return {"P@10": precision / count, "nDCG@10": ndcg / count, "MAP": average / count}


if __name__ == "__main__":
    judgements = read_judgements()
    texts = results.read_words("cranfield-texts.txt")
    questions = results.read_words("cranfield-questions.txt")
    ours = measure(
        [list(found) for found, _ in results.read_hits("cranfield-scores.bin")],
        judgements,
    )
    theirs = measure(answers_of_tantivy(texts, questions), judgements)
    print(f"{len(texts)} texts, {len(judgements)} questions with judgements")
    print(f"{'':10}{'FullTextSearch':>15}{'Tantivy':>10}")
    for name, value in ours.items():
        print(f"{name:10}{value:15.4f}{theirs[name]:10.4f}")
    if any(value < theirs[name] - LIMIT for name, value in ours.items()):
        sys.exit("The answers of FullTextSearch are worse.")
