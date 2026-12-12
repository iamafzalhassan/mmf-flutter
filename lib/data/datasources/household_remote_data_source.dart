import 'package:http/http.dart' as http;
import 'package:mmf/core/error/server_exception.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class HouseholdRemoteDataSource {
  Future<List<Household>> fetchHouseholds();
}

class HouseholdRemoteDataSourceImpl implements HouseholdRemoteDataSource {
  static const int _pageSize = 1000;

  final SupabaseClient _client;

  HouseholdRemoteDataSourceImpl(this._client);

  @override
  Future<List<Household>> fetchHouseholds() async {
    final households = <Household>[];
    try {
      while (true) {
        final rows = await _client.from('households').select('*, family_members(*)').order('created_at', ascending: false).order('position', referencedTable: 'family_members').range(households.length, households.length + _pageSize - 1);
        households.addAll(rows.map(Household.fromJson));
        if (rows.length < _pageSize) return households;
      }
    } on PostgrestException {
      throw const ServerException('Could not load households. Please try again.');
    } on http.ClientException {
      throw const ServerException('Network error. Please check your connection.');
    }
  }
}
