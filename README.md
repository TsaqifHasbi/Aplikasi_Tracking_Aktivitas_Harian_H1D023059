# Daily Activity Tracker

Aplikasi Flutter untuk melacak dan menganalisis aktivitas harian dengan arsitektur **Clean Architecture** dan state management **Provider**.

## 📱 Fitur Utama

### 1. Tambah Aktivitas

- Input nama aktivitas dengan kategori
- Kategori tersedia: Olahraga, Membaca, Belajar, Berdoa, Bekerja, Istirahat, Hobi, Lainnya
- Tampilan yang intuitif dengan color coding per kategori

### 2. Timer Aktivitas

- **START**: Mulai timer untuk aktivitas baru
- **PAUSE**: Jeda timer sementara
- **RESUME**: Lanjutkan timer yang dijeda
- **STOP**: Selesaikan aktivitas dan simpan durasi
- Status timer real-time (Idle/Running/Paused/Finished)

### 3. Data Harian & Riwayat

- Daftar aktivitas yang diselesaikan hari ini
- Riwayat berdasarkan tanggal (dengan date picker)
- Total durasi setiap aktivitas
- Navigasi mudah antar tanggal

### 4. Grafik Aktivitas

- **Bar Chart Mingguan**: Total durasi per hari selama 7 hari terakhir
- **Pie Chart Kategori**: Distribusi waktu per kategori
- **Detail Breakdown**: Progress bar untuk setiap kategori

---

## 🏗️ Arsitektur Clean Architecture

```
lib/
├── core/                          # Layer Core
│   ├── constants/
│   │   ├── app_constants.dart     # Konstanta aplikasi
│   │   └── app_colors.dart        # Definisi warna
│   └── theme/
│       └── app_theme.dart         # Konfigurasi tema
│
├── data/                          # Layer Data
│   ├── datasources/
│   │   ├── database_helper.dart   # SQLite database helper
│   │   └── activity_local_datasource.dart  # Operasi CRUD lokal
│   ├── models/
│   │   └── activity_model.dart    # Model dengan konversi Map
│   └── repositories/
│       └── activity_repository_impl.dart  # Implementasi repository
│
├── domain/                        # Layer Domain
│   ├── entities/
│   │   └── activity.dart          # Entity aktivitas
│   ├── repositories/
│   │   └── activity_repository.dart  # Interface repository
│   └── usecases/
│       └── activity_usecases.dart  # Business logic use cases
│
├── presentation/                  # Layer Presentation
│   ├── pages/
│   │   ├── main_navigation_page.dart  # Bottom navigation
│   │   ├── home_page.dart         # Halaman utama + timer
│   │   ├── history_page.dart      # Halaman riwayat
│   │   └── statistics_page.dart   # Halaman grafik
│   └── providers/
│       └── activity_provider.dart  # State management
│
├── utils/                         # Utilities
│   ├── date_utils.dart            # Helper tanggal & waktu
│   └── timer_utils.dart           # Timer status enum
│
├── widgets/                       # Reusable Widgets
│   ├── timer_display_widget.dart  # Tampilan timer
│   ├── activity_card_widget.dart  # Card aktivitas
│   ├── add_activity_dialog.dart   # Dialog tambah aktivitas
│   ├── weekly_bar_chart_widget.dart    # Bar chart mingguan
│   └── category_pie_chart_widget.dart  # Pie chart kategori
│
└── main.dart                      # Entry point + DI setup
```

---

## 🔄 Alur Kerja Aplikasi

### Flow Arsitektur

```
┌─────────────────────────────────────────────────────────────────┐
│                       PRESENTATION LAYER                        │
│  ┌──────────────┐    ┌──────────────────┐    ┌──────────────┐  │
│  │    Pages     │◄───│    Provider      │───►│   Widgets    │  │
│  │  (UI/Views)  │    │ (State Manager)  │    │ (Components) │  │
│  └──────────────┘    └────────┬─────────┘    └──────────────┘  │
│                               │                                 │
└───────────────────────────────┼─────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                         DOMAIN LAYER                            │
│  ┌──────────────┐    ┌──────────────────┐    ┌──────────────┐  │
│  │   Entities   │    │    Use Cases     │◄───│  Repository  │  │
│  │ (Data Model) │    │ (Business Logic) │    │  (Interface) │  │
│  └──────────────┘    └────────┬─────────┘    └──────────────┘  │
│                               │                                 │
└───────────────────────────────┼─────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                          DATA LAYER                             │
│  ┌──────────────┐    ┌──────────────────┐    ┌──────────────┐  │
│  │    Models    │◄───│   Repository     │◄───│  DataSource  │  │
│  │ (DTO/Mapper) │    │   (Implement)    │    │   (SQLite)   │  │
│  └──────────────┘    └──────────────────┘    └──────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### Alur Timer Aktivitas

```
1. User tap "Mulai Aktivitas"
         │
         ▼
2. Dialog input nama + kategori
         │
         ▼
3. AddActivityUseCase → Repository → DataSource
         │ (Simpan ke SQLite)
         ▼
4. Timer dimulai (Provider.startNewActivity)
         │
         ▼
5. Timer berjalan (1 detik increment)
         │
   ┌─────┴─────┐
   │           │
   ▼           ▼
PAUSE       STOP
   │           │
   ▼           ▼
RESUME    CompleteActivityUseCase
   │           │ (Update durasi + isCompleted)
   └───────────┘
         │
         ▼
6. Refresh data → tampilkan di UI
```

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2 # State Management
  sqflite: ^2.3.3+1 # Local Database
  path: ^1.9.0 # Path utilities
  fl_chart: ^0.69.0 # Charts library
  intl: ^0.19.0 # Date formatting
  uuid: ^4.5.1 # Unique ID generator
```

---

## 🚀 Cara Menjalankan

```bash
# 1. Clone atau masuk ke direktori project
cd aplikasitrackingaktivitasharian_h1d023059

# 2. Install dependencies
flutter pub get

# 3. Jalankan aplikasi
flutter run

# 4. Build APK (opsional)
flutter build apk --release
```

---

## 📝 Penjelasan Layer

### 1. **Core Layer** (`lib/core/`)

Berisi komponen yang bersifat global dan dapat digunakan di seluruh aplikasi:

- Konstanta (nama database, kategori default)
- Definisi warna dan tema
- Tidak bergantung pada layer lain

### 2. **Domain Layer** (`lib/domain/`)

Berisi business logic murni yang tidak bergantung pada framework:

- **Entities**: Representasi objek bisnis (Activity)
- **Repository Interface**: Kontrak untuk akses data
- **Use Cases**: Aksi bisnis spesifik (CRUD, statistik)

### 3. **Data Layer** (`lib/data/`)

Implementasi akses data dan penyimpanan:

- **Models**: Konversi data dari/ke database (Map)
- **DataSource**: Operasi SQLite
- **Repository Implementation**: Implementasi dari domain interface

### 4. **Presentation Layer** (`lib/presentation/`)

Semua yang berkaitan dengan UI:

- **Pages**: Screen/halaman utama
- **Providers**: State management dengan Provider
- **Widgets**: Komponen UI yang dapat digunakan ulang

### 5. **Utils** (`lib/utils/`)

Helper functions yang tidak termasuk dalam layer utama:

- Format tanggal dan durasi
- Enum dan extension untuk timer

---

## 🎨 Halaman Aplikasi

| Halaman        | Deskripsi                            |
| -------------- | ------------------------------------ |
| **Home**       | Timer, aktivitas hari ini, summary   |
| **History**    | Riwayat aktivitas per tanggal        |
| **Statistics** | Grafik bar & pie, statistik mingguan |

---

## 📊 Database Schema

```sql
CREATE TABLE activities (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  duration_in_seconds INTEGER DEFAULT 0,
  start_time INTEGER NOT NULL,
  end_time INTEGER,
  created_at INTEGER NOT NULL,
  is_completed INTEGER DEFAULT 0
);

-- Indexes for faster queries
CREATE INDEX idx_activity_created_at ON activities (created_at);
CREATE INDEX idx_activity_start_time ON activities (start_time);
```

---

## 🔧 Kustomisasi

### Menambah Kategori Baru

Edit file `lib/core/constants/app_constants.dart`:

```dart
static const List<String> defaultCategories = [
  'Olahraga',
  'Membaca',
  // Tambah kategori baru di sini
  'Kategori Baru',
];
```

Dan tambahkan warnanya di `lib/core/constants/app_colors.dart`:

```dart
static const Map<String, Color> categoryColors = {
  // ...existing colors
  'Kategori Baru': Color(0xFF123456),
};
```

---

## 👨‍💻 Dibuat dengan Clean Architecture

Arsitektur ini memungkinkan:

- ✅ **Testable**: Setiap layer dapat diuji secara independen
- ✅ **Maintainable**: Perubahan di satu layer tidak mempengaruhi layer lain
- ✅ **Scalable**: Mudah menambah fitur baru
- ✅ **Decoupled**: Dependency hanya mengarah ke dalam (Domain)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
