import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import '../data/services/mock_api_service.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final MockApiService apiService;

  ChatBloc(this.apiService) : super(ChatInitial()) {
    on<SendMessageEvent>(_onSendMessage);
    on<LoadChatHistoryEvent>(_onLoadChatHistory);
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    // Get current messages from state
    final currentMessages = state is ChatLoaded
        ? (state as ChatLoaded).messages
        : state is ChatLoading
            ? (state as ChatLoading).messages
            : <ChatMessage>[];

    // Create user message
    final userMessage = ChatMessage(
      text: event.message,
      isUser: true,
      timestamp: DateTime.now(),
    );

    // Add user message to list
    final updatedMessages = [...currentMessages, userMessage];
    
    // Emit loading state (shows typing indicator)
    emit(ChatLoading(updatedMessages));

    try {
      // Call API service
      final response = await apiService.getAiResponse(event.message);
      
      // Create AI message
      final aiMessage = ChatMessage(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      );

      // Emit loaded state with both messages
      emit(ChatLoaded([...updatedMessages, aiMessage]));
    } catch (e) {
      // Log error for debugging
      print('Error getting AI response: $e');
      
      // Show error state briefly
      emit(ChatError('Failed to get AI response. Please try again.', updatedMessages));
      
      // Return to loaded state after 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      emit(ChatLoaded(updatedMessages));
    }
  }

  Future<void> _onLoadChatHistory(
    LoadChatHistoryEvent event,
    Emitter<ChatState> emit,
  ) async {
    // Initialize with empty chat
    emit(const ChatLoaded([]));
  }
}
