// File: lib/data/firebase_database_helper.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseDatabaseHelper {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // MARK: - Phương thức liên quan đến Danh mục (Categories)

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final querySnapshot = await _firestore.collection('categories').get();
      return querySnapshot.docs.map((doc) {
        final categoryData = doc.data();
        categoryData['id'] = doc.id;
        return categoryData;
      }).toList();
    } catch (e) {
      print('Lỗi khi lấy danh mục: $e');
      return [];
    }
  }

  Future<void> insertCategory(Map<String, dynamic> categoryData) async {
    await _firestore.collection('categories').add(categoryData);
  }

  Future<void> updateCategory(String categoryId, Map<String, dynamic> categoryData) async {
    await _firestore.collection('categories').doc(categoryId).update(categoryData);
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestore.collection('categories').doc(categoryId).delete();
  }

  // MARK: - Phương thức liên quan đến Phim (Movies)

  Future<List<Map<String, dynamic>>> getMovies() async {
    try {
      final querySnapshot = await _firestore.collection('movies').get();
      return querySnapshot.docs.map((doc) {
        final movieData = doc.data();
        movieData['id'] = doc.id;
        return movieData;
      }).toList();
    } catch (e) {
      print('Lỗi khi lấy phim: $e');
      return [];
    }
  }

  Future<void> insertMovie(Map<String, dynamic> movieData) async {
    try {
      await _firestore.collection('movies').add(movieData);
      print('Thêm phim thành công!');
    } catch (e) {
      print('Lỗi khi thêm phim: $e');
      rethrow;
    }
  }

  Future<void> updateMovie(String movieId, Map<String, dynamic> movieData) async {
    try {
      await _firestore.collection('movies').doc(movieId).update(movieData);
      print('Cập nhật phim thành công!');
    } catch (e) {
      print('Lỗi khi cập nhật phim: $e');
      rethrow;
    }
  }

  Future<void> deleteMovie(String movieId) async {
    try {
      await _firestore.collection('movies').doc(movieId).delete();
      print('Xóa phim thành công!');
    } catch (e) {
      print('Lỗi khi xóa phim: $e');
      rethrow;
    }
  }

  // MARK: - Phương thức liên quan đến Tài khoản (Accounts)

  /// Lấy danh sách tất cả các tài khoản
  Future<List<Map<String, dynamic>>> getAccounts() async {
    try {
      final querySnapshot = await _firestore.collection('accounts').get();
      return querySnapshot.docs.map((doc) {
        final accountData = doc.data();
        accountData['id'] = doc.id;
        return accountData;
      }).toList();
    } catch (e) {
      print('Lỗi khi lấy danh sách tài khoản: $e');
      return [];
    }
  }

  /// Thêm một tài khoản mới
  Future<void> insertAccount(Map<String, dynamic> accountData) async {
    try {
      await _firestore.collection('accounts').add(accountData);
      print('Thêm tài khoản thành công!');
    } catch (e) {
      print('Lỗi khi thêm tài khoản: $e');
      rethrow;
    }
  }

  /// Cập nhật thông tin một tài khoản
  Future<void> updateAccount(String accountId, Map<String, dynamic> accountData) async {
    try {
      await _firestore.collection('accounts').doc(accountId).update(accountData);
      print('Cập nhật tài khoản thành công!');
    } catch (e) {
      print('Lỗi khi cập nhật tài khoản: $e');
      rethrow;
    }
  }

  /// Xóa một tài khoản theo ID
  Future<void> deleteAccount(String accountId) async {
    try {
      await _firestore.collection('accounts').doc(accountId).delete();
      print('Xóa tài khoản thành công!');
    } catch (e) {
      print('Lỗi khi xóa tài khoản: $e');
      rethrow;
    }
  }
  
  /// Xóa tất cả các tài khoản có role cụ thể
  Future<void> deleteAccountsByRole(String role) async {
    try {
      final querySnapshot = await _firestore.collection('accounts').where('role', isEqualTo: role).get();
      for (final doc in querySnapshot.docs) {
        await doc.reference.delete();
      }
      print('Xóa các tài khoản có role "$role" thành công!');
    } catch (e) {
      print('Lỗi khi xóa các tài khoản theo role: $e');
      rethrow;
    }
  }
}