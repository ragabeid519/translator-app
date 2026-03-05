import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:string_similarity/string_similarity.dart';
import 'package:translator_app/model/lang_response.dart';
import 'package:translator_app/model/language.dart';
import 'package:translator_app/model/stored_data.dart';

import '../main.dart'; // تأكد أن storedDataBox معرف هنا كـ LazyBox
import '../service/language_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // --- Variables ---
  final languageData = LanguageData.languages;
  final _textController = TextEditingController();
  final _sourceLangController = TextEditingController();
  final _targetLangController = TextEditingController();

  final translatedText = ''.obs;
  final matches = <String>[].obs;
  final similarResults = <StoredData>[].obs;
  final isConnected = true.obs;
  final isLoading = false.obs;

  late FlutterTts flutterTts;
  late StreamSubscription<InternetStatus> _connectionSubscription;

  final SpeechToText _speechToText = SpeechToText();
  final isListening = false.obs;

  void _initSpeech() async {
    await _speechToText.initialize();
  }

  // دالة تشغيل المايك
  void _startListening(String lang) async {
    print(
      ' =====================\n Starting to listen in language: $lang\n =====================',
    );
    bool available = await _speechToText.initialize();
    if (available) {
      isListening.value = true;
      await _speechToText.listen(
        onResult: (result) {
          _textController.text = result.recognizedWords;
          // لو الكلام خلص، وقف المايك تلقائياً
          if (result.finalResult) {
            isListening.value = false;
          }
        },

        // check if the user has selected a source language, if not use the default language
        localeId: lang, // بيسمع باللغة اللي أنت مختارها!
      );
    }
  }

  void _stopListening() async {
    await _speechToText.stop();
    isListening.value = false;
  }

  @override
  void initState() {
    super.initState();
    _initTts();
    _initConnectivity();
    _initSpeech();
  }

  void _initTts() {
    flutterTts = FlutterTts();
    flutterTts.setLanguage("en-US"); // افتراضي
  }

  void _initConnectivity() {
    _connectionSubscription = InternetConnection().onStatusChange.listen((
      status,
    ) {
      isConnected.value = (status == InternetStatus.connected);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _sourceLangController.dispose();
    _targetLangController.dispose();
    _connectionSubscription.cancel();
    flutterTts.stop();
    _stopListening();
    super.dispose();
  }

  // --- Logic Methods ---

  Future<void> _handleTranslation() async {
    final text = _textController.text.trim();
    final sLang = _sourceLangController.text;
    final tLang = _targetLangController.text;

    if (text.isEmpty || sLang.isEmpty || tLang.isEmpty) {
      Get.snackbar(
        'Alert',
        'Please fill all fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent,
      );
      return;
    }

    isLoading.value = true;

    try {
      // 1. Check Hive First (Offline Cache)
      StoredData? cached = await _findInCache(text, sLang, tLang);

      if (cached != null) {
        translatedText.value = cached.translatedText;
        matches.assignAll(cached.matchs);
        Get.snackbar(
          'Offline',
          'Result loaded from history',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        // 2. Call API
        final response = await LanguageService().translate(text, sLang, tLang);
        translatedText.value = response.responseData.translatedText;
        matches.assignAll(
          response.matches.map((e) => e.translation.toString()),
        );

        // 3. Save to LazyBox
        final newData = StoredData(
          sourceLang: sLang,
          targetLang: tLang,
          text: text,
          translatedText: translatedText.value,
          matchs: matches.toList(),
        );
        await storedDataBox.add(newData);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong: $e\nPlease check your internet connection',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<StoredData?> _findInCache(
    String text,
    String sLang,
    String tLang,
  ) async {
    // نستخدم keys.toList() لضمان عدم تحميل كل الـ Box في الرام مرة واحدة
    for (var i = 0; i < storedDataBox.length; i++) {
      final item = await storedDataBox.getAt(i);
      if (item != null &&
          item.text.toLowerCase() == text.toLowerCase() &&
          item.sourceLang == sLang &&
          item.targetLang == tLang) {
        return item;
      }
    }
    return null;
  }

  Future<void> _findSimilar() async {
    final text = _textController.text.toLowerCase();
    if (text.isEmpty) return;

    similarResults.clear();
    for (var i = 0; i < storedDataBox.length; i++) {
      final item = await storedDataBox.getAt(i);
      if (item != null) {
        double score = StringSimilarity.compareTwoStrings(
          text,
          item.text.toLowerCase(),
        );
        if (score > 0.4 && item.targetLang == _targetLangController.text) {
          similarResults.add(item);
        }
      }
      if (similarResults.length >= 5) break; // Limit for performance
    }
  }

  Future<void> _speak(String text, String langCode) async {
    await flutterTts.setLanguage(langCode);
    await flutterTts.speak(text);
  }

  // --- UI Build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Smart Translator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (!isConnected.value) return _buildNoInternetUI();
        return _buildMainUI();
      }),
    );
  }

  Widget _buildMainUI() {
    final languages = languageData
        .map((lang) => DropdownMenuEntry(value: lang.code, label: lang.name))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Language Selectors
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownMenu(
                      label: const Text('From'),
                      menuHeight: 300,
                      controller: _sourceLangController,
                      onSelected: (value) => print(
                        '==============================\nSelected source language: ${_sourceLangController.text}\n==============================',
                      ),
                      dropdownMenuEntries: languages,
                      inputDecorationTheme: const InputDecorationTheme(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.swap_horiz, color: Colors.indigo),
                    onPressed: () {
                      String temp = _sourceLangController.text;
                      _sourceLangController.text = _targetLangController.text;
                      _targetLangController.text = temp;
                    },
                  ),
                  Expanded(
                    child: DropdownMenu(
                      label: const Text('To'),
                      menuHeight: 300,
                      controller: _targetLangController,
                      dropdownMenuEntries: languages,
                      inputDecorationTheme: const InputDecorationTheme(
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Input Field
          TextField(
            controller: _textController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Enter text or tap the mic...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              // إضافة زرار المايك وزرار النطق مع بعض
              suffixIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.indigo),
                    tooltip: 'Speak',

                    // if the text field is empty, make the button disabled
                    onPressed: () => _speak(
                      _textController.text,
                      _sourceLangController.text,
                    ),
                  ),
                  Obx(
                    () => IconButton(
                      icon: Icon(
                        isListening.value ? Icons.mic : Icons.mic_none,
                        color: isListening.value ? Colors.red : Colors.indigo,
                      ),
                      onPressed: isListening.value
                          ? _stopListening
                          : () => _startListening(
                              _sourceLangController.text,
                              // (_sourceLangController.text.isEmpty)
                              //     ? 'English' // Default to English if no source language selected
                              //     : _sourceLangController.text,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Action Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: isLoading.value ? null : _handleTranslation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isLoading.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Translate Now',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ),
          const SizedBox(height: 30),

          // Results Section
          if (translatedText.isNotEmpty) _buildResultSection(),

          const SizedBox(height: 20),
          _buildSimilarSection(),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Result',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.indigo,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.indigo[50],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.indigo.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                translatedText.value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      /* Implement Copy */
                      Clipboard.setData(
                        ClipboardData(text: translatedText.value),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: () => _speak(
                      translatedText.value,
                      _targetLangController.text,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (matches.isNotEmpty) ...[
          const Text(
            'Alternative Matches',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          ...matches.map(
            (m) => ListTile(
              title: Text(m),
              leading: const Icon(Icons.subdirectory_arrow_right, size: 16),
              onTap: () => translatedText.value = m,
            ),
          ),
        ],
      ],
    );
  }

  /**
 * الـ Lazy Loading الحقيقي: في دالة findSimilar بقينا نلف على storedDataBox.keys ونجيب الداتا await box.get(key) عنصر بعنصر. ده يحميك من الـ Crash لو عندك 100 ألف ترجمة مخزنة.

تقييد النتائج: ضفت لك if (similar.length > 10) break; لأن المستخدم مش هيستفيد بـ 500 نتيجة مشابهة، الـ 10 الأوائل كفاية جداً.
 */

  Widget _buildSimilarSection() {
    return Column(
      children: [
        TextButton.icon(
          onPressed: _findSimilar,
          icon: const Icon(Icons.history),
          label: const Text('Check Similar from History'),
        ),
        Obx(
          () => ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: similarResults.length,
            itemBuilder: (context, index) {
              final item = similarResults[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 5),
                child: ListTile(
                  title: Text(item.text, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(
                    item.translatedText,
                    style: const TextStyle(color: Colors.indigo),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    _textController.text = item.text;
                    translatedText.value = item.translatedText;
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoInternetUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'No Internet Connection',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text('You can still access your history'),
          ElevatedButton(
            onPressed: () => isConnected.value = true,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:get/get.dart';
// import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
// import 'package:string_similarity/string_similarity.dart';
// import 'package:translator_app/model/lang_response.dart';
// import 'package:translator_app/model/language.dart';
// import 'package:translator_app/model/stored_data.dart';

// import '../main.dart';
// import '../service/connection_util.dart';
// import '../service/language_service.dart';

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key});

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   final languageData = LanguageData.languages;
//   final storedData = <StoredData>[];
//   final matchs = [].obs;
//   final translatedText = ''.obs;
//   late FlutterTts flutterTts;
//   final similar = <String>[].obs;

//   Future<void> loadStoredData() async {
//     storedData.clear();
//     // storedData.addAll(storedDataBox.values.toList());
//     // using lazy box to load the data
//     for (int i = 0; i < storedDataBox.length; i++) {
//       final data = await storedDataBox.getAt(i);
//       if (data != null) {
//         storedData.add(data);
//       }
//     }
//   }

//   late final StreamSubscription subscription;
//   final isConnected = true.obs;

//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     loadStoredData();
//     subscription = InternetConnection().onStatusChange.listen((
//       InternetStatus status,
//     ) {
//       if (status == InternetStatus.connected) {
//         isConnected.value = true;
//         // show a snackbar when the internet is connected with retry button to check the internet connection again
//         Get.snackbar(
//           'Internet Connected',
//           'You are now connected to the internet',
//           snackPosition: SnackPosition.BOTTOM,
//           mainButton: TextButton(
//             onPressed: () async {
//               if (await ConnectionUtil.isConnected()) {
//                 Get.snackbar(
//                   'Internet Connection Stable',
//                   'You are now connected to the internet',
//                   snackPosition: SnackPosition.BOTTOM,
//                 );
//               } else {
//                 isConnected.value = false;
//                 Get.snackbar(
//                   'Internet Connection Unstable',
//                   'You are still connected to the internet',
//                   snackPosition: SnackPosition.BOTTOM,
//                 );
//               }
//             },
//             child: const Text('Retry'),
//           ),
//         );
//       } else {
//         isConnected.value = false;
//         Get.snackbar(
//           'Internet Disconnected',
//           'You are now disconnected from the internet',
//           snackPosition: SnackPosition.BOTTOM,
//         );
//       }
//     });
//     // translate();
//   }

//   final langService = LanguageService();
//   // translet function
//   Future<LangResponse> translate(
//     String text,
//     String sourceLang,
//     String targetLang,
//   ) async {
//     LangResponse response = await langService.translate(
//       text,
//       sourceLang,
//       targetLang,
//     );
//     print('================================');
//     print(
//       'translatedText ${response.responseData.translatedText}',
//     ); // print(response.responseData.translatedText);
//     print(response.matches.length);
//     print('================================');
//     return response;
//   }

//   final TextEditingController _textController = TextEditingController();
//   final _sourceLangController = TextEditingController();
//   final _targetLangController = TextEditingController();
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     _textController.dispose();
//     _sourceLangController.dispose();
//     _targetLangController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final languages = languageData
//         .map((lang) => DropdownMenuEntry(value: lang.code, label: lang.name))
//         .toList();
//     if (!isConnected.value) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Translator App')),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.cloud_off, size: 100, color: Colors.grey),
//               SizedBox(height: 20),
//               Text(
//                 'No Internet Connection',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 'Please check your internet connection and try again.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     return Scaffold(
//       appBar: AppBar(title: const Text('Translator App')),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Expanded(
//                       child: DropdownMenu(
//                         hintText: 'Source Language',
//                         controller: _sourceLangController,
//                         menuHeight: 300,
//                         requestFocusOnTap: true,
//                         enableFilter: true,
//                         enableSearch: true,

//                         onSelected: (value) {
//                           print('Selected source language: $value');
//                         },
//                         dropdownMenuEntries: languages,
//                       ),
//                     ),
//                     IconButton(
//                       icon: Icon(Icons.swap_horiz),
//                       onPressed: () {
//                         String temp = _sourceLangController.text;
//                         _sourceLangController.text = _targetLangController.text;
//                         _targetLangController.text = temp;
//                       },
//                     ),
//                     SizedBox(width: 20),
//                     DropdownMenu(
//                       hintText: 'Target Language',
//                       controller: _targetLangController,
//                       menuHeight: 300,
//                       requestFocusOnTap: true,
//                       enableFilter: true,
//                       enableSearch: true,
//                       onSelected: (value) {
//                         print('Selected target language: $value');
//                       },
//                       dropdownMenuEntries: languages,
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 20),
//                 TextField(
//                   autocorrect: true,
//                   controller: _textController,
//                   decoration: InputDecoration(
//                     border: OutlineInputBorder(),
//                     labelText: 'Enter text to translate',
//                     // suffixIcon: speak(
//                     //   _sourceLangController.text,
//                     //   _textController.text,
//                     // ),
//                     suffixIcon: IconButton(
//                       icon: Icon(Icons.volume_up),
//                       onPressed: () async {
//                         flutterTts = FlutterTts();
//                         await flutterTts.setLanguage(
//                           _sourceLangController.text,
//                         );
//                         await flutterTts.speak(_textController.text);
//                         await flutterTts.awaitSpeakCompletion(true);
//                         await flutterTts.stop();
//                       },
//                     ),
//                   ),
//                 ),

//                 SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () async {
//                     String text = _textController.text;
//                     String sourceLang = _sourceLangController.text;
//                     String targetLang = _targetLangController.text;
//                     // handeling empty fields
//                     if (text.isEmpty ||
//                         sourceLang.isEmpty ||
//                         targetLang.isEmpty) {
//                       Get.snackbar('Error', 'Please fill all fields');
//                       return;
//                     }
//                     if (sourceLang == targetLang) {
//                       Get.snackbar(
//                         'Error',
//                         'Source and target languages cannot be the same',
//                       );
//                       return;
//                     }
//                     // check if the translation is already stored in hive
//                     final stored = storedData.firstWhere(
//                       (element) =>
//                           element.text == text &&
//                           element.sourceLang == sourceLang &&
//                           element.targetLang == targetLang,
//                       orElse: () => StoredData.empty(),
//                     );
//                     // if the translation is already stored in hive, use it instead of calling the api
//                     if (stored.text.isNotEmpty) {
//                       translatedText.value = stored.translatedText;
//                       matchs.value = stored.matchs;
//                       print('===============================');
//                       print(
//                         'Stored data found in hive, using it instead of calling the api',
//                       );
//                       print('===============================');
//                       return;
//                     } else {
//                       final response = await translate(
//                         text,
//                         sourceLang,
//                         targetLang,
//                       );
//                       final newStoredData = StoredData(
//                         sourceLang: sourceLang,
//                         targetLang: targetLang,
//                         text: text,
//                         translatedText: response.responseData.translatedText,
//                         matchs: response.matches
//                             .map((e) => e.translation.toString())
//                             .toList(),
//                       );
//                       await storedDataBox.add(newStoredData);
//                       storedData.add(newStoredData);
//                       print('stored data added to hive ==========');
//                       translatedText.value =
//                           response.responseData.translatedText;
//                       matchs.value = response.matches
//                           .map((e) => e.translation.toString())
//                           .toList();
//                     }
//                   },
//                   child: Text('Translate'),
//                 ),

//                 SizedBox(height: 20),
//                 Text(
//                   'Translated Text:',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 Obx(
//                   () => ListTile(
//                     title: Text(translatedText.value),
//                     trailing: speak(
//                       _targetLangController.text,
//                       translatedText.value,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Text(
//                   'Matches:',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 Obx(
//                   () => ListView.builder(
//                     shrinkWrap: true,
//                     physics: NeverScrollableScrollPhysics(),
//                     itemCount: matchs.length,
//                     itemBuilder: (context, index) {
//                       return ListTile(
//                         title: Text(matchs[index]),
//                         trailing: speak(
//                           _targetLangController.text,
//                           matchs[index],
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () async {
//                     String text = _textController.text;
//                     if (text.isEmpty) {
//                       Get.snackbar(
//                         'Error',
//                         'Please enter text to find similar',
//                       );
//                       return;
//                     }
//                     StringSimilarity stringSimilarity = StringSimilarity();
//                     final similarData = storedData
//                         .where(
//                           (element) =>
//                               StringSimilarity.compareTwoStrings(
//                                 text.toLowerCase(),
//                                 element.text.toLowerCase(),
//                               ) >
//                               0.5, // you can adjust the threshold as needed
//                         )
//                         .toList();
//                     similar.clear();
//                     similar.addAll(
//                       similarData.map(
//                         (e) =>
//                             'From : ${e.sourceLang}, To : ${e.targetLang}, \nText: ${e.text}, \nTranslated Text: ${e.translatedText}, \nMatches: ${e.matchs.join(', ')}\n-----------------------------',
//                       ),
//                     );
//                   },
//                   child: Text('Show similar translations'),
//                 ),
//                 Text(
//                   'Similar Translations:',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),

//                 Obx(
//                   () => FutureBuilder<List<String>>(
//                     // never scrollable and shrinkwrap the listview to avoid overflow error
//                     future: Future.value(similar.toList()),
//                     builder: (context, snapshot) {
//                       if (snapshot.connectionState == ConnectionState.waiting) {
//                         return CircularProgressIndicator();
//                       } else if (snapshot.hasError) {
//                         return Text('Error: ${snapshot.error}');
//                       } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                         return Text('No similar translations found');
//                       } else {
//                         final similarList = snapshot.data!;
//                         return ListView.builder(
//                           physics: NeverScrollableScrollPhysics(),
//                           shrinkWrap: true,
//                           itemCount: similarList.length,
//                           itemBuilder: (context, index) {
//                             // get the similar for the current targetLangController only
//                             if (similarList[index].contains(
//                               'To : ${_targetLangController.text}',
//                             )) {
//                               return ListTile(title: Text(similarList[index]));
//                             }
//                             return SizedBox.shrink();
//                           },
//                         );
//                       }
//                     },
//                   ),
//                 ),
//                 SizedBox(height: 200),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   IconButton speak(String lang, String text) {
//     return IconButton(
//       icon: Icon(Icons.volume_up),
//       onPressed: () async {
//         flutterTts = FlutterTts();
//         await flutterTts.setLanguage(lang);
//         await flutterTts.speak(text);
//         await flutterTts.awaitSpeakCompletion(true);
//         await flutterTts.stop();
//       },
//     );
//   }
// }
