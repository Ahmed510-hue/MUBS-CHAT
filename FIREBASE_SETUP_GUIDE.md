# Firebase Authentication Setup Guide

This guide explains how Firebase Authentication works in your MUBS Chat app and how to complete the setup.

## What We've Done

### 1. Added Firebase Packages
In `pubspec.yaml`:
- `firebase_core` - Core Firebase SDK
- `firebase_auth` - Authentication functionality

### 2. Created Auth Service (`lib/services/auth_service.dart`)
This service handles all authentication operations:
- **Sign In** - `signInWithEmailAndPassword()`
- **Register** - `registerWithEmailAndPassword()`
- **Sign Out** - `signOut()`
- **Password Reset** - `sendPasswordResetEmail()`
- **Error Handling** - Converts Firebase errors to user-friendly messages

### 3. Updated Login Screen (`lib/screens/set_profile.dart`)
Now shows:
- Email field (validates @mubs.ac.ug)
- Password field (with show/hide toggle)
- Sign In / Register toggle
- Forgot Password link
- Gmail-styled button with Google logo

**How the name extraction works:**
```dart
// Email: john.doe@mubs.ac.ug
// Extracted name: "John Doe"
String _nameFromEmail(String email) {
  final local = email.split('@').first; // "john.doe"
  return local.split('.').map((part) => 
    part[0].toUpperCase() + part.substring(1)
  ).join(' ');
}
```

### 4. Initialized Firebase in `main.dart`
```dart
await Firebase.initializeApp();
```

---

## What You Need to Do Next

### Step 1: Create a Firebase Project

1. Go to https://console.firebase.google.com/
2. Click "Add project"
3. Enter project name: `MUBS Chat` (or any name)
4. Disable Google Analytics (optional for learning)
5. Click "Create project"

### Step 2: Add Android App to Firebase

1. In Firebase Console, click the Android icon
2. **Android package name**: Open `MUBS-CHAT-master/android/app/build.gradle` and find:
   ```gradle
   applicationId "com.example.mad"  // This is your package name
   ```
3. **App nickname**: `MUBS Chat Android` (optional)
4. Click "Register app"
5. **Download `google-services.json`**
6. Place it in: `MUBS-CHAT-master/android/app/google-services.json`

### Step 3: Configure Android Build Files

#### File 1: `android/build.gradle`
Add this inside `dependencies` block:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'  // Add this line
}
```

#### File 2: `android/app/build.gradle`
Add at the very bottom of the file:
```gradle
apply plugin: 'com.google.gms.google-services'  // Add this line
```

Also ensure `minSdkVersion` is at least 21:
```gradle
defaultConfig {
    minSdkVersion 21  // Must be 21 or higher
}
```

### Step 4: Enable Email/Password Authentication

1. In Firebase Console, go to **Authentication** → **Sign-in method**
2. Click **Email/Password**
3. Toggle **Enable**
4. Click **Save**

### Step 5: (Optional) Add iOS Support

If you want iOS support:
1. Click the iOS icon in Firebase Console
2. **iOS bundle ID**: Open `MUBS-CHAT-master/ios/Runner.xcodeproj/project.pbxproj` and search for `PRODUCT_BUNDLE_IDENTIFIER`
3. Download `GoogleService-Info.plist`
4. Place it in: `MUBS-CHAT-master/ios/Runner/GoogleService-Info.plist`

### Step 6: (Optional) Add Web Support

For web:
1. Click the Web icon in Firebase Console
2. Register the app
3. Copy the Firebase config object
4. Create `MUBS-CHAT-master/web/firebase-config.js`:
```javascript
import { initializeApp } from "https://www.gstatic.com/firebasejs/10.7.0/firebase-app.js";

const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "YOUR_PROJECT.firebaseapp.com",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_PROJECT.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
};

initializeApp(firebaseConfig);
```

---

## How It Works

### User Flow

1. **User opens app** → Welcome screen → Login screen
2. **User enters email + password** → Clicks "Sign in with MUBS Email"
3. **Firebase authenticates** → Returns user object
4. **App extracts name from email** → Saves to SharedPreferences
5. **Navigate to chat screen** → User is logged in

### Sign In vs Register

The screen has a toggle:
- **Sign In mode**: For existing users
- **Register mode**: Creates new account

### Password Reset

1. User clicks "Forgot password?"
2. Enters email
3. Firebase sends reset email
4. User clicks link in email → Sets new password

### Error Handling

All Firebase errors are caught and shown in a red box above the form:
- "No user found with this email address."
- "Incorrect password. Please try again."
- "Password is too weak. Use at least 6 characters."
- etc.

---

## Testing

### Test User Registration
1. Run the app: `flutter run`
2. Click "Register"
3. Enter: `test.user@mubs.ac.ug` / `password123`
4. Click "Create Account"
5. Should navigate to chat screen
6. Name shown will be "Test User"

### Test Sign In
1. Click "Sign In"
2. Enter same credentials
3. Should sign in successfully

### Test Forgot Password
1. Click "Forgot password?"
2. Enter email
3. Check email inbox for reset link

---

## Common Issues

### Issue 1: "No Firebase App '[DEFAULT]' has been created"
**Solution**: Make sure `google-services.json` is in `android/app/` and you added the plugin to `build.gradle`

### Issue 2: "An internal error has occurred"
**Solution**: Enable Email/Password authentication in Firebase Console

### Issue 3: Build fails with "Execution failed for task ':app:processDebugGoogleServices'"
**Solution**: Check that `applicationId` in `build.gradle` matches the package name in Firebase Console

### Issue 4: "Network error"
**Solution**: Check internet connection and ensure Firebase project is active

---

## Security Notes

### Email Validation
Only `@mubs.ac.ug` emails are accepted. The validator checks:
```dart
if (!email.endsWith('@mubs.ac.ug')) {
  return 'Must be a valid MUBS email';
}
```

### Password Requirements
- Minimum 6 characters (Firebase requirement)
- Can add more rules in the validator if needed

### Production Considerations
For a real app, you should:
1. Add email verification (send verification email after registration)
2. Implement proper session management
3. Add rate limiting
4. Store user profiles in Firestore (not just SharedPreferences)
5. Add multi-factor authentication for sensitive operations

---

## Next Steps

After Firebase is set up:
1. **Test authentication** with real MUBS emails
2. **Integrate with database** - Save authenticated users to SQLite
3. **Add profile editing** - Let users update their info
4. **Add sign out** - Add button in settings screen
5. **Persist auth state** - Keep users logged in across app restarts

---

## File Structure

```
lib/
├── services/
│   ├── auth_service.dart       ← Firebase auth logic
│   ├── database_service.dart   ← SQLite database
│   └── ai_service.dart         ← AI assistant
├── screens/
│   ├── set_profile.dart        ← Login/Register screen
│   ├── chat.dart               ← Main chat screen
│   └── ...
└── main.dart                   ← Firebase initialization
```

---

## Questions?

If you get stuck:
1. Check Firebase Console for error logs
2. Run `flutter clean && flutter pub get`
3. Check that all config files are in the right place
4. Verify Email/Password auth is enabled in Firebase Console
