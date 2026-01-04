import 'dart:io';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shop/services/backend/storage_provider.dart';

class FirebaseStorageProvider implements StorageProvider {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<String> uploadFile(
    File file,
    String path, {
    String? userId,
    Map<String, String>? metadata,
  }) async {
    try {
      // Firebase Storage requires authentication - ensure user is authenticated
      // Even if userId is provided, we need currentUser to be set for the SDK to work
      User? user = _auth.currentUser;
      
      // Wait for auth state to propagate if user is not authenticated
      // This handles cases where user was just created in signup flow
      if (user == null) {
        print('⏳ Waiting for Firebase Auth state to propagate...');
        
        // If userId is provided (signup flow), wait longer and be more aggressive
        final isSignupFlow = userId != null && !userId.startsWith('temp_');
        final waitTimeout = isSignupFlow ? 5 : 3; // Wait longer for signup flow
        final pollCount = isSignupFlow ? 50 : 20; // Poll more for signup flow
        
        // Try to wait for auth state changes using stream (more reliable)
        try {
          final completer = Completer<User?>();
          StreamSubscription<User?>? subscription;
          
          // Set up a timeout
          Timer(Duration(seconds: waitTimeout), () {
            if (!completer.isCompleted) {
              subscription?.cancel();
              completer.complete(_auth.currentUser);
            }
          });
          
          // Listen for auth state changes
          subscription = _auth.authStateChanges().listen((authUser) {
            if (authUser != null && !completer.isCompleted) {
              subscription?.cancel();
              completer.complete(authUser);
            }
          });
          
          // Also check current user immediately
          user = _auth.currentUser;
          if (user == null) {
            // Wait for auth state change or timeout
            user = await completer.future;
          } else {
            subscription?.cancel();
          }
          
          if (user != null) {
            print('✅ Auth state propagated via stream, user ID: ${user.uid}');
          }
        } catch (e) {
          print('⚠️ Error waiting for auth state: $e');
        }
        
        // Fallback: try polling if stream didn't work
        if (user == null) {
          print('⏳ Fallback: Polling for auth state...');
          for (int i = 0; i < pollCount; i++) {
            await Future.delayed(const Duration(milliseconds: 100));
            user = _auth.currentUser;
            if (user != null) {
              print('✅ Auth state propagated via polling, user ID: ${user.uid}');
              break;
            }
          }
        }
        
        // If still no user after waiting, try to reload auth state
        if (user == null) {
          print('⚠️ Still no user after waiting, attempting to reload auth state...');
          try {
            // Try reloading current user (might be null, but worth trying)
            await _auth.currentUser?.reload();
            user = _auth.currentUser;
            
            // If still null and we have a userId from signup, try multiple approaches
            if (user == null && isSignupFlow && userId != null) {
              print('🔄 Attempting to refresh auth state for signup flow...');
              
              // Try waiting for auth state changes one more time
              final completer = Completer<User?>();
              StreamSubscription<User?>? subscription;
              
              Timer(const Duration(seconds: 2), () {
                if (!completer.isCompleted) {
                  subscription?.cancel();
                  completer.complete(_auth.currentUser);
                }
              });
              
              subscription = _auth.authStateChanges().listen((authUser) {
                if (authUser != null && !completer.isCompleted) {
                  subscription?.cancel();
                  completer.complete(authUser);
                }
              });
              
              user = await completer.future;
              subscription.cancel();
              
              if (user != null) {
                print('✅ User found via auth state stream: ${user.uid}');
              } else {
                // Last resort: try one more poll
                for (int i = 0; i < 10; i++) {
                  await Future.delayed(const Duration(milliseconds: 200));
                  user = _auth.currentUser;
                  if (user != null) {
                    print('✅ User found via final polling: ${user.uid}');
                    break;
                  }
                }
              }
            }
            
            if (user != null) {
              print('✅ User found after reload: ${user.uid}');
            }
          } catch (e) {
            print('❌ Error reloading user: $e');
          }
        }
        
        // If still no user after waiting, throw clear error
        if (user == null) {
          final errorMsg = userId != null 
            ? 'User authentication required. User was created but auth state is not available. Please try again.'
            : 'User must be authenticated to upload files. Please ensure you are signed in.';
          throw Exception(errorMsg);
        }
      }
      
      // Use provided userId for filename, but verify it matches authenticated user if provided
      String fileUserId;
      if (userId != null) {
        // If userId is provided, use it (for signup flow where user was just created)
        fileUserId = userId;
        print('📝 Using provided userId for filename: $fileUserId');
        print('🔐 Authenticated user ID: ${user.uid}');
        
        // Warn if userId doesn't match authenticated user (but still allow it for signup flow)
        if (userId != user.uid && !userId.startsWith('temp_')) {
          print('⚠️ Warning: Provided userId ($userId) does not match authenticated user (${user.uid})');
        }
      } else {
        fileUserId = user.uid;
      }

      final String fileName = '${fileUserId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage.ref().child(path).child(fileName);

      final UploadTask uploadTask = ref.putFile(
        file,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: metadata,
        ),
      );

      await uploadTask;
      final String downloadURL = await ref.getDownloadURL();
      return downloadURL;
    } catch (e) {
      throw Exception('Failed to upload file to Firebase: $e');
    }
  }

  @override
  Future<void> deleteFile(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      final String path = uri.pathSegments.last;
      
      // Extract the full path from URL
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      print('Error deleting file from Firebase: $e');
      // Don't throw - file might not exist
    }
  }

  @override
  Future<String?> getFileUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }
}

