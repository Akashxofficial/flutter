import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;
  final bool isGuest;
  final bool isPro;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    required this.isGuest,
    required this.isPro,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'isGuest': isGuest,
        'isPro': isPro,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        uid: map['uid'] ?? '',
        email: map['email'] ?? '',
        displayName: map['displayName'] ?? '',
        photoUrl: map['photoUrl'] ?? '',
        isGuest: map['isGuest'] ?? false,
        isPro: map['isPro'] ?? false,
      );
}

class AuthService {
  static UserProfile? _currentUser;
  static final String _backendUrl = 'http://localhost:3001'; // Fallback to localhost for emulator/web/desktop

  static UserProfile? get currentUser => _currentUser;

  static bool get isLoggedIn => _currentUser != null;

  static Future<void> loadSavedUser() async {
    final raw = StorageService.getString('tanios_current_user');
    if (raw != null) {
      try {
        _currentUser = UserProfile.fromMap(jsonDecode(raw));
      } catch (_) {
        _currentUser = null;
      }
    }
  }

  static Future<void> saveUserLocally(UserProfile user) async {
    _currentUser = user;
    await StorageService.setString('tanios_current_user', jsonEncode(user.toMap()));
  }

  static Future<UserProfile> loginWithGoogle() async {
    // Premium Simulated Google Sign-In Flow
    await Future.delayed(const Duration(seconds: 1)); // Simulating delay
    
    final user = UserProfile(
      uid: 'google_user_${DateTime.now().millisecondsSinceEpoch}',
      email: 'student@tanios.ai',
      displayName: 'Akash Sharma',
      photoUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=200',
      isGuest: false,
      isPro: false,
    );

    await saveUserLocally(user);
    
    // Background sync to backend MongoDB
    try {
      await http.post(
        Uri.parse('$_backendUrl/api/track/user'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': user.uid,
          'email': user.email,
          'displayName': user.displayName,
          'photoURL': user.photoUrl,
        }),
      );
    } catch (_) {
      // Backend not running, fallback silently
    }

    return user;
  }

  static Future<UserProfile> loginAsGuest() async {
    final user = UserProfile(
      uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      email: 'guest@tanios.ai',
      displayName: 'Guest Student',
      photoUrl: '',
      isGuest: true,
      isPro: false,
    );

    await saveUserLocally(user);
    return user;
  }

  static Future<void> upgradeToPro() async {
    if (_currentUser != null) {
      final updated = UserProfile(
        uid: _currentUser!.uid,
        email: _currentUser!.email,
        displayName: _currentUser!.displayName,
        photoUrl: _currentUser!.photoUrl,
        isGuest: _currentUser!.isGuest,
        isPro: true,
      );
      await saveUserLocally(updated);

      // Inform backend if not guest
      if (!updated.isGuest) {
        try {
          await http.post(
            Uri.parse('$_backendUrl/api/track/payment'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': updated.uid,
              'userEmail': updated.email,
              'amount': 19900,
              'utr': 'UTR_FLUTTER_${DateTime.now().millisecondsSinceEpoch}',
              'status': 'captured',
              'method': 'UPI / Simulation',
            }),
          );
        } catch (_) {}
      }
    }
  }

  static Future<void> logout() async {
    _currentUser = null;
    await StorageService.setString('tanios_current_user', '');
  }
}
