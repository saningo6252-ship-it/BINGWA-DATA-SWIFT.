import 'dart:convert';
import 'package:http/http.dart' as http;

class MpesaService {
  static const String stkEndpoint =
      'https://fjorzgowplrsfohozlhd.supabase.co/functions/v1/mpesa-stk';

  static const String supabaseAnonKey =
      'sb_publishable_cNCrYuy6BDDTYC2j4gYSYw_P6cnWVVK';

  static String _normalizeKenyanPhone(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0') && digits.length == 10) {
      return '254${digits.substring(1)}';
    }
    if ((digits.startsWith('7') || digits.startsWith('1')) &&
        digits.length == 9) {
      return '254$digits';
    }
    if (digits.startsWith('254') && digits.length == 12) {
      return digits;
    }
    return digits;
  }

  static Future> sendStkPush({
    required String phone,
    required int amount,
    required String orderId,
  }) async {
    final normalizedPhone = _normalizeKenyanPhone(phone);
    final uri = Uri.parse(stkEndpoint);

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $supabaseAnonKey',
        'apikey': supabaseAnonKey,
      },
      body: jsonEncode({
        'phone': normalizedPhone,
        'phoneNumber': normalizedPhone,
        'amount': amount,
        'orderId': orderId.trim(),
        'order_id': orderId.trim(),
      }),
    );

    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return {'data': decoded};
    }

    String detail = '';
    if (decoded is Map) {
      detail = (decoded['error'] ??
              decoded['message'] ??
              decoded['errorMessage'] ??
              decoded['detail'] ??
              '')
          .toString()
          .trim();
    } else if (decoded != null) {
      detail = decoded.toString().trim();
    }

    final finalError = detail.isNotEmpty
        ? 'Imeshindwa kutuma STK Push (Status: ${response.statusCode}): $detail'
        : 'Imeshindwa kutuma STK Push (Status: ${response.statusCode})';

    throw Exception(finalError);
  }
}
