# Análise Estrutural — `audience-management-api`

> **Documento:** análise estrutural, funcional e de regras de negócio do repositório `audience-management-api` (backend do sistema EzDoc / "Gestão de audiências").
> **Repositório analisado:** `/home/przewodo/EzDoc/audience-management-api`
> **Commit de referência:** `5a827c4` — *Merge pull request #238 from ez-doc-com/staging* — branch `main`, 2026-12-18 13:26:02 -0300 (autor Eliseu Passos). 659 commits; primeiro commit `80aeb8e` (2025-02-27, "first commit", Pedro Cezar). Branches remotas: `main`, `staging`, `staging-2`, `judit`, `eliseup/goes`.
> **Atualização desde a revisão anterior (commit `4879587`, 2026-12-16):** PRs #235–#238 (`1ec7839` dados fiscais + endereços no `cliente_identificador`; `05e818a` filtros de faturamento em `diligencia.findAll`/`findByHistory`; `98dc3cb` flags de isenção de retenção `cliente.sem_retencao` e `cliente_identificador.fiscal_sem_retencao`; `fb065bd` `DELETE /clientes/identificadores/:id` restrito a `ADMIN`).
> **Método:** leitura estática integral do repositório, somente leitura — nenhum arquivo do repositório foi modificado; nenhum build, conexão a banco ou execução do serviço aconteceu. Números de linha referem-se ao commit acima. As afirmações deste documento foram conferidas diretamente contra o código-fonte (grep/sed/read).
> **Documento irmão (frontend):** `audience-management-web.md`
> **Diagrama ER interativo e documentação do banco:** `audience-management-api/scripts/db/diagrama-er.html` e `audience-management-api/scripts/db/documentacao_database.md` — regenerados do **banco atual** (43 tabelas, 375 colunas, 51 FKs). O banco ainda não tem `cliente_identificador_endereco` nem as colunas fiscais/`sem_retencao` do commit `5a827c4` (pendências em `documentacao_database.md` §8).

## Sumário

1. [Visão geral e domínio](#1-visão-geral-e-domínio)
2. [Stack tecnológica](#2-stack-tecnológica)
3. [Estrutura de pastas e arquivos](#3-estrutura-de-pastas-e-arquivos)
4. [Arquitetura e fluxo de uma requisição](#4-arquitetura-e-fluxo-de-uma-requisição)
5. [Configuração e variáveis de ambiente](#5-configuração-e-variáveis-de-ambiente)
6. [Modelo de domínio e regras de negócio transversais](#6-modelo-de-domínio-e-regras-de-negócio-transversais)
7. [Catálogo de módulos](#7-catálogo-de-módulos)
8. [Inventário completo de rotas da API](#8-inventário-completo-de-rotas-da-api)
9. [Banco de dados](#9-banco-de-dados)
10. [Integrações externas](#10-integrações-externas)
11. [Tarefas agendadas, eventos e automações](#11-tarefas-agendadas-eventos-e-automações)
12. [Observabilidade e logging](#12-observabilidade-e-logging)
13. [Scripts operacionais (CLI)](#13-scripts-operacionais-cli)
14. [Testes](#14-testes)
15. [Infraestrutura, build e execução](#15-infraestrutura-build-e-execução)
16. [Achados, riscos e dívida técnica](#16-achados-riscos-e-dívida-técnica)
17. [Apêndices](#17-apêndices)

---

## 1. Visão geral e domínio

### 1.1 O que é este software

`audience-management-api` é uma **API REST central** — o único backend do produto EzDoc ("Gestão de audiências") — que administra o ciclo de vida de **diligências jurídicas** (audiências, protocolos, cópias, despachos, sustentações orais) executadas por uma rede de **correspondentes, advogados e prepostos** para **clientes** (escritórios/departamentos jurídicos).

O sistema é uma operação B2B de três lados:

| Lado | Papel no sistema | Como é representado |
|---|---|---|
| **Escritório / cliente contratante** | Abre demandas (diligências), recebe anexos, acompanha status e faturas | Tabela `cliente`, usuários com `role='cliente'`, vinculados via `usuario_cliente` |
| **Operação interna (EzDoc)** | Triagem, cadastro, atribuição de correspondentes/advogados/prepostos, faturamento, configuração | Usuários com `role='admin'` ou `role='operador'` |
| **Rede executora** | Correspondentes (advogados autônomos por comarca), advogados, prepostos (presenciais/virtuais) | `correspondente`, `advogado`, `preposto` — todos ligados a uma linha genérica `pessoa` |

O sistema **não é** só CRUD: contém um subsistema de **notificação/check-in por WhatsApp** (SendPulse + WABA) com resposta de bot, escalonamento, janela de silêncio, retentativas e relatórios; um subsistema de **orientações automáticas por cliente** (templates com palavras-chave); e um subsistema de **faturamento/valores por contrato**.

### 1.2 Entidades centrais (conceito → tabela)

- **Diligência** (`diligencia` — 34 colunas): a unidade de trabalho. Campos: partes (`parte_autora`, `parte_re`), local (`uf`, `municipio`, `municipio_regiao`, `local`), processo (`numero_processo`, `numero_os` gerado), tipo (`tipo_diligencia_id`, `tipo_audiencia_id`), status, valores (`valor_cliente`, `valor_correspondente`), datas (`data_inclusao`, `data_audiencia`, `data_conclusao`, `data_pagamento`, `data_recebimento`), responsáveis (`usuario_id`, `usuario_responsavel`, `cliente_id`, `correspondente_id`), `identificador_proprio` (cruzado com `cliente_identificador` nos filtros de faturamento, §6.2), relacionamentos N:N com `advogado` e `preposto`, além de `anexo`, `diligencia_comentario` e trilha de status `diligencia_status`.
- **Pessoa** (`pessoa`) — linha base de identidade da rede executora; um registro `tipo_pessoa` (`ADVOGADO` / `CORRESPONDENTE` / `PREPOSTO`) e um `pessoa_id` único em cada uma das três tabelas de especialização (1:1). É a chave que une equipes (`equipe`/`equipe_membro`), contatos SendPulse (`sendpulse_contato`) e mensagens WABA (`waba_message.pessoa_id`).
- **Cliente** (`cliente`) — flags de faturamento/retenções tributárias (`retem_iss`, `retem_irpj`, `retem_csll`, `retem_pis`, `retem_cofins`, `dia_vencimento_fatura`, `faturamento_por_identificador`, `faturamento_por_os`, `emitir_nf`, `enviar_dados_adv_prep`, `enviar_dados_adv_prep_trab`, `enviar_identificador_email`, `enviar_parte_rep_email`, `sem_retencao`, `automate_guidelines`); filhos: emails, endereços, contatos-pessoa, contratos por tipo de diligência, identificadores de faturamento e bookmarks.
- **Identificador de faturamento** (`cliente_identificador` + `cliente_identificador_endereco`) — por cliente: `identificador` (código usado em `diligencia.identificador_proprio`), `email_notificacao` jsonb, dados fiscais (`fiscal_cnpj`, `fiscal_cpf`, `fiscal_razao_social`, `fiscal_telefone`, `fiscal_retem_iss`, `fiscal_retem_irpj`, `fiscal_retem_csll`, `fiscal_retem_pis`, `fiscal_retem_cofins`, `fiscal_sem_retencao`) e endereços 1:N (`estado_id`, `municipio_id`, `logradouro`, `numero`, `complemento`, `bairro`, `cep`, `ativo`); `fiscal_cnpj`/`fiscal_cpf` alimentam os filtros `faturamentoCliente`/`faturamentoIdentificadorProprio` da diligência.
- **Correspondente** (`correspondente`) — chave, nome, contatos, PIX, OAB, CPF/CNPJ, cartões de avaliação (amarelo/vermelho), comarcas atendidas (`correspondente_comarca`) e equipe de advogados/prepostos própria (`equipe` + `equipe_membro`).
- **WABA** (`waba_config`, `waba_message`, `waba_checkin`) — mensagens WhatsApp transacionais (check-in de audiência, aviso de audiência) e a configuração global de janela de silêncio, janela de check-in e números de teste.

### 1.3 Atores e papéis (RBAC)

Enum `Role` (`src/modules/auth/enums/role.enum.ts`): `operador`, `admin`, `cliente`, `user`.

- **`admin`** — acesso administrativo total; única role que cria/edita/exclui cadastros mestres, clientes, usuários e configuração; única que cancela diligência (exige justificativa) e que executa `DELETE` de itens isolados.
- **`operador`** — operação: cria e edita diligências, correspondentes, advogados, prepostos, tipos, equipes, locais, bookmarks, contratos; não exclui os mestres e não mexe em `configuracao`, `usuario` (POST/PATCH/DELETE) nem `anexo-categoria` (POST/PATCH/DELETE).
- **`cliente`** — vê e cria apenas dados do(s) seu(s) cliente(s): `ClienteRequiredGuard` valida `params.clienteId` contra `user.cliente_ids`; consultas filtram por `cliente_id IN (:...clienteIds)`. Não pode cancelar diligência; `sanitizeGuidelines` retorna `''` para as demais roles.
- **`user`** — existe no enum mas **não** é usado em nenhum `@Roles(...)`; também não é aceito pelo CHECK do banco (`chk_usuario_role`).
- **`is_super_admin`** (coluna de `usuario`) — persiste em DTO (`UserDto.is_super_admin`), mas **nenhum guard/regra o consulta**; o `validateUser` nunca o preenche.

### 1.4 Números do repositório (commit `5a827c4`)

| Métrica | Valor |
|---|---|
| Arquivos `.ts` em `src/` | 263 (≈21.749 linhas) |
| Módulos NestJS (`*.module.ts` + `app.module.ts`) | 22 arquivos (21 módulos de feature + raiz) |
| Controllers | 20 arquivos / **145 rotas** decoradas |
| Services | 22 arquivos |
| DTOs (`*.dto.ts`) | 102 arquivos (48 usam `class-validator` — **não aplicados**, ver §4.4) |
| Mappers | 27 arquivos |
| Entidades `@Entity` | 42 (44 tabelas físicas: 42 + 2 join tables declaradas por `@JoinTable`) |
| Scripts CLI `.ts` | 9 (1.473 linhas) |
| Scripts SQL | `create.sql` 709 linhas, `alter.sql` 309, `insert.sql` 504 |
| Testes | 0 `*.spec.ts` em `src/`; 1 e2e quebrado |

---

## 2. Stack tecnológica

### 2.1 Runtime e framework

| Camada | Tecnologia | Versão declarada (`package.json`) | Evidência |
|---|---|---|---|
| Linguagem | TypeScript | `^5.1.3` | `package.json`; `tsconfig.json` |
| Runtime | Node.js 20 | imagem `node:20-slim` | `Dockerfile` |
| Framework HTTP | **NestJS** | `@nestjs/common` `^10.3.9`, `@nestjs/core` `^10.3.9`, `@nestjs/platform-express` `^10.0.0` | `package.json` |
| ORM | **TypeORM** | `typeorm` `^0.3.20`, `@nestjs/typeorm` `^11.0.0` | `app.module.ts:34-58` |
| Banco | **PostgreSQL** | driver `pg` `^8.13.3` | `app.module.ts:38` |
| Autenticação | Passport JWT + `@nestjs/jwt` | `passport` `^0.7.0`, `passport-jwt` `^4.0.1`, `@nestjs/jwt` `^11.0.0`, `@nestjs/passport` `^11.0.5` | `auth.module.ts`, `jwt.strategy.ts` |
| Senhas | bcrypt (cost 10) | `bcrypt` `^5.1.1` | `auth.service.ts:34,160,186` |
| Configuração | `@nestjs/config` | `^3.2.2` | `app.module.ts:29` |
| Agendamento | `@nestjs/schedule` | `^6.1.3` | `mail.module.ts:12`, `waba.module.ts:20` |
| Eventos internos | `@nestjs/event-emitter` | `^3.1.0` | `app.module.ts:32` |
| HTTP client | Axios (`@nestjs/axios`) | `^4.0.1` / `axios` `^1.15.2` | `sendpulse.service.ts:3` |
| Documentação | Swagger (`@nestjs/swagger` + `swagger-ui-express`) | `^7.3.1` / `^5.0.1` | `main.ts:38-39` |
| Logging | Winston (`nest-winston`, `winston-daily-rotate-file`) | `^1.10.2` / `^5.0.0` | `config/logger.config.ts` |
| Storage | AWS SDK v2 (`aws-sdk`) | `^2.1692.0` | `bucket.service.ts`, `bucket.controller.ts:291` |
| Upload | Multer (`FileInterceptor`) | `multer ^2.0.2` | `bucket.controller.ts:42` |
| Validação declarativa | class-validator / class-transformer | `^0.14.1` / `^0.5.1` | DTOs (48 de 102 com validadores) — **sem pipe ativo** |
| Planilhas | `danfojs-node` | `^1.2.0` | `diligencia-bulk-create-utils.ts` |
| Detecção de tipo | `file-type` + `mime-types` | `^16.5.4` / `^3.0.2` | `diligencia.service.ts:29-30,1467-1473` |
| Sanitização HTML | `sanitize-html` | `^2.17.0` | `utils/sanitize-html.ts` |
| Util | lodash | `^4.17.21` | `text.utils.ts` |

### 2.2 Dependências declaradas sem uso efetivo (verificado por grep em `src/` e `scripts/`)

- `mongoose` / `@nestjs/mongoose` — nenhum import; não há `MongooseModule` no `app.module.ts`.
- `playwright` — nenhum import; porém o `Dockerfile` instala Chromium `--with-deps` e define `PLAYWRIGHT_BROWSERS_PATH`.
- `ejs` — o `MailService` lê templates `.html` e faz `replace` manual; sem `ejs.render`.
- `pdfkit` / `@types/pdfkit` — **usado** em `bucket.service.ts` (`convertImageToPdf`, PDFKit para converter imagem→PDF).
- `@nestjs/mongoose` — fantasma.

### 2.3 Scripts npm (`package.json:8-40`)

| Script | Comando | Efeito |
|---|---|---|
| `build` | `nest build` | compila para `dist/` (assets de e-mail copiados via `nest-cli.json`) |
| `format` | `prettier --write "src/**/*.ts" "test/**/*.ts"` | formata (conflita com eslint — §15) |
| `start` | `node dist/src/main.js` | inicia build compilado (porta 5000 hardcoded) |
| `start:dev` | `nest start --watch` | dev com watch |
| `start:debug` | `nest start --debug --watch` | dev com inspector |
| `start:prod` | `node dist/src/main` | idem `start` sem `.js` |
| `lint` | `eslint "{src,apps,libs,test}/**/*.ts" --fix` | lint + fix |
| `test` | `jest` | jest com `rootDir: src`, `testRegex .spec.ts` → **nenhum teste existe** |
| `test:cov`, `test:watch`, `test:debug` | jest variantes | idem |
| `test:e2e` | `jest --config ./test/jest-e2e.json` | 1 arquivo e2e quebrado (§14) |
| `test:processExcelFile` | `ts-node src/utils/bulk-import-diligencia.ts` | **arquivo inexistente** (script quebrado) |
| `script:dev:capitalize` / `script:prod:capitalize` | `ts-node ... scripts/capitalize-names` / `node dist/scripts/capitalize-names` | capitaliza nomes em `correspondente`, `advogado`, `preposto` |
| `script:dev:create-pessoas` / `prod` | idem | cria linhas `pessoa` para registros sem `pessoa_id` |
| `script:dev:update-correspondente-cards[:run]` / `prod[:run]` | idem | aplica cartões amarelo/vermelho via CSV embutido; default dry-run; `--run` grava |
| `script:dev:update-cliente-identificadores[:run]` / `prod[:run]` | idem | cria/atualiza `cliente_identificador` a partir de mapa CNPJ hardcoded; default dry-run |
| `script:dev:deduplicate-correspondentes[:run]` / `prod[:run]` | idem | deduplica correspondentes por CPF; default dry-run; `--run` grava |
| `script:dev:test-email` | idem | envia e-mail de teste via SendPulse (não sai com erro) |
| `script:dev:test-password-reset` | idem | cria usuário de teste, roda DDL e exercita o fluxo de reset |

> `scripts/test-password-constraints.ts` **não tem** script npm correspondente; `scripts/bootstrap.ts` é lib interna (`runScript`), não uma entrada.

### 2.4 Ferramentas de desenvolvimento (`devDependencies`)

`@nestjs/cli ^10`, `@nestjs/schematics ^10`, `@nestjs/testing ^10`, `@types/*`, `eslint ^8.42` + `@typescript-eslint/eslint-plugin ^6` + `eslint-config-prettier ^9` + `eslint-plugin-prettier ^5`, `prettier ^3`, `jest ^29.5` + `ts-jest ^29.1`, `supertest ^6.3`, `ts-node ^10.9`, `tsconfig-paths ^4.2`, `ts-loader ^9.4`, `typescript ^5.1.3`.

### 2.5 Convenções de código

- Arquitetura **NestJS modular**: um diretório por módulo em `src/modules/<nome>/` com `*.module.ts`, `*.controller.ts`, `*.service.ts`, `dto/`, `entities/`, `mappers/`, e (quando aplicável) `guards/`, `decorators/`, `enums/`, `strategies/`, `transports/`, `templates/`, `exceptions/`.
- **DTO de entrada** (`create-*.dto.ts`, `update-*.dto.ts`) e **DTO de resposta** (`*-response.dto.ts`) separados; mapeamento explícito via funções/classes `*Mapper` + `plainToInstance(..., { excludeExtraneousValues: true, groups: [role] })` — **whitelist por role** feita no mapper (ex.: `diligencia.mapper.ts`).
- **Soft delete** por coluna booleana `ativo` (padrão em quase todas as tabelas de cadastro/diligência), não por deleção física — exceções: `auto-orientacao.service.remove`, `correspondente-feedback.service.remove` (hard delete), `equipe.service.removeEquipe` e `tribunal.service.remove` (hard delete).
- **Datas**: colunas `timestamp` (sem timezone); `data_inclusao` com default `CURRENT_TIMESTAMP`; há conversão explícita por timezone em `update` (`toLocaleString('en-US', { timeZone: 'America/Sao_Paulo' })`, `diligencia.service.ts:820`) — **grava String em coluna timestamp** (achado de risco, §16).
- **Nomenclatura**: banco em `snake_case` (PT-BR: `razao_social`, `valor_cliente`); código TS em `camelCase`/`PascalCase`; conteúdo misto PT/EN (mensagens de exceção em PT-BR na maioria, algumas em EN).

---

## 3. Estrutura de pastas e arquivos

### 3.1 Árvore anotada (raiz do repositório)

```
audience-management-api/
├── .eslintrc.js            # ESLint com @typescript-eslint/recommended (plugin prettier comentado na linha 11)
├── .gitignore
├── .prettierrc             # { "singleQuote": true, "trailingComma": "all" } — contradiz eslint (semi: never, comma-dangle: never)
├── .vscode/launch.json
├── Dockerfile              # multi-stage node:20-slim; instala Chromium do Playwright (não usado)
├── README.md               # parcialmente desatualizado (ver §15.6)
├── docker-compose.yml      # root: postgres + app (usa DATABASE_URL que o código NÃO lê)
├── nest-cli.json           # sourceRoot src, deleteOutDir true, assets ["modules/mail/templates/**/*"], watchAssets true
├── package.json / package-lock.json
├── tsconfig.json           # target ES2021, commonjs, sem paths, strict* desligados
├── tsconfig.build.json
├── scripts/                # scripts operacionais (CLI) + dumps SQL
│   ├── bootstrap.ts        # runScript(fn): createApplicationContext(AppModule) — sobe o app inteiro (crons incluídos)
│   ├── capitalize-names.ts
│   ├── create-pessoas.ts
│   ├── deduplicate-correspondentes.ts   # 420 linhas; dry-run default; --run grava
│   ├── test-email.ts
│   ├── test-password-constraints.ts     # sem npm script
│   ├── test-password-reset.ts           # roda DDL em runtime
│   ├── update-cliente-identificadores.ts # 354 linhas; dados CNPJ/e-mail hardcoded
│   ├── update-correspondente-cards.ts    # 385 linhas; CSV com ~187 CPFs/OABs reais embutido
│   └── db/
│       ├── create.sql      # 44 tabelas, 34 índices + 1 índice único, 1 CHECK; usa gen_random_uuid() e uuid_generate_v4() (sem CREATE EXTENSION); a FK da tabela nova para cliente_identificador quebra base limpa (ver §9.7)
│       ├── alter.sql       # 309 linhas; tabelas/colunas/FKs/índices adicionados depois (inclui as colunas fiscais do identificador e cliente.sem_retencao no fim)
│       ├── insert.sql      # seeds (usuarios, tipos, categorias, tribunais, etc.)
│       └── audience-managment-diagram.png  # diagrama ER ANTIGO (desatualizado)
├── test/
│   ├── app.e2e-spec.ts     # único teste; espera GET / => 'Hello World!' (rota não existe)
│   └── jest-e2e.json
└── src/
    ├── main.ts             # bootstrap: porta 5000, Swagger /swagger, CORS *, limite 10mb, filtro global, Winston
    ├── app.module.ts       # ConfigModule global, EventEmitter, Logging, TypeORM (synchronize:false, logging:true), 21 módulos
    ├── docker-compose.yml  # cópia do compose só-postgres (o README manda usar este via `cd src`)
    ├── config/
    │   └── logger.config.ts            # Winston: console + DailyRotateFile (application/error)
    ├── filters/
    │   └── http-exception.filter.ts    # filtro global de exceções (loga headers/body — ver §16)
    ├── utils/
    │   ├── index.ts                    # barrel: exporta só TextUtils, Sanitizer, PhoneUtils, PromiseUtils
    │   ├── sanitize-html.ts            # Sanitizer (sanitize-html; allowedTags + span style color)
    │   ├── phone.utils.ts              # PhoneUtils (E.164, 9º dígito, equivalência)
    │   ├── promise.utils.ts            # PromiseUtils.sleep/retry
    │   ├── text.utils.ts               # TextUtils (normalize, ILIKE accent-insensitive, capitalize, stripHtml, sanitizeWabaText, truncate)
    │   ├── db-exceptions-handler.ts    # handleDbError: só mapeia Postgres 23505 → ConflictException
    │   └── diligencia-bulk-create-utils.ts  # readExcelFile, validateExcelFile (danfojs)
    └── modules/
        ├── advogado/        # advogado.controller/service/module; dto/(create, update, response); entities/advogado.entity; mappers/advogado.mapper
        ├── auth/            # auth.controller/service/module; decorators/(get-user, public, roles); dto/(auth-response, change-password, login, register, request-password-change, reset-password); enums/role.enum; guards/(cliente-required, jwt-auth, roles); mappers/auth.mapper; strategies/jwt.strategy
        ├── auto-orientacao/ # controller/service/module; dto/(auto-orientacao-response, create, find-match, update); entities/auto-orientacao.entity; mappers/auto-orientacao.mapper
        ├── bucket/          # controller/service/module; dto/(delete-file, download-file, upload-file) — S3/DO Spaces
        ├── cliente/         # controller/service/module; 8 entidades (cliente, cliente-bookmark, cliente-contato-pessoa, cliente-contrato, cliente-email, cliente-endereco, cliente-identificador, cliente-identificador-endereco) + 7 mappers + DTOs
        ├── configuracao/    # controller/service/module; decorators/modulo-configuracao.decorator; dto/(configuracao-response, create, update); entities/configuracao.entity; enums/configuracao.enum; mappers/configuracao.mapper
        ├── correspondente/  # controller/service/module; entities/(correspondente, correspondente-comarca); dto/(create, update, correspondente-response, correspondente-comarca-response); mappers/correspondente.mapper
        ├── correspondente-feedback/  # controller/service/module; dto/(create, update, response); entities/correspondente-feedback.entity; mappers/
        ├── diligencia/      # NÚCLEO: diligencia.controller, diligencia-external.controller, anexo-categoria.controller, diligencia.service (1525 linhas), anexo-categoria.service; dto/ (13 arquivos); entities/ (anexo, anexo-categoria, comentario, diligencia, diligencia-advogado, diligencia-preposto, diligencia-status); enums/diligencia.status.enum; mappers/ (5)
        ├── diligencia-bulk-create/  # controller/service/module; dto/diligencia-bulk-config.dto; entities/diligencia-bulk-config.entity; exceptions/diligencia-bulk-create.exception
        ├── equipe/          # controller/service/module; entities/(equipe, equipe-membro); dto/ (6); mappers/ (2)
        ├── integrations/
        │   └── sendpulse/   # sendpulse.module, sendpulse.service (1062 linhas); dto/(create-sendpulse-contato, sendpulse-contato-response, sendpulse-interactive-payload, sendpulse-interfaces, sendpulse-waba-payload); entities/(sendpulse-contato, sendpulse-contato-status); enums/sendpulse-contato-status.enum
        ├── local/           # local.controller, tribunal.controller, local.service, tribunal.service; dto/(estado, municipio, municipio-regiao, tribunal × create/update/response); entities/(estado, municipio, municipio-regiao, tribunal); mappers/tribunal.mapper
        ├── logging/         # logging.module (@Global), entities/log.entity, transports/database.transport
        ├── mail/            # mail.module (@Global), mail.service; dto/send-email.dto; entities/email-queue.entity; templates/(header.html, footer.html, password-reset.html)
        ├── pessoa/          # pessoa.service (sem controller HTTP), pessoa.module; dto/(create-pessoa, pessoa-response, tipo-pessoa-response); entities/(pessoa, tipo_pessoa); enums/pessoa.enum; mappers/pessoa.mapper
        ├── preposto/        # preposto.controller/service/module; dto/(create, update, response); entities/preposto.entity; mappers/
        ├── tipo-audiencia/  # controller/service/module; dto/(create, update, response); entities/tipo-audiencia.entity; mappers/
        ├── tipo-diligencia/ # controller/service/module; entities/(tipo-diligencia, tipo-diligencia-categoria); dto/(create/update tipo-diligencia e categoria, responses); mappers/ (2)
        ├── usuario/         # usuario.controller/service/module; dto/(create, update, response); entities/usuario.entity; mappers/usuario.mapper
        └── waba/            # waba.controller, waba.service (4092 linhas), waba.module; dto/check-in-templates.dto; entities/(waba-checkin, waba-config, waba-message); enums/(waba-message-type, waba-status, waba-template-name)
```

### 3.2 Desvios de padrão e inconsistências estruturais

1. **`pessoa` não tem controller HTTP** — é módulo somente-serviço (`pessoa.module.ts` declara `PessoaService` e exporta). A criação de `pessoa` acontece dentro dos services de `advogado`, `preposto` e `correspondente` (via `PessoaService.transactionCreate`).
2. **`anexo-categoria` não tem módulo próprio** — controller e service vivem dentro de `src/modules/diligencia/` e são registrados no `DiligenciaModule`.
3. **`local` tem dois controllers** — `local.controller.ts` (`@Controller('locais')`) e `tribunal.controller.ts` (`@Controller('tribunais')`) no mesmo `LocalModule`; `tribunal.service.ts` é um service separado de `local.service.ts`.
4. **`diligencia-external.controller.ts`** — controller paralelo exposto em `/external/diligencia` **sem guards**; a autorização é um token estático em body comparado com `EXTERNAL_ANEXO_TOKEN` com `!==` (`diligencia-external.controller.ts:23-25`).
5. **`integrations/sendpulse`** é o único módulo aninhado em subpasta `integrations/`.
6. **Diretório `src/docker-compose.yml` duplicado** — o README manda rodar `cd src && docker-compose up --build`, que sobe **apenas o Postgres** (`src/docker-compose.yml`); há outro `docker-compose.yml` na raiz com `postgres` + `app`.
7. **Decorator de metadado em entidades** (`@ModuloConfiguracao({ nome, ordem })`) em 6 entidades (`Advogado`, `Cliente`, `Correspondente`, `Diligencia`, `Preposto`, `Usuario`) — usado para descobrir "módulos disponíveis" na configuração dinâmica (§7.21).
8. **Arquivo de util `diligencia-bulk-create-utils.ts`** mora em `src/utils/` mas pertence ao módulo `diligencia-bulk-create`; não é exportado pelo barrel `utils/index.ts`.
9. **`src/config/`** contém só `logger.config.ts` (TypeORM config é inline no `app.module.ts`).
10. **Ausência de `AppController`/`AppService`** — o projeto não tem rota raiz (`/`) nem healthcheck.

---

## 4. Arquitetura e fluxo de uma requisição

### 4.1 Bootstrap (`src/main.ts`, 49 linhas)

| Passo | Detalhe | Linha |
|---|---|---|
| Criação | `NestFactory.create(AppModule)` | 10 |
| Body limits | `json({ limit: '10mb' })`, `urlencoded({ extended: true, limit: '10mb' })` | 12-13 |
| Logger | `app.useLogger(app.get(WINSTON_MODULE_NEST_PROVIDER))` | 16 |
| Filtro global | `app.useGlobalFilters(new GlobalExceptionFilter(app.get(WINSTON_MODULE_NEST_PROVIDER)))` | 19 |
| Swagger | `DocumentBuilder` title `'Gestão de audiências'`, description `'API para Gestão de Audiências'`, version `'1.0'`, `addBearerAuth({ type:'http', scheme:'bearer', bearerFormat:'JWT', name:'JWT', in:'header' }, 'JWT-auth')`; `SwaggerModule.setup('swagger', app, document)` → **`/swagger`** | 21-39 |
| CORS | `origin: '*'`, `methods: 'GET,HEAD,PUT,PATCH,POST,DELETE'`, `allowedHeaders: 'Content-Type, Accept, Authorization'` | 41-45 |
| Porta | `await app.listen(5000)` — **hardcoded** (não lê `PORT`) | 47 |
| Global prefix | **NÃO existe** `setGlobalPrefix` → todas as rotas ficam na raiz do domínio | — |
| Pipes globais | **NÃO existe** `ValidationPipe`/`APP_PIPE`/`useGlobalPipes` (`grep` = 0) | — |
| Interceptors / guards globais | **Nenhum** (`APP_GUARD`/`APP_INTERCEPTOR` = 0) | — |
| Middlewares de segurança | Nenhum `helmet`, `compression`, `throttler`, rate-limit | — |

### 4.2 `AppModule` (`src/app.module.ts`)

- `ConfigModule.forRoot({ isGlobal: true })` — sem `envFilePath`; lê `.env` do `process.cwd()`.
- `EventEmitterModule.forRoot()`.
- `ScheduleModule.forRoot()` **não está no AppModule**; é repetido dentro de `MailModule` (`mail.module.ts:12`) e `WabaModule` (`waba.module.ts:20`).
- `TypeORM` via `forRootAsync`/`ConfigService`:

| Opção | Valor |
|---|---|
| `type` | `'postgres'` |
| `host/port/username/password/database` | `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE` |
| `entities` | `[__dirname + '/**/*.entity{.ts,.js}']` (glob em runtime) |
| `synchronize` | `false` (schema gerenciado por `scripts/db/*.sql`) |
| `logging` | `true` (todas as queries SQL logadas) |
| `poolSize` / `extra` | `20` / `max: 20`, `idleTimeoutMillis: 30000`, `connectionTimeoutMillis: 2000` |
| `ssl` | `configService.get('DB_SSL') && configService.get('DB_SSL') === 'false' ? false : { rejectUnauthorized: false }` — **lógica invertida**: `DB_SSL` ausente ⇒ SSL **ligado**; sempre com `rejectUnauthorized: false` |
| `migrations` | não declaradas |

- `LoggingModule` (global) é importado antes do TypeORM.
- Importa 21 módulos de feature (lista em `app.module.ts:59-78`), com `controllers: []` e `providers: []`.

### 4.3 Cadeia de autenticação/autorização

1. **`JwtAuthGuard`** (`auth/guards/jwt-auth.guard.ts`) — estende `AuthGuard('jwt')`; respeita `@Public()` (metadata `isPublic`, `IS_PUBLIC_KEY = 'isPublic'`).
2. **`JwtStrategy`** (`auth/strategies/jwt.strategy.ts`) — `ExtractJwt.fromAuthHeaderAsBearerToken()`, `ignoreExpiration: false`, `secretOrKey: configService.getOrThrow('JWT_SECRET')`; em `validate(payload)` chama `authService.validateUser(payload.sub)` que busca `id + is_active:true` no repositório de `Usuario` e devolve `UserDto { id, email, role, cliente_ids }`.
   - Para `role='cliente'`, `validateUser` filtra clientes **ativos** e lança `UnauthorizedException('Cliente inativo ou não encontrado')` se sobrar nenhum.
   - Observação: `UserDto` também declara `name` e `is_super_admin`, mas `validateUser` **não** os devolve → `request.user.name`/`is_super_admin` são `undefined` dentro de rotas.
3. **`RolesGuard`** (`auth/guards/roles.guard.ts`) — lê `isPublic` (string literal igual ao `IS_PUBLIC_KEY`) e `roles` (`ROLES_KEY = 'roles'`); **se a rota não tiver `@Roles(...)`, libera qualquer usuário autenticado**; senão exige `requiredRoles.includes(user.role)` (sem `ForbiddenException` customizada — retorna `false` → 403 padrão do Nest).
4. **`ClienteRequiredGuard`** (`auth/guards/cliente-required.guard.ts`) — aplicado em `cliente`, `diligencia`, `usuario` controllers: para `role='cliente'` exige `user.cliente_ids` não-vazio (senão `NotFoundException('Cliente não encontrado')`) e, se a rota tiver `:clienteId` numérico, exige que esteja em `user.cliente_ids` (senão `ForbiddenException('Acesso negado a este cliente')`).
5. **JWT** — payload `{ sub: user.id, email, role }`; `expiresIn: '10h'` fixo (`auth.module.ts:17`); **não há refresh token, nem revogação/blacklist**; `JWT_SECRET` sem valor padrão (`getOrThrow`).
6. **Rota pública de único membro** — `diligencia-external.controller.ts` não tem guard; a validação é `dto.token !== process.env.EXTERNAL_ANEXO_TOKEN` (comparação simples, sem `timingSafeEqual`, sem throttle). É a única rota fora do padrão JWT.

### 4.4 Validação de entrada — **ausente em runtime**

Não há `ValidationPipe` em nenhum lugar do código (confirmado por `grep -rn "ValidationPipe|APP_PIPE|UsePipes|Pipes" src scripts` → 0 resultados).

Consequências concretas:
- Os **48 DTOs** que usam `class-validator` (de 102 arquivos `*.dto.ts`) têm seus decoradores (`@IsEmail`, `@MinLength(6)`, `@IsEnum`, `@IsOptional`, `@ValidateNested`, `@Type`, etc.) **não aplicados**;
- não há `whitelist`/`forbidNonWhitelisted` → campos extras do JSON passam; não há coerção de tipos;
- exceções são os pipes **explícitos** em parâmetros: `ParseIntPipe({ optional: true })` e `ParseBoolPipe({ optional: true })` em `diligencia.controller.ts:77,80-82,163,166-167` (em `financial-data`, linhas 208-211, os pipes não são `optional`);
- checagens manuais dentro dos services compensam parte (ex.: `if (!email || !password || !name) throw BadRequestException(...)` em `auth.service.ts:25-27`).

### 4.5 Serialização de saída

- Retorno dos controllers é bruto (entidade/DTO), sem `ClassSerializerInterceptor` global.
- Os **mappers** usam `plainToInstance(Dto, source, { excludeExtraneousValues: true, groups: [role.toString()] })` — ex.: `diligencia.mapper.ts`. Campos só aparecem se tiverem `@Expose()`.
- `DiligenciaResponseDto` filtra: `advogados*`/`prepostos*` por `ativo` e por `interno` (internos só aparecem para `admin`/`operador`); `anexos` por `ativo` e `!categoria.is_private` para `cliente`; `comentarios` por `ativo`. `valor_correspondente`, `correspondente_id` e `correspondente` têm `@Expose({ groups: [ADMIN, OPERADOR] })` — ocultos para `cliente`/`user`.

### 4.6 Tratamento de erros (filtro global)

`GlobalExceptionFilter` (`src/filters/http-exception.filter.ts`) — `@Catch()` pega tudo:

- status: `HttpException ? getStatus() : 500`;
- corpo base (erro não-HTTP): `{ status_code: 500, message: 'Internal server error' }`;
- para `HttpException`: se `getResponse()` é string → `{ status_code, message }`; se objeto → **spread do objeto do Nest sem normalizar** (erros padrão do Nest saem com `statusCode`/`error` em camelCase — contratos misturados);
- acrescenta `timestamp`, `path`, `method`; `stack` apenas se `NODE_ENV === 'development'`;
- **loga** `logger.error(message, { context: 'GlobalExceptionFilter', error, stack, path, method, status_code, metadata: { headers, query, body, params, ip, userAgent } })` — grava todo header (inclui `authorization`) e todo body (inclui `password` no login e `token` de reset) no `error.log`/`application-*.log` e, nível error, na tabela `log` via `DatabaseTransport`. **Achado de segurança relevante**.

### 4.7 Fluxo de eventos e agendamentos

- **EventEmitter**: único evento — `waba.webhook.received` emitido em `waba.service.ts:589` e consumido pelo próprio `WabaService` (`@OnEvent('waba.webhook.received')`, linha 593).
- **ScheduleModule**: registrado duas vezes (mail, waba). Crons (todos dentro de `WabaService` salvo o primeiro):
  - `MailService.processQueue` — `EVERY_MINUTE` (envia fila de e-mails);
  - `WabaService` — `EVERY_MINUTE` (2958), `EVERY_MINUTE` (3086), `EVERY_10_MINUTES` (3210), `EVERY_30_SECONDS` (3307), `EVERY_10_MINUTES` (3504), `'0 */1 * * * *'` (3735), `EVERY_HOUR` (3935); linha 3809 está comentada (`// @Cron(CronExpression.EVERY_MINUTE)`, `handlePendingResend`).

### 4.8 Diagrama do fluxo de uma requisição (texto)

```
Cliente HTTP (Web Next.js)
   │  Authorization: Bearer <JWT>   (exceto POST /auth/login, /auth/request-password-change, /auth/reset-password, POST /waba/webhook, POST /external/diligencia/anexo)
   ▼
NestJS HTTP (Express, porta 5000, sem prefixo)
   ▼
@UseGuards(JwtAuthGuard → JwtStrategy → passport-jwt → AuthService.validateUser)
   ▼
@UseGuards(RolesGuard: metadata 'roles')
   ▼
@UseGuards(ClienteRequiredGuard: role=cliente → params.clienteId ∈ cliente_ids)
   ▼
Controller (DTO de entrada recebido SEM validação/coerção — ver §4.4)
   ▼
Service (regras de negócio; TypeORM Repositories/QueryBuilder; transações quando há múltiplas escritas)
   ├─► ClienteService / AutoOrientacaoService / BucketService / WabaService / SendPulseService / MailService
   ▼
Mapper (plainToInstance + excludeExtraneousValues + groups[role])
   ▼
JSON de resposta  |  Erro → GlobalExceptionFilter (envelope + log completo em Winston/tabela log)
```

---

## 5. Configuração e variáveis de ambiente

Forma de leitura: `ConfigModule.forRoot({ isGlobal: true })` (lê `.env` do cwd) e acessos diretos `process.env.*` no bucket controller. **Não há `.env` versionado**; `.gitignore` ignora `.env*`.

| Variável | Onde é lida | Obrigatória? | Default no código | Papel |
|---|---|---|---|---|
| `NODE_ENV` | `filters/http-exception.filter.ts:52` | não | — | `development` inclui `stack` no corpo do erro |
| `DB_HOST` | `app.module.ts:39` | sim (conexão) | — | host Postgres |
| `DB_PORT` | `app.module.ts:40` | sim | — | porta Postgres |
| `DB_USERNAME` | `app.module.ts:41` | sim | — | usuário |
| `DB_PASSWORD` | `app.module.ts:42` | sim | — | senha |
| `DB_DATABASE` | `app.module.ts:43` | sim | — | nome do banco |
| `DB_SSL` | `app.module.ts:53` | não | (comportamento defeituoso — §4.2) | desliga SSL só se o valor for string `'false'` |
| `JWT_SECRET` | `jwt.strategy.ts:16` (`getOrThrow`), `auth.module.ts:16` (`get`) | **sim** | — | assina/valida JWT; expiração fixa `10h` |
| `AUTH_PASSWORD_EXPIRATION_DAYS` | `auth.service.ts:71` | não | `90` | dias até exigir troca de senha no login |
| `AUTH_PASSWORD_RESET_EXPIRIES_MINUTES` | `auth.service.ts:128` | não | `60` | validade do token de reset (minutos) |
| `FRONTEND_URL` | `auth.service.ts:135` | não | `http://localhost:3000` | monta `${FRONTEND_URL}/reset-password?token=...` |
| `EXTERNAL_ANEXO_TOKEN` | `diligencia-external.controller.ts:23` | **sim p/ usar a rota** | — | token estático do endpoint externo de anexo |
| `SENDPULSE_API_KEY` | `sendpulse.service.ts:26-28` | **sim** (senão `throw`) | — | Bearer da API SendPulse |
| `SENDPULSE_API_BASE_URL` | `sendpulse.service.ts:1018,1033` | não | `https://api.sendpulse.com` | usado só em `verifyAuth` e `sendEmail`; os demais endpoints WhatsApp têm URL **hardcoded** `https://api.sendpulse.com/...` |
| `SENDPULSE_API_FROM_EMAIL` | `sendpulse.service.ts` (`sendEmail`) | sim p/ e-mail | — | remetente |
| `SENDPULSE_API_FROM_NAME` | idem | sim p/ e-mail | — | nome do remetente |
| `SENDPULSE_BOT_ID` | `waba.service.ts` / `sendpulse.service.ts` (15 referências) | sim p/ WABA | — | bot WhatsApp padrão |
| `SENDPULSE_CHECKIN_BOT_ID` | idem (15 refs) | sim p/ check-in | fallback `SENDPULSE_BOT_ID` | bot de check-in |
| `SENDPULSE_CHECKIN_FLOW_ID` | `waba.service.ts` (`getBotAndFlowIds`) | sim p/ check-in | — | flow de check-in |
| `SENDPULSE_EMAIL_RATE_LIMIT` | `mail.service.ts:25` | não | `'10'` | e-mails por minuto da fila |
| `SENDPULSE_DISCORD_NOTIFICATION_CHANNEL` | `sendpulse.service.ts` (`sendDiscordNotification`) | não | — | webhook Discord (logs/avisos) |
| `SENDPULSE_DISCORD_NOTIFICATION_ERROR_CHANNEL` | `sendpulse.service.ts` (`sendDiscordErrorNotification`) | não | — | webhook Discord (erros) |
| `DO_SPACES_BUCKET` | `bucket.service.ts:27,125,165,212`; `bucket.controller.ts:290` | sim p/ arquivos | — | bucket DigitalOcean Spaces/S3 |
| `DO_SPACES_ENDPOINT` | idem (`:292`) | sim | — | endpoint S3 |
| `DO_SPACES_KEY` | idem (`:293`) | sim | — | access key |
| `DO_SPACES_SECRET` | idem (`:294`) | sim | — | secret key |
| `DO_SPACES_REGION` | idem (`:295`) | não | `us-east-1` | região |

> O `README.md` documenta apenas `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE`, `NODE_ENV`, `SENDPULSE_API_KEY`, `SENDPULSE_BOT_ID`, `SENDPULSE_CHECKIN_BOT_ID`, `SENDPULSE_CHECKIN_FLOW_ID`, `SENDPULSE_API_FROM_EMAIL`, `SENDPULSE_API_FROM_NAME`, `SENDPULSE_API_BASE_URL` — **faltam 14 variáveis usadas no código** (JWT_SECRET, EXTERNAL_ANEXO_TOKEN, DB_SSL, as de senha, FRONTEND_URL, DO_SPACES_*, SENDPULSE_EMAIL_RATE_LIMIT, SENDPULSE_DISCORD_*).

---

## 6. Modelo de domínio e regras de negócio transversais

### 6.1 Modelo conceitual

```
CLIENTE 1──N usuario_cliente N──1 USUARIO (role: admin | operador | cliente)
   │                                   │
   │ 1──N cliente_email               │ N──1 diligencia.usuario_id / usuario_responsavel
   │ 1──N cliente_endereco ── estado/municipio
   │ 1──N cliente_contato_pessoa
   │ 1──N cliente_contrato ── tipos_diligencia        (price por tipo de diligência)
   │ 1──N cliente_identificador                      (identificador de faturamento + e-mails de notificação)
   │ 1──N cliente_bookmark ── pessoa / diligencia     (favorito/bloqueado de pessoa por cliente)
   │ 1──N auto_orientacao                             (templates de orientação por cliente)
   │ 1──N diligencia
   │ 1──N correspondente_feedback
   │
DILIGENCIA 1──N anexo ──N─1 anexo_categoria
          1──N diligencia_comentario
          1──N diligencia_status (auditoria de mudança de status)
          1──N waba_checkin N──1 waba_message N──1 pessoa
          1──N diligencia_advogado N──1 advogado N──1 pessoa
          1──N diligencia_preposto N──1 preposto N──1 pessoa
          N──1 correspondente N──1 pessoa
          N──1 tipos_diligencia
          N──1 tipo_audiencia
          N──1 cliente

PESSOA (tipo_pessoa: ADVOGADO | CORRESPONDENTE | PREPOSTO) 1──1 advogado/preposto/correspondente
   ├─ 1──N equipe (dono) ──N equipe_membro ── pessoa (membro)
   ├─ 1──N sendpulse_contato ──N──1 sendpulse_contato_status
   └─ 1──N waba_message

ESTADO 1──N MUNICIPIO 1──N MUNICIPIO_REGIAO
MUNICIPIO 1──N TRIBUNAL_MUNICIPIO
CORRESPONDENTE 1──N CORRESPONDENTE_COMARCA  (comarca = string "UF - NomeMunicipio - NomeRegiao")
```

### 6.2 Ciclo de vida da diligência e status

- **Status é string livre** (`diligencia.status` varchar(50), default `''`), sem enum no banco. O `DiligenciaStatusEnum` define **6** literais: `pendente`, `cancelada`, `concluida`, `em_andamento`, `a_notificar`, `notificado`.
- O código também usa **3 valores fora do enum**: `finalizada`, `recebida`, `paga` — presentes em `statusToExclude = ['cancelada','finalizada','recebida','paga']` (findAll), `deveSerConcluida` (exclui `finalizada`,`concluida`,`cancelada`), nos `statusCounts` (8 chaves fixas) e no índice parcial SQL `idx_diligencia_active_open` (`alter.sql:252-254`).
- **Toda mudança de status gera linha em `diligencia_status`** (`diligencia_id`, `status`, `usuario_id`, `data_inclusao`, `justificativa`). A justificativa é exigida apenas para `cancelada` e a transição para `cancelada` exige `Role.ADMIN` (`ForbiddenException('Você não tem permissão para cancelar uma diligência.')` / `BadRequestException('Necessário especificar uma justificativa ao cancelar diligências.')`).
- **BUG**: na criação (`create`), a checagem usa `if (status_justificativa === 'cancelada')` em vez de `status === 'cancelada'` (`diligencia.service.ts:110`) → a regra de cancelamento nunca é aplicada na criação (e é aplicada por engano se alguém escrever "cancelada" na justificativa).
- **Automação**: `update` roda `handleAutomateGuidelines` (ver §6.5) que pode promover `a_notificar` → `em_andamento`.
- **Conclusão**: no `update`, quando `status` vira `concluida` e `data_conclusao` está vazia, preenche com `new Date().toLocaleString('en-US', { timeZone: 'America/Sao_Paulo' })` (**string de locale** gravada em coluna `timestamp` — bug de risco).
- **Faturamento por contrato**: no `update`, quando `status === 'concluida'` e `valor_cliente` está vazio ou `<= 0`, busca `cliente_contrato` pelo par `(cliente_id, tipo_diligencia_id)` e usa `price`.
- **`numero_os`**: gerado em `create` como `YYMM` + sequência de 7 dígitos (`generateNumeroOS`), pegando o maior `numero_os` com prefixo `YYMM%` (comparação lexicográfica). O bulk create soma `+25` mágico à sequência. Não há unique/lock em `numero_os` (corrida possível).
- **`bulkEdit`** (`PUT /diligencia/bulk`): atualiza `usuario_responsavel`, `status` (apenas os 4 valores `pendente`, `a_notificar`, `em_andamento`, `concluida`; exige que todas as selecionadas tenham o mesmo status), `advogadoIds` e `prepostoIds` (desativa vínculos **internos** existentes e reativa/cria os informados).
- **`bulkDelete`** (`DELETE /diligencia/bulk`): apesar do nome e da mensagem "Exclusão em massa", **não exclui diligências** — apenas desativa vínculos de advogados/prepostos **internos** (`clearAdvogadosInternos`/`clearPrepostosInternos`).
- **Soft delete**: `remove` desativa anexos, comentários, vínculos (advogado/preposto) e `diligencia.ativo = false`. Não toca `diligencia_status`.
- **Painel financeiro** (`GET /diligencia/financial-data`): só `status='concluida'`, `data_recebimento IS NULL`, filtrado por `user.cliente_ids` **sempre** (mesmo ADMIN/OPERADOR); `onlyCurrentMonth=true` → `data_conclusao` no mês corrente; `false` → `data_conclusao < 1º dia do mês` (exclui o mês corrente); `total_valor_cliente = SUM(valor_cliente)`; `groupByIdentificadorProprio=true` → `group_totals` por identificador.
- **Histórico** (`GET /diligencia/history`): mesmos filtros de `findAll` (inclusive `faturamentoCliente`/`faturamentoIdentificadorProprio`) sem `statusToExclude` e sem `deveSerConcluida`; sem `orderBy` e sem último status (status_justificativa sempre null).
- **Filtros de busca** (findAll/findByHistory): todos os campos via `TextUtils.addAccentInsensitiveCondition` (`LOWER(REGEXP_REPLACE(TRANSLATE(...))) ILIKE %valor%`): `correspondente`→`c.nome`, `cliente`→`cl.razao_social`, `numeroOs`, `numeroProcesso`, `estado`→`d.uf`, `cidade`→`d.municipio`, `cor`→`d.etiqueta`, `parteContraria`→**`d.parte_autora`**, `parteRepresentada`→**`d.parte_re`** (semântica inversa em relação aos rótulos do Swagger), `usuarioResponsavel`→`ur.name`, `identificadorProprio`, `numeroInterno`, `municipioRegiao`; `tipoDiligencia` aceita `'todas'` ou nome de **categoria** (busca `tipo_diligencia_categoria` por nome e usa os tipos vinculados) ou texto; `tipoAudiencia` compara `d.tipo_audiencia_id`; `deveSerConcluida` exige `resumo_ata` preenchido e `status NOT IN ('finalizada','concluida','cancelada')`; `dataInicio`/`dataFim` comparam `DATE(d.data_audiencia)`; `diligenciaStatus` filtra igualdade exata no status; `faturamentoIdentificadorProprio`/`faturamentoCliente` (novos, `ParseBoolPipe({ optional: true })`): se qualquer um for `true`, fazem `LEFT JOIN cliente_identificador ci ON ci.cliente_id = d.cliente_id AND ci.identificador = d.identificador_proprio AND ci.ativo = true`; `faturamentoIdentificadorProprio=true` exige `d.identificador_proprio` não nulo/vazio **e** (`ci.fiscal_cnpj IS NOT NULL OR ci.fiscal_cpf IS NOT NULL`); `faturamentoCliente=true` exige `d.identificador_proprio` nulo/vazio **ou** `ci.id IS NULL` **ou** ambos `fiscal_cnpj` e `fiscal_cpf` nulos (identificador inexistente/inativo cai aqui). Enviados os dois juntos, os `AND`s se contradizem → lista vazia. O join usa igualdade exata (sem normalizar caixa/espaços). `statusCounts` é calculado **antes** do filtro de status (contadores não refletem a lista filtrada).
- **Paginação**: `take = limit || 10`, `skip = ((page||1)-1)*take`, `orderBy('d.data_audiencia','ASC')`.
- **RBAC por linha**: para `Role.CLIENTE`, `findAll`/`findByHistory`/`findByPainel`/`findOne` filtram `d.cliente_id IN (:...clienteIds)`. `update`/`remove`/`bulkEdit`/`bulkDelete` são ADMIN/OPERADOR sem filtro de posse; `create` aceita CLIENTE (que ganha `cliente_id = user.cliente_ids[0]` se não informado).

### 6.3 Valores e faturamento

- `cliente` carrega flags de retenção tributária (`retem_iss`, `retem_irpj`, `retem_csll`, `retem_pis`, `retem_cofins`), `dia_vencimento_fatura`, `faturamento_por_identificador`, `faturamento_por_os`, `emitir_nf`, `enviar_dados_adv_prep`, `enviar_dados_adv_prep_trab`, `enviar_identificador_email`, `enviar_parte_rep_email`, `sem_retencao`, `automate_guidelines`. **Nenhuma dessas flags (exceto `automate_guidelines`) é lida por código de domínio** — são write-only (armazenadas e devolvidas, sem efeito); o mesmo vale para `sem_retencao` (nova) e para `fiscal_sem_retencao`/`fiscal_retem_*` do identificador — só `cliente_identificador.fiscal_cnpj`/`fiscal_cpf` são lidos (filtros de faturamento, §6.2).
- `cliente_contrato` = `(cliente_id, tipo_diligencia_id, price, description)` com UNIQUE `(cliente_id, tipo_diligencia_id)`; `price` decimal(15,2). Único ponto de leitura: `diligencia.service.update` ao concluir sem valor.
- `cliente_identificador` (`identificador`, `email_notificacao` jsonb, `ativo` + 10 campos fiscais `fiscal_cnpj`, `fiscal_cpf`, `fiscal_razao_social`, `fiscal_telefone`, `fiscal_retem_iss`, `fiscal_retem_irpj`, `fiscal_retem_csll`, `fiscal_retem_pis`, `fiscal_retem_cofins`, `fiscal_sem_retencao` + endereços 1:N em `cliente_identificador_endereco`) — usado pelo bulk-create para validar `identificador_proprio` da planilha quando o cliente tem identificadores; `email_notificacao` e os campos fiscais exceto `fiscal_cnpj`/`fiscal_cpf` são gravados e **nunca lidos**; `fiscal_cnpj`/`fiscal_cpf` são lidos pelos filtros de faturamento de `diligencia` (§6.2). Endereços do identificador (`estado_id`, `municipio_id`, `logradouro`, `numero`, `complemento`, `bairro`, `cep`, `ativo`) só são criados junto com o identificador (não há rota de update/delete de endereço do identificador).
- `diligencia.valor_correspondente` é gravado pela API mas não é somado em nenhum agregado; o `financial-data` expõe só `valor_cliente`; `DiligenciaClientFinancialDataResponseDto` não expõe `valor_correspondente`/`correspondente`.

### 6.4 Notificações WABA (WhatsApp) — regras principais

- **Trigger automático via cron** (`handleAudienciaNotifications`, a cada 10 min): diligências `ativo=true`, `status IN ('em_andamento','a_notificar')`, `data_audiencia` dentro do **dia UTC**, `tipoDiligencia.descricao LIKE 'Audiência%'` e `NOT LIKE '%virtual%'`; janela: `diff` (horas até a audiência, ajustado pelo `fuso_horario` via `getOffset`) entre `1` (minWindow hardcoded) e `checkin_window_hours` (default 4); respeita **horário silencioso** (`quiet_hours_start` default `'20:00:00'`, `quiet_hours_end` default `'07:00:00'`); dorme 500 ms entre envios.
- **Fluxo virtual** (`handleVirtualAudienciaNotifications`, a cada **30 s**): só `descricao LIKE '%virtual%'`; agrupa por `correspondente_id`; usa a primeira diligência do grupo para janela/quiet-hours; **só testa `diff > maxWindow`** (sem minWindow); dedupe por `CHECKIN_CORRESPONDENTE_VIRTUAL` enviado no dia; gera **HTML** com a lista de audiências (`generateVirtualAudienciaHtml`) e faz upload em `waba/checkin/html` no bucket; envia link com botões `virtual_list_sim` / `virtual_list_nao`; `tipo` de mensagem `CHECK-IN-CORRESPONDENTE-VIRTUAL`.
- **Quem é notificado**: fluxo individual → todos os prepostos/advogados ativos da diligência (`CHECK-IN`); quando `numPrepostos > 1 || numAdvogados > 1` → envia ao **correspondente** (`CHECK-IN-CORRESPONDENTE`) e o correspondente escolhe quem via lista interativa, disparando check-ins individuais em cascata. Cliente nunca recebe.
- **Templates WABA** (`WabaTemplateName`): `checkin_simples_sim_nao_u1`, `checkin_correspondente_u2`, `checkin_virtual_pdf_u1`; fora de produção (`NODE_ENV !== 'production'`) o nome vira `test_<nome>`.
- **Máquina de estados** (em `waba_message.status`: `PENDING|RESPONDED|EXPIRED|FAILED|RETRY` e em `waba_message.metadata.type` como string livre): `WAITING_FOR_PERSON_SELECTION`, `WAITING_FOR_NAO_REASON`, `WAITING_FOR_ORIENTACOES_CONFIRMATION`, `WAITING_FOR_VIRTUAL_LIST_CONFIRMATION`, `WAITING_FOR_VIRTUAL_LIST_NAO_REASON`, `VIRTUAL_AUDIENCIA_LIST`, `RETRY_ORIENTACOES_QUESTION`.
- **Check-in**: `waba_checkin` (1:1 com `waba_message` via `waba_message_id`, `diligencia_id`, `confirmed`, `responded_at`, `nao_reason`). Criado apenas para `CHECK-IN` e `CHECK-IN-CORRESPONDENTE`. Resposta "sim" → `WAITING_FOR_ORIENTACOES_CONFIRMATION`; "não" → pede motivo (texto) e grava `confirmed=false`. Responder de novo após `responded_at` → mensagem "já registrou resposta" + alerta Discord.
- **Etiqueta** (`diligencia.etiqueta`) usada como sinal: `#3b82f6` azul = sucesso (todos os checkins confirmados), `#ef4444` vermelho = recusa/falha, `#eab308` amarelo = auto-orientação aplicada.
- **Escalonamento** (`handleCheckInEscalation`, a cada 10 min): pega `PENDING|RESPONDED`, mensagens cujo `sent_at < now - checkin_expiration_minutes` (default 30; seed 60) ou audiência em <1h; marca `EXPIRED`, notifica Discord, reage à mensagem com `⌛` e responde ao destinatário com o texto de contato `(31) 9 9659-8338`.
- **Fallback de resposta** (`handleIncomingMessagesFallback`/`...Virtual`, a cada minuto): para quem não recebeu webhook, consulta `getRecentIncomingMessages` e fabrica um evento sintético para `processIncomingMessage`, com dedupe por `metadata @> {"last_incoming_id": <id>}`.
- **Retry** (`handleRetryMessages`, cron `'0 */1 * * * *'`): reenvia `status=RETRY` via `metadata.template` (tipo template) ou `metadata.message` (mensagem interativa); até 3 tentativas, depois `FAILED`. Sem rate-limit nesse laço.
- **Relatório** (`handleCheckInReport`, a cada hora): envia ao Discord contagem de enviados/processados/pendentes (presenciais e virtuais) do dia.
- **Webhook** (`POST /waba/webhook`, `@Public()`): qualquer origem; processa `direction === 1` ou `title === 'incoming_message'`; extrai `contact_id`, `message_id` (5 fallbacks), `pessoa_id` (herdado do `waba_message` pai pelo `external_id`), `responseText` (button/interactive/text) e `action` (payload/id/external_id, com decodificação base64→JSON quando aplicável). Dedupe por `last_incoming_id`. Emite evento `waba.webhook.received` e responde `{success:true}` imediatamente.
- **Normalização de telefone**: `PhoneUtils.formatPhone` (E.164: prefixa `+55` para 8–11 dígitos; `0` inicial removido), `arePhonesEquivalent` (ignora 9º dígito), `toggleNinthDigit`, `formatToSendPulseTelefone` (chave da tabela `sendpulse_contato.telefone`).
- **Modo de teste**: `waba_config.is_test_mode` redireciona todos os envios para números de teste (por tipo de destinatário: advogados/prepostos/correspondentes/geral) com escolha aleatória; `test_correspondentes_enabled_phone_numbers` é whitelist de quem realmente recebe no fluxo virtual.
- **Contato SendPulse**: `getContactId` busca local por `(bot_id, pessoa_id)` → por `(bot_id, telefone)` → remoto por telefone (5 variações) → cria contato. `sendpulse_contato` tem UNIQUE `(bot_id, sendpulse_id, pessoa_id)` e `(bot_id, telefone)`.

### 6.5 Auto-orientações (guidelines automáticas)

- `auto_orientacao`: `cliente_id`, `parte_re_keyword`, `instrucoes_keyword`, `template` (HTML sanitizado por `Sanitizer`). Sem `ativo` (delete físico), sem unique.
- **`POST /auto-orientacoes/match`** (`findMatch(cliente_id, parte_re, instrucoes)`): carrega **todos** os templates do cliente (`order id DESC`), e em memória: (1) se ambos inputs presentes, procura template cuja `parte_re_keyword` esteja contida em `parte_re` (lowercase, `includes`) e cuja `instrucoes_keyword` esteja contida em `instrucoes`; (2) senão, template com `parte_re_keyword` que case e **sem** `instrucoes_keyword`; (3) se `cliente_id` (sempre), template genérico (sem nenhuma keyword) → senão null. Sem scoring; desempate pelo `id` mais recente. Sem passo "só instruções". `POST /match` devolve `{}` quando não acha.
- **Consumo em diligência** (`handleAutomateGuidelines`, chamado só no `update`): se `status === 'a_notificar'` **e** `cliente.automate_guidelines` **e** `guidelines.trim() !== ''` **e** existir pelo menos 1 `auto_orientacao` do cliente → `send_guidelines = true`, `status = 'em_andamento'`, `etiqueta = '#eab308'`. Não usa `findMatch` nem o template.
- O `diligencia-bulk-create` **não** usa auto-orientação (guidelines vêm da planilha).

### 6.6 Importação em massa de diligências

- `POST /diligencia-bulk-create` (ADMIN, multipart `file` + `cliente_id` + `usuario_id`, `FileInterceptor` limit 20 MB).
- Config: `diligencia_bulk_config` (`max_rows`, `columns` JSONB `[{name, required}]`; seed `max_rows=200` e 13 colunas: `identificador_proprio`(false), `identificador_externo`(false), `tipo_diligencia`(true), `numero_processo`(true), `data`(true), `hora`(true), `parte_contraria`(true), `parte_representada`(true), `uf`(true), `municipio`(true), `local`(true), `instrucoes`(false), `orientacoes`(false)).
- `validateExcelFile` (danfojs `readExcel`): grava em `/tmp/<uuid>.xlsx`, remove colunas vazias, normaliza nomes `toLowerCase().trim()`, valida colunas obrigatórias (`As seguintes colunas obrigatórias não foram localizadas: ...`), `max_rows` (`A planilha possui mais de ${maxRows} registros. Divida em arquivos menores.`), exige `data`/`hora` como texto (senão `'A coluna Data deve estar no formato texto (string). ...'` / `'A coluna Hora ...'`).
- Validações linha-a-linha (N+1): município/UF (`validateMunicipio` via `findMunicipioByNomeUfCaseInsensitive`), identificador do cliente (se o cliente tiver identificadores), tipo de diligência (`findByDescription` — igualdade exata), tipo de audiência (`findByNomeCaseInsensitive` — unaccent ILIKE), número de processo (duplicados no arquivo e no banco — status `pendente|a_notificar|em_andamento`), parte contrária/representada, local, instruções, orientações, identificador externo, região (`findMunicipioRegiaoByNomeMunicipioCaseInsensitive`), e-mails da equipe (regex simples, separador vírgula). Linhas reportadas = `index + 2`.
- `validateDateTime`: aceita `dd/mm/yyyy` ou `yyyy-mm-dd` + `hh:mm[:ss]`, compara com "agora" no fuso do município (`Intl` IANA ou offset `GMT±h`), rejeita datas expiradas (`'Existem registros com data e hora de audiência já expiradas. ...'`). **Constrói `new Date(...T...:00.000Z)`** — grava a hora local como UTC (offset ignorado).
- Criação em transação única: cada linha vira `diligenciaService.create(...)` com `forceGuidelines=true`, `role: Role.CLIENTE` sintético, `cliente_ids:[givenClient.id]`; `numero_os` incrementa `startNumeroOsSequence + i` (start = último + 25); `status: 'pendente'`; `send_guidelines: !!guidelines`; aplica `defaultValues` do módulo `configuracao` (`entidade_alvo='Diligencia'`, `coluna_alvo` etc.).
- Exceção de negócio: `DiligenciaBulkCreateException` (HttpException 400 com `{statusCode, message, invalidRows}`). Resposta de sucesso: `{message:'Registros criados com sucesso.', createdCount, createdCountRange: `${addedRecords[0].numero_os} - ${addedRecords.at(-1).numero_os}`}`.

### 6.7 Configuração dinâmica (módulo `configuracao`)

- Tabela `configuracao_sistema` com índice único parcial `uq_configuracao_sistema_chave_ativa (chave) WHERE ativo=true`.
- Campos: `chave` (gerada por `gerarChave`: `${MODULO}_${slug}` a partir de `coluna_alvo`/`descricao`/`chave`, uppercase sem acentos), `valor` (texto), `descricao`, `tipo_dado` (default `'string'`), `modulo` (enum `geral|diligencia|financeiro|usuario`), `editavel`, `ativo`, `entidade_alvo`, `coluna_alvo`.
- **Tokens dinâmicos** (`TOKENS` em `configuracao.service.ts`): `DATA_ATUAL` (YYYY-MM-DD), `DATA_HORA_ATUAL` (Date ISO), `DATA_PRIMEIRO_DIA_MES`, `DATA_DIN_MES_DIA_[X]` (dia X do mês), `DATA_HORA_PRIMEIRO_DIA_MES`, `DATA_HORA_DIN_MES_DIA_[X]`, `DATA_HORA_DIN_MES_DIA_[X]_[H]_[M]`. `formatarValor` resolve os prefixos de token e aplica switch por `tipo_dado` (`number`→Number, `boolean`→'true', `json`→JSON.parse com fallback, `date`→new Date).
- **`GET /configuracao/default/:moduloId`** devolve `Record<coluna_alvo, {valor, editavel, tipo_dado}>` hidratado (usado pelo bulk-create). Rota **sem `@Roles`** → qualquer autenticado.
- **`listarModulosDisponiveis`** lê `@ModuloConfiguracao` metadata das entidades: Advogados(ordem 3), Clientes(5), Correspondentes(2), Diligências(1), Prepostos(4), Usuários(99). `listarColunasPorModulo` expõe colunas da entidade excluindo `id`, `ativo`, timestamps, `*_id`, jsonb.
- `validarCompatibilidadeTipo(entidade, coluna, tipoEnviado)` compara com `column.type` do TypeORM; para `varchar` o TypeORM reporta `character varying` → `tipo_dado` default `'string'` nunca casa → 400. `update` valida `gerarChave(dto)` mas grava `dto.chave` cru.

### 6.8 Pessoa, advogado, preposto e correspondente

- `Pessoa` é a identidade base (id numérico, `tipo_pessoa_id` FK, `waba_contact_id`, `ativo`). `tipo_pessoa` valores: `ADVOGADO`, `CORRESPONDENTE`, `PREPOSTO`.
- `PessoaService.transactionCreate(manager, tipoPessoaEnum)` cria a linha `Pessoa` dentro da transação de criação de advogado/preposto/correspondente. Não há controller HTTP.
- `advogado` (`nome`, `oab`, `telefone`, `email` nullable, `interno` bool default false, `ativo`) e `preposto` (`nome`, `cpf`, `telefone`, `email` nullable, `interno`, `ativo`) têm a mesma regra de duplicidade: **por coluna (e-mail, CPF/OAB) × interno × ativo** — no máximo 1 ativo com `interno=false` e 1 ativo com `interno=true` para cada valor; e-mails vazios/só espaços ignorados. Validação ocorre em `create` e em `update` quando o valor é enviado **ou** quando `interno` muda.
- `findAll` de `advodado`/`preposto` retorna **só externos** (`interno=false`); `internos` retorna só internos (`GET /advogados/internos`, `GET /prepostos/internos`).
- `correspondente` (`chave`, `nome`, `email`, `telefone`, `chave_pix`, `pix`, `oab`, `cpf`, `cnpj`, `observacoes`, `cartao_amarelo`, `cartao_vermelho`, `cartao_detalhes`, `ativo`) + `correspondente_comarca` (comarca, ativo; recriadas em bloco; sem unique). Duplicidade checada só por **CPF e CNPJ** entre ativos (`ConflictException('Correspondente com CPF ... já cadastrado')` / `... CNPJ ...`). `chave`/`email`/`oab` não são checados.
- `correspondente_feedback`: `nota` 1..5 (DTO `@Min(1) @Max(5)`, sem CHECK no banco), `feedback` texto, `correspondente_id` obrigatório, `diligencia_id`/`cliente_id` opcionais, `usuario_id` = JWT do criador. Delete físico. `findAll` aceita filtros por `correspondente_id`, `diligencia_id`, `cliente_id`, `usuario_id`, `start_date`/`end_date`.
- `equipe` (dono `pessoa_id` UNIQUE no banco; sem `ativo`; hard delete) e `equipe_membro` (`equipe_id` nullable, `pessoa_id`, `is_virtual` default false, `is_presencial` default true; UNIQUE `(equipe_id, pessoa_id)`). Consultas de membros por tipo (`ADVOGADO`/`PREPOSTO`, filtra `interno=false`, **sem filtro `ativo`**) e por comarca da diligência com bookmark `favorito`/`bloqueado` do cliente. `POST /equipes/:id/membros` **ignora o `:id`** e usa `equipe_id` do body (que é opcional).

### 6.9 Comarcas

- Não existe FK de `correspondente_comarca` para `municipio`/`municipio_regiao`: a comarca é **string** `"UF - NomeMunicipio"` ou `"UF - NomeMunicipio - NomeRegiao"` montada por `LocalService.findCorrespondentesByMunicipio` e comparada com `ILike` (sem wildcards) em `CorrespondenteService.findByComarca`.
- O módulo `equipe` monta a mesma string **sem a região** (`${uf} - ${municipio}`) — divergência de convenção.
- `local.service.ts` usa `unaccent()` em 7 queries (buscas e ordenação de estados, municípios e regiões), mas **`CREATE EXTENSION unaccent` não existe em nenhum DDL do repo**.

### 6.10 Bookmarks e agregados

- `cliente_bookmark` (`cliente_id`, `usuario_id` uuid, `pessoa_id`, `diligencia_id` nullable, `favorito`, `bloqueado`, `descricao`, timestamps; UNIQUE `(cliente_id, pessoa_id)`; sem `ativo`). Escopo por **cliente** (não por usuário); `usuario_id` é só auditoria. `createClienteBookmark` apaga o bookmark existente do par antes de criar o novo (transação).
- `ClienteBookmarkMapper` calcula `comarcas` para pessoa do tipo `ADVOGADO`/`PREPOSTO`: percorre `pessoa.membro_de_equipes[]` → `membro.equipe?.pessoa` (dono) → `correspondente?.comarcas[]` e devolve as comarcas ativas distintas.
- `GET /clientes/:id` devolve `emails`, `contratos` (com `tipoDiligencia`), `enderecos` (com `municipio_nome`, `estado_nome`, `estado_uf`), `contatos`; não devolve `ativo`/`created_at`/`updated_at` nem contagens.

### 6.11 Matriz RBAC resumida (por rota, ver §8)

| Recurso | GET (leitura) | POST/PATCH | DELETE |
|---|---|---|---|
| `auth` login/reset | públicos (sem guard) | — | — |
| `auth/register`, force-password-change | ADMIN | ADMIN | — |
| `auth/internal` | OPERADOR, ADMIN | — | — |
| `auth/admin` | ADMIN | — | — |
| `client` | CLIENTE, ADMIN, OPERADOR | — | — |
| `usuarios` list | qualquer autenticado | ADMIN | — |
| `usuarios/:id` | ADMIN | ADMIN | ADMIN |
| `clientes` list/getById | qualquer autenticado (CLIENTE filtrado) | — | — |
| `clientes` create/update/delete | — | ADMIN (create/update) | ADMIN (delete) |
| `clientes/:clienteId/contratos` | qualquer autenticado | ADMIN, OPERADOR | ADMIN, OPERADOR |
| `clientes/:clienteId/bookmarks` | qualquer autenticado | **sem `@Roles`** (qualquer autenticado) | **sem `@Roles`** (qualquer autenticado) |
| `clientes/:clienteId/identificadores` | qualquer autenticado | **sem `@Roles`** (qualquer autenticado) | **ADMIN** (`DELETE /clientes/identificadores/:id`, desde a PR #237) |
| `diligencia` | qualquer autenticado | create: ADMIN/OPERADOR/CLIENTE; update: ADMIN/OPERADOR; bulk: ADMIN/OPERADOR | id: ADMIN; bulk: ADMIN |
| `diligencia/financial-data` | ADMIN, OPERADOR, CLIENTE | — | — |
| `correspondentes` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN |
| `correspondente-feedbacks` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN |
| `advogados` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN |
| `prepostos` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN |
| `equipes` | ADMIN, OPERADOR | ADMIN, OPERADOR | membros: ADMIN/OPERADOR; equipe: ADMIN |
| `tipos-diligencia` (categorias e tipos) | qualquer autenticado | ADMIN (create/update) | ADMIN |
| `tipo-audiencia` | qualquer autenticado | ADMIN | ADMIN |
| `auto-orientacoes` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN, OPERADOR |
| `configuracao` | ADMIN (exceto `default/:moduloId` — qualquer autenticado) | ADMIN | ADMIN |
| `locais` (estados/municípios) | qualquer autenticado | ADMIN | ADMIN |
| `locais/municipios/regioes` | qualquer autenticado | ADMIN, OPERADOR | ADMIN, OPERADOR |
| `tribunais` | ADMIN, OPERADOR | ADMIN, OPERADOR | ADMIN |
| `bucket/*` | **qualquer autenticado** | **qualquer autenticado** (upload) | **qualquer autenticado** |
| `waba/webhook` | — | **`@Public()`** | — |
| `waba/check-in/send-template*` | — | ADMIN | — |
| `external/diligencia/anexo` | — | token estático no body | — |

> Em qualquer rota sem `@Roles`, `RolesGuard` devolve `true` para qualquer usuário autenticado (incluindo `cliente` e `user`).

---

## 7. Catálogo de módulos

Para cada módulo: finalidade, arquivos-chave, entidades, rotas (ver §8 para a tabela completa), regras do service e observações.

### 7.1 `auth` — autenticação e autorização

- **Arquivos:** `auth.controller.ts` (227 l), `auth.service.ts` (208 l), `auth.module.ts`, `decorators/{get-user,public,roles}.decorator.ts`, `dto/{auth-response,change-password,login,register,request-password-change,reset-password}.dto.ts`, `enums/role.enum.ts`, `guards/{cliente-required,jwt-auth,roles}.guard.ts`, `mappers/auth.mapper.ts`, `strategies/jwt.strategy.ts`.
- **Entidade:** usa `Usuario` (não tem entidade própria).
- **Regras (`auth.service.ts`):**
  - `register(email, password, name, role=Role.CLIENTE)`: exige os 3 campos (`'Email, password and name are required'`); e-mail único (`ConflictException('Email already registered')`); `bcrypt.hash(password, 10)`; `is_active=true`; emite JWT `{sub,email,role}` com `expiresIn '10h'` e **devolve o token do usuário criado**; não aplica `must_change_password`.
  - `login(email, password)`: `BadRequestException('Email and password are required')`; credenciais inválidas → `UnauthorizedException('Credenciais inválidas')` (mesma mensagem para email inexistente ou senha errada); **não checa `is_active`**; expiração periódica: `AUTH_PASSWORD_EXPIRATION_DAYS` (default 90), `diffDays = ceil(|now - last_password_change||created_at|/dia)`, se `> expirationDays` → `must_change_password=true`.
  - `validateUser(id)`: busca `{id, is_active:true}`; para `Role.CLIENTE` filtra `clientes` ativos e devolve `cliente_ids` dos ativos (se vazio → `UnauthorizedException('Cliente inativo ou não encontrado')`); para outros papéis devolve `cliente_ids` de todos os clientes. **Não preenche `name` nem `is_super_admin`.**
  - `requestPasswordChange(email)`: anti-enumeração (retorna mensagem genérica se não achar); token `crypto.randomBytes(32).toString('hex')` (64 hex) gravado **em texto claro** em `password_reset_token`; validade `AUTH_PASSWORD_RESET_EXPIRIES_MINUTES` (default 60); envia link `${FRONTEND_URL}/reset-password?token=...` via `mailService.sendPasswordResetLink` (enfileira).
  - `resetPassword(token, newPassword)`: query com `password_reset_expires: LessThan(new Date(Date.now() + 86400000))` — comentada como "Dummy check", depois checagem real `expires < now` → `BadRequestException('Token inválido ou expirado')`; proíbe senha igual (`'A nova senha deve ser diferente da senha atual'`); limpa token/expiração, `must_change_password=false`, `last_password_change=now`.
  - `changePassword(userId, dto)`: `NotFoundException('Usuário não encontrado')`; `currentPassword === newPassword` → erro; `bcrypt.compare` senão `BadRequestException('Senha atual incorreta')`; grava hash e limpa flags de reset.
  - `forcePasswordChange(userId)`: ADMIN; `NotFoundException('User not found')`; `must_change_password=true`.
- **JWT** (`auth.module.ts`): `secret: JWT_SECRET`, `signOptions.expiresIn = '10h'` fixo; sem refresh/rotação/blacklist. `JwtStrategy` usa `getOrThrow('JWT_SECRET')`, `ignoreExpiration:false`, `ExtractJwt.fromAuthHeaderAsBearerToken()`.
- **Mappers**: `auth.mapper.ts` tem `toUserDto`, `toAuthResponseDto` (sem must_change_password), `AuthMapper.toUserResponse` (cópia de toUserDto) e `AuthMapper.toAuthResponse` (com must_change_password). O controller usa só `AuthMapper.toAuthResponse`; `toAuthResponseDto` e `toUserResponse` são mortos (`toUserDto` é usado internamente).
- **Observações**: rotas decorativas de teste `/auth/internal`, `/auth/admin`, `/auth/client` seguem no código; `Role.USER='user'` aceito no `RegisterDto` mas proibido pelo CHECK do banco; política de senha é apenas `MinLength(6)` (não aplicada em runtime); DTOs com validadores inertes (§4.4).

### 7.2 `usuario`

- **Rotas**: `POST /usuarios` (ADMIN), `GET /usuarios` (**sem `@Roles`** — qualquer autenticado, com filtro por `cliente_ids` quando role=CLIENTE), `GET /usuarios/:id` (ADMIN), `PATCH /usuarios/:id` (ADMIN), `DELETE /usuarios/:id` (ADMIN, 204). Guards de classe: `JwtAuthGuard, RolesGuard, ClienteRequiredGuard`.
- **Service**: `create` — e-mail único (`ConflictException('Email already exists')`), `bcrypt.hash(10)`, valida `cliente_ids` (`BadRequestException('One or more client IDs are invalid')`), salva vínculo N:N; `findAll(user, showInactive)` — `is_active: !showInactive` + filtro por cliente se CLIENTE, relations `clientes`, sem paginação/ordem; `findOneUsuarioBy` — `select` sem `is_super_admin`/`must_change_password`; `update` — conflito de e-mail, rehash de senha **mutando o DTO**, valida `cliente_ids`, remove chaves null/undefined do DTO, `Object.assign` + save; `remove` — soft delete (`is_active=false`, 404 se inativo).
- **DTOs**: `CreateUsuarioDto` (email, password min 6, name, role enum inline `['operador','admin','cliente']`, `cliente_ids?`); `UpdateUsuarioDto = PartialType` de `@nestjs/mapped-types`; `UsuarioResponseDto` com `is_active` só para grupos ADMIN/OPERADOR, `clientes: ClienteResponseDto[]`.
- **Observações**: `usuario.controller.ts:43` passa `Role.USER` como grupo do mapper no create (is_active omitido); `findOneByEmail`, `findOneByCliente`, `updateNullEmails` são código morto; `remove` não revoga tokens nem limpa `usuario_cliente`.

### 7.3 `pessoa`

- **Sem controller HTTP.** `pessoa.module.ts` exporta só `PessoaService`.
- **Entidades**: `pessoa` (`id`, `tipo_pessoa_id` FK, `waba_contact_id`, `ativo`, timestamps; relações 1:1 com advogado/preposto/correspondente, 1:N equipes/membros/sendpulse_contatos) e `tipo_pessoa` (`id`, `codigo`, `nome`, `ativo`).
- **Service**: `transactionCreate(manager, tipoPessoaEnum)` — busca `TipoPessoa.codigo` (404 `'Not found'` se faltar), cria `Pessoa {tipo_pessoa_id, ativo:true}` no manager; `findOnePessoaBy` (privado) e `findOnePessoaOrFail(id)` (404 `'Not found'`) — sem chamadores dentro do módulo.
- **DTOs**: `CreatePessoaDto` (campos `@Exclude()` sem validadores — código morto); `PessoaResponseDto`, `TipoPessoaResponseDto`.
- **Mapper**: `PessoaMapper.toResponse(entity, role?)` com `groups: [role]`; `correspondente` só para ADMIN/OPERADOR.

### 7.4 `advogado`

- **Entidade**: `advogado` (`pessoa_id` 1:1 UNIQUE, `nome`, `oab`, `telefone`, `email` nullable, `interno` default false, `ativo`, timestamps). Decorada com `@ModuloConfiguracao({nome:'Advogados', ordem:3})`. Índice único parcial no banco: `uq_advogado_email_not_blank_interno (email, interno) WHERE email...` (`alter.sql:203-205`). O decorator `email: {unique:true}` diverge do banco.
- **Rotas** (todas ADMIN/OPERADOR; DELETE ADMIN): `POST /advogados`, `GET /advogados` (só externos), `GET /advogados/internos`, `GET /advogados/:id`, `PATCH /advogados/:id`, `DELETE /advogados/:id` (204).
- **Regras do service:** `create` — duplicidade por OAB e por e-mail **com `interno` e `ativo`** (`ConflictException('Já existe um advogado cadastrado com esta OAB (${oab})')` / `'... com este e-mail (${email})'`); normaliza `nome` com `TextUtils.capitalize` (muta DTO); transação com `PessoaService.transactionCreate(ADVOGADO)`; `catch → handleDbError` (23505 → 409 `'Duplicated record'`); blocos de checagem de telefone **comentados** (`55-63`, `155-167`); `findAll` só externos; `findInternos` só internos; `findOne` `{id, ativo:true}` 404 `'Advogado não encontrado (ID: ${id})'`; `update` revalida OAB/e-mail quando enviados ou quando `interno` muda (ignorando o próprio id), sem transação; `remove` soft delete.
- **DTOs**: `CreateAdvogadoDto` (nome, oab, telefone, email?, interno?); `UpdateAdvogadoDto = PartialType`; `AdvogadoResponseDto` (telefone/email só para ADMIN/OPERADOR; campo `bloqueado` preenchido em runtime por `equipe.service`).
- **Observações**: GET/PATCH retornam entidade crua (sem o gate de grupos do mapper); `findOneBy` privado é código morto; `capitalize` altera nomes próprios ("João da Silva" → "João Da Silva").

### 7.5 `preposto`

- **Entidade**: `preposto` (`pessoa_id` 1:1 UNIQUE, `nome`, `cpf`, `telefone` null, `email` null, `interno` default false, `ativo`, timestamps). `@ModuloConfiguracao({nome:'Prepostos', ordem:4})`. Banco: `uq_preposto_email_not_blank` (só email) **criado e nunca removido** (`alter.sql:188-190`; a linha 210 tenta `DROP CONSTRAINT IF EXISTS uq_advogado_email_not_blank` dentro do bloco do preposto) + `uq_preposto_email_not_blank_interno (email, interno)` (`alter.sql:213-215`). O índice antigo conflita com a regra por `interno` do service.
- **Rotas** (ADMIN/OPERADOR; DELETE ADMIN): `POST /prepostos`, `GET /prepostos` (só externos), `GET /prepostos/internos`, `GET /prepostos/:id`, `PATCH /prepostos/:id`, `DELETE /prepostos/:id` (204).
- **Regras do service:** `create` — regra "por coluna (email/cpf) × interno" — no máximo 1 ativo com `interno=false` e 1 com `interno=true`; vazios ignorados; mensagens `Já existe um preposto cadastrado com este e-mail (${email})` / `... com este CPF (${cpf})`; `nome` capitalizado; transação com `PessoaService.transactionCreate(PREPOSTO)`; `findAll` só externos / `findInternos` só internos; `findOne` 404 `Preposto não encontrado (ID: ${id})`; `update` revalida e-mail/CPF quando enviados ou quando `interno` muda; `remove` soft delete.
- **DTOs**: `CreatePrepostoDto` (nome, cpf, telefone?, email? `@IsEmail`, interno?); `UpdatePrepostoDto = PartialType`; `PrepostoResponseDto` inclui campo fantasma `bloqueado` (não existe na entidade).
- **Observações**: GET/PATCH retornam entidade crua; `remove` não desativa `Pessoa`.

### 7.6 `correspondente`

- **Entidades**: `correspondente` (`pessoa_id` 1:1, `chave`, `nome`, `email`, `telefone`, `chave_pix`, `pix`, `oab`, `cpf`, `cnpj`, `observacoes` default '', `cartao_amarelo`, `cartao_vermelho`, `cartao_detalhes`, `ativo`, timestamps) e `correspondente_comarca` (`correspondente_id`, `comarca`, `ativo`). `@ModuloConfiguracao({nome:'Correspondentes', ordem:2})`. Índice único parcial `uq_correspondente_cnpj_not_blank` (cnpj) em `alter.sql:281-283`.
- **Rotas** (ADMIN/OPERADOR; DELETE ADMIN): `POST /correspondentes`, `GET /correspondentes`, `GET /correspondentes/:id`, `PATCH /correspondentes/:id`, `DELETE /correspondentes/:id` (204). Rota indireta: `GET /locais/estados/:estadoId/municipios/:municipioId/correspondentes` lista correspondentes pela comarca.
- **Regras:** `create` — duplicidade só por `cpf` e `cnpj` entre ativos: `ConflictException('Correspondente com CPF ${cpf} já cadastrado')` / `... CNPJ ...`; transação com `PessoaService.transactionCreate(CORRESPONDENTE)`; `nome` capitalizado; cria comarcas em bloco e faz um segundo `save` no correspondente; `update` — revalida CPF/CNPJ se enviados e diferentes; **`correspondente.nome = TextUtils.capitalize(nome)` incondicional (linha 129)** → PATCH sem `nome` derruba com `TypeError` (500); com `comarcas` presente, faz soft delete de todas e recria; `remove` soft delete das comarcas + `ativo=false` (não desativa `Pessoa`); `findAll` usa `where {ativo:true, comarcas:[{ativo:true},{ativo:IsNull()}]}`; `findByComarca(comarcaNome)`: `ILike(comarcaNome)` com `comarcas.ativo=true`, `order: {nome:'ASC'}`.
- **Mapper**: `CorrespondenteMapper.toResponse(entity, role?)` — `email`, `telefone`, `chave_pix`, `pix`, `observacoes` com `@Expose({groups:[OPERADOR,ADMIN]})`.
- **Observações**: GET/PATCH retornam entidade crua (redação por grupo só no POST); comarcas sem unicidade/normalização; sem paginação/busca.

### 7.7 `correspondente-feedback`

- **Entidade** `correspondente_feedback`: `correspondente_id`, `diligencia_id` null, `cliente_id` null, `usuario_id` uuid null, `nota` int, `feedback` text, timestamps; sem `ativo`; sem CHECK de faixa de `nota`.
- **Rotas**: `POST` (ADMIN, OPERADOR), `GET` (ADMIN, OPERADOR; filtros `correspondente_id`, `diligencia_id`, `cliente_id`, `usuario_id`, `start_date`, `end_date`), `GET /:id`, `PATCH /:id` (ADMIN, OPERADOR), `DELETE /:id` (ADMIN, 204).
- **Regras:** `create(dto, usuarioId)` — arquiva `usuario_id` do JWT; sem validação de FKs e sem unique; `findAll` monta `where` por truthiness e usa `Between`/`MoreThanOrEqual`/`LessThanOrEqual` com `new Date(...)`; `relations: ['correspondente','usuario','cliente','diligencia']`; `order created_at DESC`; `update` `Object.assign` + save; `remove` **delete físico** (`repository.remove`).
- **Mapper**: `CorrespondenteFeedbackMapper.toResponse` — copia 9 campos + `correspondente_nome = correspondente.nome`, `usuario_nome = usuario.name`, `cliente_nome = cliente.razao_social`.
- **Observações**: sem paginação; sem checagem de autoria/coerência cliente×diligência; nota não validada em runtime.

### 7.8 `equipe`

- **Entidades**: `equipe` (`id`, `pessoa_id` UNIQUE no DDL, `pessoa` ManyToOne, `membros` OneToMany; sem `ativo`) e `equipe_membro` (`id`, `equipe_id` nullable `onDelete CASCADE`, `pessoa_id`, `is_virtual` default false, `is_presencial` default true; `@Unique(['equipe_id','pessoa_id'])`).
- **Rotas** (ADMIN/OPERADOR; DELETE equipe: ADMIN): `POST /equipes`, `GET /equipes`, `GET /equipes/:id`, `GET /equipes/pessoas/:pessoaId`, `GET /equipes/correspondentes/:correspondenteId`, `POST /equipes/:id/membros`, `DELETE /equipes/:id/membros/:membroId`, `PATCH /equipes/:id/membros/:membroId`, `DELETE /equipes/:id`, `GET /equipes/:id/membros/tipo/:tipoPessoa`, `GET /equipes/diligencia/:diligenciaId/membros/tipo/:tipoPessoa`, `GET /equipes/diligencia/:diligenciaId/correspondente/:correspondenteId/membros/tipo/:tipoPessoa`.
- **Regras:** `createEquipe` cria equipe + membros em lote sem transação; `findOneEquipe` relations `membros.pessoa`, `pessoa.tipo_pessoa`; `findAllEquipes` relations sem `tipo_pessoa`; `removeEquipe` **hard delete** (membros caem por CASCADE); `addMember(dto)` — valida equipe, conflito de membro duplicado (`Pessoa with ID ${pessoa_id} is already a member of equipe ${equipe_id}`), cria membro; `removeMember(equipeId, membroId)` 404 `Membro with ID ... not found in equipe ...`; `updateMember` `Object.assign`; `listEquipeMembrosByTipoPessoa` → `findEquipeMembrosByTipoPessoa` (filtra `interno:false` **sem `ativo`**; `[]` para tipo fora de ADVOGADO/PREPOSTO); `findClienteBookmarkedMembrosByDiligenciaAndTipo` — inner joins `membro.equipe` → `equipe.pessoa` (proprietário) → `Correspondente` → `correspondente.comarcas` (`comarca.comarca = :comarcaBusca` e `comarca.ativo`) → `ClienteBookmark` (`favorito=true`, `cliente_id = diligencia.cliente_id`); `mapOne` da entidade (Advogado/Preposto com `interno:false`); retorna `[{membro, correspondente}]`; **não calcula `bloqueado`**; `findMembrosByDiligenciaCorrespondente` — busca vínculos ativos da diligência, filtra `!interno`, calcula `bloqueado` por `cliente_bookmark.bloqueado`, e com `correspondenteId` filtra por `proprietario.id = correspondente.pessoa_id`; `NotFoundException('Not found.')` quando diligência inexistente.
- **Mapper**: `EquipeMapper`/`EquipeMembroMapper` — campos `pessoa`/`equipe` mapeados mas descartados pelo `excludeExtraneousValues` (DTOs não os têm); recursão mútua latente entre os dois mappers.

### 7.9 `cliente`

- **Entidades (8)**: `cliente` (id, chave, razao_social, cpf_cnpj, telefone, ativo, dia_vencimento_fatura, 14 flags, relations emails/usuarios/diligencias/contratos/enderecos/contatos; **sem timestamps**), `cliente_email` (email, descricao, ativo), `cliente_endereco` (estado_id, municipio_id, logradouro, numero, complemento, bairro, cep; sem ativo; UNIQUE cliente+estado+municipio), `cliente_contato_pessoa` (nome, cargo, telefone; sem ativo; UNIQUE cliente+telefone), `cliente_contrato` (tipo_diligencia_id, price decimal(15,2), description; UNIQUE cliente+tipo_diligencia; `onDelete CASCADE`), `cliente_bookmark`, `cliente_identificador` (identificador, email_notificacao jsonb, ativo, 10 campos fiscais, relação `enderecos` OneToMany; sem unique; sem relação TypeORM com Cliente), `cliente_identificador_endereco` (estado_id, municipio_id, logradouro, numero, complemento, bairro, cep, ativo; UNIQUE (cliente_identificador_id, estado_id, municipio_id) só no DDL; entidade sem `@Unique`).
- **Rotas** (ver §8; prefixo `/clientes`; guards de classe incluem `ClienteRequiredGuard`): CRUD do cliente (ADMIN escreve; leitura qualquer autenticado) + sub-recursos: contratos (`:clienteId/contratos`), bookmarks (`:clienteId/bookmarks`), identificadores (`:clienteId/identificadores` — POST/GET sem `@Roles`; `DELETE /clientes/identificadores/:id` **ADMIN** desde a PR #237).
- **Regras do service (`cliente.service.ts`, 629 l):**
  - `create`: **sem transação**; cria cliente, depois emails/enderecos/contatos em 3 saves; **sem qualquer checagem de unicidade** (nem `chave`/`cpf_cnpj`, que não têm unique no banco); sem `handleDbError` (UNIQUE de endereço/contato → 500); `sem_retencao` (flag nova) entra pelo spread de `clienteData` (write-only).
  - `findAll(user)`: `where {ativo:true, ...(CLIENTE && {id: In(cliente_ids)}), emails:[{ativo:true},{ativo:IsNull()}]}`, `relations:['emails']`, `order id ASC`; retorna entidades cruas (sem mapper). `retrieve(id,user)`: relations `emails`, `contratos.tipoDiligencia`, `enderecos.municipio/estado`, `contatos`; 404 `Cliente with ID ${id} not found`; devolve `ClienteMapper.toResponse`. **BUG**: `...(user.role===CLIENTE && { id: In(user.cliente_ids) })` sobrescreve `id` no `where` → para CLIENTE o `:id` é ignorado (mesmo no `findOne` interno).
  - `findClienteIdentificadorByClienteId(clienteId)`: `find` com `{cliente_id, ativo:true}` e `relations: { enderecos: { municipio: true, estado: true } }` (GET de identificadores e bulk-create).
  - `findClienteIdentificadorByIdentificador(clienteId, identificador)`: `LOWER(TRIM(q.identificador)) = LOWER(TRIM(:identificador))` + `cliente_id` + `ativo=true`; 404 `'Not found'`.
  - `createClienteIdentificador(clienteId, dto)`: separa `enderecos` do resto (`{ enderecos, ...identificadorData }`) e faz `trim` em `identificador`; checa duplicidade com **igualdade exata** sobre o valor trimado → 409 `'Identificador already exists for this client'`; cria o identificador com `...identificadorData` (aceita os 10 campos fiscais e qualquer campo extra, sem validação em runtime); salva; se `enderecos?.length`, cria as linhas de `cliente_identificador_endereco` com `cliente_identificador_id` e salva em lote; atribui `newIdentificador.enderecos` (sem relations `municipio`/`estado` carregadas). **Sem transação** — falha no save dos endereços deixa o identificador gravado sem endereços. `deleteClienteIdentificador(id)`: soft delete (`ativo=false`), 404 `'Identificador not found'`, só ADMIN via rota; **não desativa os endereços filhos**.
  - `update(id, dto)`: `Object.assign`; se `emails` → soft delete dos ativos + insere novos; se `enderecos` → **delete físico** + reinserção; se `contatos` → delete físico + reinserção; sem transação; não toca contratos/bookmarks/identificadores.
  - `remove(id)`: soft delete de `cliente_email` + `cliente.ativo=false`; não desativa sub-recursos nem verifica diligências.
  - **Contratos**: `findOneClienteContrato` `{id, cliente_id:clientId}` + tipoDiligencia; `findOneClienteContratoByTipoDiligencia` `{cliente_id, tipo_diligencia_id}` (pode retornar null; consumido por `diligencia.service`); `findAllClienteContratoByClientId`; `createClienteContrato` exige OPERADOR/ADMIN (`ForbiddenException()` sem mensagem), 404 `'Client not found'`, `create({cliente_id: clientId, ...payload})` (payload sobrescreve cliente_id), `cliente.contratos.push` + save (cascade insert), `catch → handleDbError`; `updateClienteContrato` valida posse pelo cliente, `Object.assign` + save; `deleteClienteContrato` `delete({id, cliente_id})`, 404 `'Contract not found'`.
  - **Bookmarks**: `createClienteBookmark(user, clientId, payload)` em transação: `delete({cliente_id, pessoa_id: payload.pessoa_id})` e `create({cliente_id: clientId, usuario_id: user.id, ...payload})` (**payload sobrescreve**); `listClienteBookmarks(clientId)` com relations profundas (`pessoa.tipo_pessoa`, `advogado`, `preposto`, `membro_de_equipes.equipe.pessoa.correspondente.comarcas`, `cliente`, `diligencia`); `findAllBookmarks()` sem where (todos); `updateClienteBookmark(user, clientId, id, payload)` `Object.assign` + save; `deleteClienteBookmark(clientId, id)` 404 `'Not found'`.
  - **Mappers**: `ClienteMapper.toResponse` (sub-mappers; `?? []`), `ClienteEmailMapper`, `ClienteContatoPessoaMapper`, `ClienteEnderecoMapper` (adiciona `municipio_nome`, `estado_nome`, `estado_uf`), `ClienteContratoMapper` (delega `tipoDiligencia`), `ClienteIdentificadorMapper` (cópia manual dos 10 campos fiscais + `enderecos` via `ClienteEnderecoMapper.toResponse(e as any)` — a entidade filha não tem `cliente_id` (sai `undefined`) e `municipio_nome`/`estado_nome`/`estado_uf` só vêm preenchidos quando as relations foram carregadas: no GET sim, no POST não), `ClienteBookmarkMapper.toResponse(entity, role)` (calcula `comarcas` como descrito em §6.10).

### 7.10 `tipo-audiencia`

- **Entidade** `tipo_audiencia` (`id`, `nome` varchar(255) UNIQUE, `ativo`, `created_at`, `updated_at`).
- **Rotas**: `POST` (ADMIN), `GET` (qualquer autenticado), `GET /:id` (qualquer), `PATCH /:id` (ADMIN), `DELETE /:id` (ADMIN, **sem `@HttpCode(204)` → 200**, Swagger diz 204).
- **Regras:** `create` busca por nome com `Raw(LOWER(alias) = LOWER(:nome))`; se existir e ativo → 409 `'Tipo de audiência já existe'`; se existir e inativo → **reativa** (sem atualizar nome); senão cria. `findAll` `{ativo:true}` `order nome ASC`. `findOne` 404 `'Tipo de audiência não encontrado'`. `findByNomeCaseInsensitive(nome)` — `unaccent(m.nome) ILIKE unaccent(:nome)` + `m.ativo=true`; lança 404 `'Tipo de audiência not found'` apesar do tipo `| null`; usado pelo bulk-create. `update` revalida nome duplicado (`Raw LOWER`) → 409 `'Tipo de audiência com este nome já existe'`; `remove` soft delete (não valida uso).
- **Uso**: `diligencia.tipo_audiencia_id` nullable + FK (`alter.sql:218-220`); `tipo_audiencia_id === 0` é tratado como null em create/update; filtro de listagem e join `tipoAudiencia`; bulk create valida por nome.

### 7.11 `tipo-diligencia` (e categorias)

- **Entidades**: `tipos_diligencia` (`id`, `codigo` varchar(50), `descricao` varchar(255), `ativo`, `sort_number` integer default 0) e `tipo_diligencia_categoria` (`id`, `nome`, `ativo`, `createdAt`/`updatedAt` em camelCase, ManyToMany `tipos` com `@JoinTable('tipo_diligencia_categoria_tipo', categoria_id, tipo_diligencia_id)`). Junção com PK composta e `ON DELETE CASCADE`.
- **Rotas**: categorias — `POST /tipos-diligencia/categorias` (ADMIN), `GET` (qualquer), `GET /:id` (qualquer), `PATCH /:id` (ADMIN), `DELETE /:id` (ADMIN, 204); tipos — `POST` (ADMIN), `GET` (qualquer), `GET /:id` (qualquer), `PATCH /:id` (ADMIN), `DELETE /:id` (ADMIN, 204).
- **Regras:** `findOneBy(where)` filtra `ativo` e lança 404 `'Tipo de diligência not found'`; `create` sem checagem de duplicidade; `findAll` `order sort_number ASC, id ASC`; `findByDescription` igualdade exata (bulk-create); `createCategoria` — `tipoDiligenciaIds` busca `findBy({id: In(ids)})` (ignora inexistentes e não filtra ativo) e salva via cascade; `findAllCategorias` `{ativo:true}` + `relations ['tipos']` sem ordem; `updateCategoria` `Object.assign`, se `tipoDiligenciaIds !== undefined` substitui `tipos` inteiro (vazio ⇒ `[]`); `removeCategoria` soft delete da categoria (vínculos na junção permanecem); `remove` do tipo é soft delete.
- **Observações**: sem unique em `codigo`/`descricao`/`nome`; resposta de categoria em camelCase; `tipos_diligencia.categorias` nunca carregado; `tipoDiligenciaCategoria` sem campo de ordem; preço mora em `cliente_contrato`.

### 7.12 `diligencia` (núcleo) + `anexo-categoria` + `external`

- **Arquivos:** `diligencia.controller.ts` (262 l), `diligencia-external.controller.ts`, `anexo-categoria.controller.ts`, `diligencia.service.ts` (1525 l), `anexo-categoria.service.ts`, DTOs (13), entities (7: `diligencia`, `anexo`, `anexo_categoria`, `diligencia_comentario`, `diligencia_advogado`, `diligencia_preposto`, `diligencia_status`), enums (`DiligenciaStatusEnum`), mappers (5).
- **Rotas** (`/diligencia` com guards `JwtAuthGuard, RolesGuard, ClienteRequiredGuard`): `POST /diligencia` (ADMIN/OPERADOR/CLIENTE); `GET /diligencia` (qualquer autenticado, filtros); `GET /diligencia/painel`; `GET /diligencia/history`; `GET /diligencia/financial-data` (ADMIN/OPERADOR/CLIENTE); `GET /diligencia/:id`; `PATCH /diligencia/:id` (ADMIN/OPERADOR); `DELETE /diligencia/bulk` (ADMIN); `DELETE /diligencia/:id` (ADMIN, 204); `PUT /diligencia/bulk` (ADMIN/OPERADOR). `POST /external/diligencia/anexo` (sem guard; token estático `EXTERNAL_ANEXO_TOKEN` no body). `/anexo-categoria`: POST/PATCH/DELETE ADMIN; GET/GET :id qualquer autenticado. Novos query params em `GET /diligencia` e `GET /diligencia/history`: `faturamentoCliente` e `faturamentoIdentificadorProprio` (`ParseBoolPipe({ optional: true })`; regra em §6.2).
- **`create(dto, user, givenQueryRunner?, forceGuidelines?)`:** valida `dto.id` (`'Não é permitido duplicar registros.'`); `tipo_audiencia_id === 0 → null`; `numero_os = dto.numero_os || generateNumeroOS()`; a validação de cancelamento usa `status_justificativa === 'cancelada'` (bug); transação própria quando não recebe QueryRunner; `cliente_id = dto.cliente_id ?? (user.role===CLIENTE ? user.cliente_ids[0] : null)`; `usuario_id = user.id`; `guidelines = sanitizeGuidelines(guidelines, user, forceGuidelines)` (Sanitizer só para ADMIN/OPERADOR ou `forceGuidelines`); grava `diligencia_status` inicial (se `status !== null` — sempre verdadeiro; se status undefined → erro NOT NULL); cria anexos (`usuario_id` forçado = user.id), comentários, vínculos preposto/advogado; commit; retorna `findOne(diligencia.id, user, queryRunner)`; qualquer erro não-4xx vira `BadRequestException(err.message || 'Something went wrong when saving diligence.')`.
- **`findAll` (24 params)**: inclui os filtros de faturamento `faturamentoCliente`/`faturamentoIdentificadorProprio` (ver §6.2); exclui `status IN ('cancelada','finalizada','recebida','paga')`; `ativo=true`; filtro `cliente_id IN (:...clienteIds)` para CLIENTE; filtros descritos em §6.2; `statusCounts` antes do filtro de status; paginação `take/skip` com `orderBy data_audiencia ASC`; joins `correspondente`, `anexos.categoria`, `advogados.advogado`, `prepostos.preposto`, `tipoAudiencia`; busca último `diligencia_status` por subquery `MAX(data_inclusao)` + join; `toDiligenciaResponseDto(d, user.role, lastStatus)`.
- **`findByHistory`**: idem (incluindo os filtros de faturamento) sem `statusToExclude`/`deveSerConcluida`, sem orderBy, sem último status.
- **`findByPainel`**: `take: 5`, `order id DESC`, relations `cliente, tipoDiligencia, anexos.categoria, advogados.advogado, prepostos.preposto`; CLIENTE filtrado.
- **`findOne`**: `isNaN(id)` → `BadRequestException('ID da diligência inválido')`; `where {id, ativo:true, ...(CLIENTE && cliente_id In)}`; relations `anexos.categoria, prepostos.preposto, advogados.advogado, comentarios, cliente, correspondente, usuario, tipoAudiencia`; 404 `'Diligência com ID ${id} não encontrada'`; último status por `data_inclusao DESC`.
- **`update`**: `findOneWithInternals(id)`; destrutura e não usa no `diligenciaData` os campos `anexos, prepostos, advogados, comentarios, numero_os, status_justificativa, guidelines, tipo_audiencia_id`; `tipo_audiencia_id===0 → null`; `Object.assign`; `handleAutomateGuidelines`; se mudou status: `cancelada` exige ADMIN + justificativa, senão `createNewStatusEntity`; se `concluida` e valor vazio/≤0 → `cliente_contrato.price`; `save` com `data_conclusao` (string locale se concluir sem data); cria `diligencia_status`; se `anexos !== undefined`: soft delete de todos + recria (preserva `usuario_id`/`data_criacao` do anexo existente por `id`); idem `comentarios` (soft delete + recria textos); `prepostos`/`advogados` via `updatePrepostos`/`updateAdvogados` (desativam todos os vínculos ativos e reativam/criam os enviados); retorna mapper sem reload; sem transação.
- **`remove`**: `findOneWithInternals`; soft delete de anexos, comentários, vínculos preposto/advogado; `diligencia.ativo=false`; não toca `diligencia_status`.
- **`findForClienteFinancialDashboard`** (ver §6.2).
- **`bulkEdit`/`bulkDelete`** (ver §6.2).
- **`generateNumeroOS`/`incrementNumeroOs`/`getLastAddedNumeroOs`** (ver §6.2; `getLastAddedNumeroOs` estoura se tabela vazia; `findAllDuplicatedForBulkCreate` usa `distinctOn` sem orderBy e sem ativo).
- **`addAnexoExternally(dto)`**: valida diligência ativa; `Buffer.from(file_content,'base64')`; mimetype via `mime-types.lookup` + fallback `file-type.fromBuffer`; monta `Express.Multer.File` falso; categoria por `anexo_categoria_codigo` (`toUpperCase`, `ativo:true`) → `pdf_only`; `bucketService.uploadFile(file,{path:'diligencia/', pdf_only})`; grava `anexo` com `nome_arquivo: uploadResult.filename`, **`link: ''` e `chave: ''`**, `nome_bucket: key.replace('diligencia/','')`, `data_criacao: new Date()`, `anexo_categoria_id`, `usuario_id: dto.usuario_id`.
- **`anexo-categoria`**: `findAll`/`findOne` com mapper e role; create/update/remove ADMIN; `create`/`update` com `{...dto}` (mass assignment).
- **Mappers**: `toDiligenciaResponseDto` (filtra advogados/prepostos por `ativo` + `interno`; anexos por `ativo` e `is_private` para não-staff; comentários ativos; groups role) e `toFinancialDataResponseDto` (não expõe `valor_correspondente`, `correspondente*`, `guidelines`, `send_guidelines`, `etiqueta`, `municipio_regiao`, `emails_equipe_cliente`, `status_justificativa`, `tipo_audiencia*`).
- **DTOs**: `CreateDiligenciaDto` (inúmeros `@IsXXX`), `CreateAnexoDto` (nested), `Update = PartialType`, `BulkUpdateDiligenciaDto` (`diligenciaIds` `ArrayMinSize(1)`, `usuarioResponsavelId` UUID, `status` enum, `advogadoIds`/`prepostoIds`), `BulkDeleteDiligenciaDto` (`clearAdvogadosInternos`/`clearPrepostosInternos` sem `@IsBoolean`), `AddAnexoExternalDto`, response DTOs (`DiligenciaResponseDto`, `PaginatedDiligenciaResponseDto`, `DiligenciaClientFinancialDataResponseDto`, `AnexoResponseDto`, `AnexoCategoriaResponseDto`, `DiligenciaAdvogadoResponseDto`, `DiligenciaPrepostoResponseDto`). `diligencia-response.dto.ts` e `...financial-data...dto.ts` importam `DateTime` de `aws-sdk/clients/devicefarm` (import bizarro).
- **Observações relevantes**: `wabaService` injetado e nunca usado; `excludeInternalFields` morto; `ClienteRequiredGuard` inócuo nas rotas (não há `:clienteId`); `parteContraria`/`parteRepresentada` invertidos; `update` sem transação; PATCH reescreve `guidelines` mesmo quando omitido (sanitize(undefined)); `anexos[].id` aceito no PATCH pode UPDATE de linha de outra diligência (`save` com id); `create` força `usuario_id: user.id` nos anexos, `update` respeita `anexoDto.usuario_id`.

### 7.13 `diligencia-bulk-create`

- **Arquivos:** `diligencia-bulk-create.controller.ts`, `.service.ts` (758 l), `.module.ts`, `dto/diligencia-bulk-config.dto.ts`, `entities/diligencia-bulk-config.entity.ts`, `exceptions/diligencia-bulk-create.exception.ts`. Usa `src/utils/diligencia-bulk-create-utils.ts`.
- **Rota única**: `POST /diligencia-bulk-create` — ADMIN, `FileInterceptor('file', {limits:{fileSize: 20*1024*1024}})`, multipart `file` + `cliente_id` + `usuario_id`.
- **Regras** — ver §6.6. Pontos adicionais: `getLastAdded()` usa `if (bulkConfig) return bulkConfig[0]` (array sempre truthy → `NotFoundException('No bulk config found')` inalcançável; tabela vazia → erro); `usuarioService.findOne(payload.usuario_id)` e verifica pertencimento ao cliente → `BadRequestException('The given user does not belong to the given client.')`; loop chama `diligenciaService.create(payloadWithDefaults, {id, email, name, role: Role.CLIENTE, cliente_ids:[givenClient.id], is_super_admin}, queryRunner, true)`; `createdCountRange` estoura com 0 linhas; N+1 de validação e criação (~2k queries para 200 linhas); `new Array(n).fill([])` compartilha referência; `validateNumeroProcesso` põe valores de processo no campo `invalidRows`.
- **Exceção**: `DiligenciaBulkCreateException` (400, corpo `{statusCode, message, invalidRows: invalidRows.join(', ')}`).

### 7.14 `auto-orientacao`

- **Entidade** `auto_orientacao` (`id`, `cliente_id`, `parte_re_keyword` varchar(`length: '255'` string), `instrucoes_keyword` text, `template` text NOT NULL, timestamps). Sem `ativo`.
- **Rotas** (ADMIN/OPERADOR): `POST /auto-orientacoes`, `GET /auto-orientacoes/clientes/:cliente_id`, `POST /auto-orientacoes/match` (`@HttpCode(200)`, devolve DTO ou `{}`), `GET /:id` (ParseIntPipe), `PATCH /:id`, `DELETE /:id` (204).
- **Regras**: `create` sanitiza `template` via `Sanitizer`; `findByCliente` `order id ASC`; `findOne` 404 `'Auto Orientação with ID ${id} not found'`; `update` `Object.assign` + `save` com `Sanitizer.sanitize(updateDto.template)` (sem guarda para undefined); `remove` delete físico; `findMatch` conforme §6.5.
- **DTOs**: `CreateAutoOrientacaoDto`, `UpdateAutoOrientacaoDto` (`id` sem validador), `FindMatchDto`, `AutoOrientacaoResponseDto`.

### 7.15 `waba`

- **Arquivos**: `waba.controller.ts` (43 l), `waba.service.ts` (4092 l), `waba.module.ts` (importa `SendPulseModule`, `ScheduleModule.forRoot()`, `BucketModule`), `dto/check-in-templates.dto.ts`, entities (3), enums (3).
- **Rotas**: `POST /waba/webhook` (`@Public()`, `@HttpCode(200)`, body `any`); `POST /waba/check-in/send-template` (ADMIN); `POST /waba/check-in/send-template-correspondente` (ADMIN).
- **Serviço** — mapa de métodos (≥3900 linhas): `fullCleanupAndRetry`, `deleteLocalContact` (morto), `getContactId`, `getTemplates` (sem consumidor), `getTemplateName`, `getWabaConfig`, `getTargetPhone`, `getBotAndFlowIds`, `sendCheckIn`, `saveWabaMessage`, `sendCheckInCorrespondente`, `handleWebhook`, `handleWebhookEvent` (`@OnEvent`), `processIncomingMessage` (807 l), `handleVirtualAudienciaOSListaRequest`, `generateVirtualAudienciaHtml`, `sendVirtualCheckinFinalSuccessMessage`, `sendVirtualCheckinFailureMessage`, `sendCheckinFinalSuccessMessage`, `processDiligenciaFlow`, `updateDiligenciaEtiqueta`, `checkAndUpdateDiligenciaSuccess`, `is24hError`, `sendErrorMessageToDiscord`, `processCorrespondenteFlow`, `processIndividualFlow`, `trySendWabaTemplate`, `handleCheckInResponse`, `sendMessage`, `sendReplyMessage`, `sendInvalidChoiceMessage`, `sendOrientacoesMessage`, `sendIndividualCheckInFromCorrespondente`, `getOffset`, `isQuietTime`, `handleIncomingMessagesFallback` (`@Cron EVERY_MINUTE`), `handleIncomingMessagesFallbackVirtual` (`@Cron EVERY_MINUTE`), `handleAudienciaNotifications` (`@Cron EVERY_10_MINUTES`), `handleVirtualAudienciaNotifications` (`@Cron EVERY_30_SECONDS`), `processVirtualAudienciaFlow`, `handleCheckInEscalation` (`@Cron EVERY_10_MINUTES`), `handleRetryMessages` (`@Cron '0 */1 * * * *'`), `handlePendingResend` (cron **comentado**), `handleCheckInReport` (`@Cron EVERY_HOUR`).
- Detalhamento das regras em §6.4. DTOs: `CheckInTemplateSingleDto` (to, diligencia_id, pessoa_id, processo, hora, modalidade, municipio?, local, flowId?, advogado_telefone?, preposto_telefone?); `CheckInTemplateCorrespondenteDto` (to, diligencia_id, correspondente_id, processo, hora, modalidade, municipio?, local, flowId?); `CheckInTemplateVirtualPdfDto` (to, nome, correspondente_id — uso interno).
- Enums: `WabaMessageType` (`CHECK-IN`, `NOTIFICATION`, `CHECK-IN-CORRESPONDENTE`, `CHECK-IN-CORRESPONDENTE-VIRTUAL`); `WabaStatus` (`PENDING`, `RESPONDED`, `EXPIRED`, `FAILED`, `RETRY`); `WabaTemplateName` (os 3 nomes).

### 7.16 `integrations/sendpulse`

- **Arquivos**: `sendpulse.service.ts` (1062 l), `sendpulse.module.ts` (`HttpModule` **sem timeout**, `TypeOrmModule.forFeature([SendpulseContato])`), DTOs (5, 3 não usados), entities (2), enum.
- **Sem controller** (sem rotas). Exporta `SendPulseService` para `WabaModule` e `MailModule`.
- **Config**: `Authorization: Bearer ${SENDPULSE_API_KEY}` (relido a cada request); base `https://api.sendpulse.com` hardcoded (só `verifyAuth` e `sendEmail` usam `SENDPULSE_API_BASE_URL`); retry `PromiseUtils.retry` com `retries:3, delay:2000, factor:2, retryCondition: status===429` (só 429; sem timeout).
- **Endpoints usados** (todos `https://api.sendpulse.com`):
  - `POST /whatsapp/messages` (`sendWhatsappTemplateMessage`: phone, template_id, variables)
  - `GET /whatsapp/templates?bot_id=` (`getWhatsappTemplates`)
  - `GET /whatsapp/flows?bot_id=` (`getWhatsappFlows` — sem chamador)
  - `POST /whatsapp/contacts/sendTemplateByPhone` (`sendWabaTemplateByPhone` — não usado pelo WabaService)
  - `POST /whatsapp/contacts/sendByPhone` (`sendByPhone`)
  - `POST /whatsapp/contacts/sendTemplate` (`sendWabaTemplate`)
  - `POST /whatsapp/contacts/send` (`sendContactMessage`)
  - `GET /whatsapp/contacts/getByPhone` (`getContactByPhone` + 5 variações em `getContactsByPhone`)
  - `POST /whatsapp/contacts` (`createContact`), `POST /whatsapp/contacts/setName` (`setContactName`), `POST /whatsapp/contacts/setTag` (`setContactTag`), `POST /whatsapp/contacts/delete` (`deleteContact`), `GET /whatsapp/contacts/get` (`getContact`)
  - `GET /whatsapp/chats/messages` (`getChatMessages`, `getRecentIncomingMessages` size=10 order=desc filtrando `direction===1`)
  - `PUT /whatsapp/chats/react` (`reactToMessage`)
  - `GET /user/info` (`verifyAuth`), `POST /smtp/emails` (`sendEmail` — html em base64, `from` default `SENDPULSE_API_FROM_EMAIL`/`_NAME`, `to` normalizado)
  - `sendDiscordNotification` / `sendDiscordErrorNotification` — POST no webhook das envs `SENDPULSE_DISCORD_*` com `{content}`.
- **`applyWabaLimits`** (150-259): sanitiza parâmetros de texto (`TextUtils.sanitizeWabaText`) e trunca para `META_BODY_LIMIT = 1024` caracteres — busca o corpo do template via `getWhatsappTemplates(bot_id)` **a cada envio**, corta do maior parâmetro para o menor, mantendo mínimo de 10 chars; falhas só logam.
- **Retry do 9º dígito**: em 422/"Contact is invalid" e `success:false` com "Contact is invalid", e em `createContact` 400/422 → recursão com `PhoneUtils.toggleNinthDigit(phone)` **sem contador** (risco de loop).
- **`syncLocalContact`/`getContact`** sincronizam `sendpulse_contato` e podem chamar `setContactName` no remoto; `deleteContact` apaga local mesmo em 400/404/405.
- **DTOs**: `create-sendpulse-contato.dto`, `sendpulse-contato-response.dto`, `sendpulse-interactive-payload.dto` **não usados**; `sendpulse-interfaces.dto` (interfaces de resposta), `sendpulse-waba-payload.dto` (tipos do payload WABA).

### 7.17 `bucket`

- **Sem entidade** (não persiste metadados de arquivo).
- **Rotas** (`/bucket`, `@UseGuards(JwtAuthGuard, RolesGuard)`; **nenhuma `@Roles`**): `POST /bucket/upload` (`FileInterceptor('file')`, multipart file+path+pdf_only), `DELETE /bucket/delete` (body key), `GET /bucket/download?key=&filename=`, `GET /bucket/info/:key`, `GET /bucket/direct-download/:key` (stream; S3 criado inline no controller com `require('aws-sdk')` e `process.env`).
- **Service**: S3 client `aws-sdk` v2 (`DO_SPACES_*`); `uploadFile` — nome `uuidv4()+ext`, `key = path ? path/generated : generated`, `ACL: 'public-read'`, **sem limite de tamanho**; se `pdf_only`: aceita MIMEs de imagem (`image/png|jpeg|jpg|webp|pjpeg|x-citrix-*|x-png|svg+xml`) → `convertImageToPdf` (pdfkit `openImage` via `as any`), renomeia `.pdf`; se não for imagem→PDF nem PDF → `BadRequestException('A categoria exige PDF, mas o arquivo enviado não é uma imagem nem um PDF')`; retorna `{url: result.Location, key, filename: originalname}`; `deleteFile` — `headObject` (NotFound → `NotFoundException('Arquivo não encontrado')`), `deleteObject`, retorna `{message:'Arquivo deletado com sucesso'}`; `downloadFile` — `headObject` + `getSignedUrl('getObject', {Expires: 604800})` (7 dias), retorna `{url, filename}`; `getFileInfo` — `headObject` → `{size, lastModified, contentType}`.
- **DTOs**: `UploadFileDto`, `DeleteFileDto` (`key` `@IsString` sem `@IsNotEmpty`), `DownloadFileDto`.
- **Observações**: sem autorização por objeto (qualquer autenticado baixa/apaga qualquer key); `direct-download` sem tratamento de erro de stream e filename sem sanitização; `if (!file) throw new Error('Nenhum arquivo foi enviado')` → 500; `pdf_only` coercia só `'true'`.

### 7.18 `mail`

- **Entidade** `email_queue`: `id`, `subject`, `recipients` jsonb `string[]`, `message` text, `sent` default false, `sent_at` null, `response_data` jsonb null, `created_at`, `updated_at`; índice `idx_email_queue_sent` (só no DDL).
- **Sem rotas.** `MailModule` é `@Global()`, importa `ScheduleModule.forRoot()` e `SendPulseModule`, exporta `MailService`.
- **Service** (`mail.service.ts`, 119 l): `@Cron(EVERY_MINUTE) processQueue()` — lê `sent:false` ordenado por `created_at ASC` com `take = SENDPULSE_EMAIL_RATE_LIMIT` (default 10, parseInt), loop sequencial `this.send(email.id)`, catch por e-mail loga `Failed to process email ${email.id}: ${error.message}`; `send(idOrPayload)` — objeto → `sendPulseService.sendEmail` direto (não enfileira); id → busca, se `sent` devolve `response_data`, monta `{to: recipients, subject, html: message}`, sucesso grava `sent=true`, `sent_at`, `response_data`; erro grava `response_data = {error, ...error.response?.data}` e relança; `sendPasswordResetLink(email, resetUrl)` — enfileira `subject: 'Redefinição de Senha'`; `renderTemplate(templateName, variables)` — `process.cwd()/dist/modules/mail/templates` com fallback `src/...`, `fs.readFileSync` de header/footer/template, `replace('{{header}}', ...)` (só 1ª ocorrência), variáveis via `new RegExp({{key}}, 'g')`.
- **Templates**: `password-reset.html` (27 l; `{{resetUrl}}` em 2 lugares; texto "Este link expira em 1 hora."), `header.html` (logo com URL de bucket de **produção** hardcoded `https://audience-management-production-bucket.nyc3.digitaloceanspaces.com/app-imagens/ez-logo-w.png`), `footer.html`.
- **DTO**: `SendEmailDto` é `interface` (`to: string|string[]`, `subject`, `html`, `text?`, `from?`).
- **Observações**: sem contador de tentativas/backoff (poison message reprocessada a cada minuto); sem lock (duplicação com N instâncias); `throw new Error(...)` → 500; `ejs` declarado e não usado; `nest-cli.json` copia `modules/mail/templates/**/*` para `dist` (assets declarados).

### 7.19 `logging`

- **Entidade** `log` (`id` uuid PK, `level`, `message`, `context` null, `metadata` jsonb null, `stack` text null, `path` null, `method` null, `status_code` null, `timestamp`). Índices no DDL (`create.sql:260-264`).
- **Sem rotas.** `LoggingModule` é `@Global()`; `WinstonModule.forRootAsync` com **token string `'LogRepository'`**; transports do `loggerConfig` (console + `logs/application-%DATE%.log` info 14d 20m + `logs/error-%DATE%.log` error 30d) + `new DatabaseTransport(logRepository, { level: 'error' })`.
- **`DatabaseTransport`** (`transports/database.transport.ts`): desestrutura `info`; `finalMetadata = info.metadata || metadata`; **`delete finalMetadata.stack/trace/context`** (muta objeto compartilhado); `stack` se não string/array → `JSON.stringify` (pode gravar `'undefined'`); retry `maxRetries=3` com espera `retries*1000` (linear, apesar do comentário "exponential backoff"); em falha final `console.error` fora do winston; `callback()` sempre.

### 7.20 `local` (+ `tribunal`)

- **Entidades**: `estado` (`nome`, `uf` char(2), `codigo_uf`, `regiao`, `latitude`, `longitude`, `ativo`), `municipio` (`nome`, `codigo_ibge`, `estado_id`, `latitude`, `longitude`, `capital`, `siafi_id`, `ddd`, `fuso_horario`, `populacao`, `ativo`), `municipio_regiao` (`municipio_id`, `nome`, `ativo`, timestamps), `tribunal_municipio` (classe `Tribunal`: `municipio_id`, `descricao`, `telefone`, `email`, timestamps; sem `ativo`).
- **Rotas** (`/locais` — 18 rotas; `/tribunais` — 6 rotas): ver §8.
- **`LocalService`** (297 l): `createEstado`, `findAllEstados` (`orderBy('unaccent(e.nome)')`), `findEstado` (relations municípios), `updateEstado`, `removeEstado` (soft); `createMunicipio` (valida estado), `findAllMunicipios` (join estado, unaccent), `findMunicipio`, `findMunicipioByNome`, `findMunicipioByNomeUfCaseInsensitive` (`unaccent(m.nome) ILIKE unaccent(:nome)` + `estado.uf ILIKE` + `m.ativo`; 404 `'Município not found'`; usado no bulk), `updateMunicipio` (valida estado se mudar), `removeMunicipio` (soft), `findMunicipiosByEstado`; `findCorrespondentesByMunicipio(estadoId, municipioId, municipioRegiaoId?)` — valida município e região; monta `comarcaNome = "${uf} - ${municipio.nome}"` ou `"${uf} - ${municipio.nome} - ${regiao.nome}"`; chama `correspondenteService.findByComarca`; `createMunicipioRegiao` (valida município; duplicidade `ILike(dto.nome)` → `ConflictException('Região with name "${dto.nome}" already exists for this municipio')`); `findAllMunicipioRegioesByMunicipio`; `findAllMunicipiosRegioes`; `findMunicipioRegiao` (404 `'Região with ID ${id} not found'`); `findMunicipioRegiaoByNomeMunicipioCaseInsensitive` (`unaccent ILIKE`, **não filtra `mr.ativo`**, 404 `'Região not found'`); `updateMunicipioRegiao` (revalida nome duplicado); `removeMunicipioRegiao` (soft).
- **`TribunalService`** (90 l): `create` — limpa telefone (`replace(/\D/g,'')`), checa duplicidade por telefone limpo (`ConflictException('Tribunal com telefone ${telefone} já existe.')` — usa o bruto) e por e-mail (`'Tribunal com email ${email} já existe.'`), grava telefone limpo; `findAll` relations `municipio, municipio.estado`; `findByMunicipio`; `findOne` 404 `'Tribunal com ID ${id} não encontrado.'`; `update` revalida; `remove` **hard delete**.
- **Mappers**: só `TribunalMapper` (`plainToInstance`, `excludeExtraneousValues`); estados/municípios/regiões retornam entidades cruas.
- **Sem seeding em código**: `estado`/`municipio` vêm do `scripts/db/insert.sql` (3 estados, 3 municípios, ~88 `tribunal_municipio`).

### 7.21 `configuracao`

- **Entidade** `configuracao_sistema` (ver §6.7) com índice único parcial.
- **Rotas** (todas ADMIN, exceto `default/:moduloId`): `POST/GET/:id/PATCH/:id/DELETE/:id`; `GET /configuracao/modulos/disponiveis`; `GET /configuracao/modulos/:moduloId/colunas`; `GET /configuracao/ajuda/tokens`; **`GET /configuracao/default/:moduloId` sem `@Roles`**.
- **Service (400 l)**: `TOKENS` (7), `create` (gera chave, duplicata ativa → `ConflictException('Já existe uma configuração ativa para este contexto (Chave: ${chave}).')`, valida tipo se entidade/coluna/tipo presentes), `findAll(modulo?, incluirInativos)`, `findOne` (404 `'Configuração com ID ${id} não encontrada.'`), `findByChave` (sem caller; 404 `'Configuração com chave ${chave} não encontrada.'`), `update` (conflito por chave ativa; valida tipo; `merge`+`save`), `remove` (soft), `listarModulosDisponiveis`, `listarColunasPorModulo`, `normalizarTipoColuna`, `validarCompatibilidadeTipo`, `getTokensDisponiveis`, `getValoresPadrao`, `formatarValor`, `gerarChave`.
- **DTOs**: `CreateConfiguracaoDto` (chave?, valor, descricao?, tipo_dado?, modulo?, editavel?, ativo?, entidade_alvo?, coluna_alvo?), `UpdateConfiguracaoDto = PartialType`, `ConfiguracaoResponseDto` (12 campos `@Expose`).

---

## 8. Inventário completo de rotas da API

Extraído diretamente dos decorators dos 20 controllers. `@Roles` — papéis que a `RolesGuard` exige (sem `@Roles` = qualquer autenticado); Guards do método — guards extras além dos de classe; `@HttpCode` — status diferente do default do Nest. Nenhuma rota usa prefixo global.

### `modules/advogado/advogado.controller.ts` — prefixo `/advogados` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/advogados` | `ADMIN`, `OPERADOR` | — | `create` | 27 |
| GET | `/advogados` | `ADMIN`, `OPERADOR` | — | `findAll` | 36 |
| GET | `/advogados/internos` | `ADMIN`, `OPERADOR` | — | `findInternos` | 44 |
| GET | `/advogados/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 53 |
| PATCH | `/advogados/:id` | `ADMIN`, `OPERADOR` | — | `update` | 62 |
| DELETE | `/advogados/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 72 |

### `modules/auth/auth.controller.ts` — prefixo `/auth` — guards de classe: —

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/auth/register` | `ADMIN` | JwtAuthGuard+RolesGuard | `register` | 42 |
| POST | `/auth/login` | — (qualquer autenticado) | @HttpCode(OK) | `login` | 66 |
| POST | `/auth/request-password-change` | — (qualquer autenticado) | @HttpCode(OK) | `requestPasswordChange` | 79 |
| POST | `/auth/reset-password` | — (qualquer autenticado) | @HttpCode(OK) | `resetPassword` | 95 |
| POST | `/auth/change-password` | — (qualquer autenticado) | JwtAuthGuard, @HttpCode(OK) | `changePassword` | 117 |
| GET | `/auth/internal` | `OPERADOR`, `ADMIN` | JwtAuthGuard+RolesGuard | `getInternalContent` | 147 |
| GET | `/auth/admin` | `ADMIN` | JwtAuthGuard+RolesGuard | `getAdminContent` | 177 |
| GET | `/auth/client` | `CLIENTE`, `ADMIN`, `OPERADOR` | JwtAuthGuard+RolesGuard | `getClientContent` | 207 |
| POST | `/auth/force-password-change/:userId` | `ADMIN` | JwtAuthGuard+RolesGuard | `forcePasswordChange` | 224 |

### `modules/auto-orientacao/auto-orientacao.controller.ts` — prefixo `/auto-orientacoes` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/auto-orientacoes` | `ADMIN`, `OPERADOR` | — | `create` | 47 |
| GET | `/auto-orientacoes/clientes/:cliente_id` | `ADMIN`, `OPERADOR` | — | `findAll` | 60 |
| POST | `/auto-orientacoes/match` | `ADMIN`, `OPERADOR` | @HttpCode(OK) | `findMatch` | 74 |
| GET | `/auto-orientacoes/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 94 |
| PATCH | `/auto-orientacoes/:id` | `ADMIN`, `OPERADOR` | — | `update` | 113 |
| DELETE | `/auto-orientacoes/:id` | `ADMIN`, `OPERADOR` | @HttpCode(NO_CONTENT) | `remove` | 130 |

### `modules/bucket/bucket.controller.ts` — prefixo `/bucket` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/bucket/upload` | — (qualquer autenticado) | — | `uploadFile` | 103 |
| DELETE | `/bucket/delete` | — (qualquer autenticado) | — | `deleteFile` | 151 |
| GET | `/bucket/download` | — (qualquer autenticado) | — | `downloadFile` | 201 |
| GET | `/bucket/info/:key` | — (qualquer autenticado) | — | `getFileInfo` | 254 |
| GET | `/bucket/direct-download/:key` | — (qualquer autenticado) | — | `directDownload` | 285 |

### `modules/cliente/cliente.controller.ts` — prefixo `/clientes` — guards de classe: `JwtAuthGuard`, `RolesGuard`, `ClienteRequiredGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/clientes` | `ADMIN` | — | `create` | 46 |
| GET | `/clientes` | — (qualquer autenticado) | — | `findAll` | 53 |
| GET | `/clientes/bookmarks` | `ADMIN`, `OPERADOR` | — | `listAllBookmarks` | 61 |
| GET | `/clientes/:id` | — (qualquer autenticado) | — | `findOne` | 70 |
| PATCH | `/clientes/:id` | `ADMIN` | — | `update` | 79 |
| DELETE | `/clientes/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 89 |
| POST | `/clientes/:clienteId/contratos` | `ADMIN`, `OPERADOR` | — | `createContrato` | 98 |
| PATCH | `/clientes/:clienteId/contratos/:id` | `ADMIN`, `OPERADOR` | — | `updateContrato` | 110 |
| DELETE | `/clientes/:clienteId/contratos/:id` | `ADMIN`, `OPERADOR` | @HttpCode(NO_CONTENT) | `deleteContrato` | 124 |
| GET | `/clientes/:clienteId/contratos/:id` | — (qualquer autenticado) | — | `retrieveContrato` | 135 |
| GET | `/clientes/:clienteId/contratos` | — (qualquer autenticado) | — | `listContratos` | 145 |
| POST | `/clientes/:clienteId/bookmarks` | — (qualquer autenticado) | — | `createBookmark` | 153 |
| POST | `/clientes/:clienteId/bookmarks/:id` | — (qualquer autenticado) | — | `updateBookmark` | 166 |
| GET | `/clientes/:clienteId/bookmarks` | — (qualquer autenticado) | — | `listBookmarks` | 178 |
| DELETE | `/clientes/:clienteId/bookmarks/:id` | — (qualquer autenticado) | @HttpCode(NO_CONTENT) | `deleteBookmark` | 190 |
| POST | `/clientes/:clienteId/identificadores` | — (qualquer autenticado) | — | `createIdentificador` | 201 |
| GET | `/clientes/:clienteId/identificadores` | — (qualquer autenticado) | — | `listIdentificadores` | 212 |
| DELETE | `/clientes/identificadores/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `deleteIdentificador` | 222 |

### `modules/configuracao/configuracao.controller.ts` — prefixo `/configuracao` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/configuracao` | `ADMIN` | — | `create` | 33 |
| GET | `/configuracao` | `ADMIN` | — | `findAll` | 43 |
| GET | `/configuracao/:id` | `ADMIN` | — | `findOne` | 51 |
| PATCH | `/configuracao/:id` | `ADMIN` | — | `update` | 59 |
| DELETE | `/configuracao/:id` | `ADMIN` | — | `remove` | 70 |
| GET | `/configuracao/modulos/disponiveis` | `ADMIN` | — | `listarModulos` | 78 |
| GET | `/configuracao/modulos/:moduloId/colunas` | `ADMIN` | — | `listarColunas` | 85 |
| GET | `/configuracao/ajuda/tokens` | `ADMIN` | — | `listarTokens` | 92 |
| GET | `/configuracao/default/:moduloId` | — (qualquer autenticado) | — | `getDefaults` | 98 |

### `modules/correspondente-feedback/correspondente-feedback.controller.ts` — prefixo `/correspondente-feedbacks` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/correspondente-feedbacks` | `ADMIN`, `OPERADOR` | — | `create` | 26 |
| GET | `/correspondente-feedbacks` | `ADMIN`, `OPERADOR` | — | `findAll` | 41 |
| GET | `/correspondente-feedbacks/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 65 |
| PATCH | `/correspondente-feedbacks/:id` | `ADMIN`, `OPERADOR` | — | `update` | 75 |
| DELETE | `/correspondente-feedbacks/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 86 |

### `modules/correspondente/correspondente.controller.ts` — prefixo `/correspondentes` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/correspondentes` | `ADMIN`, `OPERADOR` | — | `create` | 27 |
| GET | `/correspondentes` | `ADMIN`, `OPERADOR` | — | `findAll` | 36 |
| GET | `/correspondentes/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 45 |
| PATCH | `/correspondentes/:id` | `ADMIN`, `OPERADOR` | — | `update` | 54 |
| DELETE | `/correspondentes/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 64 |

### `modules/diligencia-bulk-create/diligencia-bulk-create.controller.ts` — prefixo `/diligencia-bulk-create` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/diligencia-bulk-create` | `ADMIN` | — | `create` | 54 |

### `modules/diligencia/anexo-categoria.controller.ts` — prefixo `/anexo-categoria` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/anexo-categoria` | `ADMIN` | — | `create` | 27 |
| GET | `/anexo-categoria` | — (qualquer autenticado) | — | `findAll` | 35 |
| GET | `/anexo-categoria/:id` | — (qualquer autenticado) | — | `findOne` | 44 |
| PATCH | `/anexo-categoria/:id` | `ADMIN` | — | `update` | 54 |
| DELETE | `/anexo-categoria/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 65 |

### `modules/diligencia/diligencia-external.controller.ts` — prefixo `/external/diligencia` — guards de classe: —

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/external/diligencia/anexo` | — (qualquer autenticado) | — | `addAnexo` | 22 |

### `modules/diligencia/diligencia.controller.ts` — prefixo `/diligencia` — guards de classe: `JwtAuthGuard`, `RolesGuard`, `ClienteRequiredGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/diligencia` | `ADMIN`, `OPERADOR`, `CLIENTE` | — | `create` | 30 |
| GET | `/diligencia` | — (qualquer autenticado) | — | `findAll` | 60 |
| GET | `/diligencia/painel` | — (qualquer autenticado) | — | `findByPainel` | 117 |
| GET | `/diligencia/history` | — (qualquer autenticado) | — | `findByHistory` | 146 |
| GET | `/diligencia/financial-data` | `ADMIN`, `OPERADOR`, `CLIENTE` | — | `clientFinancialData` | 206 |
| GET | `/diligencia/:id` | — (qualquer autenticado) | — | `findOne` | 220 |
| PATCH | `/diligencia/:id` | `ADMIN`, `OPERADOR` | — | `update` | 229 |
| DELETE | `/diligencia/bulk` | `ADMIN` | — | `bulkDelete` | 239 |
| DELETE | `/diligencia/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 249 |
| PUT | `/diligencia/bulk` | `ADMIN`, `OPERADOR` | — | `bulkEdit` | 259 |

> `GET /diligencia` e `GET /diligencia/history` aceitam os query params novos `faturamentoCliente` e `faturamentoIdentificadorProprio` (booleanos opcionais).

### `modules/equipe/equipe.controller.ts` — prefixo `/equipes` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/equipes` | `ADMIN`, `OPERADOR` | — | `createEquipe` | 64 |
| GET | `/equipes` | `ADMIN`, `OPERADOR` | — | `findAllEquipes` | 84 |
| GET | `/equipes/:id` | `ADMIN`, `OPERADOR` | — | `findOneEquipe` | 106 |
| GET | `/equipes/pessoas/:pessoaId` | `ADMIN`, `OPERADOR` | — | `findByPessoaId` | 130 |
| GET | `/equipes/correspondentes/:correspondenteId` | `ADMIN`, `OPERADOR` | — | `findByCorrespondenteId` | 154 |
| POST | `/equipes/:id/membros` | `ADMIN`, `OPERADOR` | — | `addMember` | 178 |
| DELETE | `/equipes/:id/membros/:membroId` | `ADMIN`, `OPERADOR` | @HttpCode(NO_CONTENT) | `removeMember` | 202 |
| PATCH | `/equipes/:id/membros/:membroId` | `ADMIN`, `OPERADOR` | — | `updateMember` | 226 |
| DELETE | `/equipes/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `removeEquipe` | 256 |
| GET | `/equipes/:id/membros/tipo/:tipoPessoa` | `ADMIN`, `OPERADOR` | — | `listEquipeMembrosByTipoPessoa` | 276 |
| GET | `/equipes/diligencia/:diligenciaId/membros/tipo/:tipoPessoa` | `ADMIN`, `OPERADOR` | — | `findClienteBookmarkedMembrosByDiligencia` | 312 |
| GET | `/equipes/diligencia/:diligenciaId/correspondente/:correspondenteId/membros/tipo/:tipoPessoa` | `ADMIN`, `OPERADOR` | — | `findMembrosByDiligenciaCorrespondenteAndTipo` | 351 |

### `modules/local/local.controller.ts` — prefixo `/locais` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/locais/estados` | `ADMIN` | — | `createEstado` | 55 |
| GET | `/locais/estados` | — (qualquer autenticado) | — | `findAllEstados` | 67 |
| GET | `/locais/estados/:id` | — (qualquer autenticado) | — | `findEstado` | 76 |
| PATCH | `/locais/estados/:id` | `ADMIN` | — | `updateEstado` | 85 |
| DELETE | `/locais/estados/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `removeEstado` | 99 |
| POST | `/locais/municipios` | `ADMIN` | — | `createMunicipio` | 112 |
| GET | `/locais/municipios` | — (qualquer autenticado) | — | `findAllMunicipios` | 124 |
| POST | `/locais/municipios/regioes` | `ADMIN`, `OPERADOR` | — | `createMunicipioRegiao` | 140 |
| GET | `/locais/municipios/regioes` | — (qualquer autenticado) | — | `findAllRegioes` | 152 |
| GET | `/locais/municipios/regioes/:id` | — (qualquer autenticado) | — | `findMunicipioRegiao` | 161 |
| PATCH | `/locais/municipios/regioes/:id` | `ADMIN`, `OPERADOR` | — | `updateMunicipioRegiao` | 171 |
| DELETE | `/locais/municipios/regioes/:id` | `ADMIN`, `OPERADOR` | @HttpCode(NO_CONTENT) | `removeMunicipioRegiao` | 185 |
| GET | `/locais/municipios/:id` | — (qualquer autenticado) | — | `findMunicipio` | 199 |
| PATCH | `/locais/municipios/:id` | `ADMIN` | — | `updateMunicipio` | 213 |
| DELETE | `/locais/municipios/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `removeMunicipio` | 227 |
| GET | `/locais/estados/:id/municipios` | — (qualquer autenticado) | — | `findMunicipiosByEstado` | 240 |
| GET | `/locais/estados/:estadoId/municipios/:municipioId/correspondentes` | — (qualquer autenticado) | — | `findCorrespondentesByMunicipio` | 256 |
| GET | `/locais/municipios/:id/regioes` | — (qualquer autenticado) | — | `findAllRegioesByMunicipio` | 278 |

### `modules/local/tribunal.controller.ts` — prefixo `/tribunais` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/tribunais` | `ADMIN`, `OPERADOR` | — | `create` | 25 |
| GET | `/tribunais` | `ADMIN`, `OPERADOR` | — | `findAll` | 34 |
| GET | `/tribunais/municipio/:municipioId` | `ADMIN`, `OPERADOR` | — | `findByMunicipio` | 43 |
| GET | `/tribunais/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 53 |
| PATCH | `/tribunais/:id` | `ADMIN`, `OPERADOR` | — | `update` | 64 |
| DELETE | `/tribunais/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 75 |

### `modules/preposto/preposto.controller.ts` — prefixo `/prepostos` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/prepostos` | `ADMIN`, `OPERADOR` | — | `create` | 31 |
| GET | `/prepostos` | `ADMIN`, `OPERADOR` | — | `findAll` | 47 |
| GET | `/prepostos/internos` | `ADMIN`, `OPERADOR` | — | `findInternos` | 59 |
| GET | `/prepostos/:id` | `ADMIN`, `OPERADOR` | — | `findOne` | 72 |
| PATCH | `/prepostos/:id` | `ADMIN`, `OPERADOR` | — | `update` | 85 |
| DELETE | `/prepostos/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 98 |

### `modules/tipo-audiencia/tipo-audiencia.controller.ts` — prefixo `/tipo-audiencia` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/tipo-audiencia` | `ADMIN` | — | `create` | 23 |
| GET | `/tipo-audiencia` | — (qualquer autenticado) | — | `findAll` | 30 |
| GET | `/tipo-audiencia/:id` | — (qualquer autenticado) | — | `findOne` | 37 |
| PATCH | `/tipo-audiencia/:id` | `ADMIN` | — | `update` | 45 |
| DELETE | `/tipo-audiencia/:id` | `ADMIN` | — | `remove` | 53 |

### `modules/tipo-diligencia/tipo-diligencia.controller.ts` — prefixo `/tipos-diligencia` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/tipos-diligencia/categorias` | `ADMIN` | — | `createCategoria` | 48 |
| GET | `/tipos-diligencia/categorias` | — (qualquer autenticado) | — | `findAllCategorias` | 60 |
| GET | `/tipos-diligencia/categorias/:id` | — (qualquer autenticado) | — | `findOneCategoria` | 72 |
| PATCH | `/tipos-diligencia/categorias/:id` | `ADMIN` | — | `updateCategoria` | 85 |
| DELETE | `/tipos-diligencia/categorias/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `removeCategoria` | 98 |
| POST | `/tipos-diligencia` | `ADMIN` | — | `create` | 110 |
| GET | `/tipos-diligencia` | — (qualquer autenticado) | — | `findAll` | 121 |
| GET | `/tipos-diligencia/:id` | — (qualquer autenticado) | — | `findOne` | 136 |
| PATCH | `/tipos-diligencia/:id` | `ADMIN` | — | `update` | 152 |
| DELETE | `/tipos-diligencia/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 168 |

### `modules/usuario/usuario.controller.ts` — prefixo `/usuarios` — guards de classe: `JwtAuthGuard`, `RolesGuard`, `ClienteRequiredGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/usuarios` | `ADMIN` | @HttpCode(CREATED) | `create` | 41 |
| GET | `/usuarios` | — (qualquer autenticado) | @HttpCode(OK) | `findAll` | 60 |
| GET | `/usuarios/:id` | `ADMIN` | @HttpCode(OK) | `findOne` | 94 |
| PATCH | `/usuarios/:id` | `ADMIN` | @HttpCode(OK) | `update` | 138 |
| DELETE | `/usuarios/:id` | `ADMIN` | @HttpCode(NO_CONTENT) | `remove` | 167 |

### `modules/waba/waba.controller.ts` — prefixo `/waba` — guards de classe: `JwtAuthGuard`, `RolesGuard`

| Método | Rota | `@Roles` | Guards do método | Handler | Linha |
|---|---|---|---|---|---|
| POST | `/waba/webhook` | — (qualquer autenticado) | @Public, @HttpCode(OK) | `handleWebhook` | 22 |
| POST | `/waba/check-in/send-template` | `ADMIN` | — | `sendCheckIn` | 29 |
| POST | `/waba/check-in/send-template-correspondente` | `ADMIN` | — | `sendCheckInCorrespondente` | 38 |

**Total de rotas: 145**

---

## 9. Banco de dados

### 9.1 Visão geral

- **SGBD:** PostgreSQL (driver `pg`); conexão via `DB_HOST/PORT/USERNAME/PASSWORD/DATABASE`; `synchronize: false`; sem migrations do TypeORM — o schema é o resultado de aplicar manualmente `scripts/db/create.sql` → `insert.sql` → `alter.sql` (ver ordem em §9.7).
- **44 tabelas físicas**: 42 com entidade `@Entity` + 2 tabelas de junção declaradas via `@JoinTable` sem classe própria (`usuario_cliente`, `tipo_diligencia_categoria_tipo`).
- **Mapeamento entidade↔tabela:** `tipo-diligencia.entity.ts` → `tipos_diligencia`; `tribunal.entity.ts` (classe `Tribunal`) → `tribunal_municipio`; `comentario.entity.ts` (classe `Comentario`) → `diligencia_comentario`; `configuracao.entity.ts` (classe `ConfiguracaoSistema`) → `configuracao_sistema`; `cliente-identificador.entity.ts` → `cliente_identificador` (renomeada de `cliente_escritorio` por `alter.sql:102`); `cliente-identificador-endereco.entity.ts` (classe `ClienteIdentificadorEndereco`) → `cliente_identificador_endereco`.
- **Soft delete:** coluna `ativo` booleana em quase todas as tabelas de cadastro/diligência/anexo/comentário/status (ver exceções: `diligencia_status`, `correspondente_feedback`, `cliente_endereco`, `cliente_contato_pessoa`, `cliente_bookmark` não têm `ativo`; `equipe`, `tribunal_municipio`, `auto_orientacao` também não).
- **Sem coluna de "deleted_at"**; tudo é booleano `ativo`.

### 9.2 Relações (FKs declaradas nos scripts SQL)

| Tabela | FK | Destino | Regra |
|---|---|---|---|
| `usuario_cliente` | `usuario_id`, `cliente_id` | `usuario(id)`, `cliente(id)` | — |
| `cliente_email` | `cliente_id` | `cliente(id)` | — |
| `cliente_endereco` | `cliente_id`, `estado_id`, `municipio_id` | `cliente`, `estado`, `municipio` | — |
| `cliente_contato_pessoa` | `cliente_id` | `cliente(id)` | — |
| `cliente_contrato` | `cliente_id`, `tipo_diligencia_id` | `cliente`, `tipos_diligencia` | `ON DELETE CASCADE` na entidade |
| `cliente_bookmark` | `cliente_id`, `usuario_id`, `pessoa_id`, `diligencia_id` | `cliente`, `usuario`, `pessoa`, `diligencia` | `diligencia_id` `ON DELETE SET NULL` (`alter.sql:62-65`) |
| `cliente_identificador` | `cliente_id` | `cliente(id)` | constraint `fk_cliente_escritorio_cliente` (`create.sql:282`, mantida após o rename) |
| `cliente_identificador_endereco` | `cliente_identificador_id`, `estado_id`, `municipio_id` | `cliente_identificador`, `estado`, `municipio` | UNIQUE `(cliente_identificador_id, estado_id, municipio_id)` (`create.sql:704-707`) |
| `correspondente_comarca` | `correspondente_id` | `correspondente(id)` | — |
| `correspondente_feedback` | `correspondente_id`, `diligencia_id`, `cliente_id`, `usuario_id` | `correspondente`, `diligencia`, `cliente`, `usuario` | — |
| `diligencia` | `cliente_id`, `correspondente_id`, `tipo_diligencia_id`, `tipo_audiencia_id` | `cliente`, `correspondente`, `tipos_diligencia`, `tipo_audiencia` | — (usuário_id/usuario_responsavel sem FK explícita no SQL) |
| `diligencia_preposto` | `diligencia_id`, `preposto_id` | `diligencia`, `preposto` | PK composta |
| `diligencia_advogado` | `diligencia_id`, `advogado_id` | `diligencia`, `advogado` | PK composta |
| `diligencia_comentario` | `diligencia_id` | `diligencia(id)` | — |
| `diligencia_status` | `diligencia_id`, `usuario_id` | `diligencia`, `usuario` | — |
| `anexo` | `diligencia_id` | `diligencia(id)` | `anexo_categoria_id` **sem FK** |
| `auto_orientacao` | `cliente_id` | `cliente(id)` | — |
| `equipe` | `pessoa_id` | `pessoa(id)` | UNIQUE (`pessoa_id`) |
| `equipe_membro` | `equipe_id`, `pessoa_id` | `equipe` (CASCADE), `pessoa` | UNIQUE `(equipe_id, pessoa_id)` |
| `pessoa` | `tipo_pessoa_id` | `tipo_pessoa(id)` | — |
| `advogado` / `preposto` / `correspondente` | `pessoa_id` | `pessoa(id)` | UNIQUE (`alter.sql:32-55`, `pessoa_id` NOT NULL) |
| `waba_message` | `pessoa_id` | `pessoa(id)` | NOT NULL |
| `waba_checkin` | `waba_message_id`, `diligencia_id` | `waba_message`, `diligencia` | — (sem UNIQUE) |
| `sendpulse_contato` | `pessoa_id`, `status_id` | `pessoa`, `sendpulse_contato_status` | UNIQUE `(bot_id, sendpulse_id, pessoa_id)`; UNIQUE `(bot_id, telefone)` (`alter.sql:140`) |
| `municipio` | `estado_id` | `estado(id)` | — |
| `municipio_regiao` | `municipio_id` | `municipio(id)` | — |
| `tribunal_municipio` | `municipio_id` | `municipio(id)` | — |
| `tipo_diligencia_categoria_tipo` | `categoria_id`, `tipo_diligencia_id` | `tipo_diligencia_categoria`, `tipos_diligencia` | PK composta, `ON DELETE CASCADE` |
| `log`, `email_queue`, `diligencia_bulk_config`, `configuracao_sistema`, `waba_config`, `sendpulse_contato_status`, `tipo_pessoa`, `tipo_audiencia`, `estado`, `usuario`, `cliente`, `correspondente`, `advogado`, `preposto` | (sem FK) | — | — |

### 9.3 Colunas por tabela (extraído das entidades `@Entity`)

> Fonte: 42 entidades TypeORM do commit `5a827c4` (parser de `@Column/@PrimaryGeneratedColumn/@CreateDateColumn/@UpdateDateColumn`). Colunas extras criadas em `alter.sql` que não têm decorator também aparecem aqui quando mapeadas na entidade; divergências estão em §9.7.

### `advogado` — entidade `Advogado` — `src/modules/advogado/entities/advogado.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `pessoa_id` | `number` | integer | não | — |
| `nome` | `string` | varchar | não | len=255 |
| `oab` | `string` | varchar | não | len=20 |
| `telefone` | `string` | varchar | não | len=20 |
| `email` | `string` | varchar | sim | len=255, nullable, UNIQUE |
| `interno` | `boolean` | boolean | não | default=False |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `pessoa` OneToOne → `Pessoa` (FK `pessoa_id`)

### `auto_orientacao` — entidade `AutoOrientacao` — `src/modules/auto-orientacao/entities/auto-orientacao.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `parte_re_keyword` | `string` | varchar | sim | len=255, nullable |
| `instrucoes_keyword` | `string` | text | sim | nullable |
| `template` | `string` | text | não | — |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`)

### `cliente_bookmark` — entidade `ClienteBookmark` — `src/modules/cliente/entities/cliente-bookmark.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `usuario_id` | `string` | uuid | não | — |
| `pessoa_id` | `number` | integer | não | — |
| `diligencia_id` | `number` | integer | sim | nullable |
| `favorito` | `boolean` | boolean | não | default=False |
| `bloqueado` | `boolean` | boolean | não | default=False |
| `descricao` | `string` | varchar | sim | nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`); `pessoa` ManyToOne → `Pessoa` (FK `pessoa_id`); `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`)

### `cliente_contato_pessoa` — entidade `ClienteContatoPessoa` — `src/modules/cliente/entities/cliente-contato-pessoa.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `nome` | `string` | varchar | sim | len=255, nullable |
| `cargo` | `string` | varchar | sim | len=255, nullable |
| `telefone` | `string` | varchar | não | len=20 |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`)

### `cliente_contrato` — entidade `ClienteContrato` — `src/modules/cliente/entities/cliente-contrato.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `tipo_diligencia_id` | `number` | integer | não | — |
| `price` | `number` | decimal | não | prec=15, scale=2 |
| `description` | `string` | varchar | sim | nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`); `tipoDiligencia` ManyToOne → `TipoDiligencia` (FK `tipo_diligencia_id`)

### `cliente_email` — entidade `ClienteEmail` — `src/modules/cliente/entities/cliente-email.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `email` | `string` | varchar | não | len=255 |
| `descricao` | `string` | varchar | sim | len=255, nullable |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`)

### `cliente_endereco` — entidade `ClienteEndereco` — `src/modules/cliente/entities/cliente-endereco.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `estado_id` | `number` | integer | não | — |
| `municipio_id` | `number` | integer | não | — |
| `logradouro` | `string` | varchar | não | len=255 |
| `numero` | `string` | varchar | sim | len=45, nullable |
| `complemento` | `string` | varchar | sim | len=45, nullable |
| `bairro` | `string` | varchar | não | len=255 |
| `cep` | `string` | varchar | não | len=9 |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente` ManyToOne → `Cliente` (FK `cliente_id`); `estado` ManyToOne → `Estado` (FK `estado_id`); `municipio` ManyToOne → `Municipio` (FK `municipio_id`)

### `cliente_identificador` — entidade `ClienteIdentificador` — `src/modules/cliente/entities/cliente-identificador.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_id` | `number` | integer | não | — |
| `identificador` | `string` | varchar | não | — |
| `email_notificacao` | `string[]` | jsonb | sim | nullable |
| `ativo` | `boolean` | boolean | não | default=True |
| `fiscal_cnpj` | `string` | varchar | sim | len=20, nullable |
| `fiscal_cpf` | `string` | varchar | sim | len=14, nullable |
| `fiscal_razao_social` | `string` | varchar | sim | nullable |
| `fiscal_telefone` | `string` | varchar | sim | nullable |
| `fiscal_retem_iss` | `boolean` | boolean | não | default=False |
| `fiscal_retem_irpj` | `boolean` | boolean | não | default=False |
| `fiscal_retem_csll` | `boolean` | boolean | não | default=False |
| `fiscal_retem_pis` | `boolean` | boolean | não | default=False |
| `fiscal_retem_cofins` | `boolean` | boolean | não | default=False |
| `fiscal_sem_retencao` | `boolean` | boolean | não | default=False |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `enderecos` OneToMany → `ClienteIdentificadorEndereco` (sem relação ManyToOne para `Cliente`)

### `cliente_identificador_endereco` — entidade `ClienteIdentificadorEndereco` — `src/modules/cliente/entities/cliente-identificador-endereco.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `cliente_identificador_id` | `number` | integer | não | — |
| `estado_id` | `number` | integer | não | — |
| `municipio_id` | `number` | integer | não | — |
| `logradouro` | `string` | varchar | não | len=255 |
| `numero` | `string` | varchar | sim | len=45, nullable |
| `complemento` | `string` | varchar | sim | len=45, nullable |
| `bairro` | `string` | varchar | não | len=255 |
| `cep` | `string` | varchar | não | len=9 |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `cliente_identificador` ManyToOne → `ClienteIdentificador` (FK `cliente_identificador_id`); `estado` ManyToOne → `Estado` (FK `estado_id`); `municipio` ManyToOne → `Municipio` (FK `municipio_id`)

> DDL (`create.sql:689-708`): 3 FKs + `CONSTRAINT uq_cliente_identificador_endereco_id_est_mun UNIQUE (cliente_identificador_id, estado_id, municipio_id)`; a entidade **não** declara `@Unique` nem `onDelete` (divergência em §9.7).

### `cliente` — entidade `Cliente` — `src/modules/cliente/entities/cliente.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `chave` | `string` | varchar | não | — |
| `razao_social` | `string` | varchar | não | — |
| `cpf_cnpj` | `string` | varchar | não | — |
| `telefone` | `string` | varchar | não | — |
| `ativo` | `boolean` | boolean | não | default=True |
| `dia_vencimento_fatura` | `number` | integer | sim | nullable, default=None |
| `retem_iss` | `boolean` | boolean | não | default=False |
| `retem_irpj` | `boolean` | boolean | não | default=False |
| `retem_csll` | `boolean` | boolean | não | default=False |
| `retem_pis` | `boolean` | boolean | não | default=False |
| `retem_cofins` | `boolean` | boolean | não | default=False |
| `faturamento_por_identificador` | `boolean` | boolean | não | default=False |
| `faturamento_por_os` | `boolean` | boolean | não | default=False |
| `emitir_nf` | `boolean` | boolean | não | default=False |
| `enviar_dados_adv_prep` | `boolean` | boolean | não | default=False |
| `enviar_dados_adv_prep_trab` | `boolean` | boolean | não | default=False |
| `enviar_identificador_email` | `boolean` | boolean | não | default=False |
| `enviar_parte_rep_email` | `boolean` | boolean | não | default=False |
| `sem_retencao` | `boolean` | boolean | não | default=False |
| `automate_guidelines` | `boolean` | boolean | não | default=False |

Relações: `emails` OneToMany → `ClienteEmail`; `usuarios` ManyToMany → `Usuario`; `diligencias` OneToMany → `Diligencia`; `contratos` OneToMany → `ClienteContrato`; `enderecos` OneToMany → `ClienteEndereco`; `contatos` OneToMany → `ClienteContatoPessoa`

### `configuracao_sistema` — entidade `ConfiguracaoSistema` — `src/modules/configuracao/entities/configuracao.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `chave` | `string` | varchar | não | — |
| `valor` | `string` | text | não | — |
| `descricao` | `string` | varchar | sim | nullable |
| `tipo_dado` | `string` | varchar | não | default=string |
| `modulo` | `ModuloConfiguracao` | enum | não | default=ModuloConfiguracao.GERAL, enum=ModuloConfiguracao |
| `editavel` | `boolean` | boolean | não | default=True |
| `ativo` | `boolean` | boolean | não | default=True |
| `entidade_alvo` | `string` | varchar | sim | nullable |
| `coluna_alvo` | `string` | varchar | sim | nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Índices (classe): `uq_configuracao_sistema_chave_ativa` em ('chave')  unique: true, where: 'ativo = true' 

### `correspondente_feedback` — entidade `CorrespondenteFeedback` — `src/modules/correspondente-feedback/entities/correspondente-feedback.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `correspondente_id` | `number` | integer | não | — |
| `diligencia_id` | `number` | integer | sim | nullable |
| `cliente_id` | `number` | integer | sim | nullable |
| `usuario_id` | `string` | uuid | sim | nullable |
| `nota` | `number` | integer | não | — |
| `feedback` | `string` | text | não | — |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `correspondente` ManyToOne → `Correspondente` (FK `correspondente_id`); `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`); `cliente` ManyToOne → `Cliente` (FK `cliente_id`); `usuario` ManyToOne → `Usuario` (FK `usuario_id`)

### `correspondente_comarca` — entidade `CorrespondenteComarca` — `src/modules/correspondente/entities/correspondente-comarca.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `correspondente_id` | `number` | integer | não | — |
| `comarca` | `string` | varchar | não | len=100 |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `correspondente` ManyToOne → `Correspondente` (FK `correspondente_id`)

### `correspondente` — entidade `Correspondente` — `src/modules/correspondente/entities/correspondente.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `pessoa_id` | `number` | integer | não | — |
| `chave` | `string` | varchar | não | len=100 |
| `nome` | `string` | varchar | não | len=255 |
| `email` | `string` | varchar | não | len=255 |
| `telefone` | `string` | varchar | não | len=20 |
| `chave_pix` | `string` | varchar | sim | len=100, nullable |
| `pix` | `string` | varchar | sim | len=100, nullable |
| `oab` | `string` | varchar | não | len=20 |
| `cpf` | `string` | varchar | não | len=14 |
| `cnpj` | `string` | varchar | sim | len=18, nullable |
| `observacoes` | `string` | varchar | não | len=255, default= |
| `cartao_amarelo` | `boolean` | boolean | não | default=False |
| `cartao_vermelho` | `boolean` | boolean | não | default=False |
| `cartao_detalhes` | `string` | text | sim | nullable |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `pessoa` OneToOne → `Pessoa` (FK `pessoa_id`); `comarcas` OneToMany → `CorrespondenteComarca`; `diligencias` OneToMany → `Diligencia`

### `diligencia_bulk_config` — entidade `DiligenciaBulkConfig` — `src/modules/diligencia-bulk-create/entities/diligencia-bulk-config.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `max_rows` | `number` | integer | não | — |
| `columns` | `ExcelColumnsSettings[]` | jsonb | não | — |

### `anexo_categoria` — entidade `AnexoCategoria` — `src/modules/diligencia/entities/anexo-categoria.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `codigo` | `string` | varchar | não | UNIQUE |
| `nome` | `string` | varchar | não | — |
| `ativo` | `boolean` | boolean | não | default=True |
| `is_private` | `boolean` | boolean | não | default=False |
| `is_read_only` | `boolean` | boolean | não | default=False |
| `pdf_only` | `boolean` | boolean | não | default=False |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

### `anexo` — entidade `Anexo` — `src/modules/diligencia/entities/anexo.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `chave` | `string` | varchar | não | default= |
| `chave_demanda` | `string` | varchar | não | default= |
| `descricao` | `string` | varchar | não | default= |
| `nome_arquivo` | `string` | varchar | não | default= |
| `link` | `string` | varchar | não | default= |
| `problema` | `boolean` | boolean | não | default=False |
| `data_criacao` | `Date` | timestamp | sim | nullable |
| `download` | `boolean` | boolean | sim | nullable |
| `nome_bucket` | `string` | varchar | sim | nullable |
| `data_download` | `Date` | timestamp | sim | nullable |
| `diligencia_id` | `number` | integer | não | — |
| `anexo_categoria_id` | `number` | integer | sim | nullable |
| `usuario_id` | `string` | uuid | sim | nullable |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`); `categoria` ManyToOne → `AnexoCategoria` (FK `anexo_categoria_id`)

### `diligencia_comentario` — entidade `Comentario` — `src/modules/diligencia/entities/comentario.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `diligencia_id` | `number` | integer | não | — |
| `comentario` | `string` | varchar | não | — |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`)

### `diligencia_advogado` — entidade `DiligenciaAdvogado` — `src/modules/diligencia/entities/diligencia-advogado.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `diligencia_id` | `number` | serial | não | PK composta () |
| `advogado_id` | `number` | serial | não | PK composta () |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`); `advogado` ManyToOne → `Advogado` (FK `advogado_id`)

### `diligencia_preposto` — entidade `DiligenciaPreposto` — `src/modules/diligencia/entities/diligencia-preposto.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `diligencia_id` | `number` | serial | não | PK composta () |
| `preposto_id` | `number` | serial | não | PK composta () |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`); `preposto` ManyToOne → `Preposto` (FK `preposto_id`)

### `diligencia_status` — entidade `DiligenciaStatus` — `src/modules/diligencia/entities/diligencia-status.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `diligencia_id` | `number` | integer | não | — |
| `status` | `string` | varchar | não | — |
| `usuario_id` | `string` | varchar | não | — |
| `data_inclusao` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `justificativa` | `string | null` | text | sim | nullable |

### `diligencia` — entidade `Diligencia` — `src/modules/diligencia/entities/diligencia.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `advogado_preposto` | `string` | varchar | não | default= |
| `instrucoes` | `string` | text | não | default= |
| `guidelines` | `string` | text | não | default= |
| `send_guidelines` | `boolean` | boolean | não | default=False |
| `uf` | `string` | varchar | não | default= |
| `municipio` | `string` | varchar | não | default= |
| `municipio_regiao` | `string` | varchar | sim | nullable, default= |
| `numero_os` | `string` | varchar | não | default= |
| `numero_processo` | `string` | varchar | não | default= |
| `parte_autora` | `string` | varchar | não | default= |
| `parte_re` | `string` | varchar | não | default= |
| `tipo_diligencia_id` | `number` | integer | não | — |
| `status` | `string` | varchar | não | default= |
| `identificador_proprio` | `string` | varchar | não | default= |
| `valor_cliente` | `number` | decimal | não | prec=15, scale=2, default=0.0 |
| `valor_correspondente` | `number` | decimal | não | prec=15, scale=2, default=0.0 |
| `data_conclusao` | `Date` | timestamp | sim | nullable |
| `data_pagamento` | `Date` | timestamp | sim | nullable |
| `data_recebimento` | `Date` | timestamp | sim | nullable |
| `data_audiencia` | `Date` | timestamp | sim | nullable |
| `fuso_horario` | `string` | varchar | não | default= |
| `cliente_id` | `number` | integer | sim | nullable |
| `correspondente_id` | `number` | integer | sim | nullable |
| `chave` | `string` | varchar | não | default= |
| `etiqueta` | `string` | varchar | não | default= |
| `usuario_id` | `string` | uuid | sim | nullable |
| `usuario_responsavel` | `string` | uuid | sim | nullable |
| `resumo_ata` | `string` | varchar | não | default= |
| `ativo` | `boolean` | boolean | não | default=True |
| `local` | `string` | varchar | não | default= |
| `numero_interno` | `string` | varchar | sim | nullable |
| `tipo_audiencia_id` | `number` | integer | sim | nullable |
| `emails_equipe_cliente` | `string[]` | jsonb | não | default=[] |

Relações: `usuario` ManyToOne → `Usuario` (FK `usuario_id`); `usuarioResponsavel` ManyToOne → `Usuario` (FK `usuario_responsavel`); `tipoAudiencia` ManyToOne → `TipoAudiencia` (FK `tipo_audiencia_id`); `anexos` OneToMany → `Anexo`; `prepostos` OneToMany → `DiligenciaPreposto`; `advogados` OneToMany → `DiligenciaAdvogado`; `comentarios` OneToMany → `Comentario`; `cliente` ManyToOne → `Cliente` (FK `cliente_id`); `correspondente` ManyToOne → `Correspondente` (FK `correspondente_id`); `tipoDiligencia` ManyToOne → `TipoDiligencia` (FK `tipo_diligencia_id`)

### `equipe_membro` — entidade `EquipeMembro` — `src/modules/equipe/entities/equipe-membro.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `equipe_id` | `number` | integer | sim | nullable |
| `pessoa_id` | `number` | integer | não | — |
| `is_virtual` | `boolean` | boolean | não | default=False |
| `is_presencial` | `boolean` | boolean | não | default=True |

Relações: `equipe` ManyToOne → `Equipe` (FK `equipe_id`); `pessoa` ManyToOne → `Pessoa` (FK `pessoa_id`)

Unique (classe): `'equipe_id', 'pessoa_id'`

### `equipe` — entidade `Equipe` — `src/modules/equipe/entities/equipe.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `pessoa_id` | `number` | integer | não | — |

Relações: `pessoa` ManyToOne → `Pessoa` (FK `pessoa_id`); `membros` OneToMany → `EquipeMembro`

### `sendpulse_contato_status` — entidade `SendpulseContatoStatus` — `src/modules/integrations/sendpulse/entities/sendpulse-contato-status.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK composta () |
| `nome` | `string` | varchar | não | len=50 |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `contatos` OneToMany → `SendpulseContato`

### `sendpulse_contato` — entidade `SendpulseContato` — `src/modules/integrations/sendpulse/entities/sendpulse-contato.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `sendpulse_id` | `string` | varchar | sim | len=100, nullable |
| `pessoa_id` | `number` | integer | não | — |
| `bot_id` | `string` | varchar | não | len=100 |
| `status_id` | `SendpulseContatoStatusEnum` | varchar | não | — |
| `username` | `string` | varchar | sim | len=255, nullable |
| `first_name` | `string` | varchar | não | len=255 |
| `last_name` | `string` | varchar | sim | len=255, nullable |
| `name` | `string` | varchar | não | len=255 |
| `language_code` | `string` | varchar | sim | len=10, nullable |
| `tags` | `string[]` | jsonb | não | default=[] |
| `telefone` | `string` | varchar | sim | len=13, nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `pessoa` ManyToOne → `Pessoa` (FK `pessoa_id`); `status` ManyToOne → `SendpulseContatoStatus` (FK `status_id`)

### `estado` — entidade `Estado` — `src/modules/local/entities/estado.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `nome` | `string` | varchar | não | len=50 |
| `uf` | `string` | char | não | len=2 |
| `codigo_uf` | `number` | integer | não | — |
| `regiao` | `string` | varchar | não | len=20 |
| `latitude` | `number` | decimal | sim | prec=10, scale=8, nullable |
| `longitude` | `number` | decimal | sim | prec=11, scale=8, nullable |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `municipios` OneToMany → `Municipio`

### `municipio_regiao` — entidade `MunicipioRegiao` — `src/modules/local/entities/municipio-regiao.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `municipio_id` | `number` | integer | não | — |
| `nome` | `string` | varchar | não | len=255 |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `municipio` ManyToOne → `Municipio` (FK `municipio_id`)

### `municipio` — entidade `Municipio` — `src/modules/local/entities/municipio.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `nome` | `string` | varchar | não | len=100 |
| `codigo_ibge` | `number` | integer | não | — |
| `estado_id` | `number` | integer | não | — |
| `latitude` | `number` | decimal | sim | prec=10, scale=8, nullable |
| `longitude` | `number` | decimal | sim | prec=11, scale=8, nullable |
| `capital` | `boolean` | boolean | não | default=False |
| `siafi_id` | `number` | integer | não | — |
| `ddd` | `number` | integer | não | — |
| `fuso_horario` | `string` | varchar | não | len=50 |
| `populacao` | `number` | integer | não | — |
| `ativo` | `boolean` | boolean | não | default=True |

Relações: `estado` ManyToOne → `Estado` (FK `estado_id`); `regioes` OneToMany → `MunicipioRegiao`

### `tribunal_municipio` — entidade `Tribunal` — `src/modules/local/entities/tribunal.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `municipio_id` | `number` | integer | não | — |
| `descricao` | `string` | varchar | não | len=255 |
| `telefone` | `string` | varchar | sim | len=20, nullable |
| `email` | `string` | varchar | sim | len=255, nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `municipio` ManyToOne → `Municipio` (FK `municipio_id`)

### `log` — entidade `Log` — `src/modules/logging/entities/log.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `string` | uuid | não | PK gerada (uuid) |
| `level` | `string` | varchar | não | — |
| `message` | `string` | varchar | não | — |
| `context` | `string` | varchar | sim | nullable |
| `metadata` | `Record<string, any>` | jsonb | sim | nullable |
| `stack` | `string` | text | sim | nullable |
| `path` | `string` | varchar | sim | nullable |
| `method` | `string` | varchar | sim | nullable |
| `status_code` | `number` | integer | sim | nullable |
| `timestamp` | `Date` | timestamp | não | auto (CreateDateColumn) |

### `email_queue` — entidade `EmailQueue` — `src/modules/mail/entities/email-queue.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `subject` | `string` | varchar | não | — |
| `recipients` | `string[]` | jsonb | não | — |
| `message` | `string` | text | não | — |
| `sent` | `boolean` | boolean | não | default=False |
| `sent_at` | `Date` | timestamp | sim | nullable |
| `response_data` | `any` | jsonb | sim | nullable |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

### `pessoa` — entidade `Pessoa` — `src/modules/pessoa/entities/pessoa.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `tipo_pessoa_id` | `number` | integer | não | — |
| `waba_contact_id` | `string` | varchar | sim | nullable |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `tipo_pessoa` ManyToOne → `TipoPessoa` (FK `tipo_pessoa_id`); `equipes_proprietario` OneToMany → `Equipe`; `membro_de_equipes` OneToMany → `EquipeMembro`; `advogado` OneToOne → `Advogado`; `preposto` OneToOne → `Preposto`; `correspondente` OneToOne → `Correspondente`; `sendpulse_contatos` OneToMany → `SendpulseContato`

### `tipo_pessoa` — entidade `TipoPessoa` — `src/modules/pessoa/entities/tipo_pessoa.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `codigo` | `string` | varchar | não | — |
| `nome` | `string` | varchar | não | — |
| `ativo` | `boolean` | boolean | não | default=True |

### `preposto` — entidade `Preposto` — `src/modules/preposto/entities/preposto.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `pessoa_id` | `number` | integer | não | — |
| `nome` | `string` | varchar | não | len=255 |
| `cpf` | `string` | varchar | não | len=14 |
| `telefone` | `string` | varchar | sim | len=20, nullable |
| `email` | `string` | varchar | sim | len=255, nullable, UNIQUE |
| `interno` | `boolean` | boolean | não | default=False |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `pessoa` OneToOne → `Pessoa` (FK `pessoa_id`)

### `tipo_audiencia` — entidade `TipoAudiencia` — `src/modules/tipo-audiencia/entities/tipo-audiencia.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `nome` | `string` | varchar | não | len=255, UNIQUE |
| `ativo` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

### `tipo_diligencia_categoria` — entidade `TipoDiligenciaCategoria` — `src/modules/tipo-diligencia/entities/tipo-diligencia-categoria.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `nome` | `string` | varchar | não | len=255 |
| `ativo` | `boolean` | boolean | não | default=True |
| `createdAt` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updatedAt` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `tipos` ManyToMany → `TipoDiligencia`

### `tipos_diligencia` — entidade `TipoDiligencia` — `src/modules/tipo-diligencia/entities/tipo-diligencia.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `codigo` | `string` | varchar | não | len=50 |
| `descricao` | `string` | varchar | não | len=255 |
| `ativo` | `boolean` | boolean | não | default=True |
| `sort_number` | `number` | integer | não | default=0 |

Relações: `categorias` ManyToMany → `TipoDiligenciaCategoria`

### `usuario` — entidade `Usuario` — `src/modules/usuario/entities/usuario.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `string` | uuid | não | PK gerada (uuid) |
| `email` | `string` | varchar | não | UNIQUE |
| `password` | `string` | varchar | não | — |
| `name` | `string` | varchar | não | — |
| `role` | `string` | varchar | não | len=50, enum=['operador', 'admin', 'cliente'] |
| `is_super_admin` | `boolean` | boolean | não | default=False |
| `last_password_change` | `Date` | timestamp | sim | nullable, default=() => 'CURRENT_TIMESTAMP' |
| `must_change_password` | `boolean` | boolean | não | default=False |
| `password_reset_token` | `string` | varchar | sim | len=255, nullable |
| `password_reset_expires` | `Date` | timestamp | sim | nullable |
| `is_active` | `boolean` | boolean | não | default=True |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `clientes` ManyToMany → `Cliente`

### `waba_checkin` — entidade `WabaCheckIn` — `src/modules/waba/entities/waba-checkin.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `waba_message_id` | `number` | integer | não | — |
| `diligencia_id` | `number` | integer | não | — |
| `confirmed` | `boolean` | boolean | sim | nullable |
| `responded_at` | `Date` | timestamp | sim | nullable |
| `nao_reason` | `string` | text | sim | nullable |

Relações: `message` OneToOne → `WabaMessage` (FK `waba_message_id`); `diligencia` ManyToOne → `Diligencia` (FK `diligencia_id`)

### `waba_config` — entidade `WabaConfig` — `src/modules/waba/entities/waba-config.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `is_test_mode` | `boolean` | boolean | não | default=False |
| `quiet_hours_start` | `string` | time | não | default=20:00:00 |
| `quiet_hours_end` | `string` | time | não | default=07:00:00 |
| `test_phone_numbers` | `string[]` | jsonb | não | default=[] |
| `checkin_window_hours` | `number` | integer | não | default=4 |
| `checkin_expiration_minutes` | `number` | integer | não | default=30 |
| `test_correspondentes_phone_numbers` | `string[]` | jsonb | não | default=[] |
| `test_advogados_phone_numbers` | `string[]` | jsonb | não | default=[] |
| `test_prepostos_phone_numbers` | `string[]` | jsonb | não | default=[] |
| `test_correspondentes_enabled_phone_numbers` | `string[]` | jsonb | não | default=[] |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

### `waba_message` — entidade `WabaMessage` — `src/modules/waba/entities/waba-message.entity.ts`

| Coluna | TS | DB | Nulo | Default / Detalhes |
|---|---|---|---|---|
| `id` | `number` | serial | não | PK gerada (increment) |
| `sent_at` | `Date` | timestamp | não | default=() => 'CURRENT_TIMESTAMP' |
| `message_type` | `WabaMessageType // e.g., 'CHECK-IN'` | varchar | não | — |
| `pessoa_id` | `number` | integer | não | — |
| `metadata` | `any // Store template variables, specific process IDs, etc.` | jsonb | sim | nullable |
| `contact_id` | `string // The SendPulse contact ID` | varchar | sim | nullable |
| `external_id` | `string // The SendPulse message ID (message.data.id)` | varchar | sim | nullable |
| `reply_phone` | `string // The phone number where the message was sent` | varchar | sim | nullable |
| `status` | `WabaStatus` | varchar | não | len=50, default=WabaStatus.PENDING |
| `retry_count` | `number` | integer | não | default=0 |
| `sent_count` | `number` | integer | não | default=1 |
| `created_at` | `Date` | timestamp | não | auto (CreateDateColumn) |
| `updated_at` | `Date` | timestamp | não | auto (UpdateDateColumn) |

Relações: `pessoa` ManyToOne → `Pessoa` (FK `pessoa_id`)


### 9.4 Enums e domínios de valores

O banco **não tem `CREATE TYPE ... AS ENUM`**; os valores são VARCHAR livres, com uma única constraint `chk_usuario_role CHECK (role IN ('operador','admin','cliente'))` (`create.sql:14`). Os enums existem só em TypeScript:

| Enum (arquivo) | Valores literais |
|---|---|
| `Role` (`auth/enums/role.enum.ts`) | `operador`, `admin`, `cliente`, `user` (**`user` viola o CHECK do banco**) |
| `DiligenciaStatusEnum` (`diligencia/enums/diligencia.status.enum.ts`) | `pendente`, `cancelada`, `concluida`, `em_andamento`, `a_notificar`, `notificado` |
| — literais usados sem enum | `finalizada`, `recebida`, `paga` (em `statusToExclude`, `deveSerConcluida`, `statusCounts`, índice parcial SQL) |
| `TipoPessoaEnum` (`pessoa/enums/pessoa.enum.ts`) | `ADVOGADO`, `CORRESPONDENTE`, `PREPOSTO` |
| `ModuloConfiguracao` (`configuracao/enums/configuracao.enum.ts`) | `geral`, `diligencia`, `financeiro`, `usuario` |
| `CategoriaTokenConfiguracao` | `DATA`, `DATA_HORA`, `INCREMENTAL`, `GERAL` (`INCREMENTAL` nunca usado) |
| `TipoParametroTokenDinamico` | `number`, `string`, `date` |
| `SendpulseContatoStatusEnum` | `PENDING=0`, `ACTIVE=1`, `UNSUBSCRIBED=2`, `DISABLED=3`, `BLOCKED_BY_USER=4` |
| `WabaMessageType` | `CHECK-IN`, `NOTIFICATION`, `CHECK-IN-CORRESPONDENTE`, `CHECK-IN-CORRESPONDENTE-VIRTUAL` |
| `WabaStatus` | `PENDING`, `RESPONDED`, `EXPIRED`, `FAILED`, `RETRY` |
| `WabaTemplateName` | `checkin_simples_sim_nao_u1`, `checkin_correspondente_u2`, `checkin_virtual_pdf_u1` |

### 9.5 Índices e constraints (scripts SQL)

**`create.sql`** (35 índices — 34 `CREATE INDEX` + 1 `CREATE UNIQUE INDEX` —, 1 CHECK + constraints):

- `CREATE INDEX`: `idx_diligencia_data_audiencia (data_audiencia)`, `idx_diligencia_status (status)`, `idx_diligencia_tipo (tipo_diligencia_id)`, `idx_anexo_data_criacao (data_criacao)`, `idx_municipio_nome (nome)`, `idx_municipio_estado_id (estado_id)`, `idx_municipio_geo (latitude, longitude)`, `idx_logs_level / idx_logs_timestamp / idx_logs_context / idx_logs_path / idx_logs_status_code`, `idx_pessoa_tipo_pessoa`, `idx_cliente_bookmark_cliente / _usuario / _pessoa`, `idx_equipe_pessoa`, `idx_pessoa_membro_equipe`, `idx_pessoa_equipe_pessoa`, `idx_auto_orientacao_cliente`, `idx_waba_message_pessoa_id`, `idx_waba_message_status`, `idx_waba_checkin_message_id`, `idx_waba_checkin_diligencia_id`, `idx_correspondente_feedback_correspondente_id / _diligencia_id / _cliente_id / _usuario_id`, `idx_sendpulse_contato_pessoa_id / _bot_id / _status_id`, `idx_email_queue_sent`, `idx_configuracao_sistema_modulo`, `uq_configuracao_sistema_chave_ativa (chave) WHERE ativo = true` (único parcial), `idx_configuracao_sistema_entidade_alvo`.
- UNIQUE: `uk_usuario_email`, `uk_usuario_cliente (usuario_id, cliente_id)`, `uk_estado_uf`, `uk_estado_codigo_uf`, `uk_municipio_codigo_ibge`, `uk_cliente_contrato_cliente_id_tipo_diligencia_id`, `uq_anexo_categoria_codigo`, `uq_cliente_endereco_cliente_estado_municipio`, `uq_cliente_contato_pessoa_cliente_telefone`, `uq_sendpulse_contato_bid_sid_pid (bot_id, sendpulse_id, pessoa_id)`, `uq_cliente_bookmark_cliente_pessoa (cliente_id, pessoa_id)`, `uk_equipe_membro_equipe_pessoa (equipe_id, pessoa_id)`, `equipe.pessoa_id UNIQUE`, `uq_cliente_identificador_endereco_id_est_mun (cliente_identificador_id, estado_id, municipio_id)`.
- CHECK: `chk_usuario_role (role IN ('operador','admin','cliente'))`.

**`alter.sql`** adiciona:

- `idx_cliente_bookmark_diligencia`; `uq_advogado_email_not_blank_interno (email, interno) WHERE ...`; `uq_preposto_email_not_blank_interno (email, interno) WHERE ...`; `idx_diligencia_cliente_id`, `idx_diligencia_etiqueta`, `idx_diligencia_ativo`, `idx_diligencia_tipo_audiencia_id`, `idx_diligencia_usuario_responsavel`, `idx_diligencia_correspondente_id`, `idx_diligencia_cliente_etiqueta_data (cliente_id, etiqueta, data_audiencia)`, `idx_diligencia_active_open (cliente_id, etiqueta, data_audiencia) WHERE ativo = true AND status NOT IN ('cancelada','finalizada','recebida','paga')`, `uq_correspondente_cnpj_not_blank (cnpj) WHERE ...`, `uq_preposto_email_not_blank (email) WHERE ...` (**nunca removido** — conflito de índice com a regra por `interno`), `uq_advogado_email_not_blank (email) WHERE ...` (`alter.sql:193-195`; também nunca removido — o `DROP CONSTRAINT` de `alter.sql:202` não remove índice).
- FKs adicionadas: `fk_advogado_pessoa`, `fk_correspondente_pessoa`, `fk_preposto_pessoa` (+ UNIQUE), `fk_cliente_bookmark_diligencia` (`ON DELETE SET NULL`), `fk_diligencia_tipo_audiencia`; colunas `anexo.anexo_categoria_id` e `anexo.usuario_id` **sem FK**.
- Colunas adicionadas no fim do arquivo (linhas 295-309): `cliente_identificador.fiscal_cnpj` (VARCHAR(20)), `fiscal_cpf` (VARCHAR(14)), `fiscal_razao_social` (VARCHAR(255)), `fiscal_telefone` (VARCHAR(20)), `fiscal_retem_iss`/`irpj`/`csll`/`pis`/`cofins` e `fiscal_sem_retencao` (BOOLEAN DEFAULT FALSE); `cliente.sem_retencao` (BOOLEAN DEFAULT FALSE). Essas colunas **não existem em `create.sql`**.

**Índices ausentes relevantes** (colunas consultadas sem índice): `waba_message.external_id`, `.contact_id`, `.message_type`, `.sent_at` e GIN em `.metadata`; `diligencia_status.diligencia_id`; `diligencia_comentario.diligencia_id`; `waba_checkin.waba_message_id` (não-unique). Não há UNIQUE em `diligencia.numero_os`, `diligencia.chave`, `correspondente.cpf/oab/email/chave`, `tipos_diligencia.codigo/descricao`, `cliente.chave/cpf_cnpj`, `cliente_identificador (cliente_id, identificador)`, `equipe_membro (equipe_id, pessoa_id)` já é unique, `cliente_bookmark (cliente_id, pessoa_id)` já é unique; `cliente_identificador_endereco` não tem índice em `estado_id`/`municipio_id` (só o UNIQUE composto que começa por `cliente_identificador_id`).

### 9.6 Seeds (`scripts/db/insert.sql`, 504 linhas)

| Tabela | Conteúdo | Linha |
|---|---|---|
| `usuario` | 3 usuários: `admin@example.com` (admin), `operador@example.com` (operador), `cliente@empresaabc.com` (cliente); senha `Senha@123` em bcrypt `$2b$10$Q8lboWiAb3z2ljdF8XPzZO1tpGfsfflndbcplpf2NvEwnyLbL4fvu` (comentário na linha 3) — **credencial commitada** | 2-6 |
| `advogado` | 3 registros simples (sem `pessoa_id` — ver ordem) | 9-12 |
| `preposto` | 3 registros | 15-18 |
| `cliente` | 3 (`CLI001`..`CLI003`) | 21-24 |
| `cliente_email` | 4 | 27-31 |
| `usuario_cliente` | 1 vínculo | 34-35 |
| `correspondente` | 3 (`CORR001`..`CORR003`) | 38-41 |
| `correspondente_comarca` | 4 | 44-48 |
| `tipos_diligencia` | **20** códigos/descrições (`hearingLawyer`, `hearingLawyerVirtual`, `hearingLawyerRep`, `hearingLawyerRepVirtual`, `hearingLaborLawyer`, `hearingLaborLawyerVirtual`, `hearingLaborLawyerRep`, `hearingLaborLawyerRepVirtual`, `hearingLaborRep`, `hearingLaborRepVirtual`, `hearingRep`, `hearingRepVirtual`, `urgent`, `protocol`, `copy`, `ordinaryDiligence`, `order`, `oralArgument`, `integralCopyPJE`, `fatalProtocol`) | 51-71 |
| `diligencia` | 2 linhas — a **2ª tem 20 valores para 19 colunas** (`..., 2, 2, true, 'DIL002', true`, linhas 87-93) → INSERT inválido; status em **MAIÚSCULAS** (`'PENDENTE'`, `'EM_ANDAMENTO'`) | 74-93 |
| `diligencia_preposto` / `diligencia_advogado` | 2 cada | 96-103 |
| `anexo` | 2 | 106-119 |
| `estado` | 3 (SP, RJ, MG) | 122-125 |
| `municipio` | 3 (SP, RJ, BH) | 128-131 |
| `diligencia_bulk_config` | 1 linha: `max_rows = 200`, 13 colunas JSONB (ver §6.6) | 134-152 |
| `cliente_escritorio` | ~63 linhas via `WITH agrupamentos` + `unnest` de 6 CNPJs (CVP, XS2, TNP ADVOGADOS, LIMA E FEIGELSON, etc.) | 155-247 |
| `tipo_pessoa` | 3: `ADVOGADO`, `CORRESPONDENTE`, `PREPOSTO` | 251-256 |
| `waba_config` | 1: `is_test_mode=false`, quiet `'20:00:00'`→`'07:00:00'`, `checkin_window_hours 4`, `checkin_expiration_minutes 60` | 261-267 |
| `anexo_categoria` | 9: `DEFAULT`, `PROTOCOLO`, `RELATORIO`, `ATA`, `INTIMACAO`, `COMPROVANTE`, `COPIA`, `ORIENTACAO`, `RESULTADO` | 272-281 |
| `sendpulse_contato_status` | 5: 0 Pending, 1 Active, 2 Unsubscribed, 3 Disabled, 4 Blocked by user | 286-291 |
| `tipo_diligencia_categoria` | 6 categorias (Audiências presenciais, virtuais, Todas as audiências, Somente diligências, Audiências cíveis, Audiências trabalhistas) | 296-310 |
| `tipo_diligencia_categoria_tipo` | 6 `INSERT ... SELECT` por descrição (algumas descrições citadas não existem no seed: `'Audiência 2 Prepostos Trabalhistas'`, `'Fiel depositário'`, etc.) | 311-398 |
| `tipo_audiencia` | 5: Inicial, Conciliação, Una, Instrução, Encerramento | 402-407 |
| `tribunal_municipio` | **92** INSERTs com `(SELECT m.id FROM municipio ... WHERE m.nome='X' AND e.uf='Y' LIMIT 1)`, telefones/e-mails institucionais reais e duplicatas (Goiânia 4x) | 412-503 |

### 9.7 Ordem de aplicação e divergências schema × entidades

- **Ordem comprovada (quebrada desde `1ec7839`):** nada executa os `.sql` automaticamente. `create.sql` usa `gen_random_uuid()` (linha 5) e `uuid_generate_v4()` (linha 247, tabela `log`) **sem `CREATE EXTENSION`** → em base limpa a criação de `log` falha (exige extensão `uuid-ossp`); `unaccent()` é usado em queries mas a extensão também não é criada em nenhum DDL. Além disso, `create.sql:689-708` cria `cliente_identificador_endereco` com FK para `cliente_identificador`, tabela que só existe depois do rename `cliente_escritorio → cliente_identificador` em `alter.sql:102` → **`create.sql` em base limpa falha em `create.sql:704`** (`relation "cliente_identificador" does not exist`). `insert.sql:235` insere em **`cliente_escritorio`** (colunas `cliente_id, razao_social, ativo`), tabela que `alter.sql:102-103` renomeia → a ordem `create → alter → insert` já falhava; a ordem `create → insert → alter` (a única que funcionava) agora também falha no `create.sql`.
- **Colunas que existem nas entidades e NÃO são criadas em `create.sql` nem em `alter.sql`** (grep): `diligencia.etiqueta` (só o índice `idx_diligencia_etiqueta` existe em `alter.sql:242`), `diligencia.usuario_id`, `diligencia.usuario_responsavel`, `diligencia.local`, `diligencia.data_inclusao`; `diligencia.fuso_horario` existe no create; etc. O dump SQL está defasado em relação às entidades.
- **`cliente_identificador` só existe após o rename** (`alter.sql:102-105`); `cliente_escritorio` é a versão antiga.
- **Colunas só em `alter.sql`:** `cliente_identificador.fiscal_cnpj/fiscal_cpf/fiscal_razao_social/fiscal_telefone/fiscal_retem_iss/fiscal_retem_irpj/fiscal_retem_csll/fiscal_retem_pis/fiscal_retem_cofins/fiscal_sem_retencao` (`alter.sql:296-306`), `cliente.sem_retencao` (`alter.sql:308-309`) e `cliente_identificador.email_notificacao` (`alter.sql:104`) não existem em `create.sql`.
- **`cliente_identificador_endereco`:** o DDL (`create.sql:689-708`) tem 3 FKs e `UNIQUE (cliente_identificador_id, estado_id, municipio_id)`; a entidade `ClienteIdentificadorEndereco` não declara `@Unique` nem `onDelete`, e o `@OneToMany enderecos` de `ClienteIdentificador` não tem cascade.
- **`anexo.diligencia_id`** é NOT NULL na entidade (`anexo.entity.ts:40`) e nullable em `create.sql:162`; `anexo_categoria_id` sem FK; `anexo.usuario_id` sem FK.
- **`diligencia_status.usuario_id`** é `string` (varchar) na entidade e `UUID NOT NULL` + FK no SQL.
- **`waba_checkin`** tem `created_at`/`updated_at` no DDL (`create.sql:465-466`) e **não** os mapeia na entidade; `@OneToOne` em `waba_message_id` sem UNIQUE no banco.
- **`advogado`/`preposto`** têm `email unique: true` no decorator de coluna, mas o índice real do banco é parcial composto `(email, interno)` — se `synchronize` fosse ligado, a coluna viraria UNIQUE global (contradizendo a regra por `interno`).
- **`Role.USER`** fora do CHECK; **`diligencia.status`** em maiúsculas no seed contra enum minúsculo; **`alter.sql:254`** cita `'finalizada','recebida','paga'` inexistentes no enum.
- **`alter.sql:210`** tenta `DROP CONSTRAINT IF EXISTS uq_advogado_email_not_blank` dentro do bloco do **preposto** — o índice `uq_preposto_email_not_blank (email)` (linha 188) nunca é removido.
- **`diligencia_bulk_config`**: `create.sql` não tem unique; seed único.

---

## 10. Integrações externas

### 10.1 SendPulse — WhatsApp/WABA (módulo `integrations/sendpulse` + `waba`)

- **Base URL** `https://api.sendpulse.com` hardcoded (só `verifyAuth`/`sendEmail` leem `SENDPULSE_API_BASE_URL`).
- **Auth**: `Authorization: Bearer ${SENDPULSE_API_KEY}` (sem OAuth/login; chave relida a cada request; `throw new Error('SENDPULSE_API_KEY is not defined in environment variables')` se ausente); `@nestjs/axios` `HttpModule` **sem timeout**.
- **Retry**: `PromiseUtils.retry({retries:3, delay:2000, factor:2, retryCondition: status===429})` — só 429; 5xx/timeout não repetem.
- **Endpoints** (ver §7.16 para a tabela completa): `/whatsapp/contacts/sendTemplate`, `/whatsapp/contacts/send`, `/whatsapp/contacts/getByPhone`, `/whatsapp/contacts`, `/whatsapp/contacts/get`, `/whatsapp/contacts/setName`, `/whatsapp/contacts/setTag`, `/whatsapp/contacts/delete`, `/whatsapp/chats/messages`, `/whatsapp/chats/react`, `/whatsapp/templates`, `/whatsapp/flows`, `/whatsapp/messages`, `/whatsapp/contacts/sendTemplateByPhone`, `/whatsapp/contacts/sendByPhone`.
- **Payload de template** (padrão): `{ name, language: { code: 'pt_BR', policy: 'deterministic' }, components: [{ type:'body', parameters: [{type:'text', text, parameter_name}] }] }` — parâmetros usados: `processo`, `hora`, `modalidade`, `municipio`, `local`. Virtual: componente `button`/`quick_reply` com `parameters: [{type:'payload', description:'correspondenteId-<id>', payload:{to_chain_id: flowId}}]`.
- **Mensagens interativas** (sessão, fora de template): `type: 'interactive'`, `interactive.type 'button'|'list'`, botões `orientacoes_sim`/`orientacoes_nao`, `virtual_list_sim`/`virtual_list_nao`; listas de seleção de preposto/advogado (`select_person_<pessoa_id>`, até 10 rows por seção, título truncado em 24 chars).
- **Limites Meta**: `applyWabaLimits` trunca corpo para 1024 caracteres e sanitiza quebras com `TextUtils.sanitizeWabaText`; o limite é recalculado buscando o template via `GET /whatsapp/templates` a cada envio.
- **9º dígito**: retry recursivo com `PhoneUtils.toggleNinthDigit` em "Contact is invalid" (sem contador).
- **`sendpulse_contato`**: espelho local de contatos SendPulse (`sendpulse_id`, `pessoa_id`, `bot_id`, `status_id`, `username`, `first_name`, `last_name`, `name`, `language_code`, `tags` jsonb, `telefone`, timestamps). Sincronização em `syncLocalContact`/`getContact`.

### 10.2 SendPulse — e-mail transacional (módulo `mail`)

- `POST /smtp/emails` com `{ email: { subject, html (base64), text (HTML strip por regex), from: {email,name}, to: [{email}] } }`.
- Fila em `email_queue` (Postgres) drenada por `@Cron(EVERY_MINUTE)` com `SENDPULSE_EMAIL_RATE_LIMIT` (default 10/min).
- Único e-mail de negócio: **redefinição de senha** (template `password-reset.html` com `{{header}}`, `{{resetUrl}}` ×2, `{{footer}}`).

### 10.3 Discord (via `SendPulseService`)

- `sendDiscordNotification` → POST webhook `SENDPULSE_DISCORD_NOTIFICATION_CHANNEL` `{ content }`.
- `sendDiscordErrorNotification` → POST webhook `SENDPULSE_DISCORD_NOTIFICATION_ERROR_CHANNEL` `{ content }`.
- Usado pelo WABA para: erros de envio, re-resposta duplicada, motivo de indisponibilidade, recusa virtual, escalonamento de expirados e relatório horário (com nome, telefone e texto do usuário — PII).
- Não é uma integração "de domínio": está dentro do serviço `sendpulse.service.ts` (camada questionável).

### 10.4 DigitalOcean Spaces / S3 (`aws-sdk` v2)

- `AWS.S3({ endpoint: DO_SPACES_ENDPOINT, accessKeyId: DO_SPACES_KEY, secretAccessKey: DO_SPACES_SECRET, region: DO_SPACES_REGION })`, bucket `DO_SPACES_BUCKET`.
- Operações: `upload` (`ACL: 'public-read'`), `headObject`, `deleteObject`, `getSignedUrl('getObject', { Expires: 604800* })` (7 dias), `getObject().createReadStream()` no `direct-download`.
- `pdf_only`: converte imagem (`pdfkit`) para PDF.
- Chaves: `diligencia/<uuid>.<ext>`, `waba/checkin/html/checkin-virtual-<id>-<yyyy-mm-dd>.html` e o caminho livre `path` do `UploadFileDto`.
- **Sem validação de propriedade por objeto** e sem limite de tamanho no upload (o body limit de 10 MB do `main.ts` limita o JSON; multipart do multer não tem `limits`).

### 10.5 Outros

- **Swagger/OpenAPI** gerado em runtime (`@nestjs/swagger`), UI em `/swagger`, bearer auth `JWT-auth`.
- **PostgreSQL** já descrito.
- Não há terceiros de pagamento, e-mail SMTP, SSO/OIDC, fila externa ou observabilidade externa.

---

## 11. Tarefas agendadas, eventos e automações

| Onde | Expressão | Método | Função |
|---|---|---|---|
| `mail.service.ts:23` | `CronExpression.EVERY_MINUTE` | `processQueue` | envia até N e-mails da fila (`sent:false`, ordem `created_at`) via SendPulse |
| `waba.service.ts:2958` | `EVERY_MINUTE` | `handleIncomingMessagesFallback` | polling de respostas (fallback do webhook) para checkins/mensagens pendentes do dia |
| `waba.service.ts:3086` | `EVERY_MINUTE` | `handleIncomingMessagesFallbackVirtual` | idem para `CHECKIN_CORRESPONDENTE_VIRTUAL` |
| `waba.service.ts:3210` | `EVERY_10_MINUTES` | `handleAudienciaNotifications` | dispara check-ins presenciais (janela 1h–checkin_window_hours, quiet hours) |
| `waba.service.ts:3307` | `EVERY_30_SECONDS` | `handleVirtualAudienciaNotifications` | dispara lista virtual por correspondente (dedupe diário) |
| `waba.service.ts:3504` | `EVERY_10_MINUTES` | `handleCheckInEscalation` | expira checkins, alerta Discord, reage ⌛, avisa destinatário |
| `waba.service.ts:3735` | `'0 */1 * * * *'` | `handleRetryMessages` | reprocessa `status=RETRY` (max 3 tentativas → FAILED) |
| `waba.service.ts:3809` | (comentado) | `handlePendingResend` | **código morto** — reprocessaria `PENDING` com 20 min (`// TODO: Maybe can be removed once we have the new incoming fallback method.`) |
| `waba.service.ts:3935` | `EVERY_HOUR` | `handleCheckInReport` | relatório de check-ins do dia no Discord |

- **Eventos**: `waba.webhook.received` (emitido em `waba.service.ts:589`, tratado por `@OnEvent` no mesmo arquivo, linha 593) — fluxo assíncrono (o webhook responde `{success:true}` antes de processar).
- Não há filas (Bull/Redis), não há `setInterval` manual, não há watchers.

---

## 12. Observabilidade e logging

- **Winston** (`config/logger.config.ts`): `level: 'info'`; formato `timestamp + errors(stack) + metadata + printf` (texto `timestamp [context] level: message` + stack + metadata JSON); transports: Console colorido; `DailyRotateFile` `logs/application-%DATE%.log` (`datePattern YYYY-MM-DD`, `zippedArchive`, `maxSize 20m`, `maxFiles 14d`, `auditFile logs/application-audit.json`, `symlinkName application.log`, `createSymlink true`); `DailyRotateFile` `logs/error-%DATE%.log` (`maxFiles 30d`, `level: error`).
- **`LoggingModule`** (@Global): registra `WinstonModule.forRootAsync` com os transports acima **+ `DatabaseTransport(logRepository, { level: 'error' })`** → todo log `error` também é inserido na tabela `log` (`id uuid, level, message, context, metadata jsonb, stack, path, method, status_code, timestamp`).
- **`DatabaseTransport`** (`logging/transports/database.transport.ts`): desestrutura `info`; `finalMetadata = info.metadata || metadata`; remove `stack/trace/context` de `finalMetadata` (muta objeto compartilhado); converte `stack` (string/array/JSON); `logData` com `path`, `method`, `status_code`; retry `maxRetries = 3` com `await new Promise(r => setTimeout(r, retries * 1000))` (linear; comentário diz "exponential backoff"); em falha final `console.error('Error saving log to database after 3 attempts:' ...)`; `callback()` sempre.
- **`GlobalExceptionFilter`** (global, via `main.ts:19`): corpo `{...responseBody, timestamp, path, method}` (+ `stack` em dev); loga com `context: 'GlobalExceptionFilter'` e `metadata: { headers (inclui Authorization), query, body (inclui senhas/tokens), params, ip, userAgent }` → **PII/segredos em log e na tabela `log`**.
- **Logger por serviço**: `new Logger(ServiceName)` em `DiligenciaService`, `BucketService`, `MailService`, `SendPulseService`, `WabaService`; os demais (auth, usuário, cliente, etc.) não logam.
- **Sem** métricas, tracing, request-id/correlação, healthcheck ou alertas fora do Discord. **Sem retenção/purga da tabela `log`**.

---

## 13. Scripts operacionais (CLI)

Todos em `scripts/*.ts`; executam via `ts-node -r tsconfig-paths/register scripts/<x>` (dev) ou `node dist/scripts/<x>` (prod), com `runScript(fn)` (`scripts/bootstrap.ts`): cria `NestApplicationContext` do `AppModule` — **sobe o app inteiro** (crons de Mail/Waba e EventEmitter ativos durante o script) — executa `fn` com o context e sempre `app.close()`.

| Script | npm | O que faz |
|---|---|---|
| `capitalize-names.ts` (39 l) | `script:dev:capitalize`, `script:prod:capitalize` | Em transação por entidade: `find({select:['id','nome']})` → `TextUtils.capitalize` → save. Ordem: Correspondente, Advogado, Preposto. **Sem dry-run** (sempre grava). |
| `create-pessoas.ts` (73 l) | `script:dev:create-pessoas`, `prod` | Para registros com `pessoa_id IS NULL` em Correspondente/Advogado/Preposto (nessa ordem): busca `TipoPessoa` por `codigo` (senão `throw \`TipoPessoa not found for code: ...\``), cria `Pessoa` só com `tipo_pessoa_id`, salva em lote e grava `pessoa_id` de volta. Sem dry-run. **No-op após `alter.sql:48-55`** (pessoa_id NOT NULL). |
| `deduplicate-correspondentes.ts` (420 l) | `script:dev:deduplicate-correspondentes[:run]`, `prod[:run]` | **Dry-run é o default** (`--run` grava). Desliga `dataSource.options.logging` e zera loggers (hack `@ts-ignore`). Agrupa `correspondente` ativos por `cpf` com `COUNT(*) > 1`; escolhe o mais antigo (`id ASC`). Por duplicata: mescla `observacoes`/`cartao_detalhes` com `\n` e OR de cartões; migra `diligencia.correspondente_id`, `correspondente_feedback.correspondente_id`; move comarcas normalizadas (`toLowerCase().trim()`) e soft-deleta repetidas; copia/move equipe_membro (dedupe por `pessoa_id`; `delete` hard dos colidentes); migra `sendpulse_contato` por chave `bot_id_sendpulse_id`; inativa `pessoa`, soft-deleta correspondente; sincroniza `telefone`/`chave_pix`/`pix` do de maior `updated_at`. **Sem transação global.** |
| `update-cliente-identificadores.ts` (354 l) | `script:dev:update-cliente-identificadores[:run]`, `prod[:run]` | Dry-run default (`--run`). Mapa **hardcoded** de 15 CNPJs → listas de identificadores e `EMAILS_IDENTIFICADORES` (CNPJ `'13403313000132'` → dict razão social → e-mail corporativo real). Busca cliente por `REGEXP_REPLACE(cpf_cnpj,'\D','','g')`; cria `cliente_identificador` (`identificador`, `email_notificacao` array, ativo) ou atualiza `email_notificacao` divergente; remove prefixo `'E-mail: '`. |
| `update-correspondente-cards.ts` (385 l) | `script:dev:update-correspondente-cards[:run]`, `prod[:run]` | Dry-run default (`--run`). `CSV_CONTENT` **embutido** com header `nome;cpf;oab;cartão amarelo;cartão vermelho` e ~187 pessoas reais. Match: (1) CPF por `REGEXP_REPLACE(cpf,'\D','','g')` desambiguado por nome; (2) OAB normalizada (`normalizeOab`: uppercase, remove `OAB/`, `XX:`, não-dígitos) se não for `bacharel`; (3) nome via `LOWER(TRANSLATE(nome,...))` vs nome normalizado NFD. Grava `cartao_amarelo`, `cartao_vermelho` e sempre `cartao_detalhes = 'Cartão aplicado via integração.'`. Ambíguos são pulados. |
| `test-email.ts` (19 l) | `script:dev:test-email` | `to = argv[2] || 'devtest@sendpulseemail.com'`; `mailService.send({to, subject:'SendPulse Integration Test', html:...})`; erro só loga (exit 0). |
| `test-password-constraints.ts` (78 l) | (sem npm script) | Cria/reseta `test_constraint@example.com` (cliente, bcrypt 10); testa `changePassword`/`resetPassword` com senha igual (espera rejeição; `exit(1)` se aceitar) e casos felizes. |
| `test-password-reset.ts` (90 l) | `script:dev:test-password-reset` | **Executa DDL em runtime**: `ALTER TABLE usuario ADD COLUMN IF NOT EXISTS last_password_change... must_change_password... password_reset_token... password_reset_expires` (duplica `alter.sql:258-262`). Cria `test_reset@example.com`/`old-password`, simula expiração 91 dias, exercita request/reset/change. Deixa o usuário de teste (cleanup comentado). |
| `bootstrap.ts` (17 l) | (lib) | `runScript(fn)` — sobe o AppModule, executa, fecha. |

> `package.json` também tem `test:processExcelFile` → `src/utils/bulk-import-diligencia.ts` **inexistente** (script quebrado).

---

## 14. Testes

- **0 arquivos `*.spec.ts` em `src/`** — `npm test` (jest `rootDir: src`, `testRegex .*\.spec\.ts$`) não encontra testes e sai com erro; `test:cov` idem; cobertura real: zero.
- **`test/app.e2e-spec.ts`** (24 l): `describe('AppController (e2e)')`, `beforeEach` cria `TestingModule` com `AppModule` e `app.init()`; único teste `GET /` espera `200 'Hello World!'`. **Quebrado por 3 motivos:** não existe `AppController`/rota `GET /`; `AppModule` exige Postgres real + `JWT_SECRET`; não há `afterEach`/`app.close()`.
- **`test/jest-e2e.json`**: `rootDir '.'`, `testRegex ".e2e-spec.ts$"`, `ts-jest`, sem `moduleNameMapper`.
- Não há testes de integração, contract (OpenAPI), carga, segurança ou E2E de UI no repositório.

---

## 15. Infraestrutura, build e execução

### 15.1 `Dockerfile` (39 l)

Multi-stage `node:20-slim`: builder (`npm ci`, `COPY . .`, `npm run build`); runtime: `ENV PLAYWRIGHT_BROWSERS_PATH=/usr/src/app/ms-playwright`; `apt-get install wget gnupg && npx playwright install --with-deps chromium` (**Chromium na imagem por causa de uma dependência não usada**); `groupadd appgroup && useradd appuser`; `WORKDIR /usr/src/app`; `npm ci --only=production` (flag deprecada); `COPY --from=builder /usr/src/app/dist ./dist`; `COPY tsconfig.json ./`; `chown`; `USER appuser`; `EXPOSE 5000`; `CMD ["npm","run","start"]` → `node dist/src/main.js`.

### 15.2 `docker-compose.yml` (raiz) e `src/docker-compose.yml`

- Raiz (31 l): `version: '3.8'`; `postgres` (`postgres:latest`, porta 5432, volume `postgres-data`, `POSTGRES_USER root`, `POSTGRES_PASSWORD root123`, `POSTGRES_DB audience`); `app` (`build: .`, porta 5000, `environment: DATABASE_URL=postgresql://root:root123@postgres:5432/audience`, `depends_on: postgres`, volumes `.:/usr/src/app` e `/usr/src/app/node_modules`).
  - **Defeitos:** a app **não lê `DATABASE_URL`** (lê `DB_*`); mount `.:/usr/src/app` sobrescreve `dist/` da imagem; `depends_on` sem healthcheck; não há `.env` mapeado.
- `src/docker-compose.yml` (18 l): só `postgres` com as mesmas credenciais (é o que o README manda subir com `cd src && docker-compose up --build`).

### 15.3 Tooling

- `nest-cli.json`: `sourceRoot src`, `deleteOutDir true`, `assets ["modules/mail/templates/**/*"]`, `watchAssets true`.
- `tsconfig.json`: `module commonjs`, `target ES2021`, `declaration true`, `removeComments true`, `emitDecoratorMetadata`, `experimentalDecorators`, `allowSyntheticDefaultImports true`, `outDir ./dist`, `baseUrl ./`, `incremental`, `skipLibCheck true`; **`strictNullChecks: false`, `noImplicitAny: false`, `strictBindCallApply: false`, `forceConsistentCasingInFileNames: false`, `noFallthroughCasesInSwitch: false`**; sem `paths`; sem `esModuleInterop`.
- `.eslintrc.js`: `plugin:@typescript-eslint/recommended`; `plugin:prettier/recommended` **comentado**; `no-explicit-any: off`; `quotes single`, `quote-props consistent`, `space-before-function-paren never`, `space-before-blocks always`, `object-curly-spacing always`, `semi never`, `comma-dangle never`. `.prettierrc`: `singleQuote true`, `trailingComma all` — **contradiz** `semi: never`/`comma-dangle: never`.
- `.vscode/launch.json`: `node-terminal` com `npm start`.

### 15.4 Variáveis e `.env`

Ver §5. `ConfigModule` lê `.env` do `process.cwd()`; README manda criar `.env` "in the src directory" (incoerente).

### 15.5 Portas e artefatos

API em `:5000` (hardcoded), Swagger em `/swagger`, sem prefixo de versão de rota. Sem healthcheck (`/health`), sem readiness, sem métricas.

### 15.6 README × código (divergências)

| README | Código |
|---|---|
| `git clone https://github.com/pedrocezar/audience-management-api.git` (L26) | repo real `ez-doc-com/audience-management-api` |
| `.env` "in the src directory" (L45) | `ConfigModule.forRoot` sem `envFilePath` → lê `.env` do cwd; não há `.env` no repo |
| `cd src && docker-compose up --build` (L41-42) | `src/docker-compose.yml` só tem Postgres |
| `docker-compose up --build` na raiz (L120) | compose define `DATABASE_URL` que o código não lê (`DB_*`) |
| porta 5000 e `/swagger` (L113, L123, L125) | **confere** com `main.ts` |
| lista de env vars (L54-78) | faltam 14 vars usadas no código (§5) |

---

## 16. Achados, riscos e dívida técnica

> Esta seção separa a descrição factual (acima) de juízo de valor. Achados foram verificados no código; os marcados "(não verificável sem runtime)" dependem de execução com `node_modules`/banco.

### 16.1 Críticos (segurança / dados)

1. **Sem `ValidationPipe` global** (`main.ts`) → 48 DTOs com `class-validator` inertes; sem `whitelist`; mass assignment em todos os `Object.assign`/spread de `update` (cliente, correspondência, preposto, auto-orientação, tipo-*, equipe, configuração, etc.).
2. **`GlobalExceptionFilter` loga `headers` (Authorization) e `body` (senhas, tokens)** no arquivo e na tabela `log` (`metadata` jsonb).
3. **`/bucket/*` sem `@Roles` e sem autorização por objeto** — qualquer autenticado baixa/apaga qualquer key; `ACL: 'public-read'` em todo upload.
4. **Token de reset de senha em texto claro** (`password_reset_token`), filtro de expiração "Dummy check" errado (`LessThan(now+24h)`), **login não verifica `is_active`**, sem rate-limit.
5. **`GET /clientes/:id` para Role.CLIENTE devolve cliente errado** — `id` sobrescrito por `id: In(user.cliente_ids)` no `where` (`cliente.service.ts:134-140`, `163-169`).
6. **`POST /equipes/:id/membros` ignora o `:id`** e usa `equipe_id` do body (opcional no DTO).
7. **`GET /configuracao/default/:moduloId` sem `@Roles`**.
8. **Webhook `/waba/webhook` público sem validação de origem/HMAC** — injeção de mensagens, respostas, etiqueta, `⌛` e spam Discord.
9. **`preposto`: conflito índice único × regra por `interno`** — `uq_preposto_email_not_blank (email)` nunca removido (`alter.sql:188-190`; `:210` dropa nome do advogado) → e-mail interno/externo falha com 500; `uq_advogado_email_not_blank` (índice, `alter.sql:193-195`) também fica ativo — o `DROP CONSTRAINT` de `alter.sql:202` não remove índice.
10. **Endpoint external** `/external/diligencia/anexo`: token estático no body comparado com `!==` (sem tempo constante, sem rate-limit, sem escopo, `diligencia_id`/`usuario_id` do corpo).
11. **Credenciais e PII commitados**: `insert.sql` com hash de `Senha@123`, `docker-compose.yml` root/root123, `update-correspondente-cards.ts` ~187 CPFs/OABs reais, `update-cliente-identificadores.ts` CNPJs/razões/e-mails reais.
12. **`create.sql` quebra em base limpa** — `cliente_identificador_endereco` (`create.sql:689-708`) tem FK para `cliente_identificador`, tabela que só existe depois do rename `cliente_escritorio → cliente_identificador` (`alter.sql:102`) → `create.sql` falha em `create.sql:704` (`relation "cliente_identificador" does not exist`); as 10 colunas fiscais de `cliente_identificador` e `cliente.sem_retencao` só existem em `alter.sql:295-309`.

### 16.2 Altos (bugs funcionais comprovados no código)

13. `create` de diligência: `if (status_justificativa === 'cancelada')` em vez de `status === 'cancelada'` (`diligencia.service.ts:110`); `if (status !== null)` sempre verdadeiro (158) → criação sem `status` grava `undefined` e estoura NOT NULL do `diligencia_status`.
14. `data_conclusao` gravada como **string de locale** (`toLocaleString('en-US', {timeZone:'America/Sao_Paulo'})`, :820) em coluna timestamp.
15. `update` de diligência sem transação; `guidelines` reescrita mesmo quando o DTO omite; `anexos[].id` permite UPDATE de linha de outra diligência; `bulkEdit` chama `this.update` dentro de transação que não usa.
16. `bulkDelete` não exclui diligências (só desativa vínculos internos); `bulkEdit` ignora `cancelada`/`notificado` silenciosamente.
17. `findAll`/`findByHistory`: `parteContraria→parte_autora` e `parteRepresentada→parte_re` (invertido vs Swagger); `statusCounts` antes do filtro de status; `dataInicio/Fim` inválidos → `Error` → 500.
18. `GET /diligencia/financial-data` com `ParseIntPipe`/`ParseBoolPipe` **sem `optional`** → omitir `page/limit/groupByIdentificadorProprio/onlyCurrentMonth` devolve 400; filtro por `user.cliente_ids` sempre (staff vê vazio).
19. `findByHistory` sem `orderBy`; `findOne`/`findAll` não carregam `tipoDiligencia`/`usuarioResponsavel` (campos do DTO sempre undefined).
20. `numero_os` sem lock/unique (`generateNumeroOS` SELECT+insert); bulk soma +25 mágico; `getLastAddedNumeroOs` estoura com tabela vazia.
21. `correspondente.update` faz `TextUtils.capitalize(nome)` incondicional → PATCH sem nome = 500.
22. `cliente.update` sem transação (delete físico de endereços/contatos + reinserção); `create` sem unicidade de `chave`/`cpf_cnpj`; `remove` deixa sub-recursos ativos.
23. `cliente_identificador`: create compara igualdade exata (sobre o valor trimado); find usa `LOWER(TRIM())` → duplicatas por caixa; sem UNIQUE `(cliente_id, identificador)` no banco.
24. **`auto-orientacao.findMatch`** sem scoring e com 4 falhas (só instruções nunca casa; fallback genérico silencioso; `includes` literal; desempate por id mais novo); `update` sanitiza `template` mesmo ausente; `POST /match` devolve `{}`; o fluxo `handleAutomateGuidelines` não usa `match` nem template (só existência).
25. **WABA**: `statusTitle` do escalonamento sempre "Incompleto" (muta `msg.status` antes); `correspondente?.[0]` em `@OneToOne` (branch morto); parsers sim/não divergentes (includes vs igualdade exata); `last_action='orientacoes_nao'` nunca casa com resposta digitada; `WAITING_FOR_ORIENTACOES` inexistente na lista de bloqueio; `municipio` undefined no payload; `toISOString().slice` no HTML virtual (hora UTC); retry de texto é beco sem saída (`metadata.text` não consumido; classifica como CHECKIN); `handleRetryMessages` sem sleep; `saveWabaMessage` engole erro; `getContactId` confia em `sendpulse_contato` por pessoa sem checar telefone; `pessoa.waba_contact_id` write-once; `sendMessage` exige pessoaId; `sendInvalidChoiceMessage` volta status PENDING; `fullCleanupAndRetry` pode violar unique `(bot_id, telefone)`.
26. **WABA concorrência**: sem transação; dedupe de envio sem lock/unique (crons 30s/10min sobrepostos); fallbacks com dedupe global `metadata @> {"last_incoming_id"}`; `handleWebhook` responde antes de processar; escalonamento ignora quiet hours para virtuais; virtual decide janela pela 1ª diligência do grupo (sem minWindow); `alreadySelected` sempre `[]`.
27. **SendPulse**: recursão sem limite no toggle do 9º dígito; sem timeout; `applyWabaLimits` faz `GET /whatsapp/templates` a cada envio; `pessoa_id` interno é enviado ao provedor; contratos de falha divergentes (`result:false` vs throw); `syncLocalContact`/`getContact` mutam o remoto; `deleteContact` apaga local mesmo com falha remota.
28. **E-mail**: fila sem contador de tentativas/backoff (poison message a cada minuto); sem lock (duplicação); `send()` com objeto ignora fila; `renderTemplate` com `replace` sem `/g` para header/footer e `ReadFileSync` por e-mail; template diz "expira em 1 hora" hardcoded; header com URL de bucket de produção.
29. **`local`**: `unaccent()` usado sem `CREATE EXTENSION` → base nova quebra; `findMunicipioRegiaoByNomeMunicipioCaseInsensitive` não filtra `mr.ativo`; sem validação de UF/código IBGE; `findEstado` carrega todos os municípios (payload grande); `TribunalService.remove` hard delete; unicidade de tribunal só aplicacional (mensagem usa telefone bruto).
30. **`configuracao`**: `validarCompatibilidadeTipo` compara `character varying` do TypeORM com `'string'` do DTO → 400 garantido; `update` valida chave gerada e grava chave crua; `TOKENS[].exemplo` congelado no boot; `INCREMENTAL` órfão.
31. **`equipe`**: `findEquipeMembrosByTipoPessoa` sem filtro `ativo`; `findClienteBookmarkedMembrosByDiligenciaAndTipo` sem `bloqueado` e com join duplicado em Correspondente (membros repetidos, sem DISTINCT); `createEquipe` sem transação; `removeEquipe` hard delete; `equipe.pessoa_id` UNIQUE no DDL não declarado na entidade → 500 opaco; recursão latente dos mappers.
32. **`usuario`**: `create` devolve entidade com hash da senha; `update` muta o DTO; `findAll` aberto a qualquer autenticado (cliente lista todos); `findOneUsuarioBy` não seleciona `is_super_admin`; `Role.USER` como grupo de mapper no create.
33. **`auth`**: `Role.USER` viola o CHECK do banco → 500 em `register` com role `user`; `register` devolve JWT do usuário criado ao admin; `validateUser` não preenche `name`/`is_super_admin`; sem refresh/revogação; `toAuthResponseDto`/`toUserResponse` mortos.
34. **`bucket`**: `direct-download` cria S3 inline com `require('aws-sdk')`/`process.env`, sem tratar erro de stream nem sanitizar filename (header injection); upload sem limite de tamanho/tipo; `if (!file) throw new Error` → 500; presign de 7 dias; filename não aplicado ao link; `headObject` dobra latência.
35. **`diligencia-external`**: `addAnexoExternally` grava `link:''`/`chave:''` e `nome_bucket` sem prefixo → URL nunca persistida.
36. **`logging`**: transporte DB só `error`, sem retenção; muta objeto de metadata compartilhado; `stack` pode virar literal `'undefined'`; retry linear chamado de exponencial; `console.error` fora do winston.
37. **Filtros de faturamento (`faturamentoCliente` / `faturamentoIdentificadorProprio`)**: enviados juntos, os `AND`s são contraditórios (lista sempre vazia) e não há validação de exclusividade; o `LEFT JOIN` compara `ci.identificador = d.identificador_proprio` com igualdade exata (sem `LOWER/TRIM`) — identificador gravado com caixa diferente do valor da diligência não casa no filtro, embora o bulk-create valide com `LOWER(TRIM())`; `cliente_identificador` não tem UNIQUE `(cliente_id, identificador)` → duplicatas ativas multiplicam linhas da diligência no join (paginação/total inflados); `fiscal_cnpj`/`fiscal_cpf` com `IS NOT NULL` aceitam string vazia como 'preenchido'; `fiscal_sem_retencao`/`fiscal_retem_*` são ignorados pelo filtro.
38. **`createClienteIdentificador`**: sem transação (identificador e endereços em dois `save`; falha nos endereços deixa identificador sem endereços); `enderecos` vão ao repositório via spread sem validação em runtime (`ValidationPipe` ausente; `@ValidateNested`/`@Type` inertes) → campos NOT NULL ausentes → 500; `ClienteIdentificadorMapper` reusa `ClienteEnderecoMapper` via `as any` — no POST as relations `municipio`/`estado` não são carregadas (`municipio_nome`/`estado_nome`/`estado_uf` saem `undefined`) e `cliente_id` sai `undefined` (a entidade filha não tem `cliente_id`); não há rota de update/delete para endereços do identificador; `deleteClienteIdentificador` não desativa os endereços.

### 16.3 Médios / dívida técnica

39. `Role.USER` nunca usado em `@Roles`; `is_super_admin` nunca setado; permissões só por rota, sem ABAC/escopo fino.
40. `ClienteRequiredGuard` só checa `params.clienteId` — não `query`/`body`/`:id`.
41. Rotas de leitura abertas a qualquer autenticado em `usuario`, `cliente` (list/bookmarks/identificadores...), `tipo-audiencia`, `tipo-diligencia`, `locais`, `bucket`, `configuracao/default` — decisão implícita (matriz §6.11).
42. Contratos de resposta inconsistentes: entidade crua vs DTO com redação por grupo (`create` x `GET`); Swagger errado em `GET /clientes/:clienteId/contratos` (tipo de lista errado, "Listrar").
43. Código morto: `UpdateClienteEmailDto`, `findOneClienteBookmarkOrFail`, `ClienteMapper.toResponseList`, `excludeInternalFields`, `wabaService` injetado sem uso, `findOneBy` do advogado, `UpdateEquipeDto`, `findOneEquipeMembroOrFail`, `findByChave`, `findMunicipioByNome`, `updateNullEmails`, `findOneByEmail`, `findOneByCliente`, `toAuthResponseDto`, `AuthMapper.toUserResponse`, `CreatePessoaDto`, `deleteLocalContact`, `getTemplates`, `handlePendingResend` (cron comentado), ramos `else` inalcançáveis no `sendCheckIn`/`sendCheckInCorrespondente`, `DateTime` de `devicefarm`, DTOs de sendpulse não usados, `ejs` não usado, `playwright`/`mongoose` fantasmas. `test:processExcelFile` aponta para arquivo inexistente.
44. Duplicação: `findAll`/`findByHistory` (~150 linhas), `waba.service` 4.092 linhas com funções de 800/315/230 linhas, inúmeros blocos copy-paste (listas interativas ×3, checagens de invalid ×5, extração de externalId ×8, formatação de data ×3, telefone de suporte em 4 grafias, cores hardcoded ×9, `LIKE 'Audiência%'` ×4).
45. N+1: `validateExcelFile`/bulk (uma query por linha + `diligenciaService.create` com `findOne` de 8 relations); `updatePrepostos/updateAdvogados` em loop; `mail.sen` re-busca registro.
46. SQL: `${field}` interpolado em `TextUtils.addAccentInsensitiveCondition`; `REGEXP_REPLACE` sem índice nos scripts; `getStatusCounts` mexe em `expressionMap` interno do TypeORM; `distinctOn` sem orderBy.
47. DTOs com `@IsDecimal()` em campos `number` (`create-cliente-contrato.dto.ts`, `create-diligencia.dto.ts`); `@IsNotEmpty()` em numéricos; `enum` em `@Column({type:'varchar'})` inócuo; `length: '255'` string em `auto-orientacao`.
48. `tsconfig` sem strict; ESLint×Prettier contraditórios; código com `any`/`as any`/`@ts-ignore`.
49. Logs: `logging: true` do TypeORM em produção; logs de debug com corpos completos (PII) no WABA; ausência de correlação/requestId.
50. `Dockerfile` com Chromium inútil; `docker-compose` com `DATABASE_URL` não lido e bind mount que sobrescreve `dist/`; `npm ci --only=production` deprecado.
51. Zero testes; e2e quebrado; `npm test` sem arquivos.
52. `README` desatualizado (clone de terceiro, `.env`, compose).
53. Sem versionamento de schema (migrations): `create.sql` + `alter.sql` manuais, com dumps defasados em relação às entidades (`etiqueta`, `usuario_id`, `usuario_responsavel`, `local`, `data_inclusao` etc. ausentes dos scripts) e ordem de aplicação contraintuitiva.
54. `cliente.sem_retencao`, `cliente_identificador.fiscal_sem_retencao` e `fiscal_retem_iss/irpj/csll/pis/cofins` são write-only (só entidade/DTO/mapper; nenhum código lê); `ClienteIdentificadorEndereco` não declara `@Unique` apesar do UNIQUE `(cliente_identificador_id, estado_id, municipio_id)` do DDL, nem `onDelete`, e o `@OneToMany enderecos` de `ClienteIdentificador` não tem cascade; `cliente_identificador_endereco` não tem índice em `estado_id`/`municipio_id`.

---

## 17. Apêndices

### Apêndice A — Mapa de arquivos por módulo (contagem)

| Diretório `src/modules/<x>` | Arquivos `.ts` | Destaques |
|---|---|---|
| `advogado` | 8 | controller/service/module + 3 DTOs + entity + mapper |
| `auth` | 18 | controller/service/module + 6 DTOs + 3 guards + 3 decorators + enum + mapper + strategy |
| `auto-orientacao` | 9 | controller/service/module + 4 DTOs + entity + mapper |
| `bucket` | 6 | controller/service/module + 3 DTOs |
| `cliente` | 36 | controller/service/module + 18 DTOs + 8 entities + 7 mappers |
| `configuracao` | 10 | controller/service/module + decorator + 3 DTOs + entity + enum + mapper |
| `correspondente` | 11 | controller/service/module + 5 DTOs + 2 entities + mapper |
| `correspondente-feedback` | 8 | controller/service/module + 3 DTOs + entity + mapper |
| `diligencia` | 32 | 3 controllers + 2 services + 13 DTOs + 7 entities + enum + 5 mappers + module |
| `diligencia-bulk-create` | 6 | controller/service/module + dto + entity + exception |
| `equipe` | 14 | controller/service/module + 6 DTOs + 2 entities + 2 mappers |
| `integrations/sendpulse` | 10 | service/module + 5 DTOs + 2 entities + enum |
| `local` | 21 | 2 controllers + 2 services + module + 11 DTOs + 4 entities + mapper |
| `logging` | 3 | module + entity + transport |
| `mail` | 4 (+3 html) | module + service + dto + entity + templates |
| `pessoa` | 9 | service/module + 3 DTOs + 2 entities + enum + mapper |
| `preposto` | 8 | controller/service/module + 3 DTOs + entity + mapper |
| `tipo-audiencia` | 8 | controller/service/module + 3 DTOs + entity + mapper |
| `tipo-diligencia` | 13 | controller/service/module + 6 DTOs + 2 entities + 2 mappers |
| `usuario` | 8 | controller/service/module + 3 DTOs + entity + mapper |
| `waba` | 10 | controller/service/module + dto + 3 entities + 3 enums |

(Fora dos módulos: `main.ts`, `app.module.ts`, `config/logger.config.ts`, `filters/http-exception.filter.ts`, `utils/` ×7, `src/docker-compose.yml`.)

### Apêndice B — Glossário de domínio

| Termo | Significado no código |
|---|---|
| **Diligência** | ordem de serviço jurídica (audiência, protocolo, cópia etc.) que o cliente contrata e um correspondente/advogado/preposto executa |
| **Correspondente** | advogado autônomo que atende por comarca, com equipe própria e cartões de avaliação (amarelo/vermelho) |
| **Preposto** | representante da parte na audiência; `interno` (da EzDoc) ou externo |
| **Advogado** | advogado vinculado à diligência; `interno` ou externo |
| **Gestor/Operador** | usuário interno EzDoc (`role=operador`) |
| **Identificador próprio** | código interno do cliente usado para faturar/trackear (`cliente_identificador`) |
| **Bookmark** | marcação de uma pessoa (advogado/preposto) como favorita ou bloqueada para um cliente |
| **Equipe** | conjunto de membros (advogados/prepostos) sob um dono (`pessoa`), com flags `is_virtual`/`is_presencial` |
| **Comarca** | string `"UF - NomeMunicipio[- NomeRegiao]"` ligada ao correspondente |
| **Check-in** | confirmação por WhatsApp de que o participante comparecerá à audiência |
| **WABA** | WhatsApp Business API via SendPulse |
| **OS** | `numero_os` da diligência (YYMM+7 dígitos) |
| **Auto-orientação** | template de orientações (guidelines) por cliente com keywords de parte ré/instruções |
| **Configuração** | parâmetro chave/valor do sistema, com tokens de data dinâmicos e vínculo a coluna de entidade |

### Apêndice C — Endpoints por perfil (resumo de acesso)

- **Públicos (sem JWT)**: `POST /auth/login`, `POST /auth/request-password-change`, `POST /auth/reset-password`, `POST /waba/webhook` (`@Public()`), `POST /external/diligencia/anexo` (token estático).
- **Qualquer autenticado (sem `@Roles`, papel `cliente`/`user` incluídos)**: `GET /clientes`, `GET /clientes/:id`, `GET /clientes/:clienteId/contratos[/:id]`, `GET/POST/... /clientes/:clienteId/bookmarks`, `POST/GET /clientes/:clienteId/identificadores`, `GET /diligencia`, `GET /diligencia/:id`, `GET /diligencia/painel`, `GET /diligencia/history`, `GET /usuarios`, `GET /tipo-audiencia...`, `GET /tipos-diligencia...`, `GET /locais/...`, `GET/POST/DELETE /bucket/*`, `GET /configuracao/default/:moduloId`.
- **CLIENTE com filtro por `cliente_ids`**: todas as consultas de `diligencia`, `clientes`, `financial-data`; criação de diligência com `cliente_id` forçado se omitido.
- **ADMIN/OPERADOR**: quase todo o CRUD operacional (advogados, prepostos, correspondentes, equipes, locais regiões, tribunais, auto-orientações, feedbacks, contratos, bulk).
- **ADMIN apenas**: usuários, configurações, anexo-categoria (write), tipo-audiencia/tipo-diligencia (write), `DELETE /clientes/identificadores/:id`, delete de mestres, cancelamento de diligência.

### Apêndice D — Chaves estrangeiras sem enforcement (resumo)

`diligencia.usuario_id`, `diligencia.usuario_responsavel`, `diligencia.etiqueta` etc. não têm FK no SQL; `anexo.anexo_categoria_id`; `anexo.usuario_id`; `cliente_identificador.cliente_id` (tem FK `fk_cliente_escritorio_cliente`, criada em `create.sql:282`, mantida após o rename); `auto_orientacao.cliente_id` tem FK; `correspondente_comarca.correspondente_id` FK; `correspondente_feedback.*` FK; `waba_*` FK; `equipe.pessoa_id` FK (UNIQUE); `equipe_membro` FK; `cliente_contrato` FK; `cliente_bookmark` FKs.

### Apêndice E — Histórico de revisões deste documento

| Versão | Data | Commit analisado | O que mudou |
|---|---|---|---|
| 1 | 2026-12-16 | `4879587` | Análise inicial |
| 2 | 2026-12-19 | `5a827c4` | Revisão após `git pull` (PRs #235–#238): dados fiscais e endereços do `cliente_identificador` (nova tabela `cliente_identificador_endereco`, 44 tabelas), filtros `faturamentoCliente`/`faturamentoIdentificadorProprio` em `findAll`/`findByHistory` (24 params), flags `cliente.sem_retencao` e `cliente_identificador.fiscal_sem_retencao`, `DELETE /clientes/identificadores/:id` restrito a ADMIN; contagens, árvore, inventário de rotas, schema (§9), achados (§16) e apêndices atualizados |

*Fim do documento.*
