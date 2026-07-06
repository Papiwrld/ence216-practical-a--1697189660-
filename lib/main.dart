import 'package:flutter/material.dart';

void main() => runApp(const FreshBiteApp());

class FreshBiteApp extends StatelessWidget {
  const FreshBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshBite Canteen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const CanteenOrderScreen(),
    );
  }
}

class CafeItem {
  final String title;
  final double cost;
  const CafeItem(this.title, this.cost);
}

const originalMenu = [
  CafeItem('Spicy Jollof & Fried Chicken', 38.00),
  CafeItem('Classic Waakye & Fish', 32.00),
  CafeItem('Grilled Tilapia & Banku', 50.00),
  CafeItem('Beef Pastry', 15.00),
  CafeItem('Chilled Sobolo (500ml)', 10.00),
];

class CanteenOrderScreen extends StatefulWidget {
  const CanteenOrderScreen({super.key});

  @override
  State<CanteenOrderScreen> createState() => _CanteenOrderScreenState();
}

class _CanteenOrderScreenState extends State<CanteenOrderScreen> {
  final Map<int, int> _orderQuantities = {};
  final TextEditingController _searchController = TextEditingController();
  List<CafeItem> _displayedMenu = [];

  @override
  void initState() {
    super.initState();
    debugPrint('CanteenOrderScreen: initState() — runs ONCE');
    _displayedMenu = List.from(originalMenu);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    debugPrint('CanteenOrderScreen: dispose() — cleaning up');
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _displayedMenu = originalMenu.where((item) {
        return item.title.toLowerCase().contains(query);
      }).toList();
    });
  }

  double get _orderTotal {
    var totalAmount = 0.0;
    _orderQuantities.forEach((index, quantity) {
      totalAmount += originalMenu[index].cost * quantity;
    });
    return totalAmount;
  }

  int get _totalItemsOrdered {
    var totalCount = 0;
    for (var quantity in _orderQuantities.values) {
      totalCount += quantity;
    }
    return totalCount;
  }

  void _updateQuantity(int originalIndex, int delta) {
    setState(() {
      final currentQty = _orderQuantities[originalIndex] ?? 0;
      final nextQty = currentQty + delta;
      
      if (nextQty <= 0) {
        _orderQuantities.remove(originalIndex);
      } else {
        _orderQuantities[originalIndex] = nextQty;
      }
    });
  }

  Future<void> _handleClearOrder() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear current order?'),
        content: const Text('All item quantities will be reset to zero.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (shouldClear == true && mounted) {
      setState(() {
        _orderQuantities.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order cleared'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('CanteenOrderScreen: build() — drawing UI');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('FreshBite Order Terminal'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Badge(
                label: Text('$_totalItemsOrdered'),
                isLabelVisible: _totalItemsOrdered > 0,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear order',
            onPressed: _orderQuantities.isEmpty ? null : _handleClearOrder,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search menu items...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _displayedMenu.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _displayedMenu[index];
                final originalIndex = originalMenu.indexOf(item);
                final currentQuantity = _orderQuantities[originalIndex] ?? 0;
                
                return ListTile(
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    'GHS ${item.cost.toStringAsFixed(2)}',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                  trailing: QuantityStepper(
                    quantity: currentQuantity,
                    onDecrease: () => _updateQuantity(originalIndex, -1),
                    onIncrease: () => _updateQuantity(originalIndex, 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ORDER TOTAL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'GHS ${_orderTotal.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 22, 
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A reusable, stateless widget that handles displaying the current quantity
/// and buttons for increasing or decreasing it. It is stateless because the
/// state (the actual quantity value) is lifted up and managed by the parent
/// [CanteenOrderScreen], which passes down the current `quantity` and the
/// callbacks (`onDecrease`, `onIncrease`) to trigger state changes.
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: quantity == 0 ? null : onDecrease,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onIncrease,
        ),
      ],
    );
  }
}
