# WebView App - Flutter WebView for Android 5.1.1

แอปพลิเคชัน Flutter ที่ใช้แสดง WebView สำหรับเครื่อง I80 ที่ใช้ Android 5.1.1

## URL ที่แสดง
https://sp.bbbb.com.la/shop/6864d7d2f32c2508f58eb7e8

## ข้อกำหนดระบบ
- Flutter SDK 2.19.0 หรือสูงกว่า
- Android SDK (API Level 22 สำหรับ Android 5.1.1)
- Java Development Kit (JDK) 8 หรือสูงกว่า

## Features
- แสดง WebView แบบเต็มหน้าจอ
- รองรับ JavaScript
- มีปุ่ม Refresh
- รองรับปุ่ม Back เพื่อกลับไปหน้าก่อนหน้า
- แสดง Loading indicator

## การติดตั้ง Flutter (ถ้ายังไม่มี)

### สำหรับ macOS:
```bash
# ดาวน์โหลด Flutter SDK
cd ~/development
git clone https://github.com/flutter/flutter.git -b stable

# เพิ่ม Flutter ใน PATH
export PATH="$PATH:`pwd`/flutter/bin"

# ตรวจสอบการติดตั้ง
flutter doctor
```

## วิธีใช้งาน

1. ติดตั้ง dependencies:
```bash
cd /tmp/webview_app
flutter pub get
```

2. เชื่อมต่อเครื่อง Android หรือเปิด emulator

3. รัน app:
```bash
flutter run
```

4. Build APK สำหรับติดตั้งในเครื่อง I80:
```bash
flutter build apk --release
```

APK ที่ build เสร็จจะอยู่ที่: `build/app/outputs/flutter-apk/app-release.apk`

## Configuration สำหรับ Android 5.1.1

- **minSdkVersion**: 22 (Android 5.1.1)
- **targetSdkVersion**: 33
- **Permissions**: INTERNET, ACCESS_NETWORK_STATE
- **usesCleartextTraffic**: true (รองรับ HTTP/HTTPS)

## การปรับแต่ง

หากต้องการเปลี่ยน URL สามารถแก้ไขในไฟล์ `lib/main.dart` ที่บรรทัด:
```dart
..loadRequest(Uri.parse('https://sp.bbbb.com.la/shop/6864d7d2f32c2508f58eb7e8'));
```

## หมายเหตุ
- แอปนี้รองรับ Android 5.1.1 (API Level 22) ขึ้นไป
- ทดสอบบนเครื่อง I80 ก่อนใช้งานจริง
- ตรวจสอบว่าเครื่อง I80 สามารถเชื่อมต่ออินเทอร์เน็ตได้
