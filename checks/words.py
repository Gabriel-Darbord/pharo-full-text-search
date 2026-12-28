"""Compare the words of an analyzer with those of the ICUTokenizer of Lucene.

    python checks/words.py th zh ja

Both programs cut the same passages with the dictionaries of the same version of ICU, and write
where their words are in checks/results. Each difference must have one of these reasons:

script      The ICUTokenizer cuts a text where the script changes, before it looks for words: 3G
            is two words when a Thai or a Chinese word stands before it. The rules of Unicode keep
            letters and digits together.
dictionary  The ICUTokenizer always has the dictionaries of all languages. An analyzer has those of
            its own language, so a Chinese name in a Thai text is cut into characters.
number      A number that is one character, such as the one half or a digit in a circle, is a word
            for us, and not for the ICUTokenizer.
symbol      A heart or a zodiac sign, which can be an emoji, is a word for the ICUTokenizer. So is
            the picture of a Chinese radical. They are symbols in Unicode, and no words for us.

A difference with no reason is printed, and the program ends with an error.
"""

import collections
import pathlib
import sys
import unicodedata

CHECKS = pathlib.Path(__file__).parent
CHINESE_JAPANESE = {"CJK", "HIRAGANA", "KATAKANA", "KATAKANA-HIRAGANA", "IDEOGRAPHIC"}
DICTIONARIES = {
    "th": {"THAI"},
    "zh": CHINESE_JAPANESE,
    "ja": CHINESE_JAPANESE,
}
WITHOUT_SPACES = CHINESE_JAPANESE | {"THAI", "LAO", "KHMER", "MYANMAR"}


def script(character):
    """The script of a letter, or None for a character that all scripts share."""
    first = unicodedata.name(character, "?").removeprefix("FULLWIDTH ").removeprefix("HALFWIDTH ")
    first = first.split()[0]
    if unicodedata.category(character)[0] not in "LM" or first in ("MICRO", "MODIFIER"):
        return None
    return first


def scripts(text):
    return {script(each) for each in text}


def is_script(text, theirs, ours):
    """Our one word has all of theirs, which are cut where the script changes."""
    if len(ours) != 1 or len(theirs) < 2:
        return False
    if theirs[0][0] != ours[0][0] or theirs[-1][1] != ours[0][1]:
        return False
    parts = [scripts(text[start - 1 : stop]) for start, stop in theirs]
    return all(one != other for one, other in zip(parts, parts[1:]))


def is_dictionary(language, text, start, stop):
    others = scripts(text[start - 1 : stop]) - {None}
    return bool(others) and others <= WITHOUT_SPACES - DICTIONARIES[language]


def is_alone(text, words, others, categories):
    """Nobody but one program has a word there, of characters of these categories."""
    return (
        not others
        and len(words) == 1
        and all(unicodedata.category(each) in categories for each in text[words[0][0] - 1 : words[0][1]])
    )


def reason(language, text, start, stop, theirs, ours):
    if is_script(text, theirs, ours):
        return "script"
    if is_dictionary(language, text, start, stop):
        return "dictionary"
    if is_alone(text, ours, theirs, {"No"}):
        return "number"
    if is_alone(text, theirs, ours, {"So"}):
        return "symbol"
    return None


def differences(theirs, ours):
    """The words that only one of the two has, together when they share characters."""
    only = [(*each, 0) for each in theirs - ours] + [(*each, 1) for each in ours - theirs]
    groups = []
    for start, stop, side in sorted(only):
        if not groups or start > groups[-1][1]:
            groups.append([start, stop, [], []])
        groups[-1][1] = max(groups[-1][1], stop)
        groups[-1][2 + side].append((start, stop))
    return groups


def words(language, name):
    with open(CHECKS / "results" / f"{language}-{name}-words.txt", encoding="utf-8", newline="\n") as file:
        for line in file:
            number, places = line.rstrip("\n").split("\t")
            yield number, {tuple(map(int, each.split("-"))) for each in places.split()}


def compare(language):
    """Print the differences of one language, and answer how many have no reason."""
    path = CHECKS / "downloads" / "miracl" / f"{language}-words.tsv"
    counts = collections.Counter()
    total = shared = passages = 0
    unknown = []
    with open(path, encoding="utf-8", newline="\n") as file:
        for line, (number, theirs), (other, ours) in zip(
            file, words(language, "lucene"), words(language, "pharo"), strict=True
        ):
            docid, text = line.rstrip("\n").split("\t", 1)
            if not docid == number == other:
                sys.exit(f"The passages are not the same: {docid}, {number}, {other}")
            passages += 1
            total += len(theirs)
            shared += len(theirs & ours)
            for start, stop, one, two in differences(theirs, ours):
                why = reason(language, text, start, stop, one, two)
                counts[why] += 1
                if why is None:
                    unknown.append(
                        f"  {docid}: {[text[a - 1 : b] for a, b in one]} for Lucene, "
                        f"{[text[a - 1 : b] for a, b in two]} for us"
                    )
    print(f"{language}: {passages} passages, {total} words of Lucene, {shared} are the same")
    for why, count in counts.most_common():
        print(f"  {why or 'NO REASON'}: {count}")
    print("\n".join(unknown[:50]), end="\n" if unknown else "")
    return len(unknown)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if sum([compare(each) for each in sys.argv[1:]]):
        sys.exit("Some differences have no reason")
