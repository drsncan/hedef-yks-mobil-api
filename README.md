# Hedef YKS - Öğrenci Başarı Takip ve Deneme Analiz Platformu

**Hedef YKS**, YKS (TYT & AYT) sınavına hazırlanan öğrencilerin günlük soru çözümlerini, Pomodoro odaklanma oturumlarını, deneme sınavı netlerini, performans grafiklerini ve hatalı sorularını (Kara Kutu) tek bir çatı altında takip etmelerini sağlayan tam kapsamlı (full-stack) bir mobil uygulamadır. Sistem ayrıca yöneticiler için rol tabanlı (RBAC) müfredat ve kazanım yönetim paneli sunar.

---

## Temel Özellikler

### 1. Kimlik Doğrulama ve Rol Tabanlı Yetkilendirme (RBAC)
* **JWT (JSON Web Token)** tabanlı güvenli kullanıcı kaydı ve oturum yönetimi.
* **bcrypt** algoritması ile şifre hashleme.
* Kullanıcı rolüne (`STUDENT` / `ADMIN`) göre otomatik ekran yönlendirmesi ve sunucu tarafında `get_current_user` / `get_current_admin` yetki koruması.

### 2. Çalışma Takibi ve Pomodoro Zamanlayıcısı
* Ders bazlı günlük çözülen soru ve çalışma süresi kayıtları.
* Android yerel bildirim destekli odaklanma (Pomodoro) sayacı ve tamamlanan oturumların veritabanına otomatik kaydı.

### 3. Deneme Sınavı Yönetimi (TYT & AYT)
* **İlişkisel Veritabanı Tasarımı:** `exams` ve `exam_subjects` tabloları arasında bire-çok (1-to-Many) ilişki ve `cascade delete` desteği.
* **4 Yanlış 1 Doğru Net Hesaplayıcısı:** İstemci ve sunucu tarafında $Net = Doğru - (Yanlış / 4)$ formülü ile anlık ders ve toplam net hesaplama.
* **Ders Bazlı Soru Sınırı Doğrulaması:**
    * **TYT (120 Soru):** Türkçe (40), Sosyal Bilimler (20), Matematik (40), Fen Bilimleri (20).
    * **AYT Sayısal (80 Soru):** Matematik (40), Fizik (14), Kimya (13), Biyoloji (13).
* **Filtreleme ve Detay Görünümü:** `Tümü`, `TYT` ve `AYT` filtre çipleri, ortalama net kartları, açılır-kapanır (`ExpansionTile`) ders detayları ve tam CRUD desteği.

### 4. Performans Grafikleri
* **Haftalık Soru Dağılımı (`BarChart`):** `fl_chart` ile son 7 günde günlük çözülen toplam soru sayılarının etkileşimli çubuk grafiği.
* **TYT / AYT Net Artış Eğrisi (`LineChart`):** Geçmiş denemelerin kronolojik sıralamasıyla karşılaştırmalı net gelişim eğrileri, etkileşimli veri baloncukları ve yenileme (pull-to-refresh) desteği.

### 5. Kara Kutu (Hata Defteri)
* **Soru Fotoğrafı Yükleme:** `image_picker` (Galeri / Kamera) ve FastAPI `multipart/form-data` (`UploadFile`) ile sunucuya görsel yükleme.
* **Hata Kök Nedeni Etiketleme ve Filtreleme:** `Bilgi Eksikliği`, `Dikkat Hatası`, `İşlem Hatası`, `Süre Yetişmedi` ve `Yanlış Okuma` kategorilerine göre kayıt ve filtreleme.
* **Dinamik Müfredat Önerileri:** Yöneticinin eklediği müfredat konularının seçili derse göre tıklanabilir hazır etiketler (`ActionChip`) olarak listelenmesi.
* **Görsel Önizleme ve Temizlik:** `InteractiveViewer` ile tam ekran yakınlaştırma; hata kaydı silindiğinde ilgili görselin diskten otomatik olarak silinmesi.

### 6. Yönetici Paneli (Müfredat / Kazanım Yönetimi)
* Yalnızca `ADMIN` rolüne açık TYT/AYT müfredat ve kazanım yönetimi (Ekleme, Güncelleme, Silme, Sınav Türüne Göre Filtreleme).

---

## Teknoloji Yığını

| Katman | Teknolojiler |
| :--- | :--- |
| **Backend** | Python, FastAPI, SQLAlchemy, Pydantic, PostgreSQL, Uvicorn |
| **Güvenlik & Medya** | JWT (`python-jose`), `passlib` (`bcrypt`), `StaticFiles`, `python-multipart` |
| **Mobil Uygulama** | Flutter, Dart, Material 3 |
| **Mobil Paketler** | `dio`, `fl_chart`, `image_picker`, `shared_preferences`, yerel bildirim paketleri |

---

## Proje Dizin Yapısı

```text
hedefyks/
├── api/
│   ├── core/
│   │   ├── config.py          # Ortam değişkenleri ve JWT ayarları
│   │   └── deps.py            # get_current_user ve get_current_admin bağımlılıkları
│   ├── database/
│   │   └── connection.py      # PostgreSQL ve SQLAlchemy oturum yönetimi
│   ├── models/                # Veritabanı tabloları (user, study, exam, mistake, curriculum)
│   ├── schemas/               # Pydantic doğrulama ve yanıt şemaları
│   ├── routers/               # API uç noktaları (auth, study, exam, mistake, curriculum)
│   ├── uploads/               # Yüklenen Kara Kutu soru görselleri (.gitignore ile hariç tutulur)
│   └── main.py                # FastAPI giriş noktası ve statik dosya yapılandırması
└── mobile/
    ├── lib/
    │   ├── core/
    │   │   └── api_client.dart        # Dio HTTP istemcisi ve JWT interceptor
    │   ├── services/                  # Auth, Study, Exam, Mistake, Curriculum servisleri
    │   └── screens/                   # Login, Dashboard, Pomodoro, Exams, Analytics, Mistakes, AdminPanel
    └── pubspec.yaml
```

---

## API Uç Noktaları

| Modül | Metot | Uç Nokta | Yetki | Açıklama |
| :--- | :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/auth/register`, `/auth/login` | Herkese Açık | Kullanıcı kaydı ve JWT token alma |
| **Studies** | `GET`, `POST`, `DELETE` | `/studies/` | Öğrenci / Admin | Günlük soru ve çalışma oturumu kayıtları |
| **Exams** | `GET`, `POST`, `PUT`, `DELETE` | `/exams/` | Öğrenci / Admin | TYT/AYT deneme CRUD ve `exam_type` filtreleme |
| **Mistakes** | `GET`, `POST`, `DELETE` | `/mistakes/` | Öğrenci / Admin | Kara Kutu görsel yükleme ve kök neden filtreleme |
| **Curriculum** | `GET` | `/curriculum/` | Giriş Yapmış | TYT/AYT müfredat konularını listeleme |
| **Curriculum** | `POST`, `PUT`, `DELETE` | `/curriculum/` | Yalnızca Admin | Müfredat / kazanım ekleme, düzenleme ve silme |
| **Media** | `GET` | `/uploads/mistakes/{file}` | Statik | Yüklenen soru fotoğraflarını servis etme |

---

## Kurulum ve Çalıştırma

### 1. Backend (FastAPI)

```bash
cd api
python -m venv venv

# Windows (PowerShell)
.\venv\Scripts\Activate.ps1

pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

* API dokümantasyonu (Swagger UI): `http://127.0.0.1:8000/docs`
* Tablolar, uygulama ilk çalıştırıldığında `Base.metadata.create_all` ile PostgreSQL veritabanında otomatik oluşturulur.

### 2. Mobil Uygulama (Flutter)

```bash
cd mobile
flutter pub get
flutter run
```

* **Android Emülatör için:** `lib/core/api_client.dart` içindeki `baseUrl` değeri `http://10.0.2.2:8000` olmalıdır.
* **Fiziksel Android Cihaz için (USB ile):**
  ```bash
  adb reverse tcp:8000 tcp:8000
  ```
  Ardından `api_client.dart` içindeki `baseUrl` değerini `http://127.0.0.1:8000` olarak ayarlayabilirsiniz.

---

## Haftalık Geliştirme İlerlemesi

| Hafta | Tamamlanan Modül / Kapsam |
| :--- | :--- |
| **1 - 4. Hafta** | Proje mimarisi, PostgreSQL bağlantısı, JWT kimlik doğrulama, rol yönetimi ve öğrenci çalışma takibi (Dashboard). |
| **5. Hafta** | Odaklanma Zamanlayıcısı (Pomodoro), yerel Android bildirimleri ve otomatik API kaydı. |
| **6. Hafta** | İlişkisel Deneme Sınavı Yönetimi, 4Y 1D net hesaplayıcısı, ders bazlı doğrulamalar ve TYT/AYT filtreleme. |
| **7. Hafta** | `fl_chart` ile haftalık soru dağılım çubuk grafiği ve tarihe bağlı TYT/AYT net artış eğrileri. |
| **8. Hafta** | `image_picker` destekli Kara Kutu (Hata Defteri) fotoğraf yükleme sistemi ve Admin Müfredat/Kazanım Paneli. |

---

## Geliştirici

* **Dursun Can Çınar** - Ankara Üniversitesi Bilgisayar Mühendisliği