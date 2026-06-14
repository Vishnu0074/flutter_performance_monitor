import 'package:dio/dio.dart';

class StudentApi {
  StudentApi({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<String>> fetchStudents() async {
    try {
      await _dio.get('/students');
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    }
    return ['Alice', 'Bob', 'Charlie', 'Diana'];
  }

  Future<Map<String, bool>> fetchAttendance() async {
    try {
      await _dio.get('/attendance');
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
    return {
      'Alice': true,
      'Bob': false,
      'Charlie': true,
      'Diana': true,
    };
  }
}
