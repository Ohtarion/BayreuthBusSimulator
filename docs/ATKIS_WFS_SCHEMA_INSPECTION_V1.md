# ATKIS Basis-DLM WFS: Schema-Pruefung, Version 1

Pruefdatum: 2026-12-05  
Dienst: https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi?  
Status: teilweise geprueft. Dienstbeschreibung und aktueller AdV-Objektartenkatalog wurden geoeffnet. GetCapabilities und DescribeFeatureType konnten aus dieser Laufzeit nicht direkt abgerufen werden; deshalb ist keine FeatureType-Liste als tatsaechliche WFS-Antwort bestaetigt.

## 1. GetCapabilities: Ergebnis und Grenze

Anfrage versucht: `service=WFS&request=GetCapabilities&version=2.0.0`. Der WFS-CGI-Endpunkt war weder ueber den lokalen HTTPS-Aufruf noch ueber den Webzugriff erreichbar. Es liegt daher keine GetCapabilities-XML-Antwort vor. Die folgenden Dienstmerkmale stammen aus der offiziellen GeodatenOnline-Dienstbeschreibung und sind nicht als Auswertung des Capabilities-Dokuments auszugeben.

| Merkmal laut offizieller Dienstbeschreibung | Angabe |
| --- | --- |
| WFS-Version | OGC WFS 2.0.0 |
| Ausgabeformate | `text/xml; subtype=gml/3.2`; `application/gml+xml; version=3.2` |
| CRS | `urn:ogc:def:crs:EPSG::25832` (Standard/Datenhaltung), `urn:ogc:def:crs:EPSG::25833`, `urn:ogc:def:crs:EPSG::4258`, `urn:ogc:def:crs:EPSG::4326`, `urn:ogc:def:crs:EPSG::3857` |
| Operationen | GetCapabilities, DescribeFeatureType, GetFeature, ListStoredQueries, DescribeStoredQueries, GetPropertyValue |
| Zugriff | Keine Authentifizierung; TLS 1.2 erforderlich |
| Aktualisierung / Lizenz | taeglich / CC BY 4.0 laut Dienstseite |

### FeatureTypes

Die auf der Produktseite verlinkte Liste vorhandener FeatureTypes ist ein separater Download, der in dieser Laufzeit ebenfalls nicht geladen werden konnte. Somit ist die tatsaechliche FeatureType-Liste dieses WFS hier **nicht verifiziert**. Es werden keine vollstaendige Liste und keine Bezeichnung als vom GetCapabilities-Aufruf zurueckgeliefert ausgegeben.

Die vom Auftrag benannten Klassen sind nachfolgend ausschliesslich als zu untersuchende Objektarten aus dem offiziellen ATKIS-Basis-DLM-Objektartenkatalog aufgefuehrt. Dass sie im aktuellen Bayern-WFS unter genau diesen FeatureType-Namen ausgeliefert werden, ist noch durch GetCapabilities zu bestaetigen:

| Kennung / Katalogname | Katalog-Objekttyp | Im aktuellen WFS bestaetigt? |
| --- | --- | --- |
| 42002 / `AX_Strasse` | ZUSO | Nein, DescribeFeatureType fehlt |
| 42003 / `AX_Strassenachse` | REO | Nein, DescribeFeatureType fehlt |
| 42005 / `AX_Fahrbahnachse` | REO | Nein, DescribeFeatureType fehlt |
| 42009 / `AX_Platz` | REO | Nein, DescribeFeatureType fehlt |

### Raumabfragen

Die Dienstbeschreibung nennt GetFeature und eine GDI-Downloadkomponente, die eine Gebietsauswahl sowie CRS und Ausgabeformat fuer den gewaehlten Dienst anbietet. Ein kleiner, raeumlich begrenzter GetFeature-Abruf ist damit der passende Test. Die genaue BBOX-/Filter-Syntax, moegliche Stored Queries und welche Spatial-Filter der konkrete WFS tatsaechlich annimmt, sind erst anhand seiner Capabilities, Beispielaufrufe und einem erfolgreichen Probeaufruf zu bestaetigen. Noch wurde keine GetFeature-Abfrage ausgefuehrt.

## 2. Objektarten laut AdV-Katalog (nicht DescribeFeatureType)

Referenz: AdV, Anwendungsschema 7.1.2 / aktueller ATKIS Basis-DLM-Katalog: https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html. Die Tabellen in diesem Abschnitt beschreiben das fachliche Anwendungsschema. Sie sind keine Behauptung ueber die konkrete XML-Schema-Antwort dieses Bayern-WFS.

### AX_Strasse (42002) - ZUSO

Ein zusammengesetztes Strassenobjekt. Laut Katalog besteht es aus einem oder mehreren REO AX_Strassenachse und optional einem oder mehreren REO AX_Fahrbahnachse. Das ZUSO selbst ist kein raumbezogenes Elementarobjekt und besitzt nach diesem Modell keine eigene Strassengeometrie. Geometrie fuer Routing muss aus den zugeordneten Achsobjekten kommen.

Katalogattribute: `fahrbahntrennung` (FTR), `internationaleBedeutung` (IBD), `bezeichnung` (BEZ), `name` (NAM), `widmung` (WDM), `strassenschluessel` (STS), optional `zweitname` (ZNM) und `regionalsprache` (RGS). Fuer Strassenlogik hilfreich sind insbesondere Name, Widmung/Klassifikation, Trennung der Fahrbahnen und stabiler Schluessel. Dies sind Katalogattribute; Vorhandensein im konkreten WFS-Schema/Abruf offen.

### AX_Strassenachse (42003) - REO

Raumbezogenes Elementarobjekt, aus `TA_CurveComponent` abgeleitet: fachlich eine Liniengeometrie. Es bildet typischerweise die Strassenmittellinie; bei getrennten Richtungsfahrbahnen kann sie in der baulichen Trennung liegen. Der Katalog nennt `besondereVerkehrsbedeutung` (BVB), `besondereFahrstreifen` (BFS), `breiteDerFahrbahn` (BRF), `breiteDesVerkehrsweges` (BWS), `funktion` (FKT), `anzahlDerFahrstreifen` (FSZ), `zustand` (ZUS), `oberflaechenmaterial` (OFM) sowie `fahrtrichtung` (FAR). Breite/Fahrstreifen/Funktion/Zustand und Richtungsinformation koennen fuer Darstellung und erste Fahrlogik nuetzlich sein; Vollstaendigkeit und Auspraegung pruefen.

### AX_Fahrbahnachse (42005) - REO

Aus `TA_CurveComponent` abgeleitete Liniengeometrie einer Fahrbahn bei mehrbahnigen Strassen; wird laut Erfassungskriterium erfasst, wenn Strassen- und Fahrbahnachse geometrisch nicht identisch sind. Lange Abbiegespuren koennen erfasst werden (Katalog nennt in der Regel >500 m, ausser sie sind fuer Verkehrsanbindung erforderlich). Katalogattribute: `besondereFahrstreifen` (BFS), `breiteDerFahrbahn` (BRF), `funktion` (FKT), `anzahlDerFahrstreifen` (FSZ), `zustand` (ZUS), `oberflaechenmaterial` (OFM), `fahrtrichtung` (FAR). Kann getrennte Fahrbahnverlaeufe genauer darstellen, ist aber keine Garantie fuer alle Fahrspuren oder Abbiegebeziehungen.

### AX_Platz (42009) - REO

Raumbezogenes Objekt aus `AX_TatsaechlicheNutzung`, fachlich eine Flaeche (im Strassenverkehrskontext typischerweise Flaechengeometrie). Katalogattribute: `funktion` (FKT), `name` (NAM), `strassenschluessel` (STS), optional `zweitname` (ZNM) und `regionalsprache` (RGS). Funktion unterscheidet etwa Fussgaengerzone, Parkplatz, Rastplatz, Marktplatz, Festplatz und Busbahnhof. Der Katalog weist darauf hin, dass punktfoermig modellierte Plaetze stattdessen als AX_Strassenverkehrsanlage gefuehrt werden koennen. Die konkrete GML-Geometrie (Polygon/MultiPolygon) bleibt per DescribeFeatureType und Beispieldatensatz zu pruefen.

## 3. Beziehung Strasse und Achsen

Die fachliche Beziehung ist `istTeilVon`: REO AX_Strassenachse und AX_Fahrbahnachse gehoeren zu einem ZUSO AX_Strasse. Die Austausch-/Shape-Dokumentation des Basis-DLM beschreibt die Zuordnung ueber `OBJART_Z` (Objektart des ZUSO, hier 42002) und `OBJID_Z` (Objekt-ID des ZUSO). Referenz fuer Beziehungsmodell: https://sg.geodatenzentrum.de/web_public/gdz/dokumentation/deu/dlm1000.pdf.

Ob die Bayern-WFS-GML-Ausgabe diese Relationen als verschachtelte GML-Property, XLink/ID-Referenz, `OBJART_Z`/`OBJID_Z` oder anders serialisiert, ist ohne DescribeFeatureType und GML-Beispiel offen. Der reproduzierbare Test sollte auf die Verknuepfung und stabile Objekt-IDs achten und nicht bloss Namensgleichheit als Schluessel verwenden.

## 4. GIS-Werkzeuge auf diesem Rechner

Geprueft wurde die lokale PATH-/Python-Verfuegbarkeit am 2026-12-05:

| Werkzeug | Ergebnis |
| --- | --- |
| QGIS / qgis / qgis-ltr | nicht im PATH gefunden |
| GDAL `ogrinfo` | nicht gefunden |
| `ogr2ogr` | nicht gefunden |
| Python | vorhanden: `C:\Python314\python.exe`, Python 3.14 |
| Python `osgeo`, `fiona`, `geopandas`, `shapely`, `pyogrio` | nicht installiert/verfuegbar |

Dies prueft PATH und den aktiven Python-Interpreter; es schliesst eine nicht registrierte QGIS-Installation ausserhalb des PATH nicht sicher aus. Fuer den derzeitigen Rechner ist kein GIS-Konvertierungswerkzeug direkt nachgewiesen. Keine Pakete wurden installiert.

## 5. Empfohlenes Importverfahren

1. Zuerst eine erreichbare QGIS-LTR-Installation mit GDAL/OGR bereitstellen oder ein dokumentiertes GDAL-Paket verwenden. Versionsnummern und Installationsweg festhalten.
2. In QGIS die WFS-Verbindung einrichten und `GetCapabilities` speichern. Nur tatsaechlich gelistete FeatureType-Namen weiterverwenden; danach fuer die gewaehlten Typen `DescribeFeatureType` sichern.
3. Einen kleinen BBOX-GetFeature-Abruf mit EPSG:25832 anfordern. Bis die Ausschnittgrenzen anhand verifizierter Kartendaten feststehen, keine erfundene BBOX verwenden. Rohantwort-GML, URL/Filter, Abrufzeit, Dienstversion, CRS und Lizenz unveraendert archivieren.
4. GML in QGIS/OGR laden. Geometrieart, Attributnamen, NULL-Anteile, Feature-IDs und ZUSO-REO-Beziehung kontrollieren.
5. Mit `ogr2ogr` nach GeoPackage konvertieren und EPSG:25832 explizit setzen/validieren. Beispiel nach Vorliegen eines konkreten GML-Dateinamens und erkannter Layernamen: `ogr2ogr -f GPKG roads.gpkg source.gml -t_srs EPSG:25832`. Bei bereits EPSG:25832 vorliegender Quelle keine unnoetige Transformation ausfuehren; CRS und Achsenreihenfolge anhand GML/QGIS kontrollieren. Strassen-, Fahrbahn- und Platz-Layer getrennt erhalten.
6. Die Verarbeitung mit Befehl, Toolversion, Layernamen, Eingabe-Hash, Abrufmetadaten und Lizenz protokollieren. Erst danach optional RFC-7946-GeoJSON aus dem GeoPackage in CRS84/WGS84 exportieren; EPSG:25832-Meterkoordinaten nicht als RFC-7946-GeoJSON bezeichnen.

## 6. Offene technische Fragen

- Welche FeatureTypes listet die tatsaechliche GetCapabilities-Antwort dieses Dienstes, mit welchen exakten XML-Namen und Titles?
- Bestaetigt DescribeFeatureType fuer die vier angefragten Katalogobjekte, dass der Dienst dieselben Namen bereitstellt? Welche GML-Geometrietypen und konkreten Schema-Properties liefert er?
- Wie sind `istTeilVon` und die ZUSO-/REO-IDs genau in der Bayern-WFS-Antwort serialisiert?
- Welche BBOX-Parameter, Filter-Encoding-Versionen und gespeicherten Abfragen funktionieren tatsaechlich? Welche Limits gelten fuer `count`/Paging?
- Welche FeatureTypes sind als kleinster Strassentest sinnvoll und welche Rueckgabegrenze/MaxFeatures erzwingt der Dienst?
- Welches lokale QGIS/GDAL-Paket soll reproduzierbar verwendet werden?
- Wie sieht eine konkrete GML-Antwort mit EPSG:25832-Achsenfolge aus und wie wird sie von GDAL interpretiert?

## Quellen und Pruefumfang

- Offizielle Bayern-Dienstbeschreibung: https://geodatenonline.bayern.de/geodatenonline/seiten/wfs_atkis (WFS-Version, Formate, CRS, Operationen, taegliche Aktualisierung, Lizenz; aufgerufen 2026-12-05).
- AdV ATKIS Basis-DLM Objektartenkatalog Version 7.1.2: https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html (fachliche Klassen und Attribute; kein Ersatz fuer WFS DescribeFeatureType).
- Basis-DLM Beziehung/Identifikatoren: https://sg.geodatenzentrum.de/web_public/gdz/dokumentation/deu/dlm1000.pdf.
- Lokale Werkzeugpruefung und fehlgeschlagener Endpunktabruf: 2026-12-05.
