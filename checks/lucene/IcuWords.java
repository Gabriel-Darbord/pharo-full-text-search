import com.ibm.icu.text.BreakIterator;
import com.ibm.icu.text.RuleBasedBreakIterator;
import com.ibm.icu.util.ULocale;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import org.apache.lucene.analysis.icu.segmentation.ICUTokenizerConfig;

/**
 * What an ICUTokenizer does by default, with the rules of this version of ICU.
 *
 * <p>Lucene has its rules in a file that an older ICU has compiled, with the properties of the
 * characters of that version. Here the same rules are compiled again. Everything else is as in
 * DefaultICUTokenizerConfig(true, true).
 */
class IcuWords extends ICUTokenizerConfig {
  private final RuleBasedBreakIterator chineseAndJapanese;
  private final RuleBasedBreakIterator others;

  IcuWords(String rules) {
    chineseAndJapanese = (RuleBasedBreakIterator) BreakIterator.getWordInstance(ULocale.ROOT);
    others = new RuleBasedBreakIterator(rules);
  }

  /** The directory has the file Default.rbbi of Lucene. */
  static IcuWords from(Path directory) {
    try {
      return new IcuWords(Files.readString(directory.resolve("Default.rbbi")));
    } catch (IOException error) {
      throw new UncheckedIOException(error);
    }
  }

  @Override
  public boolean combineCJ() {
    return true;
  }

  @Override
  public RuleBasedBreakIterator getBreakIterator(int script) {
    return (script == com.ibm.icu.lang.UScript.JAPANESE ? chineseAndJapanese : others).clone();
  }

  @Override
  public String getType(int script, int ruleStatus) {
    return Integer.toString(ruleStatus);
  }
}
