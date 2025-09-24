import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:nawabasa/providers/voice_transcriber_provider.dart';
import 'package:nawabasa/widgets/language_selector.dart';
import 'package:nawabasa/widgets/theme_selector.dart';
import 'package:nawabasa/widgets/chat_interface.dart';

class VoiceTranscriberScreen extends StatefulWidget {
  const VoiceTranscriberScreen({super.key});

  @override
  State<VoiceTranscriberScreen> createState() => _VoiceTranscriberScreenState();
}

class _VoiceTranscriberScreenState extends State<VoiceTranscriberScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    // Initialize speech recognition
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoiceTranscriberProvider>().initializeSpeechRecognition();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Microphone Permission Required'),
        content: const Text(
          'This app needs microphone access to transcribe your speech. '
          'Please grant permission in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // In a real app, you would open app settings here
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VoiceTranscriberProvider>(
      builder: (context, provider, child) {

        // Control pulse animation based on listening state
        if (provider.isListening) {
          _pulseController.repeat();
          _fadeController.forward();
        } else {
          _pulseController.stop();
          _fadeController.reverse();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Nawabasa',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            actions: [
              // Dark mode toggle
              IconButton(
                onPressed: provider.toggleDarkMode,
                icon: Icon(
                  provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                tooltip: provider.isDarkMode ? 'Light Mode' : 'Dark Mode',
              ),
              
              const SizedBox(width: 4),
              
              // Clickable language display
              GestureDetector(
                onTap: () {
                  // Toggle between languages
                  final newLanguage = provider.selectedLanguage == 'en-US' ? 'si_LK' : 'en_US';
                  provider.changeLanguage(newLanguage);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: provider.themeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: provider.themeColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.language,
                        size: 16,
                        color: provider.themeColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        provider.selectedLanguage == 'en-US' ? 'En' : 'Sin',
                        style: TextStyle(
                          fontSize: 12,
                          color: provider.themeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              ThemeSelector(
                currentColor: provider.themeColor,
                availableColors: provider.themeColors,
                onColorChanged: provider.changeThemeColor,
              ),
              
              // Menu button with clear/copy options
              if (provider.messages.isNotEmpty)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'clear':
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Clear Messages'),
                            content: const Text('Are you sure you want to clear all messages?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  provider.clearMessages();
                                },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        );
                        break;
                      case 'copy':
                        final allText = provider.messages
                            .where((msg) => msg.isFromUser)
                            .map((msg) => msg.content)
                            .join('\n\n');
                        
                        Clipboard.setData(ClipboardData(text: allText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('User messages copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'copy',
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 20),
                          SizedBox(width: 12),
                          Text('Copy All'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'clear',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 20),
                          SizedBox(width: 12),
                          Text('Clear'),
                        ],
                      ),
                    ),
                  ],
                ),
              
              const SizedBox(width: 16),
            ],
          ),
          body: Column(
            children: [
              
              // Main chat interface
              Expanded(
                child: ChatInterface(
                  messages: provider.messages,
                  currentMessage: provider.currentMessage,
                  isListening: provider.isListening,
                  themeColor: provider.themeColor,
                  onMicTap: () async {
                    if (!provider.hasPermission) {
                      _showPermissionDialog();
                      return;
                    }
                    await provider.toggleListening();
                  },
                  onStopListening: () async {
                    await provider.stopListening();
                  },
                  onSendMessage: (text) {
                    provider.addMessage(text);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}