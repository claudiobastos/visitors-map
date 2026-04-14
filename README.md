# Gerador de mapa para visitantes

SPA estática (Vite + React + TypeScript) para o épico descrito em `SPEC.md`, com design alinhado a `DESIGN.md` e plano de implementação em `docs/superpowers/plans/`. O repositório contém o **scaffold** (app mínima, lint, testes e build); as funcionalidades do mapa e fluxos criador/visitante seguem o plano.

## Pré-requisitos

- **Node.js 22+** e npm **ou** apenas **Docker** (recomendado se no seu ambiente `npm`/`node` estiverem apontados para `docker run -it`, o que exige TTY e quebra em scripts não interativos).

## Como testar (rápido)

Na raiz do repositório:

```bash
npm ci
npm run test -- run
```

- **`npm run test`** — modo watch (reexecuta ao guardar ficheiros).
- **`npm run test -- run`** — uma única execução (ideal para CI e verificação local).

Com Makefile:

```bash
make install   # npm ci
make test      # vitest em modo run
make check     # lint + testes + build
```

## Desenvolvimento local

```bash
npm ci
npm run dev
```

Abre o endereço indicado no terminal (por omissão `http://127.0.0.1:5173`).

Com Docker (Node 22 Alpine), sem depender do `npm` do host:

```bash
docker run --rm -it -p 5173:5173 \
  -v "$(pwd):/app" -w /app node:22-alpine \
  sh -c "npm ci && npm run dev -- --host 0.0.0.0 --port 5173"
```

Para **só validar** lint, testes e build (sem TTY interativo):

```bash
docker run --rm -v "$(pwd):/app" -w /app node:22-alpine \
  sh -c "npm ci && npm run lint && npm run test -- run && npm run build"
```

## Qualidade (lint e build)

```bash
npm run lint      # ESLint (TypeScript + React)
npm run build     # tsc + bundle de produção em dist/
npm run preview   # servir a pasta dist/ localmente
```

## CI (integração contínua)

Crie o ficheiro **`.github/workflows/ci.yml`** no repositório com o conteúdo abaixo (o ambiente de edição automática pode bloquear a criação direta de workflows; copiar/colar no GitHub ou no editor local é seguro porque **não** usa inputs dinâmicos do GitHub em comandos `run:`).

O pipeline corre em **push** e **pull request** para `main` e ramos `cursor/**`:

1. `npm ci`
2. `npm run lint`
3. `npm run test -- run`
4. `npm run build`
5. Publica o artefacto **`dist/`** no resumo do job.

```yaml
name: CI

on:
  push:
    branches: [main, 'cursor/**']
  pull_request:
    branches: [main]

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: npm
      - name: Instalar dependências
        run: npm ci
      - name: Lint
        run: npm run lint
      - name: Testes
        run: npm run test -- run
      - name: Build de produção
        run: npm run build
      - name: Artefatos (SPA estática)
        uses: actions/upload-artifact@v4
        with:
          name: dist
          path: dist/
```

Para replicar localmente o mesmo pipeline:

```bash
make check
```

## CD (entrega / deploy)

Não há deploy automático neste repositório; o output de produção é a pasta **`dist/`** após `npm run build`. Opções típicas:

| Destino | Resumo |
|--------|--------|
| **GitHub Pages** | Workflow extra que, em `push` a `main`, faz `npm ci && npm run build` e publica `dist/` com `actions/upload-pages-artifact` / `deploy-pages`. |
| **Object storage + CDN** | Enviar o conteúdo de `dist/` para um bucket (ex.: S3, R2, GCS) e servir por HTTPS com cache. |
| **Netlify / Vercel / Cloudflare Pages** | Ligar o repositório, definir comando de build `npm run build` e diretório de publicação `dist`. |

Qualquer destes fluxos deve usar **Node 22** (ou a mesma versão do CI) e **`npm ci`** em builds reprodutíveis.

## Estrutura útil

| Caminho | Conteúdo |
|---------|----------|
| `SPEC.md` | Requisitos do produto |
| `DESIGN.md` | Tokens e diretrizes de UI |
| `docs/superpowers/plans/` | Plano de implementação detalhado |
| `src/` | Código da aplicação |
| `tests/` | Testes Vitest |

## Estado do trabalho

O scaffold está **completo**: lint, testes e **build de produção** passam (incluindo `vite.config.ts` com Vitest e tipos Node). As funcionalidades do mapa, partilha por URL e impressão A4 implementam-se conforme o plano em `docs/superpowers/plans/`.
