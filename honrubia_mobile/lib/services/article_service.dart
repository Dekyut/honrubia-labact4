import '../constants.dart';
import 'dart:convert';
import 'package:http/http.dart';

class ArticleService {
  List listData = [];
  
  Future<List> getAllArticle() async {
    Response response = await get(Uri.parse('$host/api/articles'));
    print('API Response Status: ${response.statusCode}');
    print('API Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      print('Parsed Response Data Type: ${responseData.runtimeType}');
      print('Parsed Response Data: $responseData');
      
      // Handle different response formats
      if (responseData is List) {
        listData = responseData;
        print('Returning List with ${listData.length} items');
        return listData;
      } else if (responseData is Map) {
        // If response is a Map, check for common keys that might contain the articles list
        if (responseData.containsKey('data')) {
          listData = responseData['data'] is List ? responseData['data'] : [];
        } else if (responseData.containsKey('articles')) {
          listData = responseData['articles'] is List ? responseData['articles'] : [];
        } else if (responseData.containsKey('results')) {
          listData = responseData['results'] is List ? responseData['results'] : [];
        } else {
          // If it's a single article object, wrap it in a list
          listData = [responseData];
        }
        print('Returning Map-derived List with ${listData.length} items');
        return listData;
      } else {
        listData = [];
        print('Returning empty list - unexpected data type');
        return listData;
      }
    } else {
      throw Exception('Failed to load data: ${response.statusCode} ${response.body}');
    }
  }

  // Add to the article_service.dart
Future<Map> createArticle(dynamic article) async {
  print('Creating article with payload: ${jsonEncode(article)}');
  
  final response = await post(
    Uri.parse('$host/api/articles'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    body: jsonEncode(article),
  );
  
  print('Create Article Response Status: ${response.statusCode}');
  print('Create Article Response Body: ${response.body}');
  
  if (response.statusCode == 200 || response.statusCode == 201) {
    Map mapData = jsonDecode(response.body);
    print('Created article successfully: $mapData');
    return mapData;
  } else {
    throw Exception(
      'Failed to create article: ${response.statusCode} ${response.body}',
    );
  }
}

Future<Map> updateArticle(String id, dynamic article) async {
  final response = await put(
    Uri.parse('$host/api/articles/$id'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    body: jsonEncode(article),
  );
  if (response.statusCode == 200 || response.statusCode == 201) {
    Map mapData = jsonDecode(response.body);
    return mapData;
  } else {
    throw Exception(
      'Failed to update article: ${response.statusCode} ${response.body}',
    );
  }
}
}