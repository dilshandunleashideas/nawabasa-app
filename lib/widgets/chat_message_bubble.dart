import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../providers/voice_transcriber_provider.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Color themeColor;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Avatar (left side for AI messages)
          if (!message.isFromUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: themeColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
          ],
          
          // Message content
          Expanded(
            child: Column(
              crossAxisAlignment: message.isFromUser 
                  ? CrossAxisAlignment.end 
                  : CrossAxisAlignment.start,
              children: [
                // Message bubble
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: message.isFromUser 
                        ? themeColor.withValues(alpha: 0.1)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(message.isFromUser ? 16 : 4),
                      topRight: Radius.circular(message.isFromUser ? 4 : 16),
                      bottomLeft: const Radius.circular(16),
                      bottomRight: const Radius.circular(16),
                    ),
                    border: Border.all(
                      color: message.isFromUser 
                          ? themeColor.withValues(alpha: 0.2)
                          : Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                    ),
                  ),
                  child: SelectableText(
                    message.content,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.4,
                      color: message.isFromUser 
                          ? themeColor 
                          : null,
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Message metadata and action buttons
                Row(
                  mainAxisAlignment: message.isFromUser 
                      ? MainAxisAlignment.end 
                      : MainAxisAlignment.start,
                  children: [
                    if (!message.isFromUser) ...[
                      // AI message action buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionButton(
                            context,
                            Icons.content_copy,
                            'Copy',
                            () => _copyMessage(context),
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            context,
                            Icons.thumb_up_outlined,
                            'Like',
                            () => _showSnackBar(context, 'Liked message'),
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            context,
                            Icons.thumb_down_outlined,
                            'Dislike',
                            () => _showSnackBar(context, 'Disliked message'),
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            context,
                            Icons.share_outlined,
                            'Share',
                            () => _showSnackBar(context, 'Share feature coming soon'),
                          ),
                          const SizedBox(width: 8),
                          Consumer<VoiceTranscriberProvider>(
                            builder: (context, provider, child) {
                              return _buildActionButton(
                                context,
                                provider.isSpeaking ? Icons.volume_off : Icons.volume_up,
                                provider.isSpeaking ? 'Stop Speaking' : 'Speak',
                                () => _handleSpeakAction(context, provider),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            context,
                            Icons.refresh,
                            'Regenerate',
                            () => _showSnackBar(context, 'Regenerating response...'),
                          ),
                        ],
                      ),
                      const Spacer(),
                    ],
                    
                    // Timestamp and confidence
                    Text(
                      _formatTimestamp(message.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    
                    if (message.isFromUser) ...[
                      const SizedBox(width: 12),
                      // Confidence indicator for user messages
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getConfidenceColor(message.confidence).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.analytics_outlined,
                              size: 12,
                              color: _getConfidenceColor(message.confidence),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${(message.confidence * 100).round()}%',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _getConfidenceColor(message.confidence),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // User Avatar (right side for user messages)
          if (message.isFromUser) ...[
            const SizedBox(width: 12),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: themeColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback onPressed,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
  
  void _copyMessage(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.content));
    _showSnackBar(context, 'Message copied to clipboard');
  }
  
  void _handleSpeakAction(BuildContext context, VoiceTranscriberProvider provider) {
    if (provider.isSpeaking) {
      provider.stopSpeaking();
    } else {
      provider.speakText(message.content);
    }
  }
  
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }
}