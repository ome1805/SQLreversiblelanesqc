How to reproduce
1. Create a local database in MySQL: CREATE DATABASE osm_qc_portfolio;

2. Import data/usa_reversible_lanes.csv into the usa_reversible_lanes table using LOAD DATA INFILE (or the MySQL Workbench Table Data Import Wizard).

3. Open sql/osm_reversible_lanes_qc.sql and execute the queries sequentially.
# OpenStreetMap (OSM) Reversible Lanes — SQL Data Quality (QC) Audit

## Project Overview
This project is a SQL-based Data Quality (QC) audit performed on **325 road network segments** across the United States extracted from **OpenStreetMap (OSM)**. The objective is to identify tagging inconsistencies, schema deprecation, and routing logic conflicts in reversible traffic lanes (`lanes:reversible`, `oneway`, and `oneway:conditional`).

Accurate reversible-lane metadata is critical for navigation engines and routing algorithms (such as OSRM and Valhalla) to prevent illegal turn instructions and wrong-way routing during peak traffic hours.

---

## Tech Stack & Tools
* **Database Engine:** MySQL Server 26.7
* **SQL Client:** MySQL Workbench
* **Geospatial Data Source:** OpenStreetMap (via Overpass Turbo / Geofabrik extract)
* **Domain Standards:** OSM Wiki Tagging Guidelines (`lanes:reversible=*`, `oneway:conditional=*`)

---

## Dataset Schema (`usa_reversible_lanes`)
* **Total Records:** 325 road segments (`ways`)
* **Key Fields Audited:**
  * `osm_id`: Unique OpenStreetMap way identifier
  * `name`: Street or highway name
  * `highway`: Road classification (`motorway`, `primary`, `secondary`, `residential`, etc.)
  * `lanes`: Total number of traffic lanes
  * `lanes_reversible`: Number of lanes that change direction dynamically
  * `oneway`: Directional restriction (`yes`, `no`, `reversible`)
  * `oneway_conditional`: Time-based directional rules (e.g., `yes @ (Mo-Fr 07:00-09:00)`)

---

## Key QC Findings & Metrics

| QC Check | SQL Logic Applied | Records Flagged | % of Dataset | Operational Impact |
| :--- | :--- | :---: | :---: | :--- |
| **Directional Logic Conflict** | `oneway = 'yes' AND oneway_conditional = ''` | **1** | 0.3% | High — Contradictory routing rules (`osm_id: 54219346`, Smithfield Street). |
| **Deprecated Tagging Schema** | `oneway = 'reversible' AND lanes_reversible = ''` | **62** | 19.1% | Medium — Uses deprecated `oneway=reversible` tag instead of modern `lanes:reversible=*` standard. |
| **Numeric Format Compliance** | `GROUP BY lanes_reversible` | **98** | 30.2% | Clean — 100% of populated `lanes:reversible` tags strictly follow integer formatting (`1`). |
| **Lane Capacity Validation** | `lanes_reversible >= lanes` | **0** | 0.0% | Clean — No segments exceed total physical lane capacity. |

### Spotlight Case Study: `osm_id: 54219346` (Smithfield Street)
* **Issue:** Tagged as a permanent one-way street (`oneway = 'yes'`) while simultaneously containing `lanes_reversible = 1` with no schedule defined in `oneway_conditional`.
* **Recommended Fix (JOSM):** Verify local signage/imagery and either update `oneway=no` with `lanes:reversible=1` or append the valid time window to `oneway:conditional`.

---

## Repository Structure
```text
├── data/
│   └── usa_reversible_lanes.csv       # Raw OSM dataset (325 records)
├── sql/
│   └── osm_reversible_lanes_qc.sql    # Full SQL audit script (exploration, completeness & QC rules)
└── README.md                          # Project documentation and findings