# Documentação do Banco de Dados — EzDoc `audience`

> **Servidor:** PostgreSQL 16.16 — `192.168.0.3:5432`  
> **Banco / schema:** `audience` / `public` — usuário `root`  
> **Capturado em:** 2026-12-19 13:23:12 UTC (10:23 -03) — leitura estática do catálogo (`pg_catalog`/`information_schema`); nenhum DDL/DML executado  
> **Contagens de linhas:** `count(*)` exato por tabela no momento da captura  
> **Diagrama ER interativo (HTML):** `diagrama-er.html` (mesma pasta — gerado da mesma captura)  
> **Análise estrutural do código:** `analise-estrutural-audience-management-api.md` (commit `5a827c4`)

> ⚠️ **Banco atrás do código:** este banco foi restaurado do dump STAGING de 2026-12-16 14:11 e **não contém** as mudanças das PRs #235–#238 (commit `5a827c4`): 10 colunas fiscais em `cliente_identificador`, `cliente.sem_retencao` e a tabela `cliente_identificador_endereco`. DDL sugerido e checklist em **§8**.

## Sumário

1. [Resumo executivo](#1-resumo-executivo)
2. [Tabelas por domínio](#2-tabelas-por-domínio)
3. [Relacionamentos (FKs)](#3-relacionamentos-fks)
4. [Diagrama ER em texto](#4-diagrama-er-em-texto)
5. [Dicionário de tabelas](#5-dicionário-de-tabelas)
6. [Índices e constraints](#6-índices-e-constraints)
7. [Sequences, triggers, funções e extensões](#7-sequences-triggers-funções-e-extensões)
8. [Pendências de migration — banco × código (`5a827c4`)](#8-pendências-de-migration--banco--código-5a827c4)
9. [Como regenerar](#9-como-regenerar)

---

## 1. Resumo executivo

| Métrica | Valor |
|---|---:|
| Tabelas em `public` | 43 |
| Colunas | 375 |
| Chaves primárias (PKs) | 43 |
| Relacionamentos (FKs) | 51 |
| Constraints UNIQUE | 20 |
| Constraints CHECK | 1 |
| Índices (total) | 112 |
| ↳ de PK / únicos (não-PK) / não-únicos | 43 / 26 / 43 |
| Sequences | 37 |
| Triggers | 2 |
| Views / Enums nativos / Partições | 0 / 0 / 0 |
| Extensões instaladas | plpgsql 1.0, unaccent 1.1, uuid-ossp 1.1 |
| Total de linhas (soma das 43 tabelas) | 446.771 |
| Maior tabela | `log` (243.378 linhas) |

**Composição das tabelas:** 43 tabelas = 41 com entidade `@Entity` no código atual + 2 tabelas de junção sem classe própria (`usuario_cliente`, `tipo_diligencia_categoria_tipo`). A 42ª entidade do commit `5a827c4` (`cliente_identificador_endereco`) **ainda não existe** no banco (ver §8).

**Notas de topo do schema:**

- Não há `COMMENT ON TABLE/COLUMN` em nenhum objeto (a coluna "Notas" do dicionário só traz anotações derivadas de chaves/constraints).
- Sem views, sem enums nativos (`CREATE TYPE`), sem particionamento, sem extensões além de `plpgsql`, `unaccent` e `uuid-ossp`.
- As extensões `unaccent` e `uuid-ossp` estão instaladas no schema `public`.
- Apenas 2 triggers (ambos `BEFORE UPDATE` chamando `update_updated_at_column()`): `usuario` e `usuario_cliente`; as demais tabelas dependem do `UpdateDateColumn` do TypeORM / `DEFAULT CURRENT_TIMESTAMP`.
- Existe 1 coluna `timestamptz` isolada: `diligencia.data_inclusao` (`timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP`); todo o restante usa `timestamp without time zone`.
- A tabela `diligencia` tem `UNIQUE (numero_os)` (`unique_os`) no banco — restrição que os scripts SQL do repositório não declaram.
- Há 7 índices parciais (com `WHERE`): 5 de unicidade (e-mail/CNPJ, incluindo as versões por `interno` de advogado e preposto), 1 de configuração ativa e 1 de diligências abertas (ver §6).

**Maiores tabelas por linhas:**

| Tabela | Linhas | Colunas |
|---|---:|---:|
| `log` | 243.378 | 10 |
| `diligencia_status` | 54.492 | 6 |
| `diligencia_preposto` | 31.772 | 3 |
| `anexo` | 29.663 | 15 |
| `diligencia_comentario` | 28.273 | 4 |
| `diligencia_advogado` | 18.821 | 3 |
| `diligencia` | 14.355 | 35 |
| `correspondente_comarca` | 6.013 | 5 |
| `pessoa` | 5.601 | 6 |
| `municipio` | 5.570 | 12 |
| `preposto` | 2.356 | 10 |
| `advogado` | 1.707 | 10 |

---

## 2. Tabelas por domínio

Os mesmos agrupamentos usados no diagrama ER HTML (`clusters`).

### Sistema & Acesso

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `usuario` | 222 | 13 | Usuários da API (`admin`, `operador`, `cliente`) — e-mail único, senha bcrypt, flags de troca de senha; CHECK `chk_usuario_role`. |
| `usuario_cliente` | 190 | 6 | Junção N:N `usuario` ↔ `cliente` — UNIQUE `(usuario_id, cliente_id)`; trigger de `updated_at`. |
| `configuracao_sistema` | 0 | 12 | Configuração dinâmica chave/valor por módulo (`geral`, `diligencia`, `financeiro`, `usuario`). |
| `log` | 243.378 | 10 | Logs nível `error` persistidos pelo `DatabaseTransport` (Winston); PK uuid com `uuid_generate_v4()`. |
| `email_queue` | 0 | 9 | Fila de e-mails transacionais drenada pelo cron `MailService.processQueue`. |
| **Total** | **243.790** | - | 5 tabela(s) |

### Cliente

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `cliente` | 148 | 20 | Clientes/escritórios contratantes + flags de faturamento e retenção tributária. |
| `cliente_email` | 413 | 5 | E-mails cadastrados do cliente (soft delete via `ativo`). |
| `cliente_endereco` | 0 | 11 | Endereços do cliente (`estado`/`municipio`) — UNIQUE `(cliente_id, estado_id, municipio_id)`. |
| `cliente_contato_pessoa` | 0 | 7 | Contatos do cliente (nome, cargo, telefone) — UNIQUE `(cliente_id, telefone)`. |
| `cliente_contrato` | 1.160 | 7 | Preço por tipo de diligência para o cliente (`price` numeric(15,2)) — UNIQUE `(cliente_id, tipo_diligencia_id)`. |
| `cliente_bookmark` | 3 | 10 | Favorito/bloqueado de uma pessoa para um cliente — UNIQUE `(cliente_id, pessoa_id)`; FK `diligencia_id` ON DELETE SET NULL. |
| `cliente_identificador` | 209 | 7 | Identificadores de faturamento do cliente (`identificador`, `email_notificacao` jsonb, `ativo`); a sequence ainda se chama `cliente_escritorio_id_seq` (rename em `alter.sql:102`). |
| `auto_orientacao` | 4 | 7 | Templates de orientação automática (guidelines) por cliente com keywords. |
| `correspondente_feedback` | 0 | 9 | Avaliações de correspondentes (`nota` 1..5, `feedback`). |
| **Total** | **1.937** | - | 9 tabela(s) |

### Catálogos

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `tipos_diligencia` | 22 | 5 | Catálogo de tipos de diligência (código, descrição, ordem `sort_number`). |
| `tipo_diligencia_categoria` | 6 | 5 | Categorias de tipos de diligência. |
| `tipo_diligencia_categoria_tipo` | 48 | 4 | Junção N:N `tipo_diligencia_categoria` ↔ `tipos_diligencia` — PK composta, FKs ON DELETE CASCADE. |
| `tipo_audiencia` | 5 | 5 | Tipos de audiência — `nome` único. |
| `anexo_categoria` | 9 | 9 | Categorias de anexo — `codigo` único; flags `is_private`, `is_read_only`, `pdf_only`. |
| **Total** | **90** | - | 5 tabela(s) |

### Diligência (núcleo)

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `diligencia` | 14.355 | 35 | Núcleo — ordens de serviço/diligências (35 colunas); `numero_os` UNIQUE (`unique_os`). |
| `diligencia_status` | 54.492 | 6 | Histórico de mudanças de status da diligência (`status`, `usuario_id`, `justificativa`). |
| `diligencia_comentario` | 28.273 | 4 | Comentários da diligência (texto; soft delete via `ativo`). |
| `anexo` | 29.663 | 15 | Metadados de anexos (arquivo no bucket S3); `anexo_categoria_id` e `usuario_id` sem FK. |
| `diligencia_advogado` | 18.821 | 3 | Junção N:N `diligencia` ↔ `advogado` — PK composta + `ativo`. |
| `diligencia_preposto` | 31.772 | 3 | Junção N:N `diligencia` ↔ `preposto` — PK composta + `ativo`. |
| `diligencia_bulk_config` | 1 | 3 | Configuração da importação em massa (`max_rows`, `columns` jsonb). |
| **Total** | **177.377** | - | 7 tabela(s) |

### Rede executora (Pessoa)

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `pessoa` | 5.601 | 6 | Identidade base da rede executora (advogado/preposto/correspondente). |
| `tipo_pessoa` | 3 | 4 | Tipos de pessoa (`ADVOGADO`, `CORRESPONDENTE`, `PREPOSTO`) — `codigo` único. |
| `advogado` | 1.707 | 10 | Advogados (externos/internos) — 1:1 com `pessoa` (`uq_advogado_pessoa`). |
| `preposto` | 2.356 | 10 | Prepostos (externos/internos) — 1:1 com `pessoa` (`uq_preposto_pessoa`). |
| `correspondente` | 1.538 | 18 | Correspondentes por comarca — 1:1 com `pessoa` (`uq_correspondente_pessoa`); cartões amarelo/vermelho. |
| `correspondente_comarca` | 6.013 | 5 | Comarcas atendidas pelo correspondente (string) + coluna `selo` (só no banco). |
| `equipe` | 153 | 2 | Equipe (dona: `pessoa`) — `pessoa_id` único. |
| `equipe_membro` | 507 | 5 | Membros da equipe (virtual/presencial) — UNIQUE `(equipe_id, pessoa_id)`; FK `equipe_id` ON DELETE CASCADE. |
| **Total** | **17.878** | - | 8 tabela(s) |

### WABA / SendPulse

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `waba_config` | 0 | 13 | Configuração global WABA/check-in (janelas, quiet hours, números de teste). |
| `waba_message` | 0 | 13 | Mensagens WhatsApp (check-in/notificação) + estado de retry. |
| `waba_checkin` | 0 | 8 | Check-ins de audiência (resposta do destinatário); `created_at`/`updated_at` existem só no banco. |
| `sendpulse_contato` | 0 | 14 | Espelho local dos contatos SendPulse — UNIQUE `(bot_id, sendpulse_id, pessoa_id)` e `(bot_id, telefone)`. |
| `sendpulse_contato_status` | 5 | 4 | Status de contato SendPulse (0..4) — seed de 5 linhas. |
| **Total** | **5** | - | 5 tabela(s) |

### Localização

| Tabela | Linhas | Colunas | Descrição |
|---|---:|---:|---|
| `estado` | 27 | 8 | Estados (UF): `uf` char(2) único, `codigo_uf` único, região, latitude/longitude. |
| `municipio` | 5.570 | 12 | Municípios: `codigo_ibge` único, DDD, fuso, geo, população. |
| `municipio_regiao` | 5 | 6 | Regiões do município (`municipio_id`). |
| `tribunal_municipio` | 92 | 7 | Tribunais por município (descrição, telefone, e-mail). |
| **Total** | **5.694** | - | 4 tabela(s) |

---

## 3. Relacionamentos (FKs)

As 51 chaves estrangeiras declaradas no banco (`pg_constraint`, `contype='f'`):

| # | Origem | Coluna(s) | → Destino | Coluna(s) | ON UPDATE | ON DELETE | Constraint |
|---:|---|---|---|---|---|---|---|
| 1 | `advogado` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_advogado_pessoa` |
| 2 | `anexo` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_anexo_diligencia` |
| 3 | `auto_orientacao` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_auto_orientacao_cliente` |
| 4 | `cliente_bookmark` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_bookmark_cliente` |
| 5 | `cliente_bookmark` | `diligencia_id` | `diligencia` | `id` | NO ACTION | SET NULL | `fk_cliente_bookmark_diligencia` |
| 6 | `cliente_bookmark` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_cliente_bookmark_pessoa` |
| 7 | `cliente_bookmark` | `usuario_id` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_cliente_bookmark_usuario` |
| 8 | `cliente_contato_pessoa` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_contato_pessoa_cliente` |
| 9 | `cliente_contrato` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_contrato_cliente` |
| 10 | `cliente_contrato` | `tipo_diligencia_id` | `tipos_diligencia` | `id` | NO ACTION | NO ACTION | `fk_cliente_contrato_tipos_diligencia` |
| 11 | `cliente_email` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_email_cliente` |
| 12 | `cliente_endereco` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_endereco_cliente` |
| 13 | `cliente_endereco` | `estado_id` | `estado` | `id` | NO ACTION | NO ACTION | `fk_cliente_endereco_estado` |
| 14 | `cliente_endereco` | `municipio_id` | `municipio` | `id` | NO ACTION | NO ACTION | `fk_cliente_endereco_municipio` |
| 15 | `cliente_identificador` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente_escritorio_cliente` |
| 16 | `correspondente` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_correspondente_pessoa` |
| 17 | `correspondente_comarca` | `correspondente_id` | `correspondente` | `id` | NO ACTION | NO ACTION | `fk_correspondente_comarca_correspondente` |
| 18 | `correspondente_feedback` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_cliente` |
| 19 | `correspondente_feedback` | `correspondente_id` | `correspondente` | `id` | NO ACTION | NO ACTION | `fk_correspondente` |
| 20 | `correspondente_feedback` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia` |
| 21 | `correspondente_feedback` | `usuario_id` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_usuario` |
| 22 | `diligencia` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_diligencia_cliente` |
| 23 | `diligencia` | `correspondente_id` | `correspondente` | `id` | NO ACTION | NO ACTION | `fk_diligencia_correspondente` |
| 24 | `diligencia` | `tipo_diligencia_id` | `tipos_diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_tipo` |
| 25 | `diligencia` | `tipo_audiencia_id` | `tipo_audiencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_tipo_audiencia` |
| 26 | `diligencia` | `usuario_id` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_diligencia_usuario` |
| 27 | `diligencia` | `usuario_responsavel` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_diligencia_usuario_responsavel` |
| 28 | `diligencia_advogado` | `advogado_id` | `advogado` | `id` | NO ACTION | NO ACTION | `fk_diligencia_advogado_advogado` |
| 29 | `diligencia_advogado` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_advogado_diligencia` |
| 30 | `diligencia_comentario` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_comentario` |
| 31 | `diligencia_preposto` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_preposto_diligencia` |
| 32 | `diligencia_preposto` | `preposto_id` | `preposto` | `id` | NO ACTION | NO ACTION | `fk_diligencia_preposto_preposto` |
| 33 | `diligencia_status` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_diligencia_status` |
| 34 | `diligencia_status` | `usuario_id` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_diligencia_status_usuario` |
| 35 | `equipe` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_equipe_pessoa` |
| 36 | `equipe_membro` | `equipe_id` | `equipe` | `id` | NO ACTION | CASCADE | `fk_equipe_membro_equipe` |
| 37 | `equipe_membro` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_equipe_membro_pessoa` |
| 38 | `municipio` | `estado_id` | `estado` | `id` | NO ACTION | NO ACTION | `fk_municipio_estado` |
| 39 | `municipio_regiao` | `municipio_id` | `municipio` | `id` | NO ACTION | NO ACTION | `fk_municipio_regiao_municipio` |
| 40 | `pessoa` | `tipo_pessoa_id` | `tipo_pessoa` | `id` | NO ACTION | NO ACTION | `fk_pessoa_tipo_pessoa` |
| 41 | `preposto` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_preposto_pessoa` |
| 42 | `sendpulse_contato` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_sendpulse_contato_pessoa` |
| 43 | `sendpulse_contato` | `status_id` | `sendpulse_contato_status` | `id` | NO ACTION | NO ACTION | `fk_sendpulse_contato_status` |
| 44 | `tipo_diligencia_categoria_tipo` | `categoria_id` | `tipo_diligencia_categoria` | `id` | NO ACTION | CASCADE | `fk_categoria` |
| 45 | `tipo_diligencia_categoria_tipo` | `tipo_diligencia_id` | `tipos_diligencia` | `id` | NO ACTION | CASCADE | `fk_tipo_diligencia` |
| 46 | `tribunal_municipio` | `municipio_id` | `municipio` | `id` | NO ACTION | NO ACTION | `fk_tribunal_municipio_municipio` |
| 47 | `usuario_cliente` | `cliente_id` | `cliente` | `id` | NO ACTION | NO ACTION | `fk_usuario_cliente_cliente` |
| 48 | `usuario_cliente` | `usuario_id` | `usuario` | `id` | NO ACTION | NO ACTION | `fk_usuario_cliente_usuario` |
| 49 | `waba_checkin` | `diligencia_id` | `diligencia` | `id` | NO ACTION | NO ACTION | `fk_waba_checkin_diligencia` |
| 50 | `waba_checkin` | `waba_message_id` | `waba_message` | `id` | NO ACTION | NO ACTION | `fk_waba_checkin_message` |
| 51 | `waba_message` | `pessoa_id` | `pessoa` | `id` | NO ACTION | NO ACTION | `fk_waba_message_pessoa` |

Regras de exclusão em uso: CASCADE × 3, NO ACTION × 47, SET NULL × 1.

**FKs recebidas (quem referencia cada tabela):**

- **advogado** (1): `diligencia_advogado.advogado_id`
- **cliente** (10): `auto_orientacao.cliente_id`, `cliente_bookmark.cliente_id`, `cliente_contato_pessoa.cliente_id`, `cliente_contrato.cliente_id`, `cliente_email.cliente_id`, `cliente_endereco.cliente_id`, `cliente_identificador.cliente_id`, `correspondente_feedback.cliente_id`, `diligencia.cliente_id`, `usuario_cliente.cliente_id`
- **correspondente** (3): `correspondente_comarca.correspondente_id`, `correspondente_feedback.correspondente_id`, `diligencia.correspondente_id`
- **diligencia** (8): `anexo.diligencia_id`, `cliente_bookmark.diligencia_id`, `correspondente_feedback.diligencia_id`, `diligencia_advogado.diligencia_id`, `diligencia_comentario.diligencia_id`, `diligencia_preposto.diligencia_id`, `diligencia_status.diligencia_id`, `waba_checkin.diligencia_id`
- **equipe** (1): `equipe_membro.equipe_id`
- **estado** (2): `cliente_endereco.estado_id`, `municipio.estado_id`
- **municipio** (3): `cliente_endereco.municipio_id`, `municipio_regiao.municipio_id`, `tribunal_municipio.municipio_id`
- **pessoa** (8): `advogado.pessoa_id`, `cliente_bookmark.pessoa_id`, `correspondente.pessoa_id`, `equipe.pessoa_id`, `equipe_membro.pessoa_id`, `preposto.pessoa_id`, `sendpulse_contato.pessoa_id`, `waba_message.pessoa_id`
- **preposto** (1): `diligencia_preposto.preposto_id`
- **sendpulse_contato_status** (1): `sendpulse_contato.status_id`
- **tipo_audiencia** (1): `diligencia.tipo_audiencia_id`
- **tipo_diligencia_categoria** (1): `tipo_diligencia_categoria_tipo.categoria_id`
- **tipo_pessoa** (1): `pessoa.tipo_pessoa_id`
- **tipos_diligencia** (3): `cliente_contrato.tipo_diligencia_id`, `diligencia.tipo_diligencia_id`, `tipo_diligencia_categoria_tipo.tipo_diligencia_id`
- **usuario** (6): `cliente_bookmark.usuario_id`, `correspondente_feedback.usuario_id`, `diligencia.usuario_id`, `diligencia.usuario_responsavel`, `diligencia_status.usuario_id`, `usuario_cliente.usuario_id`
- **waba_message** (1): `waba_checkin.waba_message_id`

---

## 4. Diagrama ER em texto

### 4.1 Mermaid (relações derivadas das FKs reais)

```mermaid
erDiagram
  advogado ||--o{ diligencia_advogado : "advogado_id"
  cliente ||--o{ auto_orientacao : "cliente_id"
  cliente ||--o{ cliente_bookmark : "cliente_id"
  cliente ||--o{ cliente_contato_pessoa : "cliente_id"
  cliente ||--o{ cliente_contrato : "cliente_id"
  cliente ||--o{ cliente_email : "cliente_id"
  cliente ||--o{ cliente_endereco : "cliente_id"
  cliente ||--o{ cliente_identificador : "cliente_id"
  cliente ||--o{ correspondente_feedback : "cliente_id"
  cliente ||--o{ diligencia : "cliente_id"
  cliente ||--o{ usuario_cliente : "cliente_id"
  correspondente ||--o{ correspondente_comarca : "correspondente_id"
  correspondente ||--o{ correspondente_feedback : "correspondente_id"
  correspondente ||--o{ diligencia : "correspondente_id"
  diligencia ||--o{ anexo : "diligencia_id"
  diligencia ||--o{ cliente_bookmark : "diligencia_id"
  diligencia ||--o{ correspondente_feedback : "diligencia_id"
  diligencia ||--o{ diligencia_advogado : "diligencia_id"
  diligencia ||--o{ diligencia_comentario : "diligencia_id"
  diligencia ||--o{ diligencia_preposto : "diligencia_id"
  diligencia ||--o{ diligencia_status : "diligencia_id"
  diligencia ||--o{ waba_checkin : "diligencia_id"
  equipe ||--o{ equipe_membro : "equipe_id"
  estado ||--o{ cliente_endereco : "estado_id"
  estado ||--o{ municipio : "estado_id"
  municipio ||--o{ cliente_endereco : "municipio_id"
  municipio ||--o{ municipio_regiao : "municipio_id"
  municipio ||--o{ tribunal_municipio : "municipio_id"
  pessoa ||--|| advogado : "pessoa_id"
  pessoa ||--o{ cliente_bookmark : "pessoa_id"
  pessoa ||--|| correspondente : "pessoa_id"
  pessoa ||--|| equipe : "pessoa_id"
  pessoa ||--o{ equipe_membro : "pessoa_id"
  pessoa ||--|| preposto : "pessoa_id"
  pessoa ||--o{ sendpulse_contato : "pessoa_id"
  pessoa ||--o{ waba_message : "pessoa_id"
  preposto ||--o{ diligencia_preposto : "preposto_id"
  sendpulse_contato_status ||--o{ sendpulse_contato : "status_id"
  tipo_audiencia ||--o{ diligencia : "tipo_audiencia_id"
  tipo_diligencia_categoria ||--o{ tipo_diligencia_categoria_tipo : "categoria_id"
  tipo_pessoa ||--o{ pessoa : "tipo_pessoa_id"
  tipos_diligencia ||--o{ cliente_contrato : "tipo_diligencia_id"
  tipos_diligencia ||--o{ diligencia : "tipo_diligencia_id"
  tipos_diligencia ||--o{ tipo_diligencia_categoria_tipo : "tipo_diligencia_id"
  usuario ||--o{ cliente_bookmark : "usuario_id"
  usuario ||--o{ correspondente_feedback : "usuario_id"
  usuario ||--o{ diligencia : "usuario_id"
  usuario ||--o{ diligencia : "usuario_responsavel"
  usuario ||--o{ diligencia_status : "usuario_id"
  usuario ||--o{ usuario_cliente : "usuario_id"
  waba_message ||--o{ waba_checkin : "waba_message_id"
```

### 4.2 Diagrama de domínios (texto)

```
USUARIO 1──N usuario_cliente N──1 CLIENTE

CLIENTE
 ├─ 1──N cliente_email
 ├─ 1──N cliente_endereco ──N──1 estado, municipio
 ├─ 1──N cliente_contato_pessoa
 ├─ 1──N cliente_contrato ──N──1 tipos_diligencia
 ├─ 1──N cliente_identificador
 ├─ 1──N cliente_bookmark ──N──1 pessoa, diligencia, usuario
 ├─ 1──N auto_orientacao
 ├─ 1──N correspondente_feedback ──N──1 correspondente, diligencia, usuario
 └─ 1──N diligencia

DILIGENCIA
 ├─ 1──N anexo  (anexo_categoria_id e usuario_id sem FK)
 ├─ 1──N diligencia_comentario
 ├─ 1──N diligencia_status ──N──1 usuario
 ├─ 1──N diligencia_advogado N──1 advogado
 ├─ 1──N diligencia_preposto N──1 preposto
 ├─ N──1 cliente, correspondente, tipos_diligencia, tipo_audiencia
 ├─ N──1 usuario (usuario_id) e usuario_responsavel
 ├─ 1──N cliente_bookmark (diligencia_id, ON DELETE SET NULL)
 ├─ 1──N correspondente_feedback
 └─ 1──N waba_checkin ──1──1 waba_message ──N──1 pessoa

PESSOA (tipo_pessoa: ADVOGADO | CORRESPONDENTE | PREPOSTO)
 ├─ 1──1 advogado
 ├─ 1──1 preposto
 ├─ 1──1 correspondente ──1──N correspondente_comarca
 ├─ 1──N equipe (dona) ──1──N equipe_membro ──N──1 pessoa
 ├─ 1──N sendpulse_contato ──N──1 sendpulse_contato_status
 └─ 1──N waba_message

ESTADO 1──N MUNICIPIO ──1──N municipio_regiao
MUNICIPIO 1──N tribunal_municipio
TIPOS_DILIGENCIA N──N tipo_diligencia_categoria (via tipo_diligencia_categoria_tipo)
```

---

## 5. Dicionário de tabelas

Cada tabela traz: contagem de linhas, colunas na ordem física (`attnum`), índices e constraints. `Default` é o `pg_get_expr` exato; `nextval(...)` indica coluna `serial`/sequence.
Chaves: **PK** · **FK → tabela.coluna** · **UNIQUE** / **UNIQUE (parcial)** (índice único parcial) · **CHECK**.

### Domínio Sistema & Acesso

#### `usuario` — 222 linha(s) · 13 colunas

> Usuários da API (`admin`, `operador`, `cliente`) — e-mail único, senha bcrypt, flags de troca de senha; CHECK `chk_usuario_role`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `uuid` | não | `gen_random_uuid()` | PK |
| 2 | `email` | `character varying(255)` | não | — | UNIQUE |
| 3 | `password` | `character varying(255)` | não | — | — |
| 4 | `name` | `character varying(255)` | não | — | — |
| 5 | `role` | `character varying(50)` | não | — | CHECK `chk_usuario_role` |
| 6 | `is_active` | `boolean` | sim | `true` | — |
| 7 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 8 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `is_super_admin` | `boolean` | sim | `false` | — |
| 10 | `last_password_change` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 11 | `must_change_password` | `boolean` | sim | `false` | — |
| 12 | `password_reset_token` | `character varying(255)` | sim | — | — |
| 13 | `password_reset_expires` | `timestamp without time zone` | sim | — | — |

- **PK:** `id`
- **UNIQUE:** `uk_usuario_email` (email)
- **CHECK:** `chk_usuario_role`: `CHECK (((role)::text = ANY (ARRAY[('operador'::character varying)::text, ('admin'::character varying)::text, ('cliente'::character varying)::text])))`
- **Referenciada por:** `cliente_bookmark.usuario_id`, `correspondente_feedback.usuario_id`, `diligencia.usuario_id`, `diligencia.usuario_responsavel`, `diligencia_status.usuario_id`, `usuario_cliente.usuario_id`
- **Índices:** `uk_usuario_email`

#### `usuario_cliente` — 190 linha(s) · 6 colunas

> Junção N:N `usuario` ↔ `cliente` — UNIQUE `(usuario_id, cliente_id)`; trigger de `updated_at`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('usuario_cliente_id_seq'::regclass)` | PK |
| 2 | `usuario_id` | `uuid` | não | — | FK → `usuario.id` |
| 3 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **UNIQUE:** `uk_usuario_cliente` (usuario_id, cliente_id)
- **Referenciada por:** —
- **Índices:** `uk_usuario_cliente`

#### `configuracao_sistema` — 0 linha(s) · 12 colunas

> Configuração dinâmica chave/valor por módulo (`geral`, `diligencia`, `financeiro`, `usuario`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('configuracao_sistema_id_seq'::regclass)` | PK |
| 2 | `chave` | `character varying(255)` | não | — | UNIQUE (parcial) |
| 3 | `valor` | `text` | não | — | — |
| 4 | `descricao` | `text` | sim | — | — |
| 5 | `tipo_dado` | `character varying(50)` | sim | `'string'::character varying` | — |
| 6 | `modulo` | `character varying(100)` | sim | `'geral'::character varying` | — |
| 7 | `entidade_alvo` | `character varying(100)` | sim | — | — |
| 8 | `coluna_alvo` | `character varying(100)` | sim | — | — |
| 9 | `editavel` | `boolean` | sim | `true` | — |
| 10 | `ativo` | `boolean` | sim | `true` | — |
| 11 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 12 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_configuracao_sistema_entidade_alvo`, `idx_configuracao_sistema_modulo`, `uq_configuracao_sistema_chave_ativa` (unique) (parcial)

#### `log` — 243.378 linha(s) · 10 colunas

> Logs nível `error` persistidos pelo `DatabaseTransport` (Winston); PK uuid com `uuid_generate_v4()`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `uuid` | não | `uuid_generate_v4()` | PK |
| 2 | `level` | `character varying(50)` | não | — | — |
| 3 | `message` | `text` | não | — | — |
| 4 | `context` | `character varying(255)` | sim | — | — |
| 5 | `metadata` | `jsonb` | sim | — | — |
| 6 | `stack` | `text` | sim | — | — |
| 7 | `path` | `character varying(255)` | sim | — | — |
| 8 | `method` | `character varying(10)` | sim | — | — |
| 9 | `status_code` | `integer` | sim | — | — |
| 10 | `timestamp` | `timestamp with time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_logs_context`, `idx_logs_level`, `idx_logs_path`, `idx_logs_status_code`, `idx_logs_timestamp`

#### `email_queue` — 0 linha(s) · 9 colunas

> Fila de e-mails transacionais drenada pelo cron `MailService.processQueue`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('email_queue_id_seq'::regclass)` | PK |
| 2 | `subject` | `character varying(255)` | não | — | — |
| 3 | `recipients` | `jsonb` | não | — | — |
| 4 | `message` | `text` | não | — | — |
| 5 | `sent` | `boolean` | sim | `false` | — |
| 6 | `sent_at` | `timestamp without time zone` | sim | — | — |
| 7 | `response_data` | `jsonb` | sim | — | — |
| 8 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_email_queue_sent`

### Domínio Cliente

#### `cliente` — 148 linha(s) · 20 colunas

> Clientes/escritórios contratantes + flags de faturamento e retenção tributária.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_id_seq'::regclass)` | PK |
| 2 | `chave` | `character varying(100)` | não | — | — |
| 3 | `razao_social` | `character varying(255)` | não | — | — |
| 4 | `cpf_cnpj` | `character varying(20)` | não | — | — |
| 5 | `telefone` | `character varying(20)` | não | — | — |
| 6 | `ativo` | `boolean` | sim | `true` | — |
| 7 | `dia_vencimento_fatura` | `integer` | sim | — | — |
| 8 | `retem_iss` | `boolean` | sim | `false` | — |
| 9 | `retem_irpj` | `boolean` | sim | `false` | — |
| 10 | `retem_csll` | `boolean` | sim | `false` | — |
| 11 | `retem_pis` | `boolean` | sim | `false` | — |
| 12 | `retem_cofins` | `boolean` | sim | `false` | — |
| 13 | `faturamento_por_identificador` | `boolean` | sim | `false` | — |
| 14 | `faturamento_por_os` | `boolean` | sim | `false` | — |
| 15 | `emitir_nf` | `boolean` | sim | `false` | — |
| 16 | `enviar_dados_adv_prep` | `boolean` | sim | `false` | — |
| 17 | `enviar_dados_adv_prep_trab` | `boolean` | sim | `false` | — |
| 18 | `enviar_identificador_email` | `boolean` | sim | `false` | — |
| 19 | `enviar_parte_rep_email` | `boolean` | sim | `false` | — |
| 20 | `automate_guidelines` | `boolean` | sim | `false` | — |

- **PK:** `id`
- **Referenciada por:** `auto_orientacao.cliente_id`, `cliente_bookmark.cliente_id`, `cliente_contato_pessoa.cliente_id`, `cliente_contrato.cliente_id`, `cliente_email.cliente_id`, `cliente_endereco.cliente_id`, `cliente_identificador.cliente_id`, `correspondente_feedback.cliente_id`, `diligencia.cliente_id`, `usuario_cliente.cliente_id`
- **Índices:** — (só o índice da PK)

#### `cliente_email` — 413 linha(s) · 5 colunas

> E-mails cadastrados do cliente (soft delete via `ativo`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_email_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `email` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `descricao` | `character varying(255)` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `cliente_endereco` — 0 linha(s) · 11 colunas

> Endereços do cliente (`estado`/`municipio`) — UNIQUE `(cliente_id, estado_id, municipio_id)`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_endereco_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `estado_id` | `integer` | não | — | FK → `estado.id` |
| 4 | `municipio_id` | `integer` | não | — | FK → `municipio.id` |
| 5 | `logradouro` | `character varying(255)` | não | — | — |
| 6 | `numero` | `character varying(45)` | sim | — | — |
| 7 | `complemento` | `character varying(45)` | sim | — | — |
| 8 | `bairro` | `character varying(255)` | não | — | — |
| 9 | `cep` | `character varying(9)` | não | — | — |
| 10 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 11 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **UNIQUE:** `uq_cliente_endereco_cliente_estado_municipio` (cliente_id, estado_id, municipio_id)
- **Referenciada por:** —
- **Índices:** `uq_cliente_endereco_cliente_estado_municipio`

#### `cliente_contato_pessoa` — 0 linha(s) · 7 colunas

> Contatos do cliente (nome, cargo, telefone) — UNIQUE `(cliente_id, telefone)`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_contato_pessoa_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `nome` | `character varying(255)` | sim | — | — |
| 4 | `cargo` | `character varying(255)` | sim | — | — |
| 5 | `telefone` | `character varying(20)` | não | — | — |
| 6 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **UNIQUE:** `uq_cliente_contato_pessoa_cliente_telefone` (cliente_id, telefone)
- **Referenciada por:** —
- **Índices:** `uq_cliente_contato_pessoa_cliente_telefone`

#### `cliente_contrato` — 1.160 linha(s) · 7 colunas

> Preço por tipo de diligência para o cliente (`price` numeric(15,2)) — UNIQUE `(cliente_id, tipo_diligencia_id)`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_contrato_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `tipo_diligencia_id` | `integer` | não | — | FK → `tipos_diligencia.id` |
| 4 | `price` | `numeric(15,2)` | não | — | — |
| 5 | `description` | `character varying(100)` | sim | — | — |
| 6 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **UNIQUE:** `uk_cliente_contrato_cliente_id_tipo_diligencia_id` (cliente_id, tipo_diligencia_id)
- **Referenciada por:** —
- **Índices:** `uk_cliente_contrato_cliente_id_tipo_diligencia_id`

#### `cliente_bookmark` — 3 linha(s) · 10 colunas

> Favorito/bloqueado de uma pessoa para um cliente — UNIQUE `(cliente_id, pessoa_id)`; FK `diligencia_id` ON DELETE SET NULL.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_bookmark_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `usuario_id` | `uuid` | não | — | FK → `usuario.id` |
| 4 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` |
| 5 | `favorito` | `boolean` | sim | `false` | — |
| 6 | `bloqueado` | `boolean` | sim | `false` | — |
| 7 | `descricao` | `character varying(255)` | sim | — | — |
| 8 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 10 | `diligencia_id` | `integer` | sim | — | FK → `diligencia.id` |

- **PK:** `id`
- **UNIQUE:** `uq_cliente_bookmark_cliente_pessoa` (cliente_id, pessoa_id)
- **Referenciada por:** —
- **Índices:** `idx_cliente_bookmark_cliente`, `idx_cliente_bookmark_diligencia`, `idx_cliente_bookmark_pessoa`, `idx_cliente_bookmark_usuario`, `uq_cliente_bookmark_cliente_pessoa`

#### `cliente_identificador` — 209 linha(s) · 7 colunas

> Identificadores de faturamento do cliente (`identificador`, `email_notificacao` jsonb, `ativo`); a sequence ainda se chama `cliente_escritorio_id_seq` (rename em `alter.sql:102`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('cliente_escritorio_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `identificador` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `email_notificacao` | `jsonb` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `auto_orientacao` — 4 linha(s) · 7 colunas

> Templates de orientação automática (guidelines) por cliente com keywords.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('auto_orientacao_id_seq'::regclass)` | PK |
| 2 | `cliente_id` | `integer` | não | — | FK → `cliente.id` |
| 3 | `parte_re_keyword` | `character varying(255)` | sim | — | — |
| 4 | `instrucoes_keyword` | `text` | sim | — | — |
| 5 | `template` | `text` | não | — | — |
| 6 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_auto_orientacao_cliente`

#### `correspondente_feedback` — 0 linha(s) · 9 colunas

> Avaliações de correspondentes (`nota` 1..5, `feedback`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('correspondente_feedback_id_seq'::regclass)` | PK |
| 2 | `correspondente_id` | `integer` | não | — | FK → `correspondente.id` |
| 3 | `diligencia_id` | `integer` | sim | — | FK → `diligencia.id` |
| 4 | `cliente_id` | `integer` | sim | — | FK → `cliente.id` |
| 5 | `usuario_id` | `uuid` | sim | — | FK → `usuario.id` |
| 6 | `nota` | `integer` | não | — | — |
| 7 | `feedback` | `text` | não | — | — |
| 8 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_correspondente_feedback_cliente_id`, `idx_correspondente_feedback_correspondente_id`, `idx_correspondente_feedback_diligencia_id`, `idx_correspondente_feedback_usuario_id`

### Domínio Catálogos

#### `tipos_diligencia` — 22 linha(s) · 5 colunas

> Catálogo de tipos de diligência (código, descrição, ordem `sort_number`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('tipos_diligencia_id_seq'::regclass)` | PK |
| 2 | `codigo` | `character varying(50)` | não | — | — |
| 3 | `descricao` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `sort_number` | `integer` | sim | `0` | — |

- **PK:** `id`
- **Referenciada por:** `cliente_contrato.tipo_diligencia_id`, `diligencia.tipo_diligencia_id`, `tipo_diligencia_categoria_tipo.tipo_diligencia_id`
- **Índices:** — (só o índice da PK)

#### `tipo_diligencia_categoria` — 6 linha(s) · 5 colunas

> Categorias de tipos de diligência.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('tipo_diligencia_categoria_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(255)` | não | — | — |
| 3 | `ativo` | `boolean` | sim | `true` | — |
| 4 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 5 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** `tipo_diligencia_categoria_tipo.categoria_id`
- **Índices:** — (só o índice da PK)

#### `tipo_diligencia_categoria_tipo` — 48 linha(s) · 4 colunas

> Junção N:N `tipo_diligencia_categoria` ↔ `tipos_diligencia` — PK composta, FKs ON DELETE CASCADE.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `categoria_id` | `integer` | não | — | PK · FK → `tipo_diligencia_categoria.id` |
| 2 | `tipo_diligencia_id` | `integer` | não | — | PK · FK → `tipos_diligencia.id` |
| 3 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 4 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `categoria_id`, `tipo_diligencia_id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `tipo_audiencia` — 5 linha(s) · 5 colunas

> Tipos de audiência — `nome` único.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('tipo_audiencia_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(255)` | não | — | UNIQUE |
| 3 | `ativo` | `boolean` | sim | `true` | — |
| 4 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 5 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **UNIQUE:** `tipo_audiencia_nome_key` (nome)
- **Referenciada por:** `diligencia.tipo_audiencia_id`
- **Índices:** `tipo_audiencia_nome_key`

#### `anexo_categoria` — 9 linha(s) · 9 colunas

> Categorias de anexo — `codigo` único; flags `is_private`, `is_read_only`, `pdf_only`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('anexo_categoria_id_seq'::regclass)` | PK |
| 2 | `codigo` | `character varying(35)` | não | — | UNIQUE |
| 3 | `nome` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `is_private` | `boolean` | sim | `false` | — |
| 8 | `pdf_only` | `boolean` | sim | `false` | — |
| 9 | `is_read_only` | `boolean` | sim | `false` | — |

- **PK:** `id`
- **UNIQUE:** `uq_anexo_categoria_codigo` (codigo)
- **Referenciada por:** —
- **Índices:** `uq_anexo_categoria_codigo`

### Domínio Diligência (núcleo)

#### `diligencia` — 14.355 linha(s) · 35 colunas

> Núcleo — ordens de serviço/diligências (35 colunas); `numero_os` UNIQUE (`unique_os`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('diligencia_id_seq'::regclass)` | PK |
| 2 | `advogado_preposto` | `character varying(255)` | sim | `''::character varying` | — |
| 3 | `instrucoes` | `text` | sim | `''::text` | — |
| 4 | `uf` | `character varying(100)` | sim | `''::character varying` | — |
| 5 | `municipio` | `character varying(100)` | não | — | — |
| 6 | `numero_os` | `character varying(100)` | sim | `''::character varying` | UNIQUE |
| 7 | `numero_processo` | `character varying(100)` | sim | `''::character varying` | — |
| 8 | `parte_autora` | `text` | sim | `''::character varying` | — |
| 9 | `parte_re` | `text` | sim | `''::character varying` | — |
| 10 | `tipo_diligencia_id` | `integer` | não | — | FK → `tipos_diligencia.id` |
| 11 | `status` | `character varying(50)` | sim | `''::character varying` | — |
| 12 | `identificador_proprio` | `character varying(100)` | sim | `''::character varying` | — |
| 13 | `valor_cliente` | `numeric(15,2)` | sim | `0.0` | — |
| 14 | `valor_correspondente` | `numeric(15,2)` | sim | `0.0` | — |
| 15 | `data_conclusao` | `timestamp without time zone` | sim | — | — |
| 16 | `data_pagamento` | `timestamp without time zone` | sim | — | — |
| 17 | `data_recebimento` | `timestamp without time zone` | sim | — | — |
| 18 | `data_audiencia` | `timestamp without time zone` | sim | — | — |
| 19 | `fuso_horario` | `character varying(50)` | sim | `''::character varying` | — |
| 20 | `cliente_id` | `integer` | sim | — | FK → `cliente.id` |
| 21 | `correspondente_id` | `integer` | sim | — | FK → `correspondente.id` |
| 22 | `chave` | `character varying(100)` | sim | `''::character varying` | — |
| 23 | `ativo` | `boolean` | sim | `true` | — |
| 24 | `etiqueta` | `character varying(255)` | sim | — | — |
| 25 | `usuario_id` | `uuid` | sim | — | FK → `usuario.id` |
| 26 | `data_inclusao` | `timestamp with time zone` | não | `CURRENT_TIMESTAMP` | — |
| 27 | `local` | `text` | sim | — | — |
| 28 | `usuario_responsavel` | `uuid` | sim | — | FK → `usuario.id` |
| 29 | `guidelines` | `text` | sim | — | — |
| 30 | `send_guidelines` | `boolean` | sim | `false` | — |
| 31 | `resumo_ata` | `text` | sim | — | — |
| 32 | `numero_interno` | `character varying(100)` | sim | — | — |
| 33 | `tipo_audiencia_id` | `integer` | sim | — | FK → `tipo_audiencia.id` |
| 34 | `emails_equipe_cliente` | `jsonb` | sim | `'[]'::jsonb` | — |
| 35 | `municipio_regiao` | `character varying(100)` | sim | — | — |

- **PK:** `id`
- **UNIQUE:** `unique_os` (numero_os)
- **Referenciada por:** `anexo.diligencia_id`, `cliente_bookmark.diligencia_id`, `correspondente_feedback.diligencia_id`, `diligencia_advogado.diligencia_id`, `diligencia_comentario.diligencia_id`, `diligencia_preposto.diligencia_id`, `diligencia_status.diligencia_id`, `waba_checkin.diligencia_id`
- **Índices:** `idx_diligencia_active_open` (parcial), `idx_diligencia_ativo`, `idx_diligencia_cliente_etiqueta_data`, `idx_diligencia_cliente_id`, `idx_diligencia_correspondente_id`, `idx_diligencia_data_audiencia`, `idx_diligencia_etiqueta`, `idx_diligencia_status`, `idx_diligencia_tipo`, `idx_diligencia_tipo_audiencia_id`, `idx_diligencia_usuario_responsavel`, `unique_os`

#### `diligencia_status` — 54.492 linha(s) · 6 colunas

> Histórico de mudanças de status da diligência (`status`, `usuario_id`, `justificativa`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('diligencia_status_id_seq'::regclass)` | PK |
| 2 | `diligencia_id` | `integer` | não | — | FK → `diligencia.id` |
| 3 | `status` | `character varying(50)` | não | — | — |
| 4 | `usuario_id` | `uuid` | não | — | FK → `usuario.id` |
| 5 | `data_inclusao` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `justificativa` | `text` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `diligencia_comentario` — 28.273 linha(s) · 4 colunas

> Comentários da diligência (texto; soft delete via `ativo`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('diligencia_comentario_id_seq'::regclass)` | PK |
| 2 | `diligencia_id` | `integer` | não | — | FK → `diligencia.id` |
| 3 | `comentario` | `text` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `anexo` — 29.663 linha(s) · 15 colunas

> Metadados de anexos (arquivo no bucket S3); `anexo_categoria_id` e `usuario_id` sem FK.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('anexo_id_seq'::regclass)` | PK |
| 2 | `chave` | `character varying(100)` | sim | `''::character varying` | — |
| 3 | `chave_demanda` | `character varying(100)` | sim | `''::character varying` | — |
| 4 | `descricao` | `character varying(255)` | sim | `''::character varying` | — |
| 5 | `nome_arquivo` | `character varying(255)` | sim | `''::character varying` | — |
| 6 | `link` | `text` | sim | `''::text` | — |
| 7 | `problema` | `boolean` | sim | `false` | — |
| 8 | `data_criacao` | `timestamp without time zone` | sim | — | — |
| 9 | `download` | `boolean` | sim | — | — |
| 10 | `nome_bucket` | `character varying(255)` | sim | — | — |
| 11 | `data_download` | `timestamp without time zone` | sim | — | — |
| 12 | `diligencia_id` | `integer` | sim | — | FK → `diligencia.id` |
| 13 | `ativo` | `boolean` | sim | `true` | — |
| 14 | `anexo_categoria_id` | `integer` | sim | — | — |
| 15 | `usuario_id` | `uuid` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_anexo_data_criacao`

#### `diligencia_advogado` — 18.821 linha(s) · 3 colunas

> Junção N:N `diligencia` ↔ `advogado` — PK composta + `ativo`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `diligencia_id` | `integer` | não | — | PK · FK → `diligencia.id` |
| 2 | `advogado_id` | `integer` | não | — | PK · FK → `advogado.id` |
| 3 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `diligencia_id`, `advogado_id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `diligencia_preposto` — 31.772 linha(s) · 3 colunas

> Junção N:N `diligencia` ↔ `preposto` — PK composta + `ativo`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `diligencia_id` | `integer` | não | — | PK · FK → `diligencia.id` |
| 2 | `preposto_id` | `integer` | não | — | PK · FK → `preposto.id` |
| 3 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `diligencia_id`, `preposto_id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `diligencia_bulk_config` — 1 linha(s) · 3 colunas

> Configuração da importação em massa (`max_rows`, `columns` jsonb).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('diligencia_bulk_config_id_seq'::regclass)` | PK |
| 2 | `max_rows` | `integer` | sim | — | — |
| 3 | `columns` | `jsonb` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

### Domínio Rede executora (Pessoa)

#### `pessoa` — 5.601 linha(s) · 6 colunas

> Identidade base da rede executora (advogado/preposto/correspondente).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('pessoa_id_seq'::regclass)` | PK |
| 2 | `tipo_pessoa_id` | `integer` | não | — | FK → `tipo_pessoa.id` |
| 3 | `ativo` | `boolean` | sim | `true` | — |
| 4 | `waba_contact_id` | `character varying(100)` | sim | — | — |
| 5 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** `advogado.pessoa_id`, `cliente_bookmark.pessoa_id`, `correspondente.pessoa_id`, `equipe.pessoa_id`, `equipe_membro.pessoa_id`, `preposto.pessoa_id`, `sendpulse_contato.pessoa_id`, `waba_message.pessoa_id`
- **Índices:** `idx_pessoa_tipo_pessoa`

#### `tipo_pessoa` — 3 linha(s) · 4 colunas

> Tipos de pessoa (`ADVOGADO`, `CORRESPONDENTE`, `PREPOSTO`) — `codigo` único.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('tipo_pessoa_id_seq'::regclass)` | PK |
| 2 | `codigo` | `character varying(20)` | não | — | UNIQUE |
| 3 | `nome` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `id`
- **UNIQUE:** `tipo_pessoa_codigo_key` (codigo)
- **Referenciada por:** `pessoa.tipo_pessoa_id`
- **Índices:** `tipo_pessoa_codigo_key`

#### `advogado` — 1.707 linha(s) · 10 colunas

> Advogados (externos/internos) — 1:1 com `pessoa` (`uq_advogado_pessoa`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('advogado_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(255)` | não | — | — |
| 3 | `oab` | `character varying(20)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `telefone` | `character varying(20)` | sim | — | — |
| 6 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` · UNIQUE |
| 7 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 8 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `email` | `character varying(255)` | sim | — | UNIQUE (parcial) |
| 10 | `interno` | `boolean` | sim | `false` | — |

- **PK:** `id`
- **UNIQUE:** `uq_advogado_pessoa` (pessoa_id)
- **Referenciada por:** `diligencia_advogado.advogado_id`
- **Índices:** `uq_advogado_email_not_blank` (unique) (parcial), `uq_advogado_email_not_blank_interno` (unique) (parcial), `uq_advogado_pessoa`

#### `preposto` — 2.356 linha(s) · 10 colunas

> Prepostos (externos/internos) — 1:1 com `pessoa` (`uq_preposto_pessoa`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('preposto_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(255)` | não | — | — |
| 3 | `cpf` | `character varying(14)` | não | — | — |
| 4 | `telefone` | `character varying(20)` | sim | — | — |
| 5 | `ativo` | `boolean` | sim | `true` | — |
| 6 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` · UNIQUE |
| 7 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 8 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 9 | `email` | `character varying(255)` | sim | — | UNIQUE (parcial) |
| 10 | `interno` | `boolean` | sim | `false` | — |

- **PK:** `id`
- **UNIQUE:** `uq_preposto_pessoa` (pessoa_id)
- **Referenciada por:** `diligencia_preposto.preposto_id`
- **Índices:** `uq_preposto_email_not_blank` (unique) (parcial), `uq_preposto_email_not_blank_interno` (unique) (parcial), `uq_preposto_pessoa`

#### `correspondente` — 1.538 linha(s) · 18 colunas

> Correspondentes por comarca — 1:1 com `pessoa` (`uq_correspondente_pessoa`); cartões amarelo/vermelho.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('correspondente_id_seq'::regclass)` | PK |
| 2 | `chave` | `character varying(100)` | não | — | — |
| 3 | `nome` | `character varying(255)` | não | — | — |
| 4 | `email` | `character varying(255)` | não | — | — |
| 5 | `telefone` | `character varying(20)` | não | — | — |
| 6 | `chave_pix` | `character varying(100)` | sim | — | — |
| 7 | `pix` | `character varying(100)` | sim | — | — |
| 8 | `oab` | `character varying(20)` | não | — | — |
| 9 | `cpf` | `character varying(14)` | não | — | — |
| 10 | `observacoes` | `character varying(255)` | sim | `''::character varying` | — |
| 11 | `ativo` | `boolean` | sim | `true` | — |
| 12 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` · UNIQUE |
| 13 | `cartao_amarelo` | `boolean` | sim | `false` | — |
| 14 | `cartao_vermelho` | `boolean` | sim | `false` | — |
| 15 | `cartao_detalhes` | `text` | sim | — | — |
| 16 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 17 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 18 | `cnpj` | `character varying(18)` | sim | — | UNIQUE (parcial) |

- **PK:** `id`
- **UNIQUE:** `uq_correspondente_pessoa` (pessoa_id)
- **Referenciada por:** `correspondente_comarca.correspondente_id`, `correspondente_feedback.correspondente_id`, `diligencia.correspondente_id`
- **Índices:** `uq_correspondente_cnpj_not_blank` (unique) (parcial), `uq_correspondente_pessoa`

#### `correspondente_comarca` — 6.013 linha(s) · 5 colunas

> Comarcas atendidas pelo correspondente (string) + coluna `selo` (só no banco).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('correspondente_comarca_id_seq'::regclass)` | PK |
| 2 | `correspondente_id` | `integer` | não | — | FK → `correspondente.id` |
| 3 | `comarca` | `character varying(100)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `selo` | `character varying(50)` | sim | — | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `equipe` — 153 linha(s) · 2 colunas

> Equipe (dona: `pessoa`) — `pessoa_id` único.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('equipe_id_seq'::regclass)` | PK |
| 2 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` · UNIQUE |

- **PK:** `id`
- **UNIQUE:** `equipe_pessoa_id_key` (pessoa_id)
- **Referenciada por:** `equipe_membro.equipe_id`
- **Índices:** `equipe_pessoa_id_key`, `idx_equipe_pessoa`

#### `equipe_membro` — 507 linha(s) · 5 colunas

> Membros da equipe (virtual/presencial) — UNIQUE `(equipe_id, pessoa_id)`; FK `equipe_id` ON DELETE CASCADE.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('equipe_membro_id_seq'::regclass)` | PK |
| 2 | `equipe_id` | `integer` | sim | — | FK → `equipe.id` |
| 3 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` |
| 4 | `is_virtual` | `boolean` | sim | `false` | — |
| 5 | `is_presencial` | `boolean` | sim | `true` | — |

- **PK:** `id`
- **UNIQUE:** `uq_equipe_membro_equipe_pessoa` (equipe_id, pessoa_id)
- **Referenciada por:** —
- **Índices:** `idx_pessoa_equipe_pessoa`, `idx_pessoa_membro_equipe`, `uq_equipe_membro_equipe_pessoa`

### Domínio WABA / SendPulse

#### `waba_config` — 0 linha(s) · 13 colunas

> Configuração global WABA/check-in (janelas, quiet hours, números de teste).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('waba_config_id_seq'::regclass)` | PK |
| 2 | `is_test_mode` | `boolean` | sim | `false` | — |
| 3 | `quiet_hours_start` | `time without time zone` | sim | `'20:00:00'::time without time zone` | — |
| 4 | `quiet_hours_end` | `time without time zone` | sim | `'07:00:00'::time without time zone` | — |
| 5 | `test_phone_numbers` | `jsonb` | sim | `'[]'::jsonb` | — |
| 6 | `checkin_window_hours` | `integer` | sim | `4` | — |
| 7 | `checkin_expiration_minutes` | `integer` | sim | `30` | — |
| 8 | `test_correspondentes_phone_numbers` | `jsonb` | sim | `'[]'::jsonb` | — |
| 9 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 10 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 11 | `test_advogados_phone_numbers` | `jsonb` | sim | `'[]'::jsonb` | — |
| 12 | `test_prepostos_phone_numbers` | `jsonb` | sim | `'[]'::jsonb` | — |
| 13 | `test_correspondentes_enabled_phone_numbers` | `jsonb` | sim | `'[]'::jsonb` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `waba_message` — 0 linha(s) · 13 colunas

> Mensagens WhatsApp (check-in/notificação) + estado de retry.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('waba_message_id_seq'::regclass)` | PK |
| 2 | `sent_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 3 | `message_type` | `character varying(50)` | não | — | — |
| 4 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` |
| 5 | `metadata` | `jsonb` | sim | — | — |
| 6 | `contact_id` | `character varying(100)` | sim | — | — |
| 7 | `external_id` | `character varying(100)` | sim | — | — |
| 8 | `reply_phone` | `character varying(50)` | sim | — | — |
| 9 | `status` | `character varying(50)` | sim | `'PENDING'::character varying` | — |
| 10 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 11 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 12 | `retry_count` | `integer` | sim | `0` | — |
| 13 | `sent_count` | `integer` | sim | `1` | — |

- **PK:** `id`
- **Referenciada por:** `waba_checkin.waba_message_id`
- **Índices:** `idx_waba_message_pessoa_id`, `idx_waba_message_status`

#### `waba_checkin` — 0 linha(s) · 8 colunas

> Check-ins de audiência (resposta do destinatário); `created_at`/`updated_at` existem só no banco.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('waba_checkin_id_seq'::regclass)` | PK |
| 2 | `waba_message_id` | `integer` | não | — | FK → `waba_message.id` |
| 3 | `diligencia_id` | `integer` | não | — | FK → `diligencia.id` |
| 4 | `confirmed` | `boolean` | sim | — | — |
| 5 | `responded_at` | `timestamp without time zone` | sim | — | — |
| 6 | `nao_reason` | `text` | sim | — | — |
| 7 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 8 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** `idx_waba_checkin_diligencia_id`, `idx_waba_checkin_message_id`

#### `sendpulse_contato` — 0 linha(s) · 14 colunas

> Espelho local dos contatos SendPulse — UNIQUE `(bot_id, sendpulse_id, pessoa_id)` e `(bot_id, telefone)`.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('sendpulse_contato_id_seq'::regclass)` | PK |
| 2 | `sendpulse_id` | `character varying(100)` | sim | — | — |
| 3 | `pessoa_id` | `integer` | não | — | FK → `pessoa.id` |
| 4 | `bot_id` | `character varying(100)` | não | — | — |
| 5 | `status_id` | `integer` | não | — | FK → `sendpulse_contato_status.id` |
| 6 | `username` | `character varying(255)` | sim | — | — |
| 7 | `first_name` | `character varying(255)` | não | — | — |
| 8 | `last_name` | `character varying(255)` | sim | — | — |
| 9 | `name` | `character varying(255)` | não | — | — |
| 10 | `language_code` | `character varying(10)` | sim | — | — |
| 11 | `tags` | `jsonb` | sim | `'[]'::jsonb` | — |
| 12 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 13 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 14 | `telefone` | `character varying(13)` | sim | — | — |

- **PK:** `id`
- **UNIQUE:** `uk_sendpulse_contato_bid_telefone` (bot_id, telefone); `uq_sendpulse_contato_bid_sid_pid` (bot_id, sendpulse_id, pessoa_id)
- **Referenciada por:** —
- **Índices:** `idx_sendpulse_contato_bot_id`, `idx_sendpulse_contato_pessoa_id`, `idx_sendpulse_contato_status_id`, `uk_sendpulse_contato_bid_telefone`, `uq_sendpulse_contato_bid_sid_pid`

#### `sendpulse_contato_status` — 5 linha(s) · 4 colunas

> Status de contato SendPulse (0..4) — seed de 5 linhas.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | — | PK |
| 2 | `nome` | `character varying(50)` | não | — | — |
| 3 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 4 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** `sendpulse_contato.status_id`
- **Índices:** — (só o índice da PK)

### Domínio Localização

#### `estado` — 27 linha(s) · 8 colunas

> Estados (UF): `uf` char(2) único, `codigo_uf` único, região, latitude/longitude.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('estado_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(50)` | não | — | — |
| 3 | `uf` | `character(2)` | não | — | UNIQUE |
| 4 | `codigo_uf` | `integer` | não | — | UNIQUE |
| 5 | `regiao` | `character varying(20)` | não | — | — |
| 6 | `latitude` | `numeric(10,8)` | sim | — | — |
| 7 | `longitude` | `numeric(11,8)` | sim | — | — |
| 8 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `id`
- **UNIQUE:** `uk_estado_codigo_uf` (codigo_uf); `uk_estado_uf` (uf)
- **Referenciada por:** `cliente_endereco.estado_id`, `municipio.estado_id`
- **Índices:** `uk_estado_codigo_uf`, `uk_estado_uf`

#### `municipio` — 5.570 linha(s) · 12 colunas

> Municípios: `codigo_ibge` único, DDD, fuso, geo, população.

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('municipio_id_seq'::regclass)` | PK |
| 2 | `nome` | `character varying(100)` | não | — | — |
| 3 | `codigo_ibge` | `integer` | não | — | UNIQUE |
| 4 | `estado_id` | `integer` | não | — | FK → `estado.id` |
| 5 | `latitude` | `numeric(10,8)` | sim | — | — |
| 6 | `longitude` | `numeric(11,8)` | sim | — | — |
| 7 | `capital` | `boolean` | não | `false` | — |
| 8 | `siafi_id` | `integer` | não | — | — |
| 9 | `ddd` | `integer` | não | — | — |
| 10 | `fuso_horario` | `character varying(50)` | não | — | — |
| 11 | `populacao` | `integer` | não | — | — |
| 12 | `ativo` | `boolean` | sim | `true` | — |

- **PK:** `id`
- **UNIQUE:** `uk_municipio_codigo_ibge` (codigo_ibge)
- **Referenciada por:** `cliente_endereco.municipio_id`, `municipio_regiao.municipio_id`, `tribunal_municipio.municipio_id`
- **Índices:** `idx_municipio_estado_id`, `idx_municipio_geo`, `idx_municipio_nome`, `uk_municipio_codigo_ibge`

#### `municipio_regiao` — 5 linha(s) · 6 colunas

> Regiões do município (`municipio_id`).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('municipio_regiao_id_seq'::regclass)` | PK |
| 2 | `municipio_id` | `integer` | não | — | FK → `municipio.id` |
| 3 | `nome` | `character varying(255)` | não | — | — |
| 4 | `ativo` | `boolean` | sim | `true` | — |
| 5 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 6 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

#### `tribunal_municipio` — 92 linha(s) · 7 colunas

> Tribunais por município (descrição, telefone, e-mail).

| # | Coluna | Tipo | Nulo | Default | Chaves |
|---:|---|---|---|---|---|
| 1 | `id` | `integer` | não | `nextval('tribunal_municipio_id_seq'::regclass)` | PK |
| 2 | `municipio_id` | `integer` | não | — | FK → `municipio.id` |
| 3 | `descricao` | `character varying(255)` | não | — | — |
| 4 | `telefone` | `character varying(20)` | sim | — | — |
| 5 | `email` | `character varying(255)` | sim | — | — |
| 6 | `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |
| 7 | `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` | — |

- **PK:** `id`
- **Referenciada por:** —
- **Índices:** — (só o índice da PK)

---

## 6. Índices e constraints

### 6.1 Constraints UNIQUE (20)

| Tabela | Constraint | Colunas | Definição |
|---|---|---|---|
| `advogado` | `uq_advogado_pessoa` | `pessoa_id` | `UNIQUE (pessoa_id)` |
| `anexo_categoria` | `uq_anexo_categoria_codigo` | `codigo` | `UNIQUE (codigo)` |
| `cliente_bookmark` | `uq_cliente_bookmark_cliente_pessoa` | `cliente_id`, `pessoa_id` | `UNIQUE (cliente_id, pessoa_id)` |
| `cliente_contato_pessoa` | `uq_cliente_contato_pessoa_cliente_telefone` | `cliente_id`, `telefone` | `UNIQUE (cliente_id, telefone)` |
| `cliente_contrato` | `uk_cliente_contrato_cliente_id_tipo_diligencia_id` | `cliente_id`, `tipo_diligencia_id` | `UNIQUE (cliente_id, tipo_diligencia_id)` |
| `cliente_endereco` | `uq_cliente_endereco_cliente_estado_municipio` | `cliente_id`, `estado_id`, `municipio_id` | `UNIQUE (cliente_id, estado_id, municipio_id)` |
| `correspondente` | `uq_correspondente_pessoa` | `pessoa_id` | `UNIQUE (pessoa_id)` |
| `diligencia` | `unique_os` | `numero_os` | `UNIQUE (numero_os)` |
| `equipe` | `equipe_pessoa_id_key` | `pessoa_id` | `UNIQUE (pessoa_id)` |
| `equipe_membro` | `uq_equipe_membro_equipe_pessoa` | `equipe_id`, `pessoa_id` | `UNIQUE (equipe_id, pessoa_id)` |
| `estado` | `uk_estado_codigo_uf` | `codigo_uf` | `UNIQUE (codigo_uf)` |
| `estado` | `uk_estado_uf` | `uf` | `UNIQUE (uf)` |
| `municipio` | `uk_municipio_codigo_ibge` | `codigo_ibge` | `UNIQUE (codigo_ibge)` |
| `preposto` | `uq_preposto_pessoa` | `pessoa_id` | `UNIQUE (pessoa_id)` |
| `sendpulse_contato` | `uk_sendpulse_contato_bid_telefone` | `bot_id`, `telefone` | `UNIQUE (bot_id, telefone)` |
| `sendpulse_contato` | `uq_sendpulse_contato_bid_sid_pid` | `bot_id`, `sendpulse_id`, `pessoa_id` | `UNIQUE (bot_id, sendpulse_id, pessoa_id)` |
| `tipo_audiencia` | `tipo_audiencia_nome_key` | `nome` | `UNIQUE (nome)` |
| `tipo_pessoa` | `tipo_pessoa_codigo_key` | `codigo` | `UNIQUE (codigo)` |
| `usuario` | `uk_usuario_email` | `email` | `UNIQUE (email)` |
| `usuario_cliente` | `uk_usuario_cliente` | `usuario_id`, `cliente_id` | `UNIQUE (usuario_id, cliente_id)` |

### 6.2 Constraints CHECK (1)

- **`chk_usuario_role`** em `usuario` (role): `CHECK (((role)::text = ANY (ARRAY[('operador'::character varying)::text, ('admin'::character varying)::text, ('cliente'::character varying)::text])))`

### 6.3 Índices (112)

Definição exata de `pg_get_indexdef` — 43 de PK, 26 únicos não-PK, 43 não-únicos.

#### `advogado`

- `advogado_pkey` *(PK)* — `CREATE UNIQUE INDEX advogado_pkey ON public.advogado USING btree (id)`
- `uq_advogado_email_not_blank` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_advogado_email_not_blank ON public.advogado USING btree (email) WHERE ((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))`
- `uq_advogado_email_not_blank_interno` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_advogado_email_not_blank_interno ON public.advogado USING btree (email, interno) WHERE ((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))`
- `uq_advogado_pessoa` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_advogado_pessoa ON public.advogado USING btree (pessoa_id)`

#### `anexo`

- `anexo_pkey` *(PK)* — `CREATE UNIQUE INDEX anexo_pkey ON public.anexo USING btree (id)`
- `idx_anexo_data_criacao` — `CREATE INDEX idx_anexo_data_criacao ON public.anexo USING btree (data_criacao)`

#### `anexo_categoria`

- `anexo_categoria_pkey` *(PK)* — `CREATE UNIQUE INDEX anexo_categoria_pkey ON public.anexo_categoria USING btree (id)`
- `uq_anexo_categoria_codigo` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_anexo_categoria_codigo ON public.anexo_categoria USING btree (codigo)`

#### `auto_orientacao`

- `auto_orientacao_pkey` *(PK)* — `CREATE UNIQUE INDEX auto_orientacao_pkey ON public.auto_orientacao USING btree (id)`
- `idx_auto_orientacao_cliente` — `CREATE INDEX idx_auto_orientacao_cliente ON public.auto_orientacao USING btree (cliente_id)`

#### `cliente`

- `cliente_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_pkey ON public.cliente USING btree (id)`

#### `cliente_bookmark`

- `cliente_bookmark_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_bookmark_pkey ON public.cliente_bookmark USING btree (id)`
- `idx_cliente_bookmark_cliente` — `CREATE INDEX idx_cliente_bookmark_cliente ON public.cliente_bookmark USING btree (cliente_id)`
- `idx_cliente_bookmark_diligencia` — `CREATE INDEX idx_cliente_bookmark_diligencia ON public.cliente_bookmark USING btree (diligencia_id)`
- `idx_cliente_bookmark_pessoa` — `CREATE INDEX idx_cliente_bookmark_pessoa ON public.cliente_bookmark USING btree (pessoa_id)`
- `idx_cliente_bookmark_usuario` — `CREATE INDEX idx_cliente_bookmark_usuario ON public.cliente_bookmark USING btree (usuario_id)`
- `uq_cliente_bookmark_cliente_pessoa` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_cliente_bookmark_cliente_pessoa ON public.cliente_bookmark USING btree (cliente_id, pessoa_id)`

#### `cliente_contato_pessoa`

- `cliente_contato_pessoa_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_contato_pessoa_pkey ON public.cliente_contato_pessoa USING btree (id)`
- `uq_cliente_contato_pessoa_cliente_telefone` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_cliente_contato_pessoa_cliente_telefone ON public.cliente_contato_pessoa USING btree (cliente_id, telefone)`

#### `cliente_contrato`

- `cliente_contrato_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_contrato_pkey ON public.cliente_contrato USING btree (id)`
- `uk_cliente_contrato_cliente_id_tipo_diligencia_id` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_cliente_contrato_cliente_id_tipo_diligencia_id ON public.cliente_contrato USING btree (cliente_id, tipo_diligencia_id)`

#### `cliente_email`

- `cliente_email_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_email_pkey ON public.cliente_email USING btree (id)`

#### `cliente_endereco`

- `cliente_endereco_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_endereco_pkey ON public.cliente_endereco USING btree (id)`
- `uq_cliente_endereco_cliente_estado_municipio` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_cliente_endereco_cliente_estado_municipio ON public.cliente_endereco USING btree (cliente_id, estado_id, municipio_id)`

#### `cliente_identificador`

- `cliente_escritorio_pkey` *(PK)* — `CREATE UNIQUE INDEX cliente_escritorio_pkey ON public.cliente_identificador USING btree (id)`

#### `configuracao_sistema`

- `configuracao_sistema_pkey` *(PK)* — `CREATE UNIQUE INDEX configuracao_sistema_pkey ON public.configuracao_sistema USING btree (id)`
- `idx_configuracao_sistema_entidade_alvo` — `CREATE INDEX idx_configuracao_sistema_entidade_alvo ON public.configuracao_sistema USING btree (entidade_alvo)`
- `idx_configuracao_sistema_modulo` — `CREATE INDEX idx_configuracao_sistema_modulo ON public.configuracao_sistema USING btree (modulo)`
- `uq_configuracao_sistema_chave_ativa` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_configuracao_sistema_chave_ativa ON public.configuracao_sistema USING btree (chave) WHERE (ativo = true)`

#### `correspondente`

- `correspondente_pkey` *(PK)* — `CREATE UNIQUE INDEX correspondente_pkey ON public.correspondente USING btree (id)`
- `uq_correspondente_cnpj_not_blank` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_correspondente_cnpj_not_blank ON public.correspondente USING btree (cnpj) WHERE ((cnpj IS NOT NULL) AND (btrim((cnpj)::text) <> ''::text))`
- `uq_correspondente_pessoa` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_correspondente_pessoa ON public.correspondente USING btree (pessoa_id)`

#### `correspondente_comarca`

- `correspondente_comarca_pkey` *(PK)* — `CREATE UNIQUE INDEX correspondente_comarca_pkey ON public.correspondente_comarca USING btree (id)`

#### `correspondente_feedback`

- `correspondente_feedback_pkey` *(PK)* — `CREATE UNIQUE INDEX correspondente_feedback_pkey ON public.correspondente_feedback USING btree (id)`
- `idx_correspondente_feedback_cliente_id` — `CREATE INDEX idx_correspondente_feedback_cliente_id ON public.correspondente_feedback USING btree (cliente_id)`
- `idx_correspondente_feedback_correspondente_id` — `CREATE INDEX idx_correspondente_feedback_correspondente_id ON public.correspondente_feedback USING btree (correspondente_id)`
- `idx_correspondente_feedback_diligencia_id` — `CREATE INDEX idx_correspondente_feedback_diligencia_id ON public.correspondente_feedback USING btree (diligencia_id)`
- `idx_correspondente_feedback_usuario_id` — `CREATE INDEX idx_correspondente_feedback_usuario_id ON public.correspondente_feedback USING btree (usuario_id)`

#### `diligencia`

- `diligencia_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_pkey ON public.diligencia USING btree (id)`
- `idx_diligencia_active_open` *(parcial)* — `CREATE INDEX idx_diligencia_active_open ON public.diligencia USING btree (cliente_id, etiqueta, data_audiencia) WHERE ((ativo = true) AND ((status)::text <> ALL (ARRAY[('cancelada'::character varying)::text, ('finalizada'::character varying)::text, ('recebida'::character varying)::text, ('paga'::character varying)::text])))`
- `idx_diligencia_ativo` — `CREATE INDEX idx_diligencia_ativo ON public.diligencia USING btree (ativo)`
- `idx_diligencia_cliente_etiqueta_data` — `CREATE INDEX idx_diligencia_cliente_etiqueta_data ON public.diligencia USING btree (cliente_id, etiqueta, data_audiencia)`
- `idx_diligencia_cliente_id` — `CREATE INDEX idx_diligencia_cliente_id ON public.diligencia USING btree (cliente_id)`
- `idx_diligencia_correspondente_id` — `CREATE INDEX idx_diligencia_correspondente_id ON public.diligencia USING btree (correspondente_id)`
- `idx_diligencia_data_audiencia` — `CREATE INDEX idx_diligencia_data_audiencia ON public.diligencia USING btree (data_audiencia)`
- `idx_diligencia_etiqueta` — `CREATE INDEX idx_diligencia_etiqueta ON public.diligencia USING btree (etiqueta)`
- `idx_diligencia_status` — `CREATE INDEX idx_diligencia_status ON public.diligencia USING btree (status)`
- `idx_diligencia_tipo` — `CREATE INDEX idx_diligencia_tipo ON public.diligencia USING btree (tipo_diligencia_id)`
- `idx_diligencia_tipo_audiencia_id` — `CREATE INDEX idx_diligencia_tipo_audiencia_id ON public.diligencia USING btree (tipo_audiencia_id)`
- `idx_diligencia_usuario_responsavel` — `CREATE INDEX idx_diligencia_usuario_responsavel ON public.diligencia USING btree (usuario_responsavel)`
- `unique_os` *(UNIQUE)* — `CREATE UNIQUE INDEX unique_os ON public.diligencia USING btree (numero_os)`

#### `diligencia_advogado`

- `diligencia_advogado_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_advogado_pkey ON public.diligencia_advogado USING btree (diligencia_id, advogado_id)`

#### `diligencia_bulk_config`

- `diligencia_bulk_config_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_bulk_config_pkey ON public.diligencia_bulk_config USING btree (id)`

#### `diligencia_comentario`

- `diligencia_comentario_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_comentario_pkey ON public.diligencia_comentario USING btree (id)`

#### `diligencia_preposto`

- `diligencia_preposto_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_preposto_pkey ON public.diligencia_preposto USING btree (diligencia_id, preposto_id)`

#### `diligencia_status`

- `diligencia_status_pkey` *(PK)* — `CREATE UNIQUE INDEX diligencia_status_pkey ON public.diligencia_status USING btree (id)`

#### `email_queue`

- `email_queue_pkey` *(PK)* — `CREATE UNIQUE INDEX email_queue_pkey ON public.email_queue USING btree (id)`
- `idx_email_queue_sent` — `CREATE INDEX idx_email_queue_sent ON public.email_queue USING btree (sent)`

#### `equipe`

- `equipe_pkey` *(PK)* — `CREATE UNIQUE INDEX equipe_pkey ON public.equipe USING btree (id)`
- `equipe_pessoa_id_key` *(UNIQUE)* — `CREATE UNIQUE INDEX equipe_pessoa_id_key ON public.equipe USING btree (pessoa_id)`
- `idx_equipe_pessoa` — `CREATE INDEX idx_equipe_pessoa ON public.equipe USING btree (pessoa_id)`

#### `equipe_membro`

- `equipe_membro_pkey` *(PK)* — `CREATE UNIQUE INDEX equipe_membro_pkey ON public.equipe_membro USING btree (id)`
- `idx_pessoa_equipe_pessoa` — `CREATE INDEX idx_pessoa_equipe_pessoa ON public.equipe_membro USING btree (pessoa_id)`
- `idx_pessoa_membro_equipe` — `CREATE INDEX idx_pessoa_membro_equipe ON public.equipe_membro USING btree (equipe_id)`
- `uq_equipe_membro_equipe_pessoa` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_equipe_membro_equipe_pessoa ON public.equipe_membro USING btree (equipe_id, pessoa_id)`

#### `estado`

- `estado_pkey` *(PK)* — `CREATE UNIQUE INDEX estado_pkey ON public.estado USING btree (id)`
- `uk_estado_codigo_uf` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_estado_codigo_uf ON public.estado USING btree (codigo_uf)`
- `uk_estado_uf` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_estado_uf ON public.estado USING btree (uf)`

#### `log`

- `log_pkey` *(PK)* — `CREATE UNIQUE INDEX log_pkey ON public.log USING btree (id)`
- `idx_logs_context` — `CREATE INDEX idx_logs_context ON public.log USING btree (context)`
- `idx_logs_level` — `CREATE INDEX idx_logs_level ON public.log USING btree (level)`
- `idx_logs_path` — `CREATE INDEX idx_logs_path ON public.log USING btree (path)`
- `idx_logs_status_code` — `CREATE INDEX idx_logs_status_code ON public.log USING btree (status_code)`
- `idx_logs_timestamp` — `CREATE INDEX idx_logs_timestamp ON public.log USING btree ("timestamp")`

#### `municipio`

- `municipio_pkey` *(PK)* — `CREATE UNIQUE INDEX municipio_pkey ON public.municipio USING btree (id)`
- `idx_municipio_estado_id` — `CREATE INDEX idx_municipio_estado_id ON public.municipio USING btree (estado_id)`
- `idx_municipio_geo` — `CREATE INDEX idx_municipio_geo ON public.municipio USING btree (latitude, longitude)`
- `idx_municipio_nome` — `CREATE INDEX idx_municipio_nome ON public.municipio USING btree (nome)`
- `uk_municipio_codigo_ibge` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_municipio_codigo_ibge ON public.municipio USING btree (codigo_ibge)`

#### `municipio_regiao`

- `municipio_regiao_pkey` *(PK)* — `CREATE UNIQUE INDEX municipio_regiao_pkey ON public.municipio_regiao USING btree (id)`

#### `pessoa`

- `pessoa_pkey` *(PK)* — `CREATE UNIQUE INDEX pessoa_pkey ON public.pessoa USING btree (id)`
- `idx_pessoa_tipo_pessoa` — `CREATE INDEX idx_pessoa_tipo_pessoa ON public.pessoa USING btree (tipo_pessoa_id)`

#### `preposto`

- `preposto_pkey` *(PK)* — `CREATE UNIQUE INDEX preposto_pkey ON public.preposto USING btree (id)`
- `uq_preposto_email_not_blank` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_preposto_email_not_blank ON public.preposto USING btree (email) WHERE ((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))`
- `uq_preposto_email_not_blank_interno` *(UNIQUE, parcial)* — `CREATE UNIQUE INDEX uq_preposto_email_not_blank_interno ON public.preposto USING btree (email, interno) WHERE ((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))`
- `uq_preposto_pessoa` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_preposto_pessoa ON public.preposto USING btree (pessoa_id)`

#### `sendpulse_contato`

- `sendpulse_contato_pkey` *(PK)* — `CREATE UNIQUE INDEX sendpulse_contato_pkey ON public.sendpulse_contato USING btree (id)`
- `idx_sendpulse_contato_bot_id` — `CREATE INDEX idx_sendpulse_contato_bot_id ON public.sendpulse_contato USING btree (bot_id)`
- `idx_sendpulse_contato_pessoa_id` — `CREATE INDEX idx_sendpulse_contato_pessoa_id ON public.sendpulse_contato USING btree (pessoa_id)`
- `idx_sendpulse_contato_status_id` — `CREATE INDEX idx_sendpulse_contato_status_id ON public.sendpulse_contato USING btree (status_id)`
- `uk_sendpulse_contato_bid_telefone` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_sendpulse_contato_bid_telefone ON public.sendpulse_contato USING btree (bot_id, telefone)`
- `uq_sendpulse_contato_bid_sid_pid` *(UNIQUE)* — `CREATE UNIQUE INDEX uq_sendpulse_contato_bid_sid_pid ON public.sendpulse_contato USING btree (bot_id, sendpulse_id, pessoa_id)`

#### `sendpulse_contato_status`

- `sendpulse_contato_status_pkey` *(PK)* — `CREATE UNIQUE INDEX sendpulse_contato_status_pkey ON public.sendpulse_contato_status USING btree (id)`

#### `tipo_audiencia`

- `tipo_audiencia_pkey` *(PK)* — `CREATE UNIQUE INDEX tipo_audiencia_pkey ON public.tipo_audiencia USING btree (id)`
- `tipo_audiencia_nome_key` *(UNIQUE)* — `CREATE UNIQUE INDEX tipo_audiencia_nome_key ON public.tipo_audiencia USING btree (nome)`

#### `tipo_diligencia_categoria`

- `tipo_diligencia_categoria_pkey` *(PK)* — `CREATE UNIQUE INDEX tipo_diligencia_categoria_pkey ON public.tipo_diligencia_categoria USING btree (id)`

#### `tipo_diligencia_categoria_tipo`

- `tipo_diligencia_categoria_tipo_pkey` *(PK)* — `CREATE UNIQUE INDEX tipo_diligencia_categoria_tipo_pkey ON public.tipo_diligencia_categoria_tipo USING btree (categoria_id, tipo_diligencia_id)`

#### `tipo_pessoa`

- `tipo_pessoa_pkey` *(PK)* — `CREATE UNIQUE INDEX tipo_pessoa_pkey ON public.tipo_pessoa USING btree (id)`
- `tipo_pessoa_codigo_key` *(UNIQUE)* — `CREATE UNIQUE INDEX tipo_pessoa_codigo_key ON public.tipo_pessoa USING btree (codigo)`

#### `tipos_diligencia`

- `tipos_diligencia_pkey` *(PK)* — `CREATE UNIQUE INDEX tipos_diligencia_pkey ON public.tipos_diligencia USING btree (id)`

#### `tribunal_municipio`

- `tribunal_municipio_pkey` *(PK)* — `CREATE UNIQUE INDEX tribunal_municipio_pkey ON public.tribunal_municipio USING btree (id)`

#### `usuario`

- `usuario_pkey` *(PK)* — `CREATE UNIQUE INDEX usuario_pkey ON public.usuario USING btree (id)`
- `uk_usuario_email` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_usuario_email ON public.usuario USING btree (email)`

#### `usuario_cliente`

- `usuario_cliente_pkey` *(PK)* — `CREATE UNIQUE INDEX usuario_cliente_pkey ON public.usuario_cliente USING btree (id)`
- `uk_usuario_cliente` *(UNIQUE)* — `CREATE UNIQUE INDEX uk_usuario_cliente ON public.usuario_cliente USING btree (usuario_id, cliente_id)`

#### `waba_checkin`

- `waba_checkin_pkey` *(PK)* — `CREATE UNIQUE INDEX waba_checkin_pkey ON public.waba_checkin USING btree (id)`
- `idx_waba_checkin_diligencia_id` — `CREATE INDEX idx_waba_checkin_diligencia_id ON public.waba_checkin USING btree (diligencia_id)`
- `idx_waba_checkin_message_id` — `CREATE INDEX idx_waba_checkin_message_id ON public.waba_checkin USING btree (waba_message_id)`

#### `waba_config`

- `waba_config_pkey` *(PK)* — `CREATE UNIQUE INDEX waba_config_pkey ON public.waba_config USING btree (id)`

#### `waba_message`

- `waba_message_pkey` *(PK)* — `CREATE UNIQUE INDEX waba_message_pkey ON public.waba_message USING btree (id)`
- `idx_waba_message_pessoa_id` — `CREATE INDEX idx_waba_message_pessoa_id ON public.waba_message USING btree (pessoa_id)`
- `idx_waba_message_status` — `CREATE INDEX idx_waba_message_status ON public.waba_message USING btree (status)`

### 6.4 Índices parciais (7)

| Tabela | Índice | Colunas | WHERE | Único |
|---|---|---|---|---|
| `advogado` | `uq_advogado_email_not_blank` | `email` | `((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))` | sim |
| `advogado` | `uq_advogado_email_not_blank_interno` | `email`, `interno` | `((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))` | sim |
| `configuracao_sistema` | `uq_configuracao_sistema_chave_ativa` | `chave` | `(ativo = true)` | sim |
| `correspondente` | `uq_correspondente_cnpj_not_blank` | `cnpj` | `((cnpj IS NOT NULL) AND (btrim((cnpj)::text) <> ''::text))` | sim |
| `diligencia` | `idx_diligencia_active_open` | `cliente_id`, `etiqueta`, `data_audiencia` | `((ativo = true) AND ((status)::text <> ALL (ARRAY[('cancelada'::character varying)::text, ('finalizada'::character varying)::text, ('recebida'::character varying)::text, ('paga'::character varying)::text])))` | não |
| `preposto` | `uq_preposto_email_not_blank` | `email` | `((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))` | sim |
| `preposto` | `uq_preposto_email_not_blank_interno` | `email`, `interno` | `((email IS NOT NULL) AND (btrim((email)::text) <> ''::text))` | sim |

---

## 7. Sequences, triggers, funções e extensões

### 7.1 Sequences (37)

| Sequence | Dono (tabela.coluna) | Tipo | Último valor | Incremento |
|---|---|---|---:|---:|
| `advogado_id_seq` | `advogado.id` | integer | 1.741 | 1 |
| `anexo_categoria_id_seq` | `anexo_categoria.id` | integer | 9 | 1 |
| `anexo_id_seq` | `anexo.id` | integer | 29.743 | 1 |
| `auto_orientacao_id_seq` | `auto_orientacao.id` | integer | 4 | 1 |
| `cliente_bookmark_id_seq` | `cliente_bookmark.id` | integer | 3 | 1 |
| `cliente_contato_pessoa_id_seq` | `cliente_contato_pessoa.id` | integer | — | 1 |
| `cliente_contrato_id_seq` | `cliente_contrato.id` | integer | 1.193 | 1 |
| `cliente_email_id_seq` | `cliente_email.id` | integer | 453 | 1 |
| `cliente_endereco_id_seq` | `cliente_endereco.id` | integer | — | 1 |
| `cliente_escritorio_id_seq` | `cliente_identificador.id` | integer | 209 | 1 |
| `cliente_id_seq` | `cliente.id` | integer | 184 | 1 |
| `configuracao_sistema_id_seq` | `configuracao_sistema.id` | integer | — | 1 |
| `correspondente_comarca_id_seq` | `correspondente_comarca.id` | integer | 6.134 | 1 |
| `correspondente_feedback_id_seq` | `correspondente_feedback.id` | integer | — | 1 |
| `correspondente_id_seq` | `correspondente.id` | integer | 1.611 | 1 |
| `diligencia_bulk_config_id_seq` | `diligencia_bulk_config.id` | integer | 1 | 1 |
| `diligencia_comentario_id_seq` | `diligencia_comentario.id` | integer | 28.406 | 1 |
| `diligencia_id_seq` | `diligencia.id` | integer | 14.725 | 1 |
| `diligencia_status_id_seq` | `diligencia_status.id` | integer | 54.610 | 1 |
| `email_queue_id_seq` | `email_queue.id` | integer | — | 1 |
| `equipe_id_seq` | `equipe.id` | integer | 154 | 1 |
| `equipe_membro_id_seq` | `equipe_membro.id` | integer | 523 | 1 |
| `estado_id_seq` | `estado.id` | integer | 40 | 1 |
| `municipio_id_seq` | `municipio.id` | integer | 5.573 | 1 |
| `municipio_regiao_id_seq` | `municipio_regiao.id` | integer | 5 | 1 |
| `pessoa_id_seq` | `pessoa.id` | integer | 5.601 | 1 |
| `preposto_id_seq` | `preposto.id` | integer | 2.395 | 1 |
| `sendpulse_contato_id_seq` | `sendpulse_contato.id` | integer | — | 1 |
| `tipo_audiencia_id_seq` | `tipo_audiencia.id` | integer | 5 | 1 |
| `tipo_diligencia_categoria_id_seq` | `tipo_diligencia_categoria.id` | integer | 6 | 1 |
| `tipo_pessoa_id_seq` | `tipo_pessoa.id` | integer | 3 | 1 |
| `tipos_diligencia_id_seq` | `tipos_diligencia.id` | integer | 24 | 1 |
| `tribunal_municipio_id_seq` | `tribunal_municipio.id` | integer | 92 | 1 |
| `usuario_cliente_id_seq` | `usuario_cliente.id` | integer | 226 | 1 |
| `waba_checkin_id_seq` | `waba_checkin.id` | integer | — | 1 |
| `waba_config_id_seq` | `waba_config.id` | integer | — | 1 |
| `waba_message_id_seq` | `waba_message.id` | integer | — | 1 |

### 7.2 Triggers (2)

- `update_usuario_updated_at` em `usuario`:

```sql
CREATE TRIGGER update_usuario_updated_at BEFORE UPDATE ON public.usuario FOR EACH ROW EXECUTE FUNCTION update_updated_at_column()
```

- `update_usuario_cliente_updated_at` em `usuario_cliente`:

```sql
CREATE TRIGGER update_usuario_cliente_updated_at BEFORE UPDATE ON public.usuario_cliente FOR EACH ROW EXECUTE FUNCTION update_updated_at_column()
```

### 7.3 Funções do projeto

**`update_updated_at_column()`** → `trigger`

```sql
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$function$
```

(As demais funções em `public` pertencem às extensões `unaccent` e `uuid-ossp`.)

### 7.4 Extensões

| Extensão | Versão |
|---|---|
| `plpgsql` | 1.0 |
| `unaccent` | 1.1 |
| `uuid-ossp` | 1.1 |

### 7.5 Views, enums nativos e partições

- Views: nenhuma (`pg_views` em `public` = 0).
- Enums nativos: nenhum (`pg_type.typtype = 'e'` = 0) — os domínios de valores são `varchar` livre com CHECK pontual (`chk_usuario_role`).
- Tabelas particionadas: nenhuma.

---

## 8. Pendências de migration — banco × código (`5a827c4`)

Comparação do banco capturado com as entidades `@Entity` do repositório no commit `5a827c4` (pós `git pull`, PRs #235–#238). O banco está no estado do dump STAGING de 2026-12-16 (equivalente ao commit `4879587`). **Nada abaixo foi aplicado** — o DDL é sugestão para revisão e aplicação manual.

### 8.1 Faltando no banco (esperado pelo código)

| # | Objeto | Origem no repositório | Situação no banco |
|---:|---|---|---|
| 1 | `cliente_identificador`: 10 colunas fiscais | `alter.sql:295-306`; entidade `ClienteIdentificador` | **ausentes** |
| 2 | `cliente.sem_retencao` | `alter.sql:308-309`; entidade `Cliente` | **ausente** |
| 3 | tabela `cliente_identificador_endereco` (+ sequence, 3 FKs, 1 UNIQUE) | `create.sql:689-708`; entidade `ClienteIdentificadorEndereco` | **ausente** |

#### 8.1.1 `cliente_identificador` — 10 colunas fiscais

| Coluna | Tipo | Nulo | Default |
|---|---|---|---|
| `fiscal_cnpj` | `character varying(20)` | sim | `—` |
| `fiscal_cpf` | `character varying(14)` | sim | `—` |
| `fiscal_razao_social` | `character varying(255)` | sim | `—` |
| `fiscal_telefone` | `character varying(20)` | sim | `—` |
| `fiscal_retem_iss` | `boolean` | sim | `false` |
| `fiscal_retem_irpj` | `boolean` | sim | `false` |
| `fiscal_retem_csll` | `boolean` | sim | `false` |
| `fiscal_retem_pis` | `boolean` | sim | `false` |
| `fiscal_retem_cofins` | `boolean` | sim | `false` |
| `fiscal_sem_retencao` | `boolean` | sim | `false` |

```sql
ALTER TABLE cliente_identificador
    ADD COLUMN IF NOT EXISTS fiscal_cnpj VARCHAR(20),
    ADD COLUMN IF NOT EXISTS fiscal_cpf VARCHAR(14),
    ADD COLUMN IF NOT EXISTS fiscal_razao_social VARCHAR(255),
    ADD COLUMN IF NOT EXISTS fiscal_telefone VARCHAR(20),
    ADD COLUMN IF NOT EXISTS fiscal_retem_iss BOOLEAN DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS fiscal_retem_irpj BOOLEAN DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS fiscal_retem_csll BOOLEAN DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS fiscal_retem_pis BOOLEAN DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS fiscal_retem_cofins BOOLEAN DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS fiscal_sem_retencao BOOLEAN DEFAULT FALSE;
```

#### 8.1.2 `cliente.sem_retencao`

| Coluna | Tipo | Nulo | Default |
|---|---|---|---|
| `sem_retencao` | `boolean` | sim | `false` |

```sql
ALTER TABLE cliente
    ADD COLUMN IF NOT EXISTS sem_retencao BOOLEAN DEFAULT FALSE;
```

#### 8.1.3 `cliente_identificador_endereco` — nova tabela

| Coluna | Tipo | Nulo | Default |
|---|---|---|---|
| `id` | `integer (serial)` | não | `nextval('cliente_identificador_endereco_id_seq')` |
| `cliente_identificador_id` | `integer` | não | `—` |
| `estado_id` | `integer` | não | `—` |
| `municipio_id` | `integer` | não | `—` |
| `logradouro` | `character varying(255)` | não | `—` |
| `numero` | `character varying(45)` | sim | `—` |
| `complemento` | `character varying(45)` | sim | `—` |
| `bairro` | `character varying(255)` | não | `—` |
| `cep` | `character varying(9)` | não | `—` |
| `ativo` | `boolean` | sim | `true` |
| `created_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` |
| `updated_at` | `timestamp without time zone` | sim | `CURRENT_TIMESTAMP` |

```sql
CREATE TABLE cliente_identificador_endereco (
    id SERIAL PRIMARY KEY,
    cliente_identificador_id INTEGER NOT NULL,
    estado_id INTEGER NOT NULL,
    municipio_id INTEGER NOT NULL,
    logradouro VARCHAR(255) NOT NULL,
    numero VARCHAR(45),
    complemento VARCHAR(45),
    bairro VARCHAR(255) NOT NULL,
    cep VARCHAR(9) NOT NULL,
    ativo BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_cliente_identificador_endereco_identificador FOREIGN KEY (cliente_identificador_id) REFERENCES cliente_identificador(id),
    CONSTRAINT fk_cliente_identificador_endereco_estado FOREIGN KEY (estado_id) REFERENCES estado(id),
    CONSTRAINT fk_cliente_identificador_endereco_municipio FOREIGN KEY (municipio_id) REFERENCES municipio(id),
    CONSTRAINT uq_cliente_identificador_endereco_id_est_mun UNIQUE (cliente_identificador_id, estado_id, municipio_id)
);
```

> **Ordem:** neste banco `cliente_identificador` já existe (rename de `cliente_escritorio` em `alter.sql:102`), então o `CREATE TABLE` acima funciona diretamente. Em base limpa, o mesmo `CREATE TABLE` do `create.sql:689-708` **falha** porque referencia `cliente_identificador` antes do rename — ver `analise-estrutural-audience-management-api.md` §9.7.
> A entidade `ClienteIdentificadorEndereco` **não** declara `@Unique` nem `onDelete` (divergência de entidade × DDL; `synchronize:false`).

#### 8.1.4 Checklist de verificação pós-migration

```sql
SELECT to_regclass('public.cliente_identificador_endereco') AS tabela_endereco;
SELECT count(*) AS colunas_fiscais FROM information_schema.columns
 WHERE table_schema='public' AND table_name='cliente_identificador'
   AND column_name IN ('fiscal_cnpj','fiscal_cpf','fiscal_razao_social','fiscal_telefone',
                        'fiscal_retem_iss','fiscal_retem_irpj','fiscal_retem_csll','fiscal_retem_pis',
                        'fiscal_retem_cofins','fiscal_sem_retencao');  -- esperado: 10
SELECT column_name FROM information_schema.columns
 WHERE table_schema='public' AND table_name='cliente' AND column_name='sem_retencao';  -- esperado: 1 linha
SELECT count(*) AS fks_endereco FROM pg_constraint WHERE conrelid='cliente_identificador_endereco'::regclass AND contype='f';  -- esperado: 3
```

### 8.2 Sobras no banco (não mapeadas nas entidades `@Entity` do commit `5a827c4`)

| Tabela.coluna | Tipo no banco | Observação |
|---|---|---|
| `correspondente_comarca.selo` | `character varying(50)`, nulo | existe só no banco; não há campo na entidade `CorrespondenteComarca` |
| `diligencia.data_inclusao` | `timestamp with time zone NOT NULL DEFAULT CURRENT_TIMESTAMP` | não mapeada em `Diligencia`; preenchida pelo default |
| `waba_checkin.created_at`, `waba_checkin.updated_at` | `timestamp without time zone`, nulo, default `CURRENT_TIMESTAMP` | existem no banco; `WabaCheckIn` não as declara |
| `usuario_cliente` (`id`, `ativo`, `created_at`, `updated_at`) e `tipo_diligencia_categoria_tipo` (`created_at`, `updated_at`) | — | tabelas de junção declaradas por `@JoinTable` só com as colunas de ligação; as colunas extras vivem só no banco (defaults) |

### 8.3 Outras divergências banco × entidades (já existentes antes do pull)

- **Nulidade:** 147 colunas são anuláveis no banco mesmo com a entidade declarando `nullable: false` (ex.: flags `cliente.*`, `timestamps`, `anexo.*`, `diligencia.*`). Os DDLs que originaram o dump não aplicaram `NOT NULL`; com `synchronize:false` o TypeORM não corrige. Nenhuma ocorrência no sentido oposto (banco NOT NULL × entidade anulável).
- **`diligencia.numero_os`** tem `UNIQUE (numero_os)` no banco (`unique_os`) — os scripts do repositório não declaram.
- **Sequences:** `cliente_identificador.id` usa `cliente_escritorio_id_seq` (nome anterior ao rename).
- **Default de `usuario.id`:** `gen_random_uuid()` no banco (o `create.sql` do repositório usa `gen_random_uuid()`; `log.id` usa `uuid_generate_v4()`).

---

## 9. Como regenerar

Esta documentação e o `diagrama-er.html` foram gerados a partir de uma captura **somente-leitura** do catálogo do PostgreSQL (`pg_class`, `pg_attribute`, `pg_constraint`, `pg_index`, `pg_sequence`, `pg_trigger`, `pg_extension`, `pg_proc` + `count(*)` por tabela) em 2026-12-19 13:23:12 UTC (10:23 -03).

Para uma foto do DDL completo do estado atual (útil ao revisar uma migration manual):

```powershell
$env:PGPASSWORD = 'root123'
pg_dump -h 192.168.0.3 -p 5432 -U root -d audience --schema-only --no-owner --no-privileges -n public > schema-atual.sql
```

Para reconectar e inspecionar:

```powershell
$env:PGPASSWORD = 'root123'
psql -h 192.168.0.3 -p 5432 -U root -d audience
# exemplos:
#   \dt                lista tabelas
#   \d+ cliente          colunas/índices/FKs da tabela
#   \d cliente_identificador
```

---

*Documento gerado em 2026-12-19 13:23:12 UTC (10:23 -03) a partir do banco `audience` (PostgreSQL 16.16).*
