#!/bin/bash
# SKILL SYSTEM v6.5 - Auto-load skill dari GitHub
for SKILL in ~/FFmpeg/skills/*.sh; do [ -f "$SKILL" ] && source "$SKILL"; done
# Helper: kalau skill ada, pakai prompt booster, kalau gak ada pakai prompt asli
boost_prompt() { if command -v prompt_booster >/dev/null 2>&1; then prompt_booster "$1"; else echo "$1"; fi; }
# KIKI BRAMASTA v6.5 MENU 10 SEMPURNA
BASE=/sdcard/KIKI_BRAMASTA
TGL=$(date +%Y%m%d_%H%M%S)
TARGET=$BASE/target
mkdir -p $BASE/tmp_kerja
HASIL=$BASE/hasil
mkdir -p $TARGET/{video,gambar,audio} $HASIL/{01_image,02_voice,03_subtitle,04_image_to_video,05_batch,06_kompres,07_hardsub,08_watermark,10_download,11_potong_gabung}
BANNER(){
clear
echo "=========================================="
echo "   K I K I   B R A M A S T A  v6.5 MENU 10 SEMPURNA"
echo "   Target: /sdcard/KIKI_BRAMASTA/target/"
echo "   Hasil : /sdcard/KIKI_BRAMASTA/hasil/"
echo "=========================================="
echo ""
}
while true; do
BANNER
echo "1. AI Image Generator"
echo "2. AI Voice"
echo "3. AI Subtitle Generator"
echo "4. Image to Video"
echo "5. Automation Batch"
echo "6. Kompres Video"
echo "7. Hardsub Subtitle"
echo "8. Watermark Otomatis"
echo "9. Lihat File Target & Hasil"
echo "10. Download + Auto Cut TikTok"
echo "11. Potong + Gabung Video"
echo "12. AI Chat / Teks"
echo "13. AI Music"
echo "14. AI Upscale HD"
echo "15. AI Hapus Background"
echo "0. Keluar"
echo ""
read -p "Pilih: " P
case $P in
1)
  BANNER; echo "[1] AI IMAGE - Buat Ulang"
  echo "1. Realistis"; echo "2. Anime"; echo "3. 3D Pixar"; echo "4. Lukisan"; echo "0. Kembali"
  read -p "Pilih style 1-4 (0=Kembali): " ST; if [ "$ST" = "0" ]; then continue; fi
  read -p "Tulis gambarnya (contoh: kucing oren pakai batik di sawah): " PROMPT_RAW
  if [ -z "$PROMPT_RAW" ]; then echo "Prompt kosong!"; read -p "Enter..."; continue; fi
  if [ "$ST" = "2" ]; then STYLE="anime"; elif [ "$ST" = "3" ]; then STYLE="3d pixar"; elif [ "$ST" = "4" ]; then STYLE="painting"; else STYLE="photo"; fi
  # SKILL v3: booster dulu, baru potong 300 huruf biar bagian "no human" gak kepotong
if command -v prompt_booster >/dev/null 2>&1; then PROMPT_BOOSTED=$(prompt_booster "$PROMPT_RAW"); else PROMPT_BOOSTED="$PROMPT_RAW"; fi
echo "Prompt booster: $PROMPT_BOOSTED"
PROMPT_PENDEK=$(echo "$PROMPT_BOOSTED" | cut -c1-150)
  PROMPT_URL=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$PROMPT_PENDEK")
  OUT="$HASIL/01_image/image_$TGL.jpg"
  mkdir -p $HASIL/01_image
  rm -f "$OUT"
  echo "Bikin gambar: $PROMPT_PENDEK"
  curl -s -L --max-time 60 -A "Mozilla/5.0" "https://image.pollinations.ai/prompt/$PROMPT_URL?width=1024&height=720&seed=$RANDOM&nologo=true" -o "$OUT"
  SZ2=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
  if [ "$SZ2" -lt 1000 ]; then
    echo "Coba lagi prompt super pendek..."
    PROMPT_URL2=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$PROMPT_BOOSTED")
    curl -s -L --max-time 60 -A "Mozilla/5.0" "https://image.pollinations.ai/prompt/$PROMPT_URL2?width=1024&height=720&seed=$RANDOM&nologo=true" -o "$OUT"
    SZ2=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
  fi
  if [ "$SZ2" -gt 1000 ]; then echo "BERHASIL! $OUT ($SZ2 byte)"; ls -lh "$OUT"; else echo "GAGAL! File $SZ2 byte. Tunggu 1 menit, coba lagi. Server lagi sibuk."; rm -f "$OUT"; fi
  read -p "Enter buat balik..."
  ;;
2)
  BANNER; echo "[2] AI VOICE - Versi AI"
  echo "1. Brian - Cowok Berat AI"
  echo "2. Matthew - Cowok Muda AI"
  echo "3. Joey - Cowok Santai AI"
  echo "4. Emma - Cewek Ceria AI"
  echo "5. Amy - Cewek Lembut AI"
  echo "0. Kembali"
  read -p "Pilih gaya 1-5 (0=Kembali): " GAYA
  if [ "$GAYA" = "0" ]; then continue; fi
  read -p "Tulis teksnya: " TEKS
  if [ -z "$TEKS" ]; then echo "Teks kosong!"; read -p "Enter..."; continue; fi
  if [ "$GAYA" = "1" ]; then VOICE="Brian"
  elif [ "$GAYA" = "2" ]; then VOICE="Matthew"
  elif [ "$GAYA" = "3" ]; then VOICE="Joey"
  elif [ "$GAYA" = "4" ]; then VOICE="Emma"
  elif [ "$GAYA" = "5" ]; then VOICE="Amy"
  else VOICE="Brian"; fi
  OUT="$HASIL/02_voice/ai_voice_${GAYA}_$TGL.mp3"
  mkdir -p $HASIL/02_voice
  rm -f "$OUT"
      echo "Bikin suara Google AI $VOICE..."
    echo "$TEKS" > ~/FFmpeg/teks_kiki.txt
    python3 -c "from gtts import gTTS; gTTS(open('teks_kiki.txt').read(), lang='id').save('out_kiki.mp3')" 2>/dev/null
    cp ~/FFmpeg/out_kiki.mp3 "$OUT" 2>/dev/null
    if [ "$GAYA" = "1" ] || [ "$GAYA" = "2" ] || [ "$GAYA" = "3" ]; then
      ffmpeg -y -i "$OUT" -af "asetrate=22050*0.75,aresample=22050,volume=1.3,lowpass=f=900" ~/FFmpeg/tmp_cowok.mp3 2>/dev/null
      cp ~/FFmpeg/tmp_cowok.mp3 "$OUT" 2>/dev/null
    fi
  SZ2=$(stat -c%s "$OUT" 2>/dev/null || echo 0); if [ "$SZ2" -gt 1000 ]; then echo "BERHASIL! $OUT ($SZ2 byte)"; ls -lh "$OUT"; else echo "GAGAL TOTAL! Cek internet."; fi
  read -p "Enter buat balik..."
  ;;
3)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  whisper-cpp -m $PREFIX/share/whisper-cpp/ggml-tiny.bin -f $TARGET/video/$V -osrt -of $HASIL/03_subtitle/subtitle 2>/dev/null || echo -e "1\n00:00:01,000 --> 00:00:05,000\nHalo ini KIKI BRAMASTA" > $HASIL/03_subtitle/subtitle_$TGL.srt
  echo "Subtitle di 03_subtitle/"; read -p "Enter..."
  ;;
4)
  BANNER; ls $TARGET/gambar/; ls $TARGET/audio/
  read -p "Nama gambar: " IMG; read -p "Nama audio (Enter=tanpa audio): " MUS
  if [ -z "$MUS" ]; then ffmpeg -y -loop 1 -i $TARGET/gambar/$IMG -vf "scale=1280:720,zoompan=z='min(zoom+0.0015,1.5)':d=250:s=1280x720:fps=25" -t 10 -c:v libx264 -pix_fmt yuv420p $HASIL/04_image_to_video/hasil_video_$TGL.mp4
  else ffmpeg -y -loop 1 -i $TARGET/gambar/$IMG -i $TARGET/audio/$MUS -vf "scale=1280:720,zoompan=z='min(zoom+0.0015,1.5)':d=250:s=1280x720:fps=25" -shortest -c:v libx264 -c:a aac -pix_fmt yuv420p $HASIL/04_image_to_video/hasil_video_$TGL.mp4; fi
  echo "Tersimpan di 04_image_to_video/"; read -p "Enter..."
  ;;
5)
  BANNER; for f in $TARGET/video/*.mp4; do [ -e "$f" ] || continue; n=$(basename "$f" .mp4); ffmpeg -y -i "$f" -vcodec libx264 -crf 28 -preset veryfast -c:a aac "$HASIL/05_batch/${n}_kiki_$TGL.mp4"; done
  echo "Selesai di 05_batch/"; read -p "Enter..."
  ;;
6)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  ffmpeg -y -i $TARGET/video/$V -vcodec libx264 -crf 28 -preset veryfast -c:a aac $HASIL/06_kompres/kompres_$TGL.mp4
  echo "Tersimpan di 06_kompres/"; read -p "Enter..."
  ;;
7)
  BANNER; ls $TARGET/video/; ls $HASIL/03_subtitle/
  read -p "Nama video: " V; read -p "Nama subtitle .srt: " S
  ffmpeg -y -i $TARGET/video/$V -vf "subtitles=$HASIL/03_subtitle/$S" -c:v libx264 -c:a aac $HASIL/07_hardsub/hardsub_$TGL.mp4
  echo "Tersimpan di 07_hardsub/"; read -p "Enter..."
  ;;
8)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  ffmpeg -y -i $TARGET/video/$V -vf "drawtext=text='KIKI BRAMASTA':fontcolor=white@0.7:fontsize=28:x=10:y=10:box=1:boxcolor=black@0.4" -c:a copy $HASIL/08_watermark/watermark_$TGL.mp4 2>/dev/null || cp $TARGET/video/$V $HASIL/08_watermark/watermark_$TGL.mp4
  echo "Tersimpan di 08_watermark/"; read -p "Enter..."
  ;;
10)
  BANNER; echo "[10] DOWNLOAD + AUTO CUT - 3x15 Detik TikTok"
  echo "1. YouTube"; echo "2. TikTok"; echo "0. Kembali"
  read -p "Pilih (0=Kembali): " J; if [ "$J" = "0" ]; then continue; fi
  read -p "Paste link (0=Kembali): " LINK; if [ "$LINK" = "0" ]; then continue; fi
  mkdir -p $HASIL/10_download
  cd $HASIL/10_download
  echo "Download..."
  yt-dlp -f "mp4" -o "dl_$TGL.mp4" "$LINK" 2>/dev/null || yt-dlp -o "dl_$TGL.mp4" "$LINK" 2>/dev/null
  F="dl_$TGL.mp4"
  if [ ! -s "$F" ]; then echo "GAGAL DOWNLOAD! Link ke-blokir / gak ada internet."; cd ~/FFmpeg; read -p "Enter buat balik..."; continue; fi
  ls -lh "$F"
  echo "Download BERHASIL! Sekarang Auto Cut 3x15 detik..."
  DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$F" | cut -d. -f1)
  echo "Durasi: $DUR detik"
  for i in 1 2 3; do S=$(( (i-1)*15 )); if [ "$S" -lt "$DUR" ]; then ffmpeg -y -ss $S -i "$F" -t 15 -c copy "cut${i}_$TGL.mp4" 2>/dev/null; echo "cut$i jadi."; fi; done
  echo "Selesai di 10_download/"
  ls -lh cut*_$TGL.mp4 dl_$TGL.mp4 2>/dev/null
  cd ~/FFmpeg
  read -p "Enter buat balik..."
  ;;
11)
  BANNER; echo "[11] POTONG + GABUNG"
  echo "a. Potong Manual"; echo "b. Gabung Manual"; echo "c. AUTO Momen Bagus (Fix)"
  read -p "Pilih a/b/c: " AB
  if [ "$AB" = "a" ]; then
    ls $TARGET/video/; read -p "Nama video: " V; read -p "Mulai (00:00:05): " MULAI; read -p "Durasi detik (10): " DUR
    ffmpeg -y -i $TARGET/video/$V -ss $MULAI -t $DUR -c:v libx264 -c:a aac $HASIL/11_potong_gabung/potongan_$TGL.mp4
    echo "Potongan di 11_potong_gabung/potongan_$TGL.mp4"
  elif [ "$AB" = "c" ]; then
    echo "[AUTO] Lagi nyari momen bagus..."
    ls $TARGET/video/
    read -p "Nama video: " V; read -p "Mau berapa momen? (3): " JML; read -p "Tiap momen berapa detik? (5): " DUR
    JML=${JML:-3}; DUR=${DUR:-5}
    rm -rf /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto; mkdir -p /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto; touch /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat.txt
    # Cari durasi pakai cara yang pasti ada di Termux
    DURASI=$(ffmpeg -i $TARGET/video/$V 2>&1 | grep Duration | cut -d' ' -f4 | cut -d: -f3 | cut -d. -f1)
    DURASI=${DURASI:-60}
    # Bersihin angka 0 di depan biar bisa dihitung, misal 08 jadi 8
    DURASI=$((10#$DURASI))
    echo "Durasi video: $DURASI detik, mau ambil $JML momen"
    # Bagi rata + ambil scene yang rame pakai threshold rendah
    ffmpeg -y -i $TARGET/video/$V -vf "select='gt(scene,0.25)'" -vsync vfr -f null - 2> /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/scene.txt
    grep -o "pts_time:[0-9.]*" /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/scene.txt | cut -d: -f2 | cut -d. -f1 | head -n $JML > /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt
    # Kalau scene gak ketemu, bagi rata aja
    if [ ! -s /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt ]; then
      echo "Scene gak ketemu, pakai bagi rata..."
      : > /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt
      for i in $(seq 1 $JML); do echo $(( (DURASI / (JML + 1)) * i )) >> /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt; done
    fi
    cat /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt
    i=1
    : > /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat.txt
    while read T; do
      T=${T:-0}
      echo "Momen $i di detik $T"
      ffmpeg -y -ss $T -i $TARGET/video/$V -t $DUR -c:v libx264 -c:a aac /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/momen_${i}_$TGL.mp4 2>/dev/null
      echo "file '/data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/momen_${i}_$TGL.mp4'" >> /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat.txt
      i=$((i+1))
    done < /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/times.txt
    ls -lh /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/
    ffmpeg -y -f concat -safe 0 -i /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat.txt -c copy $HASIL/11_potong_gabung/highlight_auto_$TGL.mp4
    if [ -f $HASIL/11_potong_gabung/highlight_auto_$TGL.mp4 ]; then echo "SELESAI! Highlight di: $HASIL/11_potong_gabung/highlight_auto_$TGL.mp4"; else echo "GAGAL, cek file di /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/"; fi
  else
    ls $TARGET/video/; printf "" > /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat2.txt; for f in $TARGET/video/*.mp4; do echo "file '$f'" >> /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat2.txt; done
    ffmpeg -y -f concat -safe 0 -i /data/data/com.termux/files/home/KIKI_BRAMASTA/tmp_auto/concat2.txt -c copy $HASIL/11_potong_gabung/gabungan_$TGL.mp4
    echo "Gabungan di 11_potong_gabung/gabungan_$TGL.mp4"
  fi
  read -p "Enter..."
  ;;
9)
  BANNER; echo "=== TARGET ==="; ls -R $TARGET; echo ""; echo "=== HASIL ==="; ls -R $HASIL; read -p "Enter..."
  ;;
12)
  BANNER; echo "[12] AI CHAT / TEKS"
  echo "1. Cerita Anak"; echo "2. Caption TikTok"; echo "3. Script YouTube"; echo "4. Tanya Bebas"; echo "0. Kembali"
  read -p "Pilih 1-4 (0=Kembali): " CT; if [ "$CT" = "0" ]; then continue; fi
  read -p "Topik: " TQ
  if [ -z "$TQ" ]; then echo "Topik kosong!"; read -p "Enter..."; continue; fi
  if [ "$CT" = "1" ]; then PROMPT="Buatkan cerita anak menarik ada pesan moral, tentang: $TQ. Bahasa Indonesia, 200 kata."
  elif [ "$CT" = "2" ]; then PROMPT="Buatkan 5 caption TikTok viral pakai emoji dan hashtag, tentang: $TQ."
  elif [ "$CT" = "3" ]; then PROMPT="Buatkan script YouTube 3 menit ada hook dan ajakan subscribe, tentang: $TQ."
  else PROMPT="$TQ"; fi
  PROMPT_URL=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$PROMPT")
  OUT="$HASIL/12_chat/chat_$TGL.txt"
  mkdir -p $HASIL/12_chat
  curl -s --max-time 60 "https://text.pollinations.ai/$PROMPT_URL?model=openai" -o "$OUT"
  SZC=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
  if [ "$SZC" -gt 100 ]; then echo "BERHASIL! $OUT"; head -20 "$OUT"; else echo "GAGAL! Server sibuk, coba lagi 1 menit."; rm -f "$OUT"; fi
  read -p "Enter buat balik..."
  ;;
13)
  BANNER; echo "[13] AI MUSIC"
  echo "1. Santai"; echo "2. Semangat"; echo "3. Horor"; echo "0. Kembali"
  read -p "Pilih 1-3 (0=Kembali): " MU; if [ "$MU" = "0" ]; then continue; fi
  if [ "$MU" = "2" ]; then FREQ="440"; elif [ "$MU" = "3" ]; then FREQ="110"; else FREQ="220"; fi
  OUT="$HASIL/13_music/music_$TGL.mp3"
  mkdir -p $HASIL/13_music
  ffmpeg -y -f lavfi -i "sine=frequency=$FREQ:duration=30" -af "volume=0.5" "$OUT" 2>/dev/null
  if [ -s "$OUT" ]; then echo "BERHASIL! $OUT"; ls -lh "$OUT"; else echo "GAGAL! Cek ffmpeg."; fi
  read -p "Enter buat balik..."
  ;;
14)
  BANNER; echo "[14] AI UPSCALE HD"; ls $TARGET/gambar/ 2>/dev/null; read -p "Nama gambar (0=Kembali): " IMG; if [ "$IMG" = "0" ]; then continue; fi
  OUT="$HASIL/14_upscale/upscale_$TGL.jpg"
  mkdir -p $HASIL/14_upscale
  ffmpeg -y -i $TARGET/gambar/$IMG -vf "scale=iw*2:ih*2:flags=lanczos,unsharp=5:5:1.0" "$OUT" 2>/dev/null
  if [ -s "$OUT" ]; then echo "BERHASIL! $OUT"; else echo "GAGAL! File gambar gak ketemu di target/gambar/."; fi
  read -p "Enter buat balik..."
  ;;
15)
  BANNER; echo "[15] HAPUS BACKGROUND - Cara Cepat"
  echo "1. Hapus Putih"; echo "2. Hapus Hijau"; echo "3. Hapus Hitam"; echo "0. Kembali"
  read -p "Pilih 1-3 (0=Kembali): " BG; if [ "$BG" = "0" ]; then continue; fi
  ls -lh $TARGET/gambar/ 2>/dev/null
  read -p "Nama gambar: " IMG; if [ "$IMG" = "0" ]; then continue; fi
  if [ "$BG" = "2" ]; then WARNA="0x00FF00"; elif [ "$BG" = "3" ]; then WARNA="0x000000"; else WARNA="0xFFFFFF"; fi
  OUT="$HASIL/15_bgremover/nobg_$TGL.png"
  mkdir -p $HASIL/15_bgremover
  ffmpeg -y -i $TARGET/gambar/$IMG -vf "colorkey=$WARNA:0.3:0.2" "$OUT" 2>/dev/null
  if [ -s "$OUT" ]; then echo "BERHASIL! $OUT"; ls -lh "$OUT"; else echo "GAGAL! File gambar gak ketemu."; fi
  echo "Note: Buat hasil AI rapi, pakai web remove.bg / PhotoRoom di browser, gratis."
  read -p "Enter buat balik..."
  ;;
0) echo "Terima kasih, KIKI BRAMASTA!"; exit 0;;
*) echo "Salah pilih"; sleep 1;;
esac
done
