# Bayreuth-Kartengrundlage – Version 1

Stand der Dokumentation: 2026-12-05

## Projektgebiet

Der erste Kartenausschnitt umfasst das ZOH, die Maximilianstraße, den Luitpoldplatz und den Hauptbahnhof. Die endgültigen Gebietsgrenzen werden nach Sichtung und Abgleich der verfügbaren Geodaten festgelegt.

## Koordinaten und Weltmaßstab

- Geografisches Bezugssystem: ETRS89 / UTM Zone 32N, EPSG:25832.
- Koordinaten und Längen werden in Metern geführt.
- Bevorzugter geografischer Ursprung: ZOH. Die endgültigen Koordinaten werden erst anhand der Geodaten bestimmt; bis dahin wird kein Ursprung in Code oder Kartendaten festgeschrieben.
- Achsenkonvention im Roblox-Weltraum: X zeigt nach Osten, negative Z-Richtung nach Norden, Y entspricht der Höhe.
- Maßstab: 1 Stud = 0,28 Meter; entsprechend 3,5714286 Studs pro Meter.
- Nach Festlegung des Ursprungs erfolgt die horizontale Abbildung relativ zu diesem Ursprung: `X = (Easting - OriginEasting) * StudsPerMeter`, `Z = -(Northing - OriginNorthing) * StudsPerMeter`. Eine vertikale Referenzhöhe ist ebenfalls festzulegen, bevor Höhenwerte in lokale Y-Koordinaten überführt werden.

## Quellen und Datenpflege

Die folgenden Quellen sind für die weitere Erfassung vorgesehen. Der Abruf der verlinkten Informationsseiten erfolgte am 2026-12-05. Das Abrufdatum ist nicht automatisch das Gültigkeitsdatum der darin verlinkten Geodaten, Karten oder Fahrpläne.

| Quelle | Verwendung | Gültigkeit / offene Prüfung |
| --- | --- | --- |
| [Stadt Bayreuth: Stadtplan, 3-D-Viewer und Geoportal](https://www.bayreuth.de/rathaus-buergerservice/online-service/) | Straßen, Orientierungspunkte, Höhen- und Stadtdaten prüfen. Die Stadt verweist auf Stadtplan und Geoportal; beim 3-D-Viewer werden Schrägbilder aus einer Befliegung im Mai 2023 genannt. | Veröffentlichungs-/Erfassungsdatum je verwendeter Ebene dokumentieren. Abruf der Übersichtsseite: 2026-12-05. |
| [VGN: Linienauskunft für Linie 302](https://www.mobil.vgn.de/komfortauskunft/ttb/?exactMatch=1&lineName=302) und [VGN: Linienfahrpläne](https://mobil.vgn.de/netz-fahrplaene/linien/) | Vorläufige Prüfung von Linienweg, Haltestellenfolge und Fahrplanunterlagen. | Linie 302 ist nur ein Kandidat. Gültigkeitszeitraum und regulären Linienweg anhand der konkreten offiziellen Unterlagen prüfen und je Datensatz festhalten. Keine Fahrplandaten aus einer früheren Gültigkeitsperiode als aktuell übernehmen. |
| [OpenStreetMap: Copyright und Lizenz](https://www.openstreetmap.org/copyright) | Ergänzende Straßengeometrie und offene Geodaten, sofern passend und rechtmäßig nutzbar. | Erfassungs-/Extraktionsdatum und Datenstand der tatsächlich verwendeten Daten dokumentieren. Die ODbL-Bedingungen, erforderliche Attribution „© OpenStreetMap contributors“ und der Hinweis auf die Open Database License sind einzuhalten. Bei abgeleiteten oder weitergegebenen Daten die Share-Alike-Anforderungen prüfen. |

Für jeden konkret verwendeten Datensatz werden mindestens Quelle, genaue URL oder Dokumenttitel, Abrufdatum, Gültigkeits-/Erfassungsdatum, betroffene Inhalte und bekannte Unsicherheiten festgehalten. Für OpenStreetMap müssen außerdem Lizenz und vorgesehene Attribution nachvollziehbar dokumentiert werden. Die Lizenz- und Attributionshinweise sind vor einer Veröffentlichung erneut anhand der offiziellen OSM-Lizenzinformationen zu prüfen.

## Linienkandidat und Baustellenumleitungen

Linie 302 ist ein vorläufiger Kandidat für die erste reale Linienumsetzung. Die Auswahl ist noch nicht endgültig. Vor einer Umsetzung sind die regulären Linienverläufe, Fahrtrichtungen und Haltestellen anhand gültiger offizieller VGN-/Verkehrsunternehmensunterlagen zu prüfen. Diese Baseline behauptet weder einen vollständig geprüften Linienweg noch einen aktuellen Fahrplan.

Vorübergehende Baustellenumleitungen und Haltestellenausfälle werden getrennt vom regulären Linienverlauf geführt. Jede Umleitung erhält einen eigenen Quellenbeleg sowie Beginn und Ende ihrer Gültigkeit, soweit diese Angaben veröffentlicht sind. Eine zeitlich begrenzte Umleitung darf nicht als reguläre Linienführung gespeichert oder dargestellt werden.

## Offene Festlegungen

- Exakte ETRS89/UTM-Koordinaten des Ursprungs am ZOH.
- Vertikale Referenzhöhe und genaue Grenzen des Ausschnitts.
- Prüfung des Maßstabs anhand von mindestens zwei realen Referenzabständen.
- Verifizierte Straßen- und Kreuzungsgeometrien aus dokumentierten Datensätzen.
- Endgültige Auswahl der ersten Linie und Prüfung ihrer regulären Verläufe sowie der Gültigkeit der Quelldokumente.