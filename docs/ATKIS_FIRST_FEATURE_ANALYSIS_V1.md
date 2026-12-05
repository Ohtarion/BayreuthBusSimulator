# ATKIS First Feature Analysis: AX_Strassenachse

## Quelle und Abruf

- Quelle: offizieller ATKIS Basis-DLM WFS, `https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi`.
- Unveraenderte Rohantwort: `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f.response.xml`.
- Zugehoerige Request- und Headerbelege haben denselben Dateistamm und die Endungen `.request.txt` bzw. `.headers.txt`.
- Request-Zeit laut Beleg: `2026-12-05T23:05:19.7156512+01:00`; HTTP-Date-Header: `2026-12-05 22:05:20 GMT`; FeatureCollection-`timeStamp`: `2026-12-05T23:05:20.109+01:00`.
- Request: `GET`, WFS `2.0.0`, `GetFeature`, `TYPENAMES=adv:AX_Strassenachse`, `NAMESPACES=xmlns(adv,http://www.adv-online.de/namespaces/adv/gid/7.1)`, `COUNT=500`, `SRSNAME=urn:ogc:def:crs:EPSG::25832`, `OUTPUTFORMAT=application/gml+xml; version=3.2`.
- BBOX: `684500,5535650,685200,5536350,urn:ogc:def:crs:EPSG::25832` (700 x 700 m).
- Request war BBOX-only: kein clientseitiger `FILTER`, kein Request-Body.
- HTTP 200; `Content-Type: application/gml+xml;version=3.2.1;charset=utf-8`; Antwort-Header nutzte chunked transfer encoding.

## FeatureCollection

- XML-Parser: Python `xml.etree.ElementTree`; gesamte Rohdatei liess sich parsebar einlesen (wohlgeformtes XML).
- Root: `{http://www.opengis.net/wfs/2.0}FeatureCollection`.
- Root-Namespaces: WFS `http://www.opengis.net/wfs/2.0`; default/Feature-Namespace `http://www.adv-online.de/namespaces/adv/gid/7.1`; GML `http://www.opengis.net/gml/3.2`; XLink `http://www.w3.org/1999/xlink`; XSI `http://www.w3.org/2001/XMLSchema-instance`.
- `timeStamp`: `2026-12-05T23:05:20.109+01:00`.
- `numberReturned=127`; `numberMatched=unknown`. Daher ist nur die Rueckgabezahl gesichert; die Gesamtzahl passender WFS-Objekte ist unbekannt. `COUNT=500` ist hier nur das gesetzte Limit.
- Es gibt genau 127 `wfs:member`; jeder enthaelt genau ein `adv:AX_Strassenachse`-Feature (Namespace entsprechend der Default-Deklaration).
- `boundedBy`: `gml:Envelope`, `srsName=urn:ogc:def:crs:EPSG::25832`, `srsDimension=2`; `lowerCorner=684300.81 5535525.26`, `upperCorner=685241.26 5536447.57`.
- Die Gesamtgeometrie-Ausdehnung reicht ueber die angefragte BBOX hinaus. Das ist mit vollstaendig ausgegebenen Features vereinbar; die Linien wurden nicht auf die BBOX zugeschnitten.

## Identitaet und Provenienz

- `gml:id`: 127 vorhanden, 127 eindeutig.
- `gml:identifier`: 127 vorhanden. Jeder Wert ist `urn:adv:oid:` gefolgt von genau dem zugehoerigen `gml:id` (127/127 Suffix-Matches); `codeSpace` ist jeweils `http://www.adv-online.de/`.
- Beispiel: `gml:id=DEBYBDLMIR0001nO`; `gml:identifier=urn:adv:oid:DEBYBDLMIR0001nO`.
- `quellobjektID`: in keinem der 127 Features vorhanden (0 vorhanden, 127 fehlend). Das optionale Fehlen wird nicht als leerer Ersatzwert interpretiert.

## Geometrie

- `position`: genau 127 (ein Element je Feature).
- Konkreter GML-Geometrietyp: 127 `gml:LineString`; je Geometrie ein `gml:posList`.
- Alle 127 Geometrien tragen `srsName=urn:ogc:def:crs:EPSG::25832` und `srsDimension=2`. Damit liegen alle gelieferten Geometrien laut ihren Instanzattributen in EPSG:25832.
- Koordinatenfolge: je Tupel zwei Werte. Die Wertebereiche entsprechen Easting zuerst und Northing danach: Easting 684300.81 bis 685241.26; Northing 5535525.26 bis 5536447.57.
- Summe: 651 Koordinatenpaare. Paare je Feature: 2: 26 Features; 3: 28; 4: 17; 5: 9; 6: 12; 7: 16; 8: 4; 9: 2; 10: 2; 11: 2; 12: 3; 13: 3; 15: 1; 16: 1; 20: 1.
- Pruefung der `posList`-Werte: alle numerisch; kein unvollstaendiges 2D-Tupel; keine `count`-Angabe an `posList`, die zu pruefen waere; kein Feature ohne `position`.

## Beziehungen: `istTeilVon`

- 127 `istTeilVon`-Elemente: genau eines je Feature.
- Alle 127 sind als `xlink:href` serialisiert; keine Inline-Zielobjekte oder andere Referenzformen beobachtet.
- Es gibt 47 unterschiedliche Referenzziele. Alle sind case-sensitive Werte im Format `urn:adv:oid:DEBYBDLMIR...`. Die URN benennt eine Objekt-ID, aber enthaelt selbst keinen AX-Objekttyp.
- Kein Referenzziel stimmt mit einer der 127 in diesem Abruf enthaltenen Achsen-`gml:id`- oder `gml:identifier`-Werte ueberein.
- Fachlich beschreibt das Schema-/Objektmodell `istTeilVon` als Zugehoerigkeit eines REO zu einem uebergeordneten Objekt; `AX_Strasse` ist der erwartete ZUSO-Kandidat. Die konkreten URNs allein beweisen den Zieltyp jedoch nicht. Erst ein gezielter Abruf und Abgleich bestaetigt, ob alle Ziele `AX_Strasse` sind.

Alle 47 unterschiedlichen Referenz-URNs (vollstaendig und unveraendert aus `xlink:href`):

- `urn:adv:oid:DEBYBDLMIR0000FL`
- `urn:adv:oid:DEBYBDLMIR0000NX`
- `urn:adv:oid:DEBYBDLMIR0000Nb`
- `urn:adv:oid:DEBYBDLMIR0000Ng`
- `urn:adv:oid:DEBYBDLMIR0000Ni`
- `urn:adv:oid:DEBYBDLMIR0000OK`
- `urn:adv:oid:DEBYBDLMIR0000RA`
- `urn:adv:oid:DEBYBDLMIR0000RT`
- `urn:adv:oid:DEBYBDLMIR0000Rh`
- `urn:adv:oid:DEBYBDLMIR0000SV`
- `urn:adv:oid:DEBYBDLMIR0000WH`
- `urn:adv:oid:DEBYBDLMIR0000XA`
- `urn:adv:oid:DEBYBDLMIR0000XB`
- `urn:adv:oid:DEBYBDLMIR0000XC`
- `urn:adv:oid:DEBYBDLMIR0000XX`
- `urn:adv:oid:DEBYBDLMIR0000YF`
- `urn:adv:oid:DEBYBDLMIR0000ZJ`
- `urn:adv:oid:DEBYBDLMIR0000aN`
- `urn:adv:oid:DEBYBDLMIR0000cY`
- `urn:adv:oid:DEBYBDLMIR0000dk`
- `urn:adv:oid:DEBYBDLMIR0000dl`
- `urn:adv:oid:DEBYBDLMIR0000mn`
- `urn:adv:oid:DEBYBDLMIR0000n1`
- `urn:adv:oid:DEBYBDLMIR0000n7`
- `urn:adv:oid:DEBYBDLMIR0006bI`
- `urn:adv:oid:DEBYBDLMIR0006bf`
- `urn:adv:oid:DEBYBDLMIR0006bk`
- `urn:adv:oid:DEBYBDLMIR0006br`
- `urn:adv:oid:DEBYBDLMIR0006d1`
- `urn:adv:oid:DEBYBDLMIR0007gG`
- `urn:adv:oid:DEBYBDLMIR0008XW`
- `urn:adv:oid:DEBYBDLMIR0008Xb`
- `urn:adv:oid:DEBYBDLMIR0008kh`
- `urn:adv:oid:DEBYBDLMIR0008kl`
- `urn:adv:oid:DEBYBDLMIR0008kn`
- `urn:adv:oid:DEBYBDLMIR0008kp`
- `urn:adv:oid:DEBYBDLMIR0008ks`
- `urn:adv:oid:DEBYBDLMIR0008kt`
- `urn:adv:oid:DEBYBDLMIR0008s6`
- `urn:adv:oid:DEBYBDLMIR0008sB`
- `urn:adv:oid:DEBYBDLMIR0008sK`
- `urn:adv:oid:DEBYBDLMIR0008sL`
- `urn:adv:oid:DEBYBDLMIR0008sV`
- `urn:adv:oid:DEBYBDLMIR0008si`
- `urn:adv:oid:DEBYBDLMIR0008sm`
- `urn:adv:oid:DEBYBDLMIR0008sn`
- `urn:adv:oid:DEBYBDLMIR0009LT`

## Optionale Strassenattribute

Die Zaehler beziehen sich auf 127 Features. Fehlende Properties bleiben **unbekannt** und werden nicht als `false` oder `0` interpretiert. Wertverteilungen zaehlen Instanzvorkommen.

| Property | Vorhanden | Fehlend | Gelieferte Werte |
| --- | ---: | ---: | --- |
| `fahrtrichtung` | 127 | 0 | `false`: 110; `true`: 17 |
| `anzahlDerFahrstreifen` | 111 | 16 | `1`: 16; `2`: 83; `4`: 12 |
| `breiteDerFahrbahn` | 74 | 53 | `3.0`: 3; `3.5`: 4; `4.0`: 3; `5.0`: 8; `6.0`: 23; `6.5`: 13; `7.5`: 7; `12.0`: 1; `14.0`: 12. Einheit bei allen 74 Werten: `uom="m"`. |
| `besondereVerkehrsbedeutung` | 111 | 16 | `1000`: 13; `1003`: 21; `2001`: 7; `2002`: 70 |
| `besondereFahrstreifen` | 18 | 109 | `1000`: 18 |
| `zustand` | 0 | 127 | keine Instanzwerte |
| `funktion` | 16 | 111 | `1808`: 16 |
| `oberflaechenmaterial` | 0 | 127 | keine Instanzwerte |

## Abgleich mit lokalen XSDs

Lokale Referenzdokumentation: `docs/ATKIS_ROAD_SCHEMA_ANALYSIS_V1.md`. Relevante Dateien: `adv_AX_Strassenachse.xsd`, `adv_AX_Fahrbahnachse.xsd`, `adv_AX_Strasse.xsd`; die weiteren vier Objekt-XSDs wurden ebenfalls als XML geprueft. Alle sechs haben `targetNamespace=http://www.adv-online.de/namespaces/adv/gid/7.1`.

**Durch lokales XSD/Schemaanalyse bestaetigt:**

- `AX_Strassenachse` substituiert `TA_CurveComponent`; `position` ist ueber den Basistyp als `gml:CurvePropertyType` vorgesehen.
- `gml:id` stammt aus der GML-Feature-Hierarchie; `gml:identifier` und `quellobjektID` sind nicht als gleichbedeutende IDs zu behandeln.
- `istTeilVon` ist eine optionale Mehrfachreferenz des Objekt-Basistyps vom Typ `gml:ReferenceType`.
- Die acht untersuchten Strassenattribute sind im Schema optional; `breiteDerFahrbahn` ist ein GML-Laengenmass.
- Die XSD-Analyse erwartet bei `fahrtrichtung` einen booleschen Wert, Fahrstreifen-/Breitenwerte und die genannten Codeattribute. Im Abruf gelieferte Werte passen zu den in der lokalen Schemaanalyse dokumentierten Typen/Codes.

**In den tatsaechlichen Instanzen bestaetigt:**

- `position` wurde als `gml:LineString` mit `gml:posList` serialisiert, obwohl das Schema nur den abstrakteren Property-Typ vorgibt.
- Die Relation wurde konkret als `xlink:href` auf eine `urn:adv:oid:...` serialisiert.
- Alle vorhandenen Fahrtrichtungswerte sind `true`/`false`; alle 74 Breitenwerte tragen Meter-UOM.
- `zustand` und `oberflaechenmaterial` fehlen in diesem Ausschnitt vollstaendig; das ist bei optionalen Properties zulaessig und sagt nichts ueber andere Gebiete aus.

**Validierungsumfang:** Die vollstaendige Rohdatei ist wohlgeformtes XML und wurde mit `ElementTree` eingelesen. Eine vollstaendige XSD-Validierung war lokal nicht moeglich: `lxml` und `xmlschema` sind im aktiven Python nicht installiert; im Repository liegen nur die sechs Objekt-XSDs, aber nicht deren extern importierte GML-3.2.1-Schemas bzw. die vollstaendige WFS-2.0-, ISO-GCO/GMD- und ADV-AAA-Fachschema-Abhaengigkeit. Die `xsi:schemaLocation`-Angaben der Antwort verweisen fuer diese Schemas auf externe URLs; diese wurden nicht abgerufen. Es wird deshalb keine vollstaendige XSD-Konformitaet behauptet. Die Property-/Werttypen wurden anhand lokaler XSDs und Schemaanalyse strukturell abgeglichen.

## Naechster gezielter Abruf: referenzierte AX_Strasse

### GetFeature-ResourceId-Probe vorbereitet (damaliger Stand)

Die lokale `docs/source/atkis/GetCapabilities.xml` bestaetigt den FeatureType `adv:AX_Strasse` und unter `fes:Id_Capabilities` den Eintrag `<fes:ResourceIdentifier name="fes:ResourceId"/>`. Damit ist die ResourceId-Filterfaehigkeit des Dienstes dokumentiert. Die lokale Capabilities-Datei belegt jedoch nicht, wie der Dienst die konkrete ID-Serialisierung praktisch aufloest. Die vom Projekt vorgegebenen WFS-/FES-2.0-KVP-Regeln verwenden dafuer den Parameter `RESOURCEID`; die einschlaegigen Standardseiten wurden in diesem netzwerkfreien Schritt nicht erneut abgerufen.

Das konkrete Identitaetsbeispiel aus den Achsen zeigt, warum drei Werte getrennt zu behandeln sind: `gml:id="DEBYBDLMIR0001nO"` ist die GML/WFS-Ressourcen-ID, `gml:identifier="urn:adv:oid:DEBYBDLMIR0001nO"` der zusaetzliche Objektidentifikator und `istTeilVon/@xlink:href="urn:adv:oid:DEBYBDLMIR0000FL"` die Referenz auf das Elternobjekt. Der erste experimentelle KVP-Wert ist deshalb das aus der Referenz abgeleitete ID-Kuerzel `DEBYBDLMIR0000FL` als `RESOURCEID`, nicht die vollstaendige URN. Diese Ableitung ist eine zu testende Hypothese, noch kein bestaetigtes Mapping.

Das vollstaendige Skript `docs/source/atkis/getfeature/Get-AtkisAxStrasseResourceIdProbeV1.ps1` war zu diesem damaligen Stand vorbereitet und noch nicht ausgefuehrt; der spaetere tatsaechliche Abruf folgt im naechsten Abschnitt. setzt `SERVICE=WFS`, `VERSION=2.0.0`, `REQUEST=GetFeature`, `TYPENAMES=adv:AX_Strasse`, explizites `NAMESPACES`, `RESOURCEID=DEBYBDLMIR0000FL` und `COUNT=1`. Es sendet weder BBOX noch FILTER. Der Request wird als GET mit URL-kodierten KVP-Werten erzeugt. Requestbeleg, HTTP-Header und rohe XML-Antwort werden getrennt mit neuem Zeitstempel/GUID und ohne Ueberschreiben gespeichert; die Rohantwort erhaelt zunaechst `.response.xml`. Nur eine echte WFS-2.0-FeatureCollection wird als erfolgreicher Abruf akzeptiert.

Nach einem manuellen Lauf sind tatsaechliche `numberReturned`, `numberMatched`, `wfs:member`-Anzahl, Featuretypen, `gml:id`, `gml:identifier`, `name`, `widmung` und `strassenschluessel` zu vergleichen. Nur wenn `gml:id` exakt `DEBYBDLMIR0000FL` und `gml:identifier` exakt `urn:adv:oid:DEBYBDLMIR0000FL` zurueckliefern, ist diese einzelne Zuordnung bestaetigt. Bei leerem Ergebnis oder anderer Identitaet bleibt sie unbestaetigt und wird entsprechend dokumentiert. Danach koennen die uebrigen 46 Referenzen einzeln oder gebuendelt getestet werden. Keine Zuordnung anhand von Namen oder raeumlicher Naehe. Der Probeabruf wurde nicht ausgefuehrt.

## Offene Punkte nach den lokalen Proben

- Eine von 47 `istTeilVon`-Referenzen ist durch den spaeteren gezielten Abruf bestaetigt; die uebrigen 46 Zielobjekte bleiben unaufgeloest.
- `numberMatched=unknown` erlaubt keine Aussage ueber die Gesamtzahl passender Achsen oder Paging-/Vollstaendigkeit des WFS-Ausschnitts.
- Vollstaendige XSD-Validierung sowie Synchronisierung und sichtbare Laufzeitpruefung der importierten Preview in Roblox Studio bleiben offen.


## Aufloesung der ersten `istTeilVon`-Referenz

Ein spaeterer lokaler Abruf liegt mit Request-/Header-/Antwortbelegen unter dem Stamm `docs/source/atkis/getfeature/probe_AX_Strasse_ResourceId_20261205_233254_799_16a68db3146c4828a8d03995ffcd5029`. Der gespeicherte GET-Request wurde lokal um `2026-12-05T23:32:54.8040748+01:00` erstellt; die FeatureCollection traegt `timeStamp=2026-12-05T23:32:55.040+01:00`. Er verwendete `TYPENAMES=adv:AX_Strasse`, explizites `NAMESPACES`, `RESOURCEID=DEBYBDLMIR0000FL` und `COUNT=1`, ohne BBOX und ohne FILTER. Header belegen HTTP 200 und `Content-Type: application/gml+xml;version=3.2.1;charset=utf-8`; das Antwort-Root ist eine WFS 2.0 `FeatureCollection` mit einem `wfs:member`, `numberReturned=1` und `numberMatched=unknown`.

Der tatsaechliche Featuretyp ist `adv:AX_Strasse`. Seine Identitaet stimmt exakt mit genau einem Referenzziel ueberein: `gml:id=DEBYBDLMIR0000FL` und `gml:identifier=urn:adv:oid:DEBYBDLMIR0000FL`, entsprechend `istTeilVon/@xlink:href=urn:adv:oid:DEBYBDLMIR0000FL` aus dem Achsendatensatz. Damit ist das Mapping fuer **diese eine** Referenz bestaetigt. Das AX_Strasse-Feature enthaelt `widmung=1307`; `name` und `strassenschluessel` fehlen. `bestehtAus/@xlink:href` verweist auf `urn:adv:oid:DEBYBDLMIR0002UW`. Es werden daraus keine fehlenden Namen oder Schluessel abgeleitet. Die uebrigen 46 Referenzziele sind weiterhin offen; es wurden hier keine weiteren WFS-Abfragen ausgefuehrt.

## Lokaler ATKIS-Geometrieimport und Roblox-Vorschau

Der lokale Konverter `tools/import_atkis_road_axes.py` liest ausschliesslich die oben genannte rohe Strassenachsen-GML und erzeugt `src/shared/Data/ATKISRoadAxesData.lua`. Die Vorschau liegt in `src/server/Map/RoadAxisPreview.server.lua`; sie nutzt `WorldConfig`, berechnet bei Laufzeit die Mitte der tatsaechlichen Koordinatenausdehnung als temporaeren lokalen Ursprung und stellt jede aufeinanderfolgende Koordinatenverbindung als Debug-Part dar. Es wird kein geografischer Ursprung in `WorldConfig` gesetzt. Details, Tests und offene Roblox-Studio-Pruefung sind in `docs/ATKIS_ROAD_AXES_IMPORT_V1.md` dokumentiert.
