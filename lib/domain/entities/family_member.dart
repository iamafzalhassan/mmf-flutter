import 'package:mmf/core/utils/data_sanitizer.dart';

class FamilyMember {
  final String age;
  final String alYear;
  final String civilStatus;
  final String fullName;
  final String gender;
  final String mobile;
  final String nationalIdNo;
  final String occupation;
  final String professionalQualificationsDetails;
  final String relationship;
  final String status;
  final String vocationalCourseDetails;
  final String whatsappNo;
  final String zakath;

  final List<String> madarasa;
  final List<String> professionalQualifications;
  final List<String> schoolEducation;
  final List<String> specialNeeds;
  final List<String> ulama;

  const FamilyMember({
    this.age = '',
    this.alYear = '',
    this.civilStatus = '',
    this.fullName = '',
    this.gender = '',
    this.mobile = '',
    this.nationalIdNo = '',
    this.occupation = '',
    this.professionalQualificationsDetails = '',
    this.relationship = '',
    this.status = '',
    this.vocationalCourseDetails = '',
    this.whatsappNo = '',
    this.zakath = '',
    this.madarasa = const [],
    this.professionalQualifications = const [],
    this.schoolEducation = const [],
    this.specialNeeds = const [],
    this.ulama = const [],
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
    age: _text(json['age']),
    alYear: _text(json['al_year']),
    civilStatus: _text(json['civil_status']),
    fullName: _text(json['full_name']),
    gender: _text(json['gender']),
    mobile: _text(json['mobile']),
    nationalIdNo: _text(json['national_id_no']),
    occupation: _text(json['occupation']),
    professionalQualificationsDetails: _text(json['professional_qualifications_details']),
    relationship: _text(json['relationship']),
    status: _text(json['status']),
    vocationalCourseDetails: _text(json['vocational_course_details']),
    whatsappNo: _text(json['whatsapp_no']),
    zakath: _text(json['zakath']),
    madarasa: _texts(json['madarasa']),
    professionalQualifications: _texts(json['professional_qualifications']),
    schoolEducation: _texts(json['school_education']),
    specialNeeds: _texts(json['special_needs']),
    ulama: _texts(json['ulama']),
  );

  FamilyMember copyWith({
    String? age,
    String? alYear,
    String? civilStatus,
    String? fullName,
    String? gender,
    String? mobile,
    String? nationalIdNo,
    String? occupation,
    String? professionalQualificationsDetails,
    String? relationship,
    String? status,
    String? vocationalCourseDetails,
    String? whatsappNo,
    String? zakath,
    List<String>? madarasa,
    List<String>? professionalQualifications,
    List<String>? schoolEducation,
    List<String>? specialNeeds,
    List<String>? ulama,
  }) => FamilyMember(
    age: age ?? this.age,
    alYear: alYear ?? this.alYear,
    civilStatus: civilStatus ?? this.civilStatus,
    fullName: fullName ?? this.fullName,
    gender: gender ?? this.gender,
    mobile: mobile ?? this.mobile,
    nationalIdNo: nationalIdNo ?? this.nationalIdNo,
    occupation: occupation ?? this.occupation,
    professionalQualificationsDetails: professionalQualificationsDetails ?? this.professionalQualificationsDetails,
    relationship: relationship ?? this.relationship,
    status: status ?? this.status,
    vocationalCourseDetails: vocationalCourseDetails ?? this.vocationalCourseDetails,
    whatsappNo: whatsappNo ?? this.whatsappNo,
    zakath: zakath ?? this.zakath,
    madarasa: madarasa ?? this.madarasa,
    professionalQualifications: professionalQualifications ?? this.professionalQualifications,
    schoolEducation: schoolEducation ?? this.schoolEducation,
    specialNeeds: specialNeeds ?? this.specialNeeds,
    ulama: ulama ?? this.ulama,
  );

  Map<String, dynamic> toJson() => {
    'age': DataSanitizer.sanitizeDigits(age),
    'al_year': DataSanitizer.sanitizeDigits(alYear),
    'civil_status': DataSanitizer.sanitizeString(civilStatus),
    'full_name': DataSanitizer.sanitizeString(fullName),
    'gender': DataSanitizer.sanitizeString(gender),
    'mobile': DataSanitizer.sanitizeDigits(mobile),
    'national_id_no': DataSanitizer.sanitizeNic(nationalIdNo),
    'occupation': DataSanitizer.sanitizeString(occupation),
    'professional_qualifications_details': DataSanitizer.sanitizeString(professionalQualificationsDetails),
    'relationship': DataSanitizer.sanitizeString(relationship),
    'status': DataSanitizer.sanitizeString(status),
    'vocational_course_details': DataSanitizer.sanitizeString(vocationalCourseDetails),
    'whatsapp_no': DataSanitizer.sanitizeDigits(whatsappNo),
    'zakath': DataSanitizer.sanitizeString(zakath),
    'madarasa': DataSanitizer.sanitizeList(madarasa),
    'professional_qualifications': DataSanitizer.sanitizeList(professionalQualifications),
    'school_education': DataSanitizer.sanitizeList(schoolEducation),
    'special_needs': DataSanitizer.sanitizeList(specialNeeds),
    'ulama': DataSanitizer.sanitizeList(ulama),
  };

  static String _text(Object? value) => value?.toString() ?? '';

  static List<String> _texts(Object? value) => value is List ? [for (final item in value) item.toString()] : const [];
}
