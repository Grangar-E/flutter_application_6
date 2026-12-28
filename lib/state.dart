import 'api.dart';
import 'product.dart';
import 'product_repository.dart';

class ProductState {
  final ProductRepository repository;
  ProductState(this.repository);
  List<Product> products = [];
  List<String> categories = ['Все'];
  String category = 'Все';
  String query = '';
  int sort = 0;
  double? minPrice, maxPrice;
  double minRating = 0;

  void resetFilters() {
    category = 'Все';
    minPrice = null;
    maxPrice = null;
    minRating = 0;
  }

  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    try {
      products = await repository.load();
      categories = ['Все'];
      for (final product in products) {
        if (!categories.contains(product.category)) {
          categories.add(product.category);
        }
      }
      if (!categories.contains(category)) category = 'Все';
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Не удалось загрузить каталог';
    } finally {
      loading = false;
    }
  }

  List<Product> find() {
    final result = <Product>[];
    String search = query.trim().toLowerCase();
    for (final product in products) {
      if (category != 'Все' && product.category != category) continue;
      if (minPrice != null && product.price < minPrice!) continue;
      if (maxPrice != null && product.price > maxPrice!) continue;
      if (product.rating < minRating) continue;
      if (product.title.toLowerCase().contains(search)) {
        result.add(product);
      }
    }
    if (sort == 1) {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (sort == 2) {
      result.sort((a, b) => b.price.compareTo(a.price));
    }
    return result;
  }
}
