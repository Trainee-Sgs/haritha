import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final List<String> availableFilterCategories;
  
  const FilterScreen({
    super.key,
    required this.currentFilters,
    this.availableFilterCategories = const [],
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late Map<String, dynamic> appliedFilters;
  String selectedFilterCategory = 'Rating';
  late List<String> filterCategories;
  
  @override
  void initState() {
    super.initState();
    
    appliedFilters = {
      'categories': List<String>.from(widget.currentFilters['categories'] ?? []),
      'priceRange': widget.currentFilters['priceRange'] ?? const RangeValues(0, 300000),
      'minRating': widget.currentFilters['minRating'] ?? 0.0,
      'brands': List<String>.from(widget.currentFilters['brands'] ?? []),
      'sizes': List<String>.from(widget.currentFilters['sizes'] ?? []),
      'colors': List<String>.from(widget.currentFilters['colors'] ?? []),
      'gender': List<String>.from(widget.currentFilters['gender'] ?? []),
      'materials': List<String>.from(widget.currentFilters['materials'] ?? []),
      'minDiscount': widget.currentFilters['minDiscount'] ?? 0,
    };
    
    filterCategories = widget.availableFilterCategories.isNotEmpty
        ? widget.availableFilterCategories
        : ['Categories', 'Price Range', 'Rating', 'Brand', 'Size', 'Color', 'Gender', 'Material', 'Discount'];
    
    if (filterCategories.isNotEmpty) {
      selectedFilterCategory = filterCategories[0];
    }
  }
  
  int _getActiveFiltersCount() {
    int count = 0;
    if ((appliedFilters['categories'] as List).isNotEmpty) count++;
    if ((appliedFilters['brands'] as List).isNotEmpty) count++;
    if ((appliedFilters['sizes'] as List).isNotEmpty) count++;
    if ((appliedFilters['colors'] as List).isNotEmpty) count++;
    if ((appliedFilters['gender'] as List).isNotEmpty) count++;
    if ((appliedFilters['materials'] as List).isNotEmpty) count++;
    if ((appliedFilters['minRating'] as double) > 0) count++;
    if ((appliedFilters['minDiscount'] as int) > 0) count++;
    return count;
  }
  
  void _clearAllFilters() {
    setState(() {
      appliedFilters = {
        'categories': <String>[],
        'priceRange': const RangeValues(0, 300000),
        'minRating': 0.0,
        'brands': <String>[],
        'sizes': <String>[],
        'colors': <String>[],
        'gender': <String>[],
        'materials': <String>[],
        'minDiscount': 0,
      };
    });
  }
  
  // FIXED RATING FILTER - NO OVERFLOW
  Widget _buildRatingFilter() {
    final ratings = [4.5, 4.0, 3.5, 3.0, 2.0];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RadioListTile<double>(
                title: const Text('All Ratings', style: TextStyle(fontSize: 14)),
                value: 0.0,
                groupValue: appliedFilters['minRating'] as double,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    appliedFilters['minRating'] = value ?? 0.0;
                  });
                },
              ),
              ...ratings.map((rating) {
                return RadioListTile<double>(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Row(
                    children: [
                      ...List.generate(5, (i) {
                        return Icon(
                          i < rating.floor() ? Icons.star : Icons.star_border,
                          color: const Color(0xFFFFB800),
                          size: 16,
                        );
                      }),
                      const SizedBox(width: 6),
                      Text(
                        '$rating+',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  value: rating,
                  groupValue: appliedFilters['minRating'] as double,
                  activeColor: const Color(0xFF6C63FF),
                  onChanged: (value) {
                    setState(() {
                      appliedFilters['minRating'] = value ?? 0.0;
                    });
                  },
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildCategoriesFilter() {
    final categories = ['Electronics', 'Fashion', 'Home', 'Sports', 'Books', 'Toys'];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: categories.map((category) {
              final isSelected = (appliedFilters['categories'] as List).contains(category);
              return CheckboxListTile(
                title: Text(category, style: const TextStyle(fontSize: 14)),
                value: isSelected,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      (appliedFilters['categories'] as List).add(category);
                    } else {
                      (appliedFilters['categories'] as List).remove(category);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
  
  Widget _buildPriceRangeFilter() {
    final RangeValues range = appliedFilters['priceRange'] as RangeValues;
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '₹${range.start.round()} - ₹${range.end.round()}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
              const SizedBox(height: 30),
              RangeSlider(
                values: range,
                min: 0,
                max: 300000,
                divisions: 300,
                activeColor: const Color(0xFF6C63FF),
                inactiveColor: Colors.grey[300],
                labels: RangeLabels(
                  '₹${range.start.round()}',
                  '₹${range.end.round()}',
                ),
                onChanged: (values) {
                  setState(() {
                    appliedFilters['priceRange'] = values;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildBrandFilter() {
    final brands = ['Apple', 'Samsung', 'Sony', 'Nike', 'Adidas', 'Puma', 'Dell', 'HP', 'Boat', 'OnePlus'];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: brands.map((brand) {
              final isSelected = (appliedFilters['brands'] as List).contains(brand);
              return CheckboxListTile(
                title: Text(brand, style: const TextStyle(fontSize: 14)),
                value: isSelected,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      (appliedFilters['brands'] as List).add(brand);
                    } else {
                      (appliedFilters['brands'] as List).remove(brand);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSizeFilter() {
    final sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', '6', '7', '8', '9', '10', 'Free'];
    
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2,
            ),
            itemCount: sizes.length,
            itemBuilder: (context, index) {
              final size = sizes[index];
              final isSelected = (appliedFilters['sizes'] as List).contains(size);
              
              return InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      (appliedFilters['sizes'] as List).remove(size);
                    } else {
                      (appliedFilters['sizes'] as List).add(size);
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6C63FF) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[300]!,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildColorFilter() {
    final colors = {
      'Red': Colors.red,
      'Blue': Colors.blue,
      'Green': Colors.green,
      'Yellow': Colors.yellow,
      'Black': Colors.black,
      'White': Colors.white,
      'Pink': Colors.pink,
      'Purple': Colors.purple,
    };
    
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: colors.length,
            itemBuilder: (context, index) {
              final colorName = colors.keys.elementAt(index);
              final colorValue = colors.values.elementAt(index);
              final isSelected = (appliedFilters['colors'] as List).contains(colorName);
              
              return InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      (appliedFilters['colors'] as List).remove(colorName);
                    } else {
                      (appliedFilters['colors'] as List).add(colorName);
                    }
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: colorValue,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[300]!,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check,
                              color: colorName == 'White' ? Colors.black : Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(colorName, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildGenderFilter() {
    final genders = ['Men', 'Women', 'Boys', 'Girls', 'Unisex'];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: genders.map((gender) {
              final isSelected = (appliedFilters['gender'] as List).contains(gender);
              return CheckboxListTile(
                title: Text(gender, style: const TextStyle(fontSize: 14)),
                value: isSelected,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      (appliedFilters['gender'] as List).add(gender);
                    } else {
                      (appliedFilters['gender'] as List).remove(gender);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
  
  Widget _buildMaterialFilter() {
    final materials = ['Cotton', 'Polyester', 'Silk', 'Wool', 'Leather', 'Denim'];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: materials.map((material) {
              final isSelected = (appliedFilters['materials'] as List).contains(material);
              return CheckboxListTile(
                title: Text(material, style: const TextStyle(fontSize: 14)),
                value: isSelected,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      (appliedFilters['materials'] as List).add(material);
                    } else {
                      (appliedFilters['materials'] as List).remove(material);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
  
  Widget _buildDiscountFilter() {
    final discounts = [50, 40, 30, 20, 10];
    
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RadioListTile<int>(
                title: const Text('All Discounts', style: TextStyle(fontSize: 14)),
                value: 0,
                groupValue: appliedFilters['minDiscount'] as int,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (value) {
                  setState(() {
                    appliedFilters['minDiscount'] = value ?? 0;
                  });
                },
              ),
              ...discounts.map((discount) {
                return RadioListTile<int>(
                  title: Text('$discount% or more', style: const TextStyle(fontSize: 14)),
                  value: discount,
                  groupValue: appliedFilters['minDiscount'] as int,
                  activeColor: const Color(0xFF6C63FF),
                  onChanged: (value) {
                    setState(() {
                      appliedFilters['minDiscount'] = value ?? 0;
                    });
                  },
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildFilterContent() {
    switch (selectedFilterCategory) {
      case 'Categories':
        return _buildCategoriesFilter();
      case 'Price Range':
        return _buildPriceRangeFilter();
      case 'Rating':
        return _buildRatingFilter();
      case 'Brand':
        return _buildBrandFilter();
      case 'Size':
        return _buildSizeFilter();
      case 'Color':
        return _buildColorFilter();
      case 'Gender':
        return _buildGenderFilter();
      case 'Material':
        return _buildMaterialFilter();
      case 'Discount':
        return _buildDiscountFilter();
      default:
        return const Center(child: Text('Select a filter'));
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Filters',
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF2D3142)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _clearAllFilters,
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // Left Column - Categories
                Container(
                  width: 120,
                  color: Colors.white,
                  child: ListView.builder(
                    itemCount: filterCategories.length,
                    itemBuilder: (context, index) {
                      final category = filterCategories[index];
                      final isSelected = selectedFilterCategory == category;
                      
                      return InkWell(
                        onTap: () {
                          setState(() {
                            selectedFilterCategory = category;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.white,
                            border: Border(
                              left: BorderSide(
                                color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                                width: 4,
                              ),
                            ),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFF2D3142),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                // Right Column - Filter Options
                Expanded(
                  child: _buildFilterContent(),
                ),
              ],
            ),
          ),
          
          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        side: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6C63FF)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, appliedFilters),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Apply ${_getActiveFiltersCount() > 0 ? '(${_getActiveFiltersCount()})' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
