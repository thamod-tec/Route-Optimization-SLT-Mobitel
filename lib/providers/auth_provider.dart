import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  final List<User> _registeredUsers = [];
  
  User? get currentUser => _currentUser;
  List<User> get allUsers => _registeredUsers;

  AuthProvider() {
    _loadCurrentUser();
    _initializeDemoUsers();
  }

  void _initializeDemoUsers() {
    _registeredUsers.addAll([
      User(
        id: 'sup-1',
        username: 'supervisor1',
        userType: UserType.supervisor,
        area: 'Colombo',
      ),
      User(
        id: 'tech-1',
        username: 'technician1',
        userType: UserType.technician,
        area: 'Colombo',
        supervisorId: 'sup-1',
      ),
    ]);
  }

  Future<void> _loadCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('current_user');
      if (userJson != null) {
        _currentUser = User.fromJson(jsonDecode(userJson));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
  }

  Future<void> _saveCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentUser != null) {
        await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
      } else {
        await prefs.remove('current_user');
      }
    } catch (e) {
      debugPrint('Error saving user: $e');
    }
  }

  Future<bool> login(String username, String password, UserType userType) async {
    final user = _registeredUsers.firstWhere(
      (u) => u.username == username && u.userType == userType,
      orElse: () => User(id: '', username: '', userType: userType),
    );

    if (user.id.isNotEmpty) {
      _currentUser = user;
      await _saveCurrentUser();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signup(String username, String password, UserType userType, {String? area, String? supervisorId}) async {
    final exists = _registeredUsers.any((u) => u.username == username);
    
    if (exists) {
      return false;
    }

    final newUser = User(
      id: const Uuid().v4(),
      username: username,
      userType: userType,
      area: area,
      supervisorId: supervisorId,
    );

    _registeredUsers.add(newUser);
    _currentUser = newUser;
    await _saveCurrentUser();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _saveCurrentUser();
    notifyListeners();
  }

  List<User> getTechniciansBySupervisor(String supervisorId) {
    return _registeredUsers
        .where((u) => u.userType == UserType.technician && u.supervisorId == supervisorId)
        .toList();
  }
}
