import '../../../core/localization/catalog.dart';

class NgoWizardStep {
  const NgoWizardStep({
    required this.id,
    required this.title,
    required this.binds,
    this.kind = NgoStepKind.fields,
  });
  final String id;
  final String title;
  final List<String> binds;
  final NgoStepKind kind;
}

enum NgoStepKind { intro, fields, review, payment }

/// Full-contract fields, regrouped into a progressive mobile wizard.
const ngoWizardSteps = <NgoWizardStep>[
  NgoWizardStep(id: 'intro', title: L.message743, binds: [], kind: NgoStepKind.intro),
  NgoWizardStep(
    id: 'identity',
    title: L.message745,
    binds: ['organization', 'ngoName1', 'ngoName2', 'ngoName3'],
  ),
  NgoWizardStep(
    id: 'activity',
    title: L.message746,
    binds: ['activityAxis', 'activityField', 'activitySubject', 'ngoSubject'],
  ),
  NgoWizardStep(
    id: 'goals',
    title: L.message747,
    binds: ['ngoReason', 'ngoObjective', 'ngoExecutive'],
  ),
  NgoWizardStep(
    id: 'structure',
    title: L.message748,
    binds: ['boardType', 'scope'],
  ),
  NgoWizardStep(
    id: 'contact',
    title: L.message749,
    binds: [
      'country',
      'activityProvince',
      'activityCity',
      'activityDistrict',
      'NGOphnumber',
      'ngoFax',
      'NGOmail',
      'permanentAddress',
      'poBox',
    ],
  ),
  NgoWizardStep(
    id: 'members',
    title: L.message750,
    binds: [
      'membershipCondition',
      'membershipList',
      'mainBoard',
      'substitute',
      'mainTrustee',
      'mainInspector',
      'subsInspector',
    ],
  ),
  NgoWizardStep(
    id: 'finance',
    title: L.message751,
    binds: [
      'minToMeet',
      'timeToInvite',
      'finSourceList',
      'monthlyMeet',
      'property',
      'consAbsence',
      'fiscalEnd',
      'altAbsence',
      'gamPeriod',
      'allowTrans',
      'newspaper',
    ],
  ),
  NgoWizardStep(
    id: 'review',
    title: L.message752,
    binds: [],
    kind: NgoStepKind.review,
  ),
  NgoWizardStep(
    id: 'payment',
    title: L.message753,
    binds: [],
    kind: NgoStepKind.payment,
  ),
];

String fallbackLabel(String bind) => switch (bind) {
  'activityProvince' => L.message756,
  'activityCity' => L.message757,
  'activityDistrict' => L.message758,
  'ngoSubject' => L.message759,
  'country' => 'کشور',
  _ => bind,
};
