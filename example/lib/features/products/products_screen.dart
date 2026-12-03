import 'package:example/data/product_api.dart';
import 'package:example/features/products/widgets/product_card.dart';
import 'package:example/models/product.dart';
import 'package:flutter/material.dart';
import 'package:infinite_listview_package/infinite_listview_package.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      body: InfiniteListView<Product>(
        fetchPage: ProductApi.fetchProducts,
        pageSize: ProductApi.pageSize,
        itemKey: (product) => product.id,
        itemBuilder: (context, product, index) => ProductCard(product: product),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        endBuilder: (context) => _buildEnd(),
      ),
    );
  }

  Widget _buildEnd() {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: Text("You reached the end")),
    );
  }
}
