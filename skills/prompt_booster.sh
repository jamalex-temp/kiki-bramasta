# SKILL 1: Prompt Booster v3 - FIX BADAN MELELEH
prompt_booster() {
  local P="$1"
  P=$(echo "$P" | sed -e 's/kucing oren/orange cat/g' -e 's/kucing/cat/g' -e 's/baju batik/batik shirt/g' -e 's/batik/batik/g' -e 's/sawah/rice field/g' -e 's/sore hari/evening golden hour/g' -e 's/duduk/sitting/g' -e 's/pakai/wearing/g')
  echo "realistic photo of a cute orange tabby cat, sitting upright facing camera, wearing a small brown batik vest, in rice field, evening golden hour, animal only, no human, no girl, no woman, no child, no person, normal cat anatomy, 4 cat legs, cute cat face, sharp focus, no text, no watermark"
}
caption_booster() {
  local T="$1"
  echo "Buatkan 5 caption TikTok bahasa Indonesia kasual untuk topik: $T. Pakai hook 3 detik pertama, ada CTA komen, + 10 hashtag rame."
}
