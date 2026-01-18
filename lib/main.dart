import 'package:flutter/material.dart';

void main() => runApp(const CoffeeShopApp());

class CoffeeShopApp extends StatelessWidget {
  const CoffeeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Coffee Shop",
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6F4E37), // coffee brown
        ),
      ),
      home: const HomePage(),
    );
  }
}

/* -------------------- DATA MODELS -------------------- */

enum CoffeeCategory { hot, cold, beans, dessert }

extension CoffeeCategoryX on CoffeeCategory {
  String get label {
    switch (this) {
      case CoffeeCategory.hot:
        return "Hot";
      case CoffeeCategory.cold:
        return "Cold";
      case CoffeeCategory.beans:
        return "Beans";
      case CoffeeCategory.dessert:
        return "Dessert";
    }
  }

  IconData get icon {
    switch (this) {
      case CoffeeCategory.hot:
        return Icons.local_cafe;
      case CoffeeCategory.cold:
        return Icons.icecream;
      case CoffeeCategory.beans:
        return Icons.coffee;
      case CoffeeCategory.dessert:
        return Icons.cookie;
    }
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final CoffeeCategory category;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.category,
    required this.icon,
  });
}

class CartItem {
  final Product product;
  int qty;

  CartItem({required this.product, this.qty = 1});
}

/* -------------------- MOCK PRODUCTS -------------------- */

const products = <Product>[
  Product(
    id: "p1",
    name: "Espresso",
    description: "A strong and bold shot, perfect for quick energy.",
    price: 1.50,
    rating: 4.6,
    category: CoffeeCategory.hot,
    icon: Icons.coffee,
  ),
  Product(
    id: "p2",
    name: "Latte",
    description: "Smooth espresso with steamed milk and light foam.",
    price: 2.80,
    rating: 4.7,
    category: CoffeeCategory.hot,
    icon: Icons.local_cafe,
  ),
  Product(
    id: "p3",
    name: "Cappuccino",
    description: "Creamy foam on top with a rich coffee taste.",
    price: 3.20,
    rating: 4.5,
    category: CoffeeCategory.hot,
    icon: Icons.coffee_maker,
  ),
  Product(
    id: "p4",
    name: "Iced Coffee",
    description: "Cold, refreshing coffee with ice and a smooth finish.",
    price: 2.20,
    rating: 4.4,
    category: CoffeeCategory.cold,
    icon: Icons.icecream,
  ),
  Product(
    id: "p5",
    name: "Cold Brew",
    description: "Slow-steeped coffee, less acidic, very refreshing.",
    price: 2.90,
    rating: 4.6,
    category: CoffeeCategory.cold,
    icon: Icons.ac_unit,
  ),
  Product(
    id: "p6",
    name: "Arabica Beans 250g",
    description: "Premium Arabica beans for a sweet and soft aroma.",
    price: 6.50,
    rating: 4.8,
    category: CoffeeCategory.beans,
    icon: Icons.coffee,
  ),
  Product(
    id: "p7",
    name: "Robusta Beans 250g",
    description: "Strong flavor, perfect for espresso lovers.",
    price: 5.80,
    rating: 4.3,
    category: CoffeeCategory.beans,
    icon: Icons.coffee,
  ),
  Product(
    id: "p8",
    name: "Choco Cookie",
    description: "Sweet dessert snack that pairs perfectly with coffee.",
    price: 1.20,
    rating: 4.4,
    category: CoffeeCategory.dessert,
    icon: Icons.cookie,
  ),
];

/* -------------------- HOME PAGE -------------------- */

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<String, CartItem> cart = {};
  CoffeeCategory? selectedCategory; // null = All
  String search = "";

  int get cartCount => cart.values.fold(0, (sum, item) => sum + item.qty);

  void addToCart(Product p) {
    setState(() {
      cart.update(
        p.id,
        (old) => CartItem(product: old.product, qty: old.qty + 1),
        ifAbsent: () => CartItem(product: p, qty: 1),
      );
    });
  }

  void showSnack(String msg) {
    final c = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: c.secondary,
      ),
    );
  }

  List<Product> get filtered {
    return products.where((p) {
      final matchCategory = selectedCategory == null || p.category == selectedCategory;
      final matchSearch = search.isEmpty ||
          p.name.toLowerCase().contains(search.toLowerCase()) ||
          p.description.toLowerCase().contains(search.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        title: const Text("Coffee Shop"),
        actions: [
          IconButton(
            tooltip: "Cart",
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(
                    cart: cart,
                    onCartChanged: () => setState(() {}),
                  ),
                ),
              );
              if (result == "checkout_done") {
                setState(() => cart.clear());
                showSnack("Order placed ✅");
              }
            },
            icon: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.shopping_cart_outlined),
                ),
                if (cartCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: c.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        "$cartCount",
                        style: TextStyle(
                          color: c.onSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              "Find your coffee ☕",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: c.onSurface,
              ),
            ),
            const SizedBox(height: 10),

            // Search
            TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(
                hintText: "Search coffee, beans, dessert...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: c.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Categories
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(
                    label: "All",
                    icon: Icons.grid_view,
                    selected: selectedCategory == null,
                    onTap: () => setState(() => selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  for (final cat in CoffeeCategory.values) ...[
                    _CategoryChip(
                      label: cat.label,
                      icon: cat.icon,
                      selected: selectedCategory == cat,
                      onTap: () => setState(() => selectedCategory = cat),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Product list
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        "No items found 😅",
                        style: TextStyle(color: c.onSurfaceVariant),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final p = filtered[i];
                        return _ProductCard(
                          product: p,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailsPage(
                                  product: p,
                                  onAdd: () {
                                    addToCart(p);
                                    showSnack("${p.name} added to cart");
                                  },
                                ),
                              ),
                            );
                          },
                          onAdd: () {
                            addToCart(p);
                            showSnack("${p.name} added to cart");
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------- UI WIDGETS -------------------- */

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: selected ? c.onPrimary : c.onSurface),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? c.onPrimary : c.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: c.surfaceContainerHighest,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: c.primaryContainer,
                foregroundColor: c.onPrimaryContainer,
                child: Icon(product.icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: c.onSurface,
                        )),
                    const SizedBox(height: 4),
                    Text(
                      product.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          "\$${product.price.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.star, size: 16, color: c.tertiary),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(color: c.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: c.secondary,
                  foregroundColor: c.onSecondary,
                ),
                child: const Text("Add"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* -------------------- DETAILS PAGE -------------------- */

class DetailsPage extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;

  const DetailsPage({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                product.icon,
                size: 70,
                color: c.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: c.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.star, color: c.tertiary),
                const SizedBox(width: 4),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: TextStyle(color: c.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              product.description,
              style: TextStyle(color: c.onSurfaceVariant, height: 1.4),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "\$${product.price.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: c.primary,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () {
                    onAdd();
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondary,
                    foregroundColor: c.onSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text("Add to Cart"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------- CART PAGE -------------------- */

class CartPage extends StatefulWidget {
  final Map<String, CartItem> cart;
  final VoidCallback onCartChanged;

  const CartPage({super.key, required this.cart, required this.onCartChanged});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  double get total => widget.cart.values.fold(
        0,
        (sum, item) => sum + item.product.price * item.qty,
      );

  int get totalItems => widget.cart.values.fold(0, (sum, item) => sum + item.qty);

  void inc(String id) {
    setState(() => widget.cart[id]!.qty++);
    widget.onCartChanged();
  }

  void dec(String id) {
    setState(() {
      final item = widget.cart[id]!;
      if (item.qty > 1) {
        item.qty--;
      } else {
        widget.cart.remove(id);
      }
    });
    widget.onCartChanged();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: const Text("Your Cart"),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
      ),
      body: widget.cart.isEmpty
          ? Center(
              child: Text(
                "Cart is empty 🛒",
                style: TextStyle(color: c.onSurfaceVariant),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final entry in widget.cart.entries) ...[
                  _CartRow(
                    item: entry.value,
                    onMinus: () => dec(entry.key),
                    onPlus: () => inc(entry.key),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 10),
                Card(
                  elevation: 0,
                  color: c.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _kv("Items", "$totalItems", context),
                        const SizedBox(height: 6),
                        _kv("Total", "\$${total.toStringAsFixed(2)}", context, bold: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutPage(total: total),
                      ),
                    );
                    if (result == "done") {
                      if (mounted) Navigator.pop(context, "checkout_done");
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondary,
                    foregroundColor: c.onSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.payment),
                  label: const Text("Go to Checkout"),
                ),
              ],
            ),
    );
  }

  Widget _kv(String k, String v, BuildContext context, {bool bold = false}) {
    final c = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(k, style: TextStyle(color: c.onSurfaceVariant)),
        ),
        Text(
          v,
          style: TextStyle(
            color: c.onSurface,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _CartRow({
    required this.item,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: c.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: c.primaryContainer,
              foregroundColor: c.onPrimaryContainer,
              child: Icon(item.product.icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: c.onSurface,
                      )),
                  const SizedBox(height: 6),
                  Text(
                    "\$${item.product.price.toStringAsFixed(2)}",
                    style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: onMinus,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text("${item.qty}", style: TextStyle(color: c.onSurface)),
                IconButton(
                  onPressed: onPlus,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

/* -------------------- CHECKOUT PAGE -------------------- */

class CheckoutPage extends StatefulWidget {
  final double total;
  const CheckoutPage({super.key, required this.total});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  String payment = "Cash";

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  bool get valid =>
      name.text.trim().isNotEmpty &&
      phone.text.trim().isNotEmpty &&
      address.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: c.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Total",
                      style: TextStyle(color: c.onSurfaceVariant),
                    ),
                  ),
                  Text(
                    "\$${widget.total.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: c.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          _field(context, controller: name, label: "Full Name", icon: Icons.person),
          const SizedBox(height: 12),
          _field(context, controller: phone, label: "Phone", icon: Icons.phone),
          const SizedBox(height: 12),
          _field(context, controller: address, label: "Address", icon: Icons.location_on, maxLines: 2),

          const SizedBox(height: 14),
          Text("Payment Method", style: TextStyle(fontWeight: FontWeight.bold, color: c.onSurface)),
          const SizedBox(height: 8),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _payChip(context, "Cash"),
              _payChip(context, "ABA"),
              _payChip(context, "Card"),
            ],
          ),

          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: valid
                ? () {
                    Navigator.pop(context, "done");
                  }
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: c.secondary,
              foregroundColor: c.onSecondary,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text("Place Order"),
          ),
          const SizedBox(height: 8),
          Text(
            "Tip: Fill all fields to enable Place Order.",
            style: TextStyle(color: c.onSurfaceVariant),
          )
        ],
      ),
    );
  }

  Widget _payChip(BuildContext context, String label) {
    final c = Theme.of(context).colorScheme;
    final selected = payment == label;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => payment = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? c.onPrimary : c.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    final c = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: c.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
      ),
    );
  }
}
