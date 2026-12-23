<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                xmlns:local="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="xs akn ris local">

    <xsl:output method="html" encoding="UTF-8" indent="no"/>
    <xsl:strip-space elements="*"/>

    <xsl:param name="css" as="xs:string" select="''"/>

    <xsl:include href="pdf-common.xslt"/>
    <xsl:include href="references.xslt"/>
    <xsl:include href="v1/literature-formatters.xslt"/>

    <xsl:key name="person" match="ris:personen/ris:person" use="concat('#', @eId)"/>
    <xsl:key name="kongress" match="ris:kongresse/ris:kongress" use="concat('#', @eId)"/>

    <xsl:variable name="work" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:identification/akn:FRBRWork"/>
    <xsl:variable name="risMeta" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:proprietary/ris:meta"/>

    <xsl:template name="dokumenttyp-metadata">
        <xsl:variable name="items" select="$risMeta/ris:dokumenttypen/ris:dokumenttyp[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Dokumenttyp:'"/>
            <xsl:with-param name="label-plural" select="'Dokumenttypen:'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'comma-separated'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="verfasser-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Autor:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:verfasserListe/ris:verfasser[normalize-space()]"/>
            <xsl:with-param name="item-layout" select="'comma-separated'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="mitarbeiter-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Mitarbeiter:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:mitarbeiterListe/ris:mitarbeiter[normalize-space()]"/>
            <xsl:with-param name="item-layout" select="'comma-separated'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="person-role-metadata">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="label-plural" as="xs:string" select="$label"/>
        <xsl:param name="items" as="element()*"/>
        <xsl:param name="item-layout" as="xs:string" select="'lines'"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="$label"/>
            <xsl:with-param name="label-plural" select="$label-plural"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="$item-layout"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:verfasser|ris:bearbeiter|ris:mitarbeiter|ris:begruender|ris:herausgeberPerson" mode="pdf-metadata-list-item">
        <xsl:variable name="person" select="key('person', @refersTo)[1]"/>
        <xsl:choose>
            <xsl:when test="$person/ris:name">
                <xsl:call-template name="format-person-name">
                    <xsl:with-param name="name" select="normalize-space($person/ris:name)"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="urheber-metadata">
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Urheber:'"/>
            <xsl:with-param name="label-plural" select="'Urheber:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:urheberListe/ris:urheber[normalize-space()]"/>
            <xsl:with-param name="item-layout" select="'lines'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="veroeffentlichungsjahre-metadata">
        <xsl:variable name="items" select="$risMeta/ris:veroeffentlichungsJahre/ris:veroeffentlichungsJahr[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Veröffentlichungsjahr:'"/>
            <xsl:with-param name="label-plural" select="'Veröffentlichungsjahre:'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'comma-separated'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="kongressvermerke-metadata">
        <xsl:variable name="items" select="$risMeta/ris:kongressvermerke/ris:kongressvermerk[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Kongress:'"/>
            <xsl:with-param name="label-plural" select="'Kongresse:'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'lines'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="fundstellen-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:fundstelleSelbststaendig[(normalize-space(ris:titel) or normalize-space(ris:zitatstelle))]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Fundstelle:'"/>
            <xsl:with-param name="label-plural" select="'Fundstellen:'"/>
            <xsl:with-param name="label-lines" select="'2'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'lines'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="normen-metadata">
        <xsl:variable name="items" select="$risMeta/ris:referenzenNorm/ris:referenzNorm"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Norm:'"/>
            <xsl:with-param name="label-plural" select="'Normen:'"/>
            <xsl:with-param name="items" select="$items"/>
            <xsl:with-param name="item-layout" select="'chips'"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:fundstelleSelbststaendig" mode="pdf-metadata-list-item">
        <xsl:call-template name="format-fundstelle-selbststaendig">
            <xsl:with-param name="fundstelle" select="."/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:kongressvermerk" mode="pdf-metadata-list-item">
        <xsl:variable name="kongress" select="key('kongress', @refersTo)[1]"/>
        <xsl:call-template name="format-kongressvermerk">
            <xsl:with-param name="vermerk" select="."/>
            <xsl:with-param name="kongress" select="$kongress"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:referenzNorm" mode="pdf-metadata-list-item">
        <xsl:value-of select="local:format-norm-reference(.)"/>
    </xsl:template>

    <xsl:template name="gliederung">
        <xsl:variable name="items" select="$risMeta/ris:gliederung/ris:gliederungseintrag[normalize-space()]"/>
        <xsl:if test="$items">
            <section id="gliederung">
                <h2>Gliederung</h2>
                <ul>
                    <xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(.)"/></li></xsl:for-each>
                </ul>
            </section>
        </xsl:if>
    </xsl:template>

    <xsl:template name="kurzreferat">
        <xsl:variable name="content" select="/akn:akomaNtoso/akn:doc/akn:mainBody/akn:div[normalize-space()]"/>
        <xsl:if test="$content">
            <section id="kurzreferat">
                <h2>Kurzreferat</h2>
                <xsl:apply-templates select="$content/node()" mode="html"/>
            </section>
        </xsl:if>
    </xsl:template>

    <xsl:template name="fussnoten">
        <xsl:variable name="items" select="$risMeta/ris:gesamtfussnoten/ris:gesamtfussnote[normalize-space()]"/>
        <xsl:if test="$items">
            <section id="gesamtfussnoten">
                <h2>Fußnoten</h2>
                <ul><xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(.)"/></li></xsl:for-each></ul>
            </section>
        </xsl:if>
    </xsl:template>

</xsl:stylesheet>
