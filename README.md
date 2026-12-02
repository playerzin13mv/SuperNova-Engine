# SuperNova Engine

Engine de Friday Night Funkin' feita para celular. Crie, teste e exporte mods direto do telefone.

**Versão atual:** 0.0.1 (em desenvolvimento)

## O que é a SuperNova Engine?

A SuperNova Engine é uma engine de FNF feita do zero em Haxe + HaxeFlixel, exclusiva para dispositivos móveis (Android primeiro). A ideia central é permitir que qualquer pessoa teste e crie mods sem precisar de PC.

## Recursos planejados

- Compatibilidade com mods de V-Slice, Psych Engine e Codename Engine
- Controles de toque customizáveis:
  - Hitbox (estilo Psych e Codename)
  - Botões de seta (estilo V-Slice)
- Opções de áudio por música: só Inst, Inst + Voices, ou Inst + VoicesPlayer + VoicesOpponent
- Editor de personagem no próprio jogo (adicionar, mover, redimensionar)
- Exportação de mods (ou pegue a pasta e compacte)
- Pasta própria no armazenamento do jogador

## Pasta do jogo

Ao abrir o jogo pela primeira vez, a engine cria a pasta:

    .SuperNova Engine/
      mods/        mods instalados
      exports/     mods exportados (.zip)
      controls/    perfis de botões salvos
      logs/        logs e crash reports

O nome da pasta fica em uma constante (Constants.hx), fácil de mudar.

## Mods

Os mods ficam em mods/ dentro da pasta da engine, na estrutura do Psych Engine:

    mods/<nome do mod>/
      songs/<musica>/Inst.ogg
      songs/<musica>/Voices.ogg              (opcional)
      songs/<musica>/Voices-Player.ogg       (opcional)
      songs/<musica>/Voices-Opponent.ogg     (opcional)
      data/<musica>/<musica>.json            chart

Na primeira abertura, a engine instala o mod "SuperNova Test" com uma música de teste.

## Estrutura do projeto

    Project.xml              configuração do OpenFL/Lime
    setup-github.sh          cria o repositório no GitHub (Termux)
    build.sh                 envia, acompanha o build e salva o log de erro (Termux)
    source/Main.hx           ponto de entrada
    source/supernova/
      Constants.hx           nome, versão, pastas
      backend/               Logger, Conductor, ChartParser, SongLoader, AudioMode...
      gameplay/              Note e, em breve, Strum, Character...
      states/                telas (InitState, MenuState...)
      mobile/                StorageUtil, controles de toque
      ui/                    TouchButton e outros componentes
      compat/                camadas de compatibilidade
        vslice/
        psych/
        codename/
    assets/                  assets internos da engine
    docs/                    documentação
    .github/workflows/       build automático (GitHub Actions)

## Como compilar

O APK é gerado automaticamente pelo GitHub Actions (arquivo .github/workflows/android.yml).
A cada push na branch main, o APK fica disponível em Actions > Build Android > Artifacts.
Também dá para rodar na mão pelo botão "Run workflow".

Compilando localmente:

Requisitos: Haxe 4.3+, HaxeFlixel, Lime e OpenFL.

    haxelib install lime
    haxelib install openfl
    haxelib install flixel
    haxelib git extension-androidtools https://github.com/MAJigsaw77/extension-androidtools
    lime setup android
    lime build android

## Licença

A definir.

## Créditos

Feita com HaxeFlixel. Friday Night Funkin' pertence aos seus criadores originais (ninjamuffin99, PhantomArcade, Kawai Sprite e evilsk8r). Esta engine não é oficial.
