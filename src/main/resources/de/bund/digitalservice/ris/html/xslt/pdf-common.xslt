<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                exclude-result-prefixes="xs akn">

    <xsl:template name="metadata-row">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="value" as="item()*"/>
        <xsl:param name="label-plural" as="xs:string" select="$label"/>
        <xsl:param name="item-count" as="xs:integer" select="1"/>
        <xsl:param name="label-lines" as="xs:string" select="'1'"/>
        <xsl:if test="normalize-space(string-join(for $item in $value return string($item), '')) != ''">
            <div class="label-lines-{$label-lines}">
                <dt><xsl:value-of select="if ($item-count = 1) then $label else $label-plural"/></dt>
                <dd><xsl:copy-of select="$value"/></dd>
            </div>
        </xsl:if>
    </xsl:template>

    <xsl:template name="metadata-list-row">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="label-plural" as="xs:string" select="$label"/>
        <xsl:param name="items" as="node()*"/>
        <xsl:param name="label-lines" as="xs:string" select="'1'"/>
        <xsl:variable name="formatted-items">
            <ul>
                <xsl:for-each select="$items">
                    <xsl:variable name="item">
                        <xsl:apply-templates select="." mode="pdf-metadata-list-item"/>
                    </xsl:variable>
                    <xsl:if test="normalize-space(string($item))">
                        <li><xsl:copy-of select="$item/node()"/></li>
                    </xsl:if>
                </xsl:for-each>
            </ul>
        </xsl:variable>
        <xsl:if test="$formatted-items/ul/li">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="$label"/>
                <xsl:with-param name="label-plural" select="$label-plural"/>
                <xsl:with-param name="item-count" select="count($formatted-items/ul/li)"/>
                <xsl:with-param name="label-lines" select="$label-lines"/>
                <xsl:with-param name="value" select="$formatted-items/ul"/>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="metadata-chip-list-row">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="label-plural" as="xs:string" select="$label"/>
        <xsl:param name="items" as="node()*"/>
        <xsl:param name="label-lines" as="xs:string" select="'1'"/>
        <xsl:variable name="chips">
            <xsl:for-each select="$items">
                <xsl:variable name="item">
                    <xsl:apply-templates select="." mode="pdf-metadata-list-item"/>
                </xsl:variable>
                <xsl:if test="normalize-space(string($item))">
                    <span class="metadata-chip"><xsl:copy-of select="$item/node()"/></span>
                </xsl:if>
            </xsl:for-each>
        </xsl:variable>
        <xsl:if test="$chips/span">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="$label"/>
                <xsl:with-param name="label-plural" select="$label-plural"/>
                <xsl:with-param name="item-count" select="count($chips/span)"/>
                <xsl:with-param name="label-lines" select="$label-lines"/>
                <xsl:with-param name="value" select="$chips/span"/>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template match="node()|@*" mode="pdf-metadata-list-item">
        <xsl:value-of select="normalize-space(string(.))"/>
    </xsl:template>

    <xsl:template name="stand-pdf">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Stand PDF:'"/>
            <xsl:with-param name="value" select="format-dateTime(current-dateTime(), '[D01].[M01].[Y0001], [H01]:[m01] Uhr')"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="link-portal">
        <xsl:param name="base-url" as="xs:string"/>
        <xsl:param name="documentnumber" as="xs:string"/>
        <xsl:if test="normalize-space($documentnumber)">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Link Portal:'"/>
                <xsl:with-param name="value">
                    <a href="{concat($base-url, normalize-space($documentnumber))}">
                        <xsl:value-of select="concat($base-url, normalize-space($documentnumber))"/>
                    </a>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="pdf-head-metadata">
        <xsl:variable name="author-id" as="xs:string" select="substring-after(akn:meta/akn:identification/akn:FRBRManifestation/akn:FRBRauthor/@href, '#')"/>
        <meta name="author">
            <xsl:attribute name="content">
                <xsl:value-of select="normalize-space(string(akn:meta/akn:references/akn:TLCOrganization[@eId = $author-id]/@showAs))"/>
            </xsl:attribute>
        </meta>
        <meta name="keywords">
            <xsl:attribute name="content">
                <xsl:value-of select="string-join(akn:meta/akn:classification/akn:keyword/@showAs[normalize-space()], ', ')"/>
            </xsl:attribute>
        </meta>
        <meta name="generator" content="Rechtsinformationen des Bundes"/>
        <meta name="dcterms.created">
            <xsl:attribute name="content"><xsl:value-of select="current-dateTime()"/></xsl:attribute>
        </meta>
        <meta name="dcterms.modified">
            <xsl:attribute name="content"><xsl:value-of select="current-dateTime()"/></xsl:attribute>
        </meta>
    </xsl:template>

    <xsl:template name="pdf-css">
        <xsl:param name="css" as="xs:string"/>
        <xsl:if test="$css != ''">
            <style><xsl:value-of select="$css" disable-output-escaping="yes"/></style>
        </xsl:if>
    </xsl:template>

</xsl:stylesheet>
