import 'dart:convert';
import 'package:http/http.dart' as http;
import '../pages/dashboard.dart'; // adjust if Appointment model is moved
import 'authService.dart';

class AppointmentService {
  /// Fetches all appointments and returns those starting after [DateTime.now()].
  static Future<List<Appointment>> fetchUpcoming() async {
    try {
      final res = await http
          .get(
            Uri.parse('${AuthService.baseUrl}/admin/appointments'),
            headers: AuthService.authHeaders,
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        // Handle both { appointments: [...] } and plain [...] responses
        final List<dynamic> raw =
            body is List ? body : (body['appointments'] ?? body['data'] ?? []);

        return raw
            .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception(
          'Failed to load appointments (${res.statusCode})');
    } catch (e) {
      print('AppointmentService error: $e');
      rethrow;
    }
  }
}