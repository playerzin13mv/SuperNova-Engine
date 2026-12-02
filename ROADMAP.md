# Roadmap - SuperNova Engine

## 0.0.1 - Fundação (primeira versão)

Objetivo: o jogo abre no celular, cria a pasta e mostra o menu.

- [x] Projeto Haxe + HaxeFlixel configurado (Project.xml)
- [x] Build para Android funcionando
- [x] Build automático no GitHub Actions (gera o APK)
- [x] Pedido de permissão de armazenamento
- [x] Criação da pasta ".SuperNova Engine" no armazenamento do jogador
- [x] Subpastas: mods, exports, controls, logs
- [x] Tela inicial (InitState)
- [x] Menu principal básico
- [x] Sistema de logs simples
- [x] README e Roadmap

## 0.1.0 - Gameplay base

- [ ] Carregar chart (formato Psych) e tocar o Inst, com autoplay (em teste)
- [ ] Mod de teste incluído no jogo (música gerada)
- [ ] Opções de áudio: só Inst, Inst + Voices, ou Inst + VoicesPlayer + VoicesOpponent
- [ ] Detectar quais faixas existem na música e liberar só as opções possíveis
- [ ] Notas, input e sistema de score/rating
- [ ] Barra de vida, ícones e HUD
- [ ] Personagens com atlas Sparrow (spritesheet + XML)
- [ ] Menu de pausa e tela de resultados

## 0.2.0 - Controles de toque

- [ ] Hitbox (estilo Psych e Codename)
- [ ] Botões de seta (estilo V-Slice)
- [ ] Tela para trocar o tipo de controle
- [ ] Ajustar tamanho, opacidade e posição dos botões
- [ ] Salvar perfis em controls/

## 0.3.0 - Gerenciador de mods

- [ ] Detectar mods na pasta mods/
- [ ] Lista de mods com ativar/desativar
- [ ] Identificar o tipo do mod (V-Slice, Psych ou Codename)
- [ ] Metadados: nome, descrição, ícone

## 0.4.0 - Compatibilidade Psych Engine

- [ ] Estrutura de pastas do Psych (data, images, songs, weeks...)
- [ ] Charts e eventos do Psych
- [ ] Personagens e stages (JSON)
- [ ] Scripts Lua básicos
- [ ] Scripts HScript

## 0.5.0 - Compatibilidade V-Slice

- [ ] Metadata, chart e personagens no formato V-Slice
- [ ] Stages e variações de músicas
- [ ] Scripts HScript do V-Slice

## 0.6.0 - Compatibilidade Codename

- [ ] Estrutura de pastas do Codename
- [ ] Charts, personagens e stages
- [ ] Scripts HScript do Codename

## 0.7.0 - Ferramentas de criação

- [ ] Exportar mod como .zip direto do app
- [ ] Importar mod (.zip) pelo app
- [ ] Editor simples de chart
- [ ] Teste rápido de fase

## 0.8.0 - Editor de personagem

- [ ] Adicionar personagem e oponente em uma stage de teste
- [ ] Mover e redimensionar com toque (arrastar e pinça)
- [ ] Editar offsets das animações
- [ ] Pré-visualizar animações
- [ ] Salvar e carregar o JSON do personagem

## 1.0.0 - Lançamento

- [ ] Estabilidade e otimização para celulares fracos
- [ ] Tradução (PT-BR e EN)
- [ ] Tutorial dentro do app
- [ ] Documentação completa

## Ideias futuras

- [ ] Suporte a iOS
- [ ] Editor de stage
- [ ] Download de mods dentro do app
- [ ] Multiplayer local
