# ATKIS Basis-DLM WFS: Schema-Pruefung, Version 1

Pruefdatum der lokalen Datei: 2026-12-05
Capabilities-Datei: `docs/source/atkis/GetCapabilities.xml`
Dienst: https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi?  
Abschnitt 1 enthaelt ausschliesslich Werte aus der gespeicherten GetCapabilities-XML. Katalogangaben sind separat als solche markiert.

## 1. GetCapabilities-Ergebnisse

- WFS-Version (Root-Attribut): `2.0.0`.
- FeatureTypes: 80.
- Die XML fuehrt je FeatureType dieselben CRS: `urn:ogc:def:crs:EPSG::25832`, `urn:ogc:def:crs:EPSG::25833`, `urn:ogc:def:crs:EPSG::3857`, `urn:ogc:def:crs:EPSG::4258`, `urn:ogc:def:crs:EPSG::4326`.
- GetFeature-Ausgabeformate: `text/xml; subtype=gml/3.1.1`, `application/gml+xml; version=3.1`, `text/xml; subtype=gml/3.2.1`, `application/gml+xml; version=3.2`.
- Operationen: `GetCapabilities`, `DescribeFeatureType`, `GetFeature`, `GetPropertyValue`, `ListStoredQueries`, `DescribeStoredQueries`.

### Vollstaendige FeatureType-Liste (XML-Reihenfolge)

| FeatureType-Name exakt aus XML | Title exakt aus XML |
| --- | --- |
| `adv:AX_Bahnstrecke` | Bahnstrecke |
| `adv:AX_Bahnverkehr` | Bahnverkehr |
| `adv:AX_Bahnverkehrsanlage` | Bahnverkehrsanlage |
| `adv:AX_BauwerkImGewaesserbereich` | Bauwerk im Gewässerbereich |
| `adv:AX_BauwerkImVerkehrsbereich` | Bauwerk im Verkehrsbereich |
| `adv:AX_BauwerkOderAnlageFuerIndustrieUndGewerbe` | Bauwerk oder Anlage für Industrie und Gewerbe |
| `adv:AX_BauwerkOderAnlageFuerSportFreizeitUndErholung` | Bauwerk oder Anlage für Sport, Freizeit und Erholung |
| `adv:AX_Bergbaubetrieb` | Bergbaubetrieb |
| `adv:AX_Bundesland` | Bundesland |
| `adv:AX_DammWallDeich` | Damm, Wall, Deich |
| `adv:AX_EinrichtungenFuerDenSchiffsverkehr` | Einrichtungen für den Schiffsverkehr |
| `adv:AX_Einschnitt` | Einschnitt |
| `adv:AX_Fahrbahnachse` | Fahrbahnachse |
| `adv:AX_Fahrwegachse` | Fahrwegachse |
| `adv:AX_FelsenFelsblockFelsnadel` | Felsen, Felsblock, Felsnadel |
| `adv:AX_FlaecheBesondererFunktionalerPraegung` | Fläche besonderer funktionaler Prägung |
| `adv:AX_FlaecheGemischterNutzung` | Fläche gemischter Nutzung |
| `adv:AX_Fliessgewaesser` | Fließgewässer |
| `adv:AX_Flugverkehr` | Flugverkehr |
| `adv:AX_Flugverkehrsanlage` | Flugverkehrsanlage |
| `adv:AX_Friedhof` | Friedhof |
| `adv:AX_Gebiet_Bundesland` | Bundesland |
| `adv:AX_Gebiet_Kreis` | Kreis/Region |
| `adv:AX_Gebiet_Regierungsbezirk` | Regierungsbezirk |
| `adv:AX_Gebiet_Verwaltungsgemeinschaft` | Verwaltungsgemeinschaft |
| `adv:AX_Gebietsgrenze` | Gebietsgrenze |
| `adv:AX_Gehoelz` | Gehölz |
| `adv:AX_Gemeinde` | Gemeinde |
| `adv:AX_Gewaesserachse` | Gewässerachse |
| `adv:AX_Gewaessermerkmal` | Gewässermerkmal |
| `adv:AX_Gewaesserstationierungsachse` | Gewässerstationierungsachse |
| `adv:AX_Gleis` | Gleis |
| `adv:AX_Hafen` | Hafen |
| `adv:AX_Hafenbecken` | Hafenbecken |
| `adv:AX_Halde` | Halde |
| `adv:AX_Heide` | Heide |
| `adv:AX_HistorischesBauwerkOderHistorischeEinrichtung` | Historisches Bauwerk oder historische Einrichtung |
| `adv:AX_Hoehleneingang` | Höhleneingang |
| `adv:AX_IndustrieUndGewerbeflaeche` | Industrie- und Gewerbefläche |
| `adv:AX_Insel` | Insel |
| `adv:AX_Kanal` | Kanal |
| `adv:AX_KommunalesGebiet` | Kommunales Gebiet |
| `adv:AX_KreisRegion` | Kreis/Region |
| `adv:AX_Landwirtschaft` | Landwirtschaft |
| `adv:AX_Leitung` | Leitung |
| `adv:AX_Moor` | Moor |
| `adv:AX_NaturUmweltOderBodenschutzrecht` | Natur-, Umwelt- oder Bodenschutzrecht |
| `adv:AX_Ortslage` | Ortslage |
| `adv:AX_Platz` | Platz |
| `adv:AX_Polder` | Polder |
| `adv:AX_Regierungsbezirk` | Regierungsbezirk |
| `adv:AX_SchifffahrtslinieFaehrverkehr` | Schifffahrtslinie, Fährverkehr |
| `adv:AX_Schiffsverkehr` | Schiffsverkehr |
| `adv:AX_Schleuse` | Schleuse |
| `adv:AX_SchutzgebietNachNaturUmweltOderBodenschutzrecht` | Schutzgebiet nach Natur-, Umwelt- oder Bodenschutzrecht |
| `adv:AX_Schutzzone` | Schutzzone |
| `adv:AX_SeilbahnSchwebebahn` | Seilbahn, Schwebebahn |
| `adv:AX_Sickerstrecke` | Sickerstrecke |
| `adv:AX_SonstigesBauwerkOderSonstigeEinrichtung` | Sonstiges Bauwerk oder sonstige Einrichtung |
| `adv:AX_SonstigesRecht` | Sonstiges Recht |
| `adv:AX_SportFreizeitUndErholungsflaeche` | Sport-, Freizeit- und Erholungsfläche |
| `adv:AX_StehendesGewaesser` | Stehendes Gewässer |
| `adv:AX_Strasse` | Straße |
| `adv:AX_Strassenachse` | Straßenachse |
| `adv:AX_Strassenverkehr` | Straßenverkehr |
| `adv:AX_Strassenverkehrsanlage` | Straßenverkehrsanlage |
| `adv:AX_Sumpf` | Sumpf |
| `adv:AX_TagebauGrubeSteinbruch` | Tagebau, Grube, Steinbruch |
| `adv:AX_Testgelaende` | Testgelände |
| `adv:AX_Transportanlage` | Transportanlage |
| `adv:AX_Turm` | Turm |
| `adv:AX_UnlandVegetationsloseFlaeche` | Unland/Vegetationslose Fläche |
| `adv:AX_Vegetationsmerkmal` | Vegetationsmerkmal |
| `adv:AX_Verwaltungsgemeinschaft` | Verwaltungsgemeinschaft |
| `adv:AX_VorratsbehaelterSpeicherbauwerk` | Vorratsbehälter, Speicherbauwerk |
| `adv:AX_Wald` | Wald |
| `adv:AX_Wasserlauf` | Wasserlauf |
| `adv:AX_Wasserspiegelhoehe` | Wasserspiegelhöhe |
| `adv:AX_WegPfadSteig` | Weg, Pfad, Steig |
| `adv:AX_Wohnbauflaeche` | Wohnbaufläche |

### Raeumliche Abfrageoptionen aus Filter_Capabilities

Als SpatialOperator nennt die XML: `BBOX`, `Equals`, `Disjoint`, `Intersects`, `Touches`, `Crosses`, `Within`, `Contains`, `Overlaps`, `Beyond`, `DWithin`.

Als GeometryOperand-Namen nennt sie: `gml:Point`, `gml:MultiPoint`, `gml:LineString`, `gml:Arc`, `gml:CubicSpline`, `gml:MultiLineString`, `gml:Curve`, `gml:MultiCurve`, `gml:Polygon`, `gml:MultiSurface`, `gml:Box`, `gml:Envelope`.

`BBOX` ist ausdruecklich vorhanden. `ImplementsMinSpatialFilter` = `TRUE` und `ImplementsSpatialFilter` = `TRUE`. Die XML listet ausserdem `fes:ResourceId`, `wfs:Query` und `wfs:StoredQuery`; `ImplementsStandardFilter` = `TRUE`. Das sind deklarierte Optionen; es wurde keine GetFeature-Abfrage ausgefuehrt.

### Strassenrelevante FeatureTypes aus der XML

| XML-FeatureType-Name | XML-Title | Moegliche Relevanz |
| --- | --- | --- |
| `adv:AX_Strassenachse` | Straßenachse | Strassenachsen-Geometrie |
| `adv:AX_Fahrbahnachse` | Fahrbahnachse | Fahrbahnachsen, insbesondere bei getrennten Fahrbahnen |
| `adv:AX_Fahrwegachse` | Fahrwegachse | Weitere befahrbare Wege |
| `adv:AX_Strasse` | Straße | Zusammengesetztes Strassenobjekt; Geometrie im Schema zu klaeren |
| `adv:AX_Strassenverkehr` | Straßenverkehr | Moegliche Strassenverkehrsflaechen |
| `adv:AX_Platz` | Platz | Platz-/Verkehrsflaechen |

## 2. Abgleich mit dem ATKIS-Objektartenkatalog 7.1.2

Referenz: AdV Basis-DLM Objektartenkatalog 7.1.2, https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html. Die XML-Namen und Titles stammen aus der Datei; Kennungen und Objektklassifikation aus dem Katalog. Es wurde kein FeatureType-Name aus dem Katalog in die XML-Liste uebernommen.

| XML-Name (tatsaechlich vorhanden) | Title | Katalogkennung | Katalogobjekttyp |
| --- | --- | --- | --- |
| `adv:AX_Strasse` | Straße | 42002 | ZUSO |
| `adv:AX_Strassenachse` | Straßenachse | 42003 | REO |
| `adv:AX_Fahrbahnachse` | Fahrbahnachse | 42005 | REO |
| `adv:AX_Platz` | Platz | 42009 | REO |
| `adv:AX_Strassenverkehr` | Straßenverkehr | 42001 | REO |

Die XML-Praefixe `adv:` bleiben Bestandteil der exakten FeatureType-Namen. Die Katalogbezeichnungen entsprechen diesen lokalen Namen ohne XML-Praefix. GetCapabilities bestaetigt Namen/Titel, aber nicht die konkreten GML-Geometrietypen oder Properties; dafuer sind DescribeFeatureType-Antworten erforderlich.

## 3. Objektarten laut AdV-Katalog (nicht DescribeFeatureType)

Referenz: AdV, Anwendungsschema 7.1.2 / aktueller ATKIS Basis-DLM-Katalog: https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html. Die folgenden Katalogangaben sind fachliche Schema-Referenz und keine konkrete XML-Schema-Antwort des Bayern-WFS.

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

## 6. Naechste DescribeFeatureType-Abfragen und offene Fragen

Die folgenden exakten TypeNames stammen aus GetCapabilities. Es sind DescribeFeatureType-Abfragen, keine GetFeature-Abfragen:

1. `typeNames=adv:AX_Strassenachse` - Geometrieelement, Attribute, IDs und ZUSO-Relation.
2. `typeNames=adv:AX_Fahrbahnachse` - Geometrieelement, Fahrtrichtungs-/Fahrstreifen-Properties und Relation.
3. `typeNames=adv:AX_Strasse` - ZUSO-Properties und Serialisierung der Teilobjekt-Relation.
4. `typeNames=adv:AX_Strassenverkehr` - Geometrieelement und Properties der moeglichen Strassenverkehrsflaeche.
5. `typeNames=adv:AX_Platz` - Geometrieelement und Platzattribute.
6. Optional: `typeNames=adv:AX_Fahrwegachse` fuer angrenzende befahrbare Wege.

Bei WFS 2.0.0 lautet der Parameter `typeNames`; den Prefix `adv` im Namespace-Kontext des Dienstes verwenden.



- Bestaetigt DescribeFeatureType fuer die vier angefragten Katalogobjekte, dass der Dienst dieselben Namen bereitstellt? Welche GML-Geometrietypen und konkreten Schema-Properties liefert er?
- Wie sind `istTeilVon` und die ZUSO-/REO-IDs genau in der Bayern-WFS-Antwort serialisiert?
- Welche BBOX-Parameter und Filter-Encoding-Varianten funktionieren praktisch, und welche Limits gelten fuer `count`/Paging?
- Welche FeatureTypes sind als kleinster Strassentest sinnvoll und welche Rueckgabegrenze/MaxFeatures erzwingt der Dienst?
- Welches lokale QGIS/GDAL-Paket soll reproduzierbar verwendet werden?
- Wie sieht eine konkrete GML-Antwort mit EPSG:25832-Achsenfolge aus und wie wird sie von GDAL interpretiert?

## Quellen und Pruefumfang

- Offizielle Bayern-Dienstbeschreibung: https://geodatenonline.bayern.de/geodatenonline/seiten/wfs_atkis (WFS-Version, Formate, CRS, Operationen, taegliche Aktualisierung, Lizenz; aufgerufen 2026-12-05).
- AdV ATKIS Basis-DLM Objektartenkatalog Version 7.1.2: https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html (fachliche Klassen und Attribute; kein Ersatz fuer WFS DescribeFeatureType).
- Basis-DLM Beziehung/Identifikatoren: https://sg.geodatenzentrum.de/web_public/gdz/dokumentation/deu/dlm1000.pdf.
- Lokale Werkzeugpruefung und fehlgeschlagener Endpunktabruf: 2026-12-05.
