import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import '../../data/models/note_model.dart';

class HiveService {
  static const String notesBox = "notes";

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteModelAdapter());
    await Hive.openBox<NoteModel>(notesBox);
  }

  static Box<NoteModel> getNotesBox() => Hive.box<NoteModel>(notesBox);
}
