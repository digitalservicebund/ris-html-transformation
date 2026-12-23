<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                xmlns:local="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="xs akn ris local">

    <xsl:import href="literature-pdf-common.xslt"/>

    <xsl:template match="akn:doc">
        <xsl:call-template name="render-uli-pdf"/>
    </xsl:template>

    <xsl:template match="akn:doc" mode="render-uli-pdf">
        <xsl:call-template name="render-uli-pdf"/>
    </xsl:template>

    <xsl:template name="render-uli-pdf">
        <html lang="de">
            <head>
                <meta charset="utf-8"/>
                <title>
                    <xsl:call-template name="render-title">
                        <xsl:with-param name="node" select="$literature-titles[1]"/>
                    </xsl:call-template>
                </title>
                <xsl:call-template name="pdf-head-metadata"/>
                <xsl:call-template name="pdf-css">
                    <xsl:with-param name="css" select="$css"/>
                </xsl:call-template>
            </head>
            <body class="literature">
                <dl class="metadata-pdf">
                    <xsl:call-template name="stand-pdf"/>
                    <xsl:call-template name="link-portal">
                        <xsl:with-param name="base-url" select="'https://ris-portal-staging.dev.tech.digitalservice.dev/literaturnachweise/'"/>
                        <xsl:with-param name="documentnumber" select="normalize-space($work/akn:FRBRalias[@name='dokumentnummer']/@value)"/>
                    </xsl:call-template>
                </dl>

                <xsl:call-template name="main-title"/>
                <dl class="metadata">
                    <xsl:call-template name="dokumenttyp-metadata"/>
                    <xsl:call-template name="uli-fundstelle-metadata"/>
                    <xsl:call-template name="fundstellen-metadata"/>
                    <xsl:call-template name="verfasser-metadata"/>
                    <xsl:call-template name="veroeffentlichungsjahre-metadata"/>
                    <xsl:call-template name="normen-metadata"/>
                    <xsl:call-template name="mitarbeiter-metadata"/>
                    <xsl:call-template name="urheber-metadata"/>
                    <xsl:call-template name="kongressvermerke-metadata"/>
                </dl>

                <xsl:call-template name="additional-titles"/>
                <xsl:call-template name="gliederung"/>
                <xsl:call-template name="kurzreferat"/>
                <xsl:call-template name="fussnoten"/>
            </body>
        </html>
    </xsl:template>

    <xsl:template name="uli-fundstelle-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:fundstelle[(normalize-space(ris:periodikum/ris:abkuerzung) or normalize-space(ris:periodikum/ris:titel) or normalize-space(ris:zitatstelle))]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Fundstelle:'"/>
            <xsl:with-param name="label-plural" select="'Fundstellen:'"/>
            <xsl:with-param name="label-lines" select="'1'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'lines'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:fundstelle" mode="pdf-metadata-list-item">
        <xsl:value-of select="local:format-fundstelle(.)"/>
    </xsl:template>

</xsl:stylesheet>
