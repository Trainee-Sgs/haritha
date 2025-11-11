import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<dynamic>> cartItems;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    cartItems = ApiService.getCartItems();
  }

  void refreshCart() {
    setState(() {
      cartItems = ApiService.getCartItems();
    });
  }

  Future<void> removeItem(String itemId) async {
    try {
      await ApiService.removeFromCart(itemId);
      refreshCart();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Item removed from cart'),
          backgroundColor: Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> updateQuantity(String itemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(itemId);
      return;
    }

    try {
      await ApiService.updateCartItem(itemId, newQuantity);
      refreshCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> clearAllCart() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart?'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.clearCart();
        refreshCart();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Cart cleared successfully'),
            backgroundColor: Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String getImageUrl(dynamic item) {
    if (item['imageUrl'] != null && item['imageUrl'].toString().startsWith('http')) {
      return item['imageUrl'];
    }
    if (item['image'] != null && item['image'].toString().startsWith('http')) {
      return item['image'];
    }
    return 'https://via.placeholder.com/150/6C63FF/FFFFFF?text=${Uri.encodeComponent(item['name'] ?? 'Product')}';
  }

  double calculateTotal(List<dynamic> items) {
    double total = 0;
    for (var item in items) {
      final price = (item['price'] as num?)?.toDouble() ?? 0;
      final quantity = item['quantity'] as int? ?? 1;
      total += price * quantity;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isDesktop = screenWidth >= 900;
        final isTablet = screenWidth >= 600 && screenWidth < 900;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text(
              'My Cart',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3142)),
              onPressed: () => Navigator.pop(context, true),
            ),
            actions: [
              FutureBuilder<List<dynamic>>(
                future: cartItems,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return IconButton(
                      icon: const Icon(Icons.delete_sweep, color: Colors.red),
                      onPressed: clearAllCart,
                      tooltip: 'Clear Cart',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
          body: FutureBuilder<List<dynamic>>(
            future: cartItems,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C63FF),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: isDesktop ? 100 : 80,
                        color: Colors.red[300],
                      ),
                      SizedBox(height: isDesktop ? 24 : 20),
                      Text(
                        'Something went wrong',
                        style: TextStyle(
                          fontSize: isDesktop ? 24 : 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please try again later',
                        style: TextStyle(
                          fontSize: isDesktop ? 16 : 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      SizedBox(height: isDesktop ? 24 : 20),
                      ElevatedButton.icon(
                        onPressed: refreshCart,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 32 : 24,
                            vertical: isDesktop ? 16 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final items = snapshot.data ?? [];

              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: isDesktop ? 120 : 100,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: isDesktop ? 24 : 20),
                      Text(
                        'Your cart is empty',
                        style: TextStyle(
                          fontSize: isDesktop ? 28 : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add some products to get started',
                        style: TextStyle(
                          fontSize: isDesktop ? 16 : 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      SizedBox(height: isDesktop ? 32 : 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context, true),
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Start Shopping'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 32 : 24,
                            vertical: isDesktop ? 16 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final total = calculateTotal(items);

              return Column(
                children: [
                  // Cart Items List
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.all(isDesktop ? 24 : 16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final imageUrl = getImageUrl(item);
                        final price = (item['price'] as num?)?.toDouble() ?? 0;
                        final quantity = item['quantity'] as int? ?? 1;
                        final itemTotal = price * quantity;

                        return Container(
                          margin: EdgeInsets.only(
                            bottom: isDesktop ? 16 : 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(isDesktop ? 16 : 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    imageUrl,
                                    width: isDesktop ? 120 : (isTablet ? 100 : 80),
                                    height: isDesktop ? 120 : (isTablet ? 100 : 80),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: isDesktop ? 120 : 80,
                                        height: isDesktop ? 120 : 80,
                                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                                        child: Icon(
                                          Icons.shopping_bag,
                                          size: isDesktop ? 40 : 30,
                                          color: const Color(0xFF6C63FF),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(width: isDesktop ? 16 : 12),

                                // Product Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['name'] ?? 'Product',
                                              style: TextStyle(
                                                fontSize: isDesktop ? 18 : 16,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFF2D3142),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                            iconSize: isDesktop ? 24 : 20,
                                            onPressed: () => removeItem(
                                              item['id'].toString(),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: isDesktop ? 8 : 6),
                                      Text(
                                        '₹${price.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: isDesktop ? 20 : 18,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF6C63FF),
                                        ),
                                      ),
                                      SizedBox(height: isDesktop ? 12 : 8),

                                      // Quantity Controls
                                      Row(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF8F9FA),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.remove),
                                                  iconSize: isDesktop ? 20 : 18,
                                                  color: const Color(0xFF6C63FF),
                                                  onPressed: () => updateQuantity(
                                                    item['id'].toString(),
                                                    quantity - 1,
                                                  ),
                                                ),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: isDesktop ? 16 : 12,
                                                  ),
                                                  child: Text(
                                                    quantity.toString(),
                                                    style: TextStyle(
                                                      fontSize: isDesktop ? 18 : 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: const Color(0xFF2D3142),
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.add),
                                                  iconSize: isDesktop ? 20 : 18,
                                                  color: const Color(0xFF6C63FF),
                                                  onPressed: () => updateQuantity(
                                                    item['id'].toString(),
                                                    quantity + 1,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '₹${itemTotal.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontSize: isDesktop ? 18 : 16,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF2D3142),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom Total Section
                  Container(
                    padding: EdgeInsets.all(isDesktop ? 24 : 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 15,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Column(
                        children: [
                          // Subtotal
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                '₹${total.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3142),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Shipping
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Shipping',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                'FREE',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF4CAF50),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Divider(color: Colors.grey[300]),
                          ),
                          // Total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: isDesktop ? 24 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2D3142),
                                ),
                              ),
                              Text(
                                '₹${total.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: isDesktop ? 28 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF6C63FF),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isDesktop ? 20 : 16),
                          // Checkout Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Proceeding to checkout...'),
                                    backgroundColor: Color(0xFF4CAF50),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                minimumSize: Size(0, isDesktop ? 64 : 56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.shopping_cart_checkout),
                                  SizedBox(width: isDesktop ? 12 : 8),
                                  Text(
                                    'Proceed to Checkout',
                                    style: TextStyle(
                                      fontSize: isDesktop ? 18 : 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
