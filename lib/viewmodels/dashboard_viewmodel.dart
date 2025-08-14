import 'package:flutter/material.dart';
import '../data/models/note_model.dart';
import '../data/local/hive_service.dart';
import '../core/constants/app_strings.dart';

class DashboardViewModel extends ChangeNotifier {
  List<NoteModel> notes = [];
  List<NoteModel> filteredNotes = [];
  String searchQuery = "";
  bool isLoading = false;

  DashboardViewModel() {
    fetchNotes();
  }

  void fetchNotes() {
    isLoading = true;
    notifyListeners();
    
    try {
      notes = HiveService.getNotesBox().values.toList();
      // Sort notes by date (newest first)
      notes.sort((a, b) => b.date.compareTo(a.date));
      filteredNotes = notes;
    } catch (e) {
      // Handle error
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void searchNotes(String query) {
    searchQuery = query;
    if (query.isEmpty) {
      filteredNotes = notes;
    } else {
      filteredNotes = notes
          .where((note) => note.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<void> deleteNote(NoteModel note) async {
    try {
      await note.delete();
      fetchNotes();
    } catch (e) {
      // Handle error
    }
  }

  String getFormattedDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final noteDate = DateTime(date.year, date.month, date.day);

    if (noteDate == today) {
      return AppStrings.today;
    } else if (noteDate == yesterday) {
      return AppStrings.yesterday;
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  void refreshNotes() {
    fetchNotes();
  }
}
