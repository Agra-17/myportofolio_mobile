# Project Portofolio Mobile
[![CI](https://github.com/Agra-17/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/Agra-17/myportofolio_mobile/actions/workflows/main.yaml)

Name: Muh. Agra Putra Davyza Chaniago  
NPM: 2506624833  
Class: PBP B

## About Project

Projek ini dibuat sebagai aplikasi portofolio mobile saya menggunakan Flutter dan bahasa Dart. Tujuan dari projek ini adalah untuk mempelajari pengembangan aplikasi multiplatform, penyusunan tampilan menggunakan widget, serta penggunaan Git untuk menyimpan progres secara bertahap. Pada projek ini akan berfokus pada implementasi bahasa dart untuk membuat aplikasinya
## Local Setup

### 1. Prepare Flutter

Pastikan Flutter SDK sudah terpasang dan folder `flutter/bin` sudah ditambahkan ke PATH. Untuk menjalankan aplikasi melalui web, siapkan Google Chrome. Dart SDK sudah tersedia bersama Flutter sehingga tidak perlu diinstal secara terpisah.

Periksa lingkungan pengembangan dengan:

```bash
flutter --version
flutter doctor
flutter devices
```

### 2. Clone the repository

```bash
git clone https://github.com/Agra-17/myportofolio_mobile.git
cd myportofolio_mobile
```

### 3. Install dependencies & generate code

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

File `*.g.dart` (hasil generate `json_serializable`) tidak di-commit ke Git, sehingga perintah `build_runner` di atas wajib dijalankan setelah clone. Jalankan ulang perintah ini setiap kali ada perubahan pada file di folder `lib/models/`.

### 4. Run the application

Aplikasi ini terhubung ke backend Django REST Framework dari website portofolio saya:

- Repositori backend: https://github.com/Agra-17/myportofolio
- API yang telah di-deploy: https://muh-agra-myportofolio.pws.cs.ui.ac.id

URL backend diatur melalui `--dart-define=API_BASE_URL=...`. Jika tidak diisi, aplikasi memakai `http://10.0.2.2:8000` (alamat komputer lokal dari emulator Android).

```bash
# Terhadap backend yang sudah di-deploy
flutter run -d chrome --dart-define=API_BASE_URL=https://muh-agra-myportofolio.pws.cs.ui.ac.id

# Chrome + Django lokal (jalankan `python manage.py runserver` di repositori backend terlebih dahulu)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

# Emulator Android + Django lokal (memakai default http://10.0.2.2:8000)
flutter run
```

Daftar experience dapat dilihat tanpa login. Untuk menambah experience baru, login menggunakan akun superuser Django.

### 5. Check code quality

```bash
flutter analyze
```

Target pemeriksaan adalah `No issues found!`. Perintah di atas merupakan langkah verifikasi, bukan pernyataan bahwa pemeriksaan terakhir sudah berhasil.

## Project Structure

```text
myportofolio_mobile/
├── .github/
│   └── workflows/
│       └── main.yaml                         # Pipeline CI (build) dan CD (build_apk)
├── android/                                  # Konfigurasi platform Android (Gradle, izin internet)
├── ios/ · linux/ · macos/ · web/ · windows/  # Konfigurasi platform lain
├── lib/
│   ├── main.dart                             # Titik masuk, MultiProvider (ApiClient & AuthState)
│   ├── config.dart                           # API_BASE_URL lewat --dart-define
│   ├── models/
│   │   ├── achievement.dart                  # Model Achievement (json_serializable)
│   │   └── experience.dart                   # Model Experience (json_serializable)
│   ├── services/
│   │   ├── api_client.dart                   # Request HTTP ke Django REST API + ApiException
│   │   └── auth_state.dart                   # Menyimpan token login (ChangeNotifier)
│   ├── screens/
│   │   ├── menu.dart                         # Halaman utama, kartu identitas, dan menu
│   │   ├── login_screen.dart                 # Halaman login untuk mendapatkan token
│   │   ├── achievement_list_screen.dart      # Daftar achievement (FutureBuilder)
│   │   ├── achievement_detail_screen.dart    # Detail achievement
│   │   ├── achievement_form_screen.dart      # Form Tambah Achievement (POST ke API)
│   │   ├── experience_list_screen.dart       # Daftar experience (FutureBuilder + pull-to-refresh)
│   │   ├── experience_detail_screen.dart     # Detail experience
│   │   └── experience_form.dart              # Form Tambah Pengalaman (POST ke API)
│   └── widgets/
│       ├── auth_guard.dart                   # ensureLoggedIn(): buka login bila belum login
│       ├── left_drawer.dart                  # Menu navigasi samping
│       └── project_card.dart                 # Kartu aksi di halaman utama
├── test/
│   ├── api_client_test.dart                  # Unit test ApiClient Experience (GET, POST, 401)
│   └── widget_test.dart                      # Pengujian widget menu, daftar, dan alur login
├── .gitignore                                # Mengabaikan build/ dan file *.g.dart
├── analysis_options.yaml                     # Aturan lint untuk flutter analyze
├── pubspec.yaml                              # Konfigurasi dan dependensi proyek
└── README.md                                 # Dokumentasi dan jawaban refleksi
```

Catatan: file `*.g.dart` di folder `models/` dibuat otomatis dengan `dart run build_runner build --delete-conflicting-outputs` dan tidak di-commit ke Git.

### Tugas 7

#### 1. Apa yang dimaksud dengan widget tree dan bagaimana hubungan parent-child bekerja?

Widget tree adalah susunan widget dalam interface penggunga (UI) yang paling sering/umum diasosiasikan/digunakan dengan framework Flutter. Bentuknya menyerupai pohon karena suatu widget dapat memiliki widget lain di dalamnya. Hubungan parent-child terjadi ketika sebuah widget memuat widget lain di dalamnya. Widget yang membungkus disebut parent, sedangkan widget di dalamnya disebut child. Parent memberikan batasan ukuran kepada child, kemudian child menentukan ukurannya di dalam batasan tersebut. Pada contoh implementasi di code saya ada di implementasi Row (children : [InfoCard]), disini yang sebagai parent adalah Row dan Childnya adalah InfoCard.    


#### 2. Widget apa saja yang digunakan dan apa fungsinya?

Berikut widget yang digunakan secara langsung dalam kode aplikasi saya:

| Widget | Fungsi dalam aplikasi saya |
| --- | --- |
| `MyApp` | Membungkus konfigurasi utama aplikasi. |
| `MaterialApp` | Mengatur judul, tema, dan halaman awal aplikasi. |
| `MyHomePage` | Menyusun halaman utama portofolio. |
| `Scaffold` | Menyediakan kerangka halaman berupa `AppBar` dan `body`. |
| `AppBar` | Menampilkan bagian atas halaman dengan judul “MyPortfolio”. |
| `Text` | Menampilkan judul, identitas, pesan sambutan, nama menu, dan isi `SnackBar`. |
| `Padding` | Memberi jarak di sekitar widget. |
| `Column` | Menyusun widget dari atas ke bawah. |
| `Row` | Menyusun tiga kartu identitas secara mendatar. |
| `SizedBox` | Memberi jarak kosong antarelemen. |
| `Center` | Menempatkan child di tengah ruang yang tersedia. |
| `GridView.count` | Menyusun kartu menu dalam kisi tiga kolom. |
| `InfoCard` | Menampilkan satu informasi identitas, seperti NPM. |
| `Card` | Memberi tampilan kartu dan bayangan pada informasi identitas. |
| `Container` | Mengatur ukuran dan jarak di dalam kartu. |
| `ItemCard` | Menampilkan satu menu yang dapat diketuk. |
| `Material` | Memberi warna dan permukaan Material pada kartu menu. |
| `InkWell` | Mendeteksi ketukan dan memberikan efek sentuhan. |
| `Icon` | Menampilkan ikon pada kartu menu. |
| `SnackBar` | Menampilkan pesan sementara setelah menu diketuk. |  

#### 3. Apa fungsi MaterialApp dan mengapa umumnya digunakan sebagai root widget?

MaterialApp berfungsi sebagai pusat pengaturan konfigurasi utama aplikasi. Untuk Flow eksekusinya seperti ini runApp -> MyApp -> MaterialApp -> MyHomePage. MaterialApp seringkali diletakkan dii root karena bagian ini menyediakan pengaturan yang dipakai oleh banyak widget di bawahnya seperti tema, navigasi, dan halaman awal. Dengan begitu, pengaturan tema dan navigasi tidak perlu dibuat ulang pada setiap halaman.


#### 4. Apa perbedaan StatelessWidget dan StatefulWidget, serta kapan menggunakannya?

StatelessWidget adalah widget yang tidak menyimpan keadaan yang berubah di dalam dirinya sendiri. Widget ini hanya sekedar menerima data lalu menampilkannya. Sedangkan StatefulWidget adalah widget yang memiliki keadaan yang bisa berubah selama aplikasi digunakan. Widget ini ketika ada perubahan yang terjadi maka tampilannya bisa diperbaharui. Untuk lebih simplenya bisa menggunakan kata kunci state yang berarti nilai atau kondisi yang perlu diingat oleh suatu widget. Jadi Statelesswidget akan bagus ketika widget tersebut tidak perlu menyimpan data yang berubah di dalam dirinya sendiri. Disisi lain untuk StatefulWidget bagus digunakan ketika widget perlu menyimpan kondisi yang berubah selama digunakan. Perlu diingat juga StatelessWidget tetap bisa dibangun ulang ketika konfigurasi dari parent atau informasi lingkungan yang digunakannya berubah.  

#### 5. Apa itu BuildContext dan bagaimana penggunaannya dalam metode build?

BuildContext adalah objek yang mewakili posisi sebuah widget dalam widget tree. Sederhananya BuildContext ini digunakan untuk menunjukkan posisi sebuah widget di dalam sebuah widget tree. Dalam metode build urutan/alur penggunaannya adalah flutter memanggil build dan memberikan context milik widget tersebut (sebagai parameternya). Lalu build akan mengembalikan widget yang tampilannya mengikuti/memakai informasi yang telah diterapkan di fungsi tersebut. Maka dari itu penggunaan context di dalam build adalah sebagai acuan posisi saat widget membutuhkan informasi dari lingkungan di sekitarnya.


#### 6. Apa perbedaan hot reload, hot restart, dan full restart?

Hot reload memasukkan perubahan kode ke aplikasi yang sedang berjalan dan membangun ulang widget tree sambil mempertahankan state aplikasi. Fitur ini cocok untuk mencoba perubahan tampilan seperti teks, padding, dan warna.   

Hot restart memulai ulang aplikasi Flutter dengan kode terbaru dan menghapus state sebelumnya. Proses inisialisasi aplikasi dijalankan kembali. Hal ini biasanya digunakna ketika perubahan harus menjalankan ulang main() atau initState(), atau ketika perubahan struktur tipe tertentu yang tidak didukung hot reload.

Full restart dilakukan dengan menghentikan aplikasi lalu menjalankannya kembali. Proses ini diperlukan ketika terdapat perubahan kode native seperti Kotlin, Java, Swift, atau Objective-C, serta konfigurasi build tertentu.  

Untuk simplenya : hot reload : perbarui, hot restart : memulai ulang flutter, full restart : tutup dan jalankan kembali.


### Tugas 8

#### 1. Jelaskan perbedaan antara Navigator.push(), Navigator.pushReplacement(), dan Navigator.pop(). Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.  
Untuk ini kita bisa ibaratkan sebagai tumpukan biasa. Untuk Navigator.push() ini berfungsi untuk menambahkan kartu baru di atas home. Untuk Navigator.pushReplacement() ini berfungsi untuk mengganti kartu paling atas, contoh pada implementasi saat pengguna memilih home dari drawer di halaman form aplikasi akan mengganti halaman aktif dengan halaman home. Untuk Navigator.pop() ini berguna untuk  mengambil kartu yang paling atas, contoh implementasi nya saat dialog ringkasan terbuka, urutannya Home → Form → Dialog. Menekan OK menutup dialog, sehingga form terlihat lagi.  
Kartu aksi memakai Navigator.push()Saat kartu Tambah Pengalaman ditekan, Navigator.push() membuka ExperienceFormPage di atas halaman Home. Urutannya menjadi Home → Form. Karena Home masih ada di bawah, tombol Back menutup form dan menampilkan Home sebelumnya.sedangkan opsi Home di drawer memakai Navigator.pushReplacement(). Saat opsi Home di drawer dipilih dari halaman form, Navigator.pushReplacement() mengganti halaman form yang sedang aktif dengan MyHomePage. Jadi, pengguna langsung melihat halaman utama dan form yang tadi aktif dikeluarkan dari riwayat navigasi.  

#### 2. Bagaimana susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.  
Mudahnya Scaffold seperti kerangka halaman. AppBar menempati bagian atas untuk memberi tahu pengguna halaman apa yang sedang dibuka. Drawer menyediakan menu samping. Di dalam kerangka yang sama, Home punya isi berupa kartu, sedangkan Tambah Pengalaman punya isi berupa form. Pada implementasi saya halaman Home dan Tambah Pengalaman sama-sama menggunakan Scaffold sebagai kerangka halaman. AppBar menampilkan judul supaya pengguna tahu halaman yang sedang dibuka. Kedua halaman juga memakai widget LeftDrawer yang sama, sehingga pilihan navigasi seperti Home dan Tambah Pengalaman tersedia di keduanya.  

Untuk contoh penggunaan tema ada pada warna latar AppBar. Baik Home maupun Tambah Pengalaman mengambil warna dari Theme.of(context).colorScheme.primary. Karena keduanya memakai warna utama dari tema aplikasi, jika warna utama tema diubah, kedua AppBar akan ikut menyesuaikan.  

#### 3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.  
Waktu membuat form Tambah Pengalaman, saya mengikuti enam kolom yang sudah ada di website portofolio saya. Saya memakai Column supaya pengguna bisa mengisi form secara berurutan, mulai dari Nama Experience sampai Tanggal Selesai. Saya juga memakai Padding agar kolom punya jarak satu sama lain dan isi form tidak terlalu mepet ke tepi layar.

Setelah kolom URL gambar dan kedua tanggal ditambahkan, isi form jadi lebih panjang. Karena itu, saya memakai SingleChildScrollView agar seluruh form bisa digulir. Contohnya, saat pengguna mengetik deskripsi dan keyboard muncul, ia masih bisa menggulir ke bawah untuk memilih tanggal atau menekan tombol Simpan.  

#### 4. Apa peran GlobalKey<FormState>, validator, dan validate() saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.  
GlobalKey adalah tanda pengenal unik yang bisa digunakan untuk mengakses widget dan state-nya. Di aplikasi saya, _formKey bertipe GlobalKey<FormState> dan dipasang pada form Tambah Pengalaman. Saat tombol Simpan ditekan, saya mengakses FormState lewat _formKey.currentState lalu memanggil validate(). Fungsi ini menjalankan validator pada setiap kolom yang punya aturan validasi. Jika suatu validator mengembalikan pesan kesalahan, pesan itu muncul pada kolom terkait. Dialog ringkasan baru tampil setelah semua kolom lolos pemeriksaan.

Contohnya, kolom URL Gambar Experience boleh dikosongkan. Kalau pengguna memasukkan gambar.jpg, validator menolaknya karena isian tersebut belum memiliki http:// atau https:// dan nama host. TextInputType.url memudahkan pengguna mengetik URL dengan menyesuaikan keyboard. Karena pengguna masih bisa mengetik atau menempelkan teks seperti gambar.jpg, saya tetap memeriksa formatnya lewat validator.

### Tugas 9

#### 1. Mengapa kita menggunakan @JsonSerializable(fieldRename: FieldRename.snake) dan @JsonKey(includeToJson: false) alih-alih mengirim objek Map<String, dynamic> mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.  
FieldRename.snake digunakan untuk menyesuaikan penamaan camelCase di Dart dengan snake_case di Django. Dengan anotasi ini, field startedAt dan endedAt pada model Experience saya otomatis dipetakan menjadi started_at dan ended_at di file experience.g.dart yang dihasilkan build_runner, sehingga saya tidak perlu menulis nama key secara manual. Sementara itu, includeToJson: false saya pasang pada id (UUID dari Django) dan field read-only yang nilainya dihitung server, yaitu categoryDisplay, thumbnailUrl, isOngoing, dan starCount. Field tersebut tetap dibaca oleh fromJson saat GET, tetapi tidak ada di toJson, sehingga yang dikirim saat POST hanya title, description, category, thumbnail, started_at, dan ended_at.

Pendekatan ini lebih aman dibandingkan Map mentah karena widget cukup membuat objek Experience, dan nama key ditentukan oleh kode hasil generate, bukan diketik ulang di setiap tempat. Contoh bug yang dicegah: jika di Map key started_at keliru ditulis start_date, Django akan mengabaikannya dan tetap mengembalikan 201 Created, sehingga data terlihat tersimpan padahal tanggalnya kosong. Bug lain yang dicegah di model saya ada pada tanggal. Form saya menghasilkan nilai bertipe DateTime dari date picker, dan jika DateTime itu dimasukkan langsung ke Map lalu di-jsonEncode, aplikasi akan error karena DateTime tidak bisa diubah ke JSON. Dengan json_serializable, toJson otomatis mengubahnya menjadi string ISO 8601 (toIso8601String) yang bisa dibaca DateTimeField Django.

#### 2. Mengapa Future yang diteruskan ke FutureBuilder harus diinisialisasi di dalam initState() alih-alih langsung di dalam build(), dan mengapa ApiClient sebaiknya melempar ApiException daripada mengembalikan null pada respons HTTP non-2xx?
Future perlu diinisialisasi di initState() karena build() dapat dipanggil berulang kali, misalnya saat setState dipanggil atau layar diputar. Jika getExperiences() dipanggil di build(), setiap rebuild akan mengirim request baru sehingga halaman terus menampilkan loading. Sebaliknya, initState() hanya dijalankan sekali. Pada ExperienceListScreen saya, Future disimpan di _experiencesFuture, dan request baru hanya dikirim lewat _reload() saat pengguna menekan Retry atau melakukan pull-to-refresh.

ApiClient sebaiknya melempar ApiException karena null tidak menjelaskan penyebab kesalahan, sehingga layar tidak bisa membedakan data kosong, token tidak valid, atau server error. ApiException membawa kode status, sehingga tiap kesalahan bisa ditangani berbeda. Pada form Tambah Pengalaman saya, status 401 menghapus sesi dan mengarahkan pengguna ke halaman login, sedangkan kesalahan lain ditampilkan lewat SnackBar beserta kode statusnya. Pada halaman daftar, exception membuat FutureBuilder menampilkan pesan error dan tombol Retry.

#### 3. Bandingkan SessionAuthentication milik Django (dari Tutorial 04/07) dengan TokenAuthentication milik DRF (dari Tutorial 10). Mengapa myportfolio_mobile menggunakan TokenAuthentication sementara SessionAuthentication tetap diaktifkan pada backend Django?  
SessionAuthentication menyimpan sesi login di server, lalu browser menyimpan cookie sessionid yang terkirim otomatis pada setiap request. Karena terkirim otomatis, request seperti POST memerlukan token CSRF untuk mencegah penyalahgunaan dari website lain. TokenAuthentication memakai token dari endpoint /api/v1/auth/token/ yang dikirim manual lewat header Authorization: Token <key>, sehingga CSRF tidak diperlukan.

Aplikasi Flutter saya menggunakan TokenAuthentication karena package http tidak mengelola cookie dan CSRF seperti browser. Token disimpan di AuthState lalu ditambahkan ke header request yang membutuhkan autentikasi, seperti createExperience. Jika pengguna belum login, ensureLoggedIn() akan membuka LoginScreen terlebih dahulu. SessionAuthentication tetap diaktifkan karena website portofolio dan Django Admin masih diakses lewat browser dengan login berbasis sesi. TokenAuthentication diletakkan di urutan pertama agar request tanpa kredensial yang valid mendapat status 401, sehingga aplikasi tahu pengguna perlu login kembali.

#### 4. Jelaskan peran job build (very_good_workflows) dan build_apk dalam pipeline .github/workflows/main.yaml milikmu (termasuk pemeriksaan apa saja yang dijalankan very_good_workflows di balik layar). Mengapa berkas *.g.dart dimasukkan ke .gitignore meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?  
Job build adalah tahap Continuous Integration yang berjalan setiap ada pull request atau push ke main. Job ini memakai very_good_workflows yang menjalankan flutter pub get, build_runner, dart format, flutter analyze, serta flutter test dengan pengecekan coverage (file *.g.dart dikecualikan lewat coverage_excludes). Jika salah satu pemeriksaan gagal, job dinyatakan gagal. Job build_apk adalah tahap Continuous Delivery yang hanya berjalan setelah build berhasil (needs: build). Job ini membangun APK release dengan API_BASE_URL dari GitHub variable, lalu mengunggahnya sebagai artefak app-release-apk. Pada tugas ini, build_apk saya sempat gagal karena versi Android Gradle Plugin terlalu rendah untuk Flutter di server CI, padahal di laptop saya berjalan normal. Jadi, CI membantu menemukan masalah yang tidak terlihat saat pengujian lokal.

File *.g.dart dimasukkan ke .gitignore karena merupakan hasil generate, bukan kode yang ditulis manual. Jika di-commit, file tersebut bisa tidak sesuai dengan model ketika model diubah tetapi build_runner lupa dijalankan. CI tetap bisa menganalisis dan membangun aplikasi karena kedua job selalu menjalankan build_runner terlebih dahulu.

### AI Disclosure

Saya menggunakan LLM/AI dalam pengerjaan tugas ini. Penggunaan AI/LLM saya antara lain untuk : Memahami maksud dari tugas yang diberikan, Penentuan/pembuatan alur pengerjaan tugas yang teratur, membuat pengaturan dan penamaan pada commit disiplin, serta untuk memabntu melakukan fixing bug yang terjadi ketika melakukan implementasi. Saya meminta AI untuk memastikan juga apakah perubahan atau pengerjaan yang telah saya lakukan pada tugas ini sudah sesuai denga perintah tugas atau belum (untuk acuan panduannya saya pakai tutorial dan juga BRP yang telah di sediakan). Saya juga memanfaatkan beberapa dokumentasi framework dan beberapa platform lain seperti ppt, tutorial, dan video youtube. Penggunaan AI ini lebih saya gunakan untuk membantu saya dalam hal diskusi mengenai tugas yang diberikan dan juga untuk memperdalam materi/implementasi yang sekiranya saya belum memahaminya.

AI assistance reference: [https://claude.ai/share/f34d6abc-1c2b-4a3c-985d-9d3ef1a544bc] AI Tools : github copilot chat, Claude  

### References

- Tutorial 09 : Basic Flutter (https://pbp.cs.ui.ac.id/en/tutorial/tutorial-9.html)
- Dokumentasi Flutter : (https://docs.flutter.dev/) dan (https://api.flutter.dev/)
- Dokumentasi json_serializable : (https://pub.dev/packages/json_serializable)
- Dokumentasi Django REST Framework Authentication : (https://www.django-rest-framework.org/api-guide/authentication/)

### Progress Mingguan

Pada minggu ini, progres saya berfokus pada dasar flutter seperti penyesuaian halaman utama menjadi portofolio pribadi. Saya menampilkan nama, NPM, dan kelas PBP, lalu memberikan warna berbeda pada tombol Lihat Proyek, Tambah Proyek, dan Logout. Warna kartu yang saya terapkan sengaja mengikuti tone warna portofolio website saya. Setiap tombol menampilkan SnackBar sesuai nama tombol yang ditekan. Saya juga mempelajari hubungan widget dalam widget tree, penggunaan BuildContext, serta perbedaan hot reload dan hot restart. (Minggu pertama Flutter)

Pada minggu ini, progres saya berfokus pada pembuatan model baru yaitu experience (fokus pada pembuatan form dan penampilan ringkasan setelah mengisi formnya). Saya menambahkan fitur Tambah Pengalaman ke aplikasi flutter portofolio saya. Form bisa dibuka dari kartu di Home dan dari drawer. Saya menyesuaikan enam kolomnya dengan form di website portofolio saya, termasuk dropdown kategori, URL gambar, serta pemilih tanggal mulai dan selesai. Saya juga menambahkan validasi untuk isian wajib, URL, dan urutan tanggal. Setelah semua isian valid, tombol Simpan menampilkan ringkasannya dalam dialog. (Minggu kedua flutter)

Pada minggu ini, progres saya berfokus pada menghubungkan aplikasi Flutter dengan Django REST API dari website portofolio saya. Saya membuat model Experience dengan json_serializable, halaman daftar dan detail experience dengan FutureBuilder, serta menghubungkan form Tambah Pengalaman ke API menggunakan token login. Saya juga menambahkan pipeline GitHub Actions untuk CI dan build APK, termasuk memperbaiki build yang gagal karena versi Android Gradle Plugin terlalu rendah. (Minggu ketiga flutter)
