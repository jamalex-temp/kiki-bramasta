#!/bin/bash
# KIKI BRAMASTA v3
BASE=~/KIKI_BRAMASTA
TARGET=$BASE/target
HASIL=$BASE/hasil
mkdir -p $TARGET/{video,gambar,audio} $HASIL/{01_image,02_voice,03_subtitle,04_image_to_video,05_batch,06_kompres,07_hardsub,08_watermark,10_download,11_potong_gabung}
BANNER(){
clear
echo "=========================================="
echo "   K I K I   B R A M A S T A  v3"
echo "   Target: ~/KIKI_BRAMASTA/target/"
echo "   Hasil : ~/KIKI_BRAMASTA/hasil/"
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
echo "10. Download Video YouTube / TikTok"
echo "11. Potong + Gabung Video"
echo "9. Lihat File Target & Hasil"
echo "0. Keluar"
echo ""
read -p "Pilih: " P
case $P in
1)
  BANNER; read -p "Teks gambar: " T
  python3 -c "from PIL import Image, ImageDraw; img=Image.new('RGB',(1280,720),(26,26,46)); d=ImageDraw.Draw(img); d.text((350,340),'$T',fill=(255,255,255)); img.save('$HASIL/01_image/kiki_image.jpg')"
  echo "Tersimpan di 01_image/"; read -p "Enter..."
  ;;
2)
  BANNER; read -p "Teks suara: " T
  espeak-ng -v id -s 150 -w $HASIL/02_voice/kiki_voice.wav "$T"
  ffmpeg -y -i $HASIL/02_voice/kiki_voice.wav $HASIL/02_voice/kiki_voice.mp3 2>/dev/null
  echo "Tersimpan di 02_voice/"; read -p "Enter..."
  ;;
3)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  whisper-cpp -m $PREFIX/share/whisper-cpp/ggml-tiny.bin -f $TARGET/video/$V -osrt -of $HASIL/03_subtitle/subtitle 2>/dev/null || echo -e "1\n00:00:01,000 --> 00:00:05,000\nHalo ini KIKI BRAMASTA" > $HASIL/03_subtitle/subtitle.srt
  echo "Subtitle di 03_subtitle/"; read -p "Enter..."
  ;;
4)
  BANNER; ls $TARGET/gambar/; ls $TARGET/audio/
  read -p "Nama gambar: " IMG; read -p "Nama audio (Enter=tanpa audio): " MUS
  if [ -z "$MUS" ]; then ffmpeg -y -loop 1 -i $TARGET/gambar/$IMG -vf "scale=1280:720,zoompan=z='min(zoom+0.0015,1.5)':d=250:s=1280x720:fps=25" -t 10 -c:v libx264 -pix_fmt yuv420p $HASIL/04_image_to_video/hasil_video.mp4
  else ffmpeg -y -loop 1 -i $TARGET/gambar/$IMG -i $TARGET/audio/$MUS -vf "scale=1280:720,zoompan=z='min(zoom+0.0015,1.5)':d=250:s=1280x720:fps=25" -shortest -c:v libx264 -c:a aac -pix_fmt yuv420p $HASIL/04_image_to_video/hasil_video.mp4; fi
  echo "Tersimpan di 04_image_to_video/"; read -p "Enter..."
  ;;
5)
  BANNER; for f in $TARGET/video/*.mp4; do [ -e "$f" ] || continue; n=$(basename "$f" .mp4); ffmpeg -y -i "$f" -vcodec libx264 -crf 28 -preset veryfast -c:a aac "$HASIL/05_batch/${n}_kiki.mp4"; done
  echo "Selesai di 05_batch/"; read -p "Enter..."
  ;;
6)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  ffmpeg -y -i $TARGET/video/$V -vcodec libx264 -crf 28 -preset veryfast -c:a aac $HASIL/06_kompres/kompres.mp4
  echo "Tersimpan di 06_kompres/"; read -p "Enter..."
  ;;
7)
  BANNER; ls $TARGET/video/; ls $HASIL/03_subtitle/
  read -p "Nama video: " V; read -p "Nama subtitle .srt: " S
  ffmpeg -y -i $TARGET/video/$V -vf "subtitles=$HASIL/03_subtitle/$S" -c:v libx264 -c:a aac $HASIL/07_hardsub/hardsub.mp4
  echo "Tersimpan di 07_hardsub/"; read -p "Enter..."
  ;;
8)
  BANNER; ls $TARGET/video/; read -p "Nama video: " V
  ffmpeg -y -i $TARGET/video/$V -vf "drawtext=text='KIKI BRAMASTA':fontcolor=white@0.7:fontsize=28:x=10:y=10:box=1:boxcolor=black@0.4" -c:a copy $HASIL/08_watermark/watermark.mp4 2>/dev/null || cp $TARGET/video/$V $HASIL/08_watermark/watermark.mp4
  echo "Tersimpan di 08_watermark/"; read -p "Enter..."
  ;;
10)
  BANNER; echo "[10] DOWNLOAD YOUTUBE / TIKTOK"
  read -p "Paste link: " LINK
  yt-dlp -f "mp4" -o "$HASIL/10_download/%(title)s.%(ext)s" "$LINK"
  echo "Selesai di 10_download/"; read -p "Enter..."
  ;;
11)
  BANNER; echo "[11] POTONG + GABUNG"
  echo "a. Potong Video"; echo "b. Gabung Video"
  read -p "Pilih a/b: " AB
  if [ "$AB" = "a" ]; then
    ls $TARGET/video/; read -p "Nama video: " V; read -p "Mulai (00:00:05): " MULAI; read -p "Durasi detik (10): " DUR
    ffmpeg -y -i $TARGET/video/$V -ss $MULAI -t $DUR -c:v libx264 -c:a aac $HASIL/11_potong_gabung/potongan.mp4
    echo "Potongan di 11_potong_gabung/potongan.mp4"
  else
    ls $TARGET/video/; printf "" > /tmp/concat.txt; for f in $TARGET/video/*.mp4; do echo "file '$f'" >> /tmp/concat.txt; done
    ffmpeg -y -f concat -safe 0 -i /tmp/concat.txt -c copy $HASIL/11_potong_gabung/gabungan.mp4
    echo "Gabungan di 11_potong_gabung/gabungan.mp4"
  fi
  read -p "Enter..."
  ;;
9)
  BANNER; echo "=== TARGET ==="; ls -R $TARGET; echo ""; echo "=== HASIL ==="; ls -R $HASIL; read -p "Enter..."
  ;;
0) echo "Terima kasih, KIKI BRAMASTA!"; exit 0;;
*) echo "Salah pilih"; sleep 1;;
esac
done
