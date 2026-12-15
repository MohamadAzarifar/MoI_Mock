# NGO Register v1 — guide for the new UI team

This pack explains how the new UI shows the legacy **NGO registration** form and submits
it to the legacy system. Read it top to bottom once; then use the other files as reference.

## What is in this folder

| File | What it is |
|---|---|
| `README.md` | This guide (start here) |
| `technical-description.md` | Two-page overview: architecture, contract, API, decisions, security, open items |
| `api-v1-spec.md` | The agreed API specification (reference) |
| `contract/NGO_F00_GeneralForm.start.json` | The form contract: tabs, fields, rules — exactly what `GET /form` returns |
| `contract/NGO_F00_GeneralForm.start.md` | Readable table of the same contract |
| `basic-info.md` | The lookup lists (PublicCategory, GeoPos) and their filters |
| `samples/ngo-register-v1.http` | Ready-to-run calls for VS Code "REST Client" |
| `samples/request-body.json` | A full example submission |
| `samples/get-form-response.example.json` | Example `GET /form` response (built from the contract; flags are examples) |

---

## Step 1 — Understand the idea

- The legacy system owns the form and **all business logic**.
- The new UI **holds no business logic**. It:
  1. asks legacy for the form contract,
  2. renders it generically (no hand-written code per field),
  3. applies the contract's declarative rules (show/hide, enable, filter lists, cascades),
  4. sends the values.
- Legacy **re-validates everything** and is the only one that decides.
- **Codes, never ids**: lookup values are sent as codes (PublicCategory as
  `{"group", "code"}`, GeoPos as `GOEP_Code`). Database ids never cross systems.
- **Drafts are yours**: legacy has no "save draft" service in v1. Keep drafts in the new
  system if you need them; legacy only receives complete submissions.

v1 covers one screen: the applicant's **first registration** (process
`NGO.P01.RegisterProcess`, task `start`), tabs **اطلاعات سمن** and **اساسنامه**, and one
button **ثبت موقت متقاضی**.

## Step 2 — Get access (test / staging only)

v1 runs in a temporary **warm-up mode**:

| What | Value |
|---|---|
| Base URL | `http://<legacy-host>:8083/epic-web/rest/api/ngo/v1/register` (host from the legacy team) |
| Header `X-Api-Key` | shared test key — **ask the legacy team**; never put it in browser code or in git |
| Header `X-National-Code` | national code of the logged-in user (must exist in the legacy org chart) |
| Network | calls are accepted only from your **server** (IP allowlist) |

So: the browser talks to **your** backend, and your backend calls legacy. This is the
"Backend for Frontend" pattern; it keeps the key secret and avoids CORS problems.

Later (not v1) the API key + header are replaced by a **service account and a signed
token (JWT)** carrying the user's national code (`api-v1-spec.md` §4).

## Step 3 — Try the two calls

1. Install the VS Code extension **REST Client**.
2. Open `samples/ngo-register-v1.http` and set `@host`, `@apiKey`, `@nationalCode` at the top.
3. Click **Send Request** above call **1)**: you get the form (`200`).
4. Before call **2)**, replace every `<CHECK…>` code with real codes from your replica.
   ⚠️ Call 2 creates a **real** registration and starts a process on the test server; it
   cannot be undone. Each send uses a new `requestId` (`{{$guid}}`).
5. Call **3)** deliberately reuses call 2's `requestId` to show the `409` (duplicate)
   answer. A real client never does this.
6. Calls 4)–6) show error cases (`422`, `401`).

## Step 4 — Read the form: `GET /form`

Response (full example in `samples/get-form-response.example.json`):

```json
{
  "contractVersion": "NGO_F00_GeneralForm@1/start/v1",
  "flags":   { "internationalNGO": false, "appNationalCode": "0012345679", "ApplicantTask": true, "backEnabled": false, "showReport": false },
  "tabs":    [ { "name": "ngoSpecTBI", "path": ["اطلاعات سمن"], "visible": true }, … ],
  "fields":  [ … 50 fields … ],
  "actions": [ { "name": "TemporaryEditRequestByApplicantBTN", "caption": "ثبت موقت متقاضی", "visible": "appNationalCode != null", … } ],
  "values":  {}
}
```

- **`flags`** are computed by legacy for this user. Do not compute or interpret them;
  only plug them into the rules (Step 6). Their values change per user/case.
- **`values`** is empty in v1 (new registration).
- Always render from the response, not from a stored copy: the contract can change when
  the legacy form changes.

## Step 5 — Render the fields

Each field looks like this:

```json
{
  "name": "activityAxisCMBX",
  "bind": "activityAxis",
  "widget": "dropdown",
  "label": "موضوع فعالیت",
  "tab": "اطلاعات سمن",
  "required": true,
  "visible": true,
  "editable": "!internationalNGO",
  "validators": [ { "type": "required" } ],
  "options": { "source": "PublicCategory", "group": "NGOAXIS", "rules": [ … ] }
}
```

| Key | Meaning |
|---|---|
| `bind` | The field's key in `values` when you submit |
| `name` | Legacy widget id (use for debugging only) |
| `widget` | `textfield`, `textarea`, `dropdown`, `checkbox-group`, `datepicker` |
| `label` | Persian label; can be `null` (e.g. city/district next to province) — show a label of your own |
| `tab` | Tab caption; `""` = header area above the tabs |
| `required` | Must have a value |
| `visible`, `editable` | A rule (Step 6) |
| `validators` | Client-side checks (Step 7) |
| `options` | Where the list comes from (Step 6, `basic-info.md`) |
| `calendar` | `jalali` for date pickers |

Widget mapping: `dropdown` → single select; `checkbox-group` → multi-select (value is a
list); `datepicker` → Jalali date picker. Layout is RTL.

Fields with `editable: false` (header area: name, track number, …) are display-only and
empty in v1.

## Step 6 — Apply the rules

A rule (`visible`, `editable`, `actions[].visible`, `options.rules[].when`) is one of:

| Form | Example | True when |
|---|---|---|
| `true` / `false` | `true` | always / never |
| flag name | `"internationalNGO"` | that flag is `true` |
| negated flag | `"!internationalNGO"` | that flag is `false` |
| not-null check | `"appNationalCode != null"` | that flag has a value |
| field condition | `{"field": "activityAxis", "equals": {"group": "NGOAXIS", "code": "NGOAXIS03"}}` | that field's current value is that code |
| `"else"` | `"else"` | always (last rule in a list) |

**Option lists** (`options`):

- `source` + `group` (PublicCategory) or `geoType` (GeoPos): which replica list.
- `exclude` / `include`: remove / keep only these codes.
- `rules`: checked **in order; the first rule whose `when` is true applies** (its
  `include` / `exclude`). `autoSelect: true` → if exactly one option is left, select it.
- `dependsOn` / `parentFrom`: cascade — show only children of the chosen parent; when the
  parent changes, clear this field. `includeParentless: true` → also show entries with
  no parent.
- Sorting: no order is defined in v1; sort as you like (e.g. by title).

`basic-info.md` lists every list and filter in plain words.

## Step 7 — Validate in the UI (for good UX)

Contract validators:

| `type` | Check |
|---|---|
| `required` | value present |
| `max-length` | text length ≤ `value` |
| `number` | numeric; `integer: "true"` → whole number; optional `minimum-value` / `maximum-value` with `include-…-boundry` |
| `email` | valid e-mail |

Extra rules that legacy also enforces (not expressed in the contract in v1 — show them
in the UI as hints or checks if you like):

- `mainBoard` 5–20, `substitute` 2–5, `mainTrustee` 7–50, `mainInspector` 1–3, `subsInspector` 1–3
- `minToMeet` ≥ 1, `timeToInvite` ≥ 1
- `ngoName1`, `ngoName2`, `ngoName3` must all be different
- `NGOphnumber`, `ngoFax`: phone format
- if `boardType` = `MANAGETYPE01`: `membershipCondition` and at least one `membershipList` item are required
- if `activitySubject` = `other`: `ngoSubject` required (at least 3 characters)

UI validation is only for the user's comfort. **Legacy is the gate**: it runs every check
again and answers with `422` if something is wrong.

## Step 8 — Submit: `POST /requests`

```json
{
  "requestId": "<new UUID>",
  "contractVersion": "NGO_F00_GeneralForm@1/start/v1",
  "values": {
    "organization": { "group": "NGOTYPE", "code": "NGOTYPE01" },
    "activityDistrict": "<GOEP_Code>",
    "ngoName1": "…",
    "membershipList": [ { "group": "NGO_membershipType", "code": "…" }, { "group": "NGO_membershipType", "code": "…" } ],
    "mainBoard": 5,
    …
  }
}
```

Full example: `samples/request-body.json`.

- **Send only the 37 payload fields** (★ in `contract/…start.md`). Any other key → `422`.
  Do **not** send `country`, `activityProvince`, `activityCity` (UI-only) or the
  display-only header fields.
- Value formats:
  - text / number fields → string or number
  - `dropdown` on PublicCategory → `{"group", "code"}` (a bare code is rejected)
  - `activityDistrict` → plain `GOEP_Code` string
  - `checkbox-group` → list of `{"group", "code"}`
- **`requestId`**: a **new UUID for every attempt**, retries included. Legacy rejects a
  repeated `requestId` with `409` (protects against double sends).
  ⚠️ Known v1 limit: after a timeout you cannot tell whether the first attempt was
  registered, so a retry may create a second registration. Avoid automatic retries;
  disable the button while a request is running.
- Fields that are not editable under the current rules are ignored by legacy.

## Step 9 — Handle the response

Every error has the same shape:

```json
{ "errors": [ { "field": "ngoName1", "code": "required", "message": "تکمیل این فیلد الزامی است." } ] }
```

`field` is the `bind` of the field (or `null` for a general error). `message` is Persian
and can be shown to the user as-is.

| Status | Meaning | What the UI should do |
|---|---|---|
| `200` | form returned | render |
| `201` | registered: `{ infoId, trackNumber, processInstanceId, message }` | show `message` and `trackNumber`; clear the draft |
| `401` | bad API key or national code | configuration / login problem |
| `404` (`code: disabled`) | the service is switched off on legacy | show "service unavailable" |
| `409` (`code: duplicate`) | this `requestId` was already used | client bug: a new `requestId` must be generated for every attempt |
| `422` | validation errors | show each `message` next to its `field` |
| `500` | legacy error | show a general error; report the `requestId` to the legacy team |

Error `code`s you can get: `required`, `maxLength`, `number`, `integer`, `range`, `email`,
`phone`, `code` (invalid / not allowed list value), `unknown` (field not accepted),
`rule` (one of the extra rules in Step 7), `invalid`, `duplicate`, `user` (applicant not in
the legacy org chart), `unauthorized`, `disabled`, `internal`.

## Step 10 — Basic-info replica

The lists in `basic-info.md` (9 PublicCategory groups, 4 GeoPos levels) live in **your**
system. Legacy **pushes** changes to endpoints that you expose (`api-v1-spec.md` §3.3).
Rows are identified by codes, disabled rows are sent as inactive (not deleted), calls
must be safe to retry, and there must be a full initial load. Detailed design is up to
both teams.

## Checklist before demo / go-live

- [ ] API key and calls to legacy only on your server, never in the browser
- [ ] Fields rendered from the contract, no per-field code
- [ ] Rules, filters, cascades and auto-select work (try `internationalNGO` true and false)
- [ ] Only the 37 payload fields are sent; codes as `{group, code}`
- [ ] New `requestId` for every attempt; no automatic retries; button disabled while sending
- [ ] `422` errors shown next to the right fields
- [ ] RTL layout and Jalali date picker

## Not in v1

Founding members tab, attachments, other tasks of the process, multi-province scope
(`SCOPE02`), final submit, draft loading from legacy, contract version check, SSO.

## Questions

Ask the legacy team. Reference: `api-v1-spec.md` (§2 describes legacy internals and can
be skipped by the UI team).
