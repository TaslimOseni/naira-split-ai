import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/person.dart';
import '../models/bill_item.dart';

class SplitProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  List<Person> _people = [];
  List<BillItem> _items = [];

  double _taxAmount = 0.0;
  bool _isTaxPercentage = true;

  double _tipAmount = 0.0;
  bool _isTipPercentage = true;

  List<Person> get people => _people;
  List<BillItem> get items => _items;

  double get taxAmount => _taxAmount;
  bool get isTaxPercentage => _isTaxPercentage;

  double get tipAmount => _tipAmount;
  bool get isTipPercentage => _isTipPercentage;

  // --- People Management ---
  void addPerson(String name) {
    if (name.trim().isEmpty) return;
    _people.add(Person(id: _uuid.v4(), name: name.trim()));
    notifyListeners();
  }

  void removePerson(String id) {
    _people.removeWhere((p) => p.id == id);
    // Remove person from all items
    for (var i = 0; i < _items.length; i++) {
      _items[i].assignedPersonIds.remove(id);
    }
    notifyListeners();
  }

  // --- Item Management ---
  void addItem(String name, double price) {
    if (name.trim().isEmpty || price <= 0) return;
    _items.add(
      BillItem(
        id: _uuid.v4(),
        name: name.trim(),
        price: price,
        assignedPersonIds: [], // Initially assigned to nobody
      ),
    );
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void togglePersonForItem(String itemId, String personId) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      final item = _items[index];
      final newAssigned = List<String>.from(item.assignedPersonIds);
      if (newAssigned.contains(personId)) {
        newAssigned.remove(personId);
      } else {
        newAssigned.add(personId);
      }
      _items[index] = item.copyWith(assignedPersonIds: newAssigned);
      notifyListeners();
    }
  }

  // --- Tax & Tip ---
  void setTax(double amount, bool isPercentage) {
    _taxAmount = amount;
    _isTaxPercentage = isPercentage;
    notifyListeners();
  }

  void setTip(double amount, bool isPercentage) {
    _tipAmount = amount;
    _isTipPercentage = isPercentage;
    notifyListeners();
  }

  // --- Calculations ---
  double get subtotal => _items.fold(0, (sum, item) => sum + item.price);

  double get calculatedTax {
    if (_isTaxPercentage) {
      return subtotal * (_taxAmount / 100);
    }
    return _taxAmount;
  }

  double get calculatedTip {
    if (_isTipPercentage) {
      return subtotal * (_tipAmount / 100);
    }
    return _tipAmount;
  }

  double get total => subtotal + calculatedTax + calculatedTip;

  Map<String, double> calculateSplit() {
    Map<String, double> personTotals = {for (var p in _people) p.id: 0.0};
    double unassignedTotal = 0.0;

    // 1. Calculate base items cost per person
    for (var item in _items) {
      if (item.assignedPersonIds.isEmpty) {
        unassignedTotal += item.price;
        continue;
      }

      double splitPrice = item.price / item.assignedPersonIds.length;
      for (var personId in item.assignedPersonIds) {
        if (personTotals.containsKey(personId)) {
          personTotals[personId] = personTotals[personId]! + splitPrice;
        }
      }
    }

    // 2. Distribute unassigned total equally among all people
    if (unassignedTotal > 0 && _people.isNotEmpty) {
      double evenSplit = unassignedTotal / _people.length;
      for (var personId in personTotals.keys.toList()) {
        personTotals[personId] = personTotals[personId]! + evenSplit;
      }
    }

    // 3. Add proportional tax and tip
    double currentSubtotal = subtotal;
    if (currentSubtotal == 0) return personTotals;

    double tax = calculatedTax;
    double tip = calculatedTip;

    Map<String, double> finalTotals = {};

    for (var personId in personTotals.keys) {
      double baseAmount = personTotals[personId]!;
      double proportion = baseAmount / currentSubtotal;

      double personTax = tax * proportion;
      double personTip = tip * proportion;

      finalTotals[personId] = (baseAmount + personTax + personTip)
          .roundToDouble();
    }

    return finalTotals;
  }

  void reset() {
    _people.clear();
    _items.clear();
    _taxAmount = 0.0;
    _isTaxPercentage = true;
    _tipAmount = 0.0;
    _isTipPercentage = true;
    notifyListeners();
  }
}
