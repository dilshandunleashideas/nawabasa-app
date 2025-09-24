import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/chat_message.dart';

class VoiceTranscriberProvider with ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  
  // State variables
  List<ChatMessage> _messages = [];
  String _currentMessage = '';
  bool _isListening = false;
  bool _isInitialized = false;
  bool _hasPermission = false;
  String _selectedLanguage = 'en_US';
  double _confidence = 0.0;
  Color _themeColor = const Color(0xFF684F8E);
  bool _isDarkMode = false;
  bool _isSpeaking = false;
  bool _isGeneratingResponse = false;
  
  // Language options
  final Map<String, String> _languages = {
    'en_US': 'English',
    'si_LK': 'Sinhala',
  };
  
  
  // Available theme colors
  final List<Color> _themeColors = [
    const Color(0xFF684F8E), // Purple (default)
    const Color(0xFF2196F3), // Blue
    const Color(0xFF4CAF50), // Green
    const Color(0xFFFF9800), // Orange
    const Color(0xFFE91E63), // Pink
    const Color(0xFF9C27B0), // Deep Purple
    const Color(0xFF00BCD4), // Cyan
    const Color(0xFFFF5722), // Deep Orange
  ];
  
  // Getters
  List<ChatMessage> get messages => _messages;
  String get currentMessage => _currentMessage;
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;
  bool get hasPermission => _hasPermission;
  String get selectedLanguage => _selectedLanguage.replaceAll('_', '-');
  String get selectedLanguageName => _languages[_selectedLanguage] ?? 'Unknown';
  double get confidence => _confidence;
  Color get themeColor => _themeColor;
  bool get isDarkMode => _isDarkMode;
  bool get isSpeaking => _isSpeaking;
  bool get isGeneratingResponse => _isGeneratingResponse;
  Map<String, String> get languages => _languages;
  List<Color> get themeColors => _themeColors;
  
  // Initialize speech recognition and TTS
  Future<void> initializeSpeechRecognition() async {
    try {
      // Request microphone permission
      final permissionStatus = await Permission.microphone.request();
      _hasPermission = permissionStatus == PermissionStatus.granted;
      
      if (_hasPermission) {
        _isInitialized = await _speechToText.initialize(
          onError: _onSpeechError,
          onStatus: _onSpeechStatus,
        );
      }
      
      // Initialize TTS
      await _initializeTTS();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing speech recognition: $e');
      _isInitialized = false;
      notifyListeners();
    }
  }
  
  // Initialize Text-to-Speech
  Future<void> _initializeTTS() async {
    try {
      _flutterTts.setStartHandler(() {
        _onTTSStart();
      });
      
      _flutterTts.setCompletionHandler(() {
        _onTTSComplete();
      });
      
      _flutterTts.setErrorHandler((msg) {
        _onTTSError(msg);
      });
      
      // Set default TTS settings
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      
      // Set language based on current selection
      await _setTTSLanguage();
      
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
    }
  }
  
  // Set TTS language
  Future<void> _setTTSLanguage() async {
    try {
      String ttsLanguage;
      switch (_selectedLanguage) {
        case 'si_LK':
          ttsLanguage = 'si-LK'; // Sinhala
          break;
        case 'en_US':
        default:
          ttsLanguage = 'en-US'; // English
          break;
      }
      await _flutterTts.setLanguage(ttsLanguage);
    } catch (e) {
      debugPrint('Error setting TTS language: $e');
      // Fallback to English if language not supported
      await _flutterTts.setLanguage('en-US');
    }
  }
  
  // TTS event handlers
  void _onTTSStart() {
    _isSpeaking = true;
    notifyListeners();
  }
  
  void _onTTSComplete() {
    _isSpeaking = false;
    notifyListeners();
  }
  
  void _onTTSError(String message) {
    debugPrint('TTS Error: $message');
    _isSpeaking = false;
    notifyListeners();
  }
  
  // Start listening
  Future<void> startListening() async {
    if (!_isInitialized || !_hasPermission) {
      await initializeSpeechRecognition();
    }
    
    if (_isInitialized && _hasPermission && !_isListening) {
      await _speechToText.listen(
        onResult: _onSpeechResult,
        localeId: _selectedLanguage,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        onSoundLevelChange: null,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
      _isListening = true;
      notifyListeners();
    }
  }
  
  // Stop listening
  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      notifyListeners();
    }
  }
  
  // Toggle listening state
  Future<void> toggleListening() async {
    if (_isListening) {
      await stopListening();
    } else {
      await startListening();
    }
  }
  
  // Handle speech recognition results
  void _onSpeechResult(result) {
    final newText = result.recognizedWords;
    _confidence = result.confidence;
    
    if (result.finalResult) {
      // Keep the final result as current message for user to send manually
      if (newText.isNotEmpty) {
        _currentMessage = newText;
        // Stop listening when we have a final result
        _isListening = false;
      }
    } else {
      // Handle partial results by showing them as current message
      _currentMessage = newText;
    }
    
    notifyListeners();
  }
  
  // Handle speech recognition errors
  void _onSpeechError(error) {
    debugPrint('Speech recognition error: $error');
    _isListening = false;
    
    // Attempt to restart listening if there was a timeout or temporary error
    if (error.errorMsg == 'error_speech_timeout' || 
        error.errorMsg == 'error_no_match') {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!_isListening) {
          startListening();
        }
      });
    }
    
    notifyListeners();
  }
  
  // Handle speech recognition status changes
  void _onSpeechStatus(status) {
    debugPrint('Speech status: $status');
    
    if (status == 'notListening' || status == 'done') {
      _isListening = false;
      notifyListeners();
    }
  }
  
  // Change selected language
  void changeLanguage(String languageCode) {
    if (_languages.containsKey(languageCode)) {
      _selectedLanguage = languageCode;
      
      // Update TTS language
      _setTTSLanguage();
      
      // Stop current listening session and restart with new language
      if (_isListening) {
        stopListening().then((_) {
          startListening();
        });
      }
      
      notifyListeners();
    }
  }
  
  // Speak text using TTS
  Future<void> speakText(String text) async {
    try {
      if (_isSpeaking) {
        await _flutterTts.stop();
      }
      
      // Ensure TTS language is set correctly
      await _setTTSLanguage();
      
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint('Error speaking text: $e');
    }
  }
  
  // Stop speaking
  Future<void> stopSpeaking() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error stopping speech: $e');
    }
  }
  
  // Change theme color
  void changeThemeColor(Color color) {
    _themeColor = color;
    notifyListeners();
  }
  
  // Toggle dark mode
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
  
  // Clear all messages
  void clearMessages() {
    _messages.clear();
    _currentMessage = '';
    _confidence = 0.0;
    notifyListeners();
  }
  
  // Add a message manually
  void addMessage(String content) {
    if (content.trim().isNotEmpty) {
      final userMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: content.trim(),
        timestamp: DateTime.now(),
        confidence: _confidence > 0 ? _confidence : 1.0, // Use speech confidence if available
        isFromUser: true,
      );
      
      _messages.add(userMessage);
      _currentMessage = ''; // Clear current message after sending
      _confidence = 0.0; // Reset confidence
      
      // Add "Thinking..." placeholder message while waiting for API response
      final thinkingMessage = ChatMessage(
        id: 'thinking_${DateTime.now().millisecondsSinceEpoch}',
        content: 'Thinking...',
        timestamp: DateTime.now(),
        confidence: 1.0,
        isFromUser: false,
      );
      _messages.add(thinkingMessage);
      _isGeneratingResponse = true;
      notifyListeners();
      
      // Call API for real response
      _getAIResponseFromAPI(content.trim());
      
      notifyListeners();
    }
  }
  
  // Get AI response from backend API
  Future<void> _getAIResponseFromAPI(String userInput) async {
    try {
      const String apiUrl = 'https://chcrewaicon.victoriousbush-f0f56a61.northcentralus.azurecontainerapps.io/api/nawabasa/common/chat';
      
      debugPrint('Making API call to: $apiUrl');
      debugPrint('User input: $userInput');
      
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'accept': 'application/json',
          'Access-Control-Allow-Origin': '*',
        },
        body: jsonEncode({
          'question': userInput,
        }),
      ).timeout(const Duration(seconds: 60));
      
      debugPrint('API Response Status: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final String aiResponse = responseData['result']['raw'] ?? 'Sorry, I could not generate a response.';
        
        debugPrint('AI Response: $aiResponse');
        
        // Remove the "Thinking..." message and add the actual response
        _messages.removeWhere((message) => message.id.startsWith('thinking_'));
        
        final aiMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          content: aiResponse,
          timestamp: DateTime.now(),
          confidence: 0.95, // AI responses have high confidence
          isFromUser: false,
        );
        
        _messages.add(aiMessage);
        _isGeneratingResponse = false;
        notifyListeners();
      } else {
        // Handle API error - fallback to local response
        _handleAPIError('API Error: ${response.statusCode} - ${response.body}', userInput);
      }
    } catch (e) {
      // Handle network or other errors - fallback to local response
      _handleAPIError('Network Error: $e', userInput);
    }
  }
  
  // Handle API errors with fallback responses
  void _handleAPIError(String error, String userInput) {
    debugPrint('API Error: $error');
    
    // Remove the "Thinking..." message
    _messages.removeWhere((message) => message.id.startsWith('thinking_'));
    
    // Provide a fallback response based on the selected language
    String fallbackResponse;
    if (_selectedLanguage == 'si_LK') {
      fallbackResponse = 'සමාවන්න, දැනට සේවාදායකයට සම්බන්ධ වීමට නොහැක. කරුණාකර පසුව නැවත උත්සාහ කරන්න.';
    } else {
      fallbackResponse = 'Sorry, I\'m having trouble connecting to the server right now. Please try again later.';
    }
    
    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: fallbackResponse,
      timestamp: DateTime.now(),
      confidence: 0.8,
      isFromUser: false,
    );
    
    _messages.add(aiMessage);
    _isGeneratingResponse = false;
    notifyListeners();
  }
  
  // Check if speech recognition is available
  Future<bool> checkAvailability() async {
    return await _speechToText.hasPermission;
  }
  
  @override
  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
    super.dispose();
  }
}