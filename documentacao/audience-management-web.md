# Análise Estrutural — `audience-management-web`

> **Documento:** análise estrutural, funcional e de regras do repositório `audience-management-web` — o frontend Web do sistema EzDoc ("Gestão de audiências").
> **Repositório analisado:** `/home/przewodo/EzDoc/audience-management-web`
> **Commit de referência:** `3e86175` — *Merge pull request #203 from ez-doc-com/staging* — branch `main`, 2026-12-14 16:54:12 (autor Eliseu Passos). 709 commits; primeiro commit `06dc555` (2025-03-05, "first commit", Pedro Cezar). Branches remotas: `main`, `staging`, `staging-2`, `judit`, `correspondente/duplicates`, `eliseup/environment`.
> **Método:** leitura estática integral do repositório, somente leitura — nenhum arquivo do repositório foi modificado; nenhum build ou execução foi realizado. As afirmações foram conferidas diretamente contra o código-fonte.
> **Documento irmão (backend):** `analise-estrutural-audience-management-api.md`
> **Diagrama ER do banco (backend):** `audience-management-api/scripts/db/diagrama-er.html`

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Stack tecnológica](#2-stack-tecnológica)
3. [Estrutura de pastas e arquivos](#3-estrutura-de-pastas-e-arquivos)
4. [Arquitetura e fluxos](#4-arquitetura-e-fluxos)
5. [Configuração e variáveis de ambiente](#5-configuração-e-variáveis-de-ambiente)
6. [Rotas de página e permissões (App Router)](#6-rotas-de-página-e-permissões-app-router)
7. [Páginas — detalhamento](#7-páginas--detalhamento)
8. [Componentes](#8-componentes)
9. [Camada de serviços (cliente HTTP → API)](#9-camada-de-serviços-cliente-http--api)
10. [Tipos e modelos de dados](#10-tipos-e-modelos-de-dados)
11. [Utilitários e regras de UI](#11-utilitários-e-regras-de-ui)
12. [Tema, estilos e design](#12-tema-estilos-e-design)
13. [Achados, riscos e dívida técnica](#13-achados-riscos-e-dívida-técnica)
14. [Apêndices](#14-apêndices)

---

## 1. Visão geral

`audience-management-web` é a **interface web (Next.js App Router, React 19)** que consome a API REST `audience-management-api` (o único backend; ver documento irmão). É uma aplicação **100% client-side** (`'use client'` em todas as páginas e no layout interno): não há Server Components de dados, Server Actions, API Routes, middleware ou banco próprio. A autenticação é delegada ao backend (JWT guardado em `localStorage`) e o controle de acesso de UI é feito por um wrapper client-side (`ProtectedRoute`) + filtragem do menu lateral por papel.

Perfis de usuário (`Role`): `admin`, `operador`, `cliente` (o backend também define `user`, nunca usado aqui).

Funcionalidades por área:

| Área | Páginas | Quem acessa |
|---|---|---|
| Autenticação | `/login`, `/register`, `/forgot-password`, `/reset-password`, `/change-password`, `/access-denied` | público / usuário logado |
| Painel inicial | `/painel` | admin, operador |
| Clientes | `/clientes` (CRUD + contratos + bookmarks + auto-orientações + identificadores) | admin, operador |
| Correspondentes | `/correspondentes` (CRUD + comarcas + equipes + feedbacks) | admin, operador |
| Advogados | `/advogados`, `/advogados/internos` | admin, operador |
| Prepostos | `/prepostos`, `/prepostos/internos` | admin, operador |
| Diligências | `/diligencias` (lista/filtros/CRUD/bulk/importação XLSX), `/diligencias/historico`, `/diligencias/faturar`, `/diligencias/exportar` | admin/operador (todas); cliente (lista, histórico, faturar, e exportar só super-admin) |
| Identificadores do cliente | `/identificadores` | cliente |
| Catálogos | `/tipos-diligencia` (tipos + categorias), `/tipos-audiencia`, `/anexo-categoria`, `/regioes`, `/tribunais` | admin/operador (tipos-audiencia: só admin no menu) |
| Usuários | `/usuarios` | admin/operador |
| Configuração | `/configuracao` | admin + `is_super_admin` |

Totais do repositório: **156 arquivos `.ts/.tsx/.css`, ≈29.553 linhas**; 26 `page.tsx`; 20 arquivos de serviço; 18 tipos; 7 utils; 4 lib; 2 contexts; 1 hook; 1 CSS global.

### 1.1 Números

| Métrica | Valor |
|---|---|
| `page.tsx` (rotas) | 26 (25 páginas + `/` redireciona para `/login`) |
| Layouts | `src/app/layout.tsx` (raiz), `src/app/(internal)/layout.tsx` (shell autenticado) |
| Componentes | 98 arquivos `.tsx` em `src/components/` (23 em `common/`) |
| Serviços | 20 arquivos `.ts` em `src/services/` |
| Types | 18 arquivos em `src/types/` (+ `index.ts` com 422 linhas) |
| Utils | 7 arquivos em `src/utils/` |
| Contextos | `AuthProvider`, `ToastProvider` |
| CSS global | `src/app/globals.css` (103 linhas — variáveis light/dark) |

---

## 2. Stack tecnológica

Do `package.json`:

| Camada | Tecnologia | Versão |
|---|---|---|
| Framework | **Next.js** (App Router) | `15.2.6` |
| UI | **React** / React DOM | `19.0.1` |
| Linguagem | **TypeScript** | `^5` (`strict: true`, `paths: {"@/*": ["./src/*"]}`) |
| Estilo | **Tailwind CSS v4** (`@tailwindcss/postcss`, `@import "tailwindcss"` no CSS) | `^4` |
| Ícones | `@heroicons/react` | `^2.2.0` (usado em 23 arquivos) |
| Primitivas UI | `radix-ui` (meta-pacote) | `^1.4.3` (usado em 5 arquivos: Tooltip, Dialog etc.) |
| Editor rich text | `react-simple-wysiwyg` | `^3.4.1` (1 uso — `text-editor.tsx`) |
| Datas | `date-fns` | `^4.1.0` (usado em `holidays.ts`) |
| Util | `lodash` | `^4.17.21` (10 arquivos) |
| Planilha | `xlsx` | `^0.18.5` (exportar/faturar: `XLSX.writeFile`) |
| Fonte | `next/font/google` → `Geist` e `Geist_Mono` | — |

**Dependências declaradas sem uso (grep em `src/` = 0 arquivos):** `@aws-sdk/client-s3`, `@prisma/client`, `bcryptjs`, `jsonwebtoken`, `next-auth`, `date-fns-tz`, `@radix-ui/react-tabs`, `@radix-ui/react-switch`, `@radix-ui/colors`. (O `@aws-sdk/client-s3` não é usado porque upload/download passam por HTTP pela API — `utils/s3.ts` chama `/bucket/*`.)
`radix-ui` é usado por `layout.tsx` (Tooltip), `text-editor`? etc. `@heroicons/react` é usado em vários componentes.

**Dev deps:** `@eslint/eslintrc ^3`, `@next/eslint-plugin-next ^15.4.3`, `@types/*`, `cross-env ^10`, `eslint ^9.39`, `eslint-config-next ^15.2.1`, `eslint-plugin-import ^2.32`, `tailwindcss ^4`, `typescript ^5`.

### Scripts npm (`package.json`)

| Script | Comando |
|---|---|
| `development` | `cross-env NODE_ENV=development next dev --turbopack` |
| `staging` | `cross-env NODE_ENV=test next dev --turbopack` |
| `prebuild` | gera `public/version.json` com `{"version": "<epoch>"}` |
| `build` | `next build --no-lint` |
| `start` | `next start` |
| `lint` | `next lint` |

> O README (boilerplate do create-next-app) manda `npm run dev` — **script inexistente** (o correto é `npm run development`/`staging`).

---

## 3. Estrutura de pastas e arquivos

```
audience-management-web/
├── Dockerfile              # multi-stage node:20-alpine: builder (npm install, build) → runner (copia .next, public, node_modules, next.config.ts); EXPOSE 3000; CMD npm start
├── README.md               # boilerplate padrão do create-next-app (desatualizado)
├── eslint.config.mjs       # flat config: next/core-web-vitals + import/recommended + regras de estilo (single quotes, semi never, import/order)
├── next.config.ts          # env: { API_BASE_URL: process.env.API_BASE_URL }
├── postcss.config.mjs      # plugins: ["@tailwindcss/postcss"]
├── tailwind.config.js      # config estilo v3 (content paths + keyframe slide-in) — v4 usa @import no CSS
├── tsconfig.json           # strict, moduleResolution bundler, jsx preserve, paths @/* → ./src/*
├── package.json / package-lock.json
├── public/
│   ├── file.svg, globe.svg, next.svg, vercel.svg, window.svg   # apenas assets padrão do create-next-app
│   └── version.json        # NÃO versionado; gerado pelo prebuild (usado por useVersionCheck)
└── src/
    ├── app/
    │   ├── layout.tsx      # RootLayout: fontes Geist, metadata EZ-DOC, <AuthProvider><ToastProvider>
    │   ├── page.tsx        # redirect('/login')
    │   ├── globals.css     # variáveis CSS (light + prefers-color-scheme: dark), .card, .shadow-custom, @theme inline (Tailwind v4)
    │   ├── (external)/     # grupo de rotas públicas/standalone
    │   │   ├── login/page.tsx               (244 l) — login + modo "registrar" embutido
    │   │   ├── register/page.tsx            (151 l)
    │   │   ├── forgot-password/page.tsx     (110 l)
    │   │   ├── reset-password/page.tsx      (135 l)
    │   │   ├── change-password/page.tsx     (130 l)
    │   │   └── access-denied/page.tsx       (23 l)
    │   └── (internal)/     # grupo autenticado — layout próprio (sidebar + header)
    │       ├── layout.tsx                   (432 l) — shell: sidebar/menu por papel, collapse, mobile, HeaderProfile, modal de atualização
    │       ├── painel/page.tsx              (246 l)
    │       ├── clientes/page.tsx            (364 l)
    │       ├── correspondentes/page.tsx     (315 l)
    │       ├── advogados/page.tsx           (219 l)
    │       ├── advogados/internos/page.tsx  (221 l)
    │       ├── prepostos/page.tsx           (269 l)
    │       ├── prepostos/internos/page.tsx  (276 l)
    │       ├── diligencias/page.tsx         (1199 l) — lista principal
    │       ├── diligencias/historico/page.tsx (652 l)
    │       ├── diligencias/faturar/page.tsx (390 l)
    │       ├── diligencias/exportar/page.tsx (677 l)
    │       ├── identificadores/page.tsx     (83 l)
    │       ├── usuarios/page.tsx            (278 l)
    │       ├── configuracao/page.tsx        (211 l)
    │       ├── tipos-diligencia/page.tsx    (392 l)
    │       ├── tipos-audiencia/page.tsx     (151 l)
    │       ├── anexo-categoria/page.tsx     (186 l)
    │       ├── regioes/page.tsx             (262 l)
    │       └── tribunais/page.tsx           (175 l)
    ├── components/
    │   ├── common/         # 23 componentes genéricos (search, date-picker, datetime-picker, form-field, modal, multi-select, pagination, searchable-select, sortable-header, tabs, text-editor, toast, z-buttons, z-confirm-modal, z-form-dynamic-list, z-password-input, z-spin-loading, header-profile, mini-card, divider, nodata, use-form-field, use-form-validation)
    │   ├── advogados/      # form, table, view
    │   ├── anexo-categoria/# form, table
    │   ├── clientes/       # form, table, view, contract-form, contract, bookmarks/{bookmark,bookmark-list}, auto-orientacoes/{auto-orientacao,auto-orientacao-form}, identificadores/identificador-management
    │   ├── configuracao/   # configuracao-form, configuracao-table, configuracao-view
    │   ├── correspondentes/ # form, table, view, comarcas/comarca-management, equipes/equipe-management, feedbacks/{feedback-list, feedback-management, all-feedbacks-management}
    │   ├── diligencias/    # form (2445 l), table (593 l), view (1012 l), dashboard-faturas (334 l), excel-import/{bulk-import, bulk-import-form}
    │   ├── prepostos/      # form, table, view
    │   ├── regioes/        # form, table
    │   ├── routes/         # protected.tsx (guarda client-side de rota)
    │   ├── tipos-audiencia/# form, table
    │   ├── tipos-diligencia/# form, table, view, categoria-form, categoria-table
    │   ├── tribunais/      # form, table
    │   └── usuarios/       # form, table, view
    ├── config/
    │   └── api.ts          # API_BASE_URL (process.env.API_BASE_URL) + API_ENDPOINTS (mapa de todas as URLs)
    ├── contexts/
    │   ├── auth.tsx        # AuthProvider/useAuth: usuário em localStorage, checkAccess(allowedRoles, superAdminOnly), updateUser, patch global de fetch (401)
    │   └── toast.tsx       # ToastProvider/useToast: toast único com tipo/duration
    ├── hooks/
    │   └── useVersionCheck.ts  # compara /version.json com window.__APP_VERSION__; modal de atualização (força reload em troca de rota)
    ├── lib/
    │   ├── api.ts          # new HttpClient(process.env.NEXT_PUBLIC_API_BASE_URL || '')
    │   ├── auth-headers.ts # getAuthHeaders(): Bearer do localStorage (client-only)
    │   └── http-client.ts  # HttpClient: GET/POST/PATCH/PUT/DELETE com JSON/multipart, trata 204, lança Error('Request failed', {cause})
    ├── services/           # 20 arquivos: 1 por recurso da API
    ├── types/              # 18 arquivos: 1 (ou mais) por domínio + index.ts com tipos centrais
    └── utils/
        ├── api.ts          # apiRequest (fetch com Bearer do localStorage; 401 → /login; responseType blob/text)
        ├── date.ts         # formatDate, formatDateForInput, formatDateOnly, formatTimeOnly, formatDateTimeMinus3
        ├── datetime.ts     # formatDateTimeToISO, formatISOToDateTime, formatISOToDate, formatISOToTime, isValidDateTimeFormat, getCurrentDateTime, formatDateTimeForInput, formatInputToDateTime
        ├── format.ts       # formatCPF, validateCPF, formatCNPJ (alfanumérico), validateCNPJ, formatCPFCNPJ, validateCPFCNPJ, formatPhone, validatePhone, formatToWhatsApp, formatCurrency, formatCEP
        ├── holidays.ts     # feriados nacionais BR (fixos + móveis pela Páscoa), isBusinessDay
        ├── s3.ts           # uploadToS3, deleteFromS3, downloadFromS3, directDownloadFromS3, getFileInfo (via /bucket/*)
        ├── search.ts       # deepSearch (busca recursiva sem acento/caixa, honra searchText, ignora elementos React)
        ├── sort.ts         # sortItems (string/date/number/boolean, desempate por id)
        └── table.ts        # getUrgencyLevel (overdue/urgent/future/past em GMT-3) + urgencyColors
```

---

## 4. Arquitetura e fluxos

### 4.1 Estrutura de rotas (Next.js App Router)

- `src/app/layout.tsx` (root): `<html lang="pt-BR">`, classes das fontes Geist, `metadata.title = 'EZ-DOC'`, `description = 'Sistema de gestão de audiências'`, envolve tudo em `<AuthProvider><ToastProvider>`.
- `src/app/page.tsx`: `redirect('/login')` (Server Component mínimo, sem dados).
- **Grupo `(external)`**: páginas standalone em tela cheia (login, register, forgot/reset/change-password, access-denied) — **não** usam o layout interno. Não há layout próprio no grupo: herdam o layout raiz (provedores).
- **Grupo `(internal)`**: `layout.tsx` próprio — shell autenticado: sidebar com logo "EZ-DOC", menu filtrado por papel, botão de colapsar (desktop) e drawer (mobile), header com `HeaderProfile` (nome/e-mail/empresa e botão de sair), `main` com `p-6 lg:p-8`, e um `Modal` de "Atualização Disponível" (`persistent` quando `mustUpdate`). Se `user.must_change_password` e a rota não é `/change-password`, redireciona para `/change-password`; enquanto isso mostra spinner.
- **Toda página é `'use client'`** — inclusive `layout.tsx` (o root layout e o interno são Client Components; não há `next/font` local, usa Google Fonts via next/font).

### 4.2 Autenticação e sessão (client-side)

1. **Login** (`/login`): `POST /auth/login` com `{email, password}` → grava `localStorage.token = access_token`; monta `user` a partir de `data.user` + `must_change_password` (do root do response ou do user); `updateUser(userData)` (grava em `localStorage.user`); se `mustChange` → `/change-password`; senão `CLIENTE` → `/diligencias`, outros → `/painel`.
2. **`AuthProvider`** (`contexts/auth.tsx`): ao montar, lê `localStorage.user`; expõe `{ user, isLoading, checkAccess(allowedRoles, superAdminOnly), updateUser(newUser) }`. **`checkAccess`**: `!user ? false : (superAdminOnly && !user.is_super_admin) ? false : allowedRoles.includes(user.role)`.
3. **Interceptor global de 401**: o `AuthProvider` substitui `window.fetch` por wrapper que, ao receber `status === 401`, remove `token` e `user` do localStorage, zera `user` e (se não estiver em `/login`) redireciona `window.location.href = '/login'`. Restaura o fetch original no cleanup.
4. **`ProtectedRoute`** (`components/routes/protected.tsx`): Client Component; aguarda `isMounted`; se `!isLoading` e (`!token` ou `!user`) → `router.push('/login')`; se `!checkAccess(allowedRoles, superAdminOnly)` → `router.push('/access-denied')`; não renderiza nada até montar (evita hidratação); renderiza spinner se loading.
5. **Logout** (`HeaderProfile`): remove `token`, `updateUser(null)` e volta para `/login`.
6. **Troca de senha**: `/change-password` (POST `/auth/change-password` com `currentPassword`, `newPassword`; o `ZPasswordInput` valida os requisitos localmente; ao sucesso grava `must_change_password=false` e roteia por papel). `/forgot-password` → POST `/auth/request-password-change`. `/reset-password?token=` → POST `/auth/reset-password` com `{token, password}`.
7. **Registro**: `/register` (POST `/auth/register` com `name/email/password/role=CLIENTE`) e também um modo "registrar" embutido na própria `/login` (toggle `isRegister` que troca o endpoint e mostra `name`/`confirmPassword`). Nota: o endpoint `/auth/register` no backend exige ADMIN autenticado — o fluxo público de registro falha com 401 (sem token) na prática.

> **Não há middleware.ts** — nenhuma proteção server-side de rota; o token e o papel vêm do `localStorage` (qualquer pessoa com DevTools pode ver). A API é quem autoriza de fato.

### 4.3 Camada HTTP — três clientes distintos

| Cliente | Arquivo | Base URL lida | Quem usa | Comportamento |
|---|---|---|---|---|
| `HttpClient` | `src/lib/http-client.ts` + `src/lib/api.ts` | `process.env.NEXT_PUBLIC_API_BASE_URL` (fallback `''`) | todos os `services/*.ts` que usam `api.get/post/patch/delete` (a maioria), com headers via `getAuthHeaders()` (Bearer lido do `localStorage`) | JSON (Content-Type json) ou multipart (`isMultipart=true`, ex.: bulk import); 204→undefined; não-JSON→undefined; erro → `throw new Error('Request failed', { cause: errorBody })` (o `cause` traz o body — o código de status só aparece dentro de `cause.statusCode` se a API mandar); não faz refetch de token |
| `apiRequest` | `src/utils/api.ts` | `process.env.API_BASE_URL` | `utils/s3.ts` (bucket) | injeta `Authorization: Bearer` do localStorage; 401 → limpa token/user e `window.location.href='/login'`; erro → `Error('API request failed: <status> - <message>')`; suporta `responseType: 'json' | 'blob' | 'text'` |
| `fetch` cru | páginas e alguns componentes | via `API_ENDPOINTS` (`config/api.ts` → `API_BASE_URL`) | login/register/reset/change, painel, diligencias/faturar/exportar/historico, regioes, tipos-diligencia, usuarios (force-password), etc. | cada página trata `res.ok`/`res.json()` à sua maneira |

> **Divisão de env**: `config/api.ts` e `utils/api.ts` usam `API_BASE_URL`; `lib/api.ts` usa `NEXT_PUBLIC_API_BASE_URL`. O `next.config.ts` só declara `env: { API_BASE_URL }`. O `Dockerfile` aceita os dois `ARG`/`ENV` (`NEXT_PUBLIC_API_BASE_URL`, `API_BASE_URL`). Ter os dois é inconsistência — se só `API_BASE_URL` for definida, um dos clientes fica com base vazia (relativo). (Ver §13.)

### 4.4 Atualização de versão

- `prebuild` gera `public/version.json` com `{"version": "<epoch>"}` a cada build.
- `useVersionCheck`: busca `/version.json?t=<Date.now()>` ao montar/trocar de rota (`isRouteChange=true`) e ao voltar para a aba (`visibilitychange`, `isRouteChange=false`). Guarda a primeira versão em `window.__APP_VERSION__`. Se mudar: `isUpdateAvailable=true`; se a mudança foi detectada em troca de rotina, `mustUpdate=true` (modal persistente que força "Atualizar Agora" → `window.location.reload()`); senão o usuário pode "Atualizar mais tarde".

### 4.5 Notificações (toast)

`ToastProvider` mantém um único toast `{message, type: success|error|info|warning, duration=5000}` e renderiza `Toast` (auto-dismiss com barra/animação — `components/common/toast.tsx`).

### 4.6 Fluxos de tela principais

- **Lista de diligências** (`/diligencias`): carrega em paralelo usuários, tipos de diligência, tipos de audiência, clientes, correspondentes, estados, advogados (externos/internos), prepostos (externos/internos), municípios por UF; busca `GET /diligencia` com query params (filtros de busca, `diligenciaStatus` default `PENDENTE`, `page`, `limit`); exibe **abas por status** com contadores `statusCounts`; ações: novo (modal `Form`), editar, ver, excluir, importar planilha (`ExcelBulkImport`), exportar/marcar seleção (bulk no `table.tsx`: `PUT /diligencia/bulk` e `DELETE /diligencia/bulk`), paginação, "Marcados".
- **Formulário de diligência** (`components/diligencias/form.tsx`, 2445 l): campos obrigatórios validados client-side (`numero_processo`, `data_audiencia`, `tipo_diligencia_id`, `uf`, `municipio`, `parte_autora`, `parte_re`, `cliente_id`, `status`; `status_justificativa` obrigatória quando `status === 'cancelada'`; `identificador_proprio` obrigatório se o cliente tem identificadores; campos de advogado/preposto exigidos conforme o tipo de diligência — detecta `advogado|preposto` na descrição do tipo); upload de anexos via `uploadToS3`/`deleteFromS3` (bucket) com categorias `anexo-categoria` (flag `pdf_only`); guidelines com editor rich text (`SimpleEditor`); busca automática de auto-orientação (`POST /auto-orientacoes/match`) quando `guidelines` vazio (debounce); detecção de `interno`/`externo`; múltiplos advogados/prepostos via `searchable-select`/`EquipeManagement`; tributação/valores; endereços (UF→município→região); tribunais (busca por município).
- **Visualização de diligência** (`view.tsx`, 1012 l): detalhes, anexos (download via bucket), links de Waze/Google Maps (endereço), bookmark de pessoas, status history? (usa `clientes-bookmarks`, `anexo-categoria`, `locais`, `tribunais`).
- **Histórico** (`/diligencias/historico`): `GET /diligencia/history` com filtros/paginação; tabela + view.
- **Faturar** (`/diligencias/faturar` — só `CLIENTE`): consome `GET /diligencia/financial-data` (paginado, com `total_valor_cliente` e `group_totals`); `DashboardFaturas` mostra totais; botão exporta XLSX (`XLSX.writeFile`) com o detalhamento (`diligencias/faturar/page.tsx` e `dashboard-faturas.tsx`).
- **Exportar** (`/diligencias/exportar` — `ADMIN/OPERADOR/CLIENTE` com **`superAdminOnly`**): monta filtros (clientes, correspondentes, tipos, status, campos etc.), busca `/diligencia` ou `/diligencia/history` e gera arquivo XLSX no navegador via `xlsx`.
- **Clientes** (`/clientes`): tabela/CRUD + `Form` (678 l) com emails/endereços/contatos, `ClientContract`/`ClientContractForm` (contratos por tipo de diligência), `BookmarkList`/`Bookmark` (favorito/bloqueado por pessoa/advogado/preposto, com comarcas), `AutoOrientacao`/`AutoOrientacaoForm` (templates por cliente), `IdentificadorManagement` (identificadores e e-mails de notificação).
- **Correspondentes** (`/correspondentes`): tabela/CRUD + `Form` com `ComarcaManagement` (seleção estado→município→região via `locais`), `EquipeManagement` (membros advogados/prepostos da equipe do correspondente), `FeedbackList`/`FeedbackManagement`/`AllFeedbacksManagement` (notas 1-5, texto, vínculo a diligência/cliente/usuário).
- **Usuários** (`/usuarios`): tabela + form + view; `showInactive` query; força troca de senha (`POST /auth/force-password-change/:id`); vínculo com clientes (`clientes` no payload).
- **Configuração** (`/configuracao`, ProtectedRoute `superAdminOnly`): lista/CRUD de configurações via `configuracao` service (módulos disponíveis, colunas, tokens de data, chaves/valores/tipo_dado/modulo/entidade_alvo/coluna_alvo/editavel/ativo) — `ConfiguracaoForm`, `ConfiguracaoTable`, `ConfiguracaoView`.
- **Catálogos**: `/tipos-diligencia` (tipos + categorias, CRUD via fetch cru), `/tipos-audiencia` (service `tipos-audiencia`), `/anexo-categoria` (service `anexo-categoria`), `/regioes` (fetch direto: `/locais/estados`, `/locais/estados/:id/municipios`, `/locais/municipios/:id/regioes`, CRUD `/locais/municipios/regioes`), `/tribunais` (service `tribunais`, seleção de município via `locais`), `/identificadores` (só `CLIENTE`: monta clientes do `user.cliente_ids` via `GET /clientes/:id` e renderiza `IdentificadorManagement` por cliente).


---

## 5. Configuração e variáveis de ambiente

| Variável | Onde é lida | Uso |
|---|---|---|
| `API_BASE_URL` | `src/config/api.ts` (`export const API_BASE_URL = process.env.API_BASE_URL`), `src/utils/api.ts` | base de todas as URLs em `API_ENDPOINTS` e do `apiRequest` (bucket) |
| `NEXT_PUBLIC_API_BASE_URL` | `src/lib/api.ts` (`new HttpClient(process.env.NEXT_PUBLIC_API_BASE_URL || '')`) | base do `api` usado pelos `services/*` (axios-like) |
| `NODE_ENV` | scripts `development`/`staging` via `cross-env` | `development` / `test` |

- `next.config.ts`: `env: { API_BASE_URL: process.env.API_BASE_URL }` (o Next inlina `process.env.API_BASE_URL` no bundle).
- `Dockerfile`: `ARG/ENV NEXT_PUBLIC_API_BASE_URL`, `ARG/ENV API_BASE_URL`; `ARG CACHE_BUST=1` (echo — força rebuild layer); `EXPOSE 3000`; `CMD ["npm","start"]`.
- **Não há `.env`, `.env.example` nem `.env.local` no repositório** (gitignored? — o `.gitignore` não está no repo; o arquivo existe e ignora `.next`, `node_modules` etc. — ver §3).

---

## 6. Rotas de página e permissões (App Router)

| Rota (URL) | Arquivo | Papel exigido pelo `ProtectedRoute` | Observações |
|---|---|---|---|
| `/` | `app/page.tsx` | — | `redirect('/login')` |
| `/login` | `(external)/login/page.tsx` | pública | login + toggle "registrar" (chama `/auth/register`) |
| `/register` | `(external)/register/page.tsx` | pública | cadastro (role CLIENTE) |
| `/forgot-password` | `(external)/forgot-password/page.tsx` | pública | pede e-mail de reset |
| `/reset-password?token=` | `(external)/reset-password/page.tsx` | pública | define nova senha |
| `/change-password` | `(external)/change-password/page.tsx` | exige JWT | troca de senha (inclusive forçada) |
| `/access-denied` | `(external)/access-denied/page.tsx` | — | tela 403 |
| `/painel` | `(internal)/painel/page.tsx` | **sem ProtectedRoute** — faz `if (!token) router.push('/login')` no `useEffect` | dashboard: contagens via 5 chamadas (clientes, advogados, prepostos, diligencias/painel, correspondentes); esconde os cards para CLIENTE; lista 5 diligências recentes ordenadas por `data_audiencia` DESC |
| `/clientes` | `(internal)/clientes/page.tsx` | ADMIN, OPERADOR | lista + form + view + subgerenciadores |
| `/correspondentes` | `(internal)/correspondentes/page.tsx` | ADMIN, OPERADOR | idem + comarcas/equipes/feedbacks |
| `/advogados` | `(internal)/advogados/page.tsx` | ADMIN, OPERADOR | externos (`GET /advogados`) |
| `/advogados/internos` | `(internal)/advogados/internos/page.tsx` | ADMIN, OPERADOR | internos (`GET /advogados/internos`); create envia `interno:true` |
| `/prepostos` | `(internal)/prepostos/page.tsx` | ADMIN, OPERADOR | externos (`GET /prepostos`) |
| `/prepostos/internos` | `(internal)/prepostos/internos/page.tsx` | ADMIN, OPERADOR | internos (`GET /prepostos/internos`) |
| `/diligencias` | `(internal)/diligencias/page.tsx` | ADMIN, OPERADOR, CLIENTE | lista + abas por status + filtros + paginação + bulk + import XLSX |
| `/diligencias/historico` | `(internal)/diligencias/historico/page.tsx` | ADMIN, OPERADOR, CLIENTE | `GET /diligencia/history` |
| `/diligencias/faturar` | `(internal)/diligencias/faturar/page.tsx` | **CLIENTE** | `GET /diligencia/financial-data` + export XLSX |
| `/diligencias/exportar` | `(internal)/diligencias/exportar/page.tsx` | ADMIN, OPERADOR, CLIENTE — **`superAdminOnly`** | exporta XLSX; menu só mostra se `is_super_admin` |
| `/identificadores` | `(internal)/identificadores/page.tsx` | **CLIENTE** | por cliente do `user.cliente_ids` |
| `/usuarios` | `(internal)/usuarios/page.tsx` | ADMIN, OPERADOR | lista com `showInactive`, form, view, force-password-change |
| `/configuracao` | `(internal)/configuracao/page.tsx` | **ADMIN + `superAdminOnly`** | ProtectedRoute `superAdminOnly` |
| `/tipos-diligencia` | `(internal)/tipos-diligencia/page.tsx` | ADMIN, OPERADOR | tipos + categorias |
| `/tipos-audiencia` | `(internal)/tipos-audiencia/page.tsx` | **sem ProtectedRoute** (só checagens pontuais `isAdmin`) | **lacuna** — página não protegida por `ProtectedRoute` |
| `/anexo-categoria` | `(internal)/anexo-categoria/page.tsx` | ADMIN, OPERADOR | CRUD |
| `/regioes` | `(internal)/regioes/page.tsx` | ADMIN, OPERADOR | CRUD de regiões (select estado→município) |
| `/tribunais` | `(internal)/tribunais/page.tsx` | ADMIN, OPERADOR | CRUD |

### 6.1 Visibilidade no menu lateral (`(internal)/layout.tsx`)

Definido em `menuItems[]` com `allowedRoles` + `checkAccess`:

| Item | `allowedRoles` | Subitens |
|---|---|---|
| Painel | ADMIN, OPERADOR | — |
| Usuários | ADMIN, OPERADOR | — |
| Clientes | ADMIN, OPERADOR | — |
| Advogados | ADMIN, OPERADOR | Internos |
| Prepostos | ADMIN, OPERADOR | Internos |
| Correspondentes | ADMIN, OPERADOR | — |
| Diligências | ADMIN, OPERADOR | Histórico; Exportar *somente se* `checkAccess([ADMIN, OPERADOR, CLIENTE], superAdminOnly=true)` → `is_super_admin` |
| Diligências | **CLIENTE** | Histórico; Faturar; Identificadores; Exportar *somente se* `user.is_super_admin` |
| Tipos de Diligência | ADMIN | — |
| Tipos de Audiência | ADMIN | — |
| Categorias de Anexo | ADMIN, OPERADOR | — |
| Regiões | ADMIN, OPERADOR | — |
| Tribunais | ADMIN, OPERADOR | — |
| Configurações | ADMIN | — |

> **Divergências**: (a) o menu mostra "Configurações" para ADMIN, mas a página exige `superAdminOnly`; (b) o menu mostra "Tipos de Audiência" só para ADMIN, mas a página existe sem `ProtectedRoute` (qualquer autenticado que digite a URL acessa); (c) o menu de CLIENTE inclui `Faturar` e `Identificadores` (a página confere `Role.CLIENTE` no ProtectedRoute); (d) o menu de Diligências de ADMIN/OPERADOR aparece **duplicado** no array (dois itens com `href:'/diligencias'`, um para ADMIN/OPERADOR e outro para CLIENTE) — o filtro resolve.
> O `HeaderProfile` mostra nome/e-mail/empresa (busca `GET /clientes/:id` para os `cliente_ids` do usuário) e o botão de logout.

---

## 7. Páginas — detalhamento

### 7.1 Grupo `(external)`

- **`login/page.tsx`** (244 l): formulário email+senha; `useFormValidation` (campos obrigatórios); toggle `isRegister` que troca endpoint para `/auth/register` e exibe `name`/`confirmPassword`; envia `fetch` cru; grava token/user; redireciona conforme papel / `must_change_password`; se já houver usuário logado, redireciona (`useEffect`); link "Esqueceu sua senha?" → `/forgot-password`. Mostra spinner enquanto `isAuthLoading`/usuário presente.
- **`register/page.tsx`** (151 l): `name/email/password`, role fixo `CLIENTE`; POST `/auth/register`; sucesso → toast + `/login`.
- **`forgot-password/page.tsx`** (110 l): envia `{email}` para `/auth/request-password-change`; mostra tela "verifique sua caixa de entrada" independentemente (anti-enumeração); botão "tentar outro e-mail".
- **`reset-password/page.tsx`** (135 l): `useSearchParams` lê `token`; dois `ZPasswordInput` com validação; POST `/auth/reset-password` `{token, password}`; sem token → mensagem "link inválido" + link para solicitar novo; usa `<Suspense>` (exigência de `useSearchParams`).
- **`change-password/page.tsx`** (130 l): exige `currentPassword`, `newPassword`, `confirmPassword`; validação local (`isNewPasswordValid` do `ZPasswordInput`, igualdade); POST `/auth/change-password` com Bearer; sucesso → limpa `must_change_password` no user do localStorage e redireciona por papel.
- **`access-denied/page.tsx`** (23 l): mensagem + link "Voltar ao Painel".

### 7.2 Grupo `(internal)`

- **`layout.tsx`** (432 l): ver §6.1. Também: modal de atualização (versão) com `useVersionCheck`, `persistent`; esconde conteúdo se `isLoading` ou `must_change_password`; estado do sidebar (`isSidebarOpen` mobile, `isCollapsed` desktop); `Tooltip` quando colapsado.
- **`painel/page.tsx`** (246 l): `Promise.all` de `fetch` a clientes, advogados, prepostos, `diligencias/painel`, correspondentes; cards de totais (escondidos para `CLIENTE`); tabela "Diligências Recentes" (5 mais recentes por data_audiencia).
- **`diligencias/page.tsx`** (1199 l): coração do sistema. Estados: filtros (`correspondenteQuery`, `clienteQuery`, `estadoQuery`, `cidadeQuery`, `dataInicioQuery`, `dataFimQuery`, `tipoDiligenciaQuery`, `corQuery`, `parteContrariaQuery`, `parteRepresentadaQuery`, `usuarioResponsavelQuery`, `identificadorProprioQuery`, `numeroInternoQuery`, `tipoAudienciaQuery`, `municipioRegiaoQuery`, `deveSerConcluidaQuery`, `numeroOsQuery`, `numeroProcessoQuery`, `diligenciaStatusQuery`, paginação), `diligenciaStatus` default `DiligenciaStatus.PENDENTE`, `diligenciaPageStatusCount` (`statusCounts` da resposta). Funções: `fetchDiligencias(opts)`, `fetchUsuarios`, `fetchTiposDiligencia`, `fetchTiposAudiencia`, `fetchClientes`, `fetchCorrespondentes`, `fetchEstados`, `fetchAdvogados`, `fetchAdvogadosInternos`, `fetchPrepostos`, `fetchPrepostosInternos`, `fetchMunicipiosByUF`, `handleUFChange`, `handleSubmit` (create/update), `handleDelete`, `handleView`, `fetchClienteBookedPessoas`, `handleEdit`, `handleSearch`, `handleCreate`, `handleTabChange`, `handleItemsPerPageChange`, `handleOnPageChange`, `handleExcelImport`, `handleCloseBulkImport`, `handleOpenMarcadosList`. Usa `Search` (painel de filtros), `Table`, `View`, `Form`, `ExcelBulkImport`, componente de abas/paginação.
- **`diligencias/historico/page.tsx`** (652 l): `GET /diligencia/history` com os mesmos filtros; busca tipos, clientes, correspondentes, advogados/prepostos (internos), usuarios; tabela + view.
- **`diligencias/faturar/page.tsx`** (390 l): `GET /diligencia/financial-data` (cliente), lista de faturas; `XLSX.writeFile(workbook, 'faturas_total_<data>.xlsx')`; `DashboardFaturas`.
- **`diligencias/exportar/page.tsx`** (677 l): filtros completos; busca list/history; gera XLSX com `XLSX.writeFile(wb, 'diligencias_export_<data>.xlsx')`; `ProtectedRoute` superAdminOnly.
- **`clientes/page.tsx`** (364 l): usa `clientes` service (`list/fetch`), `API_ENDPOINTS.clientes.*` para create/update/delete, `usuarios.list`; monta `Form`, `Table`, `View` e sub-componentes (contratos, bookmarks, auto-orientações, identificadores) via `Form`/`View`/componentes embutidos.
- **`correspondentes/page.tsx`** (315 l): tabela/CRUD + `ComarcaManagement`, `EquipeManagement`, feedbacks.
- **`advogados/*`** e **`prepostos/*`**: tabela/CRUD com `Form`/`Table`/`View`; página `/internos` lista via `listInternos` e cria com `interno:true`; erros 409 tratados via `err.cause.statusCode === 409` exibindo `err.cause.message`.
- **`usuarios/page.tsx`** (278 l): lista `GET /usuarios?showInactive=...` (`showInactive` alterna); ações force-password-change (`POST /auth/force-password-change/:id`); create/update/delete em `/usuarios/:id`; usa `configuracao-modulos` para defaults.
- **`configuracao/page.tsx`** (211 l): lista via `configuracaoService.list(incluirInativos)`, cria/edita via `ConfiguracaoForm` (módulos, colunas, tokens), view; `ProtectedRoute` `superAdminOnly`.
- **`tipos-diligencia/page.tsx`** (392 l): CRUD de tipos (`/tipos-diligencia[/:id]`) e de categorias (`/tipos-diligencia/categorias[/:id]`) via `fetch` cru; `Table`/`Form`/`View` + `CategoriaTable`/`CategoriaForm`.
- **`tipos-audiencia/page.tsx`** (151 l): CRUD via `tipos-audiencia` service; **sem ProtectedRoute**.
- **`anexo-categoria/page.tsx`** (186 l): CRUD via `anexo-categoria` service.
- **`regioes/page.tsx`** (262 l): lista estados (`/locais/estados`), municípios (`/locais/estados/:id/municipios`), regiões (`/locais/municipios/:id/regioes`), CRUD `/locais/municipios/regioes[/:id]` (fetch cru).
- **`tribunais/page.tsx`** (175 l): CRUD via `tribunais` service; formulário busca municípios via `locais`.
- **`identificadores/page.tsx`** (83 l): somente `CLIENTE`; busca cada cliente de `user.cliente_ids` via `GET /clientes/:id` e renderiza `IdentificadorManagement` por cliente.

---

## 8. Componentes

### 8.1 `components/common/` (23 arquivos)

| Componente | Linhas | Função |
|---|---|---|
| `search.tsx` | 1184 | Painel de busca/filtros usado nas listas (diligências, histórico, exportar, configuração, regiões, bookmarks, contratos, equipes, feedbacks). Monta campos (estado, município dependente de UF, tipo de diligência, tipo de audiência, status, período, cores, etc.) com `fetch` a `locais/estados`, `estados/:id/municipios` e `tipos-diligencia`; devolve `SearchParams` ao `onSearch`. |
| `datetime-picker.tsx` | 549 | Seletor de data+hora em pt-BR, com `onlyBusinessDays` usando `isBusinessDay` (feriados nacionais); controla calendário manualmente. |
| `date-picker.tsx` | 406 | Seletor de data (sem hora). |
| `form-field.tsx` | 188 | `FormField`, `InputField`, `DecimalInputField` (máscara/validação básica de entrada). |
| `searchable-select.tsx` | 277 | Select com busca (usado para listas grandes: advogados/prepostos/usuários/etc.). |
| `multi-select.tsx` | 128 | Select múltiplo. |
| `header-profile.tsx` | 203 | Avatar/iniciais, nome, e-mail, empresa (busca cliente), logout. |
| `mini-card.tsx` | 99 | Card compacto de indicador (`MiniCardContent`). |
| `modal.tsx` | 76 | Modal com título, tamanho, `persistent`. |
| `z-confirm-modal.tsx` | 63 | Modal de confirmação (message, color, loading). |
| `z-buttons.tsx` | 145 | `ZButton` (variantes, tamanhos, loading, icon, fullWidth), `ZIconButton`. |
| `z-form-dynamic-list.tsx` | 151 | Lista dinâmica de campos (adicionar/remover linha). |
| `z-password-input.tsx` | 118 | Input de senha com olho + requisitos de senha (validação local e callback `onValidationChange`). |
| `tabs.tsx` | 61 | Abas (`TabItem[]`). |
| `pagination.tsx` | 61 | Paginação (page, total, onChange). |
| `sortable-header.tsx` | 31 | Header clicável para ordenar (`SortableHeader`). |
| `text-editor.tsx` | 108 | `SimpleEditor` (react-simple-wysiwyg) para `guidelines`. |
| `toast.tsx` | 57 | Toast visual (auto-dismiss, barra de progresso). |
| `divider.tsx`, `nodata.tsx`, `z-spin-loading.tsx` | 9–11 | Utilitários visuais. |
| `use-form-field.tsx` | 20 | hook de campo com erro. |
| `use-form-validation.tsx` | 71 | hook de validação (campos required + `validateForm`/`getFieldError`/`clearFieldError`). |

### 8.2 Componentes de domínio (por pasta)

- **`advogados/`**: `form` (149 l; `useFormValidation`), `table` (140 l; ações view/edit/delete + `isAdmin`), `view` (58 l).
- **`tipos-diligencia/`**: `form`, `table`, `view`, `categoria-form`, `categoria-table`.
- **`tipos-audiencia/`**, **`anexo-categoria/`**, **`regioes/`**, **`tribunais/`**, **`prepostos/`**, **`usuarios/`**: `form` + `table` (+ `view` em alguns); `prepostos/form` é `PrepostoForm`; `usuarios/form` (`UsuarioForm`, 237 l), `usuarios/table` (200 l), `usuarios/view`.
- **`clientes/`**:
  - `form.tsx` (678 l): cadastro/edição completo do cliente (emails, endereços com UF/município via `locais`, contatos, flags de faturamento/retenção, `automate_guidelines`, valores padrão via `configuracao-modulos`).
  - `table.tsx` (177 l), `view.tsx` (194 l).
  - `contract-form.tsx` (220 l) / `contract.tsx` (191 l): contratos por tipo de diligência (price, description), `TiposDiligencia` via `tipos-diligencias`.
  - `bookmarks/bookmark-list.tsx` (492 l) / `bookmark.tsx` (383 l): seleção de pessoa (advogado/preposto), favorito/bloqueado, descrição; com `search`.
  - `auto-orientacoes/auto-orientacao.tsx` (220 l) / `auto-orientacao-form.tsx` (105 l): CRUD de templates (keywords + template) por cliente.
  - `identificadores/identificador-management.tsx` (358 l): lista/cria/remove identificadores + `email_notificacao` (array).
- **`correspondentes/`**: `form.tsx` (481 l: dados + endereço/comarcas via `locais` + cartões), `table.tsx`, `view.tsx`; `comarcas/comarca-management.tsx` (291 l: monta comarca `UF - Municipio[- Regiao]`); `equipes/equipe-management.tsx` (459 l: equipe do correspondente com membros advogados/prepostos via `equipes`/`advogados`/`prepostos`); `feedbacks/{feedback-list,feedback-management,all-feedbacks-management}` (332/285/360 l).
- **`diligencias/`**:
  - `form.tsx` (2445 l) — o maior arquivo do repo; todos os campos e regras da diligência (ver §7.2); upload de anexos via `bucket` (categorias `pdf_only`), auto-orientação (`/auto-orientacoes/match`), guidelines (rich text), seleção de correspondente/advogados/prepostos (externos e internos, `EquipeManagement`/`listMembrosByDiligencia*`), endereço (UF→município→região), tribunais (`tribunais/listByMunicipio`), valores, status/justificativa, fuso horário, data de audiência com `DateTimePicker`, emails_equipe_cliente, numero_interno, identificador_proprio, chaves.
  - `table.tsx` (593 l): colunas e ações; usa `/diligencia/bulk` (PUT/DELETE) para ações em massa; marcação/urgência (`getUrgencyLevel`/`urgencyColors`), cores de etiqueta.
  - `view.tsx` (1012 l): visualização completa; usa `anexo-categoria` (mostra/oculta `is_private`), `clientes-bookmarks` (favoritar/bloquear), `locais`/`tribunais`; botões Waze/Google Maps; download de anexos via `utils/s3`.
  - `dashboard-faturas.tsx` (334 l): cards totalizadores do faturar (total geral + `group_totals`).
  - `excel-import/bulk-import.tsx` (117 l) e `bulk-import-form.tsx` (214 l): modal de importação (cliente, usuário, arquivo `.xls/.xlsx`, envia multipart para `/diligencia-bulk-create`; exibe `createdCountRange`).
- **`configuracao/`**: `configuracao-form.tsx` (457 l), `configuracao-table.tsx`, `configuracao-view.tsx`.
- **`routes/protected.tsx`** (57 l): guarda de rota client-side (ver §4.2).

---

## 9. Camada de serviços (cliente HTTP → API)

Cada arquivo em `src/services/` encapsula chamadas ao backend. Observação: a maioria recebe `headers` prontos (`getAuthHeaders()`) do chamador.

| Serviço | Base/URLs usadas (relativo à base) | Funções |
|---|---|---|
| `advogados.ts` | `/advogados`, `/advogados/:id`, `/advogados/internos` | `create`, `list(headers, internos?)`, `fetch`, `update`, `delete` |
| `anexo-categoria.ts` | `/anexo-categoria`, `/anexo-categoria/:id` | `list`, `get`, `create`, `update`, `delete` (usa `getAuthHeaders()` internamente) |
| `auto-orientacoes.ts` | `/auto-orientacoes`, `/auto-orientacoes/clientes/:id`, `/auto-orientacoes/:id`, `/auto-orientacoes/match` | `create`, `update`, `delete`, `fetch`, `list`, `searchByMatchKeyword` |
| `cliente-identificador.ts` | `/clientes/:clienteId/identificadores`, `/clientes/identificadores/:id` | `list`, `create`, `delete` |
| `clientes-bookmarks.ts` | `/clientes/:clienteId/bookmarks[/:bookmarkId]`, `/clientes/bookmarks` | `create`, `update`, `delete`, `list` |
| `clientes-contratos.ts` | `/clientes/:clienteId/contratos[/:contratoId]` | `create`, `update`, `delete`, `fetch`, `list` |
| `clientes.ts` | `/clientes`, `/clientes/:id` | `list`, `fetch` |
| `configuracao.ts` | `/configuracao[/:id]`, `/configuracao/modulos/disponiveis`, `/configuracao/modulos/:id/colunas`, `/configuracao/ajuda/tokens`, `/configuracao/default/:moduloId`, `?incluirInativos=true` | `listModulos`, `listColunas`, `create`, `update`, `delete`, `list`, `getDefaultValues`, `listTokens` + interfaces `ModuloConfiguracao`, `ColunaModulo`, `TokenAjudaResponseDto`, `ConfiguracaoCreateDto`, `ConfiguracaoResponseDto`, `DefaultValueMetadata` |
| `configuracao-modulos.ts` | chama `configuracao.getDefaultValues('diligencia' | 'advogado' | 'preposto' | 'correspondente' | 'usuario' | 'cliente')` | `getFullDefaultMetadata`, `*GetDefaultValues` (extraem `{defaultValues, editaveis}` e convertem `valor_cliente`/`valor_correspondente` para string) |
| `correspondente-feedback.ts` | `/correspondente-feedbacks[/:id]` + query filters | `create`, `list(filters)`, `get`, `update`, `delete` |
| `correspondentes.ts` | `/correspondentes[/:id]` | `list`, `fetch`, `create`, `update`, `delete` |
| `diligencia-bulk-create.ts` | `POST /diligencia-bulk-create` multipart (`api.post(..., true)`) | `create` |
| `diligencias.ts` | `/diligencia` (query), `/diligencia/:id` | `list(params)`, `searchByOs(numeroOs)` (li, limit 10), `get(id)` |
| `equipes.ts` | `/equipes`, `/equipes/:id`, `/equipes/pessoas/:pessoaId`, `/equipes/correspondentes/:id`, `/equipes/:id/membros[/:membroId]`, `/equipes/:id/membros/tipo/:codigo`, `/equipes/diligencia/:id/membros/tipo/:codigo`, `/equipes/diligencia/:id/correspondente/:cid/membros/tipo/:codigo` | `create`, `addMembro`, `updateMembro`, `deleteMembro`, `delete`, `fetch`, `fetchByPessoaId`, `fetchByCorrespondenteId`, `list`, `listMembrosByTipoPessoa`, `listMembrosByDiligencia`, `listMembrosByDiligenciaCorrespondente` |
| `locais.ts` | `/locais/estados`, `/locais/estados/:id/municipios`, `/locais/municipios/:id/regioes` | `listEstados`, `listMunicipios`, `listRegioes` |
| `prepostos.ts` | `/prepostos` | `list` (create/update/delete ficam nas páginas via `API_ENDPOINTS.prepostos`) |
| `tipos-audiencia.ts` | `API_ENDPOINTS.tipoAudiencia` (`/tipo-audiencia[/:id]`) | `list`, `get`, `create`, `update`, `delete` |
| `tipos-diligencias.ts` | `/tipos-diligencia` | `list` |
| `tribunais.ts` | `/tribunais`, `/tribunais/:id`, `/tribunais/municipio/:municipioId` | `listByMunicipio`, `listAll`, `getById`, `create`, `update`, `remove` |
| `usuarios.ts` | `/usuarios` | `list` |

Endpoints usados **diretamente nas páginas/componentes** (via `API_ENDPOINTS` ou `fetch` cru, sem passar por service): `auth/*` (login/register/reset/change/force), `usuarios/*` (create/update/delete), `clientes/*` (create/update/delete/getById), `diligencias/*` (create/update/delete/list/history/financial-data/painel/bulk), `prepostos/*` (create/update/delete), `tipos-diligencia/*` e `/tipos-diligencia/categorias/*`, `/locais/municipios/regioes/*`, `/bucket/*` (via `utils/s3.ts`).

---

## 10. Tipos e modelos de dados

`src/types/index.ts` (422 l) concentra os tipos centrais (espelhando os DTOs da API):

- `RequestContext { headers: HeadersInit }`, `RequestCtx<P,Q,B>`, `RequestCtxOptionalParams`.
- Auth: `RegisterDto`, `LoginDto`, `AuthResponseDto { access_token, user, must_change_password? }`, `UserDto { id, nome, email, role, is_super_admin, cliente_ids, must_change_password? }` (nota: `UserDto.nome` — a API devolve `name` no `UserDto` do backend; divergência de campo).
- Cliente: `Cliente` (id, chave, razao_social, cpf_cnpj, telefone, emails, contratos, dia_vencimento_fatura, 13 flags, enderecos, contatos), `CreateClienteDto`/`UpdateClienteDto`, `ClienteEmail`, `ClienteEndereco`, `ClienteContatoPessoa`, `ClienteContratoResponse` (em `clientes-contratos.ts`), `ClienteBookmarkResponse` (em `clientes-bookmarks.ts`), `ClienteIdentificadorResponseDto` (em `cliente-identificador.ts`).
- Rede executora: `Correspondente` (chave, nome, email, telefone, chave_pix, pix, oab, cpf, cnpj?, observacoes, cartao_amarelo/vermelho, cartao_detalhes, comarcas), `Comarca { id, correspondente_id, comarca, correspondente, uf, municipio, municipio_regiao? }`, `Advogado`, `AdvogadoDetails`, `Preposto`, `PrepostoDetails`, `Pessoa`, `TipoPessoaEnum` (`ADVOGADO|PREPOSTO|CORRESPONDENTE`), `TipoPessoa { codigo, nome? }`.
- Diligência: `Diligencia` (id, advogado_preposto, numero_os, numero_processo, data_audiencia, fuso_horario, tipo_diligencia_id, tipo_diligencia?, tipo_audiencia_id?, tipoAudiencia?, uf, municipio, municipio_regiao, local, instrucoes, guidelines?, send_guidelines?, parte_autora, parte_re, valor_cliente, valor_correspondente, cliente_id, numero_interno?, cliente?, correspondente_id, correspondente?, advogados[], advogados_details?, advogados_internos?, advogados_internos_details?, prepostos[], prepostos_details?, prepostos_internos?, prepostos_internos_details?, comentarios[], anexos[], status, status_justificativa, identificador_proprio, chave, data_conclusao, data_pagamento, data_recebimento, data_inclusao, etiqueta (union de 11 cores hex + null), usuario, usuario_id, usuario_responsavel, resumo_ata?, emails_equipe_cliente[]); `CreateDiligenciaDto` (Omit id/data_inclusao + id?), `UpdateDiligenciaDto` (Partial).
- Enums: `DiligenciaStatus` (`CONCLUIDA`, `PENDENTE`, `CANCELADA`, `EM_ANDAMENTO`, `A_NOTIFICAR` — sem `notificado`/`finalizada`/`recebida`/`paga`); `Role` (`ADMIN`, `OPERADOR`, `CLIENTE`).
- Catálogos: `TipoDiligencia { id, codigo, descricao, sort_number }`, `TipoAudiencia`, `Estado { id, uf, nome }`, `Municipio { id, nome, estado_id, fuso_horario }`, `MunicipioRegiao`, `TribunalResponseDto`, `Anexo`, `AnexoCategoria`, `CreateAnexoCategoriaDto`, `UpdateAnexoCategoriaDto`.
- Outros: `Usuario`, `CreateUsuarioDto`, `CreateDiligenciaBulkCreateRequest`/`DiligenciaBulkCreateResponse`/`DiligenciaBulkCreateErrorResponse`, `GroupTotals`, `BookedAdvogado`/`BookedPreposto`, `Equipe`, `EquipeMembro`, `CorrespondenteFeedback`, `AutoOrientacao`, `ClienteIdentificador*`, `TipoDiligenciaCategoria` (camelCase `createdAt/updatedAt`), etc.

> Observações de tipagem: `Cliente` não tem `ativo` nem timestamps (o backend às vezes devolve); `CreateClienteDto` exige `emails`; `Preposto` tem `bloqueado?`, `Advogado` tem `bloqueado?` (vindos de bookmarks em runtime); `UserDto` usa `nome` (a API real devolve `name` — o header/profile usa `user.name ?? user.nome`? ver §13).

---

## 11. Utilitários e regras de UI

- **`utils/format.ts`**: `formatCPF` (máscara progressiva), `validateCPF` (algoritmo dos 2 dígitos verificadores, rejeita repetidos), `formatCNPJ` (alfanumérico — aceita letras: remove não alfanuméricos, uppercase), `validateCNPJ` (14 chars, 2 dígitos finais numéricos, pesos com valor de letra `charCode-48`), `formatCPFCNPJ`/`validateCPFCNPJ` (decide CPF vs CNPJ por tamanho/conteúdo), `formatPhone` (`(DD) NNNN-NNNN` / `(DD) NNNNN-NNNN`), `validatePhone` (10/11 dígitos, DDD 11-99, celular começa com 9), `formatToWhatsApp` (prefixa `55`), `formatCurrency` (BRL), `formatCEP` (`NNNNN-NNN`).
- **`utils/date.ts`**: `formatDate` (`DD/MM/AAAA HH:MM` a partir de ISO), `formatDateForInput` (`YYYY-MM-DDTHH:mm`), `formatDateOnly`, `formatTimeOnly`, `formatDateTimeMinus3` (subtrai 3h de um ISO e formata em UTC → `DD/MM/AAAA HH:MM` — usado para exibir datas "GMT-3").
- **`utils/datetime.ts`**: `formatDateTimeToISO` (`DD/MM/AAAA HH:MM` → `YYYY-MM-DDTHH:MM:00.000Z`), `formatISOToDateTime` (ISO → `DD/MM/AAAA HH:MM` cortando o fuso), `formatISOToDate`, `formatISOToTime`, `isValidDateTimeFormat` (valida length 16, faixas, dias do mês/ano bissexto), `getCurrentDateTime`, `formatDateTimeForInput` (→ input datetime-local), `formatInputToDateTime`.
- **`utils/holidays.ts`**: `getBrazilianHolidays(year)` — 8 feriados fixos + Páscoa (algoritmo Meeus/Jones/Butcher) → Carnaval (−47d), Sexta-Feira Santa (−2d), Corpus Christi (+60d); `isBusinessDay(date)` (rejeita sáb/dom e feriados nacionais) — usado pelo `datetime-picker` (`onlyBusinessDays`).
- **`utils/s3.ts`**: `uploadToS3(file, path?, pdf_only?)` (multipart → `POST /bucket/upload`), `deleteFromS3(nome_bucket)` (`DELETE /bucket/delete` com `key = 'diligencia/'+nome`), `downloadFromS3(nome_bucket)` (obtém URL assinada `GET /bucket/download?key=&filename=` e dispara `<a download>`), `directDownloadFromS3(url)` (extrai key do pathname e baixa blob de `/bucket/direct-download/:key`), `getFileInfo(urlOrName)` (`/bucket/info/:key`).
- **`utils/search.ts`**: `deepSearch(obj, term)` — busca recursiva sem acentos/caixa em strings/numbers/booleans; ignora elementos React (`$$typeof`); se o objeto tem `searchText`, só busca nele; protege contra referências circulares (`Set`).
- **`utils/sort.ts`**: `sortItems(items, {key, direction})` — ordena strings (`localeCompare`), `Date`, numbers, booleans, nulables no fim; desempate por `id` numérico.
- **`utils/table.ts`**: `getUrgencyLevel(audienceDate, givenTZ, diligenceStatus)` → `'overdue' | 'urgent' | 'future' | 'past'` (converte a "hora de parede" para GMT-3 subtraindo o offset do `fuso_horario` via regex `gmt([+-]?\d+)`; `<=0h` overdue, `<=16h` urgent; `status==='concluida'` → past) e `urgencyColors` (borda lateral vermelha/amarela).

---

## 12. Tema, estilos e design

- **Tailwind v4** via PostCSS (`@tailwindcss/postcss`); `globals.css` faz `@import "tailwindcss"` e define **variáveis CSS semânticas** em `:root` (light): `--background #f8fafc`, `--foreground #0f172a`, `--primary #2563eb`, `--primary-hover`, `--secondary`, `--error`, `--info`, `--success`, `--warning`, `--accent #f1f5f9`, `--border #e2e8f0`, `--muted`, `--muted-foreground`, `--radius 0.5rem`, `--header-height 4rem`, `--table-accent`, e variantes `--text-*`. Em `@media (prefers-color-scheme: dark)` redefine tudo (dark): `--background #0f172a`, `--foreground #f8fafc`, etc. **Tema claro/escuro automático pelo sistema** (sem toggle manual), 100% por CSS variables.
- `@theme inline` mapeia `--color-background/foreground/font-sans/font-mono` para o Tailwind.
- Classes utilitárias próprias: `.card` (fundo branco / `var(--accent)` no dark, borda, sombra, raio), `.shadow-custom`.
- `tailwind.config.js` (v3-style, com `content` e keyframe `slide-in`) coexiste com o v4 — o v4 lê `@import "tailwindcss"` e este arquivo pode não ser aplicado sem diretiva `@config` (ver §13).
- Padrão visual consistente nas telas: header `h-16` com título `text-3xl font-bold`, cards com `card p-6`, botões `bg-[var(--primary)]`, spinners `animate-spin`, tokens em `text-[var(--secondary)]`/`text-[var(--foreground)]`.
- Ícones: SVGs inline (`d=...` paths) além de `@heroicons/react` em 23 arquivos.
- Fontes: `Geist`/`Geist_Mono` via `next/font/google`.

---

## 13. Achados, riscos e dívida técnica

1. **Autenticação 100% client-side**: não há `middleware.ts`; token e `user` (incluindo `role`/`cliente_ids`) vêm do `localStorage`; `ProtectedRoute` e o menu apenas escondem UI — a autorização real é da API (o backend, por sua vez, também tem rotas sem `@Roles`, ver doc da API §16).
2. **Duas variáveis de base URL divergentes** (`API_BASE_URL` em `config/api.ts` + `utils/api.ts` vs `NEXT_PUBLIC_API_BASE_URL` em `lib/api.ts`): conforme o ambiente, um dos três clientes HTTP pode apontar para a base errada/vazia.
3. **Três clientes HTTP diferentes** (HttpClient, apiRequest, fetch cru) com tratamentos de erro distintos (`Error('Request failed', {cause})` vs mensagem com status vs `res.json()` manual). O código de conflito 409 é lido via `err.cause.statusCode` em algumas páginas (`advogados`, `prepostos`) — frágil (depende do formato de erro do backend, que mistura `statusCode`/`status_code`).
4. **Duas páginas internas sem `ProtectedRoute`**: `painel/page.tsx` (tem só `if (!token) push('/login')`) e `tipos-audiencia/page.tsx` (sem checagem de rota). O layout interno só bloqueia `must_change_password`.
5. **Divergência menu × página**: menu "Configurações" para ADMIN, mas a página exige `superAdminOnly`; menu "Tipos de Audiência" só para ADMIN, mas a página é acessível a qualquer autenticado por URL.
6. **Fluxo de registro público** (`/register` e toggle da `/login`) chama `POST /auth/register`, que no backend é restrito a ADMIN — usuário anônimo recebe 401/erro; além disso o formulário de login manda `formData` inteiro (inclui `confirmPassword`) e o `RegisterDto` do backend pode rejeitar camPoss extras (com ValidationPipe ausente no backend, hoje não quebra).
7. **`UserDto.nome` vs `name`**: o tipo local do `UserDto` declara `nome` mas o backend devolve `name` (o `HeaderProfile` usa `user.name`? — verificado: o componente lê `user?.name` via tipo local? ver §13 nota). Campo possivelmente `undefined` — checar em runtime.
8. **Datas com fuso fixo GMT-3** (`formatDateTimeMinus3`, `getUrgencyLevel` com `targetOffset = -3`, `formatDateTimeToISO` montando `T...000Z`): não usa fuso do município; pode exibir/gravar deslocado para fusos diferentes (`America/Manaus`, `America/Belem` etc.).
9. **Dependências não usadas** (9): `next-auth`, `@prisma/client`, `bcryptjs`, `jsonwebtoken`, `@aws-sdk/client-s3`, `date-fns-tz`, `@radix-ui/react-tabs`, `@radix-ui/react-switch`, `@radix-ui/colors` — `package.json` inchado.
10. **`tailwind.config.js` v3-style** com `content`, enquanto o projeto usa Tailwind v4 (CSS-first) — provavelmente arquivo inerte (não referenciado por `@config`); `keyframe slide-in` pode nunca ser gerado.
11. **README** é o template do create-next-app (inclusive `npm run dev`, que não existe — o script é `development`); documentação real ausente.
12. **Sem testes**: não há Playwright/Vitest/Jest no repo; `eslint` configurado mas `next build --no-lint` (lint desligado no build).
13. **Código duplicado/acentuado**: `date.ts` × `datetime.ts` (dois conjuntos de helpers de data sobrepostos), `clientes.ts` service só com `list/fetch` enquanto create/update/delete ficam espalhados em `API_ENDPOINTS` + fetch cru; `prepostos.ts` service só tem `list`, mas as páginas chamam `API_ENDPOINTS.prepostos.create/update/delete` via fetch cru; `tipos-diligencia` e `regioes` fazem CRUD com fetch cru sem service (`tipos-audiencia` e `anexo-categoria` têm service).
14. **Mensagens de erro genéricas** em muitos `catch` (`showToast('Erro ao carregar advogados', 'error')`), sem mostrar `err.message`/detalhes; em conflitos (409) lê `err.cause.message`.
15. **WebSocket/WABA**: o frontend **não** tem tela/uso de WABA, configuração do módulo `waba_config`, check-in ou notificações — todo o subsistema WhatsApp do backend é invisível para a UI.
16. **Sem paginação** em várias listas (clientes, advogados, prepostos, correspondentes, usuários, tipos, tribunais) — a API também não pagina; em `diligencias` há paginação real.
17. `public/` só contém SVGs padrão do template; identidade visual (logo) vem de SVG inline/`EZ-DOC` texto e do `header.html` dos e-mails.
18. **`version.json`** só existe após `prebuild`; em `next dev` (`development`/`staging`) o `prebuild` não roda — fetch retorna 404 e o hook ignora (`if (!response.ok) return`).
19. **Ausência de error boundary/loading UI** do App Router: não há `error.tsx`, `loading.tsx`, `not-found.tsx`, `template.tsx`.
20. **`useSearchParams` em `reset-password`** exige `<Suspense>` (presente) — ok.
21. **Sem acessibilidade/atributos ARIA** consistentes; labels em `<label htmlFor>` em parte dos formulários; `Tooltip.Provider` no menu.
22. **Internacionalização**: todo o texto de UI está em pt-BR hardcoded nos componentes (sem dicionário/i18n); datas/moeda em `pt-BR` via `Intl`.

---

## 14. Apêndices

### Apêndice A — Mapa página → serviço/endpoints

| Página | Serviços/endpoints principais |
|---|---|
| `/login` | `fetch POST /auth/login` (+ `/auth/register`) |
| `/register` | `fetch POST /auth/register` |
| `/forgot-password` | `fetch POST /auth/request-password-change` |
| `/reset-password` | `fetch POST /auth/reset-password` |
| `/change-password` | `fetch POST /auth/change-password` |
| `/painel` | `fetch GET /clientes, /advogados, /prepostos, /diligencia/painel, /correspondentes` |
| `/clientes` | `clientes` (list/fetch), `API_ENDPOINTS.clientes.*`, `usuarios.list`, `tipos-diligencia` (via subcomponentes `clientes-contratos`, `clientes-bookmarks`, `cliente-identificador`, `auto-orientacoes`, `configuracao-modulos`, `locais`) |
| `/correspondentes` | `correspondentes`, `equipes`, `locais`, `correspondente-feedback`, `configuracao-modulos` (feedbacks usam `clientes`, `diligencias`, `usuarios`) |
| `/advogados` (+internos) | `advogados` (list/listInternos/fetch/create/update/delete) |
| `/prepostos` (+internos) | `API_ENDPOINTS.prepostos.*`, `configuracao-modulos` |
| `/diligencias` | `diligencias.list`, `API_ENDPOINTS.diligencias.*`, `clientes-bookmarks`, `equipes`, `tipos-audiencia`, `configuracao-modulos`, `auto-orientacoes`, `anexo-categoria`, `cliente-identificador`, `tribunais`, `locais`, `s3` |
| `/diligencias/historico` | `API_ENDPOINTS.diligencias.listHistory` + `getById`, listas auxiliares |
| `/diligencias/faturar` | `API_ENDPOINTS.diligencias.listFinancialData`, `getById`, `tiposDiligencia.list`, `usuarios.list`, `xlsx` |
| `/diligencias/exportar` | `API_ENDPOINTS.diligencias.list`/`listHistory`, listas auxiliares, `xlsx` |
| `/usuarios` | `API_ENDPOINTS.usuarios.*`, `clientes.list`, `POST /auth/force-password-change/:id`, `configuracao-modulos` |
| `/configuracao` | `configuracao` service (list/create/update/delete/modulos/colunas/tokens/default) |
| `/tipos-diligencia` | `fetch /tipos-diligencia[/:id]` e `/tipos-diligencia/categorias[/:id]` |
| `/tipos-audiencia` | `tipos-audiencia` service |
| `/anexo-categoria` | `anexo-categoria` service |
| `/regioes` | `fetch /locais/estados`, `/locais/estados/:id/municipios`, `/locais/municipios/:id/regioes`, CRUD `/locais/municipios/regioes` |
| `/tribunais` | `tribunais` service + `locais` |
| `/identificadores` | `GET /clientes/:id` + `cliente-identificador` service |
| `(internal)/layout` | `useAuth`, `useVersionCheck`, `HeaderProfile` (`GET /clientes/:id`) |

### Apêndice B — Protocolo de resposta/erro esperado pelo front

- Sucesso: JSON (ou 204 vazio) — `HttpClient` lê `content-type: application/json`; caso contrário `undefined`.
- Erro: `HttpClient` lança `Error('Request failed', {cause: <body JSON ou texto>})`; páginas leem `err.cause.message` / `err.cause.statusCode`. `apiRequest` lança `Error('API request failed: <status> - <message>')`. Em login/register/reset/change usam `res.ok`/`res.json()` direto e mostram `errorData.message`.
- Paginação de diligências: `{ data: Diligencia[], total, page, lastPage, statusCounts, ... }`; faturar: `{ data, total_valor_cliente, group_totals?, total, page, lastPage }`.

### Apêndice C — Contagem por pasta (arquivos `.ts/.tsx`)

| Pasta | Arquivos |
|---|---|
| `src/app/(external)` | 6 |
| `src/app/(internal)` | 19 (+ layout) |
| `src/components/common` | 23 |
| `src/components/advogados` | 3 |
| `src/components/anexo-categoria` | 2 |
| `src/components/clientes` | 10 (inclui subpastas bookmarks/auto-orientacoes/identificadores) |
| `src/components/configuracao` | 3 |
| `src/components/correspondentes` | 8 (inclui comarcas/equipes/feedbacks) |
| `src/components/diligencias` | 8 (form, table, view, dashboard-faturas, excel-import ×2 + ...) |
| `src/components/prepostos` | 3 |
| `src/components/regioes` | 2 |
| `src/components/routes` | 1 |
| `src/components/tipos-audiencia` | 2 |
| `src/components/tipos-diligencia` | 5 |
| `src/components/tribunais` | 2 |
| `src/components/usuarios` | 3 |
| `src/config` | 1 |
| `src/contexts` | 2 |
| `src/hooks` | 1 |
| `src/lib` | 3 |
| `src/services` | 20 |
| `src/types` | 18 |
| `src/utils` | 7 |

*Fim do documento.*
