#!/usr/bin/env python3
"""Offline tests for the Minya Overpass parser and reference-safe merge."""

import unittest

import fetch_osm_region


def _station(
    station_id,
    name_ar,
    name_en,
    latitude,
    longitude,
    source,
    source_ref,
):
    return {
        "id": station_id,
        "name_ar": name_ar,
        "name_en": name_en,
        "city": "Minya",
        "country": "EG",
        "lat": latitude,
        "lng": longitude,
        "types": ["train"],
        "source": source,
        "source_ref": source_ref,
    }


def _line(line_id, station_ids, source, source_ref):
    return {
        "id": line_id,
        "name_ar": "",
        "name_en": line_id,
        "transport_type": "train",
        "company": "",
        "city": "Minya",
        "country": "EG",
        "station_ids": station_ids,
        "source": source,
        "source_ref": source_ref,
    }


class FetchMinyaDataTests(unittest.TestCase):
    def test_parser_builds_source_tagged_stations_and_route_lines(self):
        parsed = fetch_osm_region.parse_overpass(
            [
                {
                    "type": "node",
                    "id": 11,
                    "lat": 28.0,
                    "lon": 30.8,
                    "tags": {
                        "railway": "station",
                        "name:ar": "محطة",
                        "name:en": "Station",
                    },
                },
                {
                    "type": "node",
                    "id": 12,
                    "lat": 28.1,
                    "lon": 30.9,
                    "tags": {
                        "highway": "bus_stop",
                        "name": "Second stop",
                    },
                },
                {
                    "type": "relation",
                    "id": 77,
                    "tags": {
                        "route": "bus",
                        "name:en": "Local bus",
                        "ref": "B1",
                    },
                    "members": [
                        {"type": "node", "ref": 11, "role": "stop"},
                        {"type": "node", "ref": 12, "role": "platform"},
                    ],
                },
                {
                    "type": "node",
                    "id": 11,
                    "lat": 28.0,
                    "lon": 30.8,
                },
            ]
        )

        self.assertEqual(len(parsed["stations"]), 2)
        first = parsed["stations"][0]
        self.assertEqual(first["country"], "EG")
        self.assertEqual(first["source_ref"], "osm_eg-minya:node/11")
        self.assertEqual(first["name_ar"], "محطة")
        self.assertEqual(parsed["lines"][0]["id"], "osm_line_relation_77")
        self.assertEqual(
            parsed["lines"][0]["station_ids"],
            ["osm_node_11", "osm_node_12"],
        )

    def test_merge_deduplicates_station_and_remaps_line_references(self):
        official_source = {
            "id": "test_source",
            "name": "Test source",
            "publisher": "Test publisher",
            "url": "https://example.test",
            "license": "Test",
            "type": "official",
            "retrieved_at": "2026-01-01",
        }
        dataset = {
            "meta": {
                "sources": [official_source],
                "counts": {"stations": 2, "lines": 1, "routes": 0},
            },
            "stations": [
                _station(
                    "eg_station_1",
                    "محطة",
                    "Station",
                    28.0,
                    30.8,
                    "official",
                    "test_source:one",
                ),
                _station(
                    "eg_station_2",
                    "أخرى",
                    "Other",
                    28.1,
                    30.9,
                    "official",
                    "test_source:two",
                ),
            ],
            "lines": [
                _line(
                    "existing_line",
                    ["eg_station_1", "eg_station_2"],
                    "official",
                    "test_source:line",
                )
            ],
            "routes": [],
        }
        source_config = {
            "transit_sources": [official_source],
            "ai_data_source": "synthetic",
        }
        new_stations = [
            _station(
                "osm_node_11",
                "محطة",
                "Station",
                28.0001,
                30.8,
                "osm",
                "osm_eg-minya:node/11",
            ),
            _station(
                "osm_node_12",
                "ثالثة",
                "Third",
                28.2,
                30.95,
                "osm",
                "osm_eg-minya:node/12",
            ),
        ]
        new_lines = [
            _line(
                "osm_line_relation_77",
                ["osm_node_11", "osm_node_12"],
                "osm",
                "osm_eg-minya:relation/77",
            )
        ]

        report = fetch_osm_region.merge_fetched_records(
            dataset,
            source_config,
            new_stations,
            new_lines,
        )

        self.assertEqual(report["duplicate_groups_merged"][0]["kept_id"], "eg_station_1")
        self.assertEqual(
            dataset["lines"][1]["station_ids"],
            ["eg_station_1", "osm_node_12"],
        )
        station_ids = {station["id"] for station in dataset["stations"]}
        self.assertTrue(
            all(
                station_id in station_ids
                for line in dataset["lines"]
                for station_id in line["station_ids"]
            )
        )
        self.assertEqual(dataset["meta"]["counts"]["stations"], 3)
        self.assertIn(
            fetch_osm_region.SOURCE_ID,
            {source["id"] for source in source_config["transit_sources"]},
        )

    def test_query_contains_requested_minya_bbox_and_transport_tags(self):
        query = fetch_osm_region.build_query()
        self.assertIn(fetch_osm_region.BBOX, query)
        self.assertIn("railway", query)
        self.assertIn("public_transport", query)
        self.assertIn("highway", query)
        self.assertIn("minibus", query)
        self.assertIn("out body center", query)

    def test_custom_overpass_endpoints_run_before_unique_fallbacks(self):
        custom = "https://overpass.example.test/api/interpreter"
        self.assertEqual(
            fetch_osm_region.overpass_endpoints(
                (custom, fetch_osm_region.OVERPASS_URL)
            ),
            (
                custom,
                fetch_osm_region.OVERPASS_URL,
                *fetch_osm_region.FALLBACK_OVERPASS_URLS,
            ),
        )


if __name__ == "__main__":
    unittest.main()
