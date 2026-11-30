#!/data/data/com.termux/files/usr/bin/bash
# Envia o projeto pro GitHub, acompanha o build e, se falhar, salva o log do erro.
# Uso: bash build.sh "mensagem do commit"

REPO="playerzin13mv/SuperNova-Engine"
MSG="${1:-Atualização}"

OUT="$HOME/storage/downloads"
[ -d "$OUT" ] || OUT="$HOME"
LOG="$OUT/supernova-build-log.txt"
FULL="$OUT/supernova-build-full.txt"

git add -A
git commit -m "$MSG" || echo "(nada novo para commitar)"
git push || { echo "Erro no push."; exit 1; }

SHA=$(git rev-parse HEAD)
echo "Procurando o build do commit ${SHA:0:7}..."
RUN_ID=""
for i in 1 2 3 4 5 6 7 8; do
  RUN_ID=$(gh run list --repo "$REPO" --commit "$SHA" --limit 1 --json databaseId -q '.[0].databaseId' 2>/dev/null)
  [ -n "$RUN_ID" ] && break
  sleep 5
done
[ -z "$RUN_ID" ] && { echo "Não achei o build. Veja em github.com/$REPO/actions"; exit 1; }

echo "Build $RUN_ID rodando (leva uns 10 a 20 min). Pode deixar o Termux aberto..."
if gh run watch "$RUN_ID" --repo "$REPO" --exit-status >/dev/null 2>&1; then
  echo "BUILD OK!"
  gh run download "$RUN_ID" --repo "$REPO" -n SuperNova-Engine-APK -D "$OUT/SuperNova-APK" \
    && echo "APK salvo em: $OUT/SuperNova-APK"
  exit 0
fi

echo "BUILD FALHOU. Gerando log..."
gh run view "$RUN_ID" --repo "$REPO" --log-failed 2>&1 | sed -E 's/^[^\t]*\t[^\t]*\t[0-9T:.-]+Z //' > "$FULL"

{
  echo "== SuperNova build $RUN_ID | commit ${SHA:0:7} =="
  echo
  echo "-- Linhas de erro --"
  grep -n -i -E "error|failed|not found|cannot find|exception|symbol:|location:" "$FULL" \
    | grep -v -i -E "deprecat|warning" | tail -n 25
  echo
  echo "-- Final do log --"
  tail -n 30 "$FULL"
} > "$LOG"

echo
echo "================ RESUMO DO ERRO ================"
cat "$LOG"
echo "================================================"
echo "Log salvo em: $LOG"
echo "Log completo: $FULL"
