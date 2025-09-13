import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/article_model.dart';
import '../services/article_service.dart';

class AddArticleDialog extends StatefulWidget {
  final Function()? onArticleAdded;
  final Article? articleToEdit; // For editing existing articles

  const AddArticleDialog({
    super.key,
    this.onArticleAdded,
    this.articleToEdit,
  });

  @override
  State<AddArticleDialog> createState() => _AddArticleDialogState();
}

class _AddArticleDialogState extends State<AddArticleDialog> {
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final contentController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isSaving = false;
  bool isActive = true;

  @override
  void initState() {
    super.initState();
    // If editing an existing article, populate the fields
    if (widget.articleToEdit != null) {
      titleController.text = widget.articleToEdit!.title;
      authorController.text = widget.articleToEdit!.name;
      contentController.text = widget.articleToEdit!.content.join('\n');
      isActive = widget.articleToEdit!.isActive;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    contentController.dispose();
    super.dispose();
  }

  List<String> toList(String raw) {
    // Split by newlines or commas, trim, drop empties
    return raw
        .split(RegExp(r'[\n,]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Future<void> save() async {
    if (isSaving) return;
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    try {
      final payload = {
        'title': titleController.text.trim(),
        'name': authorController.text.trim(),
        'content': toList(contentController.text),
        'isActive': isActive,
      };

      if (widget.articleToEdit != null) {
        // Update existing article
        await ArticleService().updateArticle(widget.articleToEdit!.aid, payload);
      } else {
        // Create new article
        await ArticleService().createArticle(payload);
      }

      if (context.mounted) Navigator.of(context).pop();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.articleToEdit != null 
                ? 'Article updated successfully!' 
                : 'Article added successfully!'
            ),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Call the callback to refresh the parent
      if (widget.onArticleAdded != null) {
        widget.onArticleAdded!();
      }
    } catch (e) {
      setState(() => isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${widget.articleToEdit != null ? 'update' : 'add'} article: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.articleToEdit != null ? "Edit Article" : "Add Article"),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Required" : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: authorController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: "Author / Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Required" : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: contentController,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText:
                      'Content (one item per line or comma-separated)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  final items = v == null
                      ? <String>[]
                      : v
                          .trim()
                          .split(RegExp(r'[\n,]'))
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                  return items.isEmpty
                      ? 'At least one content item'
                      : null;
                },
              ),
              SizedBox(height: 8.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                value: isActive,
                onChanged: (val) => setState(() => isActive = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
                 ElevatedButton(
           onPressed: isSaving ? null : save,
           style: ElevatedButton.styleFrom(
             backgroundColor: Colors.green,
             foregroundColor: Colors.white,
             padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
             shape: RoundedRectangleBorder(
               borderRadius: BorderRadius.circular(8.r),
             ),
           ),
           child: isSaving
               ? Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     SizedBox(
                       width: 16.w,
                       height: 16.h,
                       child: const CircularProgressIndicator(
                         strokeWidth: 2,
                         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                       ),
                     ),
                     SizedBox(width: 8.w),
                     Text(
                       widget.articleToEdit != null ? 'Updating...' : 'Saving...',
                       style: TextStyle(fontSize: 14.sp),
                     ),
                   ],
                 )
               : Text(
                   widget.articleToEdit != null ? 'Update' : 'Save',
                   style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                 ),
         ),
      ],
    );
  }
}

// Helper function to show the dialog
Future<void> showAddArticleDialog({
  required BuildContext context,
  Function()? onArticleAdded,
  Article? articleToEdit,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AddArticleDialog(
      onArticleAdded: onArticleAdded,
      articleToEdit: articleToEdit,
    ),
  );
}
