# SKILL 4: Llama.cpp - AI Lokal Offline
LLAMA_BIN="$HOME/FFmpeg/llama.cpp/build/bin/llama-cli"
LLAMA_MODEL="$HOME/FFmpeg/models/qwen-0.5b.gguf"
kiki_llama_caption() {
  "$LLAMA_BIN" -m "$LLAMA_MODEL" -p "Buatkan 1 caption TikTok singkat, lucu, gaya anak muda, pakai hook, akhiri dengan pertanyaan buat komen. Topik: $*. Caption saja:" -n 80 --temp 0.8 2>/dev/null | tail -8
}
kiki_llama_tanya() {
  "$LLAMA_BIN" -m "$LLAMA_MODEL" -p "Jawab singkat 2 kalimat saja. Pertanyaan: $*" -n 100 --temp 0.3 2>/dev/null | tail -10
}
