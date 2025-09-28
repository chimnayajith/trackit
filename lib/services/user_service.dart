import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';

class UserService {
  List<User> _users = [];
  final String _csvPath = 'assets/users.csv';
  bool _isLoaded = false;
  
  Future<void> loadUsers() async {
    if (_isLoaded) return;
    
    try {
      // First - remove the file comment line if present
      print('Attempting to load CSV from $_csvPath...');
      String data = await rootBundle.loadString(_csvPath);
      
      // Remove any comment lines starting with //
      if (data.trim().startsWith('//')) {
        final lines = data.split('\n');
        final filteredLines = lines.where((line) => !line.trim().startsWith('//')).toList();
        data = filteredLines.join('\n');
        print('Removed comment lines. New content length: ${data.length} bytes');
      }
      
      // Split by newlines
      final lines = data.split('\n');
      print('CSV has ${lines.length} lines');
      
      // Process the lines
      _processLines(lines);
      
    } catch (e) {
      print('Error loading CSV: $e');
      // Initialize with empty list instead of fallback
      _users = [];
      _isLoaded = true;
      print('Failed to load users. The user list will be empty.');
    }
  }
  
  void _processLines(List<String> lines) {
    // Skip empty lines
    lines = lines.where((line) => line.trim().isNotEmpty).toList();
    
    // Skip header row if present
    if (lines.isNotEmpty && lines[0].toLowerCase().contains('roll')) {
      lines = lines.sublist(1);
    }
    
    // Process lines
    _users = [];
    for (var line in lines) {
      final parts = line.split(',');
      if (parts.length >= 3) {
        try {
          final user = User(
            roll: parts[0].trim(),
            name: parts[1].trim(),
            club: parts[2].trim(),
          );
          _users.add(user);
        } catch (e) {
          print('Error creating user from line "$line": $e');
        }
      } else {
      }
    }
    
    _isLoaded = true;
  }

  Future<User?> findUserByRoll(String roll) async {
    if (!_isLoaded) {
      await loadUsers();
    }
    
    if (_users.isEmpty) {
      debugPrint("No users loaded!");
      return null;
    }
    
    // Normalize the roll number for case-insensitive comparison
    final normalizedRoll = roll.toLowerCase().trim();
    debugPrint("Looking for roll: $normalizedRoll (${_users.length} users loaded)");
    
    try {
      // First try exact match
      for (var user in _users) {
        if (user.roll.toLowerCase().trim() == normalizedRoll) {
          debugPrint("Found exact match: ${user.roll}");
          return user;
        }
      }
      
      // Then try partial match
      for (var user in _users) {
        if (user.roll.toLowerCase().contains(normalizedRoll) || 
            normalizedRoll.contains(user.roll.toLowerCase())) {
          debugPrint("Found partial match: ${user.roll}");
          return user;
        }
      }
      
      // No match found
      debugPrint("No match found for: $normalizedRoll");
      return null;
    } catch (e) {
      debugPrint("Error finding user: $e");
      return null;
    }
  }
  
  List<User> getAllUsers() {
    return _users;
  }
}