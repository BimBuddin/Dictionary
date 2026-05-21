import 'package:flutter/material.dart';
import '../models/word_definition.dart';
import '../services/dictionary_api_service.dart';
import '../services/storage_service.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({Key? key}) : super(key: key);

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DictionaryApiService _apiService = DictionaryApiService();
  final StorageService _storageService = StorageService();

  WordDefinition? _currentDefinition;
  List<String> _searchHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
  }

  Future<void> _loadSearchHistory() async {
    final history = await _storageService.getSearchHistory();
    setState(() {
      _searchHistory = history;
    });
  }

  Future<void> _searchWord(String word) async {
    if (word.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentDefinition = null;
    });

    try {
      final definition = await _apiService.fetchDefinition(word);

      setState(() {
        if (definition != null) {
          _currentDefinition = definition;
          _errorMessage = null;
          _searchController.clear();
        } else {
          _currentDefinition = null;
          _errorMessage = 'Word not found. Try another word.';
        }
      });

      // Add to history only if found
      if (definition != null) {
        await _storageService.addToSearchHistory(word);
        await _loadSearchHistory();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFromHistory(String word) async {
    await _storageService.removeFromSearchHistory(word);
    await _loadSearchHistory();
  }

  Future<void> _clearHistory() async {
    await _storageService.clearSearchHistory();
    await _loadSearchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dictionary'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Row(
        children: [
          // Main content area (left side)
          Expanded(
            flex: 2,
            child: Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search a word...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          suffixIcon: _isLoading
                              ? Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        onSubmitted: _searchWord,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () => _searchWord(_searchController.text),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        child: const Text('Search'),
                      ),
                    ],
                  ),
                ),
                // Results area
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _errorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        )
                      : _currentDefinition != null
                      ? _buildDefinitionView()
                      : const Center(
                          child: Text(
                            'Search for a word to see definitions',
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),
              ],
            ),
          ),
          // Divider
          VerticalDivider(thickness: 1, width: 1),
          // History sidebar (right side)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Search History',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_searchHistory.isNotEmpty)
                        GestureDetector(
                          onTap: _clearHistory,
                          child: const Text(
                            'Clear',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _searchHistory.isEmpty
                      ? const Center(
                          child: Text(
                            'No search history',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          itemCount: _searchHistory.length,
                          itemBuilder: (context, index) {
                            final word = _searchHistory[index];
                            return ListTile(
                              title: Text(word),
                              onTap: () => _searchWord(word),
                              trailing: GestureDetector(
                                onTap: () => _removeFromHistory(word),
                                child: const Icon(Icons.close, size: 16),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefinitionView() {
    final definition = _currentDefinition!;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Word heading
        Text(
          definition.word,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        // Phonetic
        if (definition.phonetic != null)
          Text(
            definition.phonetic!,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        const SizedBox(height: 16),
        // Audio buttons
        if (definition.phonetics != null && definition.phonetics!.isNotEmpty)
          Wrap(
            spacing: 8,
            children: definition.phonetics!
                .where((p) => p.audio != null && p.audio!.isNotEmpty)
                .map(
                  (phonetic) => ElevatedButton.icon(
                    onPressed: () {
                      // Audio playback would go here
                    },
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Play'),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 24),
        // Meanings
        if (definition.meanings != null)
          ...definition.meanings!.map((meaning) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Part of speech
                if (meaning.partOfSpeech != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      children: [
                        Text(
                          meaning.partOfSpeech!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(height: 1, color: Colors.grey[300]),
                        ),
                      ],
                    ),
                  ),
                // Definitions
                if (meaning.definitions != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 0, top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Definitions',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...meaning.definitions!.map((def) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ${def.definition ?? ""}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                if (def.example != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 4,
                                      left: 16,
                                    ),
                                    child: Text(
                                      '"${def.example}"',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                // Synonyms
                if (meaning.synonyms != null && meaning.synonyms!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Synonyms',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: meaning.synonyms!
                              .map(
                                (synonym) => GestureDetector(
                                  onTap: () => _searchWord(synonym),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.blue),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      synonym,
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                // Antonyms
                if (meaning.antonyms != null && meaning.antonyms!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Antonyms',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: meaning.antonyms!
                              .map(
                                (antonym) => GestureDetector(
                                  onTap: () => _searchWord(antonym),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.red),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      antonym,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            );
          }).toList(),
      ],
    );
  }
}
