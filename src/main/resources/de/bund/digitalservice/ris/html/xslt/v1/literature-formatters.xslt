<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="xs ris">

    <xsl:template name="join-literature-parts">
        <xsl:param name="parts" as="xs:string*"/>
        <xsl:param name="separator" as="xs:string"/>
        <xsl:for-each select="$parts[. != '']">
            <xsl:if test="position() gt 1">
                <xsl:value-of select="$separator"/>
            </xsl:if>
            <xsl:value-of select="."/>
        </xsl:for-each>
    </xsl:template>

    <xsl:template name="format-person-name">
        <xsl:param name="name" as="xs:string?"/>
        <xsl:variable name="normalizedName" select="normalize-space($name)"/>
        <xsl:value-of select="
            if (contains($normalizedName, ','))
            then normalize-space(concat(substring-after($normalizedName, ','), ' ', substring-before($normalizedName, ',')))
            else $normalizedName"/>
    </xsl:template>

    <xsl:template name="format-verlagsangabe">
        <xsl:param name="verlagsangabe" as="element()"/>
        <xsl:param name="organisation" as="element()?"/>
        <xsl:call-template name="join-literature-parts">
            <xsl:with-param name="parts" select="(normalize-space($verlagsangabe), normalize-space($organisation/ris:ort))"/>
            <xsl:with-param name="separator" select="', '"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="format-hochschulschriftenvermerk">
        <xsl:param name="vermerk" as="element()"/>
        <xsl:param name="hochschule" as="element()?"/>
        <xsl:call-template name="join-literature-parts">
            <xsl:with-param name="parts" select="(normalize-space($vermerk), normalize-space($hochschule/ris:jahr))"/>
            <xsl:with-param name="separator" select="', '"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="format-kongressvermerk">
        <xsl:param name="vermerk" as="element()"/>
        <xsl:param name="kongress" as="element()?"/>
        <xsl:call-template name="join-literature-parts">
            <xsl:with-param name="parts" select="(normalize-space($vermerk), normalize-space($kongress/ris:jahr), normalize-space($kongress/ris:ort), normalize-space($kongress/ris:land))"/>
            <xsl:with-param name="separator" select="', '"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="format-fundstelle-selbststaendig">
        <xsl:param name="fundstelle" as="element()"/>
        <xsl:call-template name="join-literature-parts">
            <xsl:with-param name="parts" select="(normalize-space($fundstelle/ris:titel), normalize-space($fundstelle/ris:zitatstelle))"/>
            <xsl:with-param name="separator" select="' '"/>
        </xsl:call-template>
    </xsl:template>

</xsl:stylesheet>
