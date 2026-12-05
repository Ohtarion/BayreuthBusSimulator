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
- `src/server/Map/RoadAxisPreview.server.lua` - serverseitige, temporaere Preview aus dem Shared-Datenmodul und `WorldConfig`.

Nur tatsaechlich gelieferte optionale Werte werden ausgegeben; fehlende Eigenschaften werden nicht mit `false` oder `0` aufgefuellt. In diesem Ausschnitt sind vorhanden: `fahrtrichtung` 127, `anzahlDerFahrstreifen` 111, `breiteDerFahrbahn` 74, `besondereVerkehrsbedeutung` 111, `besondereFahrstreifen` 18, `funktion` 16, `zustand` 0 und `oberflaechenmaterial` 0. Die vorhandenen 127 `istTeilVon`-Referenzen bleiben als URNs erhalten. Strassennamen werden nicht erfunden.

## Umrechnung und temporaerer Preview-Ursprung

- Die Preview verwendet `WorldConfig.StudsPerMeter` (`1 / 0.28`): `X = (Easting - originEasting) * StudsPerMeter`, `Z = -(Northing - originNorthing) * StudsPerMeter`.
- Mittelpunkt der tatsaechlichen importierten Koordinatenausdehnung (nur lokaler Debug-Ursprung): Easting **684771.035 m**, Northing **5535986.415 m**. Der Mittelpunkt wurde aus min/max aller 651 Paare berechnet.
- Die Preview hebt Parts fuer die Sichtbarkeit um **5 Studs** an (`PREVIEW_HEIGHT_STUDS`); das ist nur ein visueller Debug-Offset, keine Hoehenmessung.
- `WorldConfig` erhaelt keinen geografischen Ursprung. Die gesetzte Geometrie ist eine Debug-Linienvorschau, keine Fahrbahn: keine Breiten, Strassenoberflaechen, Bordsteine oder Kreuzungen werden erzeugt.
- Die 651 Paare ergeben 524 aufeinanderfolgende Verbindungspart-Segmente. Jede Verbindung wird als schmaler Part im Workspace-Ordner `ATKISRoadAxisPreview` abgelegt. Parts sind anchored und haben `CanCollide`, `CanTouch` und `CanQuery` auf `false`.

## Ausgefuehrte Pruefungen

| Pruefung | Ergebnis |
| --- | --- |
| Python-Konverter gegen lokale Rohantwort ausgefuehrt | BESTANDEN; 127 Features eingelesen |
| Eindeutigkeit der Feature-IDs | BESTANDEN; 127 von 127 eindeutig |
| Koordinaten | BESTANDEN; 651 numerische, vollstaendige 2D-Paare |
| Vergleich erzeugter Luau-Koordinaten mit Roh-GML | BESTANDEN; alle 1.302 Zahlenliterale stimmen in Reihenfolge und Textdarstellung mit den Quelltoken ueberein |
| Luau-Modulstruktur | BESTANDEN auf struktureller Plausibilitaetspruefung: 127 Feature-, Koordinaten- und Attributtabellen, balancierte Tabellenklammern, abschliessendes `return Data`; kein Luau-Compiler in der Umgebung verfuegbar |
| `rojo sourcemap --include-non-scripts default.project.json` | FEHLGESCHLAGEN in der aktuellen Umgebung: lokaler Rojo-Aufruf brach mit `ERROR home directory not found` ab; `default.project.json` selbst ist valides JSON und bindet `src/shared` unter ReplicatedStorage.Shared und `src/server` unter ServerScriptService.Server ein |
| Roblox-Studio-Sync und sichtbare Vorschau | NOCH NICHT GETESTET |
| `git diff --check` | BESTANDEN; keine Whitespace-Fehler |

Die Kompilierbarkeit des Luau-Moduls und die Laufzeit der Preview sind damit nicht durch Roblox Studio bestaetigt. Die 127 Achsen sind als Datenmodul erzeugt; erst der manuelle Studio-Test bestaetigt die tatsaechliche Sichtbarkeit.

## Offene Einschraenkungen

- Die Preview ist kein GIS-Import in die Roblox-Welt mit endgueltigem ZOH-Ursprung, sondern eine zentrierte, temporaere Debug-Darstellung.
- Es liegen hier keine Hoehenkoordinaten vor; alle Achsen werden auf die Debug-Hoehe von 5 Studs gelegt.
- Wegen `numberMatched=unknown` belegt der WFS-Response nicht die Vollstaendigkeit aller Achsen im BBOX; importiert sind exakt die 127 zurueckgegebenen Features.
- Die uebrigen 46 `istTeilVon`-Ziele sind nicht aufgeloest. Kein weiterer WFS-Request wurde ausgefuehrt.
- Ein Roblox-Studio-Test wurde in dieser Arbeit nicht durchgefuehrt.
