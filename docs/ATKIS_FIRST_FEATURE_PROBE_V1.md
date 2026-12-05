# ATKIS GetFeature-Probe: `AX_Strassenachse`

**Status: nicht ausgeführt – der WFS war aus der verfügbaren Laufzeit nicht erreichbar.**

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
