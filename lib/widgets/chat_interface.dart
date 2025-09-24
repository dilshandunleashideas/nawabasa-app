import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../providers/voice_transcriber_provider.dart';
import 'chat_message_bubble.dart';

class ChatInterface extends StatefulWidget {
  final List<ChatMessage> messages;
  final String currentMessage;
  final bool isListening;
  final Color themeColor;
  final VoidCallback? onMicTap;
  final VoidCallback? onStopListening;
  final Function(String)? onSendMessage;

  const ChatInterface({
    super.key,
    required this.messages,
    required this.currentMessage,
    required this.isListening,
    required this.themeColor,
    this.onMicTap,
    this.onStopListening,
    this.onSendMessage,
  });

  @override
  State<ChatInterface> createState() => _ChatInterfaceState();
}

class _ChatInterfaceState extends State<ChatInterface> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {}); // Update UI when text changes
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChatInterface oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update text field with spoken text
    if (widget.currentMessage != oldWidget.currentMessage) {
      _textController.text = widget.currentMessage;
      // Move cursor to end
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    }
    
    // Clear text field when listening stops and no current message
    if (oldWidget.isListening && !widget.isListening && widget.currentMessage.isEmpty) {
      _textController.clear();
    }
    
    // Scroll to bottom when new messages are added
    if (widget.messages.length > oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Chat messages list
          Expanded(
            child: widget.messages.isEmpty 
                ? _buildEmptyState(context)
                : ListView.builder(
                    controller: _scrollController,
                    reverse: false, // Show newest at bottom like ChatGPT
                    padding: const EdgeInsets.only(top: 20, bottom: 20),
                    itemCount: widget.messages.length,
                    itemBuilder: (context, index) {
                      return ChatMessageBubble(
                        message: widget.messages[index],
                        themeColor: widget.themeColor,
                      );
                    },
                  ),
          ),
          
          // Input area (similar to ChatGPT)
          _buildInputArea(context),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: widget.themeColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mic_none_outlined,
              size: 40,
              color: widget.themeColor,
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Start a conversation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Tap the microphone to start transcribing your speech',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isNotEmpty && widget.onSendMessage != null) {
      widget.onSendMessage!(text);
      _textController.clear();
      _focusNode.requestFocus(); // Keep focus on text field
    }
  }

  Widget _buildInputArea(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input row
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Text input field like ChatGPT
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Plus button (attachment)
                      Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.add,
                          size: 20,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      
                      // Text field
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: widget.isListening 
                                ? 'Listening...'
                                : 'Ask anything',
                            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      
                      // Right side buttons container
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Send button (inside text field) - shows when text is available
                          if (_textController.text.trim().isNotEmpty && !widget.isListening)
                            GestureDetector(
                              onTap: _sendMessage,
                              child: Container(
                                margin: const EdgeInsets.all(6),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: widget.themeColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_upward,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          // Mic button - shows when no text or listening
                          else
                            GestureDetector(
                              onTap: widget.isListening ? widget.onStopListening : widget.onMicTap,
                              child: Container(
                                margin: const EdgeInsets.all(6),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: widget.isListening 
                                      ? widget.themeColor 
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                  boxShadow: widget.isListening ? [
                                    BoxShadow(
                                      color: widget.themeColor.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ] : null,
                                ),
                                child: Icon(
                                  widget.isListening ? Icons.stop : Icons.mic,
                                  size: 20,
                                  color: widget.isListening 
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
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
        ],
      ),
    );
  }
}