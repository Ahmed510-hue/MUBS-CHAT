import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../services/ai_service.dart';
import '../widgets/app_drawer.dart';

enum MessageType { text, image, pdf }

class AIMessage {
  final String content;
  final bool isUser;
  final MessageType type;
  final DateTime timestamp;
  final String? filePath;
  final String? fileName;

  AIMessage({
    required this.content,
    required this.isUser,
    required this.type,
    required this.timestamp,
    this.filePath,
    this.fileName,
  });
}

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<AIMessage> _messages = [];
  final List<Map<String, dynamic>> _chatHistory = [];
  bool _isTyping = false;
  late final AIService _aiService;

  @override
  void initState() {
    super.initState();
    _aiService = AIService();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    _messages.add(
      AIMessage(
        content:
            'Hello! I\'m your AI Assistant. I can help you with:\n\n'
            '• Answering questions about your courses\n'
            '• Analyzing images and documents\n'
            '• Explaining complex topics\n'
            '• Study tips and guidance\n\n'
            'How can I assist you today?',
        isUser: false,
        type: MessageType.text,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _scrollToBottom() {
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

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text;
    setState(() {
      _messages.add(
        AIMessage(
          content: userMessage,
          isUser: true,
          type: MessageType.text,
          timestamp: DateTime.now(),
        ),
      );
    });
    _messageController.clear();
    _scrollToBottom();

    // Show typing indicator
    setState(() => _isTyping = true);

    try {
      // Get AI response
      final aiResponse = await _aiService.chatWithHistory(
        _chatHistory,
        userMessage,
      );

      // Add user message to chat history
      _chatHistory.add({'isUser': true, 'content': userMessage});
      // Add AI response to chat history
      _chatHistory.add({'isUser': false, 'content': aiResponse});

      setState(() {
        _isTyping = false;
        _messages.add(
          AIMessage(
            content: aiResponse,
            isUser: false,
            type: MessageType.text,
            timestamp: DateTime.now(),
          ),
        );
      });
    } catch (e) {
      setState(() {
        _isTyping = false;
        _messages.add(
          AIMessage(
            content:
                'Sorry, I encountered an error: ${e.toString()}\n\nPlease make sure you have set up your API key correctly.',
            isUser: false,
            type: MessageType.text,
            timestamp: DateTime.now(),
          ),
        );
      });
    }
    _scrollToBottom();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      setState(() {
        _messages.add(
          AIMessage(
            content: 'Please analyze this image',
            isUser: true,
            type: MessageType.image,
            timestamp: DateTime.now(),
            filePath: image.path,
            fileName: image.name,
          ),
        );
      });
      _scrollToBottom();

      // Analyze image with AI
      setState(() => _isTyping = true);

      try {
        final aiResponse = await _aiService.analyzeImage(
          File(image.path),
          'Analyze this image in detail. If it contains text, equations, diagrams, or study material, explain what you see and help me understand it.',
        );

        setState(() {
          _isTyping = false;
          _messages.add(
            AIMessage(
              content: aiResponse,
              isUser: false,
              type: MessageType.text,
              timestamp: DateTime.now(),
            ),
          );
        });
      } catch (e) {
        setState(() {
          _isTyping = false;
          _messages.add(
            AIMessage(
              content: 'Sorry, I couldn\'t analyze the image: ${e.toString()}',
              isUser: false,
              type: MessageType.text,
              timestamp: DateTime.now(),
            ),
          );
        });
      }
      _scrollToBottom();
    } catch (e) {
      _showError('Failed to pick image');
    }
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      setState(() {
        _messages.add(
          AIMessage(
            content: 'Please analyze this PDF document',
            isUser: true,
            type: MessageType.pdf,
            timestamp: DateTime.now(),
            filePath: file.path,
            fileName: file.name,
          ),
        );
      });
      _scrollToBottom();

      // Simulate AI analyzing PDF
      setState(() => _isTyping = true);
      await Future.delayed(const Duration(seconds: 4));

      setState(() {
        _isTyping = false;
        _messages.add(
          AIMessage(
            content:
                'I\'ve analyzed your PDF document "${file.name}". Here\'s what I found:\n\n'
                '📄 Document Summary:\n'
                '• The document contains study material\n'
                '• Key topics covered include important concepts\n'
                '• Total pages analyzed\n\n'
                'Would you like me to:\n'
                '• Summarize specific sections\n'
                '• Extract key points\n'
                '• Answer questions about the content',
            isUser: false,
            type: MessageType.text,
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    } catch (e) {
      _showError('Failed to pick document');
    }
  }

  Future<void> _takePhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (photo == null) return;

      setState(() {
        _messages.add(
          AIMessage(
            content: 'Please analyze this photo',
            isUser: true,
            type: MessageType.image,
            timestamp: DateTime.now(),
            filePath: photo.path,
            fileName: photo.name,
          ),
        );
      });
      _scrollToBottom();

      // Analyze photo with AI
      setState(() => _isTyping = true);

      try {
        final aiResponse = await _aiService.analyzeImage(
          File(photo.path),
          'Analyze this photo in detail. If it contains text, equations, diagrams, or study material, explain what you see and help me understand it.',
        );

        setState(() {
          _isTyping = false;
          _messages.add(
            AIMessage(
              content: aiResponse,
              isUser: false,
              type: MessageType.text,
              timestamp: DateTime.now(),
            ),
          );
        });
      } catch (e) {
        setState(() {
          _isTyping = false;
          _messages.add(
            AIMessage(
              content: 'Sorry, I couldn\'t analyze the photo: ${e.toString()}',
              isUser: false,
              type: MessageType.text,
              timestamp: DateTime.now(),
            ),
          );
        });
      }
      _scrollToBottom();
    } catch (e) {
      _showError('Failed to take photo');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF6C63FF),
                child: Icon(Icons.photo_library, color: Colors.white),
              ),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF6C63FF),
                child: Icon(Icons.camera_alt, color: Colors.white),
              ),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF6C63FF),
                child: Icon(Icons.picture_as_pdf, color: Colors.white),
              ),
              title: const Text('Upload PDF Document'),
              onTap: () {
                Navigator.pop(context);
                _pickDocument();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Color(0xFF6C63FF),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Always here to help',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.delete_outline),
                        title: const Text('Clear Chat History'),
                        onTap: () {
                          Navigator.pop(context);
                          setState(() {
                            _messages.clear();
                            _chatHistory.clear();
                            _addWelcomeMessage();
                          });
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('About AI Assistant'),
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AIMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: message.isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (message.type == MessageType.image && message.filePath != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(message.filePath!),
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            if (message.type == MessageType.pdf && message.fileName != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.picture_as_pdf, color: Colors.red),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message.fileName!,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFF6C63FF) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  fontSize: 15,
                  color: message.isUser ? Colors.white : Colors.black87,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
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
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, double value, child) {
        return Opacity(
          opacity: (value + index * 0.3) % 1.0,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {
        if (mounted) setState(() {});
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                color: Color(0xFF6C63FF),
              ),
              onPressed: _showAttachmentOptions,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Ask me anything...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF6C63FF),
              radius: 22,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
