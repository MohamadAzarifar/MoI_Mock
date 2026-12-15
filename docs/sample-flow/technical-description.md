# NGO Register v1 — technical description

Status: v1 (warm-up) · 2026-11-22 · Audience: legacy team, new-UI team, architects

## 1. Purpose and scope

A new external UI is put in front of the legacy system without moving business logic
out of it. The legacy system — Goofy forms (EMF/GMF), jBPM 3.2 processes, Rhino JS server
scripts on Java 1.8 / Tomcat — stays the **only authority**: it describes the form,
validates every value, writes the data and starts the process.

v1 covers one screen: the applicant's first NGO registration.

| | v1 |
|---|---|
| Process / task | `NGO.P01.RegisterProcess` / `start` |
| Form | `NGO_F00_GeneralForm`, tabs NGO info + statute (50 fields, 37 submitted) |
| Action | `TemporaryEditRequestByApplicantBTN`: create NGO, save fields + addresses, start process |
| Out of scope | members, attachments, other tasks, multi-province scope, final submit, SSO |

## 2. Architecture

```
 Browser                  New system                                 Legacy (Tomcat :8083)
┌───────────────┐         ┌────────────────────────────────┐         ┌───────────────────────────────┐
│ Form renderer │ ──────► │ Web portal (Drupal, proposed)  │         │ REST endpoint (rest.resource) │
│ (generic JS)  │  HTTPS  │ BFF: forwards /form, /requests │ ──────► │  ngo-register-v1.js           │
└───────────────┘         │ keeps API key / token          │         │  ├ contract (embedded)        │
                          │ basic-info replica             │ ◄────── │  ├ validation (all rules)     │
                          └────────────────────────────────┘  push   │  └ DAF writes + jBPM start    │
                                                                     └───────────────────────────────┘
```

| Component | Responsibility | Business logic |
|---|---|---|
| Form renderer | Renders the contract generically; applies its declarative rules | none |
| BFF (backend for frontend) | Server-side proxy: holds credentials, same origin as the page (no CORS) | none |
| Basic-info replica | PublicCategory (9 groups) and GeoPos (4 levels), pushed by legacy | none |
| Legacy endpoint | Computes runtime flags, re-validates, writes, starts the process | **all** |

The web channel (Drupal + JS renderer + BFF) is the recommended option. The contract and
API do not depend on it: a mobile app (e.g. Flutter) could be added later with its own
renderer and BFF, without changing legacy.

## 3. The form contract

The contract is a JSON description of one form for one workflow task: tabs, fields
(binding variable, widget, label, required, validators), option sources and rules.

**Build chain (offline, repeated when the legacy form changes):**

1. `goofy_contract.py` reads the form XML and a task context file
   (`contexts/NGO.P01.RegisterProcess.json`: task, kept/excluded widgets, decisions).
2. Visibility/enabled expressions are **partially evaluated** with the task context:
   what can be decided becomes `true`/`false`; the rest stays a rule on a runtime flag
   (e.g. `!internationalNGO`).
3. `build.py` strips legacy internals (queries, raw expressions, hidden vars, script
   validators, ordering) and embeds the contract in `ngo-register-v1.js`.
4. The script is deployed to legacy and enabled by epic properties.

**Rule language** (declarative, no code): `true`/`false`, a flag (`internationalNGO`),
a negated flag, a not-null check, a field condition (`{field, equals: {group, code}}`),
`else`. Option lists use `include` / `exclude`, ordered `rules` (first match wins),
`autoSelect`, and cascades (`dependsOn`, `parentFrom`, `includeParentless`).

## 4. API

Base: `/epic-web/rest/api/ngo/v1/register`

| Call | Does |
|---|---|
| `GET /form` | Returns `contractVersion`, `flags` (computed per user by legacy), `tabs`, `fields`, `actions`, `values` (empty in v1) |
| `POST /requests` | `{requestId, contractVersion, values}` → validate everything, then create `NGO_Information` + `NGO_Statute`, save 4 addresses, track number `'0021'+seq`, start `NGO.P01.RegisterProcess` |

Responses: `201 {infoId, trackNumber, processInstanceId, message}`; errors always
`{errors: [{field, code, message}]}` with `401`, `404` (disabled), `409` (duplicate
`requestId`), `422` (validation), `500`.

## 5. Key design decisions

1. **Thin UI, legacy is the gate** — the UI validates only for comfort; legacy runs every
   contract validator plus 11 ported script rules.
2. **Codes, never ids** — PublicCategory always `{group, code}`; GeoPos by `GOEP_Code`.
3. **Payload = the 37 variables the legacy action reads**; unknown keys → `422`. Location:
   only the leaf `activityDistrict` is sent.
4. **Validate first, then write** — legacy has no rollback after `daf.save()` in a REST
   resource, so phase 1 checks and resolves everything, phase 2 only writes.
5. **`requestId`** — a new UUID per attempt, stored in the audit log; a repeat → `409`.
6. **Drafts live in the new UI** — no temp-save service in legacy.
7. **Runtime flags are opaque** — computed by legacy, only plugged into rules by the UI.
8. **Basic-info sync is push** — legacy calls endpoints of the new system; codes as keys,
   inactive instead of delete, idempotent, full initial load. No ordering in v1.
9. **Recommended refactoring** — one legacy service method shared by the form and the
   endpoint, instead of two copies of the logic.

## 6. Security

- **v1 warm-up (test/staging only, temporary):** shared API key (`X-Api-Key`), user's
  national code in `X-National-Code`, IP allowlist; enabled by `ngo.v1.enabled`.
  Known risk: a key holder can act as any user — accepted only under these limits.
- **Target:** service account + signed token (JWT) carrying the user's national code;
  later SSO.
- Credentials stay in the BFF, never in the browser.
- `infoId`, `taskName`, `processName` are never accepted from the client.
- Rate-limit `POST /requests` per user.

## 7. Open items and risks

| # | Item |
|---|---|
| 1 | Server-wide `Access-Control-Allow-Origin: *` on legacy — restrict (or remove, with a BFF) before production |
| 2 | Not yet verified on the server: `instanceof java.util.Map/List` on body values, return value of `process.newProcess`, numeric statute fields from strings, phone regex vs legacy `validatePhoneNumber` |
| 3 | Retry after a timeout may create a second registration (new `requestId` per attempt) — needs a status lookup later |
| 4 | Endpoint redeploy pending for the new URL |
| 5 | Contract versioning (form version + hash, `409` on mismatch) — later |
| 6 | Legacy form bugs noted: extra `)` in `ngoAddressCMP` enabled-expression; `match_scope` uses the wrong list |

## 8. Next steps

1. Redeploy the endpoint, enable it, run `GET /form` and a full `POST /requests` on test.
2. Rule spec + shared test cases (conformance suite for every renderer).
3. Demo renderer (standalone HTML/JS) on the real `GET /form` response.
4. BFF route + renderer block in Drupal.
5. Replace warm-up auth with service account + JWT; remove `CORS *`.
6. Later versions: members tab, attachments, other tasks, final submit.

## References

`README.md` (step-by-step guide), `api-v1-spec.md` (full API), `contract/` (contract), `basic-info.md` (lookup lists), `samples/` (example calls).
