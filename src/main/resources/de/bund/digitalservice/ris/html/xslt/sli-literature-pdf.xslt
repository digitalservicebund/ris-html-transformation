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

    <xsl:key name="person" match="ris:personen/ris:person" use="concat('#', @eId)"/>
    <xsl:key name="organisation" match="ris:organisationen/ris:organisation" use="concat('#', @eId)"/>
    <xsl:key name="kongress" match="ris:kongresse/ris:kongress" use="concat('#', @eId)"/>

    <xsl:variable name="work" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:identification/akn:FRBRWork"/>
    <xsl:variable name="risMeta" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:proprietary/ris:meta"/>
    <xsl:variable name="titles" as="node()*" select="(
        $work/akn:FRBRalias[@name='haupttitel']/@value,
        $work/akn:FRBRalias[@name='dokumentarischerTitel']/@value,
        $work/akn:FRBRalias[@name='haupttitelzusatz']/@value,
        $risMeta/ris:titelkurzformen/ris:titelkurzform,
        $risMeta/ris:gesamttitelangaben/ris:gesamttitel,
        $risMeta/ris:sonstigerSachtitelListe/ris:sonstigerSachtitel)[normalize-space()]"/>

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
                    <xsl:call-template name="ausgabe-metadata"/>
                    <xsl:call-template name="dokumenttyp-metadata"/>
                    <xsl:call-template name="verfasser-metadata"/>
                    <xsl:call-template name="bearbeiter-metadata"/>
                    <xsl:call-template name="mitarbeiter-metadata"/>
                    <xsl:call-template name="begruender-metadata"/>
                    <xsl:call-template name="herausgeber-personen-metadata"/>
                    <xsl:call-template name="herausgeber-institutionen-metadata"/>
                    <xsl:call-template name="urheber-metadata"/>
                    <xsl:call-template name="verlagsangaben-metadata"/>
                    <xsl:call-template name="veroeffentlichungsjahre-metadata"/>
                    <xsl:call-template name="hochschulschriftenvermerke-metadata"/>
                    <xsl:call-template name="bestellnummern-metadata"/>
                    <xsl:call-template name="teilbaende-metadata"/>
                    <xsl:call-template name="kongressvermerke-metadata"/>
                    <xsl:call-template name="fundstellen-metadata"/>
                    <xsl:call-template name="normen-metadata"/>
                </dl>

                <xsl:call-template name="gliederung"/>
                <xsl:call-template name="kurzreferat"/>
                <xsl:call-template name="fussnoten"/>
            </body>
        </html>
    </xsl:template>

    <xsl:template name="metadata-row">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="value" as="item()*"/>
        <xsl:param name="label-lines" as="xs:string" select="'1'"/>
        <xsl:if test="normalize-space(string-join(for $item in $value return string($item), '')) != ''">
            <div class="label-lines-{$label-lines}">
                <dt><xsl:value-of select="$label"/></dt>
                <dd><xsl:copy-of select="$value"/></dd>
            </div>
        </xsl:if>
    </xsl:template>

    <xsl:template name="stand-pdf">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Stand PDF:'"/>
            <xsl:with-param name="value" select="format-dateTime(current-dateTime(), '[D01].[M01].[Y0001], [H01]:[m01] Uhr')"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="link-portal">
        <xsl:variable name="documentnumber" select="$work/akn:FRBRalias[@name='dokumentnummer']/@value"/>
        <xsl:if test="normalize-space($documentnumber)">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Link Portal:'"/>
                <xsl:with-param name="value">
                    <a href="{concat('https://testphase.rechtsinformationen.bund.de/literaturnachweise/', normalize-space($documentnumber))}">
                        <xsl:value-of select="concat('https://testphase.rechtsinformationen.bund.de/literaturnachweise/', normalize-space($documentnumber))"/>
                    </a>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="titles">
        <xsl:if test="$titles[1]">
            <h1 id="title">
                <xsl:call-template name="render-title">
                    <xsl:with-param name="node" select="$titles[1]"/>
                </xsl:call-template>
            </h1>
        </xsl:if>
        <xsl:if test="$titles[position() gt 1]">
            <section id="zusaetzliche-titel">
                <h2>Zusätzliche Titel</h2>
                <ul>
                    <xsl:for-each select="$titles[position() gt 1]">
                        <li>
                            <xsl:call-template name="render-title">
                                <xsl:with-param name="node" select="."/>
                            </xsl:call-template>
                        </li>
                    </xsl:for-each>
                </ul>
            </section>
        </xsl:if>
    </xsl:template>

    <xsl:template name="render-title">
        <xsl:param name="node" as="node()?"/>
        <xsl:choose>
            <xsl:when test="$node[self::ris:gesamttitel]">
                <xsl:value-of select="string-join(($node/ris:titel, $node/ris:bandbezeichnung)[normalize-space()], ' ')"/>
            </xsl:when>
            <xsl:otherwise><xsl:value-of select="normalize-space(string($node))"/></xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="ausgabe-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Ausgabe:'"/>
            <xsl:with-param name="value" select="normalize-space($risMeta/ris:ausgabe)"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="dokumenttyp-metadata">
        <xsl:variable name="items" select="$risMeta/ris:dokumenttypen/ris:dokumenttyp[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Dokumenttyp:'"/>
                <xsl:with-param name="value">
                    <ul><xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(.)"/></li></xsl:for-each></ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="verfasser-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Verfasser:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:verfasserListe/ris:verfasser[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="bearbeiter-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Bearbeiter:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:bearbeiterListe/ris:bearbeiter[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="mitarbeiter-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Mitarbeiter:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:mitarbeiterListe/ris:mitarbeiter[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="begruender-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Begründer:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:begruenderListe/ris:begruender[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="herausgeber-personen-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Herausgeber (Person):'"/>
            <xsl:with-param name="items" select="$risMeta/ris:herausgeberPersonen/ris:herausgeberPerson[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="person-role-metadata">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="items" as="element()*"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="$label"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <xsl:variable name="person" select="key('person', @refersTo)[1]"/>
                            <li>
                                <xsl:choose>
                                    <xsl:when test="$person/ris:name">
                                        <xsl:call-template name="render-person-name">
                                            <xsl:with-param name="name" select="normalize-space($person/ris:name)"/>
                                        </xsl:call-template>
                                    </xsl:when>
                                    <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
                                </xsl:choose>
                            </li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="render-person-name">
        <xsl:param name="name" as="xs:string"/>
        <xsl:choose>
            <xsl:when test="contains($name, ',')">
                <xsl:value-of select="normalize-space(concat(substring-after($name, ','), ' ', substring-before($name, ',')))"/>
            </xsl:when>
            <xsl:otherwise><xsl:value-of select="$name"/></xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="herausgeber-institutionen-metadata">
        <xsl:call-template name="organisation-role-metadata">
            <xsl:with-param name="label" select="'Herausgeber (Institution):'"/>
            <xsl:with-param name="items" select="$risMeta/ris:herausgeberInstitutionen/ris:herausgeberInstitution[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="urheber-metadata">
        <xsl:call-template name="organisation-role-metadata">
            <xsl:with-param name="label" select="'Urheber:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:urheberListe/ris:urheber[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="organisation-role-metadata">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="items" as="element()*"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="$label"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <li><xsl:value-of select="normalize-space(.)"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="verlagsangaben-metadata">
        <xsl:variable name="items" select="$risMeta/ris:verlagsangaben/ris:verlagsangabe[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Verlagsangaben:'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <xsl:variable name="verlag" select="key('organisation', @refersTo)[1]"/>
                            <li><xsl:value-of select="string-join((normalize-space(.), normalize-space($verlag/ris:ort))[. != ''], ', ')"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="veroeffentlichungsjahre-metadata">
        <xsl:variable name="items" select="$risMeta/ris:veroeffentlichungsJahre/ris:veroeffentlichungsJahr[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Veröffentlichungsjahr:'"/>
                <xsl:with-param name="value">
                    <ul><xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(.)"/></li></xsl:for-each></ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="hochschulschriftenvermerke-metadata">
        <xsl:variable name="items" select="$risMeta/ris:hochschulschriftenvermerke/ris:hochschulschriftenvermerk[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Hochschulschriftenvermerk:'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <xsl:variable name="hochschule" select="key('organisation', @refersTo)[1]"/>
                            <li><xsl:value-of select="string-join((normalize-space(.), normalize-space($hochschule/ris:jahr))[. != ''], ', ')"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="bestellnummern-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:identification/akn:FRBRManifestation/akn:FRBRalias[normalize-space(@value)]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Internationale Standardnummern (ISBN/ISSN):'"/>
                <xsl:with-param name="value">
                    <ul><xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(@value)"/></li></xsl:for-each></ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="teilbaende-metadata">
        <xsl:variable name="items" select="$risMeta/ris:teilbaende/ris:teilband[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Teilband:'"/>
                <xsl:with-param name="value">
                    <ul><xsl:for-each select="$items"><li><xsl:value-of select="normalize-space(.)"/></li></xsl:for-each></ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="kongressvermerke-metadata">
        <xsl:variable name="items" select="$risMeta/ris:kongressvermerke/ris:kongressvermerk[normalize-space()]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Kongressvermerk:'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <xsl:variable name="kongress" select="key('kongress', @refersTo)[1]"/>
                            <li><xsl:value-of select="string-join((normalize-space(.), normalize-space($kongress/ris:jahr), normalize-space($kongress/ris:ort), normalize-space($kongress/ris:land))[. != ''], ', ')"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="fundstellen-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:analysis/akn:otherReferences/akn:implicitReference/ris:fundstelleSelbststaendig[(normalize-space(ris:titel) or normalize-space(ris:zitatstelle))]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Fundstelle in selbstständiger Literatur:'"/>
                <xsl:with-param name="label-lines" select="'2'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <li><xsl:value-of select="string-join((normalize-space(ris:titel), normalize-space(ris:zitatstelle))[. != ''], ', ')"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

    <xsl:template name="normen-metadata">
        <xsl:variable name="items" select="$risMeta/ris:referenzenNorm/ris:referenzNorm[normalize-space(ris:abkuerzung) or normalize-space(ris:einzelnorm/ris:bezeichnung) or normalize-space(ris:titel)]"/>
        <xsl:if test="$items">
            <xsl:call-template name="metadata-row">
                <xsl:with-param name="label" select="'Norm:'"/>
                <xsl:with-param name="value">
                    <ul>
                        <xsl:for-each select="$items">
                            <li><xsl:value-of select="string-join((normalize-space(ris:abkuerzung), normalize-space(ris:einzelnorm/ris:bezeichnung), normalize-space(ris:titel))[. != ''], ' ')"/></li>
                        </xsl:for-each>
                    </ul>
                </xsl:with-param>
            </xsl:call-template>
        </xsl:if>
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

    <xsl:template match="akn:p|akn:div|akn:span|akn:sub|akn:sup" mode="html">
        <xsl:element name="{local-name()}"><xsl:apply-templates mode="html"/></xsl:element>
    </xsl:template>

    <xsl:template match="akn:br" mode="html"><br/></xsl:template>

    <xsl:template match="akn:a[@href]" mode="html">
        <a href="{@href}"><xsl:apply-templates mode="html"/></a>
    </xsl:template>

    <xsl:template match="akn:inline[@name='em']" mode="html"><em><xsl:apply-templates mode="html"/></em></xsl:template>

    <xsl:template match="akn:inline[@name='strong']" mode="html"><strong><xsl:apply-templates mode="html"/></strong></xsl:template>

    <xsl:template match="*" mode="html"><xsl:apply-templates mode="html"/></xsl:template>

    <xsl:template match="text()" mode="html"><xsl:value-of select="."/></xsl:template>

</xsl:stylesheet>
