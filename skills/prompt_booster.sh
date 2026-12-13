# SKILL 1: Prompt Booster v4 - PENDEK TAPI GALAK, biar Pollinations gak nolak
prompt_booster() {
  local P="$1"
  # Deteksi kucing
  if echo "$P" | grep -qi "kucing\|cat"; then
    echo "orange cat, batik vest, rice field, evening, no human no person, photorealistic, cute cat face"
  else
    # Buat topik lain, pakai prompt asli + penegas pendek
    echo "$P, photorealistic, no text, no watermark"
  fi
}
caption_booster() {
  local T="$1"
  echo "Buatkan 5 caption TikTok bahasa Indonesia kasual untuk topik: $T. Pakai hook 3 detik pertama, ada CTA komen, + 10 hashtag rame."
}
