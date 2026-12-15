# Basic info (lookup lists) used by the v1 form

The new system keeps a **replica** of two legacy tables, pushed by legacy (see
`api-v1-spec.md` §3.3). Dropdowns and checkbox groups are filled from this replica.

- **PublicCategory**: always identified by **group + code**, e.g. `{"group": "NGOTYPE", "code": "NGOTYPE01"}`.
- **GeoPos**: identified by `GOEP_Code`, with a type (`DIVISION02..05`) and a parent.

## Lists used

| Field (`bind`) | Source | Filter rule in v1 | Depends on |
|---|---|---|---|
| `organization` | PublicCategory `NGOTYPE` | all except `NGOTYPE07` | — |
| `activityAxis` | PublicCategory `NGOAXIS` | if flag `internationalNGO`: only `NGOAXIS03` (auto-select); else all except `NGOAXIS03` | flag `internationalNGO` |
| `activityField` | PublicCategory `NGOAREA` | children of the selected `activityAxis`, **plus** entries with no parent | `activityAxis` |
| `activitySubject` | PublicCategory `NGOSUBJECT` | children of the selected `activityField`, **plus** entries with no parent | `activityField` |
| `boardType` | PublicCategory `MANAGETYPE` | if `internationalNGO`: only `MANAGETYPE01` (auto-select); else all | flag `internationalNGO` |
| `scope` | PublicCategory `SCOPE` | if `activityAxis` = `NGOAXIS03`: only `SCOPE00` (auto-select); else `SCOPE01`, `SCOPE03`, `SCOPE04` | `activityAxis` |
| `membershipList` | PublicCategory `NGO_membershipType` | all (multi-select) | — |
| `finSourceList` | PublicCategory `NGO_finSourceType` | all (multi-select) | — |
| `fiscalEnd`, `gamPeriod` | PublicCategory `SOLARMONTH` | all | — |
| `country` | GeoPos `DIVISION02` | all | — |
| `activityProvince` | GeoPos `DIVISION03` | all | — |
| `activityCity` | GeoPos `DIVISION04` | children of the selected province | `activityProvince` |
| `activityDistrict` | GeoPos `DIVISION05` | children of the selected city | `activityCity` |

The same rules are in the contract (`options` of each field) in machine-readable form.
This table is only a readable summary.

Total: **9 PublicCategory groups** and **4 GeoPos levels**.

## Rules for the UI

- **Filters**: apply `include` / `exclude` / `rules` from the contract to the replica list.
- **Cascades**: when a parent field changes, clear its children and reload their lists.
- **Auto-select**: when a rule says `autoSelect` and the filter leaves exactly one option,
  select it.
- **Location**: the user picks province → city → district, but **only `activityDistrict`
  is sent** (as its `GOEP_Code`). `country`, `activityProvince` and `activityCity` are
  UI-only.
- Legacy re-checks every submitted code against the same rules, so a code the UI should
  not have offered is rejected with `422`.

## What the replica needs per row

- PublicCategory: group code, `Code`, `Title`, parent as **group + code**, active flag.
- GeoPos: `GOEP_Code`, type code, parent's `GOEP_Code`, `GOEP_Name`, active flag.

## Sorting

No sort order is defined in v1 (decided 2026-11-22); the UI may sort lists as it likes.
