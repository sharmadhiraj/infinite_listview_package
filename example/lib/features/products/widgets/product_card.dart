import 'package:example/models/product.dart';
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _buildThumbnail(),
          Expanded(child: _buildDetails(context)),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    return Container(
      width: 96,
      height: 96,
      color: Colors.black12,
      child: Image.network(
        product.thumbnail,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.image_not_supported_outlined),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.title,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(product.category, style: textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(
            "\$${product.price.toStringAsFixed(2)}  ·  ★ ${product.rating}",
            style: textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
