# NGO_F00_GeneralForm — task `start` (contract, readable view)

Generated from `NGO_F00_GeneralForm.start.json` — the JSON is the source of truth.

50 fields (40 editable), 1 action(s).

Columns `editable` / `visible`: `yes`, `no`, a flag expression (e.g. `!internationalNGO`), or `field = code` (true when that field currently holds that code). ★ = sent in `POST /requests`.

| tab | label | bind | ★ | widget | required | editable | visible | options | validators |
|---|---|---|---|---|---|---|---|---|---|
|  | نام سمن: | `selectedName` |  | textfield |  | no | yes |  | max-length(100) |
|  | شماره پرونده: | `trackNumber` |  | textfield |  | no | yes |  | max-length(20) |
|  | ساختار سازمانی: | `board` |  | textfield |  | no | yes |  | max-length(20) |
|  | مدیرعامل: | `ceoName` |  | textfield |  | no | yes |  | max-length(40) |
|  | نماینده سمن: | `ngoApplicantFullName` |  | textfield |  | no | yes |  | max-length(50) |
|  | تلفن نماینده: | `ngoApplicantCellphone` |  | textfield |  | no | yes |  | max-length(12) |
|  | تاریخ ثبت درخواست: | `requestDate` |  | datepicker |  | no | yes |  | calendar: jalali |
| اطلاعات سمن | نوع سازمان مردم نهاد | `organization` | ★ | dropdown | yes | yes | yes | PublicCategory:NGOTYPE (filtered) |  |
| اطلاعات سمن | بیان مساله | `ngoReason` | ★ | textarea | yes | yes | yes |  | max-length(4000) |
| اطلاعات سمن | نام پیشنهادی 1 سمن | `ngoName1` | ★ | textfield | yes | yes | yes |  | max-length(100) |
| اطلاعات سمن | نام پیشنهادی 2 سمن | `ngoName2` | ★ | textfield | yes | yes | yes |  | max-length(100) |
| اطلاعات سمن | نام پیشنهادی 3 سمن | `ngoName3` | ★ | textfield | yes | yes | yes |  | max-length(100) |
| اطلاعات سمن | هدف | `ngoObjective` | ★ | textarea | yes | yes | yes |  | max-length(4000) |
| اطلاعات سمن | موضوع فعالیت | `activityAxis` | ★ | dropdown | yes | !internationalNGO | yes | PublicCategory:NGOAXIS (filtered) |  |
| اطلاعات سمن | حوزه فعالیت | `activityField` | ★ | dropdown | yes | yes | yes | PublicCategory:NGOAREA ← activityAxis |  |
| اطلاعات سمن | محور فعالیت | `activitySubject` | ★ | dropdown | yes | yes | yes | PublicCategory:NGOSUBJECT ← activityField |  |
| اطلاعات سمن | شیوه اجرا | `ngoExecutive` | ★ | textarea | yes | yes | yes |  | max-length(4000) |
| اطلاعات سمن | — | `ngoSubject` | ★ | textfield |  | activitySubject = other | yes |  | max-length(40) |
| اطلاعات سمن | ساختار سازمانی | `boardType` | ★ | dropdown | yes | yes | yes | PublicCategory:MANAGETYPE (filtered) |  |
| اطلاعات سمن | — | `requestForReview` |  | textfield |  | no | yes |  | max-length(50) |
| اطلاعات سمن | نام سمن | `ngoSelectedName` |  | textfield |  | no | yes |  | max-length(100) |
| اطلاعات سمن | پست الکترونیک سمن | `NGOmail` | ★ | textfield | yes | yes | yes |  | email, max-length(200) |
| اطلاعات سمن | محدوده فعالیت تشکل | `scope` | ★ | dropdown | yes | !internationalNGO | yes | PublicCategory:SCOPE (filtered) ← activityAxis |  |
| اطلاعات سمن | کشور | `country` |  | dropdown | yes | yes | internationalNGO | GeoPos:DIVISION02 |  |
| اطلاعات سمن | شماره تلفن سمن | `NGOphnumber` | ★ | textfield | yes | yes | yes |  | max-length(11) |
| اطلاعات سمن | استان محل دفتر اصلی | `activityProvince` |  | dropdown | yes | yes | yes | GeoPos:DIVISION03 |  |
| اطلاعات سمن | — | `activityCity` |  | dropdown | yes | yes | yes | GeoPos:DIVISION04 ← activityProvince |  |
| اطلاعات سمن | — | `activityDistrict` | ★ | dropdown | yes | yes | yes | GeoPos:DIVISION05 ← activityCity |  |
| اطلاعات سمن | شماره فکس سمن | `ngoFax` | ★ | textfield | yes | yes | yes |  | max-length(11) |
| اطلاعات سمن | آدرس کامل سمن | `permanentAddress` | ★ | textfield | yes | yes | yes |  | max-length(250) |
| اطلاعات سمن | کدپستی | `poBox` | ★ | textfield | yes | yes | yes |  | number, max-length(10) |
| اساسنامه | شرایط عضویت عمومی | `membershipConditionPub` |  | textarea |  | no | yes |  | max-length(590) |
| اساسنامه | شرایط عضویت مجمعی | `membershipCondition` | ★ | textarea |  | yes | yes |  | max-length(590) |
| اساسنامه | انواع عضویت | `membershipList` | ★ | checkbox-group |  | yes | yes | PublicCategory:NGO_membershipType |  |
| اساسنامه | تعداد اعضای اصلی هیئت مدیره | `mainBoard` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | تعداد اعضای علی البدل هیئت مدیره | `substitute` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | تعداد اعضای اصلی مجمع امنا | `mainTrustee` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | تعداد بازرسان اصلی | `mainInspector` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | تعداد بازرسان علی البدل | `subsInspector` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | حداقل زمان دعوت اعضای هیئت مدیره به جلسه | `minToMeet` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | حداقل زمان دعوت اعضا به مجامع عمومی | `timeToInvite` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | منبع درآمد*: | `finSourceList` | ★ | checkbox-group |  | yes | yes | PublicCategory:NGO_finSourceType |  |
| اساسنامه | فاصله زمانی جلسات هیات مدیره | `monthlyMeet` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | میزان داریی منقول و غیر منقول | `property` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | تعداد غیبت مجاز متوالی اعضا هیئت مدیره | `consAbsence` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | پایان سال مالی | `fiscalEnd` | ★ | dropdown | yes | yes | yes | PublicCategory:SOLARMONTH |  |
| اساسنامه | تعداد غیبت مجاز متناوب اعضا هیئت مدیره | `altAbsence` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | بازه تشکیل مجمع در زبانه اساسنامه | `gamPeriod` | ★ | dropdown | yes | yes | yes | PublicCategory:SOLARMONTH |  |
| اساسنامه | سقف مجاز معاملات هیئت مدیره بدون کسب اجازه مجمع عمومی | `allowTrans` | ★ | textfield | yes | yes | yes |  | number, max-length(20) |
| اساسنامه | نام روزنامه منتخب | `newspaper` | ★ | textfield | yes | yes | yes |  | max-length(50) |

## Actions

- ثبت موقت متقاضی `TemporaryEditRequestByApplicantBTN` — visible when `appNationalCode != null`
