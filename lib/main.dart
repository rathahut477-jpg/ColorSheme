import 'package:flutter/material.dart';
import 'light_theme.dart'; // Import your light file
import 'dark_theme.dart';  // Import your dark file

void main() {
  runApp(const TechShopApp());
}

ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class TechShopApp extends StatelessWidget {
  const TechShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: lightMode, // Using the variable from light_theme.dart
          darkTheme: darkMode, // Using the variable from dark_theme.dart
          home: const TechHomePage(),
        );
      },
    );
  }
}

class TechHomePage extends StatelessWidget {
  const TechHomePage({super.key});

  final List<Map<String, dynamic>> products = const [
    {"name": "Wireless Buds", "price": "129", "icon": Icons.headphones},
    {"name": "Smart Watch", "price": "299", "icon": Icons.watch},
    {"name": "Gaming Mouse", "price": "79", "icon": Icons.mouse},
    {"name": "Mechanical KB", "price": "150", "icon": Icons.keyboard},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("TECH STORE", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark 
                  ? [Colors.blueGrey[900]!, Colors.blueGrey[800]!] 
                  : [Colors.blue[400]!, Colors.blue[700]!],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("New Season", style: TextStyle(color: Colors.white, fontSize: 16)),
                Text("30% OFF", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          
          // Product Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                return Card( // This now uses the CardThemeData from your 2 files
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item['icon'], size: 50, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 10),
                      Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text("\$${item['price']}", style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text("Buy Now"),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}