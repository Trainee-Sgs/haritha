import 'dart:math';

class MockApiService {
  final Random _random = Random();

  Future<String> getAiResponse(String userQuery) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final lowerQuery = userQuery.toLowerCase();

    // Track Order - Multiple Variations
    if (lowerQuery.contains('track') || 
        lowerQuery.contains('status') ||
        lowerQuery.contains('where is') ||
        lowerQuery.contains('order')) {
      final responses = [
        'Your order #12345 is in transit! 📦 Expected delivery: Tomorrow by 5 PM.',
        'Great news! Order #12345 is out for delivery today! 🚚 You should receive it soon.',
        'I checked order #12345 - it shipped this morning and will arrive tomorrow. ✈️',
        'Order #12345 is on the way! Track it here: shopease.com/track/12345 🔍',
        'Your package #12345 left our warehouse 2 hours ago. Arriving tomorrow! 🎉',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Cancel Order
    else if (lowerQuery.contains('cancel')) {
      final responses = [
        'To cancel your order:\n1. Go to My Orders\n2. Select your order\n3. Tap "Cancel Order"\n\nYou can cancel within 24 hours! ⏰',
        'Cancellation is easy! Just go to Order History → Select Order → Cancel. Need me to guide you? 🛑',
        'You have 24 hours to cancel! Open your order and tap the red Cancel button. Want help? 💬',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Refund/Return
    else if (lowerQuery.contains('refund') || 
             lowerQuery.contains('return') ||
             lowerQuery.contains('money back')) {
      final responses = [
        'Refunds are processed within 5-7 business days after we receive your return. Keep items in original packaging! 📦',
        'We process refunds within a week of receiving returns. Items must be unused and in original condition. ✅',
        'Returns accepted within 30 days! Refund takes 5-7 business days. Need a return label? 🏷️',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Delivery/Shipping
    else if (lowerQuery.contains('delivery') || 
             lowerQuery.contains('shipping') ||
             lowerQuery.contains('when will')) {
      final responses = [
        'Standard delivery: 3-5 days 📅\nExpress: 1-2 days ⚡\nFree shipping on orders over \$50! 🎁',
        'We offer same-day delivery in select cities! Standard shipping takes 3-5 business days. 🚀',
        'Your order ships within 24 hours! Standard delivery: 3-5 days. Want to upgrade to express? ⚡',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Payment
    else if (lowerQuery.contains('payment') || lowerQuery.contains('pay')) {
      final responses = [
        'We accept:\n• Credit/Debit Cards 💳\n• UPI\n• Net Banking\n• Digital Wallets\n\nAll payments are 100% secure! 🔒',
        'Payment methods: Cards, UPI, PayPal, Apple Pay, Google Pay. Choose what\'s convenient! 💰',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Help/Support
    else if (lowerQuery.contains('help') || lowerQuery.contains('support')) {
      final responses = [
        'I\'m here to help! 😊\n\nI can assist with:\n• Order tracking\n• Cancellations\n• Refunds\n• Shipping info\n\nWhat do you need?',
        'Happy to assist! 💭 Ask about tracking, cancellations, refunds, or shipping!',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Greetings
    else if (lowerQuery.contains('hello') || 
             lowerQuery.contains('hi') ||
             lowerQuery.contains('hey')) {
      final responses = [
        'Hello! 👋 How can I help you with your order today?',
        'Hi there! 😊 What can I do for you?',
        'Hey! 🙌 Need help with an order? Just ask!',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Thank You
    else if (lowerQuery.contains('thank')) {
      final responses = [
        'You\'re welcome! 😊 Happy to help anytime!',
        'My pleasure! 🌟 Anything else you need?',
        'Glad I could help! Feel free to ask if you have more questions! 💙',
      ];
      return responses[_random.nextInt(responses.length)];
    }

    // Default
    else {
      final responses = [
        'Thank you for contacting Shop Easy! 🛍️\n\nI can help you with:\n📦 Order tracking\n🛑 Cancellations\n💳 Refunds\n🚚 Shipping\n\nWhat would you like to know?',
        'Hi! I\'m your Shop Easy assistant. 💬\n\nAsk me about order status, delivery times, returns, or anything else!',
      ];
      return responses[_random.nextInt(responses.length)];
    }
  }
}
