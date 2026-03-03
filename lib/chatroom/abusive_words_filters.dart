// File: lib/chatroom/abusive_words_filters.dart

class AbusiveWordsFilter {
  static final List<String> _abusiveWords = [
    'badword1',
    'badword2',
    'abuse1',
    'abuse2',
    // Add more words as needed
  ];

  /// Checks if a message contains any abusive words.
  static bool containsAbusiveWords(String message) {
    final lowerMessage = message.toLowerCase();
    return _abusiveWords.any((word) => lowerMessage.contains(word));
  }

  /// Replaces abusive words with asterisks for display purposes.
  static String censorAbusiveWords(String message) {
    String filteredMessage = message;
    for (final word in _abusiveWords) {
      final pattern = RegExp(word, caseSensitive: false);
      filteredMessage = filteredMessage.replaceAll(pattern, '*' * word.length);
    }
    return filteredMessage;
  }
}
