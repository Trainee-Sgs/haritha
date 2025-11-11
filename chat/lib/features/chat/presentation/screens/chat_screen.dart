import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../../bloc/chat_bloc.dart';
import '../../bloc/chat_event.dart';
import '../../bloc/chat_state.dart';
import '../../data/services/mock_api_service.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatBloc(MockApiService())
        ..add(LoadChatHistoryEvent()),
      child: const ChatView(),
    );
  }
}

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late stt.SpeechToText _speechToText;
  
  bool _isListening = false;
  bool _speechEnabled = false;
  String _recognizedText = "";
  double _confidenceLevel = 0;

  @override
  void initState() {
    super.initState();
    _speechToText = stt.SpeechToText();
    _initSpeech();
    _messageController.addListener(() {
      if (mounted) setState(() {}); // Added mounted check
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _speechToText.stop();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      final micStatus = await Permission.microphone.request();
      final speechStatus = await Permission.speech.request();
      
      if (micStatus.isGranted && speechStatus.isGranted) {
        _speechEnabled = await _speechToText.initialize(
          onStatus: (status) {
            print('Speech status: $status');
            if (status == 'done' && _isListening && mounted) {
              setState(() => _isListening = false);
            }
          },
          onError: (error) {
            print('Speech error: $error');
            if (mounted) {
              setState(() => _isListening = false);
              _showError('Speech recognition error: ${error.errorMsg}');
            }
          },
        );
        if (mounted) setState(() {});
      } else {
        if (mounted) _showPermissionDialog();
      }
    } catch (e) {
      print('Error initializing speech: $e');
      if (mounted) {
        _showError('Failed to initialize speech recognition');
      }
    }
  }

  Future<void> _startListening() async {
    if (!_speechEnabled) {
      await _initSpeech();
      if (!_speechEnabled) return;
    }

    if (!mounted) return;

    setState(() {
      _isListening = true;
      _recognizedText = "";
      _confidenceLevel = 0;
    });

    try {
      await _speechToText.listen(
        onResult: (result) {
          if (mounted) {
            setState(() {
              _recognizedText = result.recognizedWords;
              _confidenceLevel = result.confidence;
            });
          }
        },
        listenMode: stt.ListenMode.confirmation,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenFor: const Duration(seconds: 30),
      );
    } catch (e) {
      print('Error starting speech recognition: $e');
      if (mounted) {
        setState(() => _isListening = false);
        _showError('Failed to start speech recognition');
      }
    }
  }

  Future<void> _stopListeningAndAnalyze() async {
    await _speechToText.stop();
    
    if (!mounted) return;
    setState(() => _isListening = false);

    if (_recognizedText.trim().isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recognized: "$_recognizedText"'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );

      context.read<ChatBloc>().add(SendMessageEvent(_recognizedText));
      
      setState(() {
        _recognizedText = "";
        _confidenceLevel = 0;
      });
    } else {
      _showError('No speech detected. Please try again.');
    }
  }

  void _cancelListening() async {
    await _speechToText.stop();
    
    if (!mounted) return;
    
    setState(() {
      _isListening = false;
      _recognizedText = "";
      _confidenceLevel = 0;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice recording cancelled'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showPermissionDialog() {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissions Required'),
        content: const Text(
          'Microphone and speech recognition permissions are required for voice messages.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.support_agent,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded( // Added Expanded to prevent overflow
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Order Support',
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'AI Assistant • Online',
                    style: TextStyle(
                      fontSize: isTablet ? 13 : 11,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              // Add menu options here
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF6C63FF).withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Listening indicator banner
            if (_isListening)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(0.2),
                      Colors.purple.withOpacity(0.2),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(color: Colors.blue.withOpacity(0.3)),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PulsingMicIcon(), // Extracted to separate widget
                        const SizedBox(width: 12),
                        const Text(
                          'Listening...',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    if (_recognizedText.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _recognizedText,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Confidence: ${(_confidenceLevel * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            
            Expanded(
              child: BlocConsumer<ChatBloc, ChatState>(
                listener: (context, state) {
                  if (state is ChatLoaded) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToBottom();
                    });
                  }
                },
                builder: (context, state) {
                  if (state is ChatInitial) {
                    return _buildWelcomeScreen(isTablet);
                  }

                  final messages = state is ChatLoaded
                      ? state.messages
                      : state is ChatLoading
                          ? state.messages
                          : [];

                  if (messages.isEmpty) {
                    return _buildWelcomeScreen(isTablet);
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(isTablet ? 20 : 16),
                    itemCount: messages.length + (state is ChatLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (state is ChatLoading && index == messages.length) {
                        return _buildTypingIndicator();
                      }

                      final message = messages[index];
                      return _buildMessageBubble(message, isTablet);
                    },
                  );
                },
              ),
            ),
            _buildMessageInput(context, isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen(bool isTablet) {
    return Center(
      child: SingleChildScrollView( // Added scroll for small screens
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 32 : 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 32 : 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: isTablet ? 80 : 60,
                  color: const Color(0xFF6C63FF),
                ),
              ),
              SizedBox(height: isTablet ? 32 : 24),
              Text(
                'How can we help you?',
                style: TextStyle(
                  fontSize: isTablet ? 26 : 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3142),
                ),
              ),
              SizedBox(height: isTablet ? 16 : 12),
              Text(
                'Ask me anything about your orders',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 18 : 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '💬 Type or 🎤 Speak your question',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 15 : 14,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: isTablet ? 32 : 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  _buildQuickChip('Track Order', Icons.local_shipping),
                  _buildQuickChip('Cancel Order', Icons.cancel),
                  _buildQuickChip('Refund Status', Icons.payment),
                  _buildQuickChip('Delivery Info', Icons.info_outline),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickChip(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        context.read<ChatBloc>().add(SendMessageEvent(label));
      },
      child: Chip(
        avatar: Icon(icon, size: 18, color: const Color(0xFF6C63FF)),
        label: Text(label),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.grey.withOpacity(0.3),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isTablet) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: isTablet ? 16 : 12,
          left: message.isUser ? (isTablet ? 80 : 60) : 0,
          right: message.isUser ? 0 : (isTablet ? 80 : 60),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 14 : 12,
        ),
        decoration: BoxDecoration(
          color: message.isUser ? const Color(0xFF6C63FF) : Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(message.isUser ? 20 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : Colors.black87,
            fontSize: isTablet ? 16 : 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDot(0),
            const SizedBox(width: 4),
            _buildDot(1),
            const SizedBox(width: 4),
            _buildDot(2),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, double value, child) {
        return Opacity(
          opacity: (value + index * 0.3) % 1.0,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageInput(BuildContext context, bool isTablet) {
    final hasText = _messageController.text.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.all(isTablet ? 20 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea( // Added SafeArea for better display
        child: _isListening
            ? _buildListeningControls(isTablet)
            : _buildNormalInput(context, isTablet, hasText),
      ),
    );
  }

  Widget _buildNormalInput(BuildContext context, bool isTablet, bool hasText) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
            ),
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type or speak your message...',
                hintStyle: TextStyle(
                  color: Colors.grey[500],
                  fontSize: isTablet ? 16 : 15,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 24 : 20,
                  vertical: isTablet ? 16 : 14,
                ),
              ),
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
        ),
        SizedBox(width: isTablet ? 16 : 12),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: hasText
                  ? [const Color(0xFF6C63FF), const Color(0xFF5A52D5)]
                  : [Colors.blue[400]!, Colors.blue[600]!],
            ),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(
              hasText ? Icons.send_rounded : Icons.mic,
              color: Colors.white,
              size: isTablet ? 26 : 24,
            ),
            onPressed: () {
              if (hasText) {
                final message = _messageController.text.trim();
                context.read<ChatBloc>().add(SendMessageEvent(message));
                _messageController.clear();
              } else {
                _startListening();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildListeningControls(bool isTablet) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.close, color: Colors.red, size: 28),
          onPressed: _cancelListening,
        ),
        const SizedBox(width: 8),
        _PulsingMicIcon(), // Reusable widget
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Listening...',
                style: TextStyle(
                  fontSize: isTablet ? 16 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              Text(
                'Speak now',
                style: TextStyle(
                  fontSize: isTablet ? 13 : 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF5A52D5)],
            ),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: isTablet ? 26 : 24,
            ),
            onPressed: _stopListeningAndAnalyze,
            tooltip: 'Send to AI',
          ),
        ),
      ],
    );
  }
}

// Extracted pulsing mic icon as separate widget
class _PulsingMicIcon extends StatefulWidget {
  @override
  State<_PulsingMicIcon> createState() => _PulsingMicIconState();
}

class _PulsingMicIconState extends State<_PulsingMicIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mic,
              color: Colors.red,
              size: 24,
            ),
          ),
        );
      },
    );
  }
}
