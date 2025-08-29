// File: lib/data/firebase_helper.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseHelper {
  static final FirebaseHelper _instance = FirebaseHelper._internal();
  factory FirebaseHelper() => _instance;
  FirebaseHelper._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get categoriesCollection => _firestore.collection('categories');
  CollectionReference get moviesCollection => _firestore.collection('movies');

  // MARK: - Category operations

  Future<String> insertCategory(Map<String, dynamic> data) async {
    try {
      DocumentReference doc = await categoriesCollection.add(data);
      return doc.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm danh mục: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      QuerySnapshot snapshot = await categoriesCollection.get();
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách danh mục: $e');
    }
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    try {
      await categoriesCollection.doc(id).update(data);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật danh mục: $e');
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      QuerySnapshot movies = await moviesCollection.where('categoryId', isEqualTo: id).get();

      for (QueryDocumentSnapshot movie in movies.docs) {
        await movie.reference.delete();
      }

      await categoriesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa danh mục: $e');
    }
  }

  // MARK: - Movie operations

  Future<String> insertMovie(Map<String, dynamic> data) async {
    try {
      DocumentReference doc = await moviesCollection.add(data);
      return doc.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm phim: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMovies() async {
    try {
      QuerySnapshot snapshot = await moviesCollection.get();
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách phim: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMoviesByCategory(String categoryId) async {
    try {
      QuerySnapshot snapshot = await moviesCollection
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy phim theo danh mục: $e');
    }
  }

  Future<void> updateMovie(String id, Map<String, dynamic> data) async {
    try {
      await moviesCollection.doc(id).update(data);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật phim: $e');
    }
  }

  Future<void> deleteMovie(String id) async {
    try {
      await moviesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa phim: $e');
    }
  }

  // MARK: - Stream operations for real-time updates

  Stream<List<Map<String, dynamic>>> getCategoriesStream() {
    return categoriesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getMoviesStream() {
    return moviesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }
}