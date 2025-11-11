import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'filter_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> products;
  List<dynamic> allProducts = [];
  List<dynamic> filteredProducts = [];
  TextEditingController searchController = TextEditingController();
  String selectedCategory = 'All';
  Map<String, dynamic> activeFilters = {};
  
  final List<String> categories = [
    'All',
    'Electronics',
    'Fashion',
    'Home',
    'Sports',
    'Books',
    'Toys'
  ];

  @override
  void initState() {
    super.initState();
    products = ApiService.getProducts();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadProducts() async {
    try {
      final data = await ApiService.getProducts();
      setState(() {
        allProducts = data;
        filteredProducts = data;
      });
    } catch (e) {
      print("Error loading products: $e");
    }
  }

  List<String> _getAvailableFilterCategories() {
    if (filteredProducts.isEmpty) return [];
    
    List<String> availableFilters = ['Price Range', 'Rating', 'Brand'];
    
    bool hasClothing = false;
    bool hasElectronics = false;
    bool hasFootwear = false;
    
    for (var product in filteredProducts) {
      final category = (product['category'] ?? '').toString().toLowerCase();
      final name = (product['name'] ?? '').toString().toLowerCase();
      
      if (category.contains('fashion') || 
          name.contains('shoe') || 
          name.contains('jean') || 
          name.contains('shirt') ||
          name.contains('hoodie')) {
        hasClothing = true;
      }
      
      if (name.contains('shoe') || 
          name.contains('sneaker') || 
          name.contains('boot')) {
        hasFootwear = true;
      }
      
      if (category.contains('electronics') || 
          name.contains('phone') || 
          name.contains('laptop') ||
          name.contains('watch') ||
          name.contains('headphone')) {
        hasElectronics = true;
      }
    }
    
    if (hasClothing || hasFootwear) {
      availableFilters.add('Size');
      availableFilters.add('Color');
      availableFilters.add('Gender');
    }
    
    if (hasClothing) {
      availableFilters.add('Material');
    }
    
    if (!availableFilters.contains('Categories')) {
      availableFilters.insert(0, 'Categories');
    }
    
    availableFilters.add('Discount');
    
    return availableFilters;
  }

  void _filterProducts() {
    final query = searchController.text.toLowerCase();
    
    setState(() {
      filteredProducts = allProducts.where((product) {
        final name = (product['name'] ?? '').toLowerCase();
        final description = (product['description'] ?? '').toLowerCase();
        final matchesSearch = query.isEmpty || 
                             name.contains(query) || 
                             description.contains(query);
        
        final productCategory = (product['category'] ?? '').toString();
        final matchesCategory = selectedCategory == 'All' || 
                               productCategory.toLowerCase() == selectedCategory.toLowerCase();
        
        bool matchesAdvancedFilters = true;
        
        if (activeFilters.isNotEmpty) {
          if (activeFilters['priceRange'] != null) {
            final RangeValues range = activeFilters['priceRange'];
            final price = (product['price'] as num?)?.toDouble() ?? 0;
            if (price < range.start || price > range.end) {
              matchesAdvancedFilters = false;
            }
          }
          
          if (activeFilters['minRating'] != null && activeFilters['minRating'] > 0) {
            final rating = (product['rating'] as num?)?.toDouble() ?? 0;
            if (rating < activeFilters['minRating']) {
              matchesAdvancedFilters = false;
            }
          }
          
          if (activeFilters['categories'] != null && 
              (activeFilters['categories'] as List).isNotEmpty) {
            final filterCategories = activeFilters['categories'] as List;
            if (!filterCategories.contains(productCategory)) {
              matchesAdvancedFilters = false;
            }
          }
          
          if (activeFilters['brands'] != null && 
              (activeFilters['brands'] as List).isNotEmpty) {
            final productBrand = product['brand'] ?? '';
            final filterBrands = activeFilters['brands'] as List;
            if (!filterBrands.contains(productBrand)) {
              matchesAdvancedFilters = false;
            }
          }
          
          if (activeFilters['sizes'] != null && 
              (activeFilters['sizes'] as List).isNotEmpty) {
            final productSize = product['size'] ?? '';
            final filterSizes = activeFilters['sizes'] as List;
            if (!filterSizes.contains(productSize)) {
              matchesAdvancedFilters = false;
            }
          }
          
          if (activeFilters['colors'] != null && 
              (activeFilters['colors'] as List).isNotEmpty) {
            final productColor = product['color'] ?? '';
            final filterColors = activeFilters['colors'] as List;
            if (!filterColors.contains(productColor)) {
              matchesAdvancedFilters = false;
            }
          }
        }
        
        return matchesSearch && matchesCategory && matchesAdvancedFilters;
      }).toList();
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      selectedCategory = category;
    });
    _filterProducts();
  }

  void _onSearchChanged(String query) {
    _filterProducts();
  }

  int _getActiveFiltersCount() {
    if (activeFilters.isEmpty) return 0;
    
    int count = 0;
    if ((activeFilters['categories'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['brands'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['sizes'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['colors'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['gender'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['materials'] as List?)?.isNotEmpty ?? false) count++;
    if ((activeFilters['minRating'] ?? 0.0) > 0) count++;
    if ((activeFilters['minDiscount'] ?? 0) > 0) count++;
    return count;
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

  int _getGridColumns(double width) {
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    if (width >= 600) return 3;
    return 2;
  }

  double _getAspectRatio(double width) {
    if (width >= 1200) return 0.75;
    if (width >= 900) return 0.72;
    if (width >= 600) return 0.70;
    return 0.68;
  }

  String getImageUrl(dynamic product) {
    if (product['imageUrl'] != null && 
        product['imageUrl'].toString().startsWith('http')) {
      return product['imageUrl'];
    }
    if (product['image'] != null && 
        product['image'].toString().startsWith('http')) {
      return product['image'];
    }
    return 'https://via.placeholder.com/150/6C63FF/FFFFFF?text=${Uri.encodeComponent(product['name'] ?? 'Product')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final isDesktop = screenWidth >= 900;
          final isTablet = screenWidth >= 600 && screenWidth < 900;

          return RefreshIndicator(
            onRefresh: loadProducts,
            color: const Color(0xFF6C63FF),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // SliverAppBar
                SliverAppBar(
                  expandedHeight: isDesktop ? 140 : (isTablet ? 120 : 100),
                  floating: false,
                  pinned: true,
                  elevation: 0,
                  flexibleSpace: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: FlexibleSpaceBar(
                      title: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag,
                            color: Colors.white,
                            size: isDesktop ? 28 : (isTablet ? 24 : 20),
                          ),
                          SizedBox(width: isDesktop ? 12 : 8),
                          Text(
                            'Shop Easy',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: isDesktop ? 28 : (isTablet ? 24 : 20),
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      titlePadding: EdgeInsets.only(
                        left: isDesktop ? 40 : 20,
                        bottom: 16,
                      ),
                    ),
                  ),
                  actions: [
                    // Favorites Button
                    Container(
                      margin: EdgeInsets.only(right: isDesktop ? 12 : 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.favorite_border,
                              color: Colors.white,
                            ),
                            iconSize: isDesktop ? 28 : 24,
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const FavoritesScreen(),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                          Positioned(
                            right: 4,
                            top: 4,
                            child: FutureBuilder<int>(
                              future: ApiService.getFavoritesCount(),
                              builder: (context, snapshot) {
                                final count = snapshot.data ?? 0;
                                if (count == 0) return const SizedBox.shrink();
                                
                                return Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                    minHeight: 20,
                                  ),
                                  child: Text(
                                    count > 99 ? '99+' : count.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Cart Button
                    Container(
                      margin: EdgeInsets.only(right: isDesktop ? 24 : 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.shopping_bag_outlined,
                              color: Colors.white,
                            ),
                            iconSize: isDesktop ? 28 : 24,
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CartScreen(),
                                ),
                              );
                              if (result == true) {
                                setState(() {});
                              }
                            },
                          ),
                          Positioned(
                            right: 4,
                            top: 4,
                            child: FutureBuilder<int>(
                              future: ApiService.getCartItemCount(),
                              builder: (context, snapshot) {
                                final count = snapshot.data ?? 0;
                                if (count == 0) return const SizedBox.shrink();
                                
                                return Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                    minHeight: 20,
                                  ),
                                  child: Text(
                                    count > 99 ? '99+' : count.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Search Bar and Filters
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : (isTablet ? 24 : 16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: isDesktop ? 30 : 20),
                        
                        // Search Bar with Filter Icon
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isDesktop ? 800 : double.infinity,
                          ),
                          child: Container(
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
                            child: TextField(
                              controller: searchController,
                              onChanged: _onSearchChanged,
                              style: TextStyle(fontSize: isDesktop ? 16 : 14),
                              decoration: InputDecoration(
                                hintText: 'Search products...',
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: const Color(0xFF6C63FF),
                                  size: isDesktop ? 26 : 22,
                                ),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (searchController.text.isNotEmpty)
                                      IconButton(
                                        icon: Icon(
                                          Icons.clear,
                                          color: Colors.grey[600],
                                          size: isDesktop ? 26 : 22,
                                        ),
                                        onPressed: () {
                                          searchController.clear();
                                          _onSearchChanged('');
                                        },
                                      ),
                                    Stack(
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.tune,
                                            color: const Color(0xFF6C63FF),
                                            size: isDesktop ? 26 : 22,
                                          ),
                                          onPressed: () async {
                                            final availableFilters = _getAvailableFilterCategories();
                                            
                                            final result = await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => FilterScreen(
                                                  currentFilters: activeFilters.isEmpty
                                                      ? {
                                                          'categories': <String>[],
                                                          'priceRange': const RangeValues(0, 300000),
                                                          'minRating': 0.0,
                                                          'brands': <String>[],
                                                          'sizes': <String>[],
                                                          'colors': <String>[],
                                                          'gender': <String>[],
                                                          'materials': <String>[],
                                                          'minDiscount': 0,
                                                        }
                                                      : activeFilters,
                                                  availableFilterCategories: availableFilters,
                                                ),
                                              ),
                                            );
                                            
                                            if (result != null) {
                                              setState(() {
                                                activeFilters = result;
                                              });
                                              _filterProducts();
                                            }
                                          },
                                        ),
                                        if (_getActiveFiltersCount() > 0)
                                          Positioned(
                                            right: 8,
                                            top: 8,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              constraints: const BoxConstraints(
                                                minWidth: 16,
                                                minHeight: 16,
                                              ),
                                              child: Text(
                                                _getActiveFiltersCount().toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: isDesktop ? 20 : 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        SizedBox(height: isDesktop ? 24 : 20),
                        
                        // Categories
                        Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: isDesktop ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3142),
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 12),
                        
                        SizedBox(
                          height: isDesktop ? 50 : 45,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              final isSelected = selectedCategory == category;
                              
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: isDesktop ? 12 : 10,
                                ),
                                child: FilterChip(
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isSelected)
                                        const Icon(
                                          Icons.check,
                                          size: 16,
                                          color: Color(0xFF6C63FF),
                                        ),
                                      if (isSelected)
                                        const SizedBox(width: 4),
                                      Text(
                                        category,
                                        style: TextStyle(
                                          fontSize: isDesktop ? 15 : 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    _onCategorySelected(category);
                                  },
                                  backgroundColor: Colors.white,
                                  selectedColor: const Color(0xFF6C63FF)
                                      .withOpacity(0.15),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF6C63FF)
                                        : Colors.grey[700],
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? const Color(0xFF6C63FF)
                                        : Colors.grey[300]!,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isDesktop ? 16 : 12,
                                    vertical: isDesktop ? 12 : 8,
                                  ),
                                  elevation: isSelected ? 2 : 0,
                                  shadowColor: const Color(0xFF6C63FF)
                                      .withOpacity(0.3),
                                ),
                              );
                            },
                          ),
                        ),
                        
                        SizedBox(height: isDesktop ? 20 : 16),
                        
                        // Results count and Clear Filters
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${filteredProducts.length} ${filteredProducts.length == 1 ? 'Product' : 'Products'} Found',
                              style: TextStyle(
                                fontSize: isDesktop ? 16 : 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (searchController.text.isNotEmpty ||
                                selectedCategory != 'All' ||
                                _getActiveFiltersCount() > 0)
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    searchController.clear();
                                    selectedCategory = 'All';
                                    activeFilters = {};
                                    filteredProducts = allProducts;
                                  });
                                },
                                icon: const Icon(Icons.clear_all, size: 18),
                                label: const Text('Clear All'),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF6C63FF),
                                ),
                              ),
                          ],
                        ),
                        
                        SizedBox(height: isDesktop ? 16 : 12),
                      ],
                    ),
                  ),
                ),

                // Product Grid
                filteredProducts.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: isDesktop ? 100 : 80,
                                color: Colors.grey[300],
                              ),
                              SizedBox(height: isDesktop ? 24 : 20),
                              Text(
                                'No products found',
                                style: TextStyle(
                                  fontSize: isDesktop ? 24 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try different search terms or filters',
                                style: TextStyle(
                                  fontSize: isDesktop ? 16 : 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 40 : (isTablet ? 24 : 16),
                        ),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _getGridColumns(screenWidth),
                            crossAxisSpacing: isDesktop ? 20 : (isTablet ? 16 : 12),
                            mainAxisSpacing: isDesktop ? 20 : (isTablet ? 16 : 12),
                            childAspectRatio: _getAspectRatio(screenWidth),
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = filteredProducts[index];
                              final imageUrl = getImageUrl(product);
                              final rating = product['rating'] != null
                                  ? double.tryParse(product['rating'].toString()) ?? 0
                                  : 0.0;
                              final displayRating = rating > 5 ? 5.0 : rating;

                              return Hero(
                                tag: 'product_${product['id']}',
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          pageBuilder: (context, animation, secondaryAnimation) =>
                                              ProductDetailScreen(product: product),
                                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                            const begin = Offset(1.0, 0.0);
                                            const end = Offset.zero;
                                            const curve = Curves.easeInOutCubic;

                                            var tween = Tween(begin: begin, end: end).chain(
                                              CurveTween(curve: curve),
                                            );

                                            return SlideTransition(
                                              position: animation.drive(tween),
                                              child: FadeTransition(
                                                opacity: animation,
                                                child: child,
                                              ),
                                            );
                                          },
                                          transitionDuration: const Duration(milliseconds: 400),
                                        ),
                                      );
                                      if (result == true) {
                                        setState(() {});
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
                                                  height: isDesktop ? 180 : (isTablet ? 160 : 140),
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
                                                  padding: EdgeInsets.all(isDesktop ? 8 : 6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(10),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.1),
                                                        blurRadius: 8,
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    Icons.favorite_border,
                                                    size: isDesktop ? 20 : 18,
                                                    color: const Color(0xFF6C63FF),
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
                                                      buildRatingStars(displayRating),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        displayRating.toStringAsFixed(1),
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
                                                          setState(() {});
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
                            childCount: filteredProducts.length,
                          ),
                        ),
                      ),

                SliverToBoxAdapter(
                  child: SizedBox(height: isDesktop ? 40 : 20),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
