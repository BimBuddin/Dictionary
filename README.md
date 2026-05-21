# 📘 Dictionary App (Flutter)

A simple, clean dictionary application built with **Flutter** using the free [Dictionary API](https://dictionaryapi.dev/). The app allows users to search for word definitions, view examples, and maintain a local search history.

---

## ✨ Features

- **Word Search**: Search for any word to get its definition, pronunciation, and examples.
- **Multiple Meanings**: View all parts of speech and definitions for each word.
- **Synonyms & Antonyms**: Explore related words with clickable search.
- **Audio Pronunciation**: Play word pronunciation (when available).
- **Search History**: Automatically tracks all previous searches.
- **History Management**: Remove individual searches or clear entire history.
- **Minimal UI**: Clean, distraction‑free interface using Flutter’s Material widgets.

---

## 📂 Project Structure

All source code is organized in the `lib/` folder:

lib/
├── models/
│    └── word_definition.dart      # Data models (Word, Meaning, Definition, Phonetic)
├── services/
│    ├── dictionary_api_service.dart  # Handles API calls to dictionaryapi.dev
│    └── storage_service.dart         # Local storage using shared_preferences
├── screens/
│    └── dictionary_screen.dart       # Main UI screen with search + history
└── main.dart                         # App entry point


---

## 🛠 Dependencies

Defined in `pubspec.yaml`:

- `http` → API requests  
- `shared_preferences` → local search history  
- `json_annotation` → model annotations  
- `json_serializable` + `build_runner` → code generation for JSON parsing  

---

## 🚀 Getting Started

1. Install dependencies:
   ```bash
   flutter pub get

Generate JSON serialization code:
   ```bash
   flutter pub run build_runner build

Run the app:
   ```bash
   flutter run

##🔗 API Reference
Endpoint: https://api.dictionaryapi.dev/api/v2/entries/en/{word}

Free to use: No API key required

Response: Includes word, definitions, examples, phonetics, synonyms, antonyms

## Future Enhancements
Offline mode with cached definitions

Export/import search history

Flashcard system for vocabulary learning

Word categories and lists