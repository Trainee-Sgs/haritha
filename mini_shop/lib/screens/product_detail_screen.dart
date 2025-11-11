import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final dynamic product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;
  bool isFavorite = false;
  bool isAddingToCart = false;
  bool showFullDescription = false;
  String selectedSize = 'M';
  String selectedColor = 'Blue';

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    final favorite = await ApiService.isFavorite(
      widget.product['id']?.toString() ?? widget.product['name'].toString()
    );
    setState(() {
      isFavorite = favorite;
    });
  }

  String getImageUrl() {
    if (widget.product['imageUrl'] != null &&
        widget.product['imageUrl'].toString().startsWith('http')) {
      return widget.product['imageUrl'];
    }
    if (widget.product['image'] != null &&
        widget.product['image'].toString().startsWith('http')) {
      return widget.product['image'];
    }
    return 'https://via.placeholder.com/400/6C63FF/FFFFFF?text=${Uri.encodeComponent(widget.product['name'] ?? 'Product')}';
  }

  Widget buildRatingStars(double rating, double size) {
    List<Widget> stars = [];
    final displayRating = rating > 5 ? 5.0 : rating;

    for (int i = 1; i <= 5; i++) {
      stars.add(
        Icon(
          i <= displayRating.floor()
              ? Icons.star
              : (i - displayRating <= 0.5 ? Icons.star_half : Icons.star_border),
          color: i <= displayRating.ceil()
              ? const Color(0xFFFFB800)
              : Colors.grey[300],
          size: size,
        ),
      );
    }
    return Row(children: stars);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = getImageUrl();
    final rating = widget.product['rating'] != null
        ? double.tryParse(widget.product['rating'].toString()) ?? 0
        : 0.0;
    final displayRating = rating > 5 ? 5.0 : rating;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isDesktop = screenWidth >= 900;
        final isTablet = screenWidth >= 600 && screenWidth < 900;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3142)),
              onPressed: () => Navigator.pop(context, true),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Color(0xFF2D3142)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Share functionality coming soon!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : const Color(0xFF2D3142),
                ),
                onPressed: () async {
                  if (isFavorite) {
                    await ApiService.removeFromFavorites(
                      widget.product['id']?.toString() ?? widget.product['name'].toString()
                    );
                    setState(() => isFavorite = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Removed from favorites'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  } else {
                    await ApiService.addToFavorites(widget.product);
                    setState(() => isFavorite = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('❤️ Added to favorites!'),
                        backgroundColor: const Color(0xFF4CAF50),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Container(
                  width: double.infinity,
                  height: isDesktop ? 500 : (isTablet ? 400 : 350),
                  color: Colors.white,
                  child: Stack(
                    children: [
                      Center(
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFF6C63FF).withOpacity(0.1),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_bag,
                                    size: isDesktop ? 120 : 100,
                                    color: const Color(0xFF6C63FF),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    widget.product['name'] ?? 'Product',
                                    style: TextStyle(
                                      fontSize: isDesktop ? 20 : 16,
                                      color: const Color(0xFF6C63FF),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                                color: const Color(0xFF6C63FF),
                              ),
                            );
                          },
                        ),
                      ),
                      // Discount Badge
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6B6B), Color(0xFFFF5252)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            '20% OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Product Details Container
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 40 : (isTablet ? 28 : 24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 16 : 12,
                            vertical: isDesktop ? 8 : 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF6C63FF).withOpacity(0.2),
                                const Color(0xFF6C63FF).withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            widget.product['category'] ?? 'General',
                            style: TextStyle(
                              color: const Color(0xFF6C63FF),
                              fontSize: isDesktop ? 14 : 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),

                        // Product Name
                        Text(
                          widget.product['name'] ?? 'Product Name',
                          style: TextStyle(
                            fontSize: isDesktop ? 32 : (isTablet ? 28 : 24),
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3142),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),

                        // Rating
                        Row(
                          children: [
                            buildRatingStars(displayRating, isDesktop ? 22 : 20),
                            const SizedBox(width: 8),
                            Text(
                              '${displayRating.toStringAsFixed(1)} (${widget.product['reviews'] ?? '127'} reviews)',
                              style: TextStyle(
                                fontSize: isDesktop ? 16 : 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isDesktop ? 28 : 20),

                        // Stock Info
                        Container(
                          padding: EdgeInsets.all(isDesktop ? 16 : 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF4CAF50).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4CAF50),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              SizedBox(width: isDesktop ? 12 : 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'In Stock',
                                      style: TextStyle(
                                        fontSize: isDesktop ? 16 : 14,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF4CAF50),
                                      ),
                                    ),
                                    Text(
                                      'Ready to ship within 24 hours',
                                      style: TextStyle(
                                        fontSize: isDesktop ? 13 : 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isDesktop ? 28 : 20),

                        // Price & Quantity
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Price',
                                    style: TextStyle(
                                      fontSize: isDesktop ? 16 : 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: isDesktop ? 8 : 4),
                                  Text(
                                    '₹${widget.product['price'] ?? 0}',
                                    style: TextStyle(
                                      fontSize: isDesktop ? 38 : (isTablet ? 34 : 30),
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF6C63FF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Quantity Selector
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F9FA),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (quantity > 1) {
                                        setState(() => quantity--);
                                      }
                                    },
                                    icon: const Icon(Icons.remove),
                                    color: const Color(0xFF6C63FF),
                                    iconSize: isDesktop ? 24 : 20,
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isDesktop ? 20 : 16,
                                    ),
                                    child: Text(
                                      quantity.toString(),
                                      style: TextStyle(
                                        fontSize: isDesktop ? 20 : 18,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2D3142),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() => quantity++);
                                    },
                                    icon: const Icon(Icons.add),
                                    color: const Color(0xFF6C63FF),
                                    iconSize: isDesktop ? 24 : 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isDesktop ? 32 : 24),

                        // Size Selector
                        Text(
                          'Select Size',
                          style: TextStyle(
                            fontSize: isDesktop ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3142),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: ['XS', 'S', 'M', 'L', 'XL', 'XXL'].map((size) {
                            final isSelected = selectedSize == size;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedSize = size);
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isDesktop ? 20 : 16,
                                  vertical: isDesktop ? 12 : 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF6C63FF)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF6C63FF)
                                        : Colors.grey[300]!,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  size,
                                  style: TextStyle(
                                    fontSize: isDesktop ? 16 : 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: isDesktop ? 32 : 24),

                        // Color Selector
                        Text(
                          'Select Color',
                          style: TextStyle(
                            fontSize: isDesktop ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3142),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: {
                            'Blue': const Color(0xFF6C63FF),
                            'Red': const Color(0xFFFF5252),
                            'Green': const Color(0xFF4CAF50),
                            'Black': const Color(0xFF2D3142),
                            'Pink': const Color(0xFFE91E63),
                          }.entries.map((entry) {
                            final isSelected = selectedColor == entry.key;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedColor = entry.key);
                              },
                              child: Container(
                                width: isDesktop ? 50 : 45,
                                height: isDesktop ? 50 : 45,
                                decoration: BoxDecoration(
                                  color: entry.value,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? Colors.white : Colors.transparent,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: entry.value.withOpacity(isSelected ? 0.5 : 0.3),
                                      blurRadius: isSelected ? 12 : 6,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 24,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Color: $selectedColor',
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: isDesktop ? 32 : 24),

                        // Description
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: isDesktop ? 22 : 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3142),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),
                        Text(
                          widget.product['description'] ??
                              'High-quality product with premium features and excellent durability. Perfect for everyday use with modern design and functionality. Carefully crafted to meet your needs and exceed expectations.',
                          style: TextStyle(
                            fontSize: isDesktop ? 17 : 15,
                            color: Colors.grey[700],
                            height: 1.6,
                          ),
                          maxLines: showFullDescription ? null : 3,
                          overflow:
                              showFullDescription ? null : TextOverflow.ellipsis,
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              showFullDescription = !showFullDescription;
                            });
                          },
                          child: Text(
                            showFullDescription ? 'Read Less' : 'Read More',
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 32 : 24),

                        // Features
                        Container(
                          padding: EdgeInsets.all(isDesktop ? 24 : 20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF6C63FF).withOpacity(0.05),
                                const Color(0xFF6C63FF).withOpacity(0.02),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Why Choose This Product?',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2D3142),
                                ),
                              ),
                              SizedBox(height: isDesktop ? 16 : 12),
                              _buildFeature(
                                  Icons.verified_outlined, 'Quality Guaranteed', isDesktop),
                              _buildFeature(Icons.local_shipping_outlined,
                                  'Free Shipping Available', isDesktop),
                              _buildFeature(
                                  Icons.replay_outlined, '30 Days Return Policy', isDesktop),
                              _buildFeature(Icons.support_agent_outlined,
                                  '24/7 Customer Support', isDesktop),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: EdgeInsets.all(isDesktop ? 28 : 20),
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
              child: Row(
                children: [
                  // Buy Now
                  Expanded(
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
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6C63FF),
                        minimumSize: Size(0, isDesktop ? 64 : 56),
                        side: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Buy Now',
                        style: TextStyle(
                          fontSize: isDesktop ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isDesktop ? 16 : 12),
                  // Add to Cart
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: isAddingToCart
                          ? null
                          : () async {
                              setState(() => isAddingToCart = true);

                              try {
                                await ApiService.addToCart({
                                  'name': widget.product['name'],
                                  'price': widget.product['price'],
                                  'imageUrl': imageUrl,
                                  'image': imageUrl,
                                  'quantity': quantity,
                                });

                                setState(() => isAddingToCart = false);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle,
                                            color: Colors.white),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            '$quantity ${quantity == 1 ? 'item' : 'items'} added to cart!',
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: const Color(0xFF4CAF50),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    action: SnackBarAction(
                                      label: 'VIEW CART',
                                      textColor: Colors.white,
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const CartScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              } catch (e) {
                                setState(() => isAddingToCart = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: $e'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        minimumSize: Size(0, isDesktop ? 64 : 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isAddingToCart
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shopping_cart_outlined),
                                SizedBox(width: isDesktop ? 12 : 8),
                                Text(
                                  'Add to Cart',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 18 : 16,
                                    fontWeight: FontWeight.bold,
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
        );
      },
    );
  }

  Widget _buildFeature(IconData icon, String text, bool isDesktop) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: isDesktop ? 24 : 20,
              color: const Color(0xFF6C63FF),
            ),
          ),
          SizedBox(width: isDesktop ? 12 : 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: isDesktop ? 15 : 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
