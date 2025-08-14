import 'package:flutter/material.dart';
import '../data/models/note_model.dart';
import '../data/local/hive_service.dart';
import '../core/constants/app_strings.dart';

class AddEditNoteViewModel extends ChangeNotifier {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  bool isLoading = false;
  String? titleError;
  String? descriptionError;

  void setTitle(String value) {
    titleController.text = value;
    titleError = null;
    notifyListeners();
  }

  void setDescription(String value) {
    descController.text = value;
    descriptionError = null;
    notifyListeners();
  }

  bool validateInputs() {
    bool isValid = true;
    
    if (titleController.text.trim().isEmpty) {
      titleError = AppStrings.titleRequired;
      isValid = false;
    } else {
      titleError = null;
    }

    if (descController.text.trim().isEmpty) {
      descriptionError = AppStrings.descriptionRequired;
      isValid = false;
    } else {
      descriptionError = null;
    }

    notifyListeners();
    return isValid;
  }

  Future<bool> saveNote({NoteModel? note}) async {
    if (!validateInputs()) {
      return false;
    }

    isLoading = true;
    notifyListeners();

    try {
      final box = HiveService.getNotesBox();
      if (note == null) {
        // Creating new note
        await box.add(NoteModel(
          title: titleController.text.trim(),
          description: descController.text.trim(),
          date: DateTime.now(),
        ));
      } else {
        // Updating existing note
        note.title = titleController.text.trim();
        note.description = descController.text.trim();
        await note.save();
      }
      
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void loadNote(NoteModel note) {
    titleController.text = note.title;
    descController.text = note.description;
    titleError = null;
    descriptionError = null;
    notifyListeners();
  }

  void clearControllers() {
    titleController.clear();
    descController.clear();
    titleError = null;
    descriptionError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }
}
