# ATKIS GetFeature-Probe: `AX_Strassenachse`

**Aktueller Status: erfolgreicher GetFeature-Abruf und Instanzanalyse abgeschlossen.** V2 und V3 scheiterten wie unten historisch dokumentiert. Der anschliessende V3-Retry lieferte 127 echte `AX_Strassenachse`-Features; die vollstaendige Analyse steht in `docs/ATKIS_FIRST_FEATURE_ANALYSIS_V1.md`. AX_Strasse-Referenzen und Roblox-Import bleiben offen.

## Vorgesehene Anfrage

| Parameter | Wert |
| --- | --- |
| Dienst | `https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi` |
| Service / Version / Request | `WFS` / `2.0.0` / `GetFeature` |
| FeatureType | `adv:AX_Strassenachse` |
| `srsName` | `urn:ogc:def:crs:EPSG::25832` |
| BBOX | `684500,5535650,685200,5536350,urn:ogc:def:crs:EPSG::25832` |
| Umfang | 700 × 700 m |
| `count` | `500` |
| `outputFormat` | `application/gml+xml; version=3.2` |

Vollständige Anfrage-URL (Parameter URL-kodiert):

```text
https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi?service=WFS&version=2.0.0&request=GetFeature&typeNames=adv%3AAX_Strassenachse&srsName=urn%3Aogc%3Adef%3Acrs%3AEPSG%3A%3A25832&bbox=684500%2C5535650%2C685200%2C5536350%2Curn%3Aogc%3Adef%3Acrs%3AEPSG%3A%3A25832&count=500&outputFormat=application%2Fgml%2Bxml%3B%20version%3D3.2
```

## Abrufversuch und Antwort

- Lokaler Abrufversuch: **2026-12-05 16:40:04 +01:00**.
- Ergebnis: `Invoke-WebRequest` meldete `Die Verbindung mit dem Remoteserver kann nicht hergestellt werden.`
- HTTP-Status: nicht verfügbar; es wurde keine HTTP-Antwort empfangen.
- Content-Type und Antwortgröße: nicht verfügbar.
- XML-/WFS-Ausnahmeprüfung: nicht möglich, da kein Antwortinhalt empfangen wurde.
- Ein zusätzlicher Versuch über den verfügbaren Webzugriff meldete, dass die URL nicht zugänglich ist. Auch daraus liegt kein WFS-Antwortinhalt vor.
- Es wurde **keine** Rohantwort erzeugt. Der angeforderte Pfad `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832.gml` existiert daher nicht. Eine leere oder erfundene Datei würde keine unveränderte Serverantwort darstellen.

Somit sind `numberMatched`, `numberReturned`, die Anzahl der Features und ein Vergleich mit `count=500` unbekannt. Es wird keine Aussage getroffen, dass der Ausschnitt leer ist oder dass eine Anzahl dem Limit entspricht.

## Instanzanalyse

Keine GML-Instanzen erhalten. Folglich sind Geometrieelemente und Koordinatenrepräsentation/-reihenfolge, `gml:id`, `istTeilVon` samt vollständigen Referenzwerten, Fahrtrichtungswerte, Fahrstreifen-/Breitenwerte, `lebenszeitintervall` und `modellart` **nicht untersucht**. Ein repräsentatives Instanzbeispiel kann ohne Antwort nicht dokumentiert werden.

Die zuvor analysierten XSDs beschreiben mögliche Eigenschaften, belegen aber nicht, was dieser konkrete WFS-Aufruf serialisiert. Deshalb ist derzeit weder die Übereinstimmung der GML-Instanzen mit den XSDs prüfbar noch feststellbar, welche Identifikatoren für einen gezielten `AX_Strasse`-Abruf erforderlich wären. Es wurde keine `AX_Strasse`-Abfrage gestartet.

## Nächster Schritt

Den exakt angegebenen begrenzten Request aus einer Umgebung mit Zugriff auf den offiziellen WFS erneut ausführen. Die Antwortbytes unverändert am oben genannten Rohdatenpfad sichern, HTTP-Metadaten notieren und zuerst XML sowie mögliche WFS-Ausnahmeelemente prüfen. Erst bei gültiger FeatureCollection `numberMatched`/`numberReturned` mit den tatsächlich geparsten Mitgliedern vergleichen und danach die gelieferten Instanzen untersuchen. Vor Kenntnis der `istTeilVon`-Referenzserialisierung keine `AX_Strasse`-Abfrage durchführen.


## Nachtrag: tatsaechliche lokale Serverantwort

Die zuvor beschriebene Verbindungsstoerung war ein eigener Abrufversuch aus der damaligen Laufzeit. Bei der spaeteren Pruefung der inzwischen lokal vorliegenden Dateien wurde ein weiterer Abruf vom **2026-12-05 16:53:24 UTC** gefunden. Rohantwort und Headerdatei blieben unveraendert.
Die beiden zeitgestempelten Dateien unten sind die gespeicherten Belege dieses Abrufs. Der zunaechst vorgesehene unversionierte Dateiname `probe_AX_Strassenachse_zoh-hbf_epsg25832.gml` liegt weiterhin nicht vor.

| Beleg | Befund |
| --- | --- |
| `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_165324.response.xml` | 698 Bytes; XML parsebar; Root `{http://www.opengis.net/ows/1.1}ExceptionReport`; Version `2.0.0` |
| `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_165324.headers.txt` | `HTTP/1.1 200`; `Content-Type: text/xml; charset=utf-8`; `Content-Length: 698`, passend zur lokalen Antwortgroesse |

Die Antwort enthaelt ein OWS-1.1-Element `Exception` mit `exceptionCode="InvalidParameterValue"` und `locator="FILTER"`. `ExceptionText` lautet:

```text
Request rejected due to errors.
InternalExceptionCode: iiOperationParsingFailed.
Reason:
Error in filter expression: Prefix 'adv' in qname 'adv:position' is unknown (FeatureTypeContext: adv:AX_Strassenachse).
```

### Diagnose und Sicherheit der Aussage

- **Bestaetigt:** Der Server hat eine WFS/OWS-Fehlermeldung im XML-Body geliefert. Es handelt sich nicht um eine leere FeatureCollection.
- **Bestaetigt:** Die Antwort ist vollstaendig gemaess gespeicherter Headerlaenge (698 Bytes), syntaktisch parsebares XML und enthaelt einen konkreten Filter-Parsingfehler. HTTP 200 bedeutet hier nicht, dass die Operation erfolgreich war.
- **Fehlerursache auf Anfrageebene:** Der vom Server geparste `FILTER` referenziert `adv:position`, aber der Prefix `adv` ist im Kontext dieses Filterausdrucks unbekannt. Die gespeicherten Belege enthalten Antwort-Header und Antwort-Body, jedoch **nicht** die tatsaechlich gesendete Request-URL bzw. den Request-Body. Daher laesst sich nicht belegen, wie dieser Filter erzeugt wurde oder ob er im Client-Skript zusaetzlich zur dokumentierten BBOX-Anfrage angefuegt wurde. BBOX-, Typnamen- und Ausgabeparameter lassen sich anhand dieser Dateien nicht auf Korrektheit pruefen.
- **XML-Pruefungsskript:** Die Meldung `Keine gueltige FeatureCollection` ist als Klassifikation des Resultats zutreffend, aber zu allgemein, falls sie den bereits vorhandenen ExceptionReport nicht als WFS-Fehler ausgewiesen hat. Die XML-Antwort selbst ist nicht fehlerhaft oder unvollstaendig; der Dienst meldet einen abgelehnten Filter. Der genaue Skriptpfad bzw. die Parserlogik ist in den gespeicherten Abrufbelegen nicht enthalten und wurde damit nicht geprueft.

Es liegen weiterhin **keine Features** vor. `numberMatched`, `numberReturned`, Geometrien, IDs, `istTeilVon` und weitere Instanzattribute sind nicht verfuegbar. Die XSD-Konformitaet von Instanzen ist somit ungeprueft; ein gezielter Abruf der referenzierten `AX_Strasse`-Objekte ist auf Basis dieser Antwort nicht moeglich.

### Naechster technischer Schritt

Vor einem erneuten Request das lokale Abrufskript und dessen tatsaechlich gesendete URL/Parameter bzw. POST-Body pruefen und zusammen mit Zeitstempel sichern. Den unnoetigen oder fehlerhaft namespace-qualifizierten `FILTER` korrigieren bzw. fuer den vorgesehenen BBOX-Test weglassen. Die Fehlerbehandlung sollte OWS-`ExceptionReport` vor der `FeatureCollection`-Pruefung erkennen und `exceptionCode`, `locator` und `ExceptionText` ausgeben. Erst ein neuer, erfolgreicher Abruf mit parsebarer FeatureCollection und gepruefter Featureanzahl gilt als erfolgreicher Feature-Test.


## Zweiter V2-Abruf und Namespace-Diagnose

### Gespeicherte Request-Belege

Der Abruf vom **2026-12-05 22:45:51 +01:00** ist durch diese drei lokalen Dateien belegt:

- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_224551_421_7a01fbfb723149bf81be9326c501b1d6.request.txt`
- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_224551_421_7a01fbfb723149bf81be9326c501b1d6.headers.txt`
- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_224551_421_7a01fbfb723149bf81be9326c501b1d6.response.xml`

Die Request-Datei bestaetigt `GET`, keinen Request-Body und eine URL mit `SERVICE`, `VERSION`, `REQUEST`, `TYPENAMES`, `COUNT`, `SRSNAME`, `BBOX` und `OUTPUTFORMAT`. Die tatsaechliche URL enthaelt weder `FILTER` noch `NAMESPACES`. Der `TYPENAMES`-Wert war `adv:AX_Strassenachse`; BBOX, CRS, count=500 und GML-3.2-Ausgabeformat entsprachen dem vorbereiteten Probeabruf.

Die Headerdatei bestaetigt HTTP 200, `Content-Type: text/xml; charset=utf-8` und `Content-Length: 698`. Die 698-Byte-Antwort ist parsebares XML mit Root `{http://www.opengis.net/ows/1.1}ExceptionReport`. Sie meldet erneut `exceptionCode="InvalidParameterValue"`, `locator="FILTER"` und: `Prefix 'adv' in qname 'adv:position' is unknown (FeatureTypeContext: adv:AX_Strassenachse).` Die Antwortbytes sind SHA-256-identisch mit der zuvor gespeicherten Exception-Antwort vom 16:53:24 UTC. Es wurden weiterhin keine Features geliefert.

**Damit ist belegt:** Der WFS meldete den FILTER-Fehler, obwohl der Client keinen `FILTER`-Parameter gesendet hat. Die BBOX-Verarbeitung scheint serverseitig einen Filterpfad zu verwenden; das ist eine technische Schlussfolgerung aus `locator="FILTER"`, keine separat beobachtete Server-Implementierung.

### Namespace-Befund und offene Standardpruefung

Die sechs lokalen XSD-Dateien und `docs/source/atkis/GetCapabilities.xml` binden `adv` an exakt `http://www.adv-online.de/namespaces/adv/gid/7.1`. Alle sechs XSDs haben diese URI als `targetNamespace`. Die Capabilities weisen `adv:AX_Strassenachse` als FeatureType aus. V2 enthielt keine `NAMESPACES`-Zuordnung.

Das Fehlen von `NAMESPACES` ist derzeit die **fuehrende, aber unbestaetigte Erklaerung**: Der Server verarbeitet die BBOX offenbar ueber einen Filter, dessen Property-Referenz `adv:position` den Prefix nicht aufloesen kann; V2 uebermittelte keine KVP-Namespace-Zuordnung. Die URI selbst ist durch die lokalen Schemata bestaetigt. Erst ein V3-Ergebnis kann zeigen, ob diese Zuordnung den Fehler beseitigt.

Der angegebene OGC-WFS-2.0-Standard (Abschnitt 6.3 und 7.6.6, `https://docs.ogc.org/is/09-025r2/09-025r2.html`) wurde in diesem Arbeitsschritt **nicht online abgerufen**, weil keine Netzwerkaufrufe erlaubt waren. Eine lokale Kopie der Standarddatei liegt im Repository nicht vor. Die Normative Aussage zu diesen Abschnitten bleibt daher hier ungeprueft; V3 setzt die vom Projekt vorgegebene `NAMESPACES`-KVP-Syntax als gezielten Test ein.

### V3-Ausfuehrung und Retry-Vorbereitung

Der V3-Abruf vom **2026-12-05 22:57:02 +01:00** ist durch diese drei lokalen Dateien belegt:

- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_225702_045_539591e013a84f24bbb5049edcf3045a.request.txt`
- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_225702_045_539591e013a84f24bbb5049edcf3045a.headers.txt`
- `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_225702_045_539591e013a84f24bbb5049edcf3045a.response.xml`

Der gespeicherte Request bestaetigt GET ohne Body. Er enthaelt `NAMESPACES=xmlns(adv,http://www.adv-online.de/namespaces/adv/gid/7.1)`; der Wert ist in der URL percent-encoded. Es wurde kein `FILTER` gesendet. Typename, BBOX, CRS, count=500 und GML-Ausgabeformat entsprechen V2.

Die Headerdatei bestaetigt HTTP 200, `Content-Type: application/vnd.ogc.se_xml` und `Content-Length: 416`, passend zur Groesse der gespeicherten Antwort. Das XML-Root ist `ServiceExceptionReport` (Version `1.1.0`); enthalten ist `ServiceException code="iiServerError"` mit folgendem Meldungstext:

```text
An error occured connecting to the requested service or the service is not responding. Please try again in a few minutes.
```

Dies ist eine andere Antwort als der V2-OWS-ExceptionReport. Laut Antwort konnte der angeforderte Dienst nicht erreicht werden oder antwortete nicht. Dieser Befund ist **kein erneuter FILTER- oder Namespace-Fehler**. Ob `NAMESPACES` den vorherigen FILTER-Fehler beseitigt haette, bleibt ungekl?rt, weil der V3-Request mit einem Backendfehler endete. Es wurden keine Feature-Instanzen geliefert; der GetFeature-Meilenstein bleibt offen.

### Retry-Skript und historischer Status

Zum damaligen Zeitpunkt war das Retry-Skript vorbereitet; anschliessend wurde es manuell ausgefuehrt und lieferte die oben im aktuellen Status beschriebene erfolgreiche FeatureCollection. `docs/source/atkis/getfeature/Get-AtkisStrassenachseProbeV3Retry.ps1` basiert vollstaendig auf V3 und behaelt dessen Request-Parameter unveraendert. Die Belegspeicherung fuer Request, Header und rohe XML-Antwort bleibt getrennt und verwendet timestamp-/GUID-basierte neue Dateinamen mit `CreateNew`.

Die Fehlerauswertung erkennt weiterhin OWS-`ExceptionReport` und erkennt zusaetzlich ein `ServiceExceptionReport`; fuer jedes `ServiceException` gibt sie `code` und den vollstaendigen `InnerText` aus. Zum XML-Lesen setzt sie `XmlReaderSettings.DtdProcessing` auf `Ignore` und `XmlResolver` auf `null`, damit externe DOCTYPE-Definitionen nicht aufgeloest werden. Als erfolgreicher Abruf gilt ausschliesslich HTTP 2xx mit Root `{http://www.opengis.net/wfs/2.0}FeatureCollection`. Diese Aussagen beschreiben den damaligen Stand vor dem spaeter dokumentierten Retry und sind durch den folgenden Abschnitt ueberholt.


## Erfolgreicher V3-Retry und Instanzanalyse

Der V3-Retry vom **2026-12-05 23:05:19 +01:00** ist durch die Request-, Header- und Antwortdateien mit dem Stamm `probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f` belegt. Der Request war GET, WFS 2.0.0, BBOX-only ohne FILTER, mit expliziter URL-kodierter `NAMESPACES`-Zuordnung. HTTP 200 und `Content-Type: application/gml+xml;version=3.2.1;charset=utf-8`; das XML-Root ist `wfs:FeatureCollection`.

- **FeatureCollection erfolgreich erhalten: ERLEDIGT.** `numberReturned=127`, 127 `wfs:member`; `numberMatched=unknown`.
- **Tatsaechliche Instanzen analysiert: ERLEDIGT.** XML wohlgeformt; Geometrien, IDs, Referenzen, optionale Attribute und lokaler XSD-Abgleich sind im Analysebericht dokumentiert. Eine vollstaendige XSD-Validierung war mangels lokaler Abhaengigkeiten nicht moeglich.
- **AX_Strasse-Referenzen aufgeloest: OFFEN.** 127 Links enthalten 47 unterschiedliche `xlink:href`-URNs. Zieltypen sind noch nicht bestaetigt.
- **Geodaten nach Roblox importiert: OFFEN / nicht erfolgt.**

Die unveraenderte Rohantwort liegt unter `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f.response.xml`. Details und die vollstaendige Liste der 47 Referenzen: `docs/ATKIS_FIRST_FEATURE_ANALYSIS_V1.md`. Naechster manueller Schritt ist ein gezielter `adv:AX_Strasse`-ResourceId-Test mit genau einer beobachteten URN (`urn:adv:oid:DEBYBDLMIR0000FL`), um die Aufloesung zu bestaetigen; erst danach die restlichen 46 IDs abrufen. Der Request wurde konzeptionell vorbereitet, aber nicht ausgefuehrt.
