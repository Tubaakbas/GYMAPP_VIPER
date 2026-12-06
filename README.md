# GYMAPP_VIPER

Swift ve SwiftUI kullanılarak **VIPER (View–Interactor–Presenter–Entity–Router)** mimarisiyle geliştirilmiş, yapay zekâ destekli gerçek zamanlı poz kestirimi (*Pose Estimation*) ve yerleşik donanım telemetrisi içeren çok rollü iOS spor salonu yönetim uygulamasıdır.

Bu depo, yüksek lisans tezi kapsamında **MVVM** ve **VIPER** yazılım mimarilerinin statik kod metrikleri ve çalışma zamanı (dinamik) performans açısından karşılaştırılması amacıyla geliştirilen iki eşdeğer uygulamadan **VIPER** sürümünü içermektedir. Adil bir kıyaslama sağlamak adına tüm kullanıcı rolleri, işlevsel akışlar ve telemetri modülü `GYMAPP_MVVM` ile birebir aynı gereksinimlerle geliştirilmiştir.

## Temel Özellikler

* **Rol Tabanlı Kullanıcı Yönetimi (Firebase Auth & Cloud Firestore):**
  * **Admin:** Eğitmen ve öğrenci hesaplarının oluşturulması ve kullanıcı listelerinin yönetimi.
  * **Eğitmen:** Ders oluşturma ve derslere kayıtlı öğrencilerin yönetimi.
  * **Öğrenci:** Derslere katılma/ayrılma, ödeme işlemleri ve yapay zekâ destekli gerçek zamanlı egzersiz takibi.
* **Gerçek Zamanlı Yapay Zekâ Poz Kestirimi:**
  * Apple **Vision Framework** (`VNDetectHumanBodyPoseRequest`) ve **AVFoundation** kullanılarak kamera akışı üzerinden vücut eklem noktalarının 60 FPS hedefiyle takip edilmesi.
  * Yapay zekâ çıkarım yükünün **Apple Neural Engine (ANE)** üzerine devredilerek fiziksel iPhone cihazı üzerinde test edilmesi.
* **Yerleşik Performans Telemetrisi (`PerformanceManager`):**
  * **CPU (%):** Mach çekirdek API (`task_threads`, `THREAD_BASIC_INFO`) üzerinden iş parçacığı bazlı işlemci kullanımı.
  * **Raw RAM & Net RAM (MB):** `task_vm_info` (`phys_footprint`) üzerinden toplam bellek ayak izi ve başlangıç taban belleğine göre net bellek artışı.
  * **FPS:** `CADisplayLink` ile ekran yenileme döngüsüne senkron kare hızı ölçümü.
  * **Termal Durum:** `ProcessInfo.processInfo.thermalState` takibi.
  * **Örnekleme Modları:** `.micro` (0,25 sn) ve `.macro` (1,0 sn) modları ile `.csv` dışa aktarım desteği.

## Mimari Yapı (VIPER)

Uygulama, Tek Sorumluluk Prensibi (*Single Responsibility Principle*) ve protokol tabanlı gevşek bağlılık (*loose coupling*) esas alınarak modüler VIPER katmanlarına ayrılmıştır:

* **View:** Yalnızca arayüzü çizen ve kullanıcı aksiyonlarını Presenter'a ileten SwiftUI görünümleri.
* **Interactor:** İş kurallarını, Firebase veri erişimini ve poz kestirimi işlemlerini yürüten katman.
* **Presenter:** Interactor'dan gelen verileri arayüz için hazırlayan ve View ile Interactor arasındaki iletişimi yöneten katman.
* **Entity:** Temel veri modelleri.
* **Router:** Modüller arası geçişleri ve bağımlılıkların (*module assembly*) oluşturulmasını yöneten katman.

```text
GYMAPP_VIPER/
├── App/                  # Uygulama giriş noktası ve Firebase başlatma
├── Entities/             # Kullanıcı, ders ve performans veri modelleri
├── Modules/              # Her ekran için View, Interactor, Presenter, Router ve Protocols
│   ├── Auth/
│   ├── Admin/
│   ├── Trainer/
│   ├── Student/
│   └── PoseEstimation/
└── Common/
    └── Performance/
        └── ExportManager.swift
        └── LaunchPerformanceManager.swift
        └── PerformanceLog.swift
        └── PerformanceManager.swift
```

## Kullanılan Teknolojiler

* **Dil ve Arayüz:** Swift, SwiftUI
* **Yapay Zekâ ve Görüntü İşleme:** Apple Vision Framework (`VNDetectHumanBodyPoseRequest`), AVFoundation
* **Arka Uç (Backend):** Firebase Authentication, Cloud Firestore
* **Telemetri:** Darwin / Mach API, QuartzCore (`CADisplayLink`)
* **Geliştirme Ortamı:** macOS, Xcode (fiziksel iPhone cihazı üzerinde test edilmiştir)

## Kurulum ve Çalıştırma

1. Depoyu klonlayın:
   ```bash
   git clone [https://github.com/KULLANICI_ADIN/GYMAPP_VIPER.git](https://github.com/Tubaakbas/GYMAPP_VIPER.git)
   cd GYMAPP_VIPER
   ```
2. Güvenlik ve veri gizliliği nedeniyle `GoogleService-Info.plist` dosyası depoda yer almamaktadır. Kendi Firebase projenizden indirdiğiniz `GoogleService-Info.plist` dosyasını Xcode projesi kök dizinine ekleyin.
3. `.xcodeproj` (veya `.xcworkspace`) dosyasını Xcode ile açın ve Swift Package Manager bağımlılıklarının yüklenmesini bekleyin.
4. Apple Neural Engine (ANE) ve kamera akışının doğru çalışabilmesi için uygulamayı **simülatör yerine fiziksel bir iPhone cihazında** derleyip çalıştırın.

## İlgili Depolar

* **MVVM Sürümü:** [GYMAPP_MVVM](https://github.com/Tubaakbas/GYMAPP_MVVM)
