import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://68f9ccf8ef8b2e621e7d78dd.mockapi.io';
  
  // GET: Fetch all products
  static Future<List<dynamic>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  // GET: Fetch cart items
  static Future<List<dynamic>> getCartItems() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cart items: $e');
    }
  }

  // POST: Add item to cart
  static Future<dynamic> addToCart(Map<String, dynamic> product) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': product['name'],
          'price': product['price'],
          'image': product['image'] ?? product['imageUrl'],
          'imageUrl': product['imageUrl'] ?? product['image'],
          'rating': product['rating'] ?? 0,
          'quantity': product['quantity'] ?? 1,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to add to cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding to cart: $e');
    }
  }

  // DELETE: Remove item from cart
  static Future<void> removeFromCart(String itemId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart/$itemId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to remove item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error removing from cart: $e');
    }
  }

  // PUT: Update cart item quantity
  static Future<dynamic> updateCartItem(String itemId, int quantity) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/cart/$itemId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'quantity': quantity}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating cart item: $e');
    }
  }

  // DELETE: Clear entire cart
  static Future<void> clearCart() async {
    try {
      final cartItems = await getCartItems();
      
      for (var item in cartItems) {
        await removeFromCart(item['id'].toString());
      }
    } catch (e) {
      throw Exception('Error clearing cart: $e');
    }
  }

  // GET: Fetch single product by ID
  static Future<dynamic> getProductById(String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$productId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }

  // GET: Search products by query
  static Future<List<dynamic>> searchProducts(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products?search=$query'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to search products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching products: $e');
    }
  }

  // GET: Filter products by category
  static Future<List<dynamic>> getProductsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products?category=$category'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to filter products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error filtering products: $e');
    }
  }

  // GET: Get total cart item count
  static Future<int> getCartItemCount() async {
    try {
      final cartItems = await getCartItems();
      
      int totalCount = 0;
      for (var item in cartItems) {
        final quantity = item['quantity'];
        if (quantity is int) {
          totalCount += quantity;
        } else if (quantity is String) {
          totalCount += int.tryParse(quantity) ?? 1;
        } else {
          totalCount += 1;
        }
      }
      
      return totalCount;
    } catch (e) {
      print('Error getting cart count: $e');
      return 0;
    }
  }

  // GET: Get cart total price
  static Future<double> getCartTotal() async {
    try {
      final cartItems = await getCartItems();
      
      double total = 0.0;
      for (var item in cartItems) {
        final price = (item['price'] as num?)?.toDouble() ?? 0.0;
        final quantity = item['quantity'] as int? ?? 1;
        total += price * quantity;
      }
      
      return total;
    } catch (e) {
      print('Error getting cart total: $e');
      return 0.0;
    }
  }

  // ============= FAVORITES API METHODS =============
  
  // GET: Fetch all favorites
  static Future<List<dynamic>> getFavorites() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/favorites'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load favorites: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching favorites: $e');
    }
  }

  // POST: Add product to favorites
  static Future<dynamic> addToFavorites(Map<String, dynamic> product) async {
    try {
      // Check if already exists
      final favorites = await getFavorites();
      final exists = favorites.any((fav) => 
        fav['productId'] == product['id'] || fav['name'] == product['name']
      );
      
      if (exists) {
        return {'message': 'Already in favorites'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/favorites'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'productId': product['id'],
          'name': product['name'],
          'price': product['price'],
          'imageUrl': product['imageUrl'] ?? product['image'],
          'image': product['image'] ?? product['imageUrl'],
          'rating': product['rating'] ?? 0,
          'category': product['category'] ?? 'General',
          'brand': product['brand'] ?? '',
          'description': product['description'] ?? '',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to add to favorites: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding to favorites: $e');
    }
  }

  // DELETE: Remove product from favorites
  static Future<void> removeFromFavorites(String favoriteId) async {
    try {
      // First, get all favorites to find the matching item
      final favorites = await getFavorites();
      
      // Find the favorite item by productId or id
      final favoriteItem = favorites.firstWhere(
        (fav) => fav['productId'] == favoriteId || fav['id'] == favoriteId,
        orElse: () => null,
      );
      
      if (favoriteItem != null) {
        final response = await http.delete(
          Uri.parse('$baseUrl/favorites/${favoriteItem['id']}'),
          headers: {'Content-Type': 'application/json'},
        );

        if (response.statusCode != 200 && response.statusCode != 204) {
          throw Exception('Failed to remove from favorites: ${response.statusCode}');
        }
      }
    } catch (e) {
      throw Exception('Error removing from favorites: $e');
    }
  }

  // GET: Check if product is in favorites
  static Future<bool> isFavorite(String productId) async {
    try {
      final favorites = await getFavorites();
      return favorites.any((fav) => 
        fav['productId'] == productId || fav['id'] == productId
      );
    } catch (e) {
      print('Error checking favorite status: $e');
      return false;
    }
  }

  // DELETE: Clear all favorites
  static Future<void> clearFavorites() async {
    try {
      final favorites = await getFavorites();
      
      for (var item in favorites) {
        await http.delete(
          Uri.parse('$baseUrl/favorites/${item['id']}'),
          headers: {'Content-Type': 'application/json'},
        );
      }
    } catch (e) {
      throw Exception('Error clearing favorites: $e');
    }
  }

  // GET: Get favorites count
  static Future<int> getFavoritesCount() async {
    try {
      final favorites = await getFavorites();
      return favorites.length;
    } catch (e) {
      print('Error getting favorites count: $e');
      return 0;
    }
  }
}
