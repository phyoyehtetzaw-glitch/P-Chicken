import 'package:flutter/material.dart';

void main() {
  runApp(const PChickenApp());
}

class PChickenApp extends StatelessWidget {
  const PChickenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'P Chicken',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<String, int> cartItems = {};

  final List<Map<String, dynamic>> foods = [
    {'name': 'Original Chicken', 'price': 5000, 'icon': '🍗'},
    {'name': 'Crispy Chicken', 'price': 6000, 'icon': '🍗'},
    {'name': 'Chicken Burger', 'price': 4500, 'icon': '🍔'},
    {'name': 'French Fries', 'price': 2500, 'icon': '🍟'},
    {'name': 'Lemon Tea', 'price': 2000, 'icon': '🍋'},
    {'name': 'Lemon Soda', 'price': 2500, 'icon': '🥤'},
  ];

  int get cartCount => cartItems.values.fold(0, (sum, quantity) => sum + quantity);

  void addToCart(String name) {
    setState(() {
      cartItems[name] = (cartItems[name] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name added to cart'), duration: const Duration(seconds: 1)),
    );
  }

  void changeQuantity(String name, int change) {
    setState(() {
      final next = (cartItems[name] ?? 0) + change;
      if (next <= 0) {
        cartItems.remove(name);
      } else {
        cartItems[name] = next;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: Image.asset('IMG_20261222_143817.png', height: 42, fit: BoxFit.contain),
        actions: [
          IconButton(
            tooltip: 'Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(
                    foods: foods,
                    cartItems: Map<String, int>.from(cartItems),
                    onQuantityChanged: changeQuantity,
                  ),
                ),
              );
            },
            icon: Row(
              children: [
                const Icon(Icons.shopping_cart_outlined),
                const SizedBox(width: 4),
                Text('$cartCount', style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: const Color(0xFF171717),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Welcome to P Chicken!', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('Fresh & Crispy Every Day ❤️', style: TextStyle(color: Colors.white70, fontSize: 15)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Image.asset('IMG_20261222_143817.png', width: 92, height: 72, fit: BoxFit.contain),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Our Menu 🍽️', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: foods.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final food = foods[index];
                return Card(
                  color: Colors.white,
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(food['icon'], style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text(food['name'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text('${food['price']} MMK', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => addToCart(food['name']),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                          child: const Text('Add to Cart'),
                        ),
                      ],
                    ),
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

class CartPage extends StatelessWidget {
  final List<Map<String, dynamic>> foods;
  final Map<String, int> cartItems;
  final void Function(String, int) onQuantityChanged;

  const CartPage({
    super.key,
    required this.foods,
    required this.cartItems,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selectedFoods = foods.where((food) => (cartItems[food['name']] ?? 0) > 0).toList();
    final total = selectedFoods.fold<int>(
      0,
      (sum, food) => sum + (food['price'] as int) * (cartItems[food['name']] ?? 0),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: selectedFoods.isEmpty
          ? const Center(child: Text('Your cart is empty', style: TextStyle(fontSize: 18)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: selectedFoods.length,
                    itemBuilder: (context, index) {
                      final food = selectedFoods[index];
                      final name = food['name'] as String;
                      final quantity = cartItems[name] ?? 0;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: Text(food['icon'], style: const TextStyle(fontSize: 32)),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${food['price']} MMK × $quantity = ${(food['price'] as int) * quantity} MMK'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(onPressed: () => onQuantityChanged(name, -1), icon: const Icon(Icons.remove_circle_outline)),
                              Text('$quantity'),
                              IconButton(onPressed: () => onQuantityChanged(name, 1), icon: const Icon(Icons.add_circle_outline)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Text('Total: $total MMK', textAlign: TextAlign.right, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                ),
              ],
            ),
    );
  }
}
