# Bayreuth: Datenquellen und Importweg, Version 1

Pruefdatum: 2026-12-05  
Projektgebiet: ZOH, Hohenzollernplatz, Maximilianstrasse, Luitpoldplatz, Hauptbahnhof sowie angrenzende Strassen und Kreuzungen.  
Status: Quellen und Bereitstellungswege geprueft; es wurden keine Geodaten heruntergeladen oder importiert.

## Ergebnis in Kuerze

- Die Stadt Bayreuth bietet einen interaktiven Stadtplan mit OePNV-Haltestellen, ein Geoportal mit thematischen Ebenen und einen 3-D-Viewer. Auf den geprueften oeffentlichen Seiten waren keine stabilen WFS-/GeoJSON-Downloads fuer diese Ebenen ausgewiesen. Diese Angebote gelten hier als Viewer; ein Vektorexport ist nicht bestaetigt.
- Die Bayerische Vermessungsverwaltung (BVV) bietet DOP20, DOK und DGM5 als Dateien sowie Bilddienste. WMS/WMTS liefern Rasterbilder, keine editierbaren Strassenobjekte.
- ATKIS Basis-DLM ist ein konkreter amtlicher Vektorweg: WFS 2.0.0, EPSG:25832, GML 3.2, taegliche Aktualisierung und CC BY 4.0. Verfuegbare Objektarten enthalten unter anderem Strasse, Strassenachse und Weg/Pfad/Steig.
- OpenStreetMap (OSM) bietet Strassen- und Gebaeudegeometrien mit Tags, etwa Namen, Strassenkategorien und Einbahnrichtung. Abdeckung und Vollstaendigkeit im Ausschnitt sind noch nicht geprueft; Lizenz ist ODbL.
- Der amtliche geodaetische Referenzpunkt liegt in der Wilhelminenaue: EPSG:25832 Easting 686487.54 m, Northing 5536244.43 m. Ein Zonenpraefix 32 gehoert nicht zum Easting. Der Punkt ist kein Ursprung am ZOH.
- Empfehlung fuer den ersten Datensatz: ein raeumlich begrenzter ATKIS Basis-DLM-WFS-Abruf mit Strassen- und Strassenachsen-Features. Originalanfrage und Metadaten sichern und Daten danach im GIS pruefen.

## 1. Stadt Bayreuth: Stadtplan und Geoportal

Offizielle Einstiegsseite: https://www.bayreuth.de/rathaus-buergerservice/online-service/  
Stadtplan: https://web.geoas.de/bayreuth/stadtplan/  
Geoportal: https://web.geoas.de/bayreuth/geoportalbayreuth/

Die staedtische Informationsseite beschreibt den Stadtplan mit OePNV-Haltestellen und weiteren Stadtinformationen. Das Geoportal nennt unter anderem Parzellarkarte, Orthophotos aus drei verschiedenen Jahren und Fachthemen wie Denkmalpflege, Schutzgebiete, Wasserrecht und Staedtebau. Die Angebote sind JavaScript-Webviewer.

Auf den geprueften oeffentlichen Seiten konnten keine stabilen WFS-, GeoJSON- oder sonstigen Datei-Endpunkte fuer Strassen oder Haltestellen bestaetigt werden. Das schliesst nicht aus, dass einzelne Ebenen anderweitig exportierbar sind. Oeffentliche Verfuegbarkeit, Datenstand und Nutzungsrechte sind je Ebene offen. Bis zur Klaerung dienen die Viewer nur der visuellen Orientierung. Eine Viewer-Lizenz fuer alle Ebenen darf nicht unterstellt werden.

## 2. 3-D-Viewer

Viewer: https://bayreuth.obviewsly.de/

Die Stadt beschreibt hochaufloesende 3-D-Schraegbilder aus einer Befliegung im Mai 2023. Der Viewer bietet Messungen von Laenge, Breite und Hoehe. Er ist eine visuelle Referenz und kein bestaetigter Vektor- oder Orthophoto-Download. Exportformate, stabile WMS/WFS-Endpunkte und Nutzungsrechte fuer Datenuebernahme wurden nicht bestaetigt. Messwerte ersetzen keine amtlichen Geodaten oder dokumentierte CRS-Transformation.

## 3. Bayerische Vermessungsverwaltung

OpenData-Katalog: https://geodaten.bayern.de/opengeodata/  
FAQ: https://www.geodaten.bayern.de/odd/m/3/html/faq.html

Laut BVV-FAQ werden kostenfreie OpenData-Produkte unter CC BY 4.0 bereitgestellt. Namensnennung, Lizenzverweis und Hinweis auf Aenderungen sind erforderlich. Beispiel: "Bayerische Vermessungsverwaltung - www.geodaten.bayern.de". Jeweilige Produktmetadaten und Lizenz bleiben massgeblich.

### 3.1 DOP20 - Digitales Orthophoto

Produkt: https://geodaten.bayern.de/opengeodata/OpenDataDetail.html?pn=dop20rgb  
WMS: https://geoservices.bayern.de/od/wms/dop/v1/dop20?  
WMTS Capabilities: https://geoservices.bayern.de/od/wmts/geobasis/v1/1.0.0/WMTSCapabilities.xml

20-cm-Orthophoto als Raster. Download als GeoTIFF, UTM 32 / EPSG:25832, in 1 x 1 km-Kacheln oder raeumlicher Polygon-Auswahl. WMS und WMTS liefern Rasterbilder, keine Vektorstrassen. Aktualisierung erfolgt losweise. Eine BVV-Mitteilung vom 2026-03-12 meldet abgeschlossene Befliegung 2025 und neue DOP-/DOM-Produkte fuer Nordbayern; den konkreten Stand der Bayreuther Kachel vor Nutzung anhand ihrer Metadaten pruefen. Lizenz: CC BY 4.0. Gut fuer visuellen Abgleich von Strassen und Gebaeuden, nicht fuer Namen oder Verkehrsregeln.

### 3.2 DOK - Digitale Ortskarte 1:10.000

Produkt: https://geodaten.bayern.de/opengeodata/OpenDataDetail.html?pn=dok  
WMS: https://geoservices.bayern.de/od/wms/dtk/v1/dok?  
WMTS Capabilities: https://geoservices.bayern.de/od/wmts/geobasis/v1/1.0.0/WMTSCapabilities.xml

Rasterkarte 1:10.000 mit Strassennamen und Einzelhausdarstellung. GeoTIFF (LZW), EPSG:25832, 10 x 10 km-Kacheln. WMS/WMTS sind Rasterdienste. Produktseite nennt vierteljaehrliche Aktualisierung; dies ist nicht das Gueltigkeitsdatum der konkreten Kachel. Lizenz: CC BY 4.0. Geeignet als amtliche visuelle Vergleichskarte, kein Vektorbestand.

### 3.3 DGM5 - Digitales Gelaendemodell

Produkt: https://geodatenonline.bayern.de/opengeodata/OpenDataDetail.html?pn=dgm5  
Hoehendienst: https://geoservices.bayern.de/bvvapi/od/hoehen  
Hoehenlinien-WMS: https://geoservices.bayern.de/od/wms/dgm/v1/hl?

Regelmaessiges 5-m-Hoehenraster des Gelaendes ohne Vegetation und Bebauung. Download laut Produktseite als ASCII-TXT (XYZ), 1-km-Kacheln/Polygon-Auswahl, EPSG:25832; weitere Freistaat-Produktinformation nennt GeoTIFF oder XYZ. Format der konkreten Lieferung pruefen. Hoehenlinien-WMS ist ein abgeleitetes Bildprodukt; REST-Hoehendienst liefert Punktabfragen als JSON, kein Gesamtraster. Aktualisierung losweise. Vertikales Bezugssystem aus Liefermetadaten pruefen. Lizenz: CC BY 4.0. Fuer Gelaendeprofil geeignet, nicht fuer Bordsteine oder Strassenobjekte.

### 3.4 ATKIS Basis-DLM WFS

Dienstbeschreibung: https://geodatenonline.bayern.de/geodatenonline/seiten/wfs_atkis  
WFS: https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi?  
GDI-Downloadkomponente: https://gdi.bayern.de/anwendungen/downloadkomponente/?serviceUrl=https%3A%2F%2Fgeoservices.bayern.de%2Fwfs%2Fv1%2Fogc_atkis_basisdlm.cgi%3F

Echter Vektor-Feature-Dienst, kein Kartenbild. OGC WFS 2.0.0, GML 3.2, EPSG:25832 als Standard-CRS (weitere CRS werden angeboten), taegliche Aktualisierung, kein Login, CC BY 4.0 laut Dienstbeschreibung. Die Objektartenauswahl enthaelt unter anderem Strasse, Strassenachse und Weg/Pfad/Steig. FeatureTypes und DescribeFeatureType muessen fuer Geometrie und konkrete Attribute geprueft werden. Einbahnrichtungen, Abbiegebeschraenkungen, Fahrspuren und Haltepositionen duerfen nicht als enthalten vorausgesetzt werden.

Die 2026 vorgestellte GDI-Komponente erlaubt laut Anleitung Auswahl von WFS, Gebiet, CRS und Ausgabeformaten, die der Dienst anbietet. Ob dieser konkrete Dienst GeoJSON ausgibt, wurde nicht bestaetigt; GML 3.2 ist dokumentiert.

## 4. OpenStreetMap

Copyright und Lizenz: https://www.openstreetmap.org/copyright  
Overpass Turbo: https://overpass-turbo.eu/  
Overpass API: https://overpass-api.de/api/interpreter  
Ausgabeformate: https://dev.overpass-api.de/overpass-doc/en/targets/formats.html

Overpass kann nach Gebiet, Elementtyp und Tags filtern. Query, Antwort, Abrufzeit und OSM-Basiszeit fuer reproduzierbare Verarbeitung sichern. Overpass JSON ist nicht GeoJSON; Umwandlung etwa mit Overpass Turbo oder einem GIS dokumentieren.

| Gesuchte Daten | Typische OSM-Repraesentation | Einschraenkung |
| --- | --- | --- |
| Strassenverlauf | Ways, highway=* | Geometrie und Abdeckung lokal pruefen. |
| Namen | name=* | Kann fehlen oder veraltet sein. |
| Strassenarten | highway=* wie primary, secondary, residential, service | Netzwerkfunktion; nicht ungeprueft als amtliche Klasse oder Tempolimit lesen. |
| Einbahn | oneway=yes/no/-1 | Fehlendes Tag bestaetigt keine Verkehrsregel. |
| Kreuzungen | Gemeinsame Knoten von Ways; Restriktionsrelationen | Topologie und Abbiegebeschraenkungen pruefen. |
| Gebaeude | geschlossene Ways oder Multipolygone mit building=* | Qualitaet und Aktualitaet variieren; lokal gegen Bild-/Amtsdaten pruefen. |

OSM steht unter ODbL. Attribution "© OpenStreetMap contributors" mit Lizenzverweis ist noetig. Weitergabe abgeleiteter oder erweiterter Datenbanken kann Share-Alike-Pflichten ausloesen. Die konkrete Wirkung auf spaetere Spielkarten und abgeleitete Dateien vor Veroeffentlichung klaeren. OSM-Datenlizenz ist von Rechten an separaten Kartenkacheln und Styles zu unterscheiden. Lokale Abdeckung im Projektgebiet wurde nicht durch einen Datendownload geprueft.

## 5. Koordinatenpruefung am Referenzpunkt

LDBV: https://www.bayerisches-landesvermessungsamt.de/produkte/weitere/standorte/grp_bayreuth.html  
Referenzplatte PDF: https://www.lohr.bayernlab.bayern/mam/ldbv/dateien/referenzplatte_grp-bayreuth.pdf

LDBV verortet den geodaetischen Referenzpunkt im Panoramakabinett der Wilhelminenaue. Fuer ETRS89 / UTM 32N, EPSG:25832: Easting 686487.54 m, Northing 5536244.43 m. Die vorangestellte Zonenkennung 32 ist kein Bestandteil des Easting; der Wert ist nicht 32686487.54 m. Die Referenzplatte trennt Zone 32U und Ostwert (gerundet).

Easting nimmt nach Osten zu, Northing nach Norden. Bei der spaeteren lokalen Roblox-Abbildung entspricht X der positiven Easting-Differenz und negative Z der positiven Northing-Differenz. Der einzelne Punkt prueft die Koordinatenkonvention, legt aber keinen lokalen Ursprung fest. Er liegt in der Wilhelminenaue und ist ausdruecklich nicht der ZOH-Ursprung. LDBV nennt zudem Hoehen in verschiedenen Bezugssystemen (unter anderem DHHN2016/NHN und Ellipsoidhöhe); diese nicht vermischen. DGM5-Hoehenbezug aus konkreten Metadaten pruefen.

## 6. Reproduzierbarer Importweg

Es wurden keine Geodaten heruntergeladen, konvertiert oder ins Repository importiert.

1. Projektgebiet/Polygon anhand verifizierter Kartendaten festlegen. Bis dahin keinen erfundenen Ausschnitt oder ZOH-Ursprung verwenden.
2. ATKIS Basis-DLM WFS in QGIS oder ueber GDI-Komponente abrufen; zunaechst Strasse und Strassenachse waehlen.
3. WFS-Anfrage, Originalantwort (GML), GetCapabilities/FeatureTypes, DescribeFeatureType, Abrufdatum, CRS und Lizenz zusammen mit Rohdaten sichern.
4. GML in QGIS laden, Geometrien und Attribute pruefen, auf Projektpolygon begrenzen und EPSG:25832 als metrischen Arbeits-CRS kontrollieren. Rohdaten nicht ueberschreiben.
5. Verarbeitete Datei mit Quell-/Ziel-CRS, Transformation, Softwareversion, Datenstand, Abrufdatum, Lizenz und Aenderungshinweis exportieren.
6. ATKIS gegen DOP20/DOK visuell abgleichen; Abweichungen protokollieren. OSM spaeter gezielt fuer Tags wie Einbahnrichtung und Gebaeudegrundrisse ergaenzen.
7. Erst nach fachlicher und lizenzrechtlicher Pruefung Geometrien fuer eine Spielwelt verwenden.

### GeoJSON und EPSG:25832

RFC 7946: https://www.rfc-editor.org/rfc/rfc7946

RFC 7946 definiert GeoJSON-Koordinaten als WGS 84/CRS84 Laengen- und Breitengrade und unterstuetzt keine beliebigen CRS-Angaben. Meterkoordinaten EPSG:25832 in GeoJSON mit einem alten crs-Member sind daher kein interoperables RFC-7946-GeoJSON und koennen falsch interpretiert werden.

Empfehlung: Original-GML erhalten und GeoPackage EPSG:25832 als kanonischen metrischen GIS-Arbeitsbestand fuehren. Zusaetzlich entweder RFC-7946-GeoJSON in CRS84 fuer breiten Austausch oder eine ausdruecklich vereinbarte metrische EPSG:25832-GeoJSON-Variante mit klarer Dokumentation erzeugen. Vor dem ersten Export die Variante festlegen; kein stiller CRS-Wechsel.

## 7. Offene Fragen

- Gibt es stabile kommunale WFS-/Downloads fuer Strassen und Haltestellen, und welche Rechte gelten je Ebene?
- Welche Befliegungs-/Erfassungsdaten gelten konkret fuer Bayreuther DOP20- und DOK-Kacheln?
- Welche ATKIS-FeatureTypes und Attribute liefert der aktuelle Dienst tatsaechlich, insbesondere zu Verkehrsregeln?
- Welche Ausgabeformate bietet die GDI-Komponente fuer genau diesen Dienst an? GeoJSON ist nicht bestaetigt.
- Welches vertikale Bezugssystem hat die konkrete DGM5-Lieferung?
- Wie vollstaendig sind OSM-Einbahnrichtungen, Abbiegebeschraenkungen und Gebaeude im Ausschnitt?
- Welche Daten duerfen mit Rohdaten und abgeleiteten Dateien weitergegeben werden?
- Soll GeoJSON standardkonform in CRS84 oder als ausdruecklich vereinbarte EPSG:25832-Variante ausgegeben werden?

## Quellenabruf

Die genannten Seiten wurden am 2026-12-05 geprueft. Abrufdatum ersetzt nicht das Gueltigkeits- oder Erfassungsdatum eines Datensatzes. Beim spaeteren Import sind konkrete Kachel- und WFS-Metadaten erneut zu erfassen. Endpunkte koennen sich aendern.
