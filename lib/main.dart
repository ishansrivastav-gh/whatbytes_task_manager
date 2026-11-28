import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/app.dart';
import 'package:whatbytes_task_manager/core/widgets/firebase_setup_error_app.dart';
import 'package:whatbytes_task_manager/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Offline persistence: tasks stay available (and editable) without
    // internet, and sync automatically once the device reconnects.
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
  } catch (error) {
    runApp(FirebaseSetupErrorApp(error: error.toString()));
    return;
  }
  runApp(const ProviderScope(child: GigTasksApp()));
}
