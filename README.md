# AutoCsSetup

Counter-Strike 1.6'yı Ubuntu bilgisayarlarda **yetkisiz (sudo olmayan) hesaplarla** tek komutla kuran betik.
42 okulları gibi ortamlar için hazırlandı: oyun her öğrencinin **sgoinfre** klasörüne kurulur,
ev klasörüne (home) sadece birkaç KB yazılır.

Kullanılan açık kaynak projeler:

- Motor: [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs)
- Oyun kütüphaneleri: [CS16Client](https://github.com/FWGS/cs16-client)

> **Not:** Orijinal oyun dosyaları (`valve` ve `cstrike` klasörleri) telif hakkı nedeniyle bu depoda **yoktur**.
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
3. Betiğin yanında `oyun/valve` ve `oyun/cstrike` varsa orijinal oyun dosyalarını da kopyalar.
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
| `bash cs16-kur.sh --oyun-ekle /klasor` | Orijinal `valve` ve `cstrike` klasörlerini sonradan ekler |
| `bash cs16-kur.sh --guncelle` | Motoru ve istemciyi en yeni sürüme günceller |
| `bash cs16-kur.sh --kaldir` | Kaldırır (oyuncu ayarlarını silmez) |
| `bash cs16-kur.sh --hedef /yol` | sgoinfre otomatik bulunamazsa kurulum yerini elle verir |
| `bash cs16-kur.sh --yardim` | Yardımı gösterir |

`--hedef` yerine `CS16_HEDEF=/yol` ortam değişkeni de kullanılabilir.

## Paketler (motor ve istemci)

Motor ve istemci paketleri bu reponun `paketler/` klasöründe durur:

```
paketler/xash3d-fwgs-linux-amd64.tar.gz
paketler/CS16Client-Linux-x86_64.tar.gz
```

Repo klonlanıp `bash cs16-kur.sh` çalıştırıldığında bu dosyalar kurulur, internetten indirme yapılmaz.
Sürümü değiştirmek için bu iki dosyayı aynı adlarla yenileriyle değiştirip repoya gönderin.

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
- Çalışan bir OpenGL ekran kartı sürücüsü
- sgoinfre klasörü `noexec` olarak bağlanmamış olmalı (betik bunu kontrol eder)

## Sorun giderme

- **`cs16: command not found`:** Kurulumun yapıldığı terminalde PATH henüz güncellenmemiştir. Yeni bir terminal açın
  ya da `~/.local/bin/cs16` yazın.
- **"Orijinal oyun dosyaları eksik" hatası:** `bash cs16-kur.sh --oyun-ekle /klasor` ile `valve` ve `cstrike`
  klasörlerini içeren klasörü gösterin.
- **"sgoinfre klasörünüz bulunamadı":** `bash cs16-kur.sh --hedef /sizin/sgoinfre/yolunuz`
