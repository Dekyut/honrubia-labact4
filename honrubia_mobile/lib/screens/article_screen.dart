import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/article_model.dart';
import '../widgets/custom_text.dart';
import '../widgets/add_article_dialog.dart';
import '../services/article_service.dart';
import 'articledetail_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  List<Article> _allArticles = [
    Article(
      aid: "1",
      name: "John Doe",
      title: "Flutter Basics",
      content: ["Learn the fundamentals of Flutter development.", "Understanding widgets and layouts."],
      isActive: true,
    ),
    Article(
      aid: "2",
      name: "Jane Smith",
      title: "State Management",
      content: ["Understanding Provider, Riverpod, and Bloc.", "Best practices for state management."],
      isActive: true,
    ),
    Article(
      aid: "3",
      name: "Mike Johnson",
      title: "Dart Tips",
      content: ["Best practices for cleaner Dart code.", "Advanced Dart features."],
      isActive: true,
    ),
  ];

  String _searchQuery = "";
  List<Article> _filteredArticles = [];
  late Future<void> _loadFuture;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _filteredArticles = _allArticles;
    _loadFuture = _loadArticles();
  }

  Future<void> _loadArticles() async {
    try {
      final articleService = ArticleService();
      final List<dynamic> articlesData = await articleService.getAllArticle();
      
      setState(() {
        _allArticles = articlesData.map((data) => Article.fromJson(data)).toList();
        _filteredArticles = _allArticles;
      });
    } catch (e) {
      debugPrint('Error loading articles: $e');
      // Keep the existing mock data if API fails
    }
  }

  void _openAddArticleDialog() {
    showAddArticleDialog(
      context: context,
      onArticleAdded: _refreshArticles,
    );
  }

  Future<void> _refreshArticles() async {
    setState(() => _isRefreshing = true);
    await _loadArticles();
    setState(() => _isRefreshing = false);
  }

  void filterArticles() {
    setState(() {
      _filteredArticles = _allArticles.where((article) {
        final query = _searchQuery.toLowerCase();
        return article.title.toLowerCase().contains(query) ||
            article.content.any((content) => content.toLowerCase().contains(query));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isRefreshing ? null : _openAddArticleDialog,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: _isRefreshing 
          ? SizedBox(
              width: 20.w,
              height: 20.h,
              child: const CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.add, size: 24),
        label: Text(
          _isRefreshing ? 'Refreshing...' : 'Add Article',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshArticles,
        color: Colors.green,
        backgroundColor: Colors.white,
        strokeWidth: 2.5,
        child: SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            // Search text field must be here
            Padding(
              padding: EdgeInsets.all(16.w),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                  filterArticles();
                },
                decoration: InputDecoration(
                  hintText: "Search articles...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),

            SizedBox(height: 10.h),

            FutureBuilder<void>(
              future: _loadFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                                          child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CustomText(
                            text: 'No equipment article to display...',
                          ),
                        ),
                      ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Animated loading container
                        TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 1500),
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: 0.8 + (0.2 * value),
                              child: Opacity(
                                opacity: value,
                                child: Container(
                                  padding: EdgeInsets.all(24.w),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.green.withOpacity(0.1),
                                        Colors.green.withOpacity(0.05),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(20.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Pulsing loading indicator
                                      TweenAnimationBuilder<double>(
                                        duration: const Duration(milliseconds: 1000),
                                        tween: Tween(begin: 0.5, end: 1.0),
                                        builder: (context, pulseValue, child) {
                                          return Transform.scale(
                                            scale: pulseValue,
                                            child: Container(
                                              width: 50.w,
                                              height: 50.h,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.green.withOpacity(0.2),
                                              ),
                                              child: Center(
                                                child: SizedBox(
                                                  width: 30.w,
                                                  height: 30.h,
                                                  child: const CircularProgressIndicator(
                                                    strokeWidth: 3,
                                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'Loading Articles...',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.green[700],
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Fetching your latest articles',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.grey[600],
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      // Animated dots
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: List.generate(3, (index) {
                                          return TweenAnimationBuilder<double>(
                                            duration: Duration(milliseconds: 600 + (index * 200)),
                                            tween: Tween(begin: 0.0, end: 1.0),
                                            builder: (context, dotValue, child) {
                                              return Container(
                                                margin: EdgeInsets.symmetric(horizontal: 2.w),
                                                width: 6.w,
                                                height: 6.h,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.green.withOpacity(0.3 + (0.7 * dotValue)),
                                                ),
                                              );
                                            },
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }

                if (_filteredArticles.isEmpty) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: CustomText(
                          text: 'No equipment article to display...',
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  shrinkWrap: true,
                  itemCount: _filteredArticles.length,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final article = _filteredArticles[index];
                    final preview = article.content.isNotEmpty
                        ? article.content.first
                        : null;

                    return Card(
                      elevation: 1.2,
                      child: InkWell(
                        onTap: () {
                          debugPrint('Tapped index $index: ${article.aid}');
                          // Navigation to DetailScreen must be here
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ArticleDetailScreen(article: article),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(15),
                            vertical: ScreenUtil().setHeight(15),
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            text: article.title.isEmpty
                                                ? 'Untitled'
                                                : article.title,
                                            fontSize: 24.sp,
                                            fontWeight: FontWeight.bold,
                                            maxLines: 2,
                                          ),
                                        ),
                                        statusChip(article.isActive),
                                      ],
                                    ),
                                    SizedBox(height: 4.h),
                                    CustomText(
                                      text: article.name,
                                      fontSize: 13.sp,
                                    ),
                                    if (preview != null) ...[
                                      SizedBox(height: 6.h),
                                      CustomText(
                                        text: preview,
                                        fontSize: 12.sp,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
        ),
      ),
    );
  }

  // Add to the article_screen.dart
  Widget statusChip(bool active) {
    return Chip(
      label: Text(active ? 'Active' : 'Inactive'),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: active ? Colors.green : Colors.grey),
    );
  }


}