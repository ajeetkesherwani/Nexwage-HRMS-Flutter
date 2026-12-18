import 'package:flutter/material.dart';

import '../model/project_model.dart';
import '../repo/project_repo.dart';

class ProjectProvider with ChangeNotifier {
  final ProjectRepository _repo = ProjectRepository();

  List<Data> _projects = [];
  List<Data> get projects => _projects;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _error;
  String? get error => _error;

  // Pagination state
  int _currentPage = 1;
  final int _limit = 20;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  // Search & Filter state
  final List<String> filters = const [
    "All",
    "High Priority",
    "In Progress",
  ];

  int _selectedFilterIndex = 0;
  int get selectedFilterIndex => _selectedFilterIndex;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void setFilterIndex(int index) {
    if (_selectedFilterIndex == index) return;
    _selectedFilterIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Filtered list based on active chip and search input
  List<Data> get filteredProjects {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _projects.where((project) {
      // Chip filter
      if (_selectedFilterIndex == 1) {
        final priority = _normalize(project.projectPriority);
        if (priority != 'high') return false;
      } else if (_selectedFilterIndex == 2) {
        final status = _normalize(project.projectStatus);
        if (status != 'in progress' && status != 'inprogress') return false;
      }

      // Search filter (ID, title, description, summary, or company name)
      if (normalizedQuery.isNotEmpty) {
        final idMatch = (project.id?.toString() ?? '').contains(normalizedQuery);
        final titleMatch =
        (project.title ?? '').toLowerCase().contains(normalizedQuery);
        final summaryMatch =
        (project.summary ?? '').toLowerCase().contains(normalizedQuery);
        final descMatch =
        (project.description ?? '').toLowerCase().contains(normalizedQuery);
        final companyMatch = (project.company?.companyName ?? '')
            .toLowerCase()
            .contains(normalizedQuery);

        return idMatch ||
            titleMatch ||
            summaryMatch ||
            descMatch ||
            companyMatch;
      }

      return true;
    }).toList();
  }

  String _normalize(String? value) {
    return (value ?? '')
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim();
  }

  /// Initial fetch or pull-to-refresh
  Future<void> fetchProjects({bool isRefresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    notifyListeners();

    try {
      final response = await _repo.getProjects(
        page: 1,
        limit: _limit,
      );

      if (response.status == true) {
        final items = response.data ?? [];
        _projects = items;
        _currentPage = response.meta?.currentPage ?? 1;
        _hasMore = _calculateHasMore(response.meta, items.length);
      } else {
        _error = (response.message?.isNotEmpty == true)
            ? response.message
            : "Failed to fetch projects";
      }
    } catch (e) {
      _error = e.toString();
      debugPrint("Get Projects API ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load next page for infinite scrolling
  Future<void> loadMoreProjects() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    final nextPage = _currentPage + 1;

    try {
      final response = await _repo.getProjects(
        page: nextPage,
        limit: _limit,
      );

      if (response.status == true) {
        final newItems = response.data ?? [];
        final existingIds = _projects.map((e) => e.id).toSet();
        final uniqueNewItems = newItems.where(
              (item) => item.id == null || !existingIds.contains(item.id),
        );

        _projects.addAll(uniqueNewItems);
        _currentPage = response.meta?.currentPage ?? nextPage;
        _hasMore = _calculateHasMore(response.meta, newItems.length);
      } else {
        debugPrint("Load More Projects failed: ${response.message}");
      }
    } catch (e) {
      debugPrint("Load More Projects API ERROR: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  bool _calculateHasMore(Meta? meta, int fetchedCount) {
    if (meta?.currentPage != null && meta?.lastPage != null) {
      return meta!.currentPage! < meta.lastPage!;
    }
    return fetchedCount >= _limit;
  }
}
