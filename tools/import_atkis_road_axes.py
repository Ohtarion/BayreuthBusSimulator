#!/usr/bin/env python3
"""Convert a local ATKIS AX_Strassenachse GML response to a Luau data module.

Only Python's standard library is used. Source coordinates are preserved as
numeric lexical values in the generated Luau file (no CRS transformation).
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from decimal import Decimal, InvalidOperation
from pathlib import Path
from typing import Iterable

WFS_NS = "http://www.opengis.net/wfs/2.0"
GML_NS = "http://www.opengis.net/gml/3.2"
ADV_NS = "http://www.adv-online.de/namespaces/adv/gid/7.1"
XLINK_NS = "http://www.w3.org/1999/xlink"
EXPECTED_CRS = "urn:ogc:def:crs:EPSG::25832"
DEFAULT_SOURCE = Path(
    "docs/source/atkis/getfeature/"
    "probe_AX_Strassenachse_zoh-hbf_epsg25832_"
    "20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f.response.xml"
)
DEFAULT_OUTPUT = Path("src/shared/Data/ATKISRoadAxesData.lua")
NUMBER_RE = re.compile(r"^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$")
OPTIONAL_ATTRIBUTES = (
    "fahrtrichtung",
    "anzahlDerFahrstreifen",
    "breiteDerFahrbahn",
    "besondereVerkehrsbedeutung",
    "besondereFahrstreifen",
    "zustand",
    "funktion",
    "oberflaechenmaterial",
)


@dataclass(frozen=True)
class Coordinate:
    easting: str
    northing: str


@dataclass(frozen=True)
class AxisFeature:
    feature_id: str
    identifier: str | None
    coordinates: tuple[Coordinate, ...]
    attributes: dict[str, object]
    ist_teil_von: tuple[str, ...]


def qname(namespace: str, local_name: str) -> str:
    return f"{{{namespace}}}{local_name}"


def parse_decimal(token: str, context: str) -> Decimal:
    if not NUMBER_RE.fullmatch(token):
        raise ValueError(f"{context}: kein gueltiger numerischer Wert: {token!r}")
    try:
        value = Decimal(token)
    except InvalidOperation as exc:
        raise ValueError(f"{context}: Zahl kann nicht gelesen werden: {token!r}") from exc
    if not value.is_finite():
        raise ValueError(f"{context}: Koordinate ist nicht endlich: {token!r}")
    return value


def parse_feature(feature: ET.Element, index: int) -> AxisFeature:
    feature_id = feature.get(qname(GML_NS, "id"))
    if not feature_id:
        raise ValueError(f"Feature {index}: gml:id fehlt oder ist leer")

    identifier_node = feature.find(qname(GML_NS, "identifier"))
    identifier = (identifier_node.text or "").strip() if identifier_node is not None else None
    if identifier == "":
        identifier = None

    position = feature.find(qname(ADV_NS, "position"))
    if position is None:
        raise ValueError(f"Feature {feature_id}: adv:position fehlt")
    geometries = [node for node in position.iter() if node.tag in (qname(GML_NS, "LineString"), qname(GML_NS, "Curve"))]
    if len(geometries) != 1:
        raise ValueError(
            f"Feature {feature_id}: genau eine GML-LineString-Geometrie erwartet, "
            f"gefunden: {len(geometries)}"
        )
    geometry = geometries[0]
    if geometry.tag != qname(GML_NS, "LineString"):
        raise ValueError(f"Feature {feature_id}: erwartet gml:LineString, gefunden {geometry.tag}")
    if geometry.get("srsName") != EXPECTED_CRS:
        raise ValueError(
            f"Feature {feature_id}: unerwartetes srsName {geometry.get('srsName')!r}; "
            f"erwartet {EXPECTED_CRS!r}"
        )
    dimension = geometry.get("srsDimension", "2")
    if dimension != "2":
        raise ValueError(f"Feature {feature_id}: srsDimension={dimension!r}, erwartet '2'")

    pos_lists = geometry.findall(qname(GML_NS, "posList"))
    if len(pos_lists) != 1:
        raise ValueError(f"Feature {feature_id}: genau ein direktes gml:posList erwartet")
    raw_text = pos_lists[0].text or ""
    tokens = raw_text.split()
    if not tokens:
        raise ValueError(f"Feature {feature_id}: gml:posList ist leer")
    if len(tokens) % 2:
        raise ValueError(
            f"Feature {feature_id}: unvollstaendige 2D-Koordinatenliste "
            f"({len(tokens)} Werte; gerade Anzahl erforderlich)"
        )

    coordinates: list[Coordinate] = []
    for offset in range(0, len(tokens), 2):
        easting, northing = tokens[offset : offset + 2]
        pair_index = offset // 2 + 1
        parse_decimal(easting, f"Feature {feature_id}, Koordinatenpaar {pair_index}, Easting")
        parse_decimal(northing, f"Feature {feature_id}, Koordinatenpaar {pair_index}, Northing")
        coordinates.append(Coordinate(easting=easting, northing=northing))

    attributes: dict[str, object] = {}
    for name in OPTIONAL_ATTRIBUTES:
        node = feature.find(qname(ADV_NS, name))
        if node is None:
            continue
        text = (node.text or "").strip()
        if text == "":
            raise ValueError(f"Feature {feature_id}: vorhandenes Attribut {name} ist leer")
        if name == "fahrtrichtung":
            if text not in ("true", "false"):
                raise ValueError(f"Feature {feature_id}: {name} hat unerwarteten Booleschen Wert {text!r}")
            attributes[name] = text == "true"
        elif name == "breiteDerFahrbahn":
            parse_decimal(text, f"Feature {feature_id}, Attribut {name}")
            unit = node.get("uom")
            if not unit:
                raise ValueError(f"Feature {feature_id}: breiteDerFahrbahn ohne uom")
            attributes[name] = {"value": text, "uom": unit}
        else:
            if not text.isdigit():
                raise ValueError(f"Feature {feature_id}: Codeattribut {name} ist nicht ganzzahlig: {text!r}")
            attributes[name] = int(text)

    references = tuple(
        node.get(qname(XLINK_NS, "href"), "")
        for node in feature.findall(qname(ADV_NS, "istTeilVon"))
    )
    if any(not value for value in references):
        raise ValueError(f"Feature {feature_id}: istTeilVon ohne xlink:href")

    return AxisFeature(
        feature_id=feature_id,
        identifier=identifier,
        coordinates=tuple(coordinates),
        attributes=attributes,
        ist_teil_von=references,
    )


def parse_source(source: Path) -> tuple[str | None, list[AxisFeature], int]:
    try:
        tree = ET.parse(source)
    except (ET.ParseError, OSError) as exc:
        raise ValueError(f"Quelldatei kann nicht als XML gelesen werden: {source}: {exc}") from exc

    root = tree.getroot()
    if root.tag != qname(WFS_NS, "FeatureCollection"):
        raise ValueError(
            "XML-Root ist keine WFS-2.0-FeatureCollection: "
            f"{root.tag!r}; rohe Antwort wird nicht als Datensatz importiert"
        )

    timestamp = root.get("timeStamp")
    members = root.findall(qname(WFS_NS, "member"))
    features: list[AxisFeature] = []
    for index, member in enumerate(members, start=1):
        member_features = [child for child in list(member) if child.tag == qname(ADV_NS, "AX_Strassenachse")]
        if len(member_features) != 1:
            raise ValueError(
                f"wfs:member {index}: genau ein adv:AX_Strassenachse-Feature erwartet, "
                f"gefunden: {len(member_features)}"
            )
        features.append(parse_feature(member_features[0], index))

    returned = root.get("numberReturned")
    if returned is not None and returned.isdigit() and int(returned) != len(features):
        raise ValueError(
            f"numberReturned={returned}, tatsaechlich geparste Features={len(features)}"
        )
    ids = [feature.feature_id for feature in features]
    if len(set(ids)) != len(ids):
        duplicates = sorted({feature_id for feature_id in ids if ids.count(feature_id) > 1})
        raise ValueError("gml:id ist nicht eindeutig: " + ", ".join(duplicates))
    if not features:
        raise ValueError("FeatureCollection enthaelt keine AX_Strassenachse-Features")
    coordinate_count = sum(len(feature.coordinates) for feature in features)
    return timestamp, features, coordinate_count


def lua_string(value: str) -> str:
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    escaped = escaped.replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t")
    return '"' + escaped + '"'


def lua_value(value: object) -> str:
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, str):
        return lua_string(value)
    if isinstance(value, dict):
        fields = [f"{key} = {lua_value(item)}" for key, item in value.items()]
        return "{ " + ", ".join(fields) + " }"
    raise TypeError(f"Nicht unterstuetzter Luau-Wert: {type(value).__name__}")


def render_luau(source_label: str, timestamp: str | None, features: Iterable[AxisFeature]) -> str:
    feature_list = list(features)
    lines = [
        "-- Generated by tools/import_atkis_road_axes.py; do not edit by hand.",
        "-- Source coordinates are retained in EPSG:25832 without reprojection.",
        "local Data = {",
        "    source = {",
        f"        file = {lua_string(source_label)},",
        f"        retrievedAt = {lua_string(timestamp or 'unknown')},",
        '        provider = "Bayerische Vermessungsverwaltung",',
        '        service = "https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi",',
        '        license = "CC BY 4.0",',
        '        attribution = "Datenquelle: Bayerische Vermessungsverwaltung; Lizenz: CC BY 4.0",',
        "    },",
        "    epsg = 25832,",
        '    coordinateOrder = "Easting,Northing",',
        "    features = {",
    ]
    for feature in feature_list:
        lines.extend(
            [
                "        {",
                f"            id = {lua_string(feature.feature_id)},",
                f"            identifier = {lua_string(feature.identifier)}," if feature.identifier else "            identifier = nil,",
                "            coordinates = {",
            ]
        )
        for coordinate in feature.coordinates:
            # Keep each original decimal token exactly as it appeared in posList.
            lines.append(f"                {{ {coordinate.easting}, {coordinate.northing} }},")
        lines.extend(["            },", "            attributes = {"])
        for key, value in feature.attributes.items():
            lines.append(f"                {key} = {lua_value(value)},")
        lines.append("            },")
        if feature.ist_teil_von:
            lines.append("            references = {")
            lines.append("                istTeilVon = {")
            for reference in feature.ist_teil_von:
                lines.append(f"                    {lua_string(reference)},")
            lines.append("                },")
            lines.append("            },")
        lines.extend(["        },"])
    lines.extend(["    },", "}", "", "return Data", ""])
    return "\n".join(lines)


def build_report(source: Path, output: Path, timestamp: str | None, features: list[AxisFeature], coordinate_count: int) -> str:
    attr_counts = {
        name: sum(name in feature.attributes for feature in features)
        for name in OPTIONAL_ATTRIBUTES
    }
    ref_count = sum(len(feature.ist_teil_von) for feature in features)
    return "\n".join(
        [
            "ATKIS road axis import completed.",
            f"Source: {source.as_posix()}",
            f"Source timestamp: {timestamp or 'unknown'}",
            f"Output: {output.as_posix()}",
            f"Features parsed: {len(features)}",
            f"Unique gml:id values: {len({feature.feature_id for feature in features})}",
            f"Original 2D coordinate pairs: {coordinate_count}",
            f"Coordinate CRS: EPSG:25832 ({EXPECTED_CRS})",
            "Coordinate validation: every ordinate is numeric and every feature has complete 2D pairs.",
            f"Optional attributes present by feature: {json.dumps(attr_counts, sort_keys=True)}",
            f"istTeilVon references retained: {ref_count}",
            "Coordinate transformation: none; original decimal tokens retained.",
            "License attribution: Bayerische Vermessungsverwaltung, CC BY 4.0.",
            "Roblox Studio preview: not tested by this converter.",
        ]
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE, help="local raw WFS response XML")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="generated Luau ModuleScript path")
    args = parser.parse_args(argv)

    try:
        timestamp, features, coordinate_count = parse_source(args.source)
        source_label = args.source.as_posix()
        luau = render_luau(source_label, timestamp, features)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(luau, encoding="utf-8", newline="\n")
        print(build_report(args.source, args.output, timestamp, features, coordinate_count))
        return 0
    except (OSError, ValueError, TypeError) as exc:
        print(f"Import error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
