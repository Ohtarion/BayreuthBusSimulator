# Bayreuth: Terrain- und Hoehenplanung V1

Stand: 2026-12-06  
Projektgebiet: ZOH, Hohenzollernplatz, Maximilianstrasse, Luitpoldplatz, Hauptbahnhof und angrenzende Strassen.  
Status: Planung auf Basis der vorhandenen Quellenpruefung. Es wurden keine DGM5-Daten bezogen oder ausgewertet; es wurde keine Terrain-Geometrie erzeugt.

## Ziel

Dieser Bericht legt einen pruefbaren Arbeitsweg fest, um spaeter Geländehöhen aus einem amtlichen Hoehenmodell mit den vorhandenen ATKIS-Strassenachsen zu verbinden. Er setzt weder einen geografischen Ursprung noch einen Hoehenwert fest. Nicht anhand konkreter Liefermetadaten bestaetigte Eigenschaften bleiben offen.

## Moeglicher Hoehenlieferant: BVV DGM5

Die vorhandene Quellenpruefung in `docs/BAYREUTH_DATA_SOURCES_V1.md` beschreibt das Bayerische Digitale Gelaendemodell DGM5 als regelmaessiges Raster mit 5 m Gitterweite und als Geländemodell ohne Vegetation und Bebauung. Als dokumentierter Downloadweg ist eine ASCII-TXT-XYZ-Lieferung genannt; weitere Produktinformationen nennen GeoTIFF oder XYZ. Hoehenlinien-WMS und der Hoehen-REST-Dienst sind abgeleitete Dienste und ersetzen keinen herunterladbaren Rasterausschnitt.

| Merkmal | Bisher dokumentierter Stand | Vor Verwendung konkret zu pruefen |
| --- | --- | --- |
| Anbieter | Bayerische Vermessungsverwaltung (BVV) | Produktseite, Liefermetadaten und Herausgeber der tatsaechlichen Kachel |
| Produkt | DGM5, digitales Gelaendemodell | Produkt-/Versionskennung der konkreten Lieferung |
| Rasterweite | 5 m | Zellweite und Ausrichtung in den Kachelmetadaten |
| Moegliche Formate | ASCII XYZ/TXT; weitere Produktinformation nennt GeoTIFF oder XYZ | Tatsächlich gelieferte Datei, Trennzeichen, Header, NoData-Kodierung und Rasterkonvention |
| Horizontales CRS | EPSG:25832 wird fuer das Produkt genannt | CRS-Angabe der konkreten Datei; Easting/Northing-Achsen und Kachelgrenzen |
| Vertikales Bezugssystem | Nicht aus dem konkreten Lieferdatensatz bestaetigt | Hoehenreferenz, Einheit, Normalhoehen/ellipsoidische Hoehen und Datum aus Metadaten |
| Lizenz | BVV OpenData ist in der Quellenpruefung mit CC BY 4.0 dokumentiert | Produktlizenz der konkreten Lieferung, Attribution und erforderlicher Aenderungshinweis |
| Aktualitaet | Kachel-/losweise Aktualisierung ist dokumentiert | Erfassungs-, Aktualisierungs- und Gueltigkeitsdatum der Bayreuth-Kachel |

Quellenwege, die bereits in der Datenquellenpruefung dokumentiert sind:

- Produktseite: <https://geodatenonline.bayern.de/opengeodata/OpenDataDetail.html?pn=dgm5>
- Hoehendienst: <https://geoservices.bayern.de/bvvapi/od/hoehen>
- Hoehenlinien-WMS: <https://geoservices.bayern.de/od/wms/dgm/v1/hl?>
- BVV OpenData-Katalog: <https://geodaten.bayern.de/opengeodata/>

Diese Adressen und die Produkteigenschaften stammen aus der vorhandenen Quellenpruefung vom 2026-12-05, nicht aus einem aktuellen Abruf oder einer DGM5-Datei. Der konkrete Download, Datensatzstand und die vollstaendige Lizenzpruefung sind offen.

## CRS- und Rasterpruefung

Der horizontale Arbeitsbezug des Projekts ist ETRS89 / UTM Zone 32N, EPSG:25832, in Metern. Die ATKIS-Achsenkoordinaten der vorhandenen Daten liegen in diesem CRS. Vor dem Sampling muss die DGM5-Lieferung unabhaengig auf CRS und Einheit geprueft werden; ein bloss passendes Zahlenbild ist kein CRS-Nachweis.

Bei XYZ-Dateien sind mindestens Spaltenreihenfolge, Dezimalformat, Headerzeilen, NoData-Werte, Gitterweite, Gitterursprung und Zellbezug (Zellzentrum oder Zellkante) zu pruefen. Bei GeoTIFF sind CRS, Transform, Pixelgroesse, NoData und Rasterausrichtung aus den Metadaten auszulesen. Eine Transformation wird nur durchgefuehrt, wenn die konkrete Quelle ein abweichendes CRS ausweist; Originaldatei und Transformationsschritte bleiben erhalten.

Vor einer Verarbeitung ist ein begrenzter Testausschnitt im Projektgebiet zu beziehen. Plausibilitaetspruefungen sollen abdecken: Dateigroesse und Rasterabdeckung, fehlende Zellen, Wertebereich, Hoeheneinheit, Lage bekannter ATKIS-Punkte und Uebereinstimmung der Zellkoordinaten mit EPSG:25832. Es werden keine Beispiel- oder Ersatzhoehen eingesetzt.

## Vertikaler Ursprung in Roblox

Der horizontale ZOH-Ursprung ist weiterhin nicht festgelegt. Auch der vertikale Ursprung bleibt offen, bis eine DGM5-Lieferung und ihr Hoehenbezug geprueft wurden.

Vorgeschlagene Regel nach dieser Pruefung: Einen realen horizontalen Referenzpunkt am spaeter festgelegten ZOH-Ursprung verwenden und dessen Hoehe `H0` aus dem geprueften DGM5-Datensatz bestimmen. Den lokalen Terrainwert an diesem Punkt auf Roblox `Y=0` abbilden; weitere Hoehen werden relativ dazu umgerechnet:

`Y_studs = (Hoehe - H0) * WorldConfig.StudsPerMeter`

Dabei muessen `Hoehe` und `H0` dasselbe vertikale Bezugssystem und dieselbe Einheit verwenden. Es ist noch nicht entschieden, ob die bestehende Baseplate entfernt, als Testflaeche beibehalten oder an das Terrain angepasst wird. Keine Hoehenkonstante und kein Ursprung werden in `WorldConfig` eingetragen, bevor CRS, vertikales Datum und ZOH-Koordinate belegt sind.

## Hoehen entlang der ATKIS-Strassenachsen

Die lokale Achsenquelle enthaelt 127 `AX_Strassenachse`-Features mit 2D-Koordinaten in EPSG:25832; sie enthaelt selbst kein Hoehenprofil. Nach Beschaffung und Pruefung des Rasters:

1. Achsenpunkte horizontal dem DGM5-Gitter zuordnen und NoData-/Randfaelle kennzeichnen.
2. Hoehen an den vorhandenen Stuetzpunkten abtasten. Bei regelmaessigem Raster ist bilineare Interpolation eine moegliche Methode; Samplingmethode und Quelldatei je Ergebnis dokumentieren.
3. Fuer lange Achsensegmente bei Bedarf zusaetzliche Profilpunkte mit dokumentiertem Abstand interpolieren. Eine dichtere Punktliste erhoeht nicht die tatsaechliche 5-m-Aufloesung des DGM.
4. Hoehenwerte als abgeleitete Daten neben den unveraenderten horizontalen EPSG:25832-Quellkoordinaten speichern. NoData darf nicht als Nullhoehe behandelt werden.
5. Hoehenprofil und daraus berechnete Steigungen als abgeleitet und rasteraufloesungsbegrenzt kennzeichnen.

Zwischen zwei Profilpunkten wird die Laengsneigung aus Hoehendifferenz und horizontaler UTM-Distanz berechnet: `Steigung Prozent = 100 * ΔH / horizontale Distanz`; der Neigungswinkel kann als `atan(ΔH / horizontale Distanz)` angegeben werden. Richtungszeichen, Samplingabstand, Interpolation, vertikales Datum und Eingabedatei muessen mit dem Profil ausgegeben werden. Ein 5-m-DGM ist fuer das allgemeine Gelaendeprofil gedacht und bildet keine Bordsteine, Fahrbahnquerneigung oder kleinraeumigen Strassenaufbauten ab.

## Uebergang zu Roblox-Terrain und Strassenoberflaechen

Nach erfolgreicher Rasterpruefung zuerst einen kleinen repräsentativen Terrain-Patch ausserhalb einer fertigen Karte erzeugen. Das Originalraster bleibt unveraendert; ein reproduzierbarer Konverter muss NoData, Rastertransformation, vertikalen Ursprung, Massstab und Softwareversion protokollieren. Vor der Wahl zwischen Roblox Terrain und Mesh-/Part-Geometrie sind Rasterweite, Roblox-Geometrieauflösung, Performance und sichtbare Treppenbildung in Studio gegeneinander zu testen. Eine resampelte Darstellung darf keine zusaetzliche Geländegenauigkeit behaupten.

Der Terrain-Patch und die vorhandenen, derzeit flachen ATKIS-Strassenoberflaechen sind getrennte Hoehenquellen. Vor einer gemeinsamen Erzeugung sind sie auf denselben horizontalen Ursprung, Massstab und vertikalen Bezug abzubilden. Strassenoberflaechen muessen Hoehenprofil und Terrain am Strassenrand konsistent treffen. Querprofil, Strassenaufbau, Gehweg-/Bordsteinhoehen und Uebergaenge sind nicht im DGM5 belegt und bleiben gesonderte Daten-/Modellierungsfragen. Keine Hoehen oder Fahrbahnbreiten aus Nachbarschaft ableiten.

## Offene Punkte

- DGM5-Datei fuer einen begrenzten Bayreuther Ausschnitt noch nicht bezogen.
- Konkretes Lieferformat, Zellkonvention, NoData-Codierung, Aktualitaet und Lizenz der Kachel noch nicht geprueft.
- Vertikales Bezugs-/Hoehensystem der konkreten Lieferung offen.
- Endgueltige ZOH-Koordinate und vertikale Referenzhoehe offen.
- Hoehensampling, Profilabstand und Interpolation noch nicht an realen Daten validiert.
- Roblox-Terrain-Aufloesung und geeignete Raster-zu-Welt-Methode noch nicht praktisch verglichen.
- Anschluss der flachen ATKIS-Strassenoberflaechen an ein Hoehenprofil noch nicht implementiert oder getestet.
- Keine Terrain-Geometrie erstellt und keine Hoehen nach Roblox importiert.

## Vorgeschlagene Reihenfolge

1. Isolierten ATKIS-Strassenkanten-Prototyp im Roblox Studio testen und den Kollisionsuebergang stabilisieren.
2. Eine begrenzte DGM5-Kachel beschaffen und Format, CRS, Hoehenbezug, Lizenz, Rasterabdeckung und Aktualitaet anhand ihrer Metadaten pruefen.
3. Horizontalen Ursprung und vertikale Referenz festlegen; anschliessend einen kleinen Terrain-Patch erzeugen und testen.
4. Hoehen entlang der ATKIS-Strassenachsen abtasten und Steigungsprofile als abgeleitete Daten dokumentieren.
5. Befahrbare Strassenoberflaechen und Kreuzungen mit dem Terrain abstimmen.

Phase 1 bleibt IN ARBEIT, bis geografischer Ursprung, Massstab, Hoehenbezug und Datengrundlage anhand konkreter Quellen geprueft sind.
