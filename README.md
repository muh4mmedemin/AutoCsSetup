# AutoCsSetup

Counter-Strike 1.6'yı Ubuntu bilgisayarlarda **yetkisiz (sudo olmayan) hesaplarla** tek komutla kuran betik.
42 okulları gibi ortamlar için hazırlandı: oyun her öğrencinin **sgoinfre** klasörüne kurulur,
ev klasörüne (home) sadece birkaç KB yazılır.

Kullanılan açık kaynak projeler:

- Motor: [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs)
- Oyun kütüphaneleri: [CS16Client](https://github.com/FWGS/cs16-client)

> **Not:** Orijinal oyun dosyaları (`valve` ve `cstrike` klasörleri) Valve'ın telifli dosyalarıdır.
> Herkese açık bir repoda paylaşılırsa telif şikâyetiyle (DMCA) kaldırılabilir; repoyu gizli (private) tutmanız önerilir.
> Steam'de satın alınmış Counter-Strike 1.6'dan sizin eklemeniz gerekir.

## Hızlı başlangıç

```bash
bash cs16-kur.sh
```

Kurulumdan sonra **yeni bir terminal** açıp şunu yazın:

```bash
cs16
```

## Ne yapar?

1. Öğrencinin sgoinfre klasörünü otomatik bulur.
2. Xash3D FWGS motorunu ve CS16Client'ı hazır Linux paketlerinden kurar (derleme ve `apt` gerekmez).
   Betiğin yanında `paketler/` klasörü varsa onu kullanır, yoksa GitHub'dan indirir.
3. Oyun dosyalarını kurar (ayrıntılar aşağıda, [Oyun dosyaları](#oyun-dosyaları) bölümünde).
4. `cs16` komutunu ekler (`~/.local/bin/cs16`, PATH ayarı `~/.bashrc` ve `~/.zshrc` içine yazılır).
5. Uygulama menüsüne "Counter-Strike 1.6" kaydı ekler. Masaüstüne ikon **koymaz**.

Kurulumdan sonraki dizin yapısı:

```
<sgoinfre>/cs16/
├── motor/        Xash3D FWGS motoru
├── oyun/         valve + cstrike (oyun dosyaları, salt-okunur kök)
├── kullanici/    ayarlar, kayıtlar, indirilen haritalar
└── paket/        kurulum paketlerinin kopyası
```

## Komutlar

| Komut | Ne yapar |
|---|---|
| `bash cs16-kur.sh` | Kurar |
| `bash cs16-kur.sh --indir` | Paketleri betiğin yanındaki `paketler/` klasörüne indirir (sonraki kurulumlar internetsiz olur) |
| `bash cs16-kur.sh --oyun-ekle /klasor_ya_da/oyun.zip` | Oyun dosyalarını sonradan ekler (klasör ya da zip) |
| `bash cs16-kur.sh --guncelle` | Motoru ve istemciyi en yeni sürüme günceller |
| `bash cs16-kur.sh --kaldir` | Kaldırır (oyuncu ayarlarını silmez) |
| `bash cs16-kur.sh --hedef /yol` | sgoinfre otomatik bulunamazsa kurulum yerini elle verir |
| `bash cs16-kur.sh --yardim` | Yardımı gösterir |

`--hedef` yerine `CS16_HEDEF=/yol` ortam değişkeni de kullanılabilir.

## Paketler (motor ve istemci)

Motor ve istemci paketleri bu reponun [`paketler/`](paketler/) klasöründe durur. Repo klonlanıp
`bash cs16-kur.sh` çalıştırıldığında bu dosyalar kurulur, internetten indirme yapılmaz.

| Dosya | Kaynak | Derleme | Boyut |
|---|---|---|---|
| [`paketler/xash3d-fwgs-linux-amd64.tar.gz`](paketler/xash3d-fwgs-linux-amd64.tar.gz) | [FWGS/xash3d-fwgs](https://github.com/FWGS/xash3d-fwgs) `continuous` sürümü | commit [`f31b8c3`](https://github.com/FWGS/xash3d-fwgs/commit/f31b8c3) (10 Aralık 2026) | 27,3 MB |
| [`paketler/CS16Client-Linux-x86_64.tar.gz`](paketler/CS16Client-Linux-x86_64.tar.gz) | [FWGS/cs16-client](https://github.com/FWGS/cs16-client) `continuous` sürümü | 7 Aralık 2026 derlemesi (muhtemelen commit [`78601ea`](https://github.com/FWGS/cs16-client/commit/78601ea)) | 26,3 MB |

Motor commit'i paketin içindeki motor dosyasında yazıyor. İstemci paketinde commit bilgisi yok;
paketteki dosya tarihi o commit'le aynı gün olduğu için "muhtemelen" diye belirtildi.

SHA-256 özetleri (dosyaların değişmediğini doğrulamak için):

```
384b533931e5e1e8d962c002c0cfa23ed69f6a452e6fd81e558897beebce9efa  xash3d-fwgs-linux-amd64.tar.gz
609da5fde1a0e49b1081105413bdbde358861a5adc7a5c398fc243b8a732b33e  CS16Client-Linux-x86_64.tar.gz
```

```bash
sha256sum paketler/*.tar.gz
```

Sürümü değiştirmek için bu iki dosyayı aynı adlarla yenileriyle değiştirip repoya gönderin ve bu tabloyu güncelleyin.
`--indir` ve `--guncelle` seçenekleri FWGS'in en yeni `continuous` derlemesini indirir; bu tablodaki sürümü
kullanmak için öğrencilere bu seçenekleri kullandırmayın.

## Oyun dosyaları

Betik `valve` ve `cstrike` klasörlerini şu sırayla arar:

1. Betiğin yanındaki `oyun/valve` ve `oyun/cstrike` klasörleri.
2. Betiğin yanındaki `oyun.zip` ya da parçaları (`oyun.zip.part-aa`, `oyun.zip.part-ab`, ...).
3. Bu reponun **Releases** bölümündeki `oyun.zip`:
   `https://github.com/muh4mmedemin/AutoCsSetup/releases/latest/download/oyun.zip`

Zip ve Releases sadece oyun dosyaları henüz kurulu değilse kullanılır; betiği tekrar çalıştırmak zip'i yeniden indirmez.
İndirilen zip açıldıktan sonra silinir. Adres `CS16_OYUN_URL` ortam değişkeniyle değiştirilebilir.

### Zip nasıl hazırlanır?

`valve` ve `cstrike` klasörleri zip'in en üstünde ya da tek bir klasörün içinde olabilir:

```bash
zip -r oyun.zip valve cstrike
```

GitHub repoya 100 MB'tan büyük dosya kabul etmez; oyun zip'i bundan büyüktür. İki yol var:

- **Önerilen: Releases.** Repoda *Releases → Draft a new release* ile yeni bir sürüm oluşturun ve `oyun.zip`'i
  dosya olarak ekleyin (dosya başına 2 GB'a kadar). Betik en son sürümdeki `oyun.zip`'i indirir.
- **Repoya parçalı koymak.** Zip'i 90 MB'lık parçalara bölüp repoya ekleyin; betik parçaları birleştirip açar:
  ```bash
  split -b 90M oyun.zip oyun.zip.part-
  ```
  Bu yolda her öğrenci repoyu klonlarken bütün oyunu da indirir ve dosyalar repo geçmişinde kalıcı olarak durur.

Releases'tan indirme sadece repo **herkese açıksa** çalışır. Repo gizliyse betik zip'i indiremez;
zip'i ortak klasöre betiğin yanına koyun ya da öğrenciler `--oyun-ekle /yol/oyun.zip` ile versin.

## Laboratuvar için önerilen kurulum

1. Betiği herkesin okuyabildiği ortak bir klasöre koyun ve paketleri bir kez indirin:
   ```bash
   bash cs16-kur.sh --indir
   ```
2. Aynı klasöre Steam'deki orijinal dosyaları koyun:
   ```
   cs16-kur.sh
   paketler/
   oyun/valve/
   oyun/cstrike/
   ```
3. Her öğrenci kendi hesabında çalıştırsın:
   ```bash
   bash /ortak/klasor/cs16-kur.sh
   ```

Böylece internet gerekmez ve herkes aynı sürümü kurar.

## sgoinfre nasıl bulunur?

Betik şu klasörlere sırayla bakar ve kullanıcının yazabildiği ilkini seçer:

1. `~/sgoinfre`
2. `/sgoinfre/goinfre/Perso/<login>`
3. `/sgoinfre/<login>`
4. `/sgoinfre/students/<login>`
5. `/sgoinfre/goinfre/<login>`
6. `/sgoinfre/Perso/<login>`

Hiçbiri yoksa betik durur ve yolu `--hedef` ile vermenizi ister.

## Gereksinimler

- Ubuntu (x86_64 veya i386)
- `bash`, `tar` ve internetli kurulum için `curl` ya da `wget`
- Zip açmak için `unzip` ya da `python3` (Ubuntu'da genelde ikisi de vardır)
- Çalışan bir OpenGL ekran kartı sürücüsü
- sgoinfre klasörü `noexec` olarak bağlanmamış olmalı (betik bunu kontrol eder)

## Sorun giderme

- **`cs16: command not found`:** Kurulumun yapıldığı terminalde PATH henüz güncellenmemiştir. Yeni bir terminal açın
  ya da `~/.local/bin/cs16` yazın.
- **"Orijinal oyun dosyaları eksik" hatası:** `bash cs16-kur.sh --oyun-ekle /klasor_ya_da/oyun.zip` ile `valve` ve `cstrike`
  klasörlerini içeren klasörü gösterin.
- **Sunucu kurarken oyun çöküyor** (`engine.log` içinde `kullanici/filesystem_stdio.so: cannot open shared object file`):
  Eski bir sürümle kurulmuştur. `bash cs16-kur.sh` komutunu tekrar çalıştırın; yeni başlatıcı bunu düzeltir.
- **"sgoinfre klasörünüz bulunamadı":** `bash cs16-kur.sh --hedef /sizin/sgoinfre/yolunuz`
