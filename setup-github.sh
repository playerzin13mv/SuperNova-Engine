#!/data/data/com.termux/files/usr/bin/bash
# Cria o repositório no GitHub e envia o projeto (rodar dentro da pasta do projeto).
set -e

USUARIO="playerzin13mv"
REPO="SuperNova-Engine"

pkg install -y git gh

# Login no GitHub (só na primeira vez). O escopo "workflow" é necessário para o Actions.
if ! gh auth status >/dev/null 2>&1; then
  gh auth login -s repo,workflow
fi

# Identidade do Git, se ainda não existir
git config --global user.name  >/dev/null || git config --global user.name  "$USUARIO"
git config --global user.email >/dev/null || git config --global user.email "$USUARIO@users.noreply.github.com"

[ -d .git ] || git init -b main
git add .
git commit -m "SuperNova Engine 0.0.1" || true

# Cria o repositório (público) e faz o push
gh repo create "$USUARIO/$REPO" --public --source=. --remote=origin --push

echo "Pronto! https://github.com/$USUARIO/$REPO/actions"
