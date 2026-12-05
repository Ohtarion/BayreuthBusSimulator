# ATKIS-Strassenschema: XSD-Analyse, Version 1

Pruefdatum: 2026-12-05  
Eingaben: sechs XSD-Dateien aus `docs/source/atkis/schemas/`. Alle sechs Dateien wurden als XML geparst und hinsichtlich ihrer Typvererbung, lokalen Properties, GML-Geometriefelder und Referenzen untersucht. Es wurde keine GetFeature-Abfrage ausgefuehrt.

## Leseschluessel

- **XSD-Fakt** bedeutet: Element, Typ, Kardinalitaet oder Vererbung steht in einer der sechs XSD-Dateien.
- **Katalogdeutung** bedeutet: fachliche Bedeutung/Interpretation aus dem ATKIS-Objektartenkatalog 7.1.2. Sie ist nicht gleichbedeutend mit einer XSD-Validierungsregel.
- Nicht genannte `minOccurs`- und `maxOccurs`-Werte haben gemaess XSD die Standardwerte 1. Bei `maxOccurs="unbounded"` sind mehrere Werte moeglich.
- Die Dateien importieren GML 3.2; dessen externe Basistypen sind nicht lokal definiert. GML-Vererbung wird daher als solche markiert.

## Kurzfazit

Die drei priorisierten Schemas trennen Fachobjekt, Geometrie und Strassenname:

1. `adv:AX_Strassenachse` hat `position` vom Typ `gml:CurvePropertyType` und ist damit das primaere Linienobjekt fuer die Routenachse. Es enthaelt im XSD **kein `name` und keinen `strassenschluessel`**.
2. `adv:AX_Fahrbahnachse` besitzt ebenfalls eine Kurvengeometrie und ergaenzt Fahrbahn-/Spurmerkmale sowie eine optionale boolesche `fahrtrichtung`.
3. `adv:AX_Strasse` ist ein ZUSO ohne eigenes `position`-Element. Es traegt Name, Widmung/Klassifizierung, Strassenschluessel und die Referenzsammlung `bestehtAus`.

Die REO-Schemas erben `istTeilVon`; das ZUSO erbt `bestehtAus`. GML-IDs sind ueber die GML-Feature-Basistypen geerbt. `strassenschluessel` ist ein fachlicher Strassenschluessel, nicht die XSD-Objekt-ID.

## 1. Dateien und Feature-Elemente

| XSD-Datei | Globales Feature-Element | Substitution/Geometrie laut XSD |
| --- | --- | --- |
| `adv_AX_Strassenachse.xsd` | `AX_Strassenachse` | `adv:TA_CurveComponent`; erbt `position: gml:CurvePropertyType` |
| `adv_AX_Fahrbahnachse.xsd` | `AX_Fahrbahnachse` | `adv:TA_CurveComponent`; erbt `position: gml:CurvePropertyType` |
| `adv_AX_Strasse.xsd` | `AX_Strasse` | `adv:AA_ZUSO`; kein eigenes Geometrieelement im XSD |
| `adv_AX_Strassenverkehr.xsd` | `AX_Strassenverkehr` | `adv:AX_TatsaechlicheNutzung`; erbt `position: gml:SurfacePropertyType` |
| `adv_AX_Platz.xsd` | `AX_Platz` | `adv:AX_TatsaechlicheNutzung`; erbt `position: gml:SurfacePropertyType` |
| `adv_AX_Fahrwegachse.xsd` | `AX_Fahrwegachse` | `adv:TA_CurveComponent`; erbt `position: gml:CurvePropertyType` |

`CurvePropertyType` und `SurfacePropertyType` sind die exakten XSD-Typen. Die konkret ausgegebene GML-Untergeometrie (z. B. LineString/Curve bzw. Polygon/MultiSurface) wird damit nicht auf eine einzelne konkrete Geometrieklasse festgelegt; das muss an GML-Features geprueft werden. Die XSD-Dateien haben als `targetNamespace` `http://www.adv-online.de/namespaces/adv/gid/7.1` und importieren GML 3.2. Die Flaechen-XSDs importieren ausserdem ISO-GCO/GMD-Schemata.

## 2. Gemeinsame geerbte Eigenschaften

Die folgenden Properties stehen in den gemeinsamen Basistypen der XSDs. Ein REO (Achse oder Flaechenobjekt) erbt `AA_REOType` -> `AA_ObjektType`; ein ZUSO erbt `AA_ZUSOType` -> `AA_ObjektType`.

| XSD-Property | Deklaration / Kardinalitaet | Einordnung |
| --- | --- | --- |
| `gml:id` | aus GML `AbstractFeatureType` geerbt, nicht lokal in den Objekt-XSDs deklariert | GML-Feature-ID. Als stabile Referenz im Rohdatensatz sichern; Eindeutigkeit im konkreten Export pruefen. |
| `lebenszeitintervall` | `AA_ObjektType`, verpflichtend; Typ enthaelt `beginnt: dateTime` und optional `endet: dateTime` | XSD-Fakt: zeitliche Gueltigkeit/Lebensdauer ist vorhanden. Fuer Datenstand und temporaere Gueltigkeit relevant. |
| `modellart` | mindestens einmal, beliebig oft; `AA_ModellartPropertyType` | XSD-Fakt: Modellzuordnung vorhanden. Im ersten Routenauszug fuer Provenienz mitnehmen. |
| `anlass` | 0..2, `gml:ReferenceType` | Allgemeine Objektbeziehung; fuer Basiskarten-Routing zunaechst entbehrlich. |
| `zeigtAufExternes` | 0..*, externe Fachdatenverbindung | Im ersten Routenauszug zunaechst entbehrlich. |
| `quellobjektID` | 0..1, `string` | XSD-Fakt: optionale Quellobjekt-ID; nicht mit `gml:id` oder `strassenschluessel` gleichsetzen. Fuer Provenienz zunaechst behalten. |
| `istTeilVon` | 0..*, `gml:ReferenceType` | XSD-Fakt: generische Referenz, geerbt von REO und ZUSO. Fachlich zentral fuer REO->ZUSO-Zuordnung, wo so belegt. |
| `traegtBeiZu`, `istAbgeleitetAus`, `hatDirektUnten`, `inversZu_hatDirektUnten` | REO-Basis, je 0..*, `gml:ReferenceType` | Allgemeine AAA-Relationen. Nur behalten, wenn der konkrete Export sie fuer die Strassenobjekte belegt; sonst im ersten Routing-Arbeitsbestand ignorierbar. |
| `inversZu_dientZurDarstellungVon_*` | mehrere typisierte inverse Referenz-Properties, 0..* | Darstellungsbeziehungen; fuer die erste Routengeometrie ignorierbar. |

Die abstrakten `AA_Objekt`-Elemente substituieren `gml:AbstractFeature`; die Schema-Dateien importieren GML und fuehren `gml:id` nicht als lokales Attribut auf. Es gibt in den sechs Objekt-XSDs keine expliziten Properties `OBJID_Z` oder `OBJART_Z`.

## 3. Prioritaet 1: Strassenachse

`AX_StrassenachseType` erweitert `TA_CurveComponentType`; die Geometrie-Property `position` ist daher geerbt.

| Lokale XSD-Property | XSD-Typ | Kardinalitaet | Routing-Relevanz / Einordnung |
| --- | --- | --- | --- |
| `position` | `gml:CurvePropertyType` (geerbt) | 1 | **XSD-Fakt:** Linien-/Kurvengeometrie-Property. Unbedingt behalten. |
| `besondereVerkehrsbedeutung` | `AX_BesondereVerkehrsbedeutungType` | 0..1 | **XSD-Fakt:** Codewert; XSD-Werte 1000, 1003, 2000, 2001, 2002. **Katalogdeutung:** Netz-/Verkehrsbedeutung. Fuer Priorisierung/Netzklassifikation behalten, nicht als gesetzliche Widmung lesen. |
| `besondereFahrstreifen` | `AX_BesondereFahrstreifenType` | 0..1 | **XSD-Fakt:** Code 1000, 2000 oder 3000. **Katalogdeutung:** spezielle Fahrstreifenart. Optional fuer spaetere Logik behalten. |
| `breiteDerFahrbahn` | `gml:LengthType` | 0..1 | **XSD-Fakt:** GML-Laengenmass, kein einfacher fest codierter Dezimaltyp. Einheit aus Measure/uom in der Dateninstanz beachten. Fuer Geometrie-/Darstellungspruefung behalten. |
| `breiteDesVerkehrsweges` | `integer` | 0..1 | **XSD-Fakt:** Integer, keine enum-Beschraenkung in dieser XSD. **Katalogdeutung:** Breitenklasse; nicht ohne Codebuch als Meterwert behandeln. Fuer spaetere Darstellung behalten. |
| `funktion` | `AX_Funktion_StrassenachseType` | 0..1 | **XSD-Fakt:** der XSD-Enum-Wert ist 1808. **Katalogdeutung:** spezielle Funktion (u. a. Fussgaengerzone). Fuer Einschraenkungen/klassifizierte Segmente behalten. |
| `anzahlDerFahrstreifen` | `integer` | 0..1 | **XSD-Fakt:** Fahrstreifenzahl, kein expliziter Zahlenbereich im XSD. Fuer Fahrbahnmodell behalten, Null/fehlend als unbekannt behandeln. |
| `zustand` | `AX_ZustandType` | 0..1 | **XSD-Fakt:** Enum-Codes 2100, 4000. **Katalogdeutung:** Betriebszustand, z. B. ausser Betrieb oder im Bau. Fuer befahrbare Netzfilter behalten. |
| `oberflaechenmaterial` | `AX_Oberflaechenmaterial_StrasseType` | 0..1 | **XSD-Fakt:** Codes 1220, 1230, 1240, 1250. **Katalogdeutung:** Materialklasse. Fuer erstes Routing ignorierbar; fuer Darstellung optional. |
| `fahrtrichtung` | `boolean` | 0..1 | **XSD-Fakt:** optionaler boolescher Wert. **Katalogdeutung:** Richtungsbezug zur Geometrie; vor Nutzung Werte und Bedeutung mit Katalog/Instanz pruefen. Fuer gerichtetes Routing unbedingt mitnehmen. |
| `name` | nicht deklariert | - | **XSD-Befund:** auf `AX_StrassenachseType` nicht vorhanden. Den Strassennamen ueber `AX_Strasse` und seine Referenzbeziehung aufloesen. |
| `strassenschluessel` | nicht deklariert | - | **XSD-Befund:** auf `AX_StrassenachseType` nicht vorhanden. |

## 4. Prioritaet 2: Fahrbahnachse

`AX_FahrbahnachseType` erweitert ebenfalls `TA_CurveComponentType` und hat damit `position: gml:CurvePropertyType`.

| Lokale XSD-Property | XSD-Typ | Kardinalitaet | Einordnung |
| --- | --- | --- | --- |
| `position` | `gml:CurvePropertyType` (geerbt) | 1 | Geometrie der einzelnen Fahrbahnachse; behalten. |
| `besondereFahrstreifen` | `AX_BesondereFahrstreifenType` | 0..1 | Codes 1000, 2000, 3000; fuer Sonderfahrstreifen spaeter nutzbar. |
| `breiteDerFahrbahn` | `gml:LengthType` | 0..1 | Fahrbahnbreite als GML-Measure; Einheit aus der Instanz lesen. |
| `funktion` | `AX_Funktion_FahrbahnachseType` | 0..1 | Enum 1808; Katalogdeutung beachten. |
| `anzahlDerFahrstreifen` | `integer` | 0..1 | Optionale Fahrstreifenzahl; behalten. |
| `zustand` | `AX_ZustandType` | 0..1 | Codes 2100, 4000; Betriebsstatus. |
| `oberflaechenmaterial` | `AX_Oberflaechenmaterial_StrasseType` | 0..1 | Codes 1220, 1230, 1240, 1250; fuer erstes Routing nicht erforderlich. |
| `fahrtrichtung` | `boolean` | 0..1 | Optionale Richtungsangabe; fuer gerichtetes Routing behalten und fachlich interpretieren. |
| `name`, `strassenschluessel` | nicht deklariert | - | Namen/Schluessel ueber das zugehoerige `AX_Strasse` aufloesen. |

Die Fahrbahnachse ist laut Objektartenmodell fuer Geometrien vorgesehen, in denen Strassen- und Fahrbahnachse nicht identisch sind. Die XSD garantiert keine vollstaendige Fahrspur- oder Abbiegegeometrie.

## 5. Prioritaet 3: ZUSO Strasse

`AX_StrasseType` substituiert `AA_ZUSO` und enthaelt keine `position`-Property. Das Objekt beschreibt die Strasse als zusammengesetztes Ganzes; die REO-Achsen liefern die Geometrien.

| Lokale XSD-Property | XSD-Typ | Kardinalitaet | Einordnung |
| --- | --- | --- | --- |
| `bestehtAus` | anonymes Element auf Basis `gml:AbstractFeatureMemberType` plus `gml:AssociationAttributeGroup` (geerbt ueber `AA_ZUSOType`) | 0..* | Referenzsammlung auf die Bestandteile des ZUSO; fuer die Zuordnung Achse->Strasse zentral. |
| `fahrbahntrennung` | `AX_Fahrbahntrennung_StrasseType` | 0..1 | XSD-Enum nur 2000. Katalogdeutung: bauliche/physische Trennung. |
| `internationaleBedeutung` | `AX_InternationaleBedeutung_StrasseType` | 0..1 | Enum 2001; Katalogdeutung: Europastrasse. |
| `bezeichnung` | `string` | 0..* | Bezeichnung/Klassifizierungsnummer laut Katalog; ggf. mehrere Werte. Behalten. |
| `name` | `string` | 0..1 | Eigenname der Strasse; primaere amtliche Namensquelle in diesen drei priorisierten Typen. Behalten. |
| `widmung` | `AX_Widmung_StrasseType` | 1 | Verpflichtend; Enumwerte 1301, 1303, 1305, 1306, 1307, 9997, 9999. Behalten. |
| `strassenschluessel` | `string` | 0..2 | Fachlicher Gemeindestrassenschluessel, kein Objekt-ID-Ersatz. Behalten, wenn geliefert. |
| `zweitname` | `string` | 0..* | Zusatz-/Zweitnamen; fuer erstes Routing zunaechst optional. |
| `regionalsprache` | `string` | 0..2 | Sprachvariante; fuer Bayreuth-Routing zunaechst ignorierbar. |

**Katalogdeutung der Widmungscodes:** 1301 Bundesautobahn, 1303 Bundesstrasse, 1305 Landes-/Staatsstrasse, 1306 Kreisstrasse, 1307 Gemeindestrasse, 9997 nicht oeffentliche Strasse, 9999 sonstige oeffentliche Strasse. Dies sind Codebedeutungen aus dem Katalog, nicht Beschreibungen im XSD.

## 6. Die drei weiteren XSDs

### `AX_Strassenverkehr` - Strassenverkehrsflaeche

- **XSD-Fakt:** `position: gml:SurfacePropertyType` ist geerbt; Feature-Eigenschaften: `funktion` 0..1 (`AX_Funktion_StrasseType`), `name` 0..1 (`AX_LagebezeichnungPropertyType`), `zweitname` 0..1 (string), `zustand` 0..1 (`AX_Zustand_StrasseType`). Zusaetzlich von `AX_TatsaechlicheNutzungType`: `datumDerLetztenUeberpruefung`, `qualitaetsangaben`, `istWeitereNutzung`, `ergebnisDerUeberpruefung`, jeweils 0..1.
- `name` ist hier kein einfacher String, sondern ein Lagebezeichnungs-Wrapper mit Choice `unverschluesselt` (string) oder `verschluesselt` (strukturierter Schluessel).
- **Katalogdeutung:** Flaechenobjekt, geeignet fuer Strassenflaechen/visuelle Abgrenzung, nicht als Routenkanten verwenden.

### `AX_Platz`

- **XSD-Fakt:** `position: gml:SurfacePropertyType`; `funktion` 0..1, `name` 0..1 (Lagebezeichnung-Wrapper), `strassenschluessel` 0..1 (string), `zweitname` 0..* und `regionalsprache` 0..2. Geerbte Pruef-/Qualitaetsfelder wie bei `AX_Strassenverkehr`.
- **Katalogdeutung:** Platzflaechen und deren Funktion; moeglicherweise relevant fuer ZOH/Platzbereiche. Ob ein bestimmter Platz enthalten ist, kann nur der GetFeature-Inhalt zeigen.

### `AX_Fahrwegachse`

- **XSD-Fakt:** `position: gml:CurvePropertyType`; `befestigung` 0..1, `breiteDesVerkehrsweges` 0..1 (integer), `markierung` 0..2, `name` 0..1 (string), `funktion` verpflichtend, `strassenschluessel` 0..1, `zweitname` 0..*, `befahrbarkeit` 0..1, `fahrtrichtung` 0..1 (boolean), `regionalsprache` 0..2.
- **Katalogdeutung:** kann angrenzende befahrbare Wege ergaenzen; `befahrbarkeit`, `funktion` und `fahrtrichtung` koennen beim spaeteren Busnetzfilter helfen. Nicht mit AX_Strassenachse verwechseln.

## 7. IDs und ZUSO-REO-Beziehungen

### Was die XSDs tatsaechlich deklarieren

- Jedes Objekt wird ueber die GML-Feature-Hierarchie abgeleitet; `gml:id` stammt aus `gml:AbstractFeatureType` und ist in den Objekt-XSDs nicht erneut lokal deklariert.
- `quellobjektID` ist ein optionaler einfacher String in `AA_ObjektType`. Es gibt in den sechs Dateien kein explizites Feld `OBJID`, `OBJART`, `OBJID_Z` oder `OBJART_Z`.
- `AX_Strasse` erbt die Mehrfachbeziehung `bestehtAus` aus `AA_ZUSOType`; deren anonymes Typmodell basiert auf `gml:AbstractFeatureMemberType` und `gml:AssociationAttributeGroup`.
- Achsen als REO erben `istTeilVon` aus `AA_ObjektType`; dies ist 0..* vom Typ `gml:ReferenceType`.
- Bei den AX_Strasse-spezifischen Properties ist `widmung` verpflichtend (kein `minOccurs="0"`); die uebrigen dort deklarierten Fachattribute sind optional.

### Fachliche Lesart und offene Instanzfrage

- **Katalogdeutung:** `bestehtAus` verbindet das ZUSO mit seinen REO-Bestandteilen; `istTeilVon` drueckt die inverse Zugehoerigkeit aus.
- Die XSD belegt Referenzmechanismen, aber nicht, ob die konkrete WFS-GML-Antwort inline Features, `xlink:href`-Verweise oder beides ausgibt. `gml:AssociationAttributeGroup` ist eingebunden; die konkrete Serialisierung muss an einem spaeteren GML-Feature geprueft werden.
- Routenattribute, die auf dem ZUSO liegen (`name`, `widmung`, `strassenschluessel`), muessen ueber diese Referenzen den REO-Achsen zugeordnet werden. Nicht per Namensgleichheit oder Geometrie-Naehe allein joinen.

## 8. Empfehlung fuer den ersten GetFeature-Abruf

Bei der ersten erlaubten Abfrage Roh-GML vollstaendig und unveraendert behalten. Fuer den ersten Arbeitsbestand empfehle ich folgende Properties nicht wegzufiltern:

**Unbedingt behalten**

- Feature-ID: GML `gml:id`.
- Geometrie: `position` der Achsen; `position` der Flaechen nur fuer den separaten visuellen Flaechenlayer.
- Relationen: `bestehtAus`, `istTeilVon` und die Referenzziele.
- Strassenidentitaet: `AX_Strasse.name`, `bezeichnung`, `strassenschluessel`, `widmung`, `fahrbahntrennung`, `internationaleBedeutung`.
- Routen-/Fahrbahnattribute: `fahrtrichtung`, `anzahlDerFahrstreifen`, `breiteDerFahrbahn`, `breiteDesVerkehrsweges`, `funktion`, `besondereVerkehrsbedeutung`, `besondereFahrstreifen`, `zustand`.
- Provenienz/Gueltigkeit: `quellobjektID`, `lebenszeitintervall`, `modellart`.

**Zunaechst ignorierbar fuer die Kern-Routenberechnung**

- Darstellungsinverse `inversZu_dientZurDarstellungVon_*`, `anlass`, `zeigtAufExternes`.
- `oberflaechenmaterial`, `zweitname`, `regionalsprache`, Oberflaechen-/Qualitaetspruefdetails der Flaechenobjekte; spaeter fuer Visualisierung, Lokalisierung oder Provenienz erneut bewerten.
- `traegtBeiZu`, `istAbgeleitetAus`, `hatDirektUnten` und `inversZu_hatDirektUnten` nur dann aus dem Arbeitsbestand auslassen, wenn sich im Probeexport bestaetigt, dass sie fuer die Strassen-ZUSO/REO-Referenzen nicht benoetigt werden. Roh-GML trotzdem erhalten.

Die erste Routengeometrie sollte auf den REO-Achsen beruhen; ZUSO liefert Namen/Klassifikation und die Verknuepfung. Strassenverkehrsflaechen und Plaetze bleiben zunaechst separate Flaechenlayer. Fehlende optionale Werte bedeuten unbekannt/nicht geliefert, nicht automatisch `false` oder `0`.

## 9. Quellen und offene Fragen

**Gepruefte lokale Schema-Dateien:**

- `docs/source/atkis/schemas/adv_AX_Strassenachse.xsd`
- `docs/source/atkis/schemas/adv_AX_Fahrbahnachse.xsd`
- `docs/source/atkis/schemas/adv_AX_Strasse.xsd`
- `docs/source/atkis/schemas/adv_AX_Strassenverkehr.xsd`
- `docs/source/atkis/schemas/adv_AX_Platz.xsd`
- `docs/source/atkis/schemas/adv_AX_Fahrwegachse.xsd`

**Fachliche Referenz:** AdV ATKIS Basis-DLM Objektartenkatalog 7.1.2: https://www.adv-online.de/sites/default/files/documents/2026-08/Objektartenkatalog_BasisDLM.html

Offen bis zu einem spaeteren GetFeature-Test: tatsaechliche Untergeometrien, Vorkommen/NULL-Anteile der optionalen Properties, GML-ID-Format und die konkrete Darstellung/Aufloesung von `bestehtAus` und `istTeilVon` im ausgelieferten Feature. In dieser Arbeit wurde kein GetFeature ausgefuehrt und nichts nach Roblox importiert.
