<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:akn="http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
                xmlns:ris="http://rechtsinformationen.bund.de/schema/ris/0.1"
                exclude-result-prefixes="akn ris">

    <xsl:import href="literature-pdf-common.xslt"/>

    <xsl:key name="organisation" match="ris:organisationen/ris:organisation" use="concat('#', @eId)"/>
    <xsl:key name="kongress" match="ris:kongresse/ris:kongress" use="concat('#', @eId)"/>

    <xsl:template match="akn:doc">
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
                        <xsl:with-param name="base-url" select="'https://testphase.rechtsinformationen.bund.de/literaturnachweise/'"/>
                        <xsl:with-param name="documentnumber" select="normalize-space($work/akn:FRBRalias[@name='dokumentnummer']/@value)"/>
                    </xsl:call-template>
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

    <xsl:template name="ausgabe-metadata">
        <xsl:call-template name="metadata-row">
            <xsl:with-param name="label" select="'Ausgabe:'"/>
            <xsl:with-param name="value" select="normalize-space($risMeta/ris:ausgabe)"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="bearbeiter-metadata">
        <xsl:call-template name="person-role-metadata">
            <xsl:with-param name="label" select="'Bearbeiter:'"/>
            <xsl:with-param name="items" select="$risMeta/ris:bearbeiterListe/ris:bearbeiter[normalize-space()]"/>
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
            <xsl:with-param name="label-plural" select="'Herausgeber (Personen):'"/>
            <xsl:with-param name="items" select="$risMeta/ris:herausgeberPersonen/ris:herausgeberPerson[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="herausgeber-institutionen-metadata">
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Herausgeber (Institution):'"/>
            <xsl:with-param name="label-plural" select="'Herausgeber (Institutionen):'"/>
            <xsl:with-param name="items" select="$risMeta/ris:herausgeberInstitutionen/ris:herausgeberInstitution[normalize-space()]"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="verlagsangaben-metadata">
        <xsl:variable name="items" select="$risMeta/ris:verlagsangaben/ris:verlagsangabe[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Verlagsangabe:'"/>
            <xsl:with-param name="label-plural" select="'Verlagsangaben:'"/>
            <xsl:with-param name="items" select="$items"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="hochschulschriftenvermerke-metadata">
        <xsl:variable name="items" select="$risMeta/ris:hochschulschriftenvermerke/ris:hochschulschriftenvermerk[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Hochschulschriftenvermerk:'"/>
            <xsl:with-param name="label-plural" select="'Hochschulschriftenvermerke:'"/>
            <xsl:with-param name="items" select="$items"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="bestellnummern-metadata">
        <xsl:variable name="items" select="/akn:akomaNtoso/akn:doc/akn:meta/akn:identification/akn:FRBRManifestation/akn:FRBRalias[normalize-space(@value)]/@value"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Internationale Standardnummer (ISBN/ISSN):'"/>
            <xsl:with-param name="label-plural" select="'Internationale Standardnummern (ISBN/ISSN):'"/>
            <xsl:with-param name="items" select="$items"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="teilbaende-metadata">
        <xsl:variable name="items" select="$risMeta/ris:teilbaende/ris:teilband[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Teilband:'"/>
            <xsl:with-param name="label-plural" select="'Teilbände:'"/>
            <xsl:with-param name="items" select="$items"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="kongressvermerke-metadata">
        <xsl:variable name="items" select="$risMeta/ris:kongressvermerke/ris:kongressvermerk[normalize-space()]"/>
        <xsl:call-template name="metadata-list-row">
            <xsl:with-param name="label" select="'Kongressvermerk:'"/>
            <xsl:with-param name="label-plural" select="'Kongressvermerke:'"/>
            <xsl:with-param name="items" select="$items"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:verlagsangabe" mode="pdf-metadata-list-item">
        <xsl:variable name="verlag" select="key('organisation', @refersTo)[1]"/>
        <xsl:call-template name="format-verlagsangabe">
            <xsl:with-param name="verlagsangabe" select="."/>
            <xsl:with-param name="organisation" select="$verlag"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:hochschulschriftenvermerk" mode="pdf-metadata-list-item">
        <xsl:variable name="hochschule" select="key('organisation', @refersTo)[1]"/>
        <xsl:call-template name="format-hochschulschriftenvermerk">
            <xsl:with-param name="vermerk" select="."/>
            <xsl:with-param name="hochschule" select="$hochschule"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="ris:kongressvermerk" mode="pdf-metadata-list-item">
        <xsl:variable name="kongress" select="key('kongress', @refersTo)[1]"/>
        <xsl:call-template name="format-kongressvermerk">
            <xsl:with-param name="vermerk" select="."/>
            <xsl:with-param name="kongress" select="$kongress"/>
        </xsl:call-template>
    </xsl:template>

</xsl:stylesheet>
