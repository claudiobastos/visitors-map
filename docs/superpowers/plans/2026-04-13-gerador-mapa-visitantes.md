# Plano de implementação: Gerador de mapa para visitantes

> **Para workers agenticos:** SUB-SKILL OBRIGATÓRIA: use `superpowers:subagent-driven-development` (recomendado) ou `superpowers:executing-plans` para implementar este plano passo a passo. Os passos usam sintaxe de checkbox (`- [ ]`) para acompanhamento.

**Objetivo:** Entregar uma SPA estática (sem backend) que permita a criadores de evento configurar um mapa imprimível e compartilhar um link com visitantes, que preenchem dados de saúde de emergência e imprimem um mapa A4 paisagem com seções de evento e saúde.

**Arquitetura:** Estado serializado no link (query ou fragmento) com compressão e validação no cliente; mapa interativo com biblioteca leve (Leaflet + tiles OSM ou estilo similar) e consultas públicas a APIs de geocodificação/POI (Nominatim/Overpass) com limites de uso e fallback manual de coordenadas; layout de impressão dedicado em CSS Grid alinhado ao `DESIGN.md` (contraste, tipografia, sem “template genérico”).

**Stack sugerida:** React 18 + TypeScript + Vite, React Router, Zod, `lz-string` ou `fflate` para compactação Base64 na URL, Leaflet + `react-leaflet`, Vitest + Testing Library, ESLint + Prettier, Docker Compose (Node Alpine) para desenvolvimento, Makefile para alvos repetíveis.

---

## Estrutura de arquivos (visão geral)

| Caminho | Responsabilidade |
|---------|------------------|
| `package.json` | Scripts, dependências |
| `vite.config.ts` | Build SPA, alias `@/` |
| `tsconfig.json` / `tsconfig.node.json` | TS estrito |
| `eslint.config.js` | Lint |
| `docker-compose.yml` | Serviço `web` dev (Vite) |
| `Dockerfile` | Imagem dev Alpine com Node |
| `Makefile` | `make install`, `make dev`, `make lint`, `make test` |
| `index.html` | Entrada HTML |
| `src/main.tsx` | Bootstrap React |
| `src/App.tsx` | Rotas de alto nível |
| `src/routes/*` | Páginas criador, visitante, impressão |
| `src/domain/types.ts` | Tipos `EventPayload`, `VisitorPayload`, `MapPreferences` |
| `src/domain/schema.ts` | Schemas Zod + versão do payload |
| `src/lib/urlState.ts` | Codificar/decodificar estado na URL |
| `src/lib/geocoding.ts` | Nominatim (fetch + User-Agent / identificador) |
| `src/lib/pois.ts` | Overpass para farmácias/restaurantes no bbox |
| `src/components/map/EventMap.tsx` | Mapa, marcadores, camada de rótulos opcional |
| `src/components/print/PrintLayout.tsx` | Grid A4 paisagem 2/3 + 1/6 + 1/6 |
| `src/styles/tokens.css` | Tokens do `DESIGN.md` (cores, tipografia) |
| `src/styles/print.css` | `@media print` |
| `tests/setup.ts` | Vitest + RTL |
| `tests/urlState.test.ts` | Codec URL |
| `tests/schema.test.ts` | Validação |

Arquivos que mudam juntos ficam por domínio (`domain/`, `lib/`, `components/`).

---

### Tarefa 1: Scaffold do projeto e qualidade

**Arquivos:**
- Criar: `package.json`, `vite.config.ts`, `tsconfig.json`, `tsconfig.node.json`, `index.html`, `src/main.tsx`, `src/vite-env.d.ts`
- Criar: `eslint.config.js`, `.prettierrc` (se necessário)
- Criar: `vitest.config.ts`, `tests/setup.ts`
- Criar: `Makefile`, `docker-compose.yml`, `Dockerfile`

- [ ] **Passo 1.1: Inicializar Vite React-TS**

```bash
npm create vite@latest . -- --template react-ts
```

(Em diretório já com `SPEC.md`, preferir criar ficheiros manualmente ou `npm create` numa pasta temporária e mover, para não apagar documentos.)

- [ ] **Passo 1.2: Instalar dependências de teste e lint**

```bash
npm install -D vitest @testing-library/react @testing-library/jest-dom jsdom @vitejs/plugin-react eslint typescript-eslint eslint-plugin-react-hooks eslint-plugin-react-refresh prettier
```

- [ ] **Passo 1.3: Escrever teste de fumo da suíte**

Criar `tests/smoke.test.ts`:

```typescript
import { describe, it, expect } from 'vitest';

describe('suite', () => {
  it('runs', () => {
    expect(true).toBe(true);
  });
});
```

- [ ] **Passo 1.4: Executar testes**

```bash
npx vitest run
```

Esperado: PASS.

- [ ] **Passo 1.5: Configurar ESLint e correr**

```bash
npx eslint . --max-warnings 0
```

- [ ] **Passo 1.6: Makefile mínimo**

`Makefile`:

```makefile
.PHONY: install dev lint test
install:
	npm ci
dev:
	npm run dev -- --host 0.0.0.0 --port 5173
lint:
	npm run lint
test:
	npm run test -- run
```

- [ ] **Passo 1.7: Docker Compose (dev)**

`Dockerfile` (multi-stage opcional; dev com Alpine):

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci
COPY . .
EXPOSE 5173
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0", "--port", "5173"]
```

`docker-compose.yml`:

```yaml
services:
  web:
    build: .
    ports:
      - "5173:5173"
    volumes:
      - .:/app
      - /app/node_modules
```

- [ ] **Passo 1.8: Commit**

```bash
git add .
git commit -m "chore: scaffold vite react-ts com vitest, eslint e docker dev"
```

---

### Tarefa 2: Modelo de domínio e validação (Zod)

**Arquivos:**
- Criar: `src/domain/types.ts`
- Criar: `src/domain/schema.ts`
- Testar: `tests/schema.test.ts`

- [ ] **Passo 2.1: Teste — schema mínimo rejeita payload vazio**

`tests/schema.test.ts`:

```typescript
import { describe, it, expect } from 'vitest';
import { eventPayloadSchema } from '../src/domain/schema';

describe('eventPayloadSchema', () => {
  it('falha sem nome do evento', () => {
    const r = eventPayloadSchema.safeParse({ version: 1 });
    expect(r.success).toBe(false);
  });
});
```

Executar: `npx vitest run tests/schema.test.ts` — esperado: FAIL (módulo/schema inexistentes).

- [ ] **Passo 2.2: Implementar tipos e schema**

`src/domain/types.ts`:

```typescript
export type LatLng = { lat: number; lng: number };

export type MapPreferences = {
  showPharmacy: boolean;
  showRestaurant: boolean;
  showStreetNames: boolean;
  /** raio aproximado para POIs a pé (~4 quarteirões) em metros */
  radiusMeters: number;
};

export type EventPayload = {
  version: 1;
  name: string;
  mainAddress: string;
  mainLocation?: LatLng;
  sideLocations: { label: string; address: string; location?: LatLng }[];
  contactName: string;
  contactPhone: string;
  contactEmail: string;
  map: MapPreferences;
};

export type VisitorPayload = {
  medication: string;
  allergies: string;
  conditions: string;
  emergencyContactName: string;
  emergencyContactPhone: string;
};
```

`src/domain/schema.ts`:

```typescript
import { z } from 'zod';

const latLng = z.object({
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
});

export const eventPayloadSchema = z.object({
  version: z.literal(1),
  name: z.string().min(1),
  mainAddress: z.string().min(1),
  mainLocation: latLng.optional(),
  sideLocations: z
    .array(
      z.object({
        label: z.string().min(1),
        address: z.string().min(1),
        location: latLng.optional(),
      }),
    )
    .default([]),
  contactName: z.string().min(1),
  contactPhone: z.string().min(1),
  contactEmail: z.string().email(),
  map: z.object({
    showPharmacy: z.boolean(),
    showRestaurant: z.boolean(),
    showStreetNames: z.boolean(),
    radiusMeters: z.number().min(100).max(1200).default(800),
  }),
});

export const visitorPayloadSchema = z.object({
  medication: z.string().default(''),
  allergies: z.string().default(''),
  conditions: z.string().default(''),
  emergencyContactName: z.string().min(1),
  emergencyContactPhone: z.string().min(1),
});
```

- [ ] **Passo 2.3: Testes verdes + caso feliz**

Adicionar em `tests/schema.test.ts` um `it` com payload válido e `expect(r.success).toBe(true)`.

```bash
npx vitest run tests/schema.test.ts
```

- [ ] **Passo 2.4: Commit**

```bash
git add src/domain tests/schema.test.ts
git commit -m "feat(domain): tipos e schemas zod para evento e visitante"
```

---

### Tarefa 3: Estado na URL (share link)

**Arquivos:**
- Criar: `src/lib/urlState.ts`
- Testar: `tests/urlState.test.ts`

- [ ] **Passo 3.1: Teste round-trip**

`tests/urlState.test.ts`:

```typescript
import { describe, it, expect } from 'vitest';
import { encodeAppState, decodeAppState } from '../src/lib/urlState';
import type { EventPayload } from '../src/domain/types';

const minimalEvent = (): EventPayload => ({
  version: 1,
  name: 'Feira',
  mainAddress: 'Praça Central',
  sideLocations: [],
  contactName: 'Ana',
  contactPhone: '+5500000000000',
  contactEmail: 'ana@example.com',
  map: {
    showPharmacy: true,
    showRestaurant: false,
    showStreetNames: true,
    radiusMeters: 800,
  },
});

describe('urlState', () => {
  it('round-trip', () => {
    const encoded = encodeAppState({ event: minimalEvent(), visitor: null });
    const decoded = decodeAppState(encoded);
    expect(decoded?.event.name).toBe('Feira');
  });
});
```

Executar: FAIL até implementar.

- [ ] **Passo 3.2: Implementar com `lz-string`**

```bash
npm install lz-string zod
```

`src/lib/urlState.ts` (forma típica: prefixo `v1.` + `compressToEncodedURIComponent` do JSON `{ event, visitor }` validado por schemas):

```typescript
import LZString from 'lz-string';
import { eventPayloadSchema, visitorPayloadSchema } from '../domain/schema';
import type { EventPayload, VisitorPayload } from '../domain/types';

export type AppState = {
  event: EventPayload;
  visitor: VisitorPayload | null;
};

const PREFIX = 'm1.';

export function encodeAppState(state: AppState): string {
  const parsed = {
    event: eventPayloadSchema.parse(state.event),
    visitor: state.visitor ? visitorPayloadSchema.parse(state.visitor) : null,
  };
  const json = JSON.stringify(parsed);
  return PREFIX + LZString.compressToEncodedURIComponent(json);
}

export function decodeAppState(token: string): AppState | null {
  if (!token.startsWith(PREFIX)) return null;
  const json = LZString.decompressFromEncodedURIComponent(token.slice(PREFIX.length));
  if (!json) return null;
  try {
    const raw = JSON.parse(json);
    const event = eventPayloadSchema.parse(raw.event);
    const visitor = raw.visitor ? visitorPayloadSchema.parse(raw.visitor) : null;
    return { event, visitor };
  } catch {
    return null;
  }
}
```

- [ ] **Passo 3.3: Vitest verde**

```bash
npx vitest run tests/urlState.test.ts
```

- [ ] **Passo 3.4: Commit**

```bash
git add src/lib/urlState.ts tests/urlState.test.ts package.json package-lock.json
git commit -m "feat: serializar estado do app na URL com lz-string"
```

---

### Tarefa 4: Rotas e fluxo de páginas

**Arquivos:**
- Criar: `src/App.tsx`, `src/routes/CreatorPage.tsx`, `src/routes/VisitorPage.tsx`, `src/routes/PrintPage.tsx`
- Modificar: `src/main.tsx` (router)

- [ ] **Passo 4.1: Teste RTL — criador renderiza título**

`tests/CreatorPage.test.tsx`:

```typescript
import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { CreatorPage } from '../src/routes/CreatorPage';

describe('CreatorPage', () => {
  it('mostra título', () => {
    render(
      <MemoryRouter initialEntries={["/criar"]}>
        <Routes>
          <Route path="/criar" element={<CreatorPage />} />
        </Routes>
      </MemoryRouter>,
    );
    expect(screen.getByRole('heading', { name: /configurar evento/i })).toBeInTheDocument();
  });
});
```

```bash
npm install react-router-dom
npx vitest run tests/CreatorPage.test.tsx
```

Esperado: FAIL.

- [ ] **Passo 4.2: Implementar rotas**

`src/App.tsx`: `Routes` com `/criar`, `/v/:token`, `/imprimir/:token` (ou query `?d=` — escolher uma convenção e manter).

`CreatorPage`: formulário controlado mínimo + botão “Gerar link” que navega para `/v/{encodeAppState(...)}` com estado default.

`VisitorPage`: lê `token`, `decodeAppState`, formulário de saúde, botão “Pré-visualizar impressão” → `/imprimir/:token` atualizado com visitante incluído no estado.

`PrintPage`: só layout de impressão + mapa (pode ser stub até Tarefa 7).

- [ ] **Passo 4.3: Vitest verde + lint**

```bash
npx vitest run
npm run lint
```

- [ ] **Passo 4.4: Commit**

```bash
git add src/routes src/App.tsx src/main.tsx tests/CreatorPage.test.tsx
git commit -m "feat: rotas criador, visitante e impressão com estado na URL"
```

---

### Tarefa 5: Geocodificação e POIs (cliente apenas)

**Arquivos:**
- Criar: `src/lib/geocoding.ts`, `src/lib/pois.ts`
- Testar: `tests/geocoding.test.ts` (mock de `fetch`)

- [ ] **Passo 5.1: Teste com `fetch` mockado**

```typescript
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { geocodeAddress } from '../src/lib/geocoding';

describe('geocodeAddress', () => {
  beforeEach(() => {
    vi.stubGlobal(
      'fetch',
      vi.fn(async () =>
        Promise.resolve({
          ok: true,
          json: async () => [{ lat: '-23.5', lon: '-46.6', display_name: 'X' }],
        } as Response),
      ),
    );
  });
  afterEach(() => vi.unstubAllGlobals());

  it('retorna lat/lng', async () => {
    const r = await geocodeAddress('Rua A, São Paulo');
    expect(r).toEqual({ lat: -23.5, lng: -46.6, displayName: 'X' });
  });
});
```

- [ ] **Passo 5.2: Implementar `geocodeAddress`**

Usar endpoint público documentado, cabeçalho `User-Agent` com nome da app (política Nominatim). Tratar erro e `null`.

- [ ] **Passo 5.3: `fetchNearbyPois` com Overpass**

BBox derivado de `mainLocation` + `radiusMeters`; queries separadas para `amenity=pharmacy` e `amenity=restaurant` condicionadas às flags. Testes com `fetch` mockado retornando elementos vazios.

- [ ] **Passo 5.4: Commit**

```bash
git add src/lib/geocoding.ts src/lib/pois.ts tests/geocoding.test.ts
git commit -m "feat: geocoding e POIs via APIs públicas com mocks em teste"
```

---

### Tarefa 6: Tokens visuais e formulários acessíveis

**Arquivos:**
- Criar: `src/styles/tokens.css`, `src/styles/global.css`
- Modificar: páginas para usar classes e foco visível

- [ ] **Passo 6.1: Definir variáveis CSS alinhadas ao DESIGN.md**

Cores: `--color-primary: #610000`, `--color-on-surface: #1b1c1c`, superfícies, etc. Tipografia: escalas `--text-display-lg`, `--text-body-lg`.

- [ ] **Passo 6.2: Garantir contraste e tamanhos mínimos**

Labels associados a inputs (`htmlFor`), mensagens de erro com `role="alert"`, skip link opcional.

- [ ] **Passo 6.3: Commit**

```bash
git add src/styles
git commit -m "feat(styles): tokens do design system e estilos globais"
```

---

### Tarefa 7: Componente de mapa (Leaflet)

**Arquivos:**
- Criar: `src/components/map/EventMap.tsx`
- Criar: `src/components/map/map.css` (altura do container)
- Modificar: `CreatorPage` / `PrintPage` para montar o mapa quando houver `mainLocation`

- [ ] **Passo 7.1: Instalar**

```bash
npm install leaflet react-leaflet
npm install -D @types/leaflet
```

- [ ] **Passo 7.2: Teste mínimo**

Testar função pura `buildMapBounds(center, radiusMeters)` em `src/components/map/bounds.ts` retorna `LatLngBounds` esperado (sem canvas).

- [ ] **Passo 7.3: Implementar mapa**

Marcador principal, marcadores secundários, camadas de POI filtradas, opção de `L.tileLayer` com ou sem labels (ex.: alternar entre duas URLs de tiles ou overlay de labels se `showStreetNames`).

Limitar zoom/bbox ao raio “~4 quarteirões”.

- [ ] **Passo 7.4: Commit**

```bash
git add src/components/map
git commit -m "feat(map): mapa leaflet com marcadores e POIs"
```

---

### Tarefa 8: Layout de impressão A4 paisagem

**Arquivos:**
- Criar: `src/components/print/PrintLayout.tsx`
- Criar: `src/styles/print.css`

- [ ] **Passo 8.1: Grid de página**

`@page { size: A4 landscape; margin: 12mm; }`

Container em CSS Grid: primeira linha ~66% altura para mapa; segunda linha dividida 50/50 ou colunas para “Informações do evento” e “Saúde / emergência”. Ocultar chrome da app (`header` de navegação) em `@media print`.

- [ ] **Passo 8.2: QR Code (opcional no SPEC)**

```bash
npm install qrcode
```

Gerar Data URL do link do visitante/impressão para bloco do evento.

- [ ] **Passo 8.3: Teste de snapshot ou DOM**

Verificar que `PrintLayout` renderiza três regiões com `data-testid` (`map-region`, `event-region`, `health-region`).

- [ ] **Passo 8.4: Commit**

```bash
git add src/components/print src/styles/print.css
git commit -m "feat(print): layout A4 paisagem 2/3 mapa e seções evento/saúde"
```

---

### Tarefa 9: Integração ponta a ponta e polish

**Arquivos:**
- Modificar: `CreatorPage.tsx`, `VisitorPage.tsx`, `PrintPage.tsx`

- [ ] **Passo 9.1: Fluxo criador completo**

Geocodificar endereço principal ao sair do campo ou ao clicar “Atualizar mapa”; toggles escrevem em `event.map`; sidecars com lista dinâmica.

- [ ] **Passo 9.2: Fluxo visitante**

Validação Zod no cliente; atualizar token na navegação.

- [ ] **Passo 9.3: `window.print()`**

Botão “Imprimir” na pré-visualização chama `window.print()`.

- [ ] **Passo 9.4: Teste e2e opcional**

Playwright pode ser adicionado depois; para MVP, testes de integração RTL no `PrintPage` com estado decodificado mockado.

- [ ] **Passo 9.5: Commit**

```bash
git add src/routes
git commit -m "feat: integrar fluxos, validação e impressão"
```

---

## Revisão contra o SPEC

| Requisito SPEC | Onde é coberto |
|----------------|----------------|
| SPA sem backend | Tarefas 1, 3, 4 |
| Mapa ~2/3 + evento 1/6 + saúde 1/6 A4 paisagem | Tarefa 8 |
| Polígono simples, estilo institucional lúdico, não poluído | Tarefas 6–7 + `DESIGN.md` |
| Local principal, laterais, restaurantes, farmácia | Tarefas 5, 7 |
| ~4 quarteirões a pé | `radiusMeters` + bounds |
| Criador: detalhes, centro, toggles POI/ruas | Tarefas 4, 7, 9 |
| Link pré-preenchido | Tarefa 3 |
| Visitante: medicamentos, alergias, condição, contacto emergência | Tarefas 2, 4, 9 |
| Pré-visualização e imprimir | Tarefas 4, 8, 9 |
| Dados do evento (nome, morada, contacto, QR?) | Tarefas 2, 8 |
| Legível, baixa acuidade / deficiência visual | Tarefas 6, 8 (contraste, tamanhos) |

**Lacunas conscientes:** “polígono matemático mínimo” pode significar simplificação de contornos de edifícios — no MVP, bbox + ícones claros; evoluir para simplificação GeoJSON se necessário. APIs públicas têm quotas: documentar no README (quando for criado) e na UI (mensagens discretas).

---

## Entrega ao utilizador

Plano guardado em `docs/superpowers/plans/2026-04-13-gerador-mapa-visitantes.md`.

**Opções de execução:**

1. **Subagent-driven (recomendado)** — um subagente por tarefa, revisão entre tarefas; usar a sub-skill `superpowers:subagent-driven-development`.
2. **Execução inline** — seguir tarefas nesta sessão com checkpoints; usar `superpowers:executing-plans`.

Indique qual abordagem prefere para começar a implementação.

Quando considerar o MVP finalizado, convém criar um `README.md` (em português do Brasil) com: como correr com Docker Compose, política de uso de APIs Nominatim/Overpass, e limitações conhecidas.
