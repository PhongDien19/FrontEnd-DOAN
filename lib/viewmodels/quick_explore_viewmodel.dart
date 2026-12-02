import 'package:flutter/material.dart';
import '../services/api_service.dart';

class QuickExploreViewModel extends ChangeNotifier {
  JsonList _careers = [];
  JsonList get careers => _careers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> searchCareer([String keyword = '']) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.searchCareer({'keyword': keyword});
      if (res['success'] == true) {
        final rawList = res['careers'] as List? ?? [];
        _careers = rawList.map((e) => JsonMap.from(e as Map)).toList();
      } else {
        _errorMessage =
            res['errorMessage'] ??
            res['message'] ??
            'Không thể tải dữ liệu nghề nghiệp.';
      }
    } catch (e) {
      _errorMessage = 'Lỗi kết nối máy chủ: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
