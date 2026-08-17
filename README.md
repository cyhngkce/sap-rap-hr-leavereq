# SAP RAP — Personel ve İzin Yönetimi

SAP BTP ABAP Environment üzerinde **ABAP RESTful Application Programming Model (RAP)** ile geliştirilmiş personel ve izin talebi yönetimi mini modülü.

Managed business object, draft handling, UUID tabanlı anahtar üretimi, CDS view hiyerarşisi ve OData V4 üzerinden Fiori Elements arayüzü içerir.

**Ortam:** SAP BTP ABAP Environment · ABAP Cloud · OData V4 – UI · Eclipse ADT

---

## İçerik

- [Mimari](#mimari)
- [Nesne Listesi ve Oluşturma Sırası](#nesne-listesi-ve-oluşturma-sırası)
- [İş Kuralları](#i̇ş-kuralları)
- [Kurulum](#kurulum)
- [Test Senaryoları](#test-senaryoları)
- [Öğrenilen Dersler](#öğrenilen-dersler)
- [Bilinen Eksikler](#bilinen-eksikler)

---

## Mimari

```
┌─────────────────────────────────────────────────┐
│  Fiori Elements (Object Page + List Report)     │
└────────────────────┬────────────────────────────┘
                     │ OData V4
┌────────────────────┴────────────────────────────┐
│  Service Binding → ZUI_HR_SERVICE               │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────┐
│  Behavior Layer                                 │
│  ZC_EMPLOYEE_KS.asbdef (managed, draft)         │
│  ZBP_EMPLOYEE_KS (validation + determination)   │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────┐
│  Consumption Views (ZC_) — @UI annotations      │
│  ZC_EMPLOYEE_KS (root)                          │
│    └── composition → ZC_LEAVEREQUEST_KS         │
│  ZC_DEPARTMENT                                  │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────┐
│  Interface Views (ZI_) — hesaplamalar           │
│  ZI_EMPLOYEE_KS ── JOIN ── ZI_LEAVEAGG          │
│  ZI_LEAVEREQUEST_KS · ZI_DEPARTMENT             │
│  ZI_LEAVETYPE_KS                               │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────┐
│  Database Tables (6)                            │
└─────────────────────────────────────────────────┘
```

**Parent–child ilişkisi:** `ZC_EMPLOYEE_KS` root entity, `ZC_LEAVEREQUEST_KS` composition child. Her personelin 0..n izin talebi olabilir.

---

## Nesne Listesi ve Oluşturma Sırası

Sıra **bağımlılık zinciridir**; bozulması activate hatalarının bir numaralı sebebi.

### 1. Veritabanı Tabloları — `01-tables/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 1 | `ZHR_DEPARTMENTKS` | Departman ana tablosu (lookup) |
| 2 | `ZHR_LTYPE_VH_KS` | İzin tipi value help |
| 3 | `ZHR_EMPLOYEE_KS` | Personel ana tablosu (root) |
| 4 | `ZHR_EMPLOYEEKS_D` | Personel draft tablosu |
| 5 | `ZHR_LEAVE_REQ_KS` | İzin talebi tablosu (child) |
| 6 | `ZHR_LEAVE_RQKS_D` | İzin talebi draft tablosu |

### 2. Yardımcı Sınıflar — `02-classes/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 7 | `ZCL_HR_DATA_GEN` | Test verisi üretici (F9 ile çalıştırılır) |
| 8 | `ZCL_HR_DATA_CLEAR` | Tüm tabloları boşaltır (tablo yapısı değişikliği öncesi) |

### 3. Interface View'lar — `03-interface-views/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 9 | `ZI_DEPARTMENT` | Basit projection |
| 10 | `ZI_LEAVETYPE_KS` | Value help view |
| 11 | `ZI_LEAVEAGG` | Personel bazında SUM + GROUP BY |
| 12 | `ZI_LEAVEREQUEST_KS` | Durum metni + criticality hesabı |
| 13 | `ZI_EMPLOYEE_KS` | Projenin kalbi — 2 JOIN, 5 hesaplanan alan |

### 4. Consumption View'lar — `04-consumption-views/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 14 | `ZC_DEPARTMENT` | Readonly liste |
| 15 | `ZC_LEAVEREQUEST_KS` | Child entity, association to parent |
| 16 | `ZC_EMPLOYEE_KS` | Root entity, KPI header, facet hiyerarşisi |

> `ZC_EMPLOYEE_KS` ve `ZC_LEAVEREQUEST_KS` birbirine referans verdiği için **aynı anda aktive edilmelidir** (Ctrl+Shift+F3 → ikisini birden seç).

### 5. Behavior Katmanı — `05-behavior/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 17 | `ZC_EMPLOYEE_KS.asbdef` | managed + strict(2) + with draft |
| 18 | `ZBP_EMPLOYEE_KS` | 5 validation + 4 determination |

### 6. Servis Katmanı — `06-service/`

| # | Nesne | Açıklama |
|---|-------|----------|
| 19 | `ZUI_HR_SERVICE` | Service Definition |
| — | Service Binding | **ADT sihirbazıyla** oluşturulur (kod olarak dışa çıkmaz) |

Service Binding ayarları: `New → Service Binding → OData V4 - UI → Service Definition: ZUI_HR_SERVICE` → **Publish**

---

## İş Kuralları

### Anahtar Yapısı

Tüm transactional entity'ler **UUID teknik anahtar** kullanır; kullanıcının gördüğü numara ayrı bir semantik alandır.

| Entity | Teknik anahtar | Semantik numara |
|--------|----------------|-----------------|
| Employee | `employee_uuid` (raw 16) | `employee_id` — `P0001` |
| LeaveRequest | `leave_uuid` (raw 16) | `leave_id` — `L0001` |

UUID'ler `field ( numbering : managed, readonly )` ile RAP framework tarafından otomatik üretilir. Semantik numaralar determination ile atanır.

### Kota Hesabı

```
UsedLeaveDays      = SUM(leave_days)  WHERE status='A' AND affects_quota='X'
RemainingLeaveDays = annual_leave_quota - UsedLeaveDays
LeaveUsagePct      = UsedLeaveDays / annual_leave_quota * 100
```

Sadece **onaylı** (`status = 'A'`) ve **kotadan düşen tipteki** (`affects_quota = 'X'`) izinler kotayı etkiler. Rapor (`SICK`) ve ücretsiz izin (`UNPD`) kotadan düşmez.

### Criticality Renkleri

Fiori standardı: `1` = kırmızı, `2` = sarı, `3` = yeşil

| Alan | Kural |
|------|-------|
| `LeaveCriticality` | ≥ %90 → 1 · ≥ %60 → 2 · altı → 3 |
| `StatusCriticality` | `A` → 3 · `R` → 1 · `N` → 2 |
| `ActiveCriticality` | `X` → 3 · boş → 1 |

### İzin Durumları

| Kod | Anlam |
|-----|-------|
| `N` | Yeni |
| `A` | Onaylandı |
| `R` | Reddedildi |

### Validation'lar

**Employee**
- `validateDepartment` — departman kodu dolu ve `ZHR_DEPARTMENTKS`'te mevcut olmalı
- `validateName` — ad ve soyad dolu olmalı
- `validateQuota` — yıllık izin hakkı > 0

**LeaveRequest**
- `validateDates` — başlangıç dolu, bitiş başlangıçtan önce olamaz
- `validateLeaveDays` — kotadan düşen tiplerde kalan hak aşılamaz (parent kotası `BY \_Employee` ile RAP buffer'dan okunur, böylece kaydedilmemiş draft personelde de çalışır)

### Determination'lar

**Employee**
- `setEmployeeId` — sicil no üretir (`P0001`, `P0002`, …)
- `setChangedInfo` — kota/maaş değişiminde `ChangedAt`/`ChangedBy` günceller

**LeaveRequest**
- `setLeaveDefaults` — talep no üretir + `Status = 'N'` atar
- `calcLeaveDays` — gün sayısını `EndDate - StartDate + 1` olarak hesaplar

---

## Kurulum

1. Nesneleri **yukarıdaki sırayla** oluşturun.
2. Draft tablolarında son satıra `"%admin" : include sych_bdl_draft_admin_inc;` eklemeyi unutmayın.
3. `ZC_EMPLOYEE_KS` + `ZC_LEAVEREQUEST_KS`'i **birlikte** aktive edin.
4. BDEF'i aktive edin → sınıf adı üzerinde `Ctrl+1` → *Create behavior implementation class*.
5. Handler kodunu **Local Types** sekmesine yazın.
6. Service Definition'ı aktive edin.
7. Service Binding oluşturup **Publish** edin.
8. `ZCL_HR_DATA_GEN`'i **F9** ile çalıştırın.
9. `Employees` entity'sinin yanındaki **Preview** ile uygulamayı açın.

### Yeniden kurulum / tablo yapısı değişikliği

Tablo anahtarı değişecekse önce `ZCL_HR_DATA_CLEAR`'ı F9 ile çalıştırın. Dolu tabloda uyumsuz (non-compatible) değişiklik activate hatası verir ve ABAP Cloud'da `SE14` bulunmadığı için elle dönüşüm tetiklenemez.

---

## Test Senaryoları

### Veri Doğrulama (`ZI_EMPLOYEE_KS` üzerinde F8)

| Personel | Kota | Kullanılan | Kalan | Yüzde | Renk |
|----------|------|------------|-------|-------|------|
| P0001 Ahmet Yılmaz | 14.0 | 13.0 | 1.0 | %92.86 | 🔴 1 |
| P0002 Elif Kaya | 20.0 | 5.0 | 15.0 | %25.00 | 🟢 3 |
| P0003 Mehmet Demir | 14.0 | 12.0 | 2.0 | %85.71 | 🟡 2 |
| P0004 Zeynep Şahin | 20.0 | 0.0 | 20.0 | %0.00 | 🟢 3 |

> P0001'in 3 günlük raporu (`SICK`) kotadan düşmediği için `13.0` çıkar, `16.0` değil.
> P0004'ün ücretsiz izni (`UNPD`) ve reddedilen talebi (`R`) kotayı etkilemez.

### UI Testleri

| # | Adım | Beklenen |
|---|------|----------|
| 1 | Liste açılışı | Criticality renkleri görünür, Departman ve Aktif filtreleri çalışır |
| 2 | Create → personel | Departman F4'ü açılır, sicil no otomatik üretilir |
| 3 | Boş ad ile Save | Alan üzerinde Türkçe hata mesajı |
| 4 | İzin talebi ekle | Talep no ve durum otomatik dolar |
| 5 | Tarih gir | Gün sayısı otomatik hesaplanır |
| 6 | P0001'e 5 gün yıllık izin | `Kalan izin hakkı 1.0 gün, talep edilen 5.0 gün!` |
| 7 | Bitiş < başlangıç | Tarih validation'ı tetiklenir |
| 8 | Edit → tarayıcıyı kapat → tekrar gir | Draft kaldığı yerden gelir |

---

## Öğrenilen Dersler

Projede karşılaşılan ve çözülmesi zaman alan noktalar. Bu bölüm aynı yoldan geçecekler için yazıldı.

### 1. Determination primary key alanını yazamaz

> *"The primary key value of a business object instance cannot be changed after the CREATE."*
> — SAP Help, Numbering

İlk tasarımda `leave_id` bileşik anahtarın parçasıydı ve `setLeaveDefaults` determination'ı onu `UPDATE FIELDS ( LeaveId )` ile doldurmaya çalışıyordu. RAP bu çağrıyı **sessizce reddediyordu** — `failed` / `reported` parametreleri değerlendirilmediği için ekranda ne hata ne numara görünüyordu.

**Çözüm:** UUID teknik anahtara geçiş. `leave_id` normal alana dönüştü, determination artık yazabiliyor.

### 2. Managed numbering yalnızca raw(16) ile çalışır

> *"Managed early numbering is only possible for key fields with ABAP type raw(16) (UUID)."*

`sysuuid_x16` (veya `abap.raw(16)`) tipindeki anahtar alanına `field ( numbering : managed, readonly )` yazılabilir. Char tipli alanda çalışmaz.

Ayrıca: **`early numbering` ile `numbering : managed` birlikte kullanılamaz.**

### 3. Composition child'da `create;` beyan edilmez

Child entity'nin create yetkisi parent'taki association üzerinden gelir:

```abap
// Parent'ta:
association _LeaveRequest { create; }

// Child'da: create YAZILMAZ
{
  update;
  delete;
  ...
}
```

Child'a `create;` yazılırsa compiler şu hatayı verir:
> *"create" is not allowed in entity ... Instead, the activation or deactivation takes place in entity ... using association*

### 4. Composition ON koşulu parent'ın tüm key alanlarını içermeli

Anahtar UUID'ye geçtiğinde `association to parent` koşulu da güncellenmeli:

```abap
association to parent ZC_Employee_KS as _Employee
  on $projection.EmployeeUuid = _Employee.EmployeeUuid
```

Eski `EmployeeId` eşleşmesi kalırsa hata **parent view'da** raporlanır ama düzeltilecek yer child view'dır.

### 5. Child entity servis tanımında expose edilmeli

`expose ZC_LEAVEREQUEST_KS as LeaveRequests;` satırı silinirse `$metadata`'da entity type oluşmaz, `@UI.lineItem` annotation'ları üretilmez ve object page'de şu hata çıkar:

> `Unable to find annotationPath undefined`

### 6. Draft tablosu CDS entity'nin TÜM alanlarını içerir

JOIN'den gelen (`departmentname`, `typetext`) ve hesaplanan (`usedleavedays`, `leaveusagepct`, `leavecriticality`…) alanlar dahil. En sık activate hatası buradaki alan eksikliğinden çıkar.

Draft tablosunda alan adları **bitişik ve küçük harf** yazılır (`employeeuuid`, değil `employee_uuid`).

### 7. Publish adımı atlanmamalı

BDEF veya Service Definition değiştiğinde Service Binding'i **yeniden Publish** etmek gerekir. Aksi halde binding eski metadata'yı cache'ler ve düzeltme yapılmamış gibi görünür. Tarayıcı da `$metadata`'yı cache'ler — Ctrl+Shift+R ile hard refresh gerekir.

### 8. `on modify` determination'ları Prepare'e bağlanamaz

```abap
draft determine action Prepare {
  determination setLeaveDefaults;   // ❌ on modify ise hata
  validation validateDates;         // ✅ validation'lar geçerli
}
```

Prepare'e yalnızca `on save` determination'ları eklenebilir.

### 9. Dolu tabloda anahtar değişikliği

Key alanı değiştirmek **uyumsuz (non-compatible)** değişikliktir. Tablo doluysa dönüşüm gerekir; ABAP Cloud'da `SE14` bulunmadığı için pratik yol tabloları önce boşaltmaktır. Bunun için `ZCL_HR_DATA_CLEAR` yazıldı.

**Draft tablolarını da boşaltmayı unutmayın** — Preview'da yarım kalan Edit kayıtları orada durur ve sonradan açıklanması zor hatalara yol açar.

---

## Bilinen Eksikler

### `setLeaveDefaults` determination'ı tetiklenmiyor

**Durum:** İzin talebi Save edildiğinde `LeaveId` ve `Status` boş kalıyor. Aynı entity'deki `calcLeaveDays` determination'ı sorunsuz çalışıyor (gün sayısı doğru hesaplanıyor), dolayısıyla sorun determination gövdesinde değil tetikleyicide.

| Determination | Tetikleyici | Durum |
|---------------|-------------|-------|
| `calcLeaveDays` | `on modify { field StartDate, EndDate; }` | ✅ Çalışıyor |
| `setLeaveDefaults` | `on modify { create; }` | ❌ Çalışmıyor |

**Denenen ve başarısız olan:**
- Prepare action'a bağlamak → compiler `on modify` determination'ı kabul etmiyor

**Denenecek sonraki adımlar:**
1. Tetikleyiciye alan eklemek: `on modify { create; field LeaveType; }`
2. `on save` determination'a çevirmek (numara draft'ta görünmez, Save sonrası dolar)
3. Debugger ile determination'ın hiç çağrılıp çağrılmadığını doğrulamak — çağrılıyorsa `failed`/`reported` parametrelerini incelemek

Test verisi üretici sınıf `leave_id` alanını doğrudan yazdığı için mevcut veri seti sorunsuz görünür; problem yalnızca UI üzerinden yeni talep eklerken ortaya çıkar.

### Diğer

- **Satır içi düzenleme:** Yeni izin talebi eklenirken Fiori Elements tablo satırı üzerinde düzenleme yapıyor, ayrı dialog açmıyor. `creationMode: { name: 'NewPage' }` ayarı manifest seviyesinde olduğu için Service Binding Preview'da değiştirilemiyor; BAS'ta gerçek bir Fiori uygulaması generate edilmesi gerekir.
- **Semantik numara tekilliği:** `employee_id` ve `leave_id` artık primary key olmadığı için DB tarafından tekillik garantisi yok. Determination sıralı üretiyor, ancak eşzamanlı erişimde çakışma teorik olarak mümkün. Üretim senaryosunda number range object kullanılmalı.
- **İzin onay akışı:** `Status` alanı readonly ve yalnızca determination ile `N` atanıyor. Onay/red için RAP action (`approve`, `reject`) eklenmesi projenin doğal devamıdır.

---

## Kaynaklar

- [ABAP RESTful Application Programming Model — SAP Help](https://help.sap.com/docs/ABAP_Cloud/f055b8bf582d4f34b91da667bc1fcce6)
- [Numbering in RAP — SAP Help](https://help.sap.com/docs/ABAP_Cloud/f055b8bf582d4f34b91da667bc1fcce6/e6acc2f0d0b74a44a4f1d80f6a5ed9ae.html)
- [CDS BDL — ABAP Keyword Documentation](https://help.sap.com/doc/abapdocu_cp_index_htm/CLOUD/en-US/index.htm)
