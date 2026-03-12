# 🌍 Smart Translator Pro
**An advanced, AI-powered translation app built with Flutter.**

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![GetX](https://img.shields.io/badge/GetX-8B44AD?style=for-the-badge&logo=getx&logoColor=white)](https://pub.dev/packages/get)
[![Hive](https://img.shields.io/badge/Hive-FFC107?style=for-the-badge&logo=hive&logoColor=white)](https://pub.dev/packages/hive)

**Smart Translator** هو تطبيق ترجمة ذكي وعصري، يهدف إلى كسر حواجز اللغة من خلال تجربة مستخدم سريعة، بسيطة، ومدعومة بتقنيات الذكاء الاصطناعي للنطق والتعرف على الكلام.

---


هنا يمكنك مشاهدة التطبيق أثناء العمل:



https://github.com/user-attachments/assets/cfa2e989-6eba-436e-a77d-8dec368e49ba


*

---

## 🚀 المميزات الحالية (Features)
* **🎙️ Voice-to-Text (STT):** ترجمة فورية عن طريق التحدث مباشرة للتطبيق.
* **🔊 Professional TTS:** نظام نطق ذكي يدعم العربية والإنجليزية بوضوح عالٍ مع معالجة دقيقة للهجات.
* **⚡ Smart Caching System:** استخدام **Hive LazyBox** مع تقنية **Smart Keys** لضمان استرجاع الترجمات السابقة بسرعة $O(1)$ وتوفير استهلاك البيانات.
* **🌐 Connection Awareness:** فحص تلقائي لحالة الإنترنت مع دعم كامل لتصفح سجل الترجمة (History) في وضع الأوفلاين.
* **🔍 Similarity Search:** خوارزمية ذكية للبحث عن الجمل المتشابهة في سجل المستخدم لزيادة الكفاءة.

---

## 🗺️ التحديث القادم (Roadmap) 
نحن نعمل باستمرار على تطوير التطبيق، الميزة الكبرى القادمة هي:
* **📸 Camera Translation (OCR):** قريباً، سيتمكن المستخدم من تصوير النصوص والمستندات وترجمتها لحظياً باستخدام **Google ML Kit**.

---

## 🛠 التقنيات المستخدمة (Tech Stack)
* **Frontend:** Flutter & Dart.
* **State Management:** GetX (Reactive Logic).
* **Database:** Hive (NoSQL for high performance).
* **APIs & Services:**
    * Speech To Text & Flutter TTS.
    * Internet Connection Checker Plus.
    * String Similarity Algorithms.

---

## 📦 تشغيل المشروع
1. قم بعمل Clone للمشروع:
   ```bash
   git clone [https://github.com/ragabeid519/translator_app.git](https://github.com/ragabeid519/translator_app.git)
## 📦 التثبيت والتشغيل (Installation)
قم بتشغيل الأوامر التالية في الـ Terminal الخاص بالمشروع:

**تحميل المكتبات:**
  ```bash
flutter pub get

```
**بدء تشغيل التطبيق:**


```bash
flutter run
```
## 👤 المطور (Developer)

**Ragab Eid**


GitHub: @ragabeid519

Feel free to reach out for collaborations or feedback! 🚀

## 📝 الرخصة (License)
This project is licensed under the MIT License.
