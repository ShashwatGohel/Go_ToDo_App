import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/assignment.dart';

class AssignmentProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'assignments';
  
  List<Assignment> _assignments = [];
  String _searchQuery = '';
  String? _selectedSubject;

  List<Assignment> get assignments {
    var filtered = _assignments;
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((a) => a.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    
    if (_selectedSubject != null) {
      filtered = filtered.where((a) => a.subject == _selectedSubject).toList();
    }
    
    // Sort by due date
    filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    
    return filtered;
  }

  List<String> get subjects => _assignments.map((a) => a.subject).toSet().toList();

  void listenToAssignments() {
    _db.collection(_collection).snapshots().listen((snapshot) {
      _assignments = snapshot.docs.map((doc) => Assignment.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSubjectFilter(String? subject) {
    _selectedSubject = subject;
    notifyListeners();
  }

  Future<void> addAssignment(Assignment assignment) async {
    await _db.collection(_collection).doc(assignment.id).set(assignment.toMap());
  }

  Future<void> updateAssignment(Assignment assignment) async {
    await _db.collection(_collection).doc(assignment.id).update(assignment.toMap());
  }

  Future<void> deleteAssignment(Assignment assignment) async {
    await _db.collection(_collection).doc(assignment.id).delete();
  }

  Future<void> toggleCompletion(Assignment assignment) async {
    assignment.isCompleted = !assignment.isCompleted;
    await updateAssignment(assignment);
  }
}
