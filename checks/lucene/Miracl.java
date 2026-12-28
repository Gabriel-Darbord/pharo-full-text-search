import java.io.IOException;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.function.Supplier;
import java.util.stream.Stream;
import org.apache.lucene.analysis.Analyzer;
import org.apache.lucene.analysis.LowerCaseFilter;
import org.apache.lucene.analysis.TokenStream;
import org.apache.lucene.analysis.Tokenizer;
import org.apache.lucene.analysis.cjk.CJKAnalyzer;
import org.apache.lucene.analysis.cn.smart.SmartChineseAnalyzer;
import org.apache.lucene.analysis.icu.segmentation.ICUTokenizer;
import org.apache.lucene.analysis.ja.JapaneseAnalyzer;
import org.apache.lucene.analysis.standard.StandardAnalyzer;
import org.apache.lucene.analysis.th.ThaiAnalyzer;
import org.apache.lucene.analysis.tokenattributes.CharTermAttribute;
import org.apache.lucene.document.Document;
import org.apache.lucene.document.Field;
import org.apache.lucene.document.StoredField;
import org.apache.lucene.document.TextField;
import org.apache.lucene.index.DirectoryReader;
import org.apache.lucene.index.IndexWriter;
import org.apache.lucene.index.IndexWriterConfig;
import org.apache.lucene.index.Term;
import org.apache.lucene.search.BooleanClause;
import org.apache.lucene.search.BooleanQuery;
import org.apache.lucene.search.BoostQuery;
import org.apache.lucene.search.IndexSearcher;
import org.apache.lucene.search.ScoreDoc;
import org.apache.lucene.search.TermQuery;
import org.apache.lucene.search.similarities.BM25Similarity;
import org.apache.lucene.store.Directory;
import org.apache.lucene.store.FSDirectory;

/**
 * Answers the questions of MIRACL with Lucene, and writes the best 100 passages of each question.
 *
 * <pre>java -cp "checks/results/classes:checks/downloads/lucene/*" Miracl checks th [analyzer ...]</pre>
 *
 * A question is the sum of its words, as in Anserini. The scores do not depend on the analyzer, so
 * each index is searched with two settings of BM25: that of Lucene, and that of Anserini.
 */
public class Miracl {
  static final int THREADS = 4;
  static final float[][] SETTINGS = {{1.2f, 0.75f}, {0.9f, 0.4f}};

  static Map<String, Supplier<Analyzer>> analyzers(String language, Path directory) {
    Map<String, Supplier<Analyzer>> all = new LinkedHashMap<>();
    all.put("standard", StandardAnalyzer::new);
    all.put("icu", () -> icuWords(directory));
    all.put("cjk", CJKAnalyzer::new);
    switch (language) {
      case "th" -> all.put("thai", ThaiAnalyzer::new);
      case "zh" -> all.put("smartcn", SmartChineseAnalyzer::new);
      case "ja" -> all.put("kuromoji", JapaneseAnalyzer::new);
      default -> throw new IllegalArgumentException(language);
    }
    return all;
  }

  static Analyzer icuWords(Path directory) {
    IcuWords config = IcuWords.from(directory);
    return new Analyzer() {
      @Override
      protected TokenStreamComponents createComponents(String field) {
        Tokenizer source = new ICUTokenizer(config);
        return new TokenStreamComponents(source, new LowerCaseFilter(source));
      }
    };
  }

  static void index(Path passages, Analyzer analyzer, Directory directory) throws Exception {
    IndexWriterConfig config = new IndexWriterConfig(analyzer).setRAMBufferSizeMB(512);
    ExecutorService pool = Executors.newFixedThreadPool(THREADS);
    try (IndexWriter writer = new IndexWriter(directory, config);
        Stream<String> lines = Files.lines(passages, StandardCharsets.UTF_8)) {
      var iterator = lines.iterator();
      List<Future<Void>> jobs = new ArrayList<>();
      for (int thread = 0; thread < THREADS; thread++) {
        Callable<Void> job =
            () -> {
              List<String> some = new ArrayList<>();
              while (true) {
                some.clear();
                synchronized (iterator) {
                  while (some.size() < 500 && iterator.hasNext()) some.add(iterator.next());
                }
                if (some.isEmpty()) return null;
                for (String line : some) {
                  int tab = line.indexOf('\t');
                  Document document = new Document();
                  document.add(new StoredField("number", line.substring(0, tab)));
                  document.add(new TextField("text", line.substring(tab + 1), Field.Store.NO));
                  writer.addDocument(document);
                }
              }
            };
        jobs.add(pool.submit(job));
      }
      for (Future<Void> job : jobs) job.get();
    } finally {
      pool.shutdown();
    }
  }

  static BooleanQuery query(Analyzer analyzer, String question) throws IOException {
    Map<String, Integer> counts = new LinkedHashMap<>();
    try (TokenStream stream = analyzer.tokenStream("text", question)) {
      CharTermAttribute term = stream.addAttribute(CharTermAttribute.class);
      stream.reset();
      while (stream.incrementToken()) counts.merge(term.toString(), 1, Integer::sum);
      stream.end();
    }
    BooleanQuery.Builder builder = new BooleanQuery.Builder();
    counts.forEach(
        (word, count) ->
            builder.add(
                new BoostQuery(new TermQuery(new Term("text", word)), count),
                BooleanClause.Occur.SHOULD));
    return builder.build();
  }

  static void search(Directory directory, Analyzer analyzer, Path questions, Path results, String name)
      throws IOException {
    try (DirectoryReader reader = DirectoryReader.open(directory)) {
      for (float[] setting : SETTINGS) {
        IndexSearcher searcher = new IndexSearcher(reader);
        searcher.setSimilarity(new BM25Similarity(setting[0], setting[1]));
        Path file =
            results.resolve(String.format(Locale.ROOT, "%s-%s-%s.run", name, setting[0], setting[1]));
        try (PrintWriter writer = new PrintWriter(file.toFile(), StandardCharsets.UTF_8)) {
          for (String line : Files.readAllLines(questions, StandardCharsets.UTF_8)) {
            String[] parts = line.split("\t", 2);
            var hits = searcher.search(query(analyzer, parts[1]), 100);
            for (ScoreDoc hit : hits.scoreDocs) {
              String number = reader.storedFields().document(hit.doc).get("number");
              writer.print(parts[0] + "\t" + number + "\t" + hit.score + "\n");
            }
          }
        }
      }
    }
  }

  public static void main(String[] arguments) throws Exception {
    Path checks = Path.of(arguments[0]);
    String language = arguments[1];
    Path miracl = checks.resolve("downloads/miracl");
    Path results = Files.createDirectories(checks.resolve("results"));
    List<String> wanted = List.of(arguments).subList(2, arguments.length);
    for (var each : analyzers(language, checks.resolve("downloads/lucene")).entrySet()) {
      if (!wanted.isEmpty() && !wanted.contains(each.getKey())) continue;
      Path place = Files.createTempDirectory("lucene");
      long start = System.nanoTime();
      try (Analyzer analyzer = each.getValue().get();
          Directory directory = FSDirectory.open(place)) {
        index(miracl.resolve(language + "-passages.tsv"), analyzer, directory);
        Path questions = miracl.resolve("topics.miracl-v1.0-" + language + "-dev.tsv");
        search(directory, analyzer, questions, results, language + "-lucene-" + each.getKey());
      }
      try (Stream<Path> files = Files.list(place)) {
        for (Path file : files.toList()) Files.delete(file);
      }
      Files.delete(place);
      System.out.printf(
          Locale.ROOT, "%s %s: %d s%n", language, each.getKey(), (System.nanoTime() - start) / 1_000_000_000);
    }
  }
}
