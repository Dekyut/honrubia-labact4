import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/article_model.dart';
import '../widgets/custom_text.dart';
import '../services/article_service.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;
  final bool isEditMode;

  const ArticleDetailScreen({
    super.key, 
    required this.article,
    this.isEditMode = false,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _isEditMode = false;
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _contentController;
  late bool _isActive;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.isEditMode;
    _titleController = TextEditingController(text: widget.article.title);
    _authorController = TextEditingController(text: widget.article.name);
    _contentController = TextEditingController(text: widget.article.content.join('\n'));
    _isActive = widget.article.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        // Reset to original values when canceling edit
        _titleController.text = widget.article.title;
        _authorController.text = widget.article.name;
        _contentController.text = widget.article.content.join('\n');
        _isActive = widget.article.isActive;
      }
    });
  }



  List<String> _toList(String raw) {
    return raw
        .split(RegExp(r'[\n,]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final payload = {
        'title': _titleController.text.trim(),
        'name': _authorController.text.trim(),
        'content': _toList(_contentController.text),
        'isActive': _isActive,
      };

      await ArticleService().updateArticle(widget.article.aid, payload);

      setState(() {
        _isEditMode = false;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update article: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          text: _isEditMode ? 'Edit Article' : 'Article Detail',
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          if (!_isEditMode) ...[
            IconButton(
              onPressed: _toggleEditMode,
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Article',
            ),
          ] else ...[
            TextButton(
              onPressed: _isSaving ? null : _toggleEditMode,
              child: const Text('Cancel'),
            ),
            SizedBox(width: 8.w),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: 16.w,
                      height: 16.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Save'),
            ),
            SizedBox(width: 8.w),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: _isEditMode ? _buildEditMode() : _buildViewMode(),
      ),
    );
  }

  Widget _buildViewMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Article Image Placeholder
        Center(
          child: Placeholder(
            fallbackHeight: 200.h,
            fallbackWidth: double.infinity,
          ),
        ),
        SizedBox(height: 20.h),
        
        // Article Title
        CustomText(
          text: widget.article.title,
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 16.h),
        
        // Article Content
        if (widget.article.content.isNotEmpty) ...[
          for (int i = 0; i < widget.article.content.length; i++) ...[
            CustomText(
              text: widget.article.content[i],
              fontSize: 16.sp,
              maxLines: null,
            ),
            if (i < widget.article.content.length - 1) SizedBox(height: 12.h),
          ],
        ] else ...[
          CustomText(
            text: 'No content available',
            fontSize: 16.sp,
            maxLines: null,
          ),
        ],
        SizedBox(height: 20.h),
        
        // Article Metadata
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, size: 16.sp, color: Colors.grey),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Author: ${widget.article.name}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(Icons.article, size: 16.sp, color: Colors.grey),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Article ID: ${widget.article.aid}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 12.h),
        
        // Article Status
        Row(
          children: [
            Icon(Icons.info, size: 16.sp, color: Colors.grey),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'Status: ${widget.article.isActive ? "Active" : "Inactive"}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: widget.article.isActive ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEditMode() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Article Image Placeholder
          Center(
            child: Placeholder(
              fallbackHeight: 200.h,
              fallbackWidth: double.infinity,
            ),
          ),
          SizedBox(height: 20.h),
          
          // Title Field
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: "Title",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? "Title is required" : null,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 16.h),
          
          // Author Field
          TextFormField(
            controller: _authorController,
            decoration: const InputDecoration(
              labelText: "Author / Name",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? "Author is required" : null,
          ),
          SizedBox(height: 16.h),
          
          // Content Field
          TextFormField(
            controller: _contentController,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Content (one item per line or comma-separated)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.article),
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
              return items.isEmpty ? 'At least one content item is required' : null;
            },
          ),
          SizedBox(height: 16.h),
          
          // Active Status Switch
          Card(
            child: SwitchListTile(
              title: const Text('Article Status'),
              subtitle: Text(_isActive ? 'Article is active and visible' : 'Article is inactive and hidden'),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
              activeColor: Colors.green,
            ),
          ),
          SizedBox(height: 16.h),
          
          // Article ID (Read-only)
          Card(
            child: ListTile(
              leading: const Icon(Icons.article, color: Colors.grey),
              title: const Text('Article ID'),
              subtitle: Text(widget.article.aid),
              enabled: false,
            ),
          ),
        ],
      ),
    );
  }
}
