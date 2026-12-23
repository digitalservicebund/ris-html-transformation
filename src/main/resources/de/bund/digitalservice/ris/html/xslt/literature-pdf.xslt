<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                exclude-result-prefixes="akn">

    <xsl:import href="sli-literature-pdf.xslt"/>
    <xsl:import href="uli-literature-pdf.xslt"/>

    <xsl:template match="akn:doc">
        <xsl:choose>
            <xsl:when test="@name = '/akn/ontology/de/concept/documenttype/bund/literatur/selbststaendig'">
                <xsl:apply-templates select="." mode="render-sli-pdf"/>
            </xsl:when>
            <xsl:when test="@name = '/akn/ontology/de/concept/documenttype/bund/literatur/unselbststaendig'">
                <xsl:apply-templates select="." mode="render-uli-pdf"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:message terminate="yes">
                    Unsupported literature document type in akn:doc/@name: <xsl:value-of select="@name"/>
                </xsl:message>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>
</xsl:stylesheet>
