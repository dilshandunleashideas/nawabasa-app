import 'package:flutter/material.dart';

class LanguageSelector extends StatelessWidget {
  final String selectedLanguage;
  final Map<String, String> languages;
  final Function(String) onLanguageChanged;

  const LanguageSelector({
    super.key,
    required this.selectedLanguage,
    required this.languages,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: 'Select Language',
      onSelected: onLanguageChanged,
      itemBuilder: (context) => languages.entries
          .map(
            (entry) => PopupMenuItem<String>(
              value: entry.key,
              child: Row(
                children: [
                  Icon(
                    selectedLanguage == entry.key
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selectedLanguage == entry.key
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    entry.value,
                    style: TextStyle(
                      fontWeight: selectedLanguage == entry.key
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: selectedLanguage == entry.key
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}