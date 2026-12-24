"""Reads the files that the class TextScoresFile writes in checks/results."""

import pathlib

import numpy

RESULTS = pathlib.Path(__file__).resolve().parent / "results"


def read_words(name):
    """Answer a list of words for each line of a file."""
    text = (RESULTS / name).read_text(encoding="utf-8")
    return [line.split(" ") if line else [] for line in text.split("\n")[:-1]]


def read_hits(name):
    """Yield, for each question, the numbers of the texts from 0, and their scores."""
    data = (RESULTS / name).read_bytes()
    place = 0
    while place < len(data):
        size = int.from_bytes(data[place : place + 4], "little")
        place += 4
        texts = numpy.frombuffer(data, "<u4", size, place).astype(int) - 1
        place += 4 * size
        yield texts, numpy.frombuffer(data, "<f8", size, place)
        place += 8 * size
