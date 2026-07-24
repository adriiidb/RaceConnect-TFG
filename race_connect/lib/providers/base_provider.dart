import 'package:flutter/material.dart';

class BaseProvider<T> extends ChangeNotifier {
  List<T> items = [];
  bool loading = false;
  String? error;

  Future<void> load(Future<List<T>> Function() fetcher) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      items = await fetcher();
    } catch (e) {
      error = e.toString();
      items = [];
    }

    loading = false;
    notifyListeners();
  }

  void setItems(List<T> newItems) {
    items = newItems;
    notifyListeners();
  }

  
  void addItem(T item) {
    items = [item, ...items];
    notifyListeners();
  }

  
  void removeItem(bool Function(T) condition) {
    items.removeWhere(condition);
    notifyListeners();
  }

  
  void updateItem(bool Function(T) condition, T newItem) {
    final index = items.indexWhere(condition);
    if (index != -1) {
      final newList = [...items];
      newList[index] = newItem;
      items = newList;
      notifyListeners();
    }
  }

  
  T? findOne(bool Function(T) condition) {
    try {
      return items.firstWhere(condition);
    } catch (_) {
      return null;
    }
  }
}