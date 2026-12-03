import 'dart:convert';

import 'package:example/models/product.dart';
import 'package:http/http.dart' as http;

class ProductApi {
  static const pageSize = 20;

  static Future<List<Product>> fetchProducts(int page) async {
    final skip = (page - 1) * pageSize;
    final uri = Uri.parse(
      "https://dummyjson.com/products?limit=$pageSize&skip=$skip",
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception("Status ${response.statusCode}");
    }
    return Product.parseList(jsonDecode(response.body)["products"]);
  }
}
