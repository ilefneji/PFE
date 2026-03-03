import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/organization.dart';
import '../../domain/repositories/organization_repository.dart';
import '../../../../core/network/api_client.dart';

class OrganizationRepositoryImpl implements OrganizationRepository {
  final ApiClient _apiClient;

  OrganizationRepositoryImpl(this._apiClient);

  @override
  Future<List<Organization>> getOrganizations() async {
    try {
      final response = await _apiClient.get('/organizations');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => _mapToOrganization(json)).toList();
      }
      throw Exception('Failed to fetch organizations');
    } catch (e) {
      throw Exception('Failed to fetch organizations: $e');
    }
  }

  @override
  Future<Organization> getOrganization(String id) async {
    try {
      final response = await _apiClient.get('/organizations/$id');
      if (response.statusCode == 200) {
        return _mapToOrganization(response.data['data']);
      }
      throw Exception('Failed to fetch organization');
    } catch (e) {
      throw Exception('Failed to fetch organization: $e');
    }
  }

  @override
  Future<Organization> createOrganization(Organization organization) async {
    try {
      final response = await _apiClient.post(
        '/organizations',
        data: {
          'name': organization.name,
        },
      );
      if (response.statusCode == 200) {
        return _mapToOrganization(response.data);
      }
      throw Exception('Failed to create organization');
    } catch (e) {
      throw Exception('Failed to create organization: $e');
    }
  }

  @override
  Future<Organization> updateOrganization(Organization organization) async {
    try {
      final response = await _apiClient.put(
        '/organizations/${organization.id}',
        data: {
          'name': organization.name,
        },
      );
      if (response.statusCode == 200) {
        return _mapToOrganization(response.data['data']);
      }
      throw Exception('Failed to update organization');
    } catch (e) {
      throw Exception('Failed to update organization: $e');
    }
  }

  @override
  Future<void> deleteOrganization(int id) async {
    try {
      final response = await _apiClient.delete('/organizations/$id');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete organization');
      }
    } catch (e) {
      throw Exception('Failed to delete organization: $e');
    }
  }

  Organization _mapToOrganization(Map<String, dynamic> json) {
    String createdAtString = json['createdAt']; // Assuming this is a string like "2025-02-14T12:34:56Z"
    DateTime createdAt = DateTime.parse(createdAtString);
    String formattedDate = DateFormat('dd/MM/yyyy').format(createdAt);
    return Organization(
      id: json['id'],
      name: json['name'],
       createdAt: formattedDate  );
  }
}
