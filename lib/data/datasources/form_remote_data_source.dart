import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:mmf/core/error/submission_exception.dart';
import 'package:mmf/domain/entities/main_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class FormRemoteDataSource {
  Future<void> submitForm(MainForm mainForm);
}

class FormRemoteDataSourceImpl implements FormRemoteDataSource {
  static const String _duplicateCode = '23505';
  static const String _raisedCode = 'P0001';

  static const Duration _timeout = Duration(seconds: 30);

  final SupabaseClient _client;

  FormRemoteDataSourceImpl(this._client);

  @override
  Future<void> submitForm(MainForm mainForm) async {
    try {
      await _client.rpc<void>('submit_household', params: {'payload': mainForm.toJson()}).timeout(_timeout);
    } on TimeoutException {
      throw const SubmissionException('Request timeout - please try again');
    } on PostgrestException catch (e) {
      throw SubmissionException(switch (e.code) {
        _duplicateCode => 'This form has already been submitted.',
        _raisedCode => e.message,
        _ => 'Submission failed. Please try again.',
      });
    } on http.ClientException {
      throw const SubmissionException('Network error. Please check your connection.');
    }
  }
}
