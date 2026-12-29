# Dawri | دوري

A Flutter app for small clinics. It gives each patient a number and calls the next one with a ready text message.

<p dir="rtl">تطبيق فلاتر للعيادات: يعطي كل مريض رقمًا، ويناديه برسالة جاهزة عندما يأتي دوره.</p>

<img src="preview.png" width="300" alt="Queue screen">

## Features

- Add a patient with a first name and a Yemeni mobile number, checked before saving
- Call the next patient, repeat the message, or move an absent patient back two places
- The list stays on the phone after the app is closed, and a new day clears it

## Built with

Flutter, Dart, shared_preferences, url_launcher

## Run it

```
flutter pub get
flutter run
flutter test
```

The code is commented in Arabic. Phone numbers in the tests are made up.

---
Khlood Al-Haimi, Business Intelligence student, University of Science and Technology, Sana'a.
