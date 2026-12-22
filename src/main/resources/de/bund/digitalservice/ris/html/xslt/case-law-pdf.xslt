<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:math="http://www.w3.org/1998/Math/MathML"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                xmlns:local="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="ris xs math akn local xsi"
                xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                xsi:schemaLocation="http://docs.oasis-open.org/legaldocml/ns/akn/3.0 https://docs.oasis-open.org/legaldocml/akn-core/v2.0/cs01/part2-specs/schemas/akomantoso30.xsd">
    <xsl:import href="case-law.xslt"/>
    <xsl:include href="utils.xslt" />
    <xsl:include href="pdf-common.xslt"/>

    <xsl:output method="html" encoding="UTF-8" indent="no" />

    <xsl:param name="css" as="xs:string" select="''"/>

    <xsl:template match="akn:judgment">
        <html lang="de">
            <head>
                <meta charset="utf-8" />
                <title>
                    <xsl:value-of select="normalize-space(akn:header/akn:p/akn:shortTitle)"/>
                </title>
                <xsl:call-template name="pdf-head-metadata"/>
                <meta name="description">
                    <xsl:attribute name="content">
                        <xsl:value-of select="normalize-space(string(akn:meta/akn:analysis/akn:otherAnalysis/ris:dokumentarischeKurztexte/ris:titelzeile))" />
                    </xsl:attribute>
                </meta>
                <meta name="ecli">
                    <xsl:attribute name="content">
                        <xsl:value-of select="normalize-space(string(akn:meta/akn:identification/akn:FRBRWork/akn:FRBRalias[@name = 'ecli']/@value))" />
                    </xsl:attribute>
                </meta>
                <xsl:call-template name="pdf-css">
                    <xsl:with-param name="css" select="$css"/>
                </xsl:call-template>
            </head>
            <body class="case-law">
                <dl class="metadata-pdf">
                    <xsl:call-template name="stand-pdf" />
                    <xsl:call-template name="link-portal">
                        <xsl:with-param name="base-url" select="'https://testphase.rechtsinformationen.bund.de/gerichtsentscheidungen/'"/>
                        <xsl:with-param name="documentnumber" select="string(akn:meta/akn:identification/akn:FRBRWork/akn:FRBRuri/@value)"/>
                    </xsl:call-template>
                </dl>

                <xsl:call-template name="titelzeile" />
                <xsl:call-template name="judgment-title"/>

                <dl class="metadata">
                    <xsl:call-template name="gericht-metadata" />
                    <xsl:call-template name="dokumenttyp-metadata" />
                    <xsl:call-template name="entscheidungsdatum-metadata" />
                    <xsl:call-template name="aktenzeichen-metadata" />
                    <xsl:call-template name="spruchkoerper-metadata" />
                    <xsl:call-template name="ecli-metadata" />
                    <xsl:call-template name="streitjahre-metadata" />
                    <xsl:call-template name="vorgehende-entscheidungen-metadata" />
                    <xsl:call-template name="nachgehende-entscheidungen-metadata" />
                    <xsl:call-template name="nachgehende-entscheidungen-anhaengig-metadata" />
                    <xsl:call-template name="normen-metadata" />
                    <xsl:call-template name="vorabdokument-metadata" />
                </dl>

                <div class="langtexte">
                    <xsl:call-template name="judgment-content">
                        <xsl:with-param name="include-footnotes" select="false()" />
                    </xsl:call-template>
                </div>
            </body>
        </html>
    </xsl:template>

    <xsl:template name="titelzeile">
        <div class="titelzeile">
            <xsl:apply-templates select="akn:meta/akn:analysis/akn:otherAnalysis/ris:dokumentarischeKurztexte/ris:titelzeile" />
        </div>
    </xsl:template>

    <xsl:template match="ris:titelzeile">
        <xsl:apply-templates/>
    </xsl:template>

    <xsl:template match="akn:shortTitle">
        <h1 id="title">
            <xsl:value-of select="normalize-space(.)"/>
        </h1>
    </xsl:template>

    <xsl:template name="dokumenttyp-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Dokumenttyp:'" />
            <xsl:with-param name="value"><xsl:call-template name="dokumenttyp-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="ecli-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'ECLI:'" />
            <xsl:with-param name="value"><xsl:call-template name="ecli-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="entscheidungsdatum-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Entscheidungsdatum:'" />
            <xsl:with-param name="value"><xsl:call-template name="entscheidungsdatum-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="aktenzeichen-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Aktenzeichen:'" />
            <xsl:with-param name="value"><xsl:call-template name="aktenzeichen-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="gericht-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Gericht:'" />
            <xsl:with-param name="value"><xsl:call-template name="gericht-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="spruchkoerper-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Spruchkörper:'" />
            <xsl:with-param name="value"><xsl:call-template name="spruchkoerper-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="streitjahre-metadata">
        <xsl:variable name="items" select="akn:meta/akn:proprietary/ris:meta/ris:streitjahre/ris:streitjahr" />
        <xsl:variable name="label">
            <xsl:choose>
                <xsl:when test="count($items) = 1">Streitjahr</xsl:when>
                <xsl:otherwise>Streitjahre</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="concat('', $label, ':')" />
            <xsl:with-param name="value">
                <xsl:call-template name="streitjahre-value">
                    <xsl:with-param name="items" select="$items" />
                </xsl:call-template>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="vorabdokument-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Vorabdokument:'" />
            <xsl:with-param name="value"><xsl:call-template name="vorabdokument-value" /></xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="vorgehende-entscheidungen-metadata">
        <xsl:variable name="items" select="akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:vorgehendeEntscheidung" />
        <xsl:variable name="label">
            <xsl:choose>
                <xsl:when test="count($items) = 1">Vorgehende Entscheidung</xsl:when>
                <xsl:otherwise>Vorgehende Entscheidungen</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="concat('', $label, ':')" />
            <xsl:with-param name="label-lines">2</xsl:with-param>
            <xsl:with-param name="value">
                <xsl:call-template name="vorgehende-entscheidungen-value">
                    <xsl:with-param name="items" select="$items" />
                </xsl:call-template>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="nachgehende-entscheidungen-metadata">
        <xsl:variable name="items" select="akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:nachgehendeEntscheidung[@art='nachgehend']" />
        <xsl:variable name="label">
            <xsl:choose>
                <xsl:when test="count($items) = 1">Nachgehende Entscheidung</xsl:when>
                <xsl:otherwise>Nachgehende Entscheidungen</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="concat('', $label, ':')" />
            <xsl:with-param name="label-lines">2</xsl:with-param>
            <xsl:with-param name="value">
                <xsl:call-template name="nachgehende-entscheidungen-value">
                    <xsl:with-param name="items" select="$items" />
                </xsl:call-template>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="nachgehende-entscheidungen-anhaengig-metadata">
        <xsl:variable name="items" select="akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:nachgehendeEntscheidung[@art='anhängig']" />
        <xsl:variable name="label">
            <xsl:choose>
                <xsl:when test="count($items) = 1">Nachgehende Entscheidung (anhängig)</xsl:when>
                <xsl:otherwise>Nachgehende Entscheidungen (anhängig)</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="concat('', $label, ':')" />
            <xsl:with-param name="label-lines">2</xsl:with-param>
            <xsl:with-param name="value">
                <xsl:call-template name="nachgehende-entscheidungen-anhaengig-value">
                    <xsl:with-param name="items" select="$items" />
                </xsl:call-template>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="normen-metadata">
        <xsl:variable name="items" select="akn:meta/akn:proprietary/ris:meta/ris:referenzenNorm/ris:referenzNorm" />
        <xsl:variable name="label">
            <xsl:choose>
                <xsl:when test="count($items) = 1">Norm</xsl:when>
                <xsl:otherwise>Normen</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="concat('', $label, ':')"/>
            <xsl:with-param name="value">
                <xsl:call-template name="normen-value">
                    <xsl:with-param name="items" select="$items" />
                </xsl:call-template>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="aktenzeichen-value">
        <xsl:variable name="items" select="akn:meta/akn:identification/akn:FRBRWork/akn:FRBRalias[@name='aktenzeichen' and normalize-space(@value) != '']" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:value-of select="normalize-space(@value)" />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="dokumenttyp-value">
        <xsl:variable name="value" select="akn:meta/akn:proprietary/ris:meta/ris:dokumenttyp" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="$value" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="ecli-value">
        <xsl:variable name="value" select="akn:meta/akn:identification/akn:FRBRWork/akn:FRBRalias[@name='ecli']/@value" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="$value" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="entscheidungsdatum-value">
        <xsl:variable name="value" select="akn:meta/akn:identification/akn:FRBRWork/akn:FRBRdate[@eId='entscheidungsdatum']/@date" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="local:format-date-long($value)" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="gericht-value">
        <xsl:variable name="value" select="akn:meta/akn:proprietary/ris:meta/ris:gericht/@showAs" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="$value" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="spruchkoerper-value">
        <xsl:variable name="value" select="akn:meta/akn:proprietary/ris:meta/ris:gericht/ris:spruchkoerper" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="$value" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="streitjahre-value">
        <xsl:param name="items" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:value-of select="." />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="vorabdokument-value">
        <xsl:variable name="value" select="akn:meta/akn:proprietary/ris:meta/ris:vorabdokument" />
        <xsl:choose>
            <xsl:when test="$value != ''">
                <xsl:value-of select="$value" />
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="vorgehende-entscheidungen-value">
        <xsl:param name="items" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:sequence select="local:format-rechtsprechung-reference(.)" />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="nachgehende-entscheidungen-value">
        <xsl:param name="items" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:sequence select="local:format-rechtsprechung-reference(.)" />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="nachgehende-entscheidungen-anhaengig-value">
        <xsl:param name="items" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:sequence select="local:format-rechtsprechung-reference(.)" />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template name="normen-value">
        <xsl:param name="items" />
        <xsl:choose>
            <xsl:when test="$items">
                <ul>
                    <xsl:for-each select="$items">
                        <li>
                            <xsl:sequence select="local:format-norm-reference(.)" />
                        </li>
                    </xsl:for-each>
                </ul>
            </xsl:when>
            <xsl:otherwise />
        </xsl:choose>
    </xsl:template>

    <xsl:template match="akn:authorialNote">
        <a href="{concat('#fussnoten_', @eId)}">
            <sup id="{concat('text_', @eId)}">
                <xsl:value-of select="@marker"/>
            </sup>
        </a>
        <span id="{concat('fussnoten_', @eId)}" class="footnote" data-marker="{@marker}">
            <xsl:apply-templates select="akn:p/node()"/>
        </span>
    </xsl:template>

    <xsl:template name="format-date">
        <xsl:param name="date" as="xs:string" />
        <xsl:choose>
            <xsl:when test="$date castable as xs:date">
                <xsl:value-of select="format-date(xs:date($date), '[D01].[M01].[Y0001]')" />
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$date" />
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>


    <!-- Fix whitespace that is only represented by new-lines -->
    <xsl:template match="text()[ancestor::akn:p]">
        <xsl:value-of select="replace(., '\s+', ' ')" />
    </xsl:template>
</xsl:stylesheet>
