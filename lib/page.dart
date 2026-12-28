import 'package:flutter/material.dart';

import 'api.dart';
import 'product.dart';
import 'product_repository.dart';
import 'state.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => ProductListScreenState();
}

class ProductListScreenState extends State<ProductListScreen> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  final state = ProductState(ProductRepository(ProductApiClient()));

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final request = state.load();
    if (mounted) setState(() {});
    await request;
    if (mounted) setState(() {});
  }

  Future<void> filters() async {
    String from = state.minPrice?.toString() ?? '';
    String to = state.maxPrice?.toString() ?? '';
    double rating = state.minRating;
    final key = GlobalKey<FormState>();
    double? price(String text) {
      return double.tryParse(text.trim().replaceAll(',', '.'));
    }

    String? check(String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final number = price(value);
      if (number == null || !number.isFinite || number < 0) {
        return 'Проверьте цену';
      }
      return null;
    }

    final applied = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтры'),
        scrollable: true,
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: from,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Цена от (USD)'),
                validator: check,
                onChanged: (value) => from = value,
              ),
              TextFormField(
                initialValue: to,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Цена до (USD)'),
                onChanged: (value) => to = value,
                validator: (value) {
                  final error = check(value);
                  if (error != null) return error;
                  final low = price(from), high = price(to);
                  if (low != null && high != null && high < low) {
                    return 'Меньше нижней границы';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<double>(
                initialValue: rating,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Рейтинг'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Любой')),
                  DropdownMenuItem(value: 3, child: Text('От 3 ★')),
                  DropdownMenuItem(value: 4, child: Text('От 4 ★')),
                  DropdownMenuItem(value: 4.5, child: Text('От 4,5 ★')),
                ],
                onChanged: (value) {
                  rating = value ?? 0;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    );
    if (applied == true && mounted) {
      setState(() {
        state.minPrice = price(from);
        state.maxPrice = price(to);
        state.minRating = rating;
      });
    }
  }

  Widget categories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final name in state.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(name.replaceAll('-', ' ')),
                selected: state.category == name,
                onSelected: (_) {
                  setState(() {
                    state.category = name;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget productCard(Product product) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProductScreen(product)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              productImage(product, 86),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    priceAndRating(product),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget catalog() {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(state.error!, textAlign: TextAlign.center),
              TextButton(onPressed: load, child: const Text('Повторить')),
            ],
          ),
        ),
      );
    }
    final items = state.find();
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Поиск по названию',
                  border: OutlineInputBorder(),
                ),
                onChanged: (text) {
                  setState(() {
                    state.query = text;
                  });
                },
              ),
              const SizedBox(height: 10),
              categories(),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: filters,
                    icon: const Icon(Icons.tune),
                    label: const Text('Фильтры'),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(state.resetFilters);
                    },
                    child: const Text('Сбросить'),
                  ),
                  Text('Найдено: ${items.length}'),
                ],
              ),
              if (state.minPrice != null ||
                  state.maxPrice != null ||
                  state.minRating > 0)
                Text(
                  [
                    if (state.minPrice != null) 'от ${state.minPrice} USD',
                    if (state.maxPrice != null) 'до ${state.maxPrice} USD',
                    if (state.minRating > 0) 'рейтинг от ${state.minRating} ★',
                  ].join(' · '),
                ),
              DropdownButton<int>(
                value: state.sort,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('По умолчанию')),
                  DropdownMenuItem(value: 1, child: Text('Сначала дешевле')),
                  DropdownMenuItem(value: 2, child: Text('Сначала дороже')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      state.sort = value;
                    });
                  }
                },
              ),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Товары не найдены', textAlign: TextAlign.center),
                ),
            ],
          );
        }
        return productCard(items[index - 1]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Справочник продуктов')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: catalog(),
          ),
        ),
      ),
    );
  }
}

Widget productImage(Product product, double size) {
  return Image.network(
    product.image,
    height: size,
    width: size,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stack) => SizedBox(
      width: size,
      height: size,
      child: const Icon(Icons.image_not_supported_outlined),
    ),
  );
}

Widget priceAndRating(Product product) {
  return Wrap(
    spacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        product.priceText,
        style: const TextStyle(
          color: Colors.teal,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 18),
          Text(' ${product.rating}'),
        ],
      ),
    ],
  );
}

class ProductScreen extends StatelessWidget {
  final Product product;
  const ProductScreen(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О товаре')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(child: productImage(product, 240)),
                Text(
                  product.category.replaceAll('-', ' '),
                  style: const TextStyle(color: Colors.teal),
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                priceAndRating(product),
                const Divider(height: 32),
                Text(
                  product.description,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
