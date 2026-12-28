import 'api.dart';
import 'product.dart';

class ProductRepository {
  final ProductApiClient api;
  ProductRepository(this.api);

  Future<List<Product>> load() async {
    final data = await api.getProducts();
    final products = <Product>[];
    for (final item in data['products']) {
      products.add(Product.fromJson(item));
    }
    return products;
  }
}
