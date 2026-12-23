# Cube World PT-BR | Steam

[Tradução no Nexus Mods](https://www.nexusmods.com/cubeworld/mods/51) · Windows 64 bits · Cube World 1.0.0-1

Este repositório documenta o instalador **1.1.2**. Para jogar, use o instalador do Nexus quando estiver disponível. Não execute o script isoladamente.

## O que muda no jogo

O instalador NSIS executa [install.ps1](install.ps1) com o PowerShell do Windows. O script confere o executável do jogo, verifica conflitos e cria uma cópia de segurança em `CubeWorld-PTBR-Backup-1`. Ele lê o hash de cubeworld.exe sem substituir o executável.

| Arquivo | Função |
| --- | --- |
| dict_en.xml | Dicionário em português |
| resource1.dat | Fonte adaptada para a tradução |
| Mods/LocalizationMod/PTBR.csv | Textos adicionais |
| Mods/LocalizationMod/config.txt | Seleção do arquivo PTBR.csv |
| Mods/LocalizationMod.dll | Módulo de localização |
| CubeModLoader.fip | Carregador personalizado que ativa apenas a tradução |

Outros mods ficam inativos com esse carregador. A fonte reaproveita alguns símbolos, o que pode afetar nomes e mensagens no chat.

Para restaurar os arquivos anteriores, feche o jogo e abra **Desinstalar-CubeWorld-PTBR.exe** na pasta do jogo. Guarde o backup. O script verifica as cópias e interrompe a restauração se detectar alterações inesperadas.

## Verificação

[Hashes dos seis arquivos](hashes.txt) · [Como inspecionar e compilar](BUILD.md) · [Créditos e licença de terceiros](Creditos.txt)

O script foi extraído do pacote original. O arquivo setup.nsi é uma reconstrução para revisão. Não temos o código original da interface NSIS nem o código exato do carregador adaptado. Os hashes permitem comparar arquivos. Não são um laudo antivírus.

## For Nexus Mods reviewers

This repository documents the 1.1.2 installer. The original PowerShell script is included byte for byte. The NSIS wrapper is a reconstruction for review only. See [BUILD.md](BUILD.md) for independent extraction, limitations and build steps. Game data and compiled dependencies are excluded.
