import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:translator_app/model/stored_data.dart';
import 'view/my_home_page.dart';
import 'view/splash_page.dart';

void main() async {
  await initHive();
  runApp(const MyApp());
}

Future<void> initHive() async {
  await Hive.initFlutter();
  Hive.registerAdapter(StoredDataAdapter());
  // storedDataBox = await Hive.openBox<StoredData>('storedDataBox');
  // using lazy box to avoid opening the box at the start of the app
  storedDataBox = await Hive.openLazyBox<StoredData>('storedDataBox');
  storedDataBox.put(
    1,
    StoredData(
      sourceLang: 'en',
      targetLang: 'es',
      text: 'Hello',
      translatedText: 'Hola',
      matchs: ['Hello', 'Hola'],
    ),
  );
  storedDataBox.put(
    2,
    StoredData(
      sourceLang: 'en',
      targetLang: 'fr',
      text: 'Goodbye',
      translatedText: 'Au revoir',
      matchs: ['Goodbye', 'Au revoir'],
    ),
  );
}

// late final Box<StoredData> storedDataBox;
late final LazyBox<StoredData> storedDataBox;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}
