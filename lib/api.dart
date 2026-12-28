import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class ProductApiClient {
  Future<Map<String, dynamic>> getJson(Uri url) async {
    final http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Сервер долго не отвечает');
    } on http.ClientException {
      throw ApiException('Не удалось подключиться. Проверьте интернет');
    }
    if (response.statusCode != 200) {
      throw ApiException('Ошибка сервера: HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<Map<String, dynamic>> getProducts() {
    return getJson(
      Uri.https('dummyjson.com', '/products', {
        'limit': '0',
        'select': 'id,title,price,category,rating,description,thumbnail',
      }),
    );
  }
}
