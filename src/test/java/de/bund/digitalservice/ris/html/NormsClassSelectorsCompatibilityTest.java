package de.bund.digitalservice.ris.html;

import static org.assertj.core.api.Assertions.assertThat;

import de.bund.digitalservice.ris.html.service.xslt.NormsXsltTransformer;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import javax.xml.transform.stream.StreamSource;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/**
 * Portal team is using query selector to extract Norm content. This test ensures that any XSLT
 * changes that would break the selectors are detected. This test server as a contract of sorts. If
 * anything is changed then both teams need to be aware of it.
 */
class NormsClassSelectorsCompatibilityTest {

  private final NormsXsltTransformer transformer = new NormsXsltTransformer();

  @ParameterizedTest(name = "{0}")
  @CsvSource(
      delimiter = '|',
      value = {
        "Heading | proprietary.xml | .dokumentenkopf .titel | docTitle",
        "Official footnotes | authorialNoteInDocTitle.xml | .dokumentenkopf .fussnoten | 1, Diese Verordnung dient der Durchf\u00fchrung der Verordnung (EU)Nr. 001/2000 des Europ\u00e4ischen Parlaments und des Rates vom 01. Januar 2000 \u2191",
        "Unofficial footnotes | notes.xml | .dokumentenkopf .nichtamtliche-fussnoten | *T (+++ Textnachweis ab: 05.3.2025 +++)",
        "Special notice | container.xml | .dokumentenkopf .akn-container | Diese Verordnung dient der Umsetzung der Richtlinie 01/01/EG",
        "Full citation | proprietary.xml | .akn-proprietary .ris-vollzitat | Verordnung \u00fcber A in der Fassung der Bekanntmachung vom 01. Januar 2000 (BGBl. I S. 123), die zuletzt durch Artikel 1337 des Gesetzes vom 07. M\u00e4rz 2025 (BGBl. 2025 I Nr. 1) ge\u00e4ndert worden ist",
        "Status notice | proprietary.xml | .akn-proprietary .ris-standangabe[data-type='hinweis'] | Hinweis zur Standangabe"
      })
  void transformNorm_portalSelectorFindsExpectedContent(
      String section, String fixture, String selector, String expectedText) throws IOException {
    Document document = transform(fixture);

    assertThat(document.select(selector))
        .as("%s selected by %s", section, selector)
        .singleElement()
        .extracting(Element::text)
        .isEqualTo(expectedText);
  }

  @Test
  void transformNorm_officialTocSelectorFindsTocAndItsNotes() throws IOException {
    Document document = transform("preambleFormulaAndTocNotes.xml");

    assertThat(document.select(".official-toc"))
        .as("Official table of contents")
        .singleElement()
        .extracting(Element::text)
        .isEqualTo("Abschnitt 1");

    assertThat(document.select(".eingangsformel .inhaltsuebersicht .nichtamtliche-fussnoten"))
        .as("Unofficial footnote attached to official table of contents")
        .singleElement()
        .extracting(Element::text)
        .isEqualTo("Inhalts\u00fcbersicht: Note attached to the official table of contents");
  }

  @Test
  void transformNorm_statusSelectorExcludesNotice() throws IOException {
    Document document = transform("proprietary.xml");

    assertThat(document.select(".akn-proprietary .ris-standangabe:not([data-type='hinweis'])"))
        .as("Status notices excluding hints")
        .extracting(Element::text)
        .containsExactly(
            "Neugefasst durch Bek. v. 01.01.2000 I 123",
            "Zuletzt ge\u00e4ndert durch Art. 1337 G v. 7.3.2025 I Nr. 1");
  }

  @Test
  void transformNorm_bodySelectorFindsDocumentText() throws IOException {
    Document document = transform("notes.xml");

    assertThat(document.select("body"))
        .singleElement()
        .satisfies(
            body -> {
              assertThat(body.hasClass("akn-akomaNtoso")).isTrue();
              assertThat(body.text())
                  .contains(
                      "Notes are output with the preface",
                      "*T (+++ Textnachweis ab: 05.3.2025 +++)",
                      "Article text",
                      "Article note");
            });
  }

  private Document transform(String fixture) throws IOException {
    Path fixturePath = TestResources.path("/samples/norms/" + fixture);
    var source = new StreamSource(new ByteArrayInputStream(Files.readAllBytes(fixturePath)));
    return Jsoup.parse(transformer.transformNorm(source, "deu", "res://", "regelungstext-1"));
  }
}
