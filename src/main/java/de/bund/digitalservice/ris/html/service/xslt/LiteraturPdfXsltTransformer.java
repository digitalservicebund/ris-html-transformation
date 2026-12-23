package de.bund.digitalservice.ris.html.service.xslt;

import de.bund.digitalservice.ris.html.exception.FileTransformationException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import org.apache.commons.io.IOUtils;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.jspecify.annotations.NonNull;

/** Class for transforming LegalDocML literature documents to the HTML-for-PDF using XSLT. */
public class LiteraturPdfXsltTransformer extends XsltTransformer {
  private static final Logger logger = LogManager.getLogger(LiteraturPdfXsltTransformer.class);

  public LiteraturPdfXsltTransformer() {
    super("de/bund/digitalservice/ris/html/xslt/", "literature-pdf.xslt");
  }

  /** Transforms literature XML bytes to HTML for PDF. */
  public String transform(byte @NonNull [] source) {
    return transformLegalDocMlFromBytes(source, Map.of("css", getCss()));
  }

  /**
   * Reads the CSS built by the {@code pdf-html-styling} module (see {@code build.gradle.kts}),
   * which is packaged as the classpath resource {@code style.css}.
   *
   * @return the content of {@code style.css}
   */
  private static String getCss() {
    try (InputStream inputStream =
        XsltTransformer.class.getClassLoader().getResourceAsStream("style.css")) {
      if (inputStream == null) {
        throw new FileTransformationException("CSS file not found: style.css");
      }
      return IOUtils.toString(inputStream, StandardCharsets.UTF_8);
    } catch (IOException e) {
      logger.error("Could not read CSS file.", e);
      throw new FileTransformationException(e.getMessage(), e);
    }
  }
}
