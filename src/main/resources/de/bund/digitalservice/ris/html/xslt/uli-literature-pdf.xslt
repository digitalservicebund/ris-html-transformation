<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="xs akn ris">

    <xsl:import href="sli-literature-pdf.xslt"/>

    <xsl:variable name="titles" as="node()*" select="(
        $work/akn:FRBRalias[@name='haupttitel']/@value,
        $work/akn:FRBRalias[@name='dokumentarischerTitel']/@value,
        $work/akn:FRBRalias[@name='haupttitelzusatz']/@value)[normalize-space()]"/>

    <xsl:template match="akn:doc">
        <html lang="de">
            <head>
                <meta charset="utf-8"/>
                <title>
                    <xsl:call-template name="render-title">
                        <xsl:with-param name="node" select="$titles[1]"/>
                    </xsl:call-template>
                </title>
                <xsl:variable name="author-id" as="xs:string" select="substring-after(akn:meta/akn:identification/akn:FRBRManifestation/akn:FRBRauthor/@href, '#')"/>
                <meta name="author" content="{normalize-space(string(akn:meta/akn:references/akn:TLCOrganization[@eId = $author-id]/@showAs))}"/>
                <meta name="keywords" content="{string-join(akn:meta/akn:classification/akn:keyword/@showAs[normalize-space()], ', ')}"/>
                <meta name="generator" content="Rechtsinformationen des Bundes"/>
                <meta name="dcterms.created" content="{format-dateTime(current-dateTime(), '[Y0001]-[M01]-[D01]T[H01]:[m01]:[s01]')}"/>
                <meta name="dcterms.modified" content="{format-dateTime(current-dateTime(), '[Y0001]-[M01]-[D01]T[H01]:[m01]:[s01]')}"/>
                <xsl:if test="$css != ''">
                    <style><xsl:value-of select="$css" disable-output-escaping="yes"/></style>
                </xsl:if>
            </head>
            <body class="literature">
                <dl class="metadata-pdf">
                    <xsl:call-template name="stand-pdf"/>
                    <xsl:call-template name="link-portal"/>
                </dl>

                <xsl:call-template name="titles"/>
                <dl class="metadata">
                    <xsl:call-template name="dokumenttyp-metadata"/>
                    <xsl:call-template name="verfasser-metadata"/>
                    <xsl:call-template name="mitarbeiter-metadata"/>
                    <xsl:call-template name="urheber-metadata"/>
                    <xsl:call-template name="veroeffentlichungsjahre-metadata"/>
                    <xsl:call-template name="uli-fundstelle-metadata"/>
                    <xsl:call-template name="fundstellen-metadata"/>
                    <xsl:call-template name="normen-metadata"/>
                </dl>

                <xsl:call-template name="gliederung"/>
                <xsl:call-template name="kurzreferat"/>
                <xsl:call-template name="fussnoten"/>
            </body>
        </html>
    </xsl:template>

    <xsl:template name="uli-fundstelle-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:fundstelle[(normalize-space(ris:periodikum/ris:abkuerzung) or normalize-space(ris:periodikum/ris:titel) or normalize-space(ris:zitatstelle))]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Fundstelle in unselbstständiger Literatur:'"/>
                <xsl:with-param name="label-lines" select="'2'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <xsl:variable name="periodikum" select="(ris:periodikum/ris:abkuerzung[normalize-space()], ris:periodikum/ris:titel[normalize-space()])[1]"/>
                            <li>
                                <xsl:value-of select="string-join((normalize-space($periodikum), normalize-space(ris:periodikum/ris:untertitel), normalize-space(ris:zitatstelle))[. != ''], ' ')"/>
                            </li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

</xsl:stylesheet>
