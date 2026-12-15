#!/usr/bin/env bash
# =============================================================================
#  CS 1.6 (Xash3D FWGS + CS16Client) otomatik kurulum betiği - Ubuntu / 42
#
#  Motor   : https://github.com/FWGS/xash3d-fwgs   (continuous sürümü)
#  İstemci : https://github.com/FWGS/cs16-client   (continuous sürümü)
#
#  sudo / root GEREKMEZ. Her şey kullanıcının SGOINFRE klasörüne kurulur:
#      <sgoinfre>/cs16/motor        motor
#      <sgoinfre>/cs16/oyun         valve + cstrike
#      <sgoinfre>/cs16/kullanici    ayarlar, kayıtlar, indirilen haritalar
#      <sgoinfre>/cs16/paket        indirilen paketler
#  Ev klasörüne (home) sadece "cs16" komutu ve menü kaydı yazılır:
#      ~/.local/bin/cs16  (+ ~/.bashrc / ~/.zshrc içine PATH satırı)
#  Masaüstüne ikon KONMAZ. Oyunu terminalden açın:  cs16
#
#  sgoinfre otomatik bulunur (sırayla):
#      ~/sgoinfre, /sgoinfre/goinfre/Perso/$USER, /sgoinfre/$USER,
#      /sgoinfre/students/$USER, /sgoinfre/goinfre/$USER
#  Bulunamazsa ya da başka yer isterseniz:
#      bash cs16-kur.sh --hedef /sgoinfre/.../kullanici_adi
#  (veya CS16_HEDEF=/yol bash cs16-kur.sh)
#
#  KULLANIM:
#      bash cs16-kur.sh                       kur
#      bash cs16-kur.sh --oyun-ekle /klasor   orijinal valve+cstrike ekle
#      bash cs16-kur.sh --indir               paketleri betiğin yanına indir
#      bash cs16-kur.sh --guncelle            motoru/istemciyi güncelle
#      bash cs16-kur.sh --kaldir              kaldır (ayarlara dokunmaz)
#      bash cs16-kur.sh --yardim
#
#  ORİJİNAL OYUN DOSYALARI ("valve" ve "cstrike" klasörleri) şu sırayla aranır:
#    1) Betiğin yanındaki klasör:   oyun/valve/...  oyun/cstrike/...
#    2) Betiğin yanındaki zip:      oyun.zip
#       (ya da parçalar halinde:    oyun.zip.part-aa, oyun.zip.part-ab, ...)
#    3) GitHub Releases:            .../releases/latest/download/oyun.zip
#       (adres CS16_OYUN_URL ortam değişkeniyle değiştirilebilir)
#  Zip ve Releases sadece oyun dosyaları henüz kurulu değilse kullanılır.
#  Zip'in içinde valve ve cstrike en üstte ya da tek bir klasörün içinde olabilir.
#  Sonradan eklemek için:  bash cs16-kur.sh --oyun-ekle /klasor_ya_da/oyun.zip
#
#  ÖNERİ: Betiği, "paketler/" (--indir ile) ve "oyun/" klasörlerini herkesin
#  okuyabileceği bir yere (ör. ortak sgoinfre klasörü) koyun; her öğrenci
#  sadece "bash /o/yol/cs16-kur.sh" çalıştırsın. İnternet gerekmez, herkes
#  aynı sürümü kurar.
# =============================================================================

set -euo pipefail

ENGINE_REPO="FWGS/xash3d-fwgs"
CLIENT_REPO="FWGS/cs16-client"
RELEASE_TAG="continuous"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$SCRIPT_DIR/paketler"
LOCAL_GAME_SRC="$SCRIPT_DIR/oyun"
LOCAL_GAME_ZIP="$SCRIPT_DIR/oyun.zip"
GAME_ZIP_URL="${CS16_OYUN_URL:-https://github.com/muh4mmedemin/AutoCsSetup/releases/latest/download/oyun.zip}"
USER_NAME="${USER:-$(id -un)}"

# ----------------------------------------------------------------------------
# Yardımcılar
# ----------------------------------------------------------------------------
if [ -t 1 ]; then
	C_G=$'\e[1;32m'; C_Y=$'\e[1;33m'; C_R=$'\e[1;31m'; C_B=$'\e[1;36m'; C_0=$'\e[0m'
else
	C_G=; C_Y=; C_R=; C_B=; C_0=
fi
bilgi()  { echo "${C_B}==>${C_0} $*"; }
tamam()  { echo "${C_G}[OK]${C_0} $*"; }
uyari()  { echo "${C_Y}[UYARI]${C_0} $*" >&2; }
hata()   { echo "${C_R}[HATA]${C_0} $*" >&2; exit 1; }

yardim() { sed -n '2,46p' "${BASH_SOURCE[0]}" | sed 's/^#  \{0,1\}//'; exit 0; }

# ----------------------------------------------------------------------------
# Argümanlar
# ----------------------------------------------------------------------------
ISLEM="kur"; OYUN_YOLU=""; HEDEF="${CS16_HEDEF:-}"
while [ $# -gt 0 ]; do
	case "$1" in
		--indir)      ISLEM="indir" ;;
		--guncelle)   ISLEM="guncelle" ;;
		--kaldir)     ISLEM="kaldir" ;;
		--oyun-ekle)  ISLEM="oyun"; OYUN_YOLU="${2:-}"; shift || true
		              [ -n "$OYUN_YOLU" ] || hata "--oyun-ekle için klasör ya da zip yolu verin." ;;
		--hedef)      HEDEF="${2:-}"; shift || true
		              [ -n "$HEDEF" ] || hata "--hedef için klasör yolu verin." ;;
		-h|--yardim|--help) yardim ;;
		*) hata "Bilinmeyen seçenek: $1  (--yardim)" ;;
	esac
	shift
done

[ "$(id -u)" -ne 0 ] || hata "Bu betiği root/sudo ile değil, oyunu kuracak öğrencinin hesabıyla çalıştırın."

# ----------------------------------------------------------------------------
# Mimari
# ----------------------------------------------------------------------------
case "$(uname -m)" in
	x86_64|amd64)        ENGINE_ARCH="amd64"; CLIENT_ARCH="x86_64" ;;
	i386|i486|i586|i686) ENGINE_ARCH="i386";  CLIENT_ARCH="i386" ;;
	*) hata "Desteklenmeyen işlemci mimarisi: $(uname -m) (sadece x86_64 / i386)" ;;
esac
ENGINE_PKG="xash3d-fwgs-linux-${ENGINE_ARCH}.tar.gz"
CLIENT_PKG="CS16Client-Linux-${CLIENT_ARCH}.tar.gz"

# ----------------------------------------------------------------------------
# sgoinfre tespiti
# ----------------------------------------------------------------------------
sgoinfre_bul() {
	local d
	for d in \
		"$HOME/sgoinfre" \
		"/sgoinfre/goinfre/Perso/$USER_NAME" \
		"/sgoinfre/$USER_NAME" \
		"/sgoinfre/students/$USER_NAME" \
		"/sgoinfre/goinfre/$USER_NAME" \
		"/sgoinfre/Perso/$USER_NAME"
	do
		if [ -d "$d" ] && [ -w "$d" ]; then
			(cd "$d" && pwd -P)
			return 0
		fi
	done
	return 1
}

# --indir sadece betiğin yanına indirir; sgoinfre'ye ihtiyaç duymaz
if [ "$ISLEM" != "indir" ]; then
	if [ -n "$HEDEF" ]; then
		mkdir -p "$HEDEF" 2>/dev/null || hata "Hedef klasör oluşturulamadı: $HEDEF"
		[ -w "$HEDEF" ] || hata "Hedef klasöre yazma izniniz yok: $HEDEF"
		SGOINFRE="$(cd "$HEDEF" && pwd -P)"
	else
		SGOINFRE="$(sgoinfre_bul)" || hata "sgoinfre klasörünüz bulunamadı.
       Yolu elle verin:  bash $0 --hedef /sgoinfre/.../$USER_NAME"
	fi

	PREFIX="$SGOINFRE/cs16"
	ENGINE_DIR="$PREFIX/motor"      # xash3d ikili dosyaları
	GAME_DIR="$PREFIX/oyun"         # valve + cstrike (salt-okunur kök / RoDir)
	USER_DIR="$PREFIX/kullanici"    # ayarlar (yazılabilir kök / BaseDir)
	PKG_KEEP="$PREFIX/paket"        # paketlerin kopyası

	DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
	BIN_DIR="$HOME/.local/bin"
	APP_DIR="$DATA_HOME/applications"
	ICON_DIR="$DATA_HOME/icons"
	LAUNCHER="$BIN_DIR/cs16"
	DESKTOP_NAME="cs16-xash3d.desktop"
fi

# sgoinfre "noexec" bağlanmışsa motor çalışmaz
noexec_kontrol() {
	local opts
	if command -v findmnt >/dev/null 2>&1; then
		opts="$(findmnt -n -o OPTIONS --target "$PREFIX" 2>/dev/null || true)"
		case ",$opts," in
			*,noexec,*) hata "$SGOINFRE 'noexec' olarak bağlanmış; buradan program çalıştırılamaz.
       Başka bir klasör verin:  bash $0 --hedef /yol" ;;
		esac
	fi
}

# ----------------------------------------------------------------------------
# İndirme
# ----------------------------------------------------------------------------
indir_dosya() { # url hedef
	local url="$1" out="$2" tmp="$2.part"
	bilgi "İndiriliyor: $url"
	if command -v curl >/dev/null 2>&1; then
		curl -fL --retry 3 --connect-timeout 20 -o "$tmp" "$url" || { rm -f "$tmp"; return 1; }
	elif command -v wget >/dev/null 2>&1; then
		wget -q --show-progress --tries=3 -O "$tmp" "$url" || { rm -f "$tmp"; return 1; }
	else
		hata "İndirme için 'curl' veya 'wget' yok. Paketleri betiğin yanındaki 'paketler/' klasörüne elle koyun."
	fi
	mv -f "$tmp" "$out"
}

paketleri_indir() { # hedef_klasor
	local dir="$1"
	mkdir -p "$dir"
	indir_dosya "https://github.com/${ENGINE_REPO}/releases/download/${RELEASE_TAG}/${ENGINE_PKG}" "$dir/$ENGINE_PKG" \
		|| hata "Motor paketi indirilemedi ($ENGINE_PKG). İnternet bağlantısını kontrol edin."
	indir_dosya "https://github.com/${CLIENT_REPO}/releases/download/${RELEASE_TAG}/${CLIENT_PKG}" "$dir/$CLIENT_PKG" \
		|| hata "CS16Client paketi indirilemedi ($CLIENT_PKG). İnternet bağlantısını kontrol edin."
	tar tzf "$dir/$ENGINE_PKG" >/dev/null 2>&1 || hata "$ENGINE_PKG bozuk indi."
	tar tzf "$dir/$CLIENT_PKG" >/dev/null 2>&1 || hata "$CLIENT_PKG bozuk indi."
	tamam "Paketler hazır: $dir"
}

# Paketleri $PKG_KEEP içine hazırlar: önce betiğin yanındaki paketler/, yoksa indirir.
paketleri_hazirla() {
	local force="${1:-0}"
	mkdir -p "$PKG_KEEP"
	if [ "$force" = "0" ] && [ -f "$PKG_DIR/$ENGINE_PKG" ] && [ -f "$PKG_DIR/$CLIENT_PKG" ]; then
		bilgi "Yerel paketler kullanılıyor: $PKG_DIR"
		cp -f "$PKG_DIR/$ENGINE_PKG" "$PKG_DIR/$CLIENT_PKG" "$PKG_KEEP/"
	elif [ "$force" = "0" ] && [ -f "$PKG_KEEP/$ENGINE_PKG" ] && [ -f "$PKG_KEEP/$CLIENT_PKG" ]; then
		bilgi "Önceden indirilmiş paketler kullanılıyor: $PKG_KEEP"
	else
		paketleri_indir "$PKG_KEEP"
	fi
}

# ----------------------------------------------------------------------------
# Motor + istemci kurulumu
# ----------------------------------------------------------------------------
motoru_kur() {
	bilgi "Xash3D FWGS motoru kuruluyor -> $ENGINE_DIR"
	local tmp; tmp="$(mktemp -d "$PREFIX/.gecici.XXXXXX")"
	tar xzf "$PKG_KEEP/$ENGINE_PKG" -C "$tmp"
	local src="$tmp/xash3d-fwgs-linux-${ENGINE_ARCH}"
	[ -x "$src/xash3d" ] || { rm -rf "$tmp"; hata "Motor paketinin içeriği beklenmedik (xash3d yok)."; }
	rm -rf "$ENGINE_DIR"
	mv "$src" "$ENGINE_DIR"
	rm -rf "$tmp"
	tamam "Motor kuruldu."
}

istemciyi_kur() {
	bilgi "CS16Client (cstrike kütüphaneleri) kuruluyor -> $GAME_DIR/cstrike"
	mkdir -p "$GAME_DIR"
	# Paket içinde sadece cstrike/ var (client, menu, sunucu=ReGameDLL, yapb botları)
	tar xzf "$PKG_KEEP/$CLIENT_PKG" -C "$GAME_DIR"
	[ -d "$GAME_DIR/cstrike/cl_dlls" ] || hata "CS16Client paketinin içeriği beklenmedik."
	tamam "CS16Client kuruldu."
}

# ----------------------------------------------------------------------------
# Orijinal oyun dosyaları (valve + cstrike)
# ----------------------------------------------------------------------------
oyun_kaynagi_bul() { # yol -> "valve|cstrike" (büyük/küçük harf duyarsız)
	local base="$1" v c
	v="$(find "$base" -maxdepth 1 -type d -iname valve   2>/dev/null | head -n1)"
	c="$(find "$base" -maxdepth 1 -type d -iname cstrike 2>/dev/null | head -n1)"
	[ -n "$v" ] && [ -n "$c" ] && { echo "$v|$c"; return 0; }
	return 1
}

# kaynak -> hedef. Zip'ten açılan geçici dosyalarda sabit bağlantı kullanılır
# (anında biter, ek yer kaplamaz); diğer durumlarda normal kopya.
GECICI_KAYNAK=0
klasor_kopyala() {
	if [ "$GECICI_KAYNAK" = "1" ] && cp -alf "$1/." "$2/" 2>/dev/null; then
		return 0
	fi
	cp -a "$1/." "$2/"
}

oyun_dosyalarini_ekle() { # kaynak_klasor
	local src="$1" found="" v c sub
	if [ -f "$src" ]; then oyun_zipini_ac "$src"; return; fi
	[ -d "$src" ] || hata "Klasör ya da zip bulunamadı: $src"
	src="$(cd "$src" && pwd)"
	if ! found="$(oyun_kaynagi_bul "$src")"; then
		found=""
		for sub in "$src"/*/; do   # belki bir alt klasördedir
			if found="$(oyun_kaynagi_bul "$sub")"; then break; fi
			found=""
		done
		[ -n "$found" ] || hata "'$src' içinde hem 'valve' hem 'cstrike' klasörü bulunamadı."
	fi
	v="${found%%|*}"; c="${found##*|}"
	[ -f "$v/liblist.gam" ] || [ -f "$v/gameinfo.txt" ] || uyari "$v/liblist.gam yok; valve klasörü eksik olabilir."
	[ -f "$c/liblist.gam" ] || [ -f "$c/gameinfo.txt" ] || uyari "$c/liblist.gam yok; cstrike klasörü eksik olabilir."

	bilgi "Orijinal 'valve' kopyalanıyor (biraz sürebilir)..."
	mkdir -p "$GAME_DIR/valve" "$GAME_DIR/cstrike"
	klasor_kopyala "$v" "$GAME_DIR/valve"
	bilgi "Orijinal 'cstrike' kopyalanıyor..."
	klasor_kopyala "$c" "$GAME_DIR/cstrike"
	# Orijinal dosyalar CS16Client kütüphanelerini ezmiş olabilir: istemciyi yeniden aç
	tar xzf "$PKG_KEEP/$CLIENT_PKG" -C "$GAME_DIR"
	tamam "Oyun dosyaları eklendi."
}

zip_ac() { # zip hedef_klasor
	if command -v unzip >/dev/null 2>&1; then
		unzip -q -o "$1" -d "$2"
	elif command -v python3 >/dev/null 2>&1; then
		python3 -m zipfile -e "$1" "$2"
	elif command -v bsdtar >/dev/null 2>&1; then
		bsdtar -xf "$1" -C "$2"
	else
		hata "Zip açmak için 'unzip' ya da 'python3' gerekli."
	fi
}

oyun_zipini_ac() { # zip_dosyasi
	local zip="$1" tmp
	[ -f "$zip" ] || hata "Zip bulunamadı: $zip"
	mkdir -p "$PREFIX"
	tmp="$(mktemp -d "$PREFIX/.gecici.XXXXXX")"
	bilgi "Oyun zip'i açılıyor: $zip (biraz sürebilir)..."
	zip_ac "$zip" "$tmp" || { rm -rf "$tmp"; hata "Zip açılamadı (bozuk olabilir): $zip"; }
	GECICI_KAYNAK=1
	oyun_dosyalarini_ekle "$tmp"
	GECICI_KAYNAK=0
	rm -rf "$tmp"
}

# Betiğin yanındaki oyun.zip (ya da oyun.zip.part-* parçaları) varsa açar
yerel_zip_ac() {
	local parts
	if [ -f "$LOCAL_GAME_ZIP" ]; then
		oyun_zipini_ac "$LOCAL_GAME_ZIP"; return 0
	fi
	parts="$(ls "$LOCAL_GAME_ZIP".part-* 2>/dev/null | sort || true)"
	[ -n "$parts" ] || return 1
	bilgi "Zip parçaları birleştiriliyor..."
	mkdir -p "$PKG_KEEP"
	# shellcheck disable=SC2086
	cat $parts > "$PKG_KEEP/oyun.zip"
	oyun_zipini_ac "$PKG_KEEP/oyun.zip"
	rm -f "$PKG_KEEP/oyun.zip"
	return 0
}

# GitHub Releases'tan oyun.zip indirip açar
uzak_zip_ac() {
	mkdir -p "$PKG_KEEP"
	if ! indir_dosya "$GAME_ZIP_URL" "$PKG_KEEP/oyun.zip"; then
		uyari "Oyun zip'i indirilemedi: $GAME_ZIP_URL"
		return 1
	fi
	oyun_zipini_ac "$PKG_KEEP/oyun.zip"
	rm -f "$PKG_KEEP/oyun.zip"
}

oyun_dosyalari_var_mi() {
	[ -d "$GAME_DIR/valve" ] && [ -n "$(ls -A "$GAME_DIR/valve" 2>/dev/null)" ] \
		&& { [ -f "$GAME_DIR/cstrike/liblist.gam" ] || [ -f "$GAME_DIR/cstrike/gameinfo.txt" ]; }
}

# ----------------------------------------------------------------------------
# Başlatıcı, "cs16" komutu ve menü kaydı (home'a yazılan tek şeyler, birkaç KB)
# ----------------------------------------------------------------------------
baslaticiyi_yaz() {
	mkdir -p "$BIN_DIR"
	cat > "$LAUNCHER" <<EOF
#!/bin/sh
# CS 1.6 (Xash3D FWGS) başlatıcı - cs16-kur.sh tarafından oluşturuldu
ENGINE_DIR="$ENGINE_DIR"
GAME_DIR="$GAME_DIR"
USER_DIR="$USER_DIR"

hata() {
	echo "\$1" >&2
	command -v zenity >/dev/null 2>&1 && zenity --error --text="\$1" 2>/dev/null
	exit 1
}

[ -x "\$ENGINE_DIR/xash3d" ] || hata "CS 1.6 bulunamadı: \$ENGINE_DIR (sgoinfre silinmiş olabilir, cs16-kur.sh'yi tekrar çalıştırın)"
if [ ! -d "\$GAME_DIR/valve" ] || [ ! -f "\$GAME_DIR/cstrike/liblist.gam" -a ! -f "\$GAME_DIR/cstrike/gameinfo.txt" ]; then
	hata "Orijinal oyun dosyaları (valve, cstrike) eksik: \$GAME_DIR"
fi

# Ayarlar, ekran görüntüleri, indirilen haritalar buraya yazılır (sgoinfre)
mkdir -p "\$USER_DIR/cstrike"
# Sunucu kütüphanesi (ReGameDLL) filesystem_stdio.so'yu sadece çalışma klasöründe
# (motor onu USER_DIR yapar) arar; bulamazsa sunucu kurulurken çöker.
ln -sf "\$ENGINE_DIR/filesystem_stdio.so" "\$USER_DIR/filesystem_stdio.so"
export XASH3D_BASEDIR="\$USER_DIR"
# Oyun dosyaları buradan okunur
export XASH3D_RODIR="\$GAME_DIR"
export XASH3D_EXTRAS_PAK1="\$ENGINE_DIR/valve/extras.pk3"
cd "\$USER_DIR" || exit 1
exec "\$ENGINE_DIR/xash3d" -game cstrike "\$@"
EOF
	chmod 755 "$LAUNCHER"
	tamam "Başlatıcı: $LAUNCHER"
}

kisayollari_yaz() {
	mkdir -p "$APP_DIR" "$ICON_DIR"
	local icon="$ICON_DIR/cs16-xash3d.png"
	if [ -f "$GAME_DIR/cstrike/game.png" ]; then
		cp -f "$GAME_DIR/cstrike/game.png" "$icon"
	elif [ -f "$ENGINE_DIR/xash3d-fwgs.png" ]; then
		cp -f "$ENGINE_DIR/xash3d-fwgs.png" "$icon"
	fi

	local desktop_content
	desktop_content="[Desktop Entry]
Type=Application
Name=Counter-Strike 1.6
Comment=Xash3D FWGS + CS16Client
Exec=$LAUNCHER
Icon=$icon
Terminal=false
Categories=Game;Shooter;
StartupNotify=false"

	printf '%s\n' "$desktop_content" > "$APP_DIR/$DESKTOP_NAME"
	chmod 644 "$APP_DIR/$DESKTOP_NAME"
	command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
	tamam "Uygulama menüsüne eklendi: $APP_DIR/$DESKTOP_NAME"

	komutu_ekle
}

# "cs16" komutunun her terminalde çalışması için ~/.local/bin'i PATH'e ekler
RC_BAS="# >>> cs16 komutu >>>"
RC_SON="# <<< cs16 komutu <<<"
kabuk_dosyalari() {
	local f any=0
	for f in "$HOME/.bashrc" "$HOME/.zshrc"; do
		[ -f "$f" ] && { echo "$f"; any=1; }
	done
	if [ "$any" = "0" ]; then
		case "${SHELL:-}" in *zsh) echo "$HOME/.zshrc" ;; *) echo "$HOME/.bashrc" ;; esac
	fi
}

komutu_ekle() {
	local f
	while IFS= read -r f; do
		grep -qF "$RC_BAS" "$f" 2>/dev/null && continue
		printf '\n%s\ncase ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac\n%s\n' \
			"$RC_BAS" "$RC_SON" >> "$f"
		tamam "PATH ayarı eklendi: $f"
	done < <(kabuk_dosyalari)
	tamam "Komut eklendi: cs16  (yeni açılan terminallerde çalışır)"
}

komutu_kaldir() {
	local f
	for f in "$HOME/.bashrc" "$HOME/.zshrc"; do
		[ -f "$f" ] && grep -qF "$RC_BAS" "$f" || continue
		sed -i "/^$RC_BAS\$/,/^$RC_SON\$/d" "$f"
	done
}

# ----------------------------------------------------------------------------
# Kaldırma
# ----------------------------------------------------------------------------
kaldir() {
	bilgi "Kaldırılıyor: $PREFIX"
	rm -rf "$ENGINE_DIR" "$GAME_DIR" "$PKG_KEEP" "$PREFIX"/.gecici.*
	rm -f "$LAUNCHER" "$APP_DIR/$DESKTOP_NAME" "$ICON_DIR/cs16-xash3d.png"
	# eski sürümün koyduğu masaüstü ikonunu da temizle
	rm -f "$HOME/Desktop/$DESKTOP_NAME" "$HOME/Masaüstü/$DESKTOP_NAME"
	komutu_kaldir
	if [ -d "$USER_DIR" ]; then
		uyari "Oyuncu ayarları silinmedi: $USER_DIR  (tamamen silmek için: rm -rf \"$PREFIX\")"
	else
		rmdir "$PREFIX" 2>/dev/null || true
	fi
	tamam "Kaldırıldı."
}

# ----------------------------------------------------------------------------
# Ana akış
# ----------------------------------------------------------------------------
if [ "$ISLEM" = "indir" ]; then
	paketleri_indir "$PKG_DIR"
	echo "Artık öğrenciler 'bash $SCRIPT_DIR/$(basename "$0")' ile internetsiz kurabilir."
	exit 0
fi

bilgi "Hedef (sgoinfre): $PREFIX  |  Mimari: $ENGINE_ARCH"

case "$ISLEM" in
	kaldir)
		kaldir; exit 0 ;;
	oyun)
		[ -x "$ENGINE_DIR/xash3d" ] || hata "Önce kurulumu yapın: bash $0"
		[ -f "$PKG_KEEP/$CLIENT_PKG" ] || paketleri_hazirla
		oyun_dosyalarini_ekle "$OYUN_YOLU"
		kisayollari_yaz
		exit 0 ;;
esac

mkdir -p "$PREFIX"
chmod 700 "$PREFIX" 2>/dev/null || true   # sgoinfre başkalarına açık olabilir
noexec_kontrol

if [ "$ISLEM" = "guncelle" ]; then paketleri_hazirla 1; else paketleri_hazirla 0; fi

motoru_kur
istemciyi_kur
if oyun_kaynagi_bul "$LOCAL_GAME_SRC" >/dev/null 2>&1; then
	oyun_dosyalarini_ekle "$LOCAL_GAME_SRC"
elif ! oyun_dosyalari_var_mi; then
	yerel_zip_ac || uzak_zip_ac || true
fi
baslaticiyi_yaz
kisayollari_yaz

echo
if oyun_dosyalari_var_mi; then
	tamam "Kurulum tamamlandı! Yeni bir terminal açıp 'cs16' yazın (bu terminalde: $LAUNCHER)"
else
	uyari "Motor kuruldu ancak ORİJİNAL OYUN DOSYALARI henüz yok."
	echo "  'valve' ve 'cstrike' klasörlerini içeren klasörü ya da zip'i gösterin:"
	echo "      bash $SCRIPT_DIR/$(basename "$0") --oyun-ekle /yol/klasor_ya_da/oyun.zip"
	echo "  ya da betiğin yanına 'oyun.zip' koyup betiği tekrar çalıştırın."
fi
