import java.io.IOException;
import java.io.PrintWriter;
import java.io.StringReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import org.apache.lucene.analysis.icu.segmentation.ICUTokenizer;
import org.apache.lucene.analysis.tokenattributes.OffsetAttribute;

/**
 * Writes where the words of the ICUTokenizer of Lucene are, in the passages for the comparison of
 * words.
 *
 * <pre>java -cp "checks/results/classes:checks/downloads/lucene/*" Words checks th zh ja</pre>
 *
 * The file has a line for each passage: its number, a tab, then the first and the last character of
 * each word, counted from 1 in code points.
 */
public class Words {
  static void write(ICUTokenizer tokenizer, String text, PrintWriter writer) throws IOException {
    tokenizer.setReader(new StringReader(text));
    OffsetAttribute place = tokenizer.getAttribute(OffsetAttribute.class);
    tokenizer.reset();
    int units = 0;
    int characters = 0;
    while (tokenizer.incrementToken()) {
      characters += text.codePointCount(units, place.startOffset());
      int size = text.codePointCount(place.startOffset(), place.endOffset());
      writer.print(" " + (characters + 1) + "-" + (characters + size));
      characters += size;
      units = place.endOffset();
    }
    tokenizer.end();
    tokenizer.close();
  }

  public static void main(String[] arguments) throws IOException {
    Path checks = Path.of(arguments[0]);
    ICUTokenizer tokenizer =
        new ICUTokenizer(IcuWords.from(checks.resolve("downloads/lucene")));
    for (int index = 1; index < arguments.length; index++) {
      String language = arguments[index];
      Path passages = checks.resolve("downloads/miracl/" + language + "-words.tsv");
      Path file = checks.resolve("results/" + language + "-lucene-words.txt");
      try (PrintWriter writer = new PrintWriter(file.toFile(), StandardCharsets.UTF_8)) {
        for (String line : Files.readAllLines(passages, StandardCharsets.UTF_8)) {
          int tab = line.indexOf('\t');
          writer.print(line.substring(0, tab) + "\t");
          write(tokenizer, line.substring(tab + 1), writer);
          writer.print("\n");
        }
      }
    }
  }
}
