# SKILL 2: Auto Potong Watermark v1
auto_crop_watermark() {
  local F="$1"
  if [ -f "$F" ]; then
    local OUT="${F%.jpg}_nolewat.jpg"
    ffmpeg -y -i "$F" -vf "crop=iw:ih*0.95:0:0" "$OUT" 2>/dev/null
    if [ -s "$OUT" ]; then echo "$OUT"; else echo "$F"; fi
  else
    echo "$F"
  fi
}
