package de.bund.digitalservice.ris.html;

import static org.assertj.core.api.Assertions.assertThat;

import de.bund.digitalservice.ris.html.service.xslt.LiteraturPdfXsltTransformer;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Objects;
import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.junit.jupiter.api.Test;

class LiteraturPdfXsltTransformerTest {

  private static final LiteraturPdfXsltTransformer XSLT_TRANSFORMER =
      new LiteraturPdfXsltTransformer();

  @Test
  void testTransform_uliSample_usesConfiguredMetadataLayouts() throws IOException {
    Document document = transformSample("/samples/literature/v1/uli/uli_all_data.xml");

    Element documentTypes = metadataRow(document, "Dokumenttypen:");
    assertThat(documentTypes.select("dd").text()).isEqualTo("Dokumenttyp 1, Dokumenttyp 2");
    assertThat(documentTypes.select("li")).isEmpty();

    Element authors = metadataRow(document, "Autor:");
    assertThat(authors.select("dd").text()).isEqualTo("Paul Verfasser, Lena Verfasserin");
    assertThat(authors.select("li")).isEmpty();

    Element employees = metadataRow(document, "Mitarbeiter:");
    assertThat(employees.select("dd").text()).isEqualTo("Julia Mitarbeiter, Redaktionsteam");
    assertThat(employees.select("li")).isEmpty();

    Element originators = metadataRow(document, "Urheber:");
    assertThat(originators.select("li"))
        .extracting(Element::text)
        .containsExactly("Musterbehörde", "Beispielverband e.V.");

    Element years = metadataRow(document, "Veröffentlichungsjahre:");
    assertThat(years.select("dd").text()).isEqualTo("2019, 2020");
    assertThat(years.select("li")).isEmpty();

    Element uliReferences =
        document.select("dl.metadata > div").stream()
            .filter(row -> row.select("dd").text().startsWith("ABC "))
            .findFirst()
            .orElseThrow();
    assertThat(uliReferences.select("li"))
        .extracting(Element::text)
        .containsExactly("ABC Untertitel des Periodikums 2020, 11-20", "XYZ 2021, 5");

    Element sliReferences =
        document.select("dl.metadata > div").stream()
            .filter(row -> row.select("dd").text().contains("Titel des Sammelwerks 1"))
            .findFirst()
            .orElseThrow();
    assertThat(sliReferences.hasClass("label-lines-2")).isFalse();
    assertThat(sliReferences.select("li"))
        .extracting(Element::text)
        .containsExactly(
            "Titel des Sammelwerks 1 2020, 1-10 (Schriftenreihe, Bd 1)", "Titel des Sammelwerks 2");
  }

  @Test
  void testTransform_sliSample_dispatchesToLiteraturePdfStylesheet() throws IOException {
    Document document = transformSample("/samples/literature/v1/sli/sli_all_data.xml");

    assertThat(document.select("body.literature")).isNotEmpty();
    assertThat(document.select("dl.metadata").text())
        .contains("Bearbeiter:", "Begründer:", "Herausgeber:", "Verlage:", "Hochschulen:");
    assertThat(document.select("img")).isEmpty();
  }

  @Test
  void testTransform_uliSample_rendersAdditionalTitlesAfterMetadata() throws IOException {
    Document document = transformSample("/samples/literature/v1/uli/uli_all_data.xml");

    Element metadata = element(document, "body.literature > dl.metadata");
    Element additionalTitles = element(document, "body.literature > #zusaetzliche-titel");
    assertThat(additionalTitles.elementSiblingIndex())
        .isEqualTo(metadata.elementSiblingIndex() + 1);
  }

  @Test
  void testTransform_uliSample_formatsNormsAsAbbreviationAndDesignation() throws IOException {
    Document document = transformSample("/samples/literature/v1/uli/uli_all_data.xml");

    Element norms = metadataRow(document, "Normen:");
    assertThat(norms.select(".metadata-chip"))
        .extracting(Element::text)
        .containsExactly("AStG, § 1 Abs 1", "EStG, § 15 Abs 1");
  }

  @Test
  void testTransform_sliSample_omitsLongTitleAndReferencesWithoutAbbreviation() throws IOException {
    String samplePath = "/samples/literature/v1/sli/sli_partial_data.xml";
    String xml = readSample(samplePath);
    String xmlWithMissingAbbreviation =
        xml.replace(
            "</ris:referenzenNorm>",
            "<ris:referenzNorm domainTerm=\"Norm\"><ris:titel domainTerm=\"Titel\">Norm ohne Abkuerzung</ris:titel></ris:referenzNorm></ris:referenzenNorm>");
    assertThat(xmlWithMissingAbbreviation).isNotEqualTo(xml);

    Document document =
        Jsoup.parse(
            XSLT_TRANSFORMER.transform(
                xmlWithMissingAbbreviation.getBytes(StandardCharsets.UTF_8)));

    Element norms = metadataRow(document, "Normen:");
    assertThat(norms.select(".metadata-chip"))
        .extracting(Element::text)
        .containsExactly("BGB", "MusterG", "BeispielV");
  }

  private Document transformSample(String samplePath) throws IOException {
    return Jsoup.parse(
        XSLT_TRANSFORMER.transform(readSample(samplePath).getBytes(StandardCharsets.UTF_8)));
  }

  private String readSample(String samplePath) throws IOException {
    try (InputStream inputStream = getClass().getResourceAsStream(samplePath)) {
      assertThat(inputStream).withFailMessage("Could not find sample: " + samplePath).isNotNull();
      return new String(inputStream.readAllBytes(), StandardCharsets.UTF_8);
    }
  }

  private Element element(Document document, String selector) {
    return Objects.requireNonNull(
        document.selectFirst(selector), "Missing HTML element: " + selector);
  }

  private Element metadataRow(Document document, String label) {
    return document.select("dl.metadata > div").stream()
        .filter(row -> row.select("dt").text().equals(label))
        .findFirst()
        .orElseThrow();
  }
}
