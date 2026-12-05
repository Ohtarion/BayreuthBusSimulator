# ATKIS-Road-Axes-Import und Debug-Vorschau V1

## Quelle und Umfang

- Unveraenderte Eingabedatei: `docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f.response.xml`.
- Dienst-/Featuretyp: ATKIS Basis-DLM WFS, `adv:AX_Strassenachse`; Antwortzeitstempel `2026-12-05T23:05:20.109+01:00`.
- Lizenz/Attribution in den generierten Daten: Bayerische Vermessungsverwaltung, CC BY 4.0.
- Projektionssystem: EPSG:25832; Easting/Northing in Metern. Die Koordinaten wurden nicht transformiert.
- Importiert: **127 Features**, **127 eindeutige `gml:id`**, **651 vollstaendige 2D-Koordinatenpaare**.
- Alle 127 Geometrien wurden als `gml:LineString` mit `srsName=urn:ogc:def:crs:EPSG::25832` und `srsDimension=2` geprueft. Jede Ordinate ist numerisch; kein unvollstaendiges Paar gefunden.
- Der Konverter bewahrt die urspruenglichen Dezimaltoken der `gml:posList` exakt in den erzeugten numerischen Luau-Literalen. Die rohe GML-Eingabe wurde nicht veraendert.

## Erzeugte Dateien

- `tools/import_atkis_road_axes.py` - wiederholbarer Standardbibliothek-Konverter. Standardaufruf: `python tools/import_atkis_road_axes.py`; optional `--source` und `--output`.
- `src/shared/Data/ATKISRoadAxesData.lua` - direkt als Roblox ModuleScript nutzbare Tabelle mit Quellen-/Lizenzmetadaten, EPSG, Feature-ID, Objektidentifikator, Koordinaten, vorhandenen Strassenattributen und `istTeilVon`-Referenzen.
- `src/server/Map/RoadAxisPreview.server.lua` - serverseitige, temporaere Mittellinien-Preview aus dem Shared-Datenmodul und `WorldConfig`.
- `src/server/Map/RoadSurfacePreview.server.lua` - neue, noch nicht in Roblox Studio getestete Asphalt- und Breitenvorschau fuer Features mit belegter Fahrbahnbreite.

Nur tatsaechlich gelieferte optionale Werte werden ausgegeben; fehlende Eigenschaften werden nicht mit `false` oder `0` aufgefuellt. In diesem Ausschnitt sind vorhanden: `fahrtrichtung` 127, `anzahlDerFahrstreifen` 111, `breiteDerFahrbahn` 74, `besondereVerkehrsbedeutung` 111, `besondereFahrstreifen` 18, `funktion` 16, `zustand` 0 und `oberflaechenmaterial` 0. Die vorhandenen 127 `istTeilVon`-Referenzen bleiben als URNs erhalten. Strassennamen werden nicht erfunden.

## Umrechnung und temporaerer Preview-Ursprung

- Die Preview verwendet `WorldConfig.StudsPerMeter` (`1 / 0.28`): `X = (Easting - originEasting) * StudsPerMeter`, `Z = -(Northing - originNorthing) * StudsPerMeter`.
- Mittelpunkt der tatsaechlichen importierten Koordinatenausdehnung (nur lokaler Debug-Ursprung): Easting **684771.035 m**, Northing **5535986.415 m**. Der Mittelpunkt wurde aus min/max aller 651 Paare berechnet.
- Die Achsen-Preview hebt Mittellinien auf `Y=0.19` Studs; bei 0.12 Studs Linienstaerke liegt deren Unterseite knapp ueber der Asphaltoberkante `Y=0.11`. Das ist nur ein Darstellungsversatz, keine Hoehenmessung.
- `WorldConfig` erhaelt keinen geografischen Ursprung. Die Achsen-Preview ist eine Debug-Mittellinie. Der neue Oberflaechengenerator nutzt ausschliesslich gelieferte Breiten und bleibt bis zum Roblox-Studio-Test UNGETESTET.
- Die 651 Paare ergeben 524 aufeinanderfolgende Verbindungspart-Segmente. Jede Verbindung wird als schmaler Part im Workspace-Ordner `ATKISRoadAxisPreview` abgelegt. Parts sind anchored und haben `CanCollide`, `CanTouch` und `CanQuery` auf `false`.

## Ausgefuehrte Pruefungen

| Pruefung | Ergebnis |
| --- | --- |
| Python-Konverter gegen lokale Rohantwort ausgefuehrt | BESTANDEN; 127 Features eingelesen |
| Eindeutigkeit der Feature-IDs | BESTANDEN; 127 von 127 eindeutig |
| Koordinaten | BESTANDEN; 651 numerische, vollstaendige 2D-Paare |
| Vergleich erzeugter Luau-Koordinaten mit Roh-GML | BESTANDEN; alle 1.302 Zahlenliterale stimmen in Reihenfolge und Textdarstellung mit den Quelltoken ueberein |
| Luau-Modulstruktur | BESTANDEN auf struktureller Plausibilitaetspruefung: 127 Feature-, Koordinaten- und Attributtabellen, balancierte Tabellenklammern, abschliessendes `return Data`; kein Luau-Compiler in der Umgebung verfuegbar |
| Luau-Dateien (Oberflaechen-Preview, Achsen-Preview, Datenmodul) | BESTANDEN bei statischer Lexik-/Blockpruefung; kein Luau-Compiler installiert, daher keine vollstaendige Parser-/Compile-Bestaetigung |
| Breitenquelle | BESTANDEN: 74 positive Werte, alle `uom="m"`; 53 fehlen, 0 ungueltig; kein Ersatzwert verwendet |
| Roh-GML und generiertes Datenmodul | BESTANDEN: `git diff --exit-code HEAD` bestaetigt unveraenderte Quelle und Datenmodul |
| `rojo sourcemap --include-non-scripts default.project.json` | FEHLGESCHLAGEN in der aktuellen Umgebung: lokaler Rojo-Aufruf brach mit `ERROR home directory not found` ab; `default.project.json` selbst ist valides JSON und bindet `src/shared` unter ReplicatedStorage.Shared und `src/server` unter ServerScriptService.Server ein |
| Achsen-Preview in Roblox Studio | BESTAETIGT (manueller Test): 127 Features, 524 Liniensegmente und 651 Koordinatenpaare; Workspace-Ordner angelegt und Strassennetz in Top-down-Debug-Kamera sichtbar |
| Kamera-/Linienverbreiterung waehrend dieses Tests | Nur temporaere Client-Testaenderung; nicht in Projektdateien uebernommen |
| Strassenoberflaechen-Generator in Roblox Studio | UNGETESTET; Script erstellt, kein Laufzeittest durchgefuehrt |
| `git diff --check` | BESTANDEN; keine Whitespace-Fehler |

Der manuelle Studio-Test bestaetigt die Sichtbarkeit der orangefarbenen Achsen-Preview. Der neue Asphaltgenerator ist nicht getestet; seine Partzahlen unten sind aus den lokalen Daten abgeleitete Erwartungen und muessen durch die Laufzeit-Ausgabe bestaetigt werden. Die Kamera-/Linienverbreiterung war nur temporaer im Client-Test.

## Offene Einschraenkungen

- Die Preview ist kein GIS-Import in die Roblox-Welt mit endgueltigem ZOH-Ursprung, sondern eine zentrierte, temporaere Debug-Darstellung.
- Es liegen hier keine Hoehenkoordinaten vor; alle Achsen-Mittellinien werden auf die Debug-Hoehe von 0.19 Studs gelegt.
- Wegen `numberMatched=unknown` belegt der WFS-Response nicht die Vollstaendigkeit aller Achsen im BBOX; importiert sind exakt die 127 zurueckgegebenen Features.
- Die uebrigen 46 `istTeilVon`-Ziele sind nicht aufgeloest. Kein weiterer WFS-Request wurde ausgefuehrt.
- Der Asphaltgenerator wurde nicht in Roblox Studio getestet; nur die Achsen-Preview hat den oben dokumentierten manuellen Laufzeittest bestanden.


## Erste Asphalt-Oberflaechenvorschau (UNGETESTET)

Neue Datei: `src/server/Map/RoadSurfacePreview.server.lua`. Sie liest `ATKISRoadAxesData` und `WorldConfig`, prueft EPSG gegen `WorldConfig.EPSG`, berechnet denselben temporaeren Mittelpunkt der gesamten Datenausdehnung wie die Achsen-Preview und verwendet `WorldConfig.StudsPerMeter` fuer Breite und Segmentlaenge. `X` zeigt Osten, negatives `Z` Norden. Der Ursprung bleibt temporaer und wird nicht in `WorldConfig` gespeichert.

Es werden nur die 74 Features mit positivem numerischem `breiteDerFahrbahn.value` und `uom="m"` verarbeitet. Die 53 Features ohne Breite werden mit Feature-ID protokolliert und uebersprungen; es gibt keine Ersatzbreite. Unter den lokalen 74 Werten ist kein ungueltiger oder nicht unterstuetzter Wert. Breitentoken und Einheit bleiben als Part-Attribute nachvollziehbar.

- Oberkante: `Y=0.11` Studs; Dicke: `0.10` Studs; Unterkante: `Y=0.01` Studs. Dies ist relativ zur angenommenen Default-Grundebene `Y=0` knapp darueber; die tatsaechliche Studio-Grundebene muss beim Laufzeittest bestaetigt werden.
- Der vorhandene Busprototyp startet bei `CFrame.new(0, 1, -25)` mit 2 Studs Chassishoehe, also Chassis-Unterkante bei `Y=0`. Das Fahrzeugscript wurde nicht veraendert. Die Ueberlagerung/Physik zwischen Spawnchassis und Oberflaeche muss beim Studio-Test beobachtet werden.
- Segmentlaenge ist die jeweilige horizontale Punktdistanz in Studs; Breite ist die gelieferte Meterbreite mal Studs-per-Meter. `CFrame.lookAt` richtet lokale -Z entlang der Achse aus, die Segmentbreite liegt auf lokal X quer zur Achse.
- Runde Zylinder-Verbindungsflaechen sitzen an jedem Stuetzpunkt, einschliesslich Feature-Enden. Sie schliessen einfache Kurvenluecken approximativ; Kreuzungen sind keine endgueltige Netzgeometrie.
- Asphaltfarbe ist neutrales Dunkelgrau; `Material=Asphalt`, anchored, kollidierbar, nicht beruehrbar, abfragbar und ohne Schatten. Keine Markierungen, Beschriftungen, Gehwege, Bordsteine oder Gebaeude.
- Bei unveraenderten Quelldaten ergeben sich aus den 74 Features rechnerisch 334 aufeinanderfolgende Segmente und 408 runde Verbinder. Das sind erwartete Zaehler, keine Roblox-Laufzeitbeobachtung.
- Beim Neustart ersetzt der Generator den bestehenden `Workspace/ATKISRoadSurfacePreview`-Ordner. Ordner und Parts enthalten Quellen-, CC-BY-4.0-, EPSG-, Breiten- und temporaere Ursprungsattribute.

Die Mittellinien-Preview wurde nur in der Hoehe von `5` auf `0.19` Studs angepasst. Bei `0.12` Studs Dicke liegt sie 0.02 Studs ueber der Asphaltoberkante und bleibt orange sowie nicht kollidierbar, nicht beruehrbar und nicht abfragbar.

**Offener Test:** `RoadSurfacePreview.server.lua` wurde weder in Roblox Studio ausgefuehrt noch visuell oder auf Befahrbarkeit geprueft. Insbesondere muessen Segmentausrichtung, Rundverbinder, die drei Can-Flags, Laufzeitzahlen und Bus-Spawn-Kollision geprueft werden.
