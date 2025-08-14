import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/add_edit_note_viewmodel.dart';
import '../data/models/note_model.dart';
import '../widgets/custom_textfield.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';

class AddEditNoteView extends StatefulWidget {
  final NoteModel? note;
  const AddEditNoteView({Key? key, this.note}) : super(key: key);

  @override
  State<AddEditNoteView> createState() => _AddEditNoteViewState();
}

class _AddEditNoteViewState extends State<AddEditNoteView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<AddEditNoteViewModel>(context, listen: false);
      if (widget.note != null) {
        vm.loadNote(widget.note!);
      } else {
        vm.clearControllers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? AppStrings.addNote : AppStrings.editNote),
        actions: [
          Consumer<AddEditNoteViewModel>(
            builder: (context, vm, child) {
              return vm.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton(
                      onPressed: () => _saveNote(vm),
                      child: Text(
                        widget.note == null ? AppStrings.save : AppStrings.update,
                        style: const TextStyle(color: AppColors.onPrimary),
                      ),
                    );
            },
          ),
        ],
      ),
      body: Consumer<AddEditNoteViewModel>(
        builder: (context, vm, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Field
                CustomTextField(
                  label: AppStrings.title,
                  hint: "Enter note title",
                  controller: vm.titleController,
                  onChanged: vm.setTitle,
                  prefixIcon: const Icon(Icons.title, color: AppColors.primary),
                  validator: (value) => vm.titleError,
                ),
                if (vm.titleError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 16),
                    child: Text(
                      vm.titleError!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                
                const SizedBox(height: 24),
                
                // Description Field
                CustomTextField(
                  label: AppStrings.description,
                  hint: "Enter note description",
                  controller: vm.descController,
                  onChanged: vm.setDescription,
                  maxLines: 8,
                  prefixIcon: const Icon(Icons.description, color: AppColors.primary),
                  validator: (value) => vm.descriptionError,
                ),
                if (vm.descriptionError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 16),
                    child: Text(
                      vm.descriptionError!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                
                const SizedBox(height: 32),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: vm.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton.icon(
                          onPressed: () => _saveNote(vm),
                          icon: Icon(
                            widget.note == null ? Icons.save : Icons.update,
                          ),
                          label: Text(
                            widget.note == null ? AppStrings.save : AppStrings.update,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                ),
                
                const SizedBox(height: 16),
                
                // Tips Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tips',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Keep your title concise and descriptive\n• Add detailed descriptions to make your notes more useful\n• You can edit or delete notes later from the dashboard',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveNote(AddEditNoteViewModel vm) async {
    bool success = await vm.saveNote(note: widget.note);
    
    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.note == null 
                ? AppStrings.noteSaved 
                : AppStrings.noteUpdated,
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save note. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
