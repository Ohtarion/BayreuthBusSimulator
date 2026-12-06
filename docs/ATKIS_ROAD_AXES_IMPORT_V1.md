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
- Die Achsen-Preview hebt Mittellinien auf `Y=0.10` Studs. Bei 0.12 Studs Linienstaerke reicht sie von `Y=0.04` bis `Y=0.16`; bei der aktuell vorgesehenen Asphaltoberkante `Y=0.11` liegt ein Teil der nicht kollidierbaren Linie innerhalb der Asphaltoberflaeche. Das ist nur ein Darstellungsversatz, keine Hoehenmessung.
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

- Gemeldete Roblox-Studio-Beobachtung: Mit Asphaltoberkante `Y=0.11` war die Strasse gut sichtbar, aber der Bus hatte Schwierigkeiten beim seitlichen Auffahren. Bei `Y=0.02` war der Uebergang besser, die Strasse aber kaum sichtbar. Einmal wurde ein Physik-Ausreisser beobachtet, der den Bus in die Luft schleuderte; seine Ursache wurde nicht isoliert.
- Die komplette Asphaltvorschau ist fuer den isolierten Kantenversuch wieder auf die urspruengliche Oberkante `Y=0.11` gesetzt. Dicke bleibt `0.10` Studs, Unterkante `Y=0.01`; die Mittelpunktberechnung bleibt `SURFACE_TOP_Y_STUDS - SURFACE_THICKNESS_STUDS / 2`. Es werden keine Strassenbreiten, Koordinaten oder bestehenden Segmentgeometrien veraendert.
- An einem einzelnen, dokumentiert 5.0 m breiten geraden Quellabschnitt werden zusaetzlich abgestufte, kollidierbare Seitenstreifen ausserhalb der nominalen Fahrbahnbreite erzeugt. Diese einzelne Testgeometrie ist noch nicht in Roblox Studio geprueft. Sie ist eine Hypothese, keine bestaetigte Loesung.
- Der vorhandene Busprototyp startet bei `CFrame.new(0, 1, -25)` mit 2 Studs Chassishoehe, also Chassis-Unterkante bei `Y=0`. Das Fahrzeugscript wurde nicht veraendert. Die Ueberlagerung/Physik zwischen Spawnchassis und Oberflaeche muss beim Studio-Test beobachtet werden.
- Segmentlaenge ist die jeweilige horizontale Punktdistanz in Studs; Breite ist die gelieferte Meterbreite mal Studs-per-Meter. `CFrame.lookAt` richtet lokale -Z entlang der Achse aus, die Segmentbreite liegt auf lokal X quer zur Achse.
- Runde Zylinder-Verbindungsflaechen sitzen an jedem Stuetzpunkt, einschliesslich Feature-Enden. Sie schliessen einfache Kurvenluecken approximativ; Kreuzungen sind keine endgueltige Netzgeometrie.
- Asphaltfarbe ist neutrales Dunkelgrau; `Material=Asphalt`, anchored, kollidierbar, nicht beruehrbar, abfragbar und ohne Schatten. Keine Markierungen, Beschriftungen, Gehwege, Bordsteine oder Gebaeude.
- Bei unveraenderten Quelldaten ergeben sich aus den 74 Features rechnerisch 334 aufeinanderfolgende Segmente und 408 runde Verbinder. Das sind erwartete Zaehler, keine Roblox-Laufzeitbeobachtung.
- Beim Neustart ersetzt der Generator den bestehenden `Workspace/ATKISRoadSurfacePreview`-Ordner. Ordner und Parts enthalten Quellen-, CC-BY-4.0-, EPSG-, Breiten- und temporaere Ursprungsattribute.

Die Mittellinien-Preview liegt bei `Y=0.10` statt `Y=0.19` Studs. Bei `0.12` Studs Dicke liegt sie zwischen `Y=0.04` und `Y=0.16`; bei der aktuell vorgesehenen Asphaltoberkante `Y=0.11` wird die nicht kollidierbare Linie teilweise von der Oberflaeche ueberlagert. Sie bleibt orange sowie nicht kollidierbar, nicht beruehrbar und nicht abfragbar.

**Offener Test:** Der neue einzelne Kantenprototyp wurde weder in Roblox Studio ausgefuehrt noch auf Kollisionsuebergang geprueft. Zuerst nur diesen Abschnitt auf beiden Seiten langsam befahren. Die komplette Oberflaechenvorschau bleibt bis zur Pruefung der Kantenhypothese ohne globale Rampen oder andere Kantenumbauten.

## Beobachtete Auffahrprobleme und gezielte Hoehenanpassung (2026-12-06)

Im Roblox-Studio-Play-Test wurde berichtet, dass der Bus mit der sichtbaren Asphaltoberkante `Y=0.11` beim seitlichen Auffahren an der Strassenkante haengen blieb bzw. Schwierigkeiten beim Ueberfahren hatte. Bei der spaeteren Absenkung auf `Y=0.02` war der Uebergang besser, die Oberflaeche aber kaum sichtbar. Einmal wurde ein Physik-Ausreisser beobachtet, der den Bus in die Luft schleuderte. Seine Ursache ist nicht bestimmt.

Die komplette Vorschau verwendet nun wieder die sichtbare Asphaltoberkante `Y=0.11` Studs und Dicke `0.10` Studs (Unterkante `Y=0.01` relativ zur angenommenen Baseplate-Oberkante `Y=0`). Nur fuer Feature `DEBYBDLMIR0002N9` wird ein experimenteller Seitenuebergang erzeugt: die aus der Quelle stammende Fahrbahnbreite `5.0 m` bleibt als Asphaltbreite unveraendert; beidseitig schliessen je `2.0` Studs breite Streifen ausserhalb der Fahrbahnkante an. Vier Hoehenstufen reduzieren den Unterschied von `0.11` Studs in Schritten von `0.0275` Studs bis zur angenommenen Baseplate-Hoehe `Y=0`. Die Segmente werden parallel zur gewaehlten ATKIS-Achsenverbindung orientiert, kollidierbar erzeugt und im eigenen Workspace-Ordner `ATKISEdgeTransitionTest` gruppiert. Feature-ID, originale Breite, Uebergangsbreite, Typ, Quelle und Lizenz werden als Attribute gespeichert.

Diese abgestufte Flanke ist eine geometrische Versuchsanordnung, keine gemessene Fahrbahnverbreiterung und keine bestaetigte Fahrphysikloesung. Sie aendert keine Datenkoordinaten, die nominale ATKIS-Fahrbahnbreite oder das Fahrzeugscript. Die vollstaendige Vorschau erhaelt keine globalen Seitenrampen. Der Test ist noch nicht in Roblox Studio ausgefuehrt; der Asphaltgenerator bleibt **IN ARBEIT**.

**Naechster manueller Test:** In Roblox Studio bei niedriger Geschwindigkeit seitlich von der Baseplate auf eine Asphaltstrasse auffahren und anschliessend eine Kurve fahren. Dabei auf Haengenbleiben, Kantenuebergang, sichtbare Lage der Achsen und erneutes Springen/Schleudern achten. Erst die beobachteten Ergebnisse entscheiden, ob die Hypothese bestaetigt ist.

## Isolierter Kantenprototyp

`RoadSurfacePreview.server.lua` legt zusaetzlich zur bestehenden Gesamtvorschau ausschliesslich fuer den oben genannten geraden Abschnitt `ATKISEdgeTransitionTest` an. Der Achsenabschnitt zwischen den dokumentierten Quellstuetzpunkten wird aus `ATKISRoadAxesData` gelesen; die nominale Asphaltbreite bleibt `5.0 m` (`5.0 * WorldConfig.StudsPerMeter` Studs). Es entstehen keine Rampen fuer die anderen Features.

Der Testabschnitt ist die Verbindung vom Quellstuetzpunkt `(684626.56, 5536238.32)` zum folgenden Punkt `(684671.08, 5536214.79)` in EPSG:25832. Ihre aus den Quellkoordinaten berechnete Laenge betraegt rund `50.36 m`; die benachbarte Achsenrichtung weicht am gemeinsamen Stuetzpunkt um rund `0.25 Grad` ab. Dies ist ein Geometrie-Check fuer die Auswahl des geraden Abschnitts, keine Strassenbenennung.

Parameter des Versuchs:

- Oberkante der Asphaltoberflaeche: `Y=0.11` Studs; Dicke `0.10` Studs.
- Angenommene Baseplate-Oberkante: `Y=0` Studs; am tatsaechlichen Studio-Level zu verifizieren.
- Seitenuebergang: je `2.0` Studs horizontal ausserhalb der nominalen Fahrbahnkante.
- Fuenf gleiche Querstreifen je Seite mit je `0.4` Studs Breite. Ihre Tophoehen sinken vom Strassenrand in sechs ungefaehr gleichen Hoehenschritten von rund `0.01833` Studs bis `Y=0`; der letzte Nullhoehen-Schritt ist die Baseplate selbst. Pro Seite entstehen fuenf zusaetzliche Rampenteile.
- Die Teile werden im lokalen Quer-/Laengssystem der Achsenverbindung ausgerichtet, sind anchored und `CanCollide=true`. Sie haben keine Fahrbahnoberflaeche innerhalb der originalen Breite und aendern weder Achsenkoordinaten noch Achsenausrichtung.
- Alle Testteile tragen Feature-ID, originale Fahrbahnbreite in Metern und Studs, Uebergangsbreite, Uebergangstyp sowie BVV-/CC-BY-4.0-Quellattribute.

Die Stufenbreite und -hoehe sind bewusst sichtbare Debug-Parameter. Ob Roblox-Kollisionen diese kleinen Stufen fuer den Bus weich genug behandeln, muss ein Studio-Test klaeren. Es wird nicht behauptet, dass der Prototyp getestet oder stabilisiert ist.
