#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Siteyi derle ve yayınla. Tek komut:
#     ./publish.sh "kısa değişiklik notu"
#
# Yaptığı iş sırayla: quarto render -> CNAME'i docs/ içine kopyala ->
# git commit -> git push. GitHub Pages docs/ klasörünü servis ettiği için
# push biter bitmez site güncellenir (genelde 1-2 dakika).
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")"

QUARTO="${QUARTO:-$HOME/.local/bin/quarto}"
if [ ! -x "$QUARTO" ]; then
  if command -v quarto >/dev/null 2>&1; then QUARTO="$(command -v quarto)"
  else echo "quarto bulunamadı. QUARTO=/yol/quarto ./publish.sh ile verin." >&2; exit 1; fi
fi

echo "==> render"
"$QUARTO" render

# Kendi alan adı: CNAME dosyası varsa çıktının içine kopyalanır.
# Yoksa site yine github.io adresinden yayınlanır, hiçbir şey kırılmaz.
if [ -f CNAME ]; then
  cp CNAME docs/CNAME
  echo "==> özel alan adı: $(cat CNAME)"
fi

if [ ! -d .git ]; then
  echo "Bu klasör henüz bir git deposu değil. Önce README.md'deki kurulum adımlarını yapın." >&2
  exit 1
fi

MSG="${1:-Siteyi güncelle}"
git add -A
if git diff --cached --quiet; then
  echo "==> değişiklik yok, commit atlanıyor"
else
  git commit -m "$MSG"
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "==> push"
  git push
  echo "==> tamam. Site 1-2 dakika içinde güncellenir."
else
  echo "==> uzak depo (origin) tanımlı değil, push atlandı."
fi
