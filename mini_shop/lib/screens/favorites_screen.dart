import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<dynamic> favoriteProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => isLoading = true);
    try {
      final favorites = await ApiService.getFavorites();
      setState(() {
        favoriteProducts = favorites;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error loading favorites: $e');
    }
  }

  Future<void> _removeFromFavorites(dynamic product) async {
    try {
      await ApiService.removeFromFavorites(product['id'] ?? product['name']);
      setState(() {
        favoriteProducts.removeWhere((p) => 
          (p['id'] ?? p['name']) == (product['id'] ?? product['name'])
        );
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product['name']} removed from favorites'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String getImageUrl(dynamic product) {
    if (product['imageUrl'] != null && product['imageUrl'].toString().startsWith('http')) {
      return product['imageUrl'];
    }
    if (product['image'] != null && product['image'].toString().startsWith('http')) {
      return product['image'];
    }
    return 'https://via.placeholder.com/150/6C63FF/FFFFFF?text=${Uri.encodeComponent(product['name'] ?? 'Product')}';
  }

  Widget buildRatingStars(double rating) {
    List<Widget> stars = [];
    final displayRating = rating > 5 ? 5.0 : rating;
    
    for (int i = 1; i <= 5; i++) {
      if (i <= displayRating.floor()) {
        stars.add(const Icon(Icons.star, color: Color(0xFFFFB800), size: 14));
      } else if (i - displayRating <= 0.5) {
        stars.add(const Icon(Icons.star_half, color: Color(0xFFFFB800), size: 14));
      } else {
        stars.add(Icon(Icons.star_border, color: Colors.grey[300], size: 14));
      }
    }
    return Row(children: stars);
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
            title: Text(
              'My Favorites',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isDesktop ? 24 : 20,
              ),
            ),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (favoriteProducts.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Clear All Favorites?'),
                        content: const Text('Are you sure you want to remove all items from your favorites?'),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await ApiService.clearFavorites();
                              setState(() => favoriteProducts.clear());
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('All favorites cleared'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C63FF),
                  ),
                )
              : favoriteProducts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: isDesktop ? 120 : 100,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: isDesktop ? 24 : 20),
                          Text(
                            'No Favorites Yet',
                            style: TextStyle(
                              fontSize: isDesktop ? 28 : 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Start adding products to your wishlist!',
                            style: TextStyle(
                              fontSize: isDesktop ? 16 : 14,
                              color: Colors.grey[500],
                            ),
                          ),
                          SizedBox(height: isDesktop ? 32 : 24),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.shopping_bag),
                            label: const Text('Start Shopping'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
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
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFavorites,
                      color: const Color(0xFF6C63FF),
                      child: GridView.builder(
                        padding: EdgeInsets.all(isDesktop ? 24 : 16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isDesktop ? 4 : (isTablet ? 3 : 2),
                          crossAxisSpacing: isDesktop ? 20 : 12,
                          mainAxisSpacing: isDesktop ? 20 : 12,
                          childAspectRatio: isDesktop ? 0.75 : 0.68,
                        ),
                        itemCount: favoriteProducts.length,
                        itemBuilder: (context, index) {
                          final product = favoriteProducts[index];
                          final imageUrl = getImageUrl(product);
                          final rating = product['rating'] != null
                              ? double.tryParse(product['rating'].toString()) ?? 0
                              : 0.0;

                          return Hero(
                            tag: 'favorite_${product['id'] ?? product['name']}',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(product: product),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadFavorites();
                                  }
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(20),
                                              topRight: Radius.circular(20),
                                            ),
                                            child: Image.network(
                                              imageUrl,
                                              height: isDesktop ? 180 : 140,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Container(
                                                  height: isDesktop ? 180 : 140,
                                                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                                                  child: Icon(
                                                    Icons.shopping_bag,
                                                    size: isDesktop ? 60 : 50,
                                                    color: const Color(0xFF6C63FF),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.1),
                                                    blurRadius: 8,
                                                  ),
                                                ],
                                              ),
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.favorite,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                                onPressed: () => _removeFromFavorites(product),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.all(isDesktop ? 14 : 12),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product['name'] ?? 'No Name',
                                                style: TextStyle(
                                                  fontSize: isDesktop ? 16 : 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF2D3142),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(height: isDesktop ? 8 : 6),
                                              Row(
                                                children: [
                                                  buildRatingStars(rating),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    rating.toStringAsFixed(1),
                                                    style: TextStyle(
                                                      fontSize: isDesktop ? 13 : 12,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const Spacer(),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '₹${product['price'] ?? 0}',
                                                      style: TextStyle(
                                                        fontSize: isDesktop ? 20 : 18,
                                                        color: const Color(0xFF6C63FF),
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () async {
                                                      await ApiService.addToCart({
                                                        'name': product['name'],
                                                        'price': product['price'],
                                                        'imageUrl': imageUrl,
                                                        'quantity': 1,
                                                      });
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(
                                                          content: const Text('✅ Added to cart'),
                                                          backgroundColor: const Color(0xFF4CAF50),
                                                          behavior: SnackBarBehavior.floating,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(10),
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      padding: EdgeInsets.all(isDesktop ? 10 : 8),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF6C63FF),
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                      child: Icon(
                                                        Icons.add_shopping_cart,
                                                        size: isDesktop ? 20 : 18,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        );
      },
    );
  }
}
