# NGO Register — REST API v1 (warm-up)

Status: **v1 decisions made, ready for the legacy team** · 2026-11-20

## 1. Scope

| | v1 |
|---|---|
| Process | `NGO.P01.RegisterProcess` |
| Task | `start` (no task yet: `taskName = null`, `processName = 'register'`) |
| Form | `NGO_F00_GeneralForm` v1 |
| Tabs | `ngoSpecTBI` (NGO info), `statementTAB` (statute) |
| Excluded | `memberTAB`, `goalsAndPlansTBI`, `answersTBI`, `selectedReportCMBX`, all buttons but one |
| Action | `TemporaryEditRequestByApplicantBTN` ("ثبت موقت متقاضی") |
| Contract | `contract/NGO_F00_GeneralForm.start.json` (generated; readable view in `.md`) |

Principle: the new UI holds **no business logic**. It renders the contract, applies its
declarative rules (visibility, option filters, cascades), and sends values. The legacy
system is the only authority and re-validates everything.

## 2. What the action does in v1

Legacy today needs an `infoId` created earlier by `searchBTN` (adding the first board
member). In v1 the endpoint does both steps in **one transaction**:

1. **Create** (logic from `searchBTN`, branch `register && taskName == null && infoId == null`):
   - new `NGO_Information`, `lastStatus_PC_REF = NGOREQREGSTAT/CREATED`, `statusDate = now`
   - new `NGO_Statute` linked by `info_REF`
   - `agentNationalCode` = national code of the **authenticated user**
2. **Save + start process** (logic from `TemporaryEditRequestByApplicantBTN`):
   - write NGO_Information, NGO_Statute and 4 addresses (phone `ADDRESSTYPE17`,
     fax `ADDRESSTYPE26`, email `ADDRESSTYPE18`, PO box `ADDRESSTYPE32`)
   - `requestType = GMT_processType/register`, `requestStatus = NGO_requestStatus/convertReqTempSaved`
   - `trackNumber = '0021' + nextSequence('NGOREG')`
   - `process.newProcess('NGO.P01.RegisterProcess', 'UpdateRegisteredForm', {infoId,
     Description, ngoApplicant, trackCode, FileNumber, hearingItteration: 1, submitted: true})`

Recommendation: implement as **one legacy service method** reused by the form and the
endpoint, instead of copying the scripts. If that is not possible now, port the two
scripts into one server-side handler and mark them as the single place to change.

## 3. Endpoints

Base: `/epic-web/rest/api/ngo/v1/register` (e.g. `GET /epic-web/rest/api/ngo/v1/register/form`)

### 3.1 `GET /form`

Returns the contract for `start` plus runtime values computed by legacy.

```json
{
  "contractVersion": "NGO_F00_GeneralForm@1/start/v1",
  "flags": {
    "internationalNGO": false,
    "appNationalCode": "<from auth>",
    "ApplicantTask": true,
    "backEnabled": false,
    "showReport": false
  },
  "fields": [ "...from contract/NGO_F00_GeneralForm.start.json..." ],
  "values": {}
}
```

- Flags are evaluated by legacy (values above are examples, not constants — e.g.
  `internationalNGO` is not always false). The UI never computes or interprets them;
  it only plugs them into the contract's declarative rules.
- `appNationalCode` must be non-null, otherwise the only action is hidden.
- `values` is empty in v1 (new registration; no draft loading).

### 3.2 `POST /requests`

Submits the form: runs the action of §2 (create + save + start process). This is **not**
a draft/temporary-save service — **drafts live only in the new UI** (if needed); legacy
receives only complete submissions.

Request (codes, not DB ids — see §5):

```json
{
  "requestId": "uuid (idempotency key)",
  "contractVersion": "NGO_F00_GeneralForm@1/start/v1",
  "values": {
    "organization": {"group": "NGOTYPE", "code": "NGOTYPE01"},
    "activityAxis":    {"group": "NGOAXIS",    "code": "NGOAXIS01"},
    "activityField":   {"group": "NGOAREA",    "code": "…"},
    "activitySubject": {"group": "NGOSUBJECT", "code": "…"},
    "scope":     {"group": "SCOPE",      "code": "SCOPE01"},
    "boardType": {"group": "MANAGETYPE", "code": "MANAGETYPE01"},
    "activityDistrict": "<GOEP_Code> (leaf only; see §5.4)",
    "ngoName1": "…", "ngoName2": "…", "ngoName3": "…",
    "ngoSubject": "…", "ngoObjective": "…", "ngoExecutive": "…", "ngoReason": "…",
    "permanentAddress": "…", "NGOphnumber": "…", "ngoFax": "…", "NGOmail": "…", "poBox": "…",
    "gamPeriod": {"group": "SOLARMONTH", "code": "SOLARMONTH01"}, "newspaper": "…", "membershipCondition": "…",
    "mainBoard": 5, "substitute": 2, "mainTrustee": 0, "mainInspector": 1, "subsInspector": 1,
    "minToMeet": 0, "timeToInvite": 0, "monthlyMeet": 0, "consAbsence": 0, "altAbsence": 0,
    "property": "…", "allowTrans": "…", "fiscalEnd": {"group": "SOLARMONTH", "code": "SOLARMONTH12"},
    "membershipList": [{"group": "NGO_membershipType", "code": "…"}, {"group": "NGO_membershipType", "code": "…"}],
    "finSourceList":  [{"group": "NGO_finSourceType",  "code": "…"}, {"group": "NGO_finSourceType",  "code": "…"}]
  }
}
```

Response `201`:

```json
{ "infoId": "…", "trackNumber": "0021xxxxxx", "processInstanceId": "…",
  "message": "درخواست با کد رهگیری جدید … به کارتابل نماینده سمن … منتقل شد." }
```

Response `422` (validation; same shape for every endpoint):

```json
{ "errors": [ { "field": "ngoName1", "code": "required", "message": "…" } ] }
```

Rules:
- **Payload = the 37 variables the legacy action reads** (list above); unknown keys → `422`.
- Legacy enforces **all** validators from the contract — required, number, max-length,
  date-range, email, script validators. (In the legacy form they run on the client before
  the button fires; with the new UI the endpoint is the only gate.) Every code is
  re-checked against its `optionRules` (filters and parents).
- `requestId`: a **new UUID for every attempt**, retries included. A repeated `requestId`
  is rejected with `409` (guards against double sends / replays). Known risk: after a
  timeout the UI cannot tell whether the first attempt succeeded, so a retry may create a
  second registration — to be handled in a later version (e.g. a status lookup).
- `contractVersion`: a fixed string in v1, not checked. Later (§5.9): mismatch → `409`
  so the UI reloads the contract.

### 3.3 Lookups (replicated in the new system)

- Groups used in v1: PublicCategory `NGOTYPE`, `NGOAXIS`, `NGOAREA`, `NGOSUBJECT`,
  `MANAGETYPE`, `SCOPE`, `SOLARMONTH`, `NGO_membershipType`, `NGO_finSourceType`;
  GeoPos `DIVISION02..05`.
- Replica must keep: `CategoryGroupID.Code` + `Code` (the key), `Title`, `ParentID` (PublicCategory);
  `GOEP_Code`, `GOEP_PC_GEOTP.Code`, `GOEP_Parent` (as parent's `GOEP_Code`), `GOEP_Name`
  (GeoPos); PublicCategory `ParentID` as the parent's **group + code**;
  plus an active/end-date flag.
- **Sync is push (decided 2026-11-20).** The new system exposes endpoints to receive
  basic-info updates; legacy calls them whenever PublicCategory or GeoPos changes.
  Legacy stays the source of truth.
- High-level expectations (detailed design left to the teams):
  - rows identified by their codes (group + code / `GOEP_Code`); the new system may
    also store the legacy id (e.g. for faster lookups) — its own design choice — but the
    API contract between the systems uses codes
  - disabled codes are sent as inactive, not deleted
  - safe to retry (idempotent)
  - an initial full load, and a way to repair missed updates
  - a failed call must not block or lose an edit on the legacy side

## 4. Security

- **Caller identity — v1 warm-up mode (decided 2026-11-20). TEMPORARY, will be replaced
  by option A below:**
  - the user's national code is sent in a **header** (e.g. `X-National-Code`), never in
    the URL (URLs end up in server, proxy and browser logs)
  - the endpoint requires a **shared API key** and accepts calls only from the new
    system's server (**IP allowlist**)
  - enabled only in **test / staging**, not production
  - known risk while in this mode: any holder of the API key can act as any national
    code — acceptable only because of the restrictions above
- **Caller identity — target (option A):** the new system calls legacy as a
  **trusted service account** and passes the logged-in user's national code in a
  **signed token** (e.g. a JWT). Legacy verifies the signature and takes
  `appNationalCode` / `agentNationalCode` from that token only, never from the request
  body. Details (key exchange, claims, expiry) are left to the teams. Later versions may
  move to a shared identity provider (SSO).
- `infoId`, `taskName`, `processName` are never accepted from the client in v1.
- Rate-limit `POST /requests` per user (each call starts a process and a tracking number).

## 5. Decisions (2026-11-20)

1. **Codes, never ids:** all basic-info tables have fixed codes; DB ids never leave the
   legacy system.
   - **PublicCategory is always identified by group + code, everywhere** (payload,
     responses, contract, replica, parent references, sync):
     `{"group": "NGOTYPE", "code": "NGOTYPE01"}`. A bare code is rejected (`422`).
     The endpoint checks the group matches the field's group in the contract.
   - GeoPos by `GOEP_Code`.
2. **`SCOPE02` (multi-province)** is **removed from v1 options** (it needs `province01..05`
   from the excluded provinces popup).
3. **`approvalDate`** is sent as **null**, as legacy does today.
4. **Location is a tree; only the leaf is stored.** The user picks top-down
   (`activityProvince` → `activityCity` → `activityDistrict`) only to filter; the payload
   carries **only `activityDistrict`**, saved as `district_GEO_REF`. Parents are derived
   later by walking up `GOEP_Parent` (e.g. to prefill the cascade when loading a draft).
   `activityProvince` / `activityCity` are UI-only and are not in the payload.
   Note: `country` (DIVISION02) is not a parent of province in the legacy query and is
   not saved by this action either; it is UI-only in v1.
5. **No members in v1:** creating an NGO without founding members is accepted for the
   warm-up.
6. **Users exist:** v1 assumes the applicant already exists in the legacy org chart
   (`oc.getPersonByNationalCode`, `oc.getPersonDefaultActorId`). No user provisioning.
7. **No temp-save service:** drafts are kept by the new UI; the endpoint only accepts
   full submissions and enforces every validator.
8. **Runtime flags are opaque to the UI:** `internationalNGO` etc. come from legacy in
   `GET /form`; the new UI knows nothing about legacy internals in v1.
9. **Contract versioning (later, not implemented in v1):** `contractVersion` = form
   `version` attribute + hash of the generated contract; regenerate whenever the EMF
   form changes.
