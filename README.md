# RPGym: Grindheim

Registro de treinos de musculação com um RPG de mesa por cima. O que você faz
na vida real (treinar, estudar, dormir, beber água, meditar) alimenta os
atributos do seu herói, num mundo dark fantasy em pixel art inspirado nas regras
do D&D 5e. Disponível em português (pt-BR) e inglês.

> Projeto pessoal em alfa. Versão web de teste:
> <https://hadriankalk.github.io/App-RPG-GYM/>

## O que tem hoje

- **Treino:** 71 exercícios com passo a passo, rotinas prontas e próprias, timer
  de descanso, recordes, histórico, calendário e sequência semanal.
- **Atividades e saúde:** Pomodoro, água, alimentação, sono e atividades
  personalizadas.
- **Herói:** atributos e níveis, classes que surgem do seu jeito de treinar,
  aparência em camadas, títulos e cosméticos.
- **Missões:** três por dia, com Inspiração como recompensa.
- **Combate:** turnos com d20, duelos, torneios, masmorras e 18 chefes semanais.
- **Modo História:** narrado offline por padrão, ou pela API do Gemini com a sua
  chave.
- **Seus dados:** ficam no aparelho; dá para exportar e importar um backup.

## Como rodar

Precisa do [Flutter](https://docs.flutter.dev/get-started/install) com Dart
3.14 ou mais novo.

```bash
flutter pub get
```

```bash
flutter run -d chrome
```

Troque `chrome` por `windows` ou pelo id de um celular (`flutter devices`).

### Narrador com IA (opcional)

Em **Configurações**, cole uma chave do
[Google AI Studio](https://aistudio.google.com/apikey). Ela fica salva só no
aparelho e não entra no backup. Sem chave, o app usa o narrador offline.

Com a IA ligada, o app envia ao Google os dados da ficha e os hábitos do dia
usados na narração.

## Desenvolvimento

```bash
flutter analyze
```

```bash
flutter test
```

Depois de mudar textos (`lib/l10n/arb/`):

```bash
flutter gen-l10n
```

Depois de mudar o banco de dados (Drift):

```bash
dart run build_runner build --delete-conflicting-outputs
```

A arte é gerada por código. Depois de mudar `tool/art/forge/` (Python 3):

```bash
python3 tool/art/forge/build.py
```

### Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `lib/core/game/` | regras do jogo, em Dart puro |
| `lib/data/` | banco de dados, catálogos e repositórios |
| `lib/features/` | telas, uma pasta por recurso |
| `lib/app/` | tema, rotas, componentes pixel art e nome do app |
| `lib/l10n/` | traduções |
| `tool/art/forge/` | gerador de personagens, cenários e ícones |
| `docs/` | estado, diário e decisões do projeto |

Regra central: **o motor decide, a interface mostra e a IA só narra.**

Antes de contribuir (pessoa ou agente de IA), leia [`AGENTS.md`](AGENTS.md) e
[`docs/STATUS.md`](docs/STATUS.md).

## Publicação

Cada envio para a `main` publica a versão web no GitHub Pages
(`.github/workflows/deploy-web.yml`).
