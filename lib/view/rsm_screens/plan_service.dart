import 'dart:convert';
import 'package:http/http.dart' as http;

import 'jsondart.dart';

class PlanService {
  static const String baseUrl =
      "http://raviestaps-002-site18.gtempurl.com/app/allplanlists";

  Future<JsonDart> fetchViewPlans({
    required String rid,
    required String month,
    required String year,
    required String type,
    required String companyId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "rid": rid,
          "month": month,
          "year": year,
          "type": type,
          "companyId": companyId,
        }),
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);

        // Ensure 'Data' is always a list
        if (!responseBody.containsKey('Data') || responseBody['Data'] == null) {
          responseBody['Data'] = [];
        } else if (responseBody['Data'] is! List) {
          print("⚠️ Warning: 'Data' is not a list. Setting empty list.");
          responseBody['Data'] = [];
        }

        return JsonDart.fromJson(responseBody);
      } else {
        throw Exception("Failed to load plans (Status: ${response.statusCode})");
      }
    } catch (e) {
      print("❌ Error fetching plans: $e");
      throw Exception("Error: ${e.toString()}");
    }
  }
}
