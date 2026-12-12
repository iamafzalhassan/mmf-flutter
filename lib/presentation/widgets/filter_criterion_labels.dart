import 'package:mmf/domain/entities/filter_criterion.dart';
import 'package:mmf/domain/entities/form_options.dart';

extension FilterCriterionLabels on FilterCriterion {
  String get label => switch (this) {
    FilterCriterion.civilStatus => 'Civil Status',
    FilterCriterion.gender => 'Gender',
    FilterCriterion.madarasa => 'Madarasa Education',
    FilterCriterion.ownership => 'House Ownership',
    FilterCriterion.qualification => 'Professional Qualification',
    FilterCriterion.relationship => 'Relationship',
    FilterCriterion.route => 'Route',
    FilterCriterion.schoolEducation => 'School Education',
    FilterCriterion.specialNeed => 'Special Needs',
    FilterCriterion.status => 'Status',
    FilterCriterion.ulama => 'Ulama Qualification',
  };

  List<String> get options => switch (this) {
    FilterCriterion.civilStatus => FormOptions.civilStatuses,
    FilterCriterion.gender => FormOptions.genders,
    FilterCriterion.madarasa => FormOptions.madarasa,
    FilterCriterion.ownership => FormOptions.ownerships,
    FilterCriterion.qualification => FormOptions.professionalQualifications,
    FilterCriterion.relationship => FormOptions.relationships,
    FilterCriterion.route => FormOptions.routes,
    FilterCriterion.schoolEducation => FormOptions.schoolEducation,
    FilterCriterion.specialNeed => FormOptions.specialNeeds,
    FilterCriterion.status => FormOptions.statuses,
    FilterCriterion.ulama => FormOptions.ulama,
  };
}
