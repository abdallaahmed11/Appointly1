import 'dart:async';
import 'package:flutter/material.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/services/db_service.dart';

class SearchViewModel extends ChangeNotifier {
  final DbService _dbService;
  // ---  (State) ---
  bool _isLoading = false;
  List<ServiceProvider> _results = [];
  String _query = "";
  Timer? _debounce;
  // --- Getters ---
  bool get isLoading => _isLoading;
  List<ServiceProvider> get results => _results;
  String get query => _query;
  // --- Constructor ---
  SearchViewModel(this._dbService);
  // ---  (Actions) ---
  void onSearchChanged(String newQuery) {
    _query = newQuery;
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    if (newQuery.isEmpty) {
      _isLoading = false;
      _results = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(newQuery);
    });
  }
  Future<void> _performSearch(String query) async {
    if (_query != query || _query.isEmpty) return;
    print("SearchViewModel: Performing search for '$query'");
    try {
      _results = await _dbService.searchProviders(query);
    } catch (e) {
      print("Error in SearchViewModel: $e");
      _results = [];
    } finally {
      if (_query == query) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
  void clearSearch() {
    _query = "";
    _results = [];
    _isLoading = false;
    _debounce?.cancel();
    notifyListeners();
  }
  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}