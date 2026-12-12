import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mmf/core/error/submission_exception.dart';
import 'package:mmf/data/datasources/form_remote_data_source.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/main_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeHttpClient extends http.BaseClient {
  final bool throwsClientException;

  final int statusCode;

  final String body;

  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  FakeHttpClient({this.throwsClientException = false, this.statusCode = 200, this.body = '"7f1c2b8e-0000-4000-8000-000000000001"'});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (throwsClientException) throw http.ClientException('Failed to fetch');
    return http.StreamedResponse(Stream<List<int>>.value(utf8.encode(body)), statusCode, headers: <String, String>{'content-type': 'application/json'});
  }
}

void main() {
  final MainForm form = MainForm(
    address: 'No 12, Main Street',
    admissionNo: 'A1',
    familiesCount: '1',
    ownership: 'Own',
    refNo: 'KJM-123456',
    route: 'Walewala',
    familyMembers: const <FamilyMember>[
      FamilyMember(fullName: 'Mohamed Rizwan', relationship: 'Head of Family', schoolEducation: <String>['O/L', 'A/L']),
    ],
  );

  SupabaseClient clientFor(FakeHttpClient httpClient) => SupabaseClient('https://test.supabase.co', 'test-key', httpClient: httpClient);

  Future<SubmissionException> failure(FakeHttpClient httpClient) async {
    try {
      await FormRemoteDataSourceImpl(clientFor(httpClient)).submitForm(form);
    } on SubmissionException catch (e) {
      return e;
    }
    fail('Expected a SubmissionException');
  }

  String postgrestError(String code, String message) => jsonEncode(<String, Object?>{'code': code, 'details': null, 'hint': null, 'message': message});

  group('FormRemoteDataSourceImpl.submitForm', () {
    test('posts the household to the submit_household function', () async {
      final FakeHttpClient httpClient = FakeHttpClient();

      await FormRemoteDataSourceImpl(clientFor(httpClient)).submitForm(form);

      final http.Request request = httpClient.requests.single as http.Request;
      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/rpc/submit_household');
      expect(jsonDecode(request.body), <String, Object?>{'payload': jsonDecode(jsonEncode(form.toJson()))});
    });

    test('sends list answers as JSON arrays with snake_case keys', () async {
      final FakeHttpClient httpClient = FakeHttpClient();

      await FormRemoteDataSourceImpl(clientFor(httpClient)).submitForm(form);

      final Map<String, dynamic> payload = (jsonDecode((httpClient.requests.single as http.Request).body) as Map<String, dynamic>)['payload'] as Map<String, dynamic>;
      final Map<String, dynamic> member = (payload['family_members'] as List<dynamic>).single as Map<String, dynamic>;
      expect(payload['ref_no'], 'KJM-123456');
      expect(member['full_name'], 'MOHAMED RIZWAN');
      expect(member['school_education'], <String>['O/L', 'A/L']);
    });

    test('shows the database message for a rule the database enforces', () async {
      final SubmissionException exception = await failure(FakeHttpClient(body: postgrestError('P0001', 'Please designate exactly one member as Head of Family.'), statusCode: 400));

      expect(exception.message, 'Please designate exactly one member as Head of Family.');
    });

    test('reports a duplicate reference number as already submitted', () async {
      final SubmissionException exception = await failure(FakeHttpClient(body: postgrestError('23505', 'duplicate key value violates unique constraint'), statusCode: 409));

      expect(exception.message, 'This form has already been submitted.');
    });

    test('hides other database errors behind a generic message', () async {
      final SubmissionException exception = await failure(FakeHttpClient(body: postgrestError('42501', 'permission denied for table households'), statusCode: 401));

      expect(exception.message, 'Submission failed. Please try again.');
    });

    test('throws a network message when the request cannot be made', () async {
      final SubmissionException exception = await failure(FakeHttpClient(throwsClientException: true));

      expect(exception.message, 'Network error. Please check your connection.');
    });
  });
}
