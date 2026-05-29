# How to Build APK for Android

Follow these steps to create an APK file you can share and install on Android phones.

## Step 1: Build the APK

Run this command in your project directory:

```bash
flutter build apk --release
```

This will create an optimized APK file for release.

### Alternative: Build APK for specific architectures

If you want smaller APK files for specific devices:

```bash
# For all architectures (recommended for sharing)
flutter build apk --split-per-abi

# This creates 3 APK files:
# - arm64-v8a (modern 64-bit phones)
# - armeabi-v7a (older 32-bit phones)
# - x86_64 (emulators/tablets)
```

## Step 2: Find Your APK

After building, your APK will be located at:

```
mad/build/app/outputs/flutter-apk/app-release.apk
```

Or if you used `--split-per-abi`:
```
mad/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
mad/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
mad/build/app/outputs/flutter-apk/app-x86_64-release.apk
```

## Step 3: Share the APK

You can now share the APK file via:
- WhatsApp
- Email
- Google Drive
- USB transfer
- Any file sharing method

## Step 4: Install on Phone

On the Android phone:
1. Enable "Install from Unknown Sources" in Settings
2. Open the APK file
3. Tap "Install"
4. Grant necessary permissions when prompted

## Important Notes

⚠️ **First Installation:**
- Users will see a warning about installing from unknown sources
- This is normal for apps not from Google Play Store
- They need to allow installation from your source

⚠️ **Permissions:**
- Camera permission (for profile pictures)
- Storage permission (for gallery access)
- Internet permission (for AI assistant)

## File Sizes

- **Regular APK**: ~50-80 MB (works on all devices)
- **Split APKs**: ~20-30 MB each (smaller, device-specific)

## Troubleshooting

**Build fails?**
```bash
flutter clean
flutter pub get
flutter build apk --release
```

**APK too large?**
- Use `--split-per-abi` to create smaller APKs
- Remove unused dependencies
- Enable code shrinking (already configured)

**Installation blocked?**
- Go to Settings → Security → Unknown Sources
- Enable installation from your file manager/browser

## For Production (Google Play Store)

If you want to publish to Play Store later:

```bash
flutter build appbundle --release
```

This creates an `.aab` file at:
```
mad/build/app/outputs/bundle/release/app-release.aab
```

## Quick Command Reference

```bash
# Standard APK (easiest to share)
flutter build apk --release

# Smaller APKs (better for distribution)
flutter build apk --split-per-abi --release

# Check APK size
flutter build apk --release --analyze-size

# Debug APK (for testing)
flutter build apk --debug
```

## What's Included in Your APK

✅ AI Assistant with Gemini integration
✅ Profile picture upload
✅ Settings with expandable menus
✅ All chat features
✅ Optimized for release (smaller size, better performance)

Enjoy sharing your app! 🚀
