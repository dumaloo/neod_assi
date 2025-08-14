import 'package:flutter/foundation.dart';
import 'package:neod_assi/core/app_exception.dart';
import 'package:neod_assi/data/range_repository.dart';
import 'package:neod_assi/models/range_section_model.dart';

class RangeSectionsViewModel extends ChangeNotifier {
  final RangeRepository _repository;

  RangeSectionsViewModel(this._repository);

  bool _loading = false;
  List<RangeSectionModel> _sections = [];
  AppException? _error;
  double _inputValue = 0;

  bool get isLoading => _loading;
  List<RangeSectionModel> get sections => _sections;
  AppException? get error => _error;
  double get inputValue => _inputValue;

  Future<void> loadRangeSections() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _sections = await _repository.getRangeSections();
    } on AppException catch (e) {
      _error = e;
      _sections = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void updateInput(String value) {
    _inputValue = double.tryParse(value) ?? 0;
    notifyListeners();
  }
}
