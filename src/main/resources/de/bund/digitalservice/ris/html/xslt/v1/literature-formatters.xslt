<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="xs akn ris">

    <xsl:variable name="literature-titles" as="node()*" select="(
        $work/akn:FRBRalias[@name='haupttitel']/@value,
        $work/akn:FRBRalias[@name='dokumentarischerTitel']/@value,
        $work/akn:FRBRalias[@name='haupttitelzusatz']/@value,
        $risMeta/ris:titelkurzformen/ris:titelkurzform,
        $risMeta/ris:gesamttitelangaben/ris:gesamttitel,
        $risMeta/ris:sonstigerSachtitelListe/ris:sonstigerSachtitel)[normalize-space()]"/>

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

    <xsl:template name="main-title">
        <xsl:if test="$literature-titles[1]">
            <h1 id="title">
                <xsl:call-template name="render-title">
                    <xsl:with-param name="node" select="$literature-titles[1]"/>
                </xsl:call-template>
            </h1>
        </xsl:if>
    </xsl:template>

    <xsl:template name="additional-titles">
        <xsl:if test="$literature-titles[position() gt 1]">
            <section id="zusaetzliche-titel">
                <h2>Zusätzliche Titel</h2>
                <xsl:for-each select="$literature-titles[position() gt 1]">
                    <p>
                        <xsl:call-template name="render-title">
                            <xsl:with-param name="node" select="."/>
                        </xsl:call-template>
                    </p>
                </xsl:for-each>
            </section>
        </xsl:if>
    </xsl:template>

    <xsl:template name="render-title">
        <xsl:param name="node" as="node()?"/>
        <xsl:choose>
            <xsl:when test="$node[self::ris:gesamttitel]">
                <xsl:value-of select="string-join(($node/ris:titel, $node/ris:bandbezeichnung)[normalize-space()], ' ')"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="normalize-space(string($node))"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

	  <!-- ================================================================
	     Rich text (e.g. the Kurzreferat in the akn:mainBody), rendered in mode "html".
	     ris-literature only produces akn:p, akn:a, akn:br, akn:span, akn:sub, akn:sup and
	     akn:inline (em, strong, hlf, noindex) here.
	     ================================================================ -->
    <xsl:template match="akn:p|akn:div|akn:span|akn:sub|akn:sup" mode="html">
        <xsl:element name="{local-name()}">
            <xsl:apply-templates mode="html"/>
        </xsl:element>
    </xsl:template>

    <xsl:template match="akn:br" mode="html">
        <br/>
    </xsl:template>

    <xsl:template match="akn:a[@href]" mode="html">
        <a href="{@href}"><xsl:apply-templates mode="html"/></a>
    </xsl:template>

    <xsl:template match="akn:inline[@name='em']" mode="html">
        <em><xsl:apply-templates mode="html"/></em>
    </xsl:template>

    <xsl:template match="akn:inline[@name='strong']" mode="html">
        <strong><xsl:apply-templates mode="html"/></strong>
    </xsl:template>

    <!-- Any other element (e.g. akn:inline hlf or noindex) is unwrapped, keeping its content -->
    <xsl:template match="*" mode="html">
        <xsl:apply-templates mode="html"/>
    </xsl:template>

    <xsl:template match="text()" mode="html">
        <xsl:value-of select="."/>
    </xsl:template>

</xsl:stylesheet>
