import 'package:flutter/material.dart';

// Global notifier for dark mode. Screens can listen or set this.
final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);
