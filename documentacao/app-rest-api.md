# EZ-Doc — Chamadas REST do Aplicativo

Documento gerado a partir de `documentacao/EZDOC_Implementacao/openapi.yaml` (OpenAPI 3.1.0, versão 0.1.0), do cliente/contrato `audience-management-app/shared/src/br/com/ezdoc/audience/data/EzDocApi.kt` (`EzRoutes`), dos controllers/telas do app e dos exemplos em `documentacao/EZDOC_Implementacao/exemplos/`.

> **URL base:** todas as rotas vivem sob **`URLROOT/app-api/v1`** (`servers: /app-api/v1` no OpenAPI). Nos exemplos abaixo, `URLROOT` representa o host/origem do ambiente (ex.: `https://api.exemplo.ezdoc.br`).
>
> **Autenticação:** operações protegidas usam `Authorization: Bearer <accessToken>` (esquema `Sessao`) ou, na Web, cookie de sessão HttpOnly + `X-CSRF-Token` (esquema `WebCookie`/`Csrf`). Operações restritas usam `Authorization: Bearer <restrictedToken>` (esquema `Restrita`) e a redefinição de senha usa `Authorization: Bearer <resetToken>` (esquema `Redefinicao`).
>
> **Formato de dados:** JSON UTF-8 (`Content-Type: application/json`), exceto download binário U06 e upload de blocos U02 (corpo binário). Erros usam o modelo `Problem` (RFC 7807 estendido), com `Content-Type: application/problem+json`.
>
> **Observação sobre o cliente atual:** o app Android/iOS/Web em validação usa `MockEzDocApi` local; os paths abaixo são exatamente os de `EzRoutes` e serão usados pelo cliente HTTP real. Endpoints marcados como "contrato previsto" existem no contrato OpenAPI mas ainda não têm chamada direta na UI atual.
> **IDs:** todos os IDs de entidades persistidas em tabelas do banco (id, eventId, sessionId, accountId, personId, offerId, paymentId, uploadId, fileId, threadId, messageId, requestId, noticeId, targetId etc.) são **inteiros (`integer/int64`, BIGINT identity)** — tanto em payloads quanto em parâmetros de path/query e respostas. Permanecem UUID apenas os identificadores que não são IDs de tabela: `X-Request-Id`, `Idempotency-Key`, `Problem.traceId` (correlação/transporte) e `installationId` (identificador aleatório da instalação gerado pelo cliente).

## 0.0 Auditoria de completude (varredura do app em 18/12/2026)

- **Escopo varrido:** 232 arquivos de código/configuração em `shared/src`, `shared/src@android`, `shared/src@ios`, `shared/src@jvm`, `shared/src@wasmJs`, `androidApp/src`, `iosApp/src`, `desktopApp/src`, `webApp/src` e `webApp/resources` (excluindo `build/`, `deployweb/`, `tmp/`, `quality/`, `tools/` e `test-suite/results`).
- **Não existe cliente HTTP real no app atual:** não há Ktor/OkHttp/URLSession/HttpClient/fetch/XMLHttpRequest/WebSocket em nenhum módulo; o app usa `MockEzDocApi` em memória. As únicas URLs externas são o link de sala online (`https://...` validado em `EventDetailController`/`EventDetailScreen`) e o `Intent.ACTION_SEND` do compartilhamento Android (`EzShare.android.kt`); isso não é REST.
- **Fonte das rotas REST:** o objeto `EzRoutes` em `shared/src/br/com/ezdoc/audience/data/EzDocApi.kt` contém 47 padrões de rota (29 constantes literais + 18 funções com parâmetros de path); todas as 47 existem no OpenAPI. O OpenAPI tem **59 paths / 67 operações** e este documento cobre todas as 67.
- **Lacuna encontrada no `EzRoutes` (código do app, não no contrato):** 12 paths do OpenAPI não estão representados como rotas em `EzRoutes` (embora estejam documentados no OpenAPI e vários estejam em comentários de `EzDocApi`): `/contacts`, `/contacts/links`, `/contacts/lookup`, `/contacts/search`, `/files/{fileId}/content`, `/finance/mail/{mailId}`, `/me/installations/{installationId}/appearance`, `/me/push/{installationId}`, `/people/{personId}/requests/{requestId}/responses`, `/uploads/{uploadId}`, `/uploads/{uploadId}/chunks/{offset}`, `/uploads/{uploadId}/complete`. Quando o cliente Ktor real for implementado, `EzRoutes` precisará dessas rotas.
- **Métodos de `EzDocApi` sem chamada na UI atual:** `searchPeople`, `minutes`, `coverageAlert`, `permissions`, `validateTeam`, `offerDraft` e `readAll`. Além disso, `eventsOfDay`, `locationSample`, `offerDraft`, `permissions` e `validateTeam` são auxiliares locais/mock sem path REST no OpenAPI (não são chamadas HTTP). Operações OpenAPI previstas mas não chamadas diretamente pela UI atual estão marcadas como "contrato previsto" nas seções abaixo (E09, E11, N03, P09, W01/W02, U00–U06, N06/N07, F07, A02).
- **Como a coluna "Onde é usado no app" foi montada:** mapeamento das chamadas `api.*` nos controllers/telas + `EzDocApi`/`EzRoutes` + OpenAPI + exemplos; quando a UI não chama diretamente, o texto diz explicitamente.

## 0. Convenções comuns

### 0.1 Headers comuns

| Header | Onde | Obrigatório | Descrição |
|---|---|---|---|
| `X-App-Platform` | header | sim (exceto onde indicado) | Plataforma do app: `ANDROID`, `IOS`, `WEB`, `WINDOWS`, `MACOS` ou `LINUX`. |
| `X-App-Channel` | header | sim | Canal do app: `PRODUCTION` ou `TEST`. |
| `X-App-Version` | header | sim | Versão instalada (`versionName`), ex.: `0.5.0`. |
| `X-App-Build` | header | sim | Número de build/versionCode inteiro (>= 1). |
| `X-Request-Id` | header | sim | UUID novo por tentativa de transporte; usado para correlação e logs. |
| `Authorization` | header | conforme segurança | `Bearer <accessToken>` (Sessao) ou `<restrictedToken>`/`<resetToken>` nos fluxos restritos. |
| `Idempotency-Key` | header | nas operações mutáveis indicadas | UUID da intenção; reutilizar a mesma chave ao repetir após falha de transporte. |
| `If-Match` | header | nas operações com concorrência otimista indicadas | Revisão/ETag atual do recurso (ex.: `Team.revision`, `Offer.revision`, `summary.revision`). |
| `Content-Type` | header | quando há corpo JSON | `application/json`. |

### 0.2 Segurança (security schemes)

| Esquema | Como enviar | Quando se aplica |
|---|---|---|
| `Sessao` | `Authorization: Bearer <accessToken>` | App nativo (Android/iOS) autenticado; a maioria das rotas protegidas. |
| `WebCookie` | Cookie de sessão HttpOnly emitido no login Web (mesma origem) | App Web; operações mutáveis exigem também `Csrf`. |
| `Csrf` | Header `X-CSRF-Token` com `csrfToken` devolvido em `WebSession` | Requisições mutáveis na Web. |
| `Restrita` | `Authorization: Bearer <restrictedToken>` | Conta em `FIRST_ACCESS` ou `SUPPLEMENT` nas operações permitidas (A03, P08, uploads de complemento etc.). |
| `Redefinicao` | `Authorization: Bearer <resetToken>` | Etapa final de redefinição de senha (A06). |

### 0.3 Modelo de erro — `Problem`

```json
{
  "type": "https://ezdoc.example/problems/validation",
  "title": "Requisição inválida",
  "status": 422,
  "code": "INVALID_FILTER",
  "traceId": "11111111-1111-4111-8111-111111111111",
  "detail": "O filtro informado é inválido.",
  "errors": [
    {
      "path": "status",
      "code": "INVALID_ENUM",
      "message": "Valor não permitido."
    }
  ],
  "currentRevision": 3,
  "retryAfterSeconds": 30
}
```

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `type` | `string` | sim | Tipo do problema (URI de referência do erro). |
| `title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `status` | `integer(int64)` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `code` | `string` | sim | Código de erro de negócio ou código de verificação, conforme o contexto. |
| `traceId` | `string(uuid)` | sim | Identificador de correlação da requisição para suporte/logs. |
| `detail` | `string` | não | Detalhe legível adicional do erro. |
| `errors` | `array<FieldIssue>` | não | Lista de problemas de validação por campo. |
| `errors[].path` | `string` | sim | Caminho do campo/arquivo com problema de validação. |
| `errors[].code` | `string` | sim | Código de erro de negócio ou código de verificação, conforme o contexto. |
| `errors[].message` | `string` | sim | Mensagem textual/erro legível. |
| `currentRevision` | `integer(int64)` | não | Revisão atual do recurso no servidor, usada para resolver conflitos. |
| `retryAfterSeconds` | `integer(int64)` | não | Segundos de espera sugeridos antes de nova tentativa. |

Os códigos HTTP de erro aparecem em cada operação; o corpo segue este modelo `Problem` (campos opcionais podem ser omitidos conforme o erro).

### 0.4 Índice de operações

| Op | Método | URL | Fase | Onde é usado (resumo) | O que deve devolver |
|---|---|---|---|---|---|
| V01 | GET | `URLROOT/app-api/v1/app/version` | 1 | Boot do app / `VersionGate` (`shell/VersionRules.kt`, T01–T02) antes de qualquer tela; chamada por `GET /app/version`. | Verificar se a versão instalada é compatível antes de liberar login/Shell. Deve devolver `VersionPolicy` com a versão/build exigidos, URL de atualização e política; divergência/política ausente/indisponível bloqueia a tela (T02). |
| V02 | GET | `URLROOT/app-api/v1/app/config` | 1 | Carregada por `HomeController`, `AgendaController`, `EventDetailController`, `CheckInController`, `CoverageStatusController`, `LocationCheckController`, `ChatThreadsController`, `ConversationController`, `DeliverySettingsController`, `InboxController`, `OfferDetailController`, `OffersController`, `PaymentDetailController`, `MinutesReceiptController`, `SubmitMinutesController`, `ProfileController`, `AttendanceBoardController`, `TeamEditorController` (config global do app). | Obter parâmetros e flags do servidor (prazos, janela de oferta, GPS/chat habilitados, raio, formatos, fuso). Deve devolver `Config`; o app usa esses valores para regras de tempo, limites e funcionalidades. |
| V03 | GET | `URLROOT/app-api/v1/sync` | 1 | `ConversationScreen` (sincronização de mensagens) e fluxo de sync global; cursor por usuário. | Buscar alterações autorizadas desde o último cursor (invalidação de caches e eventos de cobertura). Deve devolver `Sync` com cursor, áreas invalidadas e `serverTime`; 410 CURSOR_EXPIRED exige recarregar base. |
| A10 | POST | `URLROOT/app-api/v1/auth/register` | 1 | — | Cadastrar conta do app (aguardando aprovação) |
| A01 | POST | `URLROOT/app-api/v1/auth/login` | 1 | Tela de login `LoginController` (CPF/senha, T04); usado também ao retornar de logout/DeviceUnlock. | Autenticar com CPF e senha e descobrir o estado da conta. Deve devolver `LoginResult`: AUTHORIZED com sessão; FIRST_ACCESS com token restrito; SUPPLEMENT/PENDING/REJECTED/SUSPENDED com motivo/pedido (telas T05/T08). |
| A02 | POST | `URLROOT/app-api/v1/auth/refresh` | 1 | Renovação de sessão no cliente HTTP (interceptor de auth) — previsto no contrato; o mock atual não chama esta rota diretamente. | Rotacionar access/refresh token de uma sessão nativa sem pedir login novamente. Deve devolver `NativeSession` com novo accessToken/refreshToken; falha derruba a sessão para login. |
| A03 | POST | `URLROOT/app-api/v1/auth/first-password` | 1 | Tela `FirstPasswordScreen` / `FirstPasswordController` (T05, Pedro). | Substituir a senha inicial no primeiro acesso e obter a sessão definitiva. Deve devolver `Session` (NativeSession no app) e liberar a Shell; senha fraca/expirada retorna erro. |
| A04 | POST | `URLROOT/app-api/v1/auth/recovery` | 1 | Tela `RecoveryScreen` / `RecoveryController` (T06), canais E-mail ou WhatsApp (R-09). | Solicitar ou reenviar código de recuperação de acesso. Deve devolver `RecoveryAck` com challengeId, validade e próximo reenvio; não revela se o CPF existe (mensagem genérica). |
| A05 | POST | `URLROOT/app-api/v1/auth/recovery/verify` | 1 | Tela `ResetPasswordScreen` / `ResetPasswordController` (T07), etapa Validar código. | Validar o código de 6 dígitos enviado por e-mail/WhatsApp. Deve devolver `ResetProof` (resetToken e expiração) para a etapa de nova senha; código errado/expirado retorna 422/410. |
| A06 | POST | `URLROOT/app-api/v1/auth/recovery/reset` | 1 | Tela `ResetPasswordScreen` / `ResetPasswordController` (T07), etapa Nova senha. | Trocar a senha usando o resetToken e revogar sessões anteriores. Deve devolver 204 (sem corpo) e voltar ao login; senha fraca/token expirado retornam 422/410. |
| A07 | DELETE | `URLROOT/app-api/v1/auth/sessions/current` | 1 | Fluxo de logout (`WorkspaceController`/Meu perfil → Sair da conta / sair da sidebar), botão Sair. | Encerrar a sessão atual do app/navegador e revogar tokens/refresh/push vinculados. Deve devolver 204 e limpar credenciais/dados privados locais; na Web remove cookie. |
| A08 | GET | `URLROOT/app-api/v1/auth/sessions` | 1 | Tela `SessionsScreen` / `SessionsController` (Meu perfil → Sessões e dispositivos). | Listar as sessões/dispositivos do próprio CPF, marcando a atual. Deve devolver `Sessions` com itens (sessionId, plataforma, rótulo, último acesso, current) e paginação. |
| A09 | DELETE | `URLROOT/app-api/v1/auth/sessions/{sessionId}` | 1 | Tela `SessionsScreen` / `SessionsController` → Encerrar em outra sessão. | Revogar outra sessão do mesmo CPF (não a atual). Deve devolver 204; 409 CURRENT_SESSION se tentar encerrar a atual; 404 se desconhecida. |
| W01 | GET | `URLROOT/app-api/v1/auth/web/session` | 1 | Contrato Web (restauração de sessão em recarga/nova aba) — não chamado pelo app nativo Android/iOS. | Restaurar a sessão Web via cookie HttpOnly da mesma origem. Deve devolver `WebSession` (sessionId, accountId, expiresAt, csrfToken) ou 401 NO_WEB_SESSION. |
| W02 | POST | `URLROOT/app-api/v1/auth/web/renew` | 1 | Contrato Web (renovação de sessão Web) — não chamado pelo app nativo. | Renovar a sessão Web ainda válida usando cookie + CSRF, coordenando abas. Deve devolver `WebSession`; falha exige novo login. |
| P01 | GET | `URLROOT/app-api/v1/me` | 1 | Chamada transversal `api.me()` em Shell/Workspace, Home, Agenda, EventDetail, CheckIn, Coverage, Location, Chat, Contacts, PersonRecord, Finance, Minutes, Notifications, Offers, Profile, Team (identidade, status e permissões do usuário logado). | Obter o perfil do usuário autenticado e suas capacidades (finance, offers, contacts), status da conta e revisão. Deve devolver `Self`; é a base para liberar/restaurar a Shell após login/recuperação. |
| P02 | GET | `URLROOT/app-api/v1/people/{personId}` | 1 | Chamada `api.person(personId)` em Agenda/Home/EventDetail/AttendanceBoard/TeamEditor/PersonRecord/Minutes/Notifications/Inbox quando precisam exibir ou vincular uma pessoa. | Obter a ficha resumida/acessível de uma pessoa (contato, documento, histórico, pedido pendente). Deve devolver `PersonDetail`; 404 PERSON_UNAVAILABLE se não acessível. |
| P03 | POST | `URLROOT/app-api/v1/contacts/search` | 1 | `DirectoryController` (Meus contatos: busca/filtro) e `TeamEditorController` (seleção de participantes). | Pesquisar apenas nos próprios contatos/entre pessoas permitidas por nome ou CPF, com filtro de status e paginação. Deve devolver `Contacts` (itens + total + nextCursor). |
| P04 | POST | `URLROOT/app-api/v1/contacts/lookup` | 1 | `ContactLookupController` e `NewPersonController` (Adicionar contato → Consultar CPF). | Consultar um CPF válido para saber se é novo, já vinculado, da própria conta ou existente. Deve devolver `LookupResult` com result e, quando existente, `person` + lookupId/expiração; não lista pessoas fora da agenda privada. |
| P05 | POST | `URLROOT/app-api/v1/contacts/links` | 1 | `ContactLookupController` / `NewPersonController` ao confirmar "Adicionar aos contatos" para pessoa existente. | Vincular um cadastro existente (lookupId) aos contatos do usuário. Deve devolver `Contact` (201) com o vínculo criado; 409 CONTACT_CHANGED/410 LOOKUP_EXPIRED. |
| P06 | POST | `URLROOT/app-api/v1/contacts` | 1 | `NewPersonController` (Novo cadastro para análise da EZ-Doc, T24). | Criar uma pessoa nova a partir do formulário e vinculá-la em análise. Deve devolver `PersonDetail` (201) com status pendente; 409 CPF_EXISTS em disputa, 410 LOOKUP_EXPIRED. |
| P07 | DELETE | `URLROOT/app-api/v1/contacts/{personId}` | 1 | `PersonRecordController` → Remover dos contatos (diálogo de confirmação). | Remover apenas o vínculo privado do contato, preservando conta, histórico e compromissos. Deve devolver 204; exige If-Match com a revisão do vínculo (409 LINK_CHANGED se mudou). |
| P08 | POST | `URLROOT/app-api/v1/people/{personId}/requests/{requestId}/responses` | 1 | `AccountStatusController` (T08 Renata → Responder exigência) e `PersonRecordController` (ficha com pedido pendente/T25). | Responder à exigência de complementação (texto e/ou uploadIds) para o pedido autorizado. Deve devolver `ReviewReceipt` (202) com requestId/status/receivedAt; 409 REQUEST_CLOSED/422 EVIDENCE_REQUIRED. |
| P09 | GET | `URLROOT/app-api/v1/me/installations/{installationId}/appearance` | 1 | Contrato previsto (leitura da preferência de aparência desta instalação); `ProfileController` chama diretamente `api.appearancePreference(dark)` (PUT P10) e o mock atual não consulta P09. | Buscar a preferência de aparência (Light/Dark) salva para esta instalação. Deve devolver `Appearance` ou 204 quando não houver preferência; prevalece escolha local explícita mais recente. |
| P10 | PUT | `URLROOT/app-api/v1/me/installations/{installationId}/appearance` | 1 | `ProfileController.persistTheme(dark)` (Meu perfil → Aparência → Claro/Escuro), via `api.appearancePreference(dark)`. | Gravar a escolha explícita de tema (somente o modo LIGHT/DARK, não a paleta) para a instalação. Deve devolver `Appearance`; erro não deve alterar a preferência local. |
| E01 | GET | `URLROOT/app-api/v1/home` | 1 | `HomeController` (Tela Início): próximo compromisso, pauta de hoje, atas pendentes, ofertas, não lidas e valores a receber. | Obter o resumo pessoal da Home (next, today, pendingMinutes, offersCount, unreadCount, receivableCents, serverTime). Deve devolver `Home` com dados pessoais permitidos. |
| E02 | GET | `URLROOT/app-api/v1/agenda/calendar` | 1 | `AgendaController` (Pauta/calendário: marcadores do mês e próximas datas). | Obter o calendário do mês solicitado (dias com totais/pendências e próximas datas). Deve devolver `Calendar` (month, days, upcoming). |
| E03 | GET | `URLROOT/app-api/v1/events` | 1 | `AgendaController` / `AgendaScreen.eventsOfDay` (Pauta e filtro de pendências/atas). | Listar compromissos da pauta (por período/filtro/paginação). Deve devolver `Events` (itens `EventRow`, total, nextCursor); datas inclusivas, ordena por início/id. |
| E04 | GET | `URLROOT/app-api/v1/events/{eventId}` | 1 | `EventDetailController` (Detalhes do compromisso), `CheckInController`, `CoverageStatusController`, `LocationCheckController`, `MinutesReceiptController`, `SubmitMinutesController`, `InboxController`, `OfferHistoryController`, `AttendanceBoardController`, `TeamEditorController`. | Obter o detalhe completo do compromisso e as ações autorizadas para o usuário (rights, team, attendance, minutes, coverage). Deve devolver `Event`; 404 EVENT_UNAVAILABLE se não acessível. |
| E05 | GET | `URLROOT/app-api/v1/events/{eventId}/team` | 1 | `EventDetailController`, `AttendanceBoardController` e `TeamEditorController` (Equipe do compromisso / presenças). | Consultar a equipe do compromisso (participantes, papéis, presença e histórico permitido). Deve devolver `Team` (revision, mode, owner, participants, editable, changes); restrito ao correspondente autorizado. |
| E06 | PUT | `URLROOT/app-api/v1/events/{eventId}/team` | 1 | `TeamEditorController` → Salvar equipe/revisão (T14/T15) no evento. | Substituir toda a composição da equipe (modo TEAM/SOLO, advogados, prepostos, líderes) aplicando regras de papéis e conflitos. Deve devolver `Team` atualizado; exige If-Match (409 TEAM_LOCKED/422 INVALID_TEAM). |
| E07 | POST | `URLROOT/app-api/v1/events/{eventId}/check-ins` | 1 | `CheckInController` / `EventDetailController` → Confirmar presença (T16 online/sem localização; sem GPS F2). | Registrar a própria presença sem GPS (declaração/online). Deve devolver `CheckReceipt` (201 na primeira vez, 200 se já existia); 409 GPS_REQUIRED em presencial com F2. |
| E08 | POST | `URLROOT/app-api/v1/events/{eventId}/finish` | 1 | `FinishController` / `EventDetailController` → Concluir atendimento (T17). | Encerrar efetivamente o atendimento, congelar presenças, gravar endedAt e calcular minutesDueAt. Deve devolver `Event` atualizado; 409 MISSING_PENDING quando falta confirmar ausente, 409 NOT_STARTED se antes do início. |
| E09 | GET | `URLROOT/app-api/v1/events/{eventId}/minutes` | 1 | Contrato previsto (consulta de ata por `GET /events/{eventId}/minutes`); a UI atual obtém estado/recibo via `api.event(eventId)` em `SubmitMinutesController`/`MinutesReceiptController` e o mock responde localmente — não há chamada direta a E09 no cliente atual. | Consultar estado e protocolo da ata do evento (pendente/enviada, prazo, recibo). Deve devolver `MinutesView` (eventId, status, dueAt, canSend, receipt). |
| E10 | POST | `URLROOT/app-api/v1/events/{eventId}/minutes` | 1 | `SubmitMinutesController` → Confirmar envio da ata (T18/T19). | Protocolar a primeira ata válida (uploadId), encerrando a pendência para todos. Deve devolver `MinutesReceipt` (201) com protocolo, autor e arquivo; 409 MINUTES_ALREADY_SENT/EVENT_NOT_FINISHED. |
| E11 | POST | `URLROOT/app-api/v1/events/{eventId}/coverage-alerts` | 1 | Contrato previsto (T35 Cobertura/alerta de ausência coletiva); a UI atual lê `coverageAlert` do próprio `Event` em `CoverageStatusController` e não chama POST /coverage-alerts diretamente. O mock e os testes unitários cobrem a operação. | Solicitar conferência de ausência coletiva enviando a revisão do agendamento; registrar incidente/alerta quando não houver confirmações. Deve devolver `CoverageResult` (state, checkedAt, incidentId). |
| O01 | GET | `URLROOT/app-api/v1/offers` | 1 | `OffersController` e `HomeController` (Ofertas disponíveis; contagem na Home). | Listar convites ativos do usuário em ordem de expiração, com paginação. Deve devolver `Offers` com itens `Offer` (termos, validade, status) e nextCursor. |
| O02 | GET | `URLROOT/app-api/v1/offers/{offerId}` | 1 | `OfferDetailController`, `TeamEditorController`, `InboxController`/`DeliverySettingsController` ao abrir uma oferta (inclusive por notificação). | Obter termos, validade, equipe/status de uma oferta específica. Deve devolver `Offer`; a revision é base para O04/O05; 404 OFFER_UNAVAILABLE. |
| O03 | GET | `URLROOT/app-api/v1/offers/history` | 1 | `OfferHistoryController` (Histórico de ofertas: abas Todas/Abertas/Aceitas/Recusadas/Expiradas). | Listar o histórico pessoal de ofertas com filtro opcional de status e paginação (ordem de recebimento decrescente). Deve devolver `Offers`; omitir status = Todas. |
| O04 | POST | `URLROOT/app-api/v1/offers/{offerId}/accept` | 1 | `TeamEditorController` → Aceitar oferta (revisão da equipe / T28). | Aceitar a oferta com a equipe escolhida (TeamInput) dentro da validade e gerar o compromisso na pauta. Deve devolver `Accepted` (offerId, eventId, acceptedAt); 410 OFFER_EXPIRED/409 ALREADY_ASSIGNED/422 INVALID_TEAM. |
| O05 | POST | `URLROOT/app-api/v1/offers/{offerId}/decline` | 1 | `OfferDetailController` → Recusar oferta (com confirmação). | Recusar a oferta e liberar a vez seguinte. Deve devolver `Offer` atualizado (status DECLINED); 409 OFFER_DECIDED/410 OFFER_EXPIRED. |
| F01 | GET | `URLROOT/app-api/v1/finance/payments` | 1 | `StatementController` (Financeiro → Resumo/Lançamentos; abas Todos/Pagos; período 7/15/30/90 dias) e `HomeController`/`MailRequestsController`. | Listar o extrato pessoal do período, com totais antes da filtragem de status. Deve devolver `Statement` (items `Payment`, receivableCents, paidCents, período, paginação); 403 FINANCE_DENIED se sem acesso. |
| F02 | GET | `URLROOT/app-api/v1/finance/payments/{paymentId}` | 1 | `PaymentDetailController` (detalhe do lançamento/comprovante), `MailRequestsController`, `InboxController`. | Obter um lançamento específico e dados para exibição/compartilhamento do comprovante. Deve devolver `Payment`; 404 PAYMENT_UNAVAILABLE. |
| F03 | GET | `URLROOT/app-api/v1/finance/days` | 1 | `MailRequestsController` (Financeiro → resumo diário/seleção de dia). | Listar os dias que possuem movimentação do favorecido. Deve devolver `BillingDates` (days, nextCursor). |
| F04 | POST | `URLROOT/app-api/v1/finance/mail/preview` | 1 | `MailRequestsController` → Prévia de "Solicitar por e-mail" / "Solicitar resumo do dia". | Montar a prévia do comprovante ou resumo diário sem disparar e-mail. Deve devolver `MailPreview` (selection, destination, payments, totalCents, revision); 422 NO_EMAIL/409 UNPAID/404 NO_ENTRIES. |
| F05 | POST | `URLROOT/app-api/v1/finance/mail` | 1 | `MailRequestsController` → Confirmar "Solicitar envio" (protocolo/fila). | Enfileirar o envio do comprovante/resumo ao e-mail cadastrado usando a seleção e a revisão da prévia. Deve devolver `MailRequest` (202) com protocolo/status; 409 MAIL_EXISTS/UNPAID. |
| F06 | GET | `URLROOT/app-api/v1/finance/mail` | 1 | `MailRequestsController` e `StatementController` (fila e histórico de solicitações de e-mail). | Listar a fila/histórico de solicitações de e-mail do próprio usuário. Deve devolver `MailRequests` (itens `MailRequest`, nextCursor). |
| F07 | GET | `URLROOT/app-api/v1/finance/mail/{mailId}` | 1 | Detalhe/protocolo de uma solicitação de e-mail (previsto no contrato; a UI atual já recebe o objeto na fila de F06). | Consultar protocolo e estado de uma solicitação de e-mail específica. Deve devolver `MailRequest`; 404 MAIL_UNAVAILABLE. |
| U00 | GET | `URLROOT/app-api/v1/files/policy` | 1 | Contrato de upload de arquivos (Ata/RequestForm/Chat). No cliente Android atual o seletor/câmera reais obtêm o arquivo e o mock simula o vínculo; estas rotas serão usadas quando o cliente HTTP real for ligado. | Consultar formatos/MIME/câmera, múltiplos arquivos e tamanho máximo para a finalidade/alvo. Deve devolver `FilePolicy`; 403 TARGET_DENIED. |
| U01 | POST | `URLROOT/app-api/v1/uploads` | 1 | Contrato de upload (mesma observação de U00). | Reservar um upload para a finalidade (MINUTES/SUPPLEMENT/CHAT) informando nome/MIME/tamanho. Deve devolver `Upload` (201) com id, estado OPEN, nextOffset/chunkBytes; 413/415/403. |
| U02 | PUT | `URLROOT/app-api/v1/uploads/{uploadId}/chunks/{offset}` | 1 | Contrato de upload em blocos (mesma observação de U00). | Enviar um bloco do arquivo a partir do offset em bytes com X-Chunk-SHA256. Deve devolver `Upload` atualizado; 409 OFFSET_MISMATCH/410 UPLOAD_EXPIRED/422 BAD_DIGEST. |
| U03 | GET | `URLROOT/app-api/v1/uploads/{uploadId}` | 1 | Contrato de upload (consulta de progresso/retomada; mesma observação de U00). | Consultar o upload (estado OPEN/SCANNING/READY/REJECTED, nextOffset, arquivo). Deve devolver `Upload`; 410 UPLOAD_EXPIRED. |
| U05 | DELETE | `URLROOT/app-api/v1/uploads/{uploadId}` | 1 | Contrato de upload (cancelar temporário; mesma observação de U00). | Cancelar um upload temporário ainda não vinculado. Deve devolver 204; 409 ALREADY_LINKED. |
| U04 | POST | `URLROOT/app-api/v1/uploads/{uploadId}/complete` | 1 | Contrato de upload (finalização/análise; mesma observação de U00). | Finalizar os bytes enviados com SHA-256 total e iniciar a verificação. Deve devolver `Upload` (202) em análise; 409 INCOMPLETE/422 BAD_DIGEST/415 TYPE_DENIED. |
| U06 | GET | `URLROOT/app-api/v1/files/{fileId}/content` | 1 | Contrato de download autenticado de arquivo (comprovantes/documentos/ata; mesma observação de U00). | Baixar o conteúdo binário do arquivo após nova verificação de vínculo. Deve devolver 200 com bytes e Content-Disposition seguro; 403 FILE_DENIED/404 FILE_UNAVAILABLE. |
| N01 | GET | `URLROOT/app-api/v1/notifications` | 1 | `InboxController` e `WorkspaceController` (Central de notificações e contador de não lidas). | Listar notificações do usuário (mais recentes primeiro), com contador de não lidas e paginação; opcionalmente localizar uma notificação por noticeId. Deve devolver `Notices` (items, nextCursor, unread, highWatermark). |
| N02 | PUT | `URLROOT/app-api/v1/notifications/{noticeId}/read` | 1 | `InboxController` / `DeliverySettingsController` ao tocar em uma notificação. | Marcar uma notificação própria como lida. Deve devolver `Unread` (novo contador); 404 NOTICE_UNKNOWN. |
| N03 | PUT | `URLROOT/app-api/v1/notifications/read` | 1 | Contrato previsto; a UI "Marcar todas como lidas" (T33) hoje percorre N02 (`api.readNotice`) para cada aviso em `InboxController.markAll`, sem chamar `api.readAll()`. | Marcar como lidas todas as notificações já recebidas até o highWatermark informado. Deve devolver `Unread` (contador restante). |
| N04 | GET | `URLROOT/app-api/v1/me/notification-preferences` | 1 | `DeliverySettingsController` (Notificações e entrega) e `ProfileController`. | Obter as preferências de notificação por assunto e o estado de habilitação da instalação. Deve devolver `Preferences` (agenda, offers, registration, messages, installationEnabled, revision). |
| N05 | PUT | `URLROOT/app-api/v1/me/notification-preferences` | 1 | `DeliverySettingsController` → alternar um dos 4 assuntos (Notificações e entrega). | Salvar as preferências por assunto (com If-Match da revision). Deve devolver `Preferences` atualizado; conflito de revisão retorna 409; erro não altera a UI (preset prefs_save_fails). |
| N06 | PUT | `URLROOT/app-api/v1/me/push/{installationId}` | 1 | Registro de push nativo/Web (FCM/APNs/WebPush) — contrato previsto; o mock atual simula permissão/toque sem registrar token remoto. | Registrar/atualizar o token de push autorizado para a instalação. Deve devolver 204; valida que o installationId da URL coincide com sessão e corpo (422 INVALID_SUBSCRIPTION). |
| N07 | DELETE | `URLROOT/app-api/v1/me/push/{installationId}` | 1 | Desativação de push da instalação — contrato previsto (mesma observação de N06). | Desativar entregas de push nesta instalação; a central de notificações continua disponível. Deve devolver 204. |
| G01 | GET | `URLROOT/app-api/v1/events/{eventId}/location` | 2 | `LocationCheckController` (T36 — tela Presença/check-in presencial, ao abrir/localizar). | Obter o destino e a política de precisão do check-in presencial (coordenadas, raio, idade máxima, precisão máxima). Deve devolver `GeoContext`; 409 ONLINE_EVENT/403 FEATURE_DISABLED. |
| G02 | POST | `URLROOT/app-api/v1/events/{eventId}/location-check-ins` | 2 | `LocationCheckController` → Confirmar check-in com GPS ou justificativa manual (T36). | Confirmar presença presencial com leitura GPS ou check-in manual justificado, recalculando a distância no servidor. Deve devolver `CheckReceipt` (201/200 com recibo); 422 JUSTIFICATION_REQUIRED/STALE_POSITION/409 CHECK_CLOSED. |
| C01 | GET | `URLROOT/app-api/v1/chat/threads` | 2 | `ChatThreadsController` (lista de conversas: Atendimento geral + por compromisso) e `ConversationController` (`api.chatThreads` para validar thread). | Listar conversas permitidas (geral e por compromisso) com contadores de não lidas e último horário. Deve devolver `Threads` (items `Thread`, nextCursor); 403 FEATURE_DISABLED/THREAD_REVOKED. |
| C02 | GET | `URLROOT/app-api/v1/chat/threads/{threadId}/messages` | 2 | `ConversationController` → carregar histórico e sincronizar mensagens (T38). | Obter mensagens da conversa (página anterior via before/nextCursor ou alterações via since/syncCursor; nunca ambos). Deve devolver `Messages` (items `Message`, nextCursor, syncCursor); 403 THREAD_REVOKED/422 INVALID_CURSOR. |
| C03 | POST | `URLROOT/app-api/v1/chat/threads/{threadId}/messages` | 2 | `ConversationController` → enviar mensagem de texto e/ou anexo (T38). | Enviar mensagem para a conversa (texto e/ou uploadId já concluído), com Idempotency-Key. Deve devolver `Message` (201) com id, ThreadId, autor, estado e anexo; 422 EMPTY_MESSAGE/403 THREAD_REVOKED. |
| C04 | PUT | `URLROOT/app-api/v1/chat/threads/{threadId}/read` | 2 | `ConversationController` → marcar conversa como lida ao abrir/receber mensagens. | Avançar o marcador de leitura até a mensagem visível (nunca retrocede). Deve devolver 204 (sem corpo); 403 THREAD_REVOKED. |

## Shell e sessão

### V01 · `GET URLROOT/app-api/v1/app/version` — Obter a versão ativa antes de qualquer ação

- **Fase:** 1 · **Escopo:** `P` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:** Boot do app / `VersionGate` (`shell/VersionRules.kt`, T01–T02) antes de qualquer tela; chamada por `GET /app/version`.
- **Para que serve / o que deve devolver:** Verificar se a versão instalada é compatível antes de liberar login/Shell. Deve devolver `VersionPolicy` com a versão/build exigidos, URL de atualização e política; divergência/política ausente/indisponível bloqueia a tela (T02).
- **Regra/contrato (OpenAPI):** Sem cache. Política ausente, inválida ou indisponível bloqueia com repetição. Sem redirecionamento automático. O servidor usa configuração de ambiente para separar produção e testes. 503 VERSION_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `platform` | query | sim | `Platform (enum[ANDROID, IOS, WEB, WINDOWS, MACOS, LINUX])` | Plataforma que está chamando (ANDROID, IOS, WEB, WINDOWS, MACOS ou LINUX). |
| `channel` | query | sim | `Channel (enum[PRODUCTION, TEST])` | Canal do app (PRODUCTION ou TEST). |

_Headers comuns desta operação (ver §0.1): `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Obter a versão ativa antes de qualquer ação | `VersionPolicy` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`VersionPolicy`):**

- Exemplo: do contrato `exemplos/V01_ativa.json`

```json
{
  "platform": "ANDROID",
  "channel": "TEST",
  "version": "1.0.0",
  "build": 100,
  "revision": 1,
  "updateUrl": "https://ezdoc.invalid/app/android",
  "serverTime": "2027-02-16T07:00:00-03:00",
  "message": "Confira a versão do aplicativo.",
  "timingPolicyId": "ezdoc-tempos-001"
}
```

- Descrição do schema: Uma política ativa por plataforma e canal. Comparar o par versão e build compilados. Sem usuário ou token.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `platform` | `Platform (enum[ANDROID, IOS, WEB, WINDOWS, MACOS, LINUX])` | sim | Plataforma do aplicativo (ANDROID, IOS, WEB, WINDOWS, MACOS, LINUX). |
| `channel` | `Channel (enum[PRODUCTION, TEST])` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `version` | `string` | sim | Versão mínima/ativa do aplicativo (versionName). |
| `build` | `integer(int64)` | sim | Número de build/versionCode do aplicativo. |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `updateUrl` | `string(uri)` | sim | URL para atualizar o aplicativo quando a versão instalada é incompatível. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `message` | `string` | sim | Mensagem textual/erro legível. |
| `timingPolicyId` | `string` | não | Identificador da política de tempos vigente no servidor. |

_Outros exemplos de resposta disponíveis:_ `exemplos/V01_ativa.json`, `exemplos/V01_divergente.json`, `exemplos/V01_indisponivel.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### V02 · `GET URLROOT/app-api/v1/app/config` — Carregar parâmetros e canais pós-login

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Shell e sessão
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Carregada por `HomeController`, `AgendaController`, `EventDetailController`, `CheckInController`, `CoverageStatusController`, `LocationCheckController`, `ChatThreadsController`, `ConversationController`, `DeliverySettingsController`, `InboxController`, `OfferDetailController`, `OffersController`, `PaymentDetailController`, `MinutesReceiptController`, `SubmitMinutesController`, `ProfileController`, `AttendanceBoardController`, `TeamEditorController` (config global do app).
- **Para que serve / o que deve devolver:** Obter parâmetros e flags do servidor (prazos, janela de oferta, GPS/chat habilitados, raio, formatos, fuso). Deve devolver `Config`; o app usa esses valores para regras de tempo, limites e funcionalidades.
- **Regra/contrato (OpenAPI):** Preservar flags da fase contratada. Revalidar após retorno e mudança de parâmetros.

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Carregar parâmetros e canais pós-login | `Config` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Config`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "zone": "string",
  "serverTime": "2026-12-18T09:00:00-03:00",
  "checkOpensMin": 1,
  "checkDueMin": 1,
  "checkRepeatMin": 1,
  "escalationMin": 1,
  "minutesDueHours": 1,
  "minutesRepeatMin": 1,
  "offerWindowMin": 1,
  "gpsEnabled": true,
  "chatEnabled": true,
  "radiusMeters": 1,
  "fileTypes": [
    "string"
  ],
  "timingPolicyId": "string"
}
```

- Descrição do schema: fileTypes é um resumo das extensões ativas. U00 é a regra por destino. Os instantes de cada compromisso prevalecem sobre os padrões.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `checkOpensMin` | `integer(int64)` | sim | Minutos antes do início em que o check-in é liberado. |
| `checkDueMin` | `integer(int64)` | sim | Minutos após o início em que o check-in vence (regra de tempo). |
| `checkRepeatMin` | `integer(int64)` | sim | Intervalo mínimo (em minutos) para nova tentativa/registro de check-in. |
| `escalationMin` | `integer(int64)` | sim | Minutos para escalonamento de alertas/ausência. |
| `minutesDueHours` | `integer(int64)` | sim | Prazo (em horas) para envio da ata após o encerramento. |
| `minutesRepeatMin` | `integer(int64)` | sim | Intervalo (em minutos) de repetição de avisos de ata pendente. |
| `offerWindowMin` | `integer(int64)` | sim | Janela (em minutos) para responder a uma oferta. |
| `gpsEnabled` | `boolean` | sim | Flag de configuração que indica se o check-in com GPS está habilitado. |
| `chatEnabled` | `boolean` | sim | Flag de configuração que indica se o atendimento por chat está ativo. |
| `radiusMeters` | `integer(int64)` | não | Raio permitido em torno do local do compromisso, em metros. |
| `fileTypes` | `array<string>` | sim | Tipos de arquivo aceitos pela configuração vigente. |
| `timingPolicyId` | `string` | sim | Identificador da política de tempos vigente no servidor. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### V03 · `GET URLROOT/app-api/v1/sync` — Consultar alterações autorizadas desde o cursor

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Shell e sessão
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `ConversationScreen` (sincronização de mensagens) e fluxo de sync global; cursor por usuário.
- **Para que serve / o que deve devolver:** Buscar alterações autorizadas desde o último cursor (invalidação de caches e eventos de cobertura). Deve devolver `Sync` com cursor, áreas invalidadas e `serverTime`; 410 CURSOR_EXPIRED exige recarregar base.
- **Regra/contrato (OpenAPI):** Sem cursor, obter base antes das leituras iniciais. Consultar no retorno e após push. Cursor isolado por usuário. 410 CURSOR_EXPIRED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Consultar alterações autorizadas desde o cursor | `Sync` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Sync`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "cursor": "string",
  "invalidate": [
    "ME"
  ],
  "serverTime": "2026-12-18T09:00:00-03:00",
  "coverageWatches": [
    {
      "eventId": 1,
      "scheduleRevision": 1,
      "dueAt": "2026-12-18T09:00:00-03:00"
    }
  ]
}
```

- Descrição do schema: Sinaliza quais consultas refazer. Sem cópias de dados revogados. Cursor expirado obriga sincronização completa.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `cursor` | `string` | sim | Cursor de paginação opaco; enviar o nextCursor recebido para a próxima página. |
| `invalidate` | `array<Area (enum[ME, HOME, AGENDA, TEAMS, OFFERS, FINANCE, CONTACTS, NOTICES, CHAT, CONFIG, SESSIONS])>` | sim | Áreas cujo cache deve ser invalidado após o sync. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `coverageWatches` | `array<CoverageWatch>` | não | Lista de eventos monitorados por cobertura/alerta coletivo. |
| `coverageWatches[].eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `coverageWatches[].scheduleRevision` | `integer(int64)` | sim | Revisão do agendamento; muda quando o compromisso é reagendado. |
| `coverageWatches[].dueAt` | `string(date-time)` | sim | Data/hora de vencimento/prazo. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A10 · `POST URLROOT/app-api/v1/auth/register` — Cadastrar conta do app (aguardando aprovação)

- **Fase:** 1 · **Escopo:** `P` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:**
- **Para que serve / o que deve devolver:**
- **Regra/contrato (OpenAPI):** Cria a conta do app com status PENDING (aguardando aprovação da EZ-Doc) e devolve 201 {"outcome":"PENDING"}, sem sessão. CPF inválido -> 422 INVALID_CPF; conta já existente para o CPF -> 409 CPF_ALREADY_REGISTERED. Regra de vínculo: busca correspondente com o mesmo CPF (somente dígitos) e ativo=true; se houver mais de um usa o menor id e atualiza nome/email/telefone/oab com os dados do cadastro; se não houver correspondente ativo, cria pessoa (CORRESPONDENTE) e correspondente novo (ativo=true). Nome normalizado em Title Case (partículas de/da/do/das/dos/e minúsculas); OAB gravada em maiúsculas; telefone/CPF gravados formatados no correspondente. Enquanto PENDING, o login devolve {outcome:PENDING} sem sessão.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Register` · exemplo ilustrativo gerado do schema

```json
{
  "name": "string",
  "cpf": "string",
  "email": "contato@example.com",
  "phone": "string",
  "oab": "string",
  "password": "string"
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `name` | `string` | sim | Nome completo/nome do objeto. |
| `cpf` | `string` | sim | CPF da pessoa (11 dígitos, sem máscara, quando enviado em payload). |
| `email` | `string(email)` | sim | Endereço de e-mail. |
| `phone` | `string` | sim | Número de telefone. |
| `oab` | `string` | sim | Número da OAB (com UF), quando aplicável. |
| `password` | `string` | sim | Senha atual do usuário. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Cadastro criado aguardando aprovação | `RegisterResult` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`RegisterResult`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "outcome": "PENDING"
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `outcome` | `string enum[PENDING]` | sim | Resultado do login (AUTHORIZED, FIRST_ACCESS, SUPPLEMENT, PENDING, REJECTED, SUSPENDED). |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A01 · `POST URLROOT/app-api/v1/auth/login` — Entrar com CPF e senha

- **Fase:** 1 · **Escopo:** `P` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:** Tela de login `LoginController` (CPF/senha, T04); usado também ao retornar de logout/DeviceUnlock.
- **Para que serve / o que deve devolver:** Autenticar com CPF e senha e descobrir o estado da conta. Deve devolver `LoginResult`: AUTHORIZED com sessão; FIRST_ACCESS com token restrito; SUPPLEMENT/PENDING/REJECTED/SUSPENDED com motivo/pedido (telas T05/T08).
- **Regra/contrato (OpenAPI):** Resposta genérica para credenciais inválidas. Sucesso de transporte não implica liberação da Shell. Na Web, apenas AUTHORIZED instala cookie HttpOnly e devolve WebSession. 401 INVALID_CREDENTIALS sempre genérico (CPF inexistente, senha errada ou bloqueio por tentativas; o login nunca responde 429)

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Credentials` · exemplo do contrato: `exemplos/A01_aprovada.json`

```json
{
  "cpf": "10000000280",
  "password": "<SENHA-DE-TESTE>",
  "installationId": "5b660f20-08a1-58c4-b77e-aab0182e86ba"
}
```

- Descrição do schema: installationId aleatório por instalação nativa ou perfil local do navegador, compartilhado entre abas. Nenhum identificador de hardware.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `cpf` | `string` | sim | CPF da pessoa (11 dígitos, sem máscara, quando enviado em payload). |
| `password` | `string` | sim | Senha atual do usuário. |
| `installationId` | `string(uuid)` | sim | Identificador aleatório da instalação do app (compartilhado entre abas no navegador). |

_Outros exemplos disponíveis no contrato:_ `exemplos/A01_aprovada.json`, `exemplos/A01_complemento.json`, `exemplos/A01_pendente.json`, `exemplos/A01_primeiro.json`, `exemplos/A01_reprovada.json`, `exemplos/A01_suspensa.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Entrar com CPF e senha | `LoginResult` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`LoginResult`):**

- Exemplo: do contrato `exemplos/A01_aprovada.json`

```json
{
  "outcome": "AUTHORIZED",
  "session": {
    "sessionId": 1,
    "accountId": 23,
    "accessToken": "<ACESSO>",
    "expiresAt": "2027-02-16T07:30:00-03:00",
    "refreshToken": "<RENOVACAO>",
    "refreshExpiresAt": "2027-02-16T22:00:00-03:00"
  }
}
```

- Descrição do schema: Somente após credenciais válidas. AUTHORIZED emite sessão. FIRST_ACCESS e SUPPLEMENT emitem autorização limitada e temporária. Outros estados nunca recebem tokens.
- Variações condicionais (`oneOf`): outcome=AUTHORIZED (obrigatórios: session) | outcome=FIRST_ACCESS (obrigatórios: restrictedToken, expiresAt) | outcome=SUPPLEMENT (obrigatórios: restrictedToken, expiresAt, request, personId) | outcome=PENDING | outcome=REJECTED (obrigatórios: reason) | outcome=SUSPENDED

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `outcome` | `string enum[AUTHORIZED, FIRST_ACCESS, SUPPLEMENT, PENDING, REJECTED, SUSPENDED]` | sim | Resultado do login: AUTHORIZED (entra), FIRST_ACCESS (trocar senha), SUPPLEMENT/PENDING/REJECTED/SUSPENDED (conta bloqueada/restrita). |
| `session` | `Session` | não | Sessão devolvida quando o resultado é AUTHORIZED: no app nativo NativeSession (sessionId, accountId, accessToken, expiresAt, refreshToken, refreshExpiresAt); na Web WebSession (sessionId, accountId, expiresAt, csrfToken). |
| `session.sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `session.accountId` | `integer(int64)` | sim | Identificador interno da conta/usuário. |
| `session.accessToken` | `string` | sim | Token de acesso de curta duração (JWT) usado no header Authorization: Bearer. |
| `session.expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `session.refreshToken` | `string` | sim | Token de renovação de sessão (rotativo, uso único). |
| `session.refreshExpiresAt` | `string(date-time)` | sim | Data/hora de expiração do token de renovação. |
| `session.csrfToken` | `string` | sim | Token CSRF necessário para operações Web autenticadas por cookie. |
| `restrictedToken` | `string` | não | Token restrito para contas em FIRST_ACCESS/SUPPLEMENT, aceito apenas nas operações permitidas. |
| `expiresAt` | `string(date-time)` | não | Data/hora de expiração do token, código, oferta ou autorização. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `request` | `Supplement` | não | Pedido/exigência de complementação documental. |
| `request.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `request.kind` | `string enum[INFO, DOCUMENT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `request.description` | `string` | sim | Descrição textual do item. |
| `request.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `personId` | `integer(int64)` | não | Identificador da pessoa. |

_Outros exemplos de resposta disponíveis:_ `exemplos/A01_aprovada.json`, `exemplos/A01_complemento.json`, `exemplos/A01_pendente.json`, `exemplos/A01_primeiro.json`, `exemplos/A01_reprovada.json`, `exemplos/A01_suspensa.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A02 · `POST URLROOT/app-api/v1/auth/refresh` — Rotacionar os tokens de uma sessão

- **Fase:** 1 · **Escopo:** `T` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:** Renovação de sessão no cliente HTTP (interceptor de auth) — previsto no contrato; o mock atual não chama esta rota diretamente.
- **Para que serve / o que deve devolver:** Rotacionar access/refresh token de uma sessão nativa sem pedir login novamente. Deve devolver `NativeSession` com novo accessToken/refreshToken; falha derruba a sessão para login.
- **Regra/contrato (OpenAPI):** Renovação em fila única. A mesma tentativa repetida com chave original não deve rodar duas rotações. Segredo de renovação no corpo, sem Authorization. 401 REFRESH_INVALID · 401 REPLAY · 403 SUSPENDED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Renew` · exemplo ilustrativo gerado do schema

```json
{
  "refreshToken": "string",
  "installationId": "11111111-1111-4111-8111-111111111111"
}
```

- Descrição do schema: Apresentar somente após liberação da credencial local nas plataformas nativas. Nunca enviar dados biométricos.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `refreshToken` | `string` | sim | Token de renovação de sessão (rotativo, uso único). |
| `installationId` | `string(uuid)` | sim | Identificador aleatório da instalação do app (compartilhado entre abas no navegador). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Rotacionar os tokens de uma sessão | `NativeSession` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`NativeSession`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "sessionId": 1,
  "accountId": 1,
  "accessToken": "string",
  "expiresAt": "2026-12-18T09:00:00-03:00",
  "refreshToken": "string",
  "refreshExpiresAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Somente Android e iOS. Tokens opacos, rotação no sucesso e renovação protegida por autenticação local.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `accountId` | `integer(int64)` | sim | Identificador interno da conta/usuário. |
| `accessToken` | `string` | sim | Token de acesso de curta duração (JWT) usado no header Authorization: Bearer. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `refreshToken` | `string` | sim | Token de renovação de sessão (rotativo, uso único). |
| `refreshExpiresAt` | `string(date-time)` | sim | Data/hora de expiração do token de renovação. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A03 · `POST URLROOT/app-api/v1/auth/first-password` — Substituir senha inicial e obter sessão

- **Fase:** 1 · **Escopo:** `R` · **Tags:** Shell e sessão
- **Segurança:** Restrita
- **Onde é usado no app:** Tela `FirstPasswordScreen` / `FirstPasswordController` (T05, Pedro).
- **Para que serve / o que deve devolver:** Substituir a senha inicial no primeiro acesso e obter a sessão definitiva. Deve devolver `Session` (NativeSession no app) e liberar a Shell; senha fraca/expirada retorna erro.
- **Regra/contrato (OpenAPI):** Exigir permissão FIRST_ACCESS e conta ainda aprovada. Consumir ticket. Na Web, emitir cookie de sessão e devolver WebSession. 410 TICKET_EXPIRED · 422 WEAK_PASSWORD

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `NewPassword` · exemplo do contrato: `exemplos/A03_troca.json`

```json
{
  "newPassword": "<NOVA-SENHA-DE-TESTE>"
}
```

- Descrição do schema: A confirmação de senha é comparada no cliente. Não duplicar o segredo no corpo.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `newPassword` | `string` | sim | Nova senha escolhida pelo usuário (mínimo de caracteres conforme política). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Substituir senha inicial e obter sessão | `Session` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Session`):**

- Exemplo: do contrato `exemplos/A03_troca.json`

```json
{
  "sessionId": 37,
  "accountId": 17,
  "accessToken": "<ACESSO>",
  "expiresAt": "2027-02-16T07:30:00-03:00",
  "refreshToken": "<RENOVACAO>",
  "refreshExpiresAt": "2027-02-16T22:00:00-03:00"
}
```

- Descrição do schema: NativeSession em Android/iOS ou WebSession em Web. Nunca ambas.
- Variações condicionais (`oneOf`):  (obrigatórios: sessionId, accountId, accessToken, expiresAt, refreshToken, refreshExpiresAt) |  (obrigatórios: sessionId, accountId, expiresAt, csrfToken)

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `accountId` | `integer(int64)` | sim | Identificador interno da conta/usuário. |
| `accessToken` | `string` | sim | Token de acesso de curta duração (JWT) usado no header Authorization: Bearer. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `refreshToken` | `string` | sim | Token de renovação de sessão (rotativo, uso único). |
| `refreshExpiresAt` | `string(date-time)` | sim | Data/hora de expiração do token de renovação. |
| `csrfToken` | `string` | sim | Token CSRF necessário para operações Web autenticadas por cookie. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A04 · `POST URLROOT/app-api/v1/auth/recovery` — Solicitar ou reenviar código

- **Fase:** 1 · **Escopo:** `P` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:** Tela `RecoveryScreen` / `RecoveryController` (T06), canais E-mail ou WhatsApp (R-09).
- **Para que serve / o que deve devolver:** Solicitar ou reenviar código de recuperação de acesso. Deve devolver `RecoveryAck` com challengeId, validade e próximo reenvio; não revela se o CPF existe (mensagem genérica).
- **Regra/contrato (OpenAPI):** Reenvio explícito cria outro desafio e invalida o anterior. A04 responde sempre 202 com o mesmo RecoveryAck (CPF inexistente, conta não aprovada, falha de envio, reenvio em espera ou bloqueio temporário — nunca revela se o CPF existe)

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Recover` · exemplo ilustrativo gerado do schema

```json
{
  "cpf": "string",
  "via": "EMAIL"
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `cpf` | `string` | sim | CPF da pessoa (11 dígitos, sem máscara, quando enviado em payload). |
| `via` | `string enum[EMAIL, WHATSAPP]` | sim | Canal de recuperação escolhido (EMAIL ou WHATSAPP). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 202 | Solicitar ou reenviar código | `RecoveryAck` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 202 (`RecoveryAck`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "challengeId": 1,
  "expiresAt": "2026-12-18T09:00:00-03:00",
  "resendAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Envelope indistinguível, inclusive para CPF inexistente. Não revelar telefone ou e-mail.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `challengeId` | `integer(int64)` | sim | Identificador do desafio de recuperação de senha. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `resendAt` | `string(date-time)` | sim | Data/hora a partir da qual é possível reenviar o código. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A05 · `POST URLROOT/app-api/v1/auth/recovery/verify` — Validar o código

- **Fase:** 1 · **Escopo:** `P` · **Tags:** Shell e sessão
- **Segurança:** pública (`security: []` — sem sessão)
- **Onde é usado no app:** Tela `ResetPasswordScreen` / `ResetPasswordController` (T07), etapa Validar código.
- **Para que serve / o que deve devolver:** Validar o código de 6 dígitos enviado por e-mail/WhatsApp. Deve devolver `ResetProof` (resetToken e expiração) para a etapa de nova senha; código errado/expirado retorna 422/410.
- **Regra/contrato (OpenAPI):** 422 WRONG_CODE · 410 EXPIRED_CODE. Bloqueio temporário (tentativas ou IP) responde o mesmo 422 WRONG_CODE de código incorreto (nunca 429)

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `VerifyCode` · exemplo ilustrativo gerado do schema

```json
{
  "challengeId": 1,
  "code": "string"
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `challengeId` | `integer(int64)` | sim | Identificador do desafio de recuperação de senha. |
| `code` | `string` | sim | Código de erro de negócio ou código de verificação, conforme o contexto. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Validar o código | `ResetProof` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`ResetProof`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "resetToken": "string",
  "expiresAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Uso único e exclusivo para redefinir a senha.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `resetToken` | `string` | sim | Token temporário que autoriza a redefinição de senha. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A06 · `POST URLROOT/app-api/v1/auth/recovery/reset` — Trocar senha e revogar sessões anteriores

- **Fase:** 1 · **Escopo:** `X` · **Tags:** Shell e sessão
- **Segurança:** Redefinicao
- **Onde é usado no app:** Tela `ResetPasswordScreen` / `ResetPasswordController` (T07), etapa Nova senha.
- **Para que serve / o que deve devolver:** Trocar a senha usando o resetToken e revogar sessões anteriores. Deve devolver 204 (sem corpo) e voltar ao login; senha fraca/token expirado retornam 422/410.
- **Regra/contrato (OpenAPI):** Voltar ao login, inclusive após redefinição bem-sucedida. 410 RESET_EXPIRED · 422 WEAK_PASSWORD

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `NewPassword` · exemplo ilustrativo gerado do schema

```json
{
  "newPassword": "string"
}
```

- Descrição do schema: A confirmação de senha é comparada no cliente. Não duplicar o segredo no corpo.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `newPassword` | `string` | sim | Nova senha escolhida pelo usuário (mínimo de caracteres conforme política). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Trocar senha e revogar sessões anteriores | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A07 · `DELETE URLROOT/app-api/v1/auth/sessions/current` — Sair da instalação ou sessão atual do navegador

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Shell e sessão
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Fluxo de logout (`WorkspaceController`/Meu perfil → Sair da conta / sair da sidebar), botão Sair.
- **Para que serve / o que deve devolver:** Encerrar a sessão atual do app/navegador e revogar tokens/refresh/push vinculados. Deve devolver 204 e limpar credenciais/dados privados locais; na Web remove cookie.
- **Regra/contrato (OpenAPI):** Revogar família de renovação e vínculo de push nesta sessão. Descartar credenciais e dados privados locais. Na Web remover o cookie e sinalizar saída às outras abas da mesma sessão.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Sair da instalação ou sessão atual do navegador | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A08 · `GET URLROOT/app-api/v1/auth/sessions` — Listar acessos do próprio CPF

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Shell e sessão
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Tela `SessionsScreen` / `SessionsController` (Meu perfil → Sessões e dispositivos).
- **Para que serve / o que deve devolver:** Listar as sessões/dispositivos do próprio CPF, marcando a atual. Deve devolver `Sessions` com itens (sessionId, plataforma, rótulo, último acesso, current) e paginação.
- **Regra/contrato (OpenAPI):** Listar acessos do próprio CPF

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Listar acessos do próprio CPF | `Sessions` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Sessions`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "sessionId": 1,
      "platform": "ANDROID",
      "deviceLabel": "string",
      "lastSeenAt": "2026-12-18T09:00:00-03:00",
      "current": true
    }
  ],
  "nextCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<DeviceSession>` | sim | Lista de itens da resposta. |
| `items[].sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `items[].platform` | `Platform (enum[ANDROID, IOS, WEB, WINDOWS, MACOS, LINUX])` | sim | Plataforma do aplicativo (ANDROID, IOS, WEB, WINDOWS, MACOS, LINUX). |
| `items[].deviceLabel` | `string` | sim | Rótulo legível do dispositivo/sessão (modelo e sistema, por exemplo). |
| `items[].lastSeenAt` | `string(date-time)` | sim | Data/hora do último acesso/uso da sessão. |
| `items[].current` | `boolean` | sim | Indica se é a sessão/dispositivo atual. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### A09 · `DELETE URLROOT/app-api/v1/auth/sessions/{sessionId}` — Revogar outra sessão do mesmo CPF

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Shell e sessão
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Tela `SessionsScreen` / `SessionsController` → Encerrar em outra sessão.
- **Para que serve / o que deve devolver:** Revogar outra sessão do mesmo CPF (não a atual). Deve devolver 204; 409 CURRENT_SESSION se tentar encerrar a atual; 404 se desconhecida.
- **Regra/contrato (OpenAPI):** Para a atual usar A07. 409 CURRENT_SESSION · 404 SESSION_UNKNOWN

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `sessionId` | path | sim | `integer(int64)` | Identificador da sessão/dispositivo. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Revogar outra sessão do mesmo CPF | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### W01 · `GET URLROOT/app-api/v1/auth/web/session` — Restaurar a sessão Web em recarga ou nova aba

- **Fase:** 1 · **Escopo:** `W` · **Tags:** Shell e sessão
- **Segurança:** WebCookie
- **Onde é usado no app:** Contrato Web (restauração de sessão em recarga/nova aba) — não chamado pelo app nativo Android/iOS.
- **Para que serve / o que deve devolver:** Restaurar a sessão Web via cookie HttpOnly da mesma origem. Deve devolver `WebSession` (sessionId, accountId, expiresAt, csrfToken) ou 401 NO_WEB_SESSION.
- **Regra/contrato (OpenAPI):** Somente após V01. Cookie de sessão da mesma origem, sem renovar credenciais inválidas. Não aceitar token em URL. 401 NO_WEB_SESSION

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Restaurar a sessão Web em recarga ou nova aba | `WebSession` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`WebSession`):**

- Exemplo: do contrato `exemplos/W01_sessao.json`

```json
{
  "sessionId": 11,
  "accountId": 20,
  "expiresAt": "2027-02-16T17:00:00-03:00",
  "csrfToken": "<CSRF>"
}
```

- Descrição do schema: Sessão mantida por cookie de sessão seguro emitido pelo servidor. O navegador não recebe refreshToken no JSON.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `accountId` | `integer(int64)` | sim | Identificador interno da conta/usuário. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `csrfToken` | `string` | sim | Token CSRF necessário para operações Web autenticadas por cookie. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### W02 · `POST URLROOT/app-api/v1/auth/web/renew` — Renovar sessão Web ainda válida

- **Fase:** 1 · **Escopo:** `W` · **Tags:** Shell e sessão
- **Segurança:** WebCookie, Csrf
- **Onde é usado no app:** Contrato Web (renovação de sessão Web) — não chamado pelo app nativo.
- **Para que serve / o que deve devolver:** Renovar a sessão Web ainda válida usando cookie + CSRF, coordenando abas. Deve devolver `WebSession`; falha exige novo login.
- **Regra/contrato (OpenAPI):** Exigir cookie e X-CSRF-Token. Coordenar abas. Em renovação concorrente, consultar W01 antes de solicitar credenciais. 401 NO_WEB_SESSION · 403 INVALID_CSRF

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Renovar sessão Web ainda válida | `WebSession` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`WebSession`):**

- Exemplo: do contrato `exemplos/W02_renovar.json`

```json
{
  "sessionId": 11,
  "accountId": 20,
  "expiresAt": "2027-02-16T18:00:00-03:00",
  "csrfToken": "<CSRF>"
}
```

- Descrição do schema: Sessão mantida por cookie de sessão seguro emitido pelo servidor. O navegador não recebe refreshToken no JSON.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `sessionId` | `integer(int64)` | sim | Identificador da sessão/dispositivo. |
| `accountId` | `integer(int64)` | sim | Identificador interno da conta/usuário. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `csrfToken` | `string` | sim | Token CSRF necessário para operações Web autenticadas por cookie. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Conta e contatos

### P01 · `GET URLROOT/app-api/v1/me` — Perfil, identificação mascarada e acesso à navegação

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Chamada transversal `api.me()` em Shell/Workspace, Home, Agenda, EventDetail, CheckIn, Coverage, Location, Chat, Contacts, PersonRecord, Finance, Minutes, Notifications, Offers, Profile, Team (identidade, status e permissões do usuário logado).
- **Para que serve / o que deve devolver:** Obter o perfil do usuário autenticado e suas capacidades (finance, offers, contacts), status da conta e revisão. Deve devolver `Self`; é a base para liberar/restaurar a Shell após login/recuperação.
- **Regra/contrato (OpenAPI):** Perfil, identificação mascarada e acesso à navegação

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Perfil, identificação mascarada e acesso à navegação | `Self` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Self`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "name": "string",
  "cpfMasked": "string",
  "email": "contato@example.com",
  "phone": "string",
  "oab": "string",
  "city": "string",
  "region": "string",
  "status": "PENDING",
  "revision": 1
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `name` | `string` | sim | Nome completo/nome do objeto. |
| `cpfMasked` | `string` | sim | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `email` | `string(email)` | sim | Endereço de e-mail. |
| `phone` | `string` | sim | Número de telefone. |
| `oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `city` | `string` | não | Cidade da pessoa/atuação. |
| `region` | `string` | não | UF/estado (ex.: MG). |
| `status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P02 · `GET URLROOT/app-api/v1/people/{personId}` — Ficha pessoal ou contato acessível

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Chamada `api.person(personId)` em Agenda/Home/EventDetail/AttendanceBoard/TeamEditor/PersonRecord/Minutes/Notifications/Inbox quando precisam exibir ou vincular uma pessoa.
- **Para que serve / o que deve devolver:** Obter a ficha resumida/acessível de uma pessoa (contato, documento, histórico, pedido pendente). Deve devolver `PersonDetail`; 404 PERSON_UNAVAILABLE se não acessível.
- **Regra/contrato (OpenAPI):** O ETag desta ficha representa o vínculo. A revisão da exigência é independente. 404 PERSON_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `personId` | path | sim | `integer(int64)` | Identificador da pessoa. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Ficha pessoal ou contato acessível | `PersonDetail` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`PersonDetail`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "person": {
    "person": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "status": "PENDING",
    "city": "string",
    "region": "string",
    "revision": 1
  },
  "phone": "string",
  "email": "contato@example.com",
  "reason": "string",
  "request": {
    "id": 1,
    "kind": "INFO",
    "description": "string",
    "revision": 1
  },
  "documents": [
    {
      "id": 1,
      "filename": "string",
      "mime": "string",
      "bytes": 1,
      "sha256": "string",
      "uploadedAt": "2026-12-18T09:00:00-03:00"
    }
  ],
  "timeline": [
    {
      "at": "2026-12-18T09:00:00-03:00",
      "label": "string",
      "actor": "string"
    }
  ],
  "canRemove": true,
  "canReply": true,
  "activeLinks": 1,
  "ownCpf": "string",
  "maskedPhone": "string",
  "maskedEmail": "string",
  "specialty": "string"
}
```

- Descrição do schema: Para a própria pessoa, ownCpf, phone e email podem ser completos. Para terceiros só maskedPhone e maskedEmail. Motivo, pedido, anexos e respostas exigem titularidade ou criação com vínculo ainda ativo.
- Variações condicionais (`oneOf`):  (obrigatórios: ownCpf)

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `person` | `Contact` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `person.person.name` | `string` | sim | Nome completo/nome do objeto. |
| `person.person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `person.person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `person.status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `person.city` | `string` | não | Cidade da pessoa/atuação. |
| `person.region` | `string` | não | UF/estado (ex.: MG). |
| `person.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `phone` | `string` | não | Número de telefone. |
| `email` | `string(email)` | não | Endereço de e-mail. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `request` | `Supplement` | não | Pedido/exigência de complementação documental. |
| `request.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `request.kind` | `string enum[INFO, DOCUMENT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `request.description` | `string` | sim | Descrição textual do item. |
| `request.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `documents` | `array<Attachment>` | não | Documentos anexados/aceitos no cadastro. |
| `documents[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `documents[].filename` | `string` | sim | Nome do arquivo com extensão. |
| `documents[].mime` | `string` | sim | Tipo MIME do arquivo. |
| `documents[].bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `documents[].sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `documents[].uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `timeline` | `array<Stamp>` | não | Linha do tempo/histórico de eventos do cadastro/contato. |
| `timeline[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `timeline[].label` | `string` | sim | Rótulo legível/descritivo. |
| `timeline[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `canRemove` | `boolean` | sim | Indica se o usuário pode remover este contato. |
| `canReply` | `boolean` | sim | Indica se o usuário pode responder à exigência/pedido pendente. |
| `activeLinks` | `integer(int64)` | sim | Quantidade de vínculos ativos desta pessoa com contas/contatos. |
| `ownCpf` | `string` | não | CPF do próprio usuário (quando o contexto exige identificação mascarada). |
| `maskedPhone` | `string` | não | Telefone mascarado para exibição segura. |
| `maskedEmail` | `string` | não | E-mail mascarado para exibição segura. |
| `specialty` | `string` | não | Especialidade/área de atuação da pessoa. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P03 · `POST URLROOT/app-api/v1/contacts/search` — Pesquisar apenas nos próprios contatos

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `DirectoryController` (Meus contatos: busca/filtro) e `TeamEditorController` (seleção de participantes).
- **Para que serve / o que deve devolver:** Pesquisar apenas nos próprios contatos/entre pessoas permitidas por nome ou CPF, com filtro de status e paginação. Deve devolver `Contacts` (itens + total + nextCursor).
- **Regra/contrato (OpenAPI):** Busca por nome ou CPF em corpo para evitar CPF na URL. Pendências primeiro, depois nome e ID. Em T14 adquirir páginas de aprovados e combinar com integrantes atuais de E05. 422 INVALID_FILTER

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `ContactFilter` · exemplo ilustrativo gerado do schema

```json
{
  "term": "string",
  "status": "PENDING",
  "cursor": "string",
  "limit": 1
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `term` | `string` | não | Termo de busca textual (nome ou CPF). |
| `status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | não | Situação atual do objeto (valores permitidos no enum do campo). |
| `cursor` | `string` | não | Cursor de paginação opaco; enviar o nextCursor recebido para a próxima página. |
| `limit` | `integer(int64)` | não | Quantidade máxima de itens retornados na página. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Pesquisar apenas nos próprios contatos | `Contacts` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Contacts`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "person": {
        "id": 1,
        "name": "string",
        "cpfMasked": "string",
        "oab": "string"
      },
      "status": "PENDING",
      "city": "string",
      "region": "string",
      "revision": 1
    }
  ],
  "nextCursor": "string",
  "total": 1
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Contact>` | sim | Lista de itens da resposta. |
| `items[].person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `items[].person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].person.name` | `string` | sim | Nome completo/nome do objeto. |
| `items[].person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `items[].person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `items[].status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `items[].city` | `string` | não | Cidade da pessoa/atuação. |
| `items[].region` | `string` | não | UF/estado (ex.: MG). |
| `items[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |
| `total` | `integer(int64)` | sim | Quantidade total de itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P04 · `POST URLROOT/app-api/v1/contacts/lookup` — Consultar CPF completo e válido

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `ContactLookupController` e `NewPersonController` (Adicionar contato → Consultar CPF).
- **Para que serve / o que deve devolver:** Consultar um CPF válido para saber se é novo, já vinculado, da própria conta ou existente. Deve devolver `LookupResult` com result e, quando existente, `person` + lookupId/expiração; não lista pessoas fora da agenda privada.
- **Regra/contrato (OpenAPI):** Restringir, limitar, auditar e mascarar. Não listar pessoas fora da agenda privada. 422 INVALID_CPF · 429 LOOKUP_RATE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `CpfLookup` · exemplo ilustrativo gerado do schema

```json
{
  "cpf": "string"
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `cpf` | `string` | sim | CPF da pessoa (11 dígitos, sem máscara, quando enviado em payload). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Consultar CPF completo e válido | `LookupResult` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`LookupResult`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "result": "SELF",
  "person": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "lookupId": 1,
  "expiresAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: AVAILABLE e NEW devolvem lookupId temporário ligado ao solicitante e CPF. Retorno mínimo para terceiros.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `result` | `string enum[SELF, LINKED, AVAILABLE, NEW, UNAVAILABLE]` | sim | Resultado da consulta de CPF (SELF, LINKED, AVAILABLE, NEW, UNAVAILABLE). |
| `person` | `PersonRef` | não | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `person.name` | `string` | sim | Nome completo/nome do objeto. |
| `person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `lookupId` | `integer(int64)` | não | Identificador da consulta de CPF; deve ser reutilizado no vínculo/cadastro. |
| `expiresAt` | `string(date-time)` | não | Data/hora de expiração do token, código, oferta ou autorização. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P05 · `POST URLROOT/app-api/v1/contacts/links` — Vincular cadastro existente

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `ContactLookupController` / `NewPersonController` ao confirmar "Adicionar aos contatos" para pessoa existente.
- **Para que serve / o que deve devolver:** Vincular um cadastro existente (lookupId) aos contatos do usuário. Deve devolver `Contact` (201) com o vínculo criado; 409 CONTACT_CHANGED/410 LOOKUP_EXPIRED.
- **Regra/contrato (OpenAPI):** Sem permissão para sobrescrever o cadastro. Vínculo único. 409 CONTACT_CHANGED · 410 LOOKUP_EXPIRED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `LinkContact` · exemplo ilustrativo gerado do schema

```json
{
  "lookupId": 1
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `lookupId` | `integer(int64)` | sim | Identificador da consulta de CPF; deve ser reutilizado no vínculo/cadastro. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Vincular cadastro existente | `Contact` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`Contact`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "person": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "status": "PENDING",
  "city": "string",
  "region": "string",
  "revision": 1
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `person.name` | `string` | sim | Nome completo/nome do objeto. |
| `person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `city` | `string` | não | Cidade da pessoa/atuação. |
| `region` | `string` | não | UF/estado (ex.: MG). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P06 · `POST URLROOT/app-api/v1/contacts` — Criar pessoa e vínculo em análise

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `NewPersonController` (Novo cadastro para análise da EZ-Doc, T24).
- **Para que serve / o que deve devolver:** Criar uma pessoa nova a partir do formulário e vinculá-la em análise. Deve devolver `PersonDetail` (201) com status pendente; 409 CPF_EXISTS em disputa, 410 LOOKUP_EXPIRED.
- **Regra/contrato (OpenAPI):** Transação única. Em disputa repetir a consulta e pedir confirmação para vincular. 409 CPF_EXISTS · 410 LOOKUP_EXPIRED · 422 INVALID_PERSON

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `NewContact` · exemplo ilustrativo gerado do schema

```json
{
  "lookupId": 1,
  "name": "string",
  "phone": "string",
  "email": "contato@example.com",
  "city": "string",
  "region": "string",
  "oab": "string"
}
```

- Descrição do schema: Nome e sobrenome. Revalidar CPF da consulta, contato único por dono, cidade e UF válidas, OAB opcional. Sem papel global.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `lookupId` | `integer(int64)` | sim | Identificador da consulta de CPF; deve ser reutilizado no vínculo/cadastro. |
| `name` | `string` | sim | Nome completo/nome do objeto. |
| `phone` | `string` | sim | Número de telefone. |
| `email` | `string(email)` | sim | Endereço de e-mail. |
| `city` | `string` | não | Cidade da pessoa/atuação. |
| `region` | `string` | não | UF/estado (ex.: MG). |
| `oab` | `string` | não | Número da OAB (com UF), quando aplicável. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Criar pessoa e vínculo em análise | `PersonDetail` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`PersonDetail`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "person": {
    "person": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "status": "PENDING",
    "city": "string",
    "region": "string",
    "revision": 1
  },
  "phone": "string",
  "email": "contato@example.com",
  "reason": "string",
  "request": {
    "id": 1,
    "kind": "INFO",
    "description": "string",
    "revision": 1
  },
  "documents": [
    {
      "id": 1,
      "filename": "string",
      "mime": "string",
      "bytes": 1,
      "sha256": "string",
      "uploadedAt": "2026-12-18T09:00:00-03:00"
    }
  ],
  "timeline": [
    {
      "at": "2026-12-18T09:00:00-03:00",
      "label": "string",
      "actor": "string"
    }
  ],
  "canRemove": true,
  "canReply": true,
  "activeLinks": 1,
  "ownCpf": "string",
  "maskedPhone": "string",
  "maskedEmail": "string",
  "specialty": "string"
}
```

- Descrição do schema: Para a própria pessoa, ownCpf, phone e email podem ser completos. Para terceiros só maskedPhone e maskedEmail. Motivo, pedido, anexos e respostas exigem titularidade ou criação com vínculo ainda ativo.
- Variações condicionais (`oneOf`):  (obrigatórios: ownCpf)

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `person` | `Contact` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `person.person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `person.person.name` | `string` | sim | Nome completo/nome do objeto. |
| `person.person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `person.person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `person.status` | `AccountStatus (enum[PENDING, APPROVED, SUPPLEMENT, REJECTED, SUSPENDED])` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `person.city` | `string` | não | Cidade da pessoa/atuação. |
| `person.region` | `string` | não | UF/estado (ex.: MG). |
| `person.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `phone` | `string` | não | Número de telefone. |
| `email` | `string(email)` | não | Endereço de e-mail. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `request` | `Supplement` | não | Pedido/exigência de complementação documental. |
| `request.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `request.kind` | `string enum[INFO, DOCUMENT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `request.description` | `string` | sim | Descrição textual do item. |
| `request.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `documents` | `array<Attachment>` | não | Documentos anexados/aceitos no cadastro. |
| `documents[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `documents[].filename` | `string` | sim | Nome do arquivo com extensão. |
| `documents[].mime` | `string` | sim | Tipo MIME do arquivo. |
| `documents[].bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `documents[].sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `documents[].uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `timeline` | `array<Stamp>` | não | Linha do tempo/histórico de eventos do cadastro/contato. |
| `timeline[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `timeline[].label` | `string` | sim | Rótulo legível/descritivo. |
| `timeline[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `canRemove` | `boolean` | sim | Indica se o usuário pode remover este contato. |
| `canReply` | `boolean` | sim | Indica se o usuário pode responder à exigência/pedido pendente. |
| `activeLinks` | `integer(int64)` | sim | Quantidade de vínculos ativos desta pessoa com contas/contatos. |
| `ownCpf` | `string` | não | CPF do próprio usuário (quando o contexto exige identificação mascarada). |
| `maskedPhone` | `string` | não | Telefone mascarado para exibição segura. |
| `maskedEmail` | `string` | não | E-mail mascarado para exibição segura. |
| `specialty` | `string` | não | Especialidade/área de atuação da pessoa. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P07 · `DELETE URLROOT/app-api/v1/contacts/{personId}` — Remover somente vínculo privado

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Conta e contatos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `PersonRecordController` → Remover dos contatos (diálogo de confirmação).
- **Para que serve / o que deve devolver:** Remover apenas o vínculo privado do contato, preservando conta, histórico e compromissos. Deve devolver 204; exige If-Match com a revisão do vínculo (409 LINK_CHANGED se mudou).
- **Regra/contrato (OpenAPI):** Nunca excluir conta, histórico ou compromissos. Notificar o contato. If-Match usa person.revision de P02 para o vínculo. 409 LINK_CHANGED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `personId` | path | sim | `integer(int64)` | Identificador da pessoa. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Remover somente vínculo privado | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P08 · `POST URLROOT/app-api/v1/people/{personId}/requests/{requestId}/responses` — Responder exigência do cadastro

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Conta e contatos
- **Segurança:** Sessao, Restrita, WebCookie, Csrf
- **Onde é usado no app:** `AccountStatusController` (T08 Renata → Responder exigência) e `PersonRecordController` (ficha com pedido pendente/T25).
- **Para que serve / o que deve devolver:** Responder à exigência de complementação (texto e/ou uploadIds) para o pedido autorizado. Deve devolver `ReviewReceipt` (202) com requestId/status/receivedAt; 409 REQUEST_CLOSED/422 EVIDENCE_REQUIRED.
- **Regra/contrato (OpenAPI):** Revisão restrita só no pedido autorizado. Consumir uploads e encerrar a autorização temporária. If-Match usa request.revision de A01 ou P02. Ticket FIRST_ACCESS proibido. 409 REQUEST_CLOSED · 422 EVIDENCE_REQUIRED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `personId` | path | sim | `integer(int64)` | Identificador da pessoa. |
| `requestId` | path | sim | `integer(int64)` | Identificador do pedido de complementação. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `SupplementReply` · exemplo do contrato: `exemplos/P08_documento.json`

```json
{
  "uploadIds": [
    8
  ]
}
```

- Descrição do schema: INFO exige texto não vazio. DOCUMENT exige pelo menos um upload liberado do tipo solicitado. Texto opcional neste caso.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `text` | `string` | não | Texto da mensagem ou resposta. |
| `uploadIds` | `array<integer(int64)>` | não | Identificadores de uploads já concluídos que compõem a resposta. |

_Outros exemplos disponíveis no contrato:_ `exemplos/P08_documento.json`, `exemplos/P08_informacao.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 202 | Responder exigência do cadastro | `ReviewReceipt` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 202 (`ReviewReceipt`):**

- Exemplo: do contrato `exemplos/P08_documento.json`

```json
{
  "requestId": 2,
  "status": "IN_REVIEW",
  "receivedAt": "2027-02-16T07:07:00-03:00"
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `requestId` | `integer(int64)` | sim | Identificador do pedido de complementação. |
| `status` | `string enum[RECEIVED, IN_REVIEW]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `receivedAt` | `string(date-time)` | sim | Data/hora de recebimento da resposta/pedido. |

_Outros exemplos de resposta disponíveis:_ `exemplos/P08_documento.json`, `exemplos/P08_informacao.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Aparência, alertas e dispositivos

### P09 · `GET URLROOT/app-api/v1/me/installations/{installationId}/appearance` — Buscar preferência desta instalação

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Contrato previsto (leitura da preferência de aparência desta instalação); `ProfileController` chama diretamente `api.appearancePreference(dark)` (PUT P10) e o mock atual não consulta P09.
- **Para que serve / o que deve devolver:** Buscar a preferência de aparência (Light/Dark) salva para esta instalação. Deve devolver `Appearance` ou 204 quando não houver preferência; prevalece escolha local explícita mais recente.
- **Regra/contrato (OpenAPI):** Sem preferência responder 204. Prevalece a escolha local explícita mais recente do pré-login. Validar instalação ativa.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `installationId` | path | sim | `string(uuid)` | Identificador da instalação do app. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Buscar preferência desta instalação | `Appearance` |
| 204 | Ainda sem preferência salva. | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Appearance`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "mode": "LIGHT"
}
```

- Descrição do schema: Preferência da instalação no aparelho ou perfil de navegador. As contas naquele dispositivo compartilham a última escolha e a API valida a associação à instalação.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `mode` | `string enum[LIGHT, DARK]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### P10 · `PUT URLROOT/app-api/v1/me/installations/{installationId}/appearance` — Gravar escolha explícita do tema

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `ProfileController.persistTheme(dark)` (Meu perfil → Aparência → Claro/Escuro), via `api.appearancePreference(dark)`.
- **Para que serve / o que deve devolver:** Gravar a escolha explícita de tema (somente o modo LIGHT/DARK, não a paleta) para a instalação. Deve devolver `Appearance`; erro não deve alterar a preferência local.
- **Regra/contrato (OpenAPI):** Não transmitir paleta, só o modo. Conferir a instalação associada à sessão.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `installationId` | path | sim | `string(uuid)` | Identificador da instalação do app. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Appearance` · exemplo ilustrativo gerado do schema

```json
{
  "mode": "LIGHT"
}
```

- Descrição do schema: Preferência da instalação no aparelho ou perfil de navegador. As contas naquele dispositivo compartilham a última escolha e a API valida a associação à instalação.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `mode` | `string enum[LIGHT, DARK]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Gravar escolha explícita do tema | `Appearance` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Appearance`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "mode": "LIGHT"
}
```

- Descrição do schema: Preferência da instalação no aparelho ou perfil de navegador. As contas naquele dispositivo compartilham a última escolha e a API valida a associação à instalação.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `mode` | `string enum[LIGHT, DARK]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N01 · `GET URLROOT/app-api/v1/notifications` — Listar avisos e contador de não lidos

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `InboxController` e `WorkspaceController` (Central de notificações e contador de não lidas).
- **Para que serve / o que deve devolver:** Listar notificações do usuário (mais recentes primeiro), com contador de não lidas e paginação; opcionalmente localizar uma notificação por noticeId. Deve devolver `Notices` (items, nextCursor, unread, highWatermark).
- **Regra/contrato (OpenAPI):** Ordenar por criação decrescente, depois ID. Com noticeId, localizar somente o aviso próprio, sem cursor. Se inacessível, coleção vazia.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `noticeId` | query | não | `integer(int64)` | Identificador da notificação. |
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Listar avisos e contador de não lidos | `Notices` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Notices`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "title": "string",
      "body": "string",
      "topic": "AGENDA",
      "createdAt": "2026-12-18T09:00:00-03:00",
      "readAt": "2026-12-18T09:00:00-03:00",
      "target": "HOME",
      "targetId": 1
    }
  ],
  "nextCursor": "string",
  "unread": 1,
  "highWatermark": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Notice>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].body` | `string` | sim | Corpo/texto da notificação exibido ao usuário. |
| `items[].topic` | `string enum[AGENDA, OFFER, REGISTRATION, MESSAGE, FINANCE]` | sim | Assunto da notificação (AGENDA, OFFER, REGISTRATION, MESSAGE, FINANCE). |
| `items[].createdAt` | `string(date-time)` | sim | Data/hora de criação do registro. |
| `items[].readAt` | `string(date-time)` | não | Data/hora em que a notificação foi lida; ausente quando não lida. |
| `items[].target` | `string enum[HOME, AGENDA, EVENT, CHECK, MINUTES, OFFER, PAYMENT, CONTACT, PROFILE, CHAT]` | sim | Destino de navegação sugerido pela notificação (HOME, AGENDA, EVENT, CHECK, MINUTES, OFFER, PAYMENT, CONTACT, PROFILE, CHAT). |
| `items[].targetId` | `integer(int64)` | não | Identificador do objeto alvo (evento, oferta, pagamento, etc.). |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |
| `unread` | `integer(int64)` | sim | Quantidade de notificações não lidas. |
| `highWatermark` | `string` | sim | Maior identificador de notificação já conhecido pelo cliente. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N02 · `PUT URLROOT/app-api/v1/notifications/{noticeId}/read` — Marcar um aviso próprio como lido

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `InboxController` / `DeliverySettingsController` ao tocar em uma notificação.
- **Para que serve / o que deve devolver:** Marcar uma notificação própria como lida. Deve devolver `Unread` (novo contador); 404 NOTICE_UNKNOWN.
- **Regra/contrato (OpenAPI):** 404 NOTICE_UNKNOWN

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `noticeId` | path | sim | `integer(int64)` | Identificador da notificação. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Marcar um aviso próprio como lido | `Unread` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Unread`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "unread": 1
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `unread` | `integer(int64)` | sim | Quantidade de notificações não lidas. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N03 · `PUT URLROOT/app-api/v1/notifications/read` — Marcar o conjunto já recebido

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Contrato previsto; a UI "Marcar todas como lidas" (T33) hoje percorre N02 (`api.readNotice`) para cada aviso em `InboxController.markAll`, sem chamar `api.readAll()`.
- **Para que serve / o que deve devolver:** Marcar como lidas todas as notificações já recebidas até o highWatermark informado. Deve devolver `Unread` (contador restante).
- **Regra/contrato (OpenAPI):** Marcar o conjunto já recebido

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `MarkAll` · exemplo ilustrativo gerado do schema

```json
{
  "through": "string"
}
```

- Descrição do schema: Usar highWatermark da primeira página. Não marcar mensagens posteriores.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `through` | `string` | sim | Identificador limite (highWatermark) até o qual as notificações devem ser marcadas como lidas. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Marcar o conjunto já recebido | `Unread` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Unread`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "unread": 1
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `unread` | `integer(int64)` | sim | Quantidade de notificações não lidas. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N04 · `GET URLROOT/app-api/v1/me/notification-preferences` — Obter preferências por assunto

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `DeliverySettingsController` (Notificações e entrega) e `ProfileController`.
- **Para que serve / o que deve devolver:** Obter as preferências de notificação por assunto e o estado de habilitação da instalação. Deve devolver `Preferences` (agenda, offers, registration, messages, installationEnabled, revision).
- **Regra/contrato (OpenAPI):** Identificar a instalação pela sessão. A configuração efetiva combina inscrição, permissão do sistema e preferências.

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Obter preferências por assunto | `Preferences` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Preferences`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "agenda": true,
  "offers": true,
  "registration": true,
  "messages": true,
  "revision": 1,
  "installationEnabled": true
}
```

- Descrição do schema: messages ativo só na F2. installationEnabled reflete a inscrição consultada. FINANCE vai à central sem push por padrão. Ocultar uma notificação externa não altera o registro da central.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `agenda` | `boolean` | sim | Preferência de notificações do assunto "agenda" (compromissos e presença). |
| `offers` | `boolean` | sim | Habilitação de acesso à área de ofertas (ou lista de ofertas, conforme o contexto). |
| `registration` | `boolean` | sim | Preferência de notificações do assunto "cadastro" (atualizações cadastrais). |
| `messages` | `boolean` | não | Preferência de notificações do assunto "mensagens" (chat). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `installationEnabled` | `boolean` | sim | Indica se esta instalação está autorizada a receber notificações do sistema. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N05 · `PUT URLROOT/app-api/v1/me/notification-preferences` — Salvar preferências por assunto

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `DeliverySettingsController` → alternar um dos 4 assuntos (Notificações e entrega).
- **Para que serve / o que deve devolver:** Salvar as preferências por assunto (com If-Match da revision). Deve devolver `Preferences` atualizado; conflito de revisão retorna 409; erro não altera a UI (preset prefs_save_fails).
- **Regra/contrato (OpenAPI):** Salvar preferências por assunto

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `PrefUpdate` · exemplo ilustrativo gerado do schema

```json
{
  "agenda": true,
  "offers": true,
  "registration": true,
  "messages": true
}
```

- Descrição do schema: Substituir preferências ativas sem apagar as ainda não disponíveis.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `agenda` | `boolean` | sim | Preferência de notificações do assunto "agenda" (compromissos e presença). |
| `offers` | `boolean` | sim | Habilitação de acesso à área de ofertas (ou lista de ofertas, conforme o contexto). |
| `registration` | `boolean` | sim | Preferência de notificações do assunto "cadastro" (atualizações cadastrais). |
| `messages` | `boolean` | não | Habilitação de acesso ao chat/mensagens (ou lista de mensagens, conforme o contexto). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Salvar preferências por assunto | `Preferences` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Preferences`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "agenda": true,
  "offers": true,
  "registration": true,
  "messages": true,
  "revision": 1,
  "installationEnabled": true
}
```

- Descrição do schema: messages ativo só na F2. installationEnabled reflete a inscrição consultada. FINANCE vai à central sem push por padrão. Ocultar uma notificação externa não altera o registro da central.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `agenda` | `boolean` | sim | Preferência de notificações do assunto "agenda" (compromissos e presença). |
| `offers` | `boolean` | sim | Habilitação de acesso à área de ofertas (ou lista de ofertas, conforme o contexto). |
| `registration` | `boolean` | sim | Preferência de notificações do assunto "cadastro" (atualizações cadastrais). |
| `messages` | `boolean` | não | Preferência de notificações do assunto "mensagens" (chat). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `installationEnabled` | `boolean` | sim | Indica se esta instalação está autorizada a receber notificações do sistema. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N06 · `PUT URLROOT/app-api/v1/me/push/{installationId}` — Registrar ou atualizar o canal autorizado

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Registro de push nativo/Web (FCM/APNs/WebPush) — contrato previsto; o mock atual simula permissão/toque sem registrar token remoto.
- **Para que serve / o que deve devolver:** Registrar/atualizar o token de push autorizado para a instalação. Deve devolver 204; valida que o installationId da URL coincide com sessão e corpo (422 INVALID_SUBSCRIPTION).
- **Regra/contrato (OpenAPI):** Comparar ID da URL, corpo e instalação autenticada. Desvincular associação anterior desse destino. 422 INVALID_SUBSCRIPTION

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `installationId` | path | sim | `string(uuid)` | Identificador da instalação do app. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `Subscription` · exemplo ilustrativo gerado do schema

```json
{
  "installationId": "11111111-1111-4111-8111-111111111111",
  "provider": "FCM",
  "token": "string",
  "endpoint": "https://example.com",
  "p256dh": "string",
  "auth": "string"
}
```

- Descrição do schema: FCM/APNS exigem token. WEBPUSH exige endpoint, p256dh e auth. Validar destinos do provedor e impedir requisições a endereços privados.
- Variações condicionais (`oneOf`):  (obrigatórios: token) | provider=WEBPUSH (obrigatórios: endpoint, p256dh, auth)

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `installationId` | `string(uuid)` | sim | Identificador aleatório da instalação do app (compartilhado entre abas no navegador). |
| `provider` | `string enum[FCM, APNS, WEBPUSH]` | sim | Provedor de push (FCM, APNS, WEBPUSH). |
| `token` | `string` | não | Token de registro do provedor de push (FCM/APNs/WebPush). |
| `endpoint` | `string(uri)` | não | URL de endpoint Web Push (quando provider=WEBPUSH). |
| `p256dh` | `string` | não | Chave pública P-256 do cliente para Web Push. |
| `auth` | `string` | não | Chave de autenticação do Web Push (quando provider=WEBPUSH). |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Registrar ou atualizar o canal autorizado | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### N07 · `DELETE URLROOT/app-api/v1/me/push/{installationId}` — Desativar entregas nesta instalação

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Aparência, alertas e dispositivos
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Desativação de push da instalação — contrato previsto (mesma observação de N06).
- **Para que serve / o que deve devolver:** Desativar entregas de push nesta instalação; a central de notificações continua disponível. Deve devolver 204.
- **Regra/contrato (OpenAPI):** A central segue disponível e a permissão do sistema é independente.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `installationId` | path | sim | `string(uuid)` | Identificador da instalação do app. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Desativar entregas nesta instalação | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Pauta, equipe, presença e ata

### E01 · `GET URLROOT/app-api/v1/home` — Resumo pessoal e atalhos

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `HomeController` (Tela Início): próximo compromisso, pauta de hoje, atas pendentes, ofertas, não lidas e valores a receber.
- **Para que serve / o que deve devolver:** Obter o resumo pessoal da Home (next, today, pendingMinutes, offersCount, unreadCount, receivableCents, serverTime). Deve devolver `Home` com dados pessoais permitidos.
- **Regra/contrato (OpenAPI):** Somente dados pessoais permitidos. receivableCents soma todos os saldos próprios em aberto.

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Resumo pessoal e atalhos | `Home` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Home`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "serverTime": "2026-12-18T09:00:00-03:00",
  "next": {
    "id": 1,
    "title": "string",
    "kind": "HEARING",
    "channel": "IN_PERSON",
    "startsAt": "2026-12-18T09:00:00-03:00",
    "zone": "string",
    "caseNumber": "string",
    "place": "string",
    "roles": [
      "CORRESPONDENT"
    ],
    "executor": true,
    "status": "SCHEDULED",
    "checkStatus": "NOT_OPEN",
    "minutesStatus": "NOT_REQUIRED",
    "revision": 1
  },
  "today": [
    {
      "id": 1,
      "title": "string",
      "kind": "HEARING",
      "channel": "IN_PERSON",
      "startsAt": "2026-12-18T09:00:00-03:00",
      "zone": "string",
      "caseNumber": "string",
      "place": "string",
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": true,
      "status": "SCHEDULED",
      "checkStatus": "NOT_OPEN",
      "minutesStatus": "NOT_REQUIRED",
      "revision": 1
    }
  ],
  "pendingMinutes": [
    {
      "id": 1,
      "title": "string",
      "kind": "HEARING",
      "channel": "IN_PERSON",
      "startsAt": "2026-12-18T09:00:00-03:00",
      "zone": "string",
      "caseNumber": "string",
      "place": "string",
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": true,
      "status": "SCHEDULED",
      "checkStatus": "NOT_OPEN",
      "minutesStatus": "NOT_REQUIRED",
      "revision": 1
    }
  ],
  "offersCount": 1,
  "unreadCount": 1,
  "receivableCents": 1
}
```

- Descrição do schema: Lista curta do dia. Priorizar presença aberta no prazo, em atraso e próximo compromisso. A lista completa fica na pauta.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `next` | `EventRow` | não | Próximo compromisso do usuário, quando existir. |
| `next.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `next.title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `next.kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `next.channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `next.startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `next.zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `next.caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `next.place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `next.roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `next.executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `next.status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `next.checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `next.minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `next.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `today` | `array<EventRow>` | sim | Compromissos de hoje. |
| `today[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `today[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `today[].kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `today[].channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `today[].startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `today[].zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `today[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `today[].place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `today[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `today[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `today[].status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação do compromisso: SCHEDULED, FINISHED ou CANCELED. |
| `today[].checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `today[].minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `today[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `pendingMinutes` | `array<EventRow>` | sim | Compromissos com ata pendente. |
| `pendingMinutes[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `pendingMinutes[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `pendingMinutes[].kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `pendingMinutes[].channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `pendingMinutes[].startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `pendingMinutes[].zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `pendingMinutes[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `pendingMinutes[].place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `pendingMinutes[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `pendingMinutes[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `pendingMinutes[].status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação do compromisso: SCHEDULED, FINISHED ou CANCELED. |
| `pendingMinutes[].checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `pendingMinutes[].minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `pendingMinutes[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `offersCount` | `integer(int64)` | sim | Quantidade de ofertas ativas disponíveis para o usuário. |
| `unreadCount` | `integer(int64)` | sim | Quantidade total de notificações não lidas. |
| `receivableCents` | `integer(int64)` | não | Total a receber no período, em centavos. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E02 · `GET URLROOT/app-api/v1/agenda/calendar` — Marcadores e próximas datas

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `AgendaController` (Pauta/calendário: marcadores do mês e próximas datas).
- **Para que serve / o que deve devolver:** Obter o calendário do mês solicitado (dias com totais/pendências e próximas datas). Deve devolver `Calendar` (month, days, upcoming).
- **Regra/contrato (OpenAPI):** Marcadores e próximas datas

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `month` | query | sim | `string` | Mês no formato YYYY-MM. |
| `after` | query | sim | `string(date)` | Cursor/data para buscar próximas datas. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Marcadores e próximas datas | `Calendar` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Calendar`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "month": "string",
  "days": [
    {
      "date": "2026-12-18",
      "total": 1,
      "pending": 1
    }
  ],
  "upcoming": [
    {
      "date": "2026-12-18",
      "total": 1,
      "pending": 1
    }
  ]
}
```

- Descrição do schema: Dias no fuso da pauta. Omitir dias sem itens. upcoming traz até quatro datas posteriores com compromisso.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `month` | `string` | sim | Mês de referência no formato YYYY-MM. |
| `days` | `array<CalendarDay>` | sim | Lista de dias com movimentação/lançamentos. |
| `days[].date` | `string(date)` | sim | Data no formato YYYY-MM-DD. |
| `days[].total` | `integer(int64)` | sim | Quantidade total de itens. |
| `days[].pending` | `integer(int64)` | sim | Quantidade de pendências do dia/objeto. |
| `upcoming` | `array<CalendarDay>` | sim | Próximas datas/dias com compromissos. |
| `upcoming[].date` | `string(date)` | sim | Data no formato YYYY-MM-DD. |
| `upcoming[].total` | `integer(int64)` | sim | Quantidade total de itens. |
| `upcoming[].pending` | `integer(int64)` | sim | Quantidade de pendências do dia/objeto. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E03 · `GET URLROOT/app-api/v1/events` — Lista da pauta e filtro de pendências

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `AgendaController` / `AgendaScreen.eventsOfDay` (Pauta e filtro de pendências/atas).
- **Para que serve / o que deve devolver:** Listar compromissos da pauta (por período/filtro/paginação). Deve devolver `Events` (itens `EventRow`, total, nextCursor); datas inclusivas, ordena por início/id.
- **Regra/contrato (OpenAPI):** Datas inclusivas. Ordenar por início e ID. Filtrar somente vínculos ativos ou histórico autorizado. Em MINUTES_DUE sem período, buscar todas as pendências por vencimento. from e to formam um par obrigatório para os demais filtros. 422 INVALID_RANGE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `from` | query | não | `string(date)` | Data inicial (inclusive) no formato YYYY-MM-DD. |
| `to` | query | não | `string(date)` | Data final (inclusive) no formato YYYY-MM-DD. |
| `filter` | query | não | `string enum[ALL, MINUTES_DUE, CHECK_DUE]` | Filtro de pauta (ex.: PENDING, MINUTES_DUE etc. conforme E03). |
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Lista da pauta e filtro de pendências | `Events` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Events`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "title": "string",
      "kind": "HEARING",
      "channel": "IN_PERSON",
      "startsAt": "2026-12-18T09:00:00-03:00",
      "zone": "string",
      "caseNumber": "string",
      "place": "string",
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": true,
      "status": "SCHEDULED",
      "checkStatus": "NOT_OPEN",
      "minutesStatus": "NOT_REQUIRED",
      "revision": 1
    }
  ],
  "nextCursor": "string",
  "total": 1
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<EventRow>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `items[].channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `items[].startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `items[].zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `items[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `items[].place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `items[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `items[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `items[].status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação do compromisso: SCHEDULED, FINISHED ou CANCELED. |
| `items[].checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `items[].minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `items[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |
| `total` | `integer(int64)` | sim | Quantidade total de itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E04 · `GET URLROOT/app-api/v1/events/{eventId}` — Detalhes e ações autorizadas

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `EventDetailController` (Detalhes do compromisso), `CheckInController`, `CoverageStatusController`, `LocationCheckController`, `MinutesReceiptController`, `SubmitMinutesController`, `InboxController`, `OfferHistoryController`, `AttendanceBoardController`, `TeamEditorController`.
- **Para que serve / o que deve devolver:** Obter o detalhe completo do compromisso e as ações autorizadas para o usuário (rights, team, attendance, minutes, coverage). Deve devolver `Event`; 404 EVENT_UNAVAILABLE se não acessível.
- **Regra/contrato (OpenAPI):** 404 EVENT_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Detalhes e ações autorizadas | `Event` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Event`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "summary": {
    "id": 1,
    "title": "string",
    "kind": "HEARING",
    "channel": "IN_PERSON",
    "startsAt": "2026-12-18T09:00:00-03:00",
    "zone": "string",
    "caseNumber": "string",
    "place": "string",
    "roles": [
      "CORRESPONDENT"
    ],
    "executor": true,
    "status": "SCHEDULED",
    "checkStatus": "NOT_OPEN",
    "minutesStatus": "NOT_REQUIRED",
    "revision": 1
  },
  "rights": {
    "checkIn": true,
    "finish": true,
    "editTeam": true,
    "viewTeam": true,
    "viewFee": true,
    "sendMinutes": true,
    "readMinutes": true,
    "join": true
  },
  "instructions": "string",
  "owner": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "court": "string",
  "parties": [
    "string"
  ],
  "address": "string",
  "room": {
    "label": "string",
    "url": "https://example.com"
  },
  "feeCents": 1,
  "team": {
    "revision": 1,
    "mode": "TEAM",
    "owner": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "participants": [
      {
        "person": {
          "id": 1,
          "name": "string",
          "cpfMasked": "string",
          "oab": "string"
        },
        "roles": [
          "CORRESPONDENT"
        ],
        "executor": true,
        "checkedAt": "2026-12-18T09:00:00-03:00",
        "method": "DECLARATION",
        "eligible": true
      }
    ],
    "editable": true,
    "changes": [
      {
        "at": "2026-12-18T09:00:00-03:00",
        "label": "string",
        "actor": "string"
      }
    ],
    "institutional": true
  },
  "opensAt": "2026-12-18T09:00:00-03:00",
  "dueAt": "2026-12-18T09:00:00-03:00",
  "attendance": {
    "id": 1,
    "eventId": 1,
    "personId": 1,
    "confirmedAt": "2026-12-18T09:00:00-03:00",
    "late": true,
    "method": "DECLARATION",
    "revision": 1,
    "distanceMeters": 0.0,
    "accuracyMeters": 0.0,
    "justification": "string"
  },
  "endedAt": "2026-12-18T09:00:00-03:00",
  "minutesDueAt": "2026-12-18T09:00:00-03:00",
  "minutes": {
    "id": 1,
    "eventId": 1,
    "sentAt": "2026-12-18T09:00:00-03:00",
    "author": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "file": {
      "id": 1,
      "filename": "string",
      "mime": "string",
      "bytes": 1,
      "sha256": "string",
      "uploadedAt": "2026-12-18T09:00:00-03:00"
    }
  },
  "serverTime": "2026-12-18T09:00:00-03:00",
  "coverageAlert": true,
  "missingExecutor": true,
  "hasMissing": true,
  "scheduleRevision": 1,
  "coverageDueAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Dados condicionais conforme canal e autorização. Omitir honorários de terceiros e links revogados.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `summary` | `EventRow` | sim | Resumo do compromisso (título, tipo, horário, local, status, etc.). |
| `summary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `summary.title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `summary.kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `summary.channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `summary.startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `summary.zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `summary.caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `summary.place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `summary.roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `summary.executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `summary.status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `summary.checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `summary.minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `summary.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `rights` | `EventRights` | sim | Permissões efetivas do usuário sobre o compromisso. |
| `rights.checkIn` | `boolean` | sim | Permissão para registrar check-in neste compromisso. |
| `rights.finish` | `boolean` | sim | Permissão para encerrar o atendimento. |
| `rights.editTeam` | `boolean` | sim | Permissão para editar a equipe do compromisso. |
| `rights.viewTeam` | `boolean` | sim | Permissão para visualizar a equipe. |
| `rights.viewFee` | `boolean` | sim | Permissão para visualizar os honorários. |
| `rights.sendMinutes` | `boolean` | sim | Permissão para enviar a ata. |
| `rights.readMinutes` | `boolean` | sim | Permissão para visualizar a ata. |
| `rights.join` | `boolean` | sim | Permissão para entrar na sala virtual/reunião online. |
| `instructions` | `string` | sim | Orientações/observações para execução do compromisso ou da oferta. |
| `owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `court` | `string` | não | Órgão/juízo do compromisso. |
| `parties` | `array<string>` | não | Partes envolvidas no processo. |
| `address` | `string` | não | Endereço textual do local do compromisso. |
| `room` | `Link` | não | Link/sala virtual da audiência online. |
| `room.label` | `string` | sim | Rótulo legível/descritivo. |
| `room.url` | `string(uri)` | sim | URL/recurso externo. |
| `feeCents` | `integer(int64)` | não | Valor dos honorários em centavos. |
| `team` | `Team` | não | Equipe do compromisso (modo, participantes, permissões e histórico). |
| `team.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `team.mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `team.owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `team.owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `team.owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `team.owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `team.owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `team.participants` | `array<Participation>` | sim | Pessoas que participam da equipe/compromisso. |
| `team.participants[].person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `team.participants[].person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `team.participants[].person.name` | `string` | sim | Nome completo/nome do objeto. |
| `team.participants[].person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `team.participants[].person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `team.participants[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `team.participants[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `team.participants[].checkedAt` | `string(date-time)` | não | Data/hora em que a presença foi confirmada. |
| `team.participants[].method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | não | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `team.participants[].eligible` | `boolean` | sim | Indica se a pessoa é elegível para participar da equipe. |
| `team.editable` | `boolean` | sim | Indica se a equipe ainda pode ser editada. |
| `team.changes` | `array<Stamp>` | não | Lista de alterações/histórico de equipe registradas. |
| `team.changes[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `team.changes[].label` | `string` | sim | Rótulo legível/descritivo. |
| `team.changes[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `team.institutional` | `boolean` | sim | Indica se a equipe/compromisso é de caráter institucional. |
| `opensAt` | `string(date-time)` | sim | Data/hora em que o check-in/compromisso é liberado. |
| `dueAt` | `string(date-time)` | sim | Data/hora de vencimento/prazo. |
| `attendance` | `CheckReceipt` | não | Recibo de presença/check-in do compromisso, quando houver. |
| `attendance.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `attendance.eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `attendance.personId` | `integer(int64)` | sim | Identificador da pessoa. |
| `attendance.confirmedAt` | `string(date-time)` | sim | Data/hora da confirmação da presença. |
| `attendance.late` | `boolean` | sim | Indica se o check-in foi registrado após o prazo (em atraso). |
| `attendance.method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | sim | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `attendance.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `attendance.distanceMeters` | `number` | não | Distância calculada entre a posição informada e o local do compromisso, em metros. |
| `attendance.accuracyMeters` | `number` | não | Precisão horizontal informada pelo GPS, em metros. |
| `attendance.justification` | `string` | não | Justificativa informada pelo usuário para o check-in manual. |
| `endedAt` | `string(date-time)` | não | Data/hora de encerramento efetivo do atendimento. |
| `minutesDueAt` | `string(date-time)` | não | Data/hora limite para envio da ata. |
| `minutes` | `MinutesReceipt` | não | Habilitação/objeto de acompanhamento da ata. |
| `minutes.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `minutes.sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `minutes.author` | `PersonRef` | sim | Autor da mensagem ou do registro (SELF = a própria pessoa; EZDOC = a equipe). |
| `minutes.author.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.author.name` | `string` | sim | Nome completo/nome do objeto. |
| `minutes.author.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `minutes.author.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `minutes.file` | `Attachment` | sim | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `minutes.file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `minutes.file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `minutes.file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `minutes.file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `minutes.file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `coverageAlert` | `boolean` | sim | Indica se o alerta de ausência coletiva está ativo para o evento. |
| `missingExecutor` | `boolean` | sim | Indica se há executor ausente/necessário para a equipe. |
| `hasMissing` | `boolean` | não | Indica se há executores sem presença registrada que exigem confirmação para encerrar. |
| `scheduleRevision` | `integer(int64)` | sim | Revisão do agendamento; muda quando o compromisso é reagendado. |
| `coverageDueAt` | `string(date-time)` | sim | Data/hora limite para solicitar/confirmar cobertura do evento. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E05 · `GET URLROOT/app-api/v1/events/{eventId}/team` — Equipe, presença e histórico permitido

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `EventDetailController`, `AttendanceBoardController` e `TeamEditorController` (Equipe do compromisso / presenças).
- **Para que serve / o que deve devolver:** Consultar a equipe do compromisso (participantes, papéis, presença e histórico permitido). Deve devolver `Team` (revision, mode, owner, participants, editable, changes); restrito ao correspondente autorizado.
- **Regra/contrato (OpenAPI):** Restrito ao correspondente autorizado. Exibir presença por CPF sem coordenadas ou justificativa de terceiros. 403 TEAM_PRIVATE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Equipe, presença e histórico permitido | `Team` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Team`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "revision": 1,
  "mode": "TEAM",
  "owner": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "participants": [
    {
      "person": {
        "id": 1,
        "name": "string",
        "cpfMasked": "string",
        "oab": "string"
      },
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": true,
      "checkedAt": "2026-12-18T09:00:00-03:00",
      "method": "DECLARATION",
      "eligible": true
    }
  ],
  "editable": true,
  "changes": [
    {
      "at": "2026-12-18T09:00:00-03:00",
      "label": "string",
      "actor": "string"
    }
  ],
  "institutional": true
}
```

- Descrição do schema: participants inclui o correspondente pessoa física uma única vez e exclui a instituição. eligible indica aptidão atual. Restrito ao responsável autorizado.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `participants` | `array<Participation>` | sim | Pessoas que participam da equipe/compromisso. |
| `participants[].person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `participants[].person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `participants[].person.name` | `string` | sim | Nome completo/nome do objeto. |
| `participants[].person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `participants[].person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `participants[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `participants[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `participants[].checkedAt` | `string(date-time)` | não | Data/hora em que a presença foi confirmada. |
| `participants[].method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | não | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `participants[].eligible` | `boolean` | sim | Indica se a pessoa é elegível para participar da equipe. |
| `editable` | `boolean` | sim | Indica se a equipe ainda pode ser editada. |
| `changes` | `array<Stamp>` | não | Lista de alterações/histórico de equipe registradas. |
| `changes[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `changes[].label` | `string` | sim | Rótulo legível/descritivo. |
| `changes[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `institutional` | `boolean` | sim | Indica se a equipe/compromisso é de caráter institucional. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E06 · `PUT URLROOT/app-api/v1/events/{eventId}/team` — Substituir a composição inteira

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `TeamEditorController` → Salvar equipe/revisão (T14/T15) no evento.
- **Para que serve / o que deve devolver:** Substituir toda a composição da equipe (modo TEAM/SOLO, advogados, prepostos, líderes) aplicando regras de papéis e conflitos. Deve devolver `Team` atualizado; exige If-Match (409 TEAM_LOCKED/422 INVALID_TEAM).
- **Regra/contrato (OpenAPI):** Somente correspondente enquanto editável. Rever a equipe anterior, auditar, recalcular permissões, invalidar acessos e notificar em uma transação. If-Match usa Team.revision de E05. 409 TEAM_LOCKED · 422 INVALID_TEAM

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `TeamInput` · exemplo do contrato: `exemplos/E06_grupo.json`

```json
{
  "mode": "TEAM",
  "lawyerIds": [
    29
  ],
  "representativeIds": [
    38
  ],
  "leadLawyerId": 29,
  "leadRepresentativeId": 38
}
```

- Descrição do schema: O servidor determina o correspondente. SOLO usa apenas o próprio ID em lawyerIds e leadLawyerId, lista de prepostos vazia. TEAM exige responsáveis pelas funções preenchidas.
- Variações condicionais (`oneOf`): mode=SOLO (obrigatórios: leadLawyerId) | mode=TEAM

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `lawyerIds` | `array<integer(int64)>` | sim | Identificadores das pessoas que atuam como advogadas. |
| `representativeIds` | `array<integer(int64)>` | sim | Identificadores das pessoas que atuam como prepostas. |
| `leadLawyerId` | `integer(int64)` | não | Identificador do advogado responsável/líder da equipe. |
| `leadRepresentativeId` | `integer(int64)` | não | Identificador do preposto responsável/líder da equipe. |

_Outros exemplos disponíveis no contrato:_ `exemplos/E06_grupo.json`, `exemplos/E06_individual.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Substituir a composição inteira | `Team` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Team`):**

- Exemplo: do contrato `exemplos/E06_grupo.json`

```json
{
  "revision": 3,
  "mode": "TEAM",
  "owner": {
    "id": 23,
    "name": "Pessoa de Teste"
  },
  "participants": [
    {
      "person": {
        "id": 23,
        "name": "Pessoa de Teste"
      },
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": false,
      "eligible": true
    },
    {
      "person": {
        "id": 29,
        "name": "Pessoa A"
      },
      "roles": [
        "LAWYER"
      ],
      "executor": true,
      "eligible": true
    },
    {
      "person": {
        "id": 38,
        "name": "Pessoa B"
      },
      "roles": [
        "REPRESENTATIVE"
      ],
      "executor": true,
      "eligible": true
    }
  ],
  "editable": true,
  "institutional": false
}
```

- Descrição do schema: participants inclui o correspondente pessoa física uma única vez e exclui a instituição. eligible indica aptidão atual. Restrito ao responsável autorizado.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `participants` | `array<Participation>` | sim | Pessoas que participam da equipe/compromisso. |
| `participants[].person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `participants[].person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `participants[].person.name` | `string` | sim | Nome completo/nome do objeto. |
| `participants[].person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `participants[].person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `participants[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `participants[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `participants[].checkedAt` | `string(date-time)` | não | Data/hora em que a presença foi confirmada. |
| `participants[].method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | não | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `participants[].eligible` | `boolean` | sim | Indica se a pessoa é elegível para participar da equipe. |
| `editable` | `boolean` | sim | Indica se a equipe ainda pode ser editada. |
| `changes` | `array<Stamp>` | não | Lista de alterações/histórico de equipe registradas. |
| `changes[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `changes[].label` | `string` | sim | Rótulo legível/descritivo. |
| `changes[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `institutional` | `boolean` | sim | Indica se a equipe/compromisso é de caráter institucional. |

_Outros exemplos de resposta disponíveis:_ `exemplos/E06_grupo.json`, `exemplos/E06_individual.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E07 · `POST URLROOT/app-api/v1/events/{eventId}/check-ins` — Registrar a própria presença sem GPS

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `CheckInController` / `EventDetailController` → Confirmar presença (T16 online/sem localização; sem GPS F2).
- **Para que serve / o que deve devolver:** Registrar a própria presença sem GPS (declaração/online). Deve devolver `CheckReceipt` (201 na primeira vez, 200 se já existia); 409 GPS_REQUIRED em presencial com F2.
- **Regra/contrato (OpenAPI):** Validação temporal e de vínculo na gravação. Se já existe, responder 200 com o mesmo registro. Nunca marcar entrada pelo link da sala. Presencial com F2 ativa exige G02 e rejeita E07 com 409 GPS_REQUIRED. 409 CHECK_NOT_OPEN · 409 CHECK_CLOSED · 403 LINK_REVOKED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `CheckInput` · exemplo do contrato: `exemplos/E07_declaracao.json`

```json
{
  "confirmed": true
}
```

- Descrição do schema: Fase 1. Requer true. Identidade e horário vêm do servidor. O esquema rejeita localização, usuário e horário fornecidos pelo cliente.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `confirmed` | `boolean = True` | sim | Confirmação explícita do usuário para concluir a ação. |

_Outros exemplos disponíveis no contrato:_ `exemplos/E07_declaracao.json`, `exemplos/E07_online.json`, `exemplos/E07_repetido.json`, `exemplos/E07_revogado.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Presença já registrada pela mesma pessoa. | `CheckReceipt` |
| 201 | Registrar a própria presença sem GPS | `CheckReceipt` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`CheckReceipt`):**

- Exemplo: do contrato `exemplos/E07_repetido.json`

```json
{
  "id": 33,
  "eventId": 13,
  "personId": 23,
  "confirmedAt": "2027-02-16T07:30:00-03:00",
  "late": false,
  "method": "DECLARATION",
  "revision": 1
}
```

- Descrição do schema: Instante e atraso calculados pelo servidor. Distância, precisão e justificativa são privadas, somente na F2, apenas no recibo do próprio autor.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `personId` | `integer(int64)` | sim | Identificador da pessoa. |
| `confirmedAt` | `string(date-time)` | sim | Data/hora da confirmação da presença. |
| `late` | `boolean` | sim | Indica se o check-in foi registrado após o prazo (em atraso). |
| `method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | sim | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `distanceMeters` | `number` | não | Distância calculada entre a posição informada e o local do compromisso, em metros. |
| `accuracyMeters` | `number` | não | Precisão horizontal informada pelo GPS, em metros. |
| `justification` | `string` | não | Justificativa informada pelo usuário para o check-in manual. |

_Outros exemplos de resposta disponíveis:_ `exemplos/E07_declaracao.json`, `exemplos/E07_online.json`, `exemplos/E07_repetido.json`, `exemplos/E07_revogado.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E08 · `POST URLROOT/app-api/v1/events/{eventId}/finish` — Registrar término efetivo

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `FinishController` / `EventDetailController` → Concluir atendimento (T17).
- **Para que serve / o que deve devolver:** Encerrar efetivamente o atendimento, congelar presenças, gravar endedAt e calcular minutesDueAt. Deve devolver `Event` atualizado; 409 MISSING_PENDING quando falta confirmar ausente, 409 NOT_STARTED se antes do início.
- **Regra/contrato (OpenAPI):** Congelar presenças, gravar endedAt no servidor e calcular minutesDueAt apenas para audiência. If-Match usa summary.revision de E04. hasMissing informa se é necessário confirmar ausências sem expor a equipe. 409 MISSING_PENDING · 409 NOT_STARTED · 403 FINISH_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `FinishInput` · exemplo ilustrativo gerado do schema

```json
{
  "acceptMissing": true
}
```

- Descrição do schema: Confirmar de modo explícito o encerramento da coleta se ainda houver ausentes.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `acceptMissing` | `boolean` | sim | Confirma que as ausências sem registro podem ser encerradas junto com o atendimento. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Registrar término efetivo | `Event` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Event`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "summary": {
    "id": 1,
    "title": "string",
    "kind": "HEARING",
    "channel": "IN_PERSON",
    "startsAt": "2026-12-18T09:00:00-03:00",
    "zone": "string",
    "caseNumber": "string",
    "place": "string",
    "roles": [
      "CORRESPONDENT"
    ],
    "executor": true,
    "status": "SCHEDULED",
    "checkStatus": "NOT_OPEN",
    "minutesStatus": "NOT_REQUIRED",
    "revision": 1
  },
  "rights": {
    "checkIn": true,
    "finish": true,
    "editTeam": true,
    "viewTeam": true,
    "viewFee": true,
    "sendMinutes": true,
    "readMinutes": true,
    "join": true
  },
  "instructions": "string",
  "owner": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "court": "string",
  "parties": [
    "string"
  ],
  "address": "string",
  "room": {
    "label": "string",
    "url": "https://example.com"
  },
  "feeCents": 1,
  "team": {
    "revision": 1,
    "mode": "TEAM",
    "owner": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "participants": [
      {
        "person": {
          "id": 1,
          "name": "string",
          "cpfMasked": "string",
          "oab": "string"
        },
        "roles": [
          "CORRESPONDENT"
        ],
        "executor": true,
        "checkedAt": "2026-12-18T09:00:00-03:00",
        "method": "DECLARATION",
        "eligible": true
      }
    ],
    "editable": true,
    "changes": [
      {
        "at": "2026-12-18T09:00:00-03:00",
        "label": "string",
        "actor": "string"
      }
    ],
    "institutional": true
  },
  "opensAt": "2026-12-18T09:00:00-03:00",
  "dueAt": "2026-12-18T09:00:00-03:00",
  "attendance": {
    "id": 1,
    "eventId": 1,
    "personId": 1,
    "confirmedAt": "2026-12-18T09:00:00-03:00",
    "late": true,
    "method": "DECLARATION",
    "revision": 1,
    "distanceMeters": 0.0,
    "accuracyMeters": 0.0,
    "justification": "string"
  },
  "endedAt": "2026-12-18T09:00:00-03:00",
  "minutesDueAt": "2026-12-18T09:00:00-03:00",
  "minutes": {
    "id": 1,
    "eventId": 1,
    "sentAt": "2026-12-18T09:00:00-03:00",
    "author": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "file": {
      "id": 1,
      "filename": "string",
      "mime": "string",
      "bytes": 1,
      "sha256": "string",
      "uploadedAt": "2026-12-18T09:00:00-03:00"
    }
  },
  "serverTime": "2026-12-18T09:00:00-03:00",
  "coverageAlert": true,
  "missingExecutor": true,
  "hasMissing": true,
  "scheduleRevision": 1,
  "coverageDueAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Dados condicionais conforme canal e autorização. Omitir honorários de terceiros e links revogados.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `summary` | `EventRow` | sim | Resumo do compromisso (título, tipo, horário, local, status, etc.). |
| `summary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `summary.title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `summary.kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `summary.channel` | `string enum[IN_PERSON, ONLINE]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `summary.startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `summary.zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `summary.caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `summary.place` | `string` | sim | Local do compromisso (nome do fórum/cartório/local). |
| `summary.roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `summary.executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `summary.status` | `string enum[SCHEDULED, FINISHED, CANCELED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `summary.checkStatus` | `CheckState (enum[NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT])` | sim | Situação atual do check-in (NOT_OPEN, OPEN, OVERDUE, CONFIRMED, CLOSED, EXEMPT). |
| `summary.minutesStatus` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata (NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT). |
| `summary.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `rights` | `EventRights` | sim | Permissões efetivas do usuário sobre o compromisso. |
| `rights.checkIn` | `boolean` | sim | Permissão para registrar check-in neste compromisso. |
| `rights.finish` | `boolean` | sim | Permissão para encerrar o atendimento. |
| `rights.editTeam` | `boolean` | sim | Permissão para editar a equipe do compromisso. |
| `rights.viewTeam` | `boolean` | sim | Permissão para visualizar a equipe. |
| `rights.viewFee` | `boolean` | sim | Permissão para visualizar os honorários. |
| `rights.sendMinutes` | `boolean` | sim | Permissão para enviar a ata. |
| `rights.readMinutes` | `boolean` | sim | Permissão para visualizar a ata. |
| `rights.join` | `boolean` | sim | Permissão para entrar na sala virtual/reunião online. |
| `instructions` | `string` | sim | Orientações/observações para execução do compromisso ou da oferta. |
| `owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `court` | `string` | não | Órgão/juízo do compromisso. |
| `parties` | `array<string>` | não | Partes envolvidas no processo. |
| `address` | `string` | não | Endereço textual do local do compromisso. |
| `room` | `Link` | não | Link/sala virtual da audiência online. |
| `room.label` | `string` | sim | Rótulo legível/descritivo. |
| `room.url` | `string(uri)` | sim | URL/recurso externo. |
| `feeCents` | `integer(int64)` | não | Valor dos honorários em centavos. |
| `team` | `Team` | não | Equipe do compromisso (modo, participantes, permissões e histórico). |
| `team.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `team.mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `team.owner` | `PersonRef` | sim | Pessoa responsável/correspondente dono do compromisso. |
| `team.owner.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `team.owner.name` | `string` | sim | Nome completo/nome do objeto. |
| `team.owner.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `team.owner.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `team.participants` | `array<Participation>` | sim | Pessoas que participam da equipe/compromisso. |
| `team.participants[].person` | `PersonRef` | sim | Referência resumida da pessoa (id, nome, CPF mascarado, OAB). |
| `team.participants[].person.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `team.participants[].person.name` | `string` | sim | Nome completo/nome do objeto. |
| `team.participants[].person.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `team.participants[].person.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `team.participants[].roles` | `array<Role (enum[CORRESPONDENT, LAWYER, REPRESENTATIVE])>` | sim | Papéis da pessoa no compromisso (CORRESPONDENT, LAWYER, REPRESENTATIVE). |
| `team.participants[].executor` | `boolean` | sim | Indica se a pessoa atua como executora (advogado/preposto) do compromisso. |
| `team.participants[].checkedAt` | `string(date-time)` | não | Data/hora em que a presença foi confirmada. |
| `team.participants[].method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | não | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `team.participants[].eligible` | `boolean` | sim | Indica se a pessoa é elegível para participar da equipe. |
| `team.editable` | `boolean` | sim | Indica se a equipe ainda pode ser editada. |
| `team.changes` | `array<Stamp>` | não | Lista de alterações/histórico de equipe registradas. |
| `team.changes[].at` | `string(date-time)` | sim | Data/hora do evento/histórico. |
| `team.changes[].label` | `string` | sim | Rótulo legível/descritivo. |
| `team.changes[].actor` | `string` | não | Nome ou identificador de quem praticou a ação registrada no histórico. |
| `team.institutional` | `boolean` | sim | Indica se a equipe/compromisso é de caráter institucional. |
| `opensAt` | `string(date-time)` | sim | Data/hora em que o check-in/compromisso é liberado. |
| `dueAt` | `string(date-time)` | sim | Data/hora de vencimento/prazo. |
| `attendance` | `CheckReceipt` | não | Recibo de presença/check-in do compromisso, quando houver. |
| `attendance.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `attendance.eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `attendance.personId` | `integer(int64)` | sim | Identificador da pessoa. |
| `attendance.confirmedAt` | `string(date-time)` | sim | Data/hora da confirmação da presença. |
| `attendance.late` | `boolean` | sim | Indica se o check-in foi registrado após o prazo (em atraso). |
| `attendance.method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | sim | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `attendance.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `attendance.distanceMeters` | `number` | não | Distância calculada entre a posição informada e o local do compromisso, em metros. |
| `attendance.accuracyMeters` | `number` | não | Precisão horizontal informada pelo GPS, em metros. |
| `attendance.justification` | `string` | não | Justificativa informada pelo usuário para o check-in manual. |
| `endedAt` | `string(date-time)` | não | Data/hora de encerramento efetivo do atendimento. |
| `minutesDueAt` | `string(date-time)` | não | Data/hora limite para envio da ata. |
| `minutes` | `MinutesReceipt` | não | Habilitação/objeto de acompanhamento da ata. |
| `minutes.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `minutes.sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `minutes.author` | `PersonRef` | sim | Autor da mensagem ou do registro (SELF = a própria pessoa; EZDOC = a equipe). |
| `minutes.author.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.author.name` | `string` | sim | Nome completo/nome do objeto. |
| `minutes.author.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `minutes.author.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `minutes.file` | `Attachment` | sim | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `minutes.file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `minutes.file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `minutes.file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `minutes.file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `minutes.file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `minutes.file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `coverageAlert` | `boolean` | sim | Indica se o alerta de ausência coletiva está ativo para o evento. |
| `missingExecutor` | `boolean` | sim | Indica se há executor ausente/necessário para a equipe. |
| `hasMissing` | `boolean` | não | Indica se há executores sem presença registrada que exigem confirmação para encerrar. |
| `scheduleRevision` | `integer(int64)` | sim | Revisão do agendamento; muda quando o compromisso é reagendado. |
| `coverageDueAt` | `string(date-time)` | sim | Data/hora limite para solicitar/confirmar cobertura do evento. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E09 · `GET URLROOT/app-api/v1/events/{eventId}/minutes` — Consultar estado e protocolo da ata

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Contrato previsto (consulta de ata por `GET /events/{eventId}/minutes`); a UI atual obtém estado/recibo via `api.event(eventId)` em `SubmitMinutesController`/`MinutesReceiptController` e o mock responde localmente — não há chamada direta a E09 no cliente atual.
- **Para que serve / o que deve devolver:** Consultar estado e protocolo da ata do evento (pendente/enviada, prazo, recibo). Deve devolver `MinutesView` (eventId, status, dueAt, canSend, receipt).
- **Regra/contrato (OpenAPI):** Consultar estado e protocolo da ata

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Consultar estado e protocolo da ata | `MinutesView` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`MinutesView`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "eventId": 1,
  "status": "NOT_REQUIRED",
  "dueAt": "2026-12-18T09:00:00-03:00",
  "canSend": true,
  "receipt": {
    "id": 1,
    "eventId": 1,
    "sentAt": "2026-12-18T09:00:00-03:00",
    "author": {
      "id": 1,
      "name": "string",
      "cpfMasked": "string",
      "oab": "string"
    },
    "file": {
      "id": 1,
      "filename": "string",
      "mime": "string",
      "bytes": 1,
      "sha256": "string",
      "uploadedAt": "2026-12-18T09:00:00-03:00"
    }
  }
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `status` | `MinutesState (enum[NOT_REQUIRED, WAITING_END, DUE, OVERDUE, SENT])` | sim | Situação da ata: NOT_REQUIRED, WAITING_END, DUE, OVERDUE ou SENT. |
| `dueAt` | `string(date-time)` | não | Data/hora de vencimento/prazo. |
| `canSend` | `boolean` | sim | Indica se o usuário pode enviar a ata deste evento. |
| `receipt` | `MinutesReceipt` | não | Recibo/comprovante de protocolo da ata ou presença. |
| `receipt.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `receipt.eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `receipt.sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `receipt.author` | `PersonRef` | sim | Autor da mensagem ou do registro (SELF = a própria pessoa; EZDOC = a equipe). |
| `receipt.author.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `receipt.author.name` | `string` | sim | Nome completo/nome do objeto. |
| `receipt.author.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `receipt.author.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `receipt.file` | `Attachment` | sim | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `receipt.file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `receipt.file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `receipt.file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `receipt.file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `receipt.file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `receipt.file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E10 · `POST URLROOT/app-api/v1/events/{eventId}/minutes` — Protocolar a primeira ata válida

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `SubmitMinutesController` → Confirmar envio da ata (T18/T19).
- **Para que serve / o que deve devolver:** Protocolar a primeira ata válida (uploadId), encerrando a pendência para todos. Deve devolver `MinutesReceipt` (201) com protocolo, autor e arquivo; 409 MINUTES_ALREADY_SENT/EVENT_NOT_FINISHED.
- **Regra/contrato (OpenAPI):** Qualquer vinculado. Em disputa buscar E09. Um protocolo, um arquivo e cancelamento dos avisos para todos. 409 MINUTES_ALREADY_SENT · 409 EVENT_NOT_FINISHED · 422 INVALID_UPLOAD

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `MinutesInput` · exemplo do contrato: `exemplos/E10_ata.json`

```json
{
  "uploadId": 30
}
```

- Descrição do schema: Arquivo validado da finalidade MINUTES, ligado à mesma audiência.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `uploadId` | `integer(int64)` | sim | Identificador do upload temporário. |

_Outros exemplos disponíveis no contrato:_ `exemplos/E10_ata.json`, `exemplos/E10_concorrente.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Protocolar a primeira ata válida | `MinutesReceipt` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`MinutesReceipt`):**

- Exemplo: do contrato `exemplos/E10_ata.json`

```json
{
  "id": 10,
  "eventId": 13,
  "sentAt": "2027-02-16T09:43:00-03:00",
  "author": {
    "id": 23,
    "name": "Pessoa de Teste"
  },
  "file": {
    "id": 9,
    "filename": "exemplo.pdf",
    "mime": "application/pdf",
    "bytes": 20971520,
    "sha256": "9b54c4bd9040deca12838226f871b6518ad50d70f6187bdd61f9ede4fc54e6fb",
    "uploadedAt": "2027-02-16T09:42:00-03:00"
  }
}
```

- Descrição do schema: Primeiro envio aceito encerra a pendência de toda a audiência.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `author` | `PersonRef` | sim | Autor da mensagem ou do registro (SELF = a própria pessoa; EZDOC = a equipe). |
| `author.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `author.name` | `string` | sim | Nome completo/nome do objeto. |
| `author.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `author.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `file` | `Attachment` | sim | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

_Outros exemplos de resposta disponíveis:_ `exemplos/E10_ata.json`, `exemplos/E10_concorrente.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### E11 · `POST URLROOT/app-api/v1/events/{eventId}/coverage-alerts` — Solicitar conferência de ausência coletiva

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Pauta, equipe, presença e ata
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** Contrato previsto (T35 Cobertura/alerta de ausência coletiva); a UI atual lê `coverageAlert` do próprio `Event` em `CoverageStatusController` e não chama POST /coverage-alerts diretamente. O mock e os testes unitários cobrem a operação.
- **Para que serve / o que deve devolver:** Solicitar conferência de ausência coletiva enviando a revisão do agendamento; registrar incidente/alerta quando não houver confirmações. Deve devolver `CoverageResult` (state, checkedAt, incidentId).
- **Regra/contrato (OpenAPI):** Um sinal do cliente ativo complementa o agendador do servidor. Se não houver confirmações, registrar incidente, notificação interna e evento para WhatsApp na mesma transação. Um incidente por agendamento. 409 TOO_EARLY · 409 SCHEDULE_CHANGED · 403 LINK_REVOKED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `CoverageSignal` · exemplo do contrato: `exemplos/E11_alerta.json`

```json
{
  "scheduleRevision": 3
}
```

- Descrição do schema: Versão do agendamento que originou a checagem. O servidor confirma o relógio e a contagem oficial. Não inclui telefone nem texto livre.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `scheduleRevision` | `integer(int64)` | sim | Revisão do agendamento; muda quando o compromisso é reagendado. |

_Outros exemplos disponíveis no contrato:_ `exemplos/E11_alerta.json`, `exemplos/E11_coberto.json`, `exemplos/E11_existente.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Solicitar conferência de ausência coletiva | `CoverageResult` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`CoverageResult`):**

- Exemplo: do contrato `exemplos/E11_alerta.json`

```json
{
  "state": "CREATED",
  "checkedAt": "2027-02-16T13:00:00-03:00",
  "incidentId": 14
}
```

- Descrição do schema: CREATED ou EXISTING indica um único incidente da operação. Nenhum dado de colegas, destinatário ou segredo do provedor.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `state` | `string enum[CREATED, EXISTING, COVERED, CLOSED]` | sim | Resultado da solicitação de cobertura: CREATED, EXISTING, COVERED ou CLOSED. |
| `checkedAt` | `string(date-time)` | sim | Data/hora em que a presença foi confirmada. |
| `incidentId` | `integer(int64)` | não | Identificador do incidente de cobertura gerado/registrado. |

_Outros exemplos de resposta disponíveis:_ `exemplos/E11_alerta.json`, `exemplos/E11_coberto.json`, `exemplos/E11_existente.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Ofertas

### O01 · `GET URLROOT/app-api/v1/offers` — Convites ativos em ordem de expiração

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Ofertas
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `OffersController` e `HomeController` (Ofertas disponíveis; contagem na Home).
- **Para que serve / o que deve devolver:** Listar convites ativos do usuário em ordem de expiração, com paginação. Deve devolver `Offers` com itens `Offer` (termos, validade, status) e nextCursor.
- **Regra/contrato (OpenAPI):** Convites ativos em ordem de expiração

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Convites ativos em ordem de expiração | `Offers` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Offers`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "kind": "HEARING",
      "title": "string",
      "channel": "ONLINE",
      "startsAt": "2026-12-18T09:00:00-03:00",
      "zone": "string",
      "address": "string",
      "feeCents": 1,
      "instructions": "string",
      "status": "OPEN",
      "offeredAt": "2026-12-18T09:00:00-03:00",
      "expiresAt": "2026-12-18T09:00:00-03:00",
      "warningAt": "2026-12-18T09:00:00-03:00",
      "serverTime": "2026-12-18T09:00:00-03:00",
      "revision": 1,
      "eventId": 1,
      "decidedAt": "2026-12-18T09:00:00-03:00"
    }
  ],
  "nextCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Offer>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].channel` | `string enum[ONLINE, IN_PERSON]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `items[].startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `items[].zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `items[].address` | `string` | sim | Endereço textual do local do compromisso. |
| `items[].feeCents` | `integer(int64)` | sim | Valor dos honorários em centavos. |
| `items[].instructions` | `string` | não | Orientações/observações para execução do compromisso ou da oferta. |
| `items[].status` | `OfferState (enum[OPEN, ACCEPTED, DECLINED, EXPIRED])` | sim | Situação da oferta: OPEN, ACCEPTED, DECLINED ou EXPIRED. |
| `items[].offeredAt` | `string(date-time)` | sim | Data/hora em que a oferta foi recebida/disponibilizada. |
| `items[].expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `items[].warningAt` | `string(date-time)` | sim | Data/hora em que um aviso prévio de expiração deve ser exibido. |
| `items[].serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `items[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `items[].eventId` | `integer(int64)` | não | Identificador do compromisso (evento). |
| `items[].decidedAt` | `string(date-time)` | não | Data/hora em que a oferta foi aceita, recusada ou expirou. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### O02 · `GET URLROOT/app-api/v1/offers/{offerId}` — Termos, validade e situação da oferta

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Ofertas
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `OfferDetailController`, `TeamEditorController`, `InboxController`/`DeliverySettingsController` ao abrir uma oferta (inclusive por notificação).
- **Para que serve / o que deve devolver:** Obter termos, validade, equipe/status de uma oferta específica. Deve devolver `Offer`; a revision é base para O04/O05; 404 OFFER_UNAVAILABLE.
- **Regra/contrato (OpenAPI):** A revisão do convite é a base para O04 e O05. 404 OFFER_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `offerId` | path | sim | `integer(int64)` | Identificador da oferta. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Termos, validade e situação da oferta | `Offer` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Offer`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "kind": "HEARING",
  "title": "string",
  "channel": "ONLINE",
  "startsAt": "2026-12-18T09:00:00-03:00",
  "zone": "string",
  "address": "string",
  "feeCents": 1,
  "instructions": "string",
  "status": "OPEN",
  "offeredAt": "2026-12-18T09:00:00-03:00",
  "expiresAt": "2026-12-18T09:00:00-03:00",
  "warningAt": "2026-12-18T09:00:00-03:00",
  "serverTime": "2026-12-18T09:00:00-03:00",
  "revision": 1,
  "eventId": 1,
  "decidedAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Projeção do convite pessoal. Sem os demais candidatos. Só devolver eventId se ainda visível.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `channel` | `string enum[ONLINE, IN_PERSON]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `address` | `string` | sim | Endereço textual do local do compromisso. |
| `feeCents` | `integer(int64)` | sim | Valor dos honorários em centavos. |
| `instructions` | `string` | não | Orientações/observações para execução do compromisso ou da oferta. |
| `status` | `OfferState (enum[OPEN, ACCEPTED, DECLINED, EXPIRED])` | sim | Situação da oferta: OPEN, ACCEPTED, DECLINED ou EXPIRED. |
| `offeredAt` | `string(date-time)` | sim | Data/hora em que a oferta foi recebida/disponibilizada. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `warningAt` | `string(date-time)` | sim | Data/hora em que um aviso prévio de expiração deve ser exibido. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `eventId` | `integer(int64)` | não | Identificador do compromisso (evento). |
| `decidedAt` | `string(date-time)` | não | Data/hora em que a oferta foi aceita, recusada ou expirou. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### O03 · `GET URLROOT/app-api/v1/offers/history` — Histórico pessoal de ofertas

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Ofertas
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `OfferHistoryController` (Histórico de ofertas: abas Todas/Abertas/Aceitas/Recusadas/Expiradas).
- **Para que serve / o que deve devolver:** Listar o histórico pessoal de ofertas com filtro opcional de status e paginação (ordem de recebimento decrescente). Deve devolver `Offers`; omitir status = Todas.
- **Regra/contrato (OpenAPI):** Omitir status para Todas. Ordenar por recebimento decrescente.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `status` | query | não | `OfferState (enum[OPEN, ACCEPTED, DECLINED, EXPIRED])` | Filtro por situação (valores do enum OfferState). |
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Histórico pessoal de ofertas | `Offers` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Offers`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "kind": "HEARING",
      "title": "string",
      "channel": "ONLINE",
      "startsAt": "2026-12-18T09:00:00-03:00",
      "zone": "string",
      "address": "string",
      "feeCents": 1,
      "instructions": "string",
      "status": "OPEN",
      "offeredAt": "2026-12-18T09:00:00-03:00",
      "expiresAt": "2026-12-18T09:00:00-03:00",
      "warningAt": "2026-12-18T09:00:00-03:00",
      "serverTime": "2026-12-18T09:00:00-03:00",
      "revision": 1,
      "eventId": 1,
      "decidedAt": "2026-12-18T09:00:00-03:00"
    }
  ],
  "nextCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Offer>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].channel` | `string enum[ONLINE, IN_PERSON]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `items[].startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `items[].zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `items[].address` | `string` | sim | Endereço textual do local do compromisso. |
| `items[].feeCents` | `integer(int64)` | sim | Valor dos honorários em centavos. |
| `items[].instructions` | `string` | não | Orientações/observações para execução do compromisso ou da oferta. |
| `items[].status` | `OfferState (enum[OPEN, ACCEPTED, DECLINED, EXPIRED])` | sim | Situação da oferta: OPEN, ACCEPTED, DECLINED ou EXPIRED. |
| `items[].offeredAt` | `string(date-time)` | sim | Data/hora em que a oferta foi recebida/disponibilizada. |
| `items[].expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `items[].warningAt` | `string(date-time)` | sim | Data/hora em que um aviso prévio de expiração deve ser exibido. |
| `items[].serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `items[].revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `items[].eventId` | `integer(int64)` | não | Identificador do compromisso (evento). |
| `items[].decidedAt` | `string(date-time)` | não | Data/hora em que a oferta foi aceita, recusada ou expirou. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### O04 · `POST URLROOT/app-api/v1/offers/{offerId}/accept` — Aceitar e vincular a equipe

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Ofertas
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `TeamEditorController` → Aceitar oferta (revisão da equipe / T28).
- **Para que serve / o que deve devolver:** Aceitar a oferta com a equipe escolhida (TeamInput) dentro da validade e gerar o compromisso na pauta. Deve devolver `Accepted` (offerId, eventId, acceptedAt); 410 OFFER_EXPIRED/409 ALREADY_ASSIGNED/422 INVALID_TEAM.
- **Regra/contrato (OpenAPI):** Comparar agora < expiresAt, dono atual da vez e equipe em uma transação. Gerar evento de atualização para a pauta. 410 OFFER_EXPIRED · 409 ALREADY_ASSIGNED · 422 INVALID_TEAM

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `offerId` | path | sim | `integer(int64)` | Identificador da oferta. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `TeamInput` · exemplo do contrato: `exemplos/O04_aceite.json`

```json
{
  "mode": "TEAM",
  "lawyerIds": [
    29
  ],
  "representativeIds": [
    38
  ],
  "leadLawyerId": 29,
  "leadRepresentativeId": 38
}
```

- Descrição do schema: O servidor determina o correspondente. SOLO usa apenas o próprio ID em lawyerIds e leadLawyerId, lista de prepostos vazia. TEAM exige responsáveis pelas funções preenchidas.
- Variações condicionais (`oneOf`): mode=SOLO (obrigatórios: leadLawyerId) | mode=TEAM

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `mode` | `string enum[TEAM, SOLO]` | sim | Modo de operação (LIGHT/DARK para aparência; TEAM/SOLO para equipe). |
| `lawyerIds` | `array<integer(int64)>` | sim | Identificadores das pessoas que atuam como advogadas. |
| `representativeIds` | `array<integer(int64)>` | sim | Identificadores das pessoas que atuam como prepostas. |
| `leadLawyerId` | `integer(int64)` | não | Identificador do advogado responsável/líder da equipe. |
| `leadRepresentativeId` | `integer(int64)` | não | Identificador do preposto responsável/líder da equipe. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Aceitar e vincular a equipe | `Accepted` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`Accepted`):**

- Exemplo: do contrato `exemplos/O04_aceite.json`

```json
{
  "offerId": 32,
  "eventId": 13,
  "acceptedAt": "2027-02-16T07:02:00-03:00"
}
```

- Descrição do schema: O servidor cria um compromisso ou atribui o já existente uma única vez.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `offerId` | `integer(int64)` | sim | Identificador da oferta. |
| `eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `acceptedAt` | `string(date-time)` | sim | Data/hora em que a oferta foi aceita. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### O05 · `POST URLROOT/app-api/v1/offers/{offerId}/decline` — Recusar e liberar a vez seguinte

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Ofertas
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `OfferDetailController` → Recusar oferta (com confirmação).
- **Para que serve / o que deve devolver:** Recusar a oferta e liberar a vez seguinte. Deve devolver `Offer` atualizado (status DECLINED); 409 OFFER_DECIDED/410 OFFER_EXPIRED.
- **Regra/contrato (OpenAPI):** 410 OFFER_EXPIRED · 409 OFFER_DECIDED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `offerId` | path | sim | `integer(int64)` | Identificador da oferta. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Recusar e liberar a vez seguinte | `Offer` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Offer`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "kind": "HEARING",
  "title": "string",
  "channel": "ONLINE",
  "startsAt": "2026-12-18T09:00:00-03:00",
  "zone": "string",
  "address": "string",
  "feeCents": 1,
  "instructions": "string",
  "status": "OPEN",
  "offeredAt": "2026-12-18T09:00:00-03:00",
  "expiresAt": "2026-12-18T09:00:00-03:00",
  "warningAt": "2026-12-18T09:00:00-03:00",
  "serverTime": "2026-12-18T09:00:00-03:00",
  "revision": 1,
  "eventId": 1,
  "decidedAt": "2026-12-18T09:00:00-03:00"
}
```

- Descrição do schema: Projeção do convite pessoal. Sem os demais candidatos. Só devolver eventId se ainda visível.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `kind` | `string enum[HEARING, DILIGENCE]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `channel` | `string enum[ONLINE, IN_PERSON]` | sim | Canal do aplicativo (PRODUCTION ou TEST). |
| `startsAt` | `string(date-time)` | sim | Data/hora de início do compromisso/oferta. |
| `zone` | `string` | sim | Fuso horário IANA (ex.: America/Sao_Paulo). |
| `address` | `string` | sim | Endereço textual do local do compromisso. |
| `feeCents` | `integer(int64)` | sim | Valor dos honorários em centavos. |
| `instructions` | `string` | não | Orientações/observações para execução do compromisso ou da oferta. |
| `status` | `OfferState (enum[OPEN, ACCEPTED, DECLINED, EXPIRED])` | sim | Situação da oferta: OPEN, ACCEPTED, DECLINED ou EXPIRED. |
| `offeredAt` | `string(date-time)` | sim | Data/hora em que a oferta foi recebida/disponibilizada. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `warningAt` | `string(date-time)` | sim | Data/hora em que um aviso prévio de expiração deve ser exibido. |
| `serverTime` | `string(date-time)` | sim | Data/hora atual do servidor, para sincronização de relógio. |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `eventId` | `integer(int64)` | não | Identificador do compromisso (evento). |
| `decidedAt` | `string(date-time)` | não | Data/hora em que a oferta foi aceita, recusada ou expirou. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Financeiro

### F01 · `GET URLROOT/app-api/v1/finance/payments` — Extrato pessoal

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `StatementController` (Financeiro → Resumo/Lançamentos; abas Todos/Pagos; período 7/15/30/90 dias) e `HomeController`/`MailRequestsController`.
- **Para que serve / o que deve devolver:** Listar o extrato pessoal do período, com totais antes da filtragem de status. Deve devolver `Statement` (items `Payment`, receivableCents, paidCents, período, paginação); 403 FINANCE_DENIED se sem acesso.
- **Regra/contrato (OpenAPI):** Totais do período antes da filtragem. Ordenar por data de referência decrescente. 403 FINANCE_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `days` | query | sim | `integer enum[7, 15, 30, 90]` | Janela em dias do extrato. |
| `status` | query | não | `string enum[PENDING, PAID]` | Filtro por situação (valores do enum OfferState). |
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Extrato pessoal | `Statement` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Statement`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "status": "PENDING",
      "title": "string",
      "caseNumber": "string",
      "beneficiary": {
        "id": 1,
        "name": "string",
        "cpfMasked": "string",
        "oab": "string"
      },
      "amountCents": 1,
      "serviceDate": "2026-12-18",
      "paidAt": "2026-12-18T09:00:00-03:00",
      "referenceDate": "2026-12-18",
      "receiptAvailable": true
    }
  ],
  "nextCursor": "string",
  "receivableCents": 1,
  "paidCents": 1,
  "periodStart": "2026-12-18",
  "periodEnd": "2026-12-18"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Payment>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `items[].beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `items[].beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `items[].beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `items[].beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `items[].amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `items[].serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `items[].paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `items[].referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `items[].receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |
| `receivableCents` | `integer(int64)` | sim | Total a receber no período, em centavos. |
| `paidCents` | `integer(int64)` | sim | Total efetivamente recebido/pago no período, em centavos. |
| `periodStart` | `string(date)` | sim | Data inicial (inclusive) do período consultado. |
| `periodEnd` | `string(date)` | sim | Data final (inclusive) do período consultado. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F02 · `GET URLROOT/app-api/v1/finance/payments/{paymentId}` — Lançamento e dados para compartilhamento

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `PaymentDetailController` (detalhe do lançamento/comprovante), `MailRequestsController`, `InboxController`.
- **Para que serve / o que deve devolver:** Obter um lançamento específico e dados para exibição/compartilhamento do comprovante. Deve devolver `Payment`; 404 PAYMENT_UNAVAILABLE.
- **Regra/contrato (OpenAPI):** Impressão local apenas quando pago e com receiptAvailable. 404 PAYMENT_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `paymentId` | path | sim | `integer(int64)` | Identificador do lançamento financeiro. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Lançamento e dados para compartilhamento | `Payment` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Payment`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "status": "PENDING",
  "title": "string",
  "caseNumber": "string",
  "beneficiary": {
    "id": 1,
    "name": "string",
    "cpfMasked": "string",
    "oab": "string"
  },
  "amountCents": 1,
  "serviceDate": "2026-12-18",
  "paidAt": "2026-12-18T09:00:00-03:00",
  "referenceDate": "2026-12-18",
  "receiptAvailable": true
}
```

- Descrição do schema: BRL. referenceDate é a data de pagamento para pago ou do serviço para pendente.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F03 · `GET URLROOT/app-api/v1/finance/days` — Dias com movimentação do favorecido

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `MailRequestsController` (Financeiro → resumo diário/seleção de dia).
- **Para que serve / o que deve devolver:** Listar os dias que possuem movimentação do favorecido. Deve devolver `BillingDates` (days, nextCursor).
- **Regra/contrato (OpenAPI):** Dias com movimentação do favorecido

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Dias com movimentação do favorecido | `BillingDates` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`BillingDates`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "days": [
    "2026-12-18"
  ],
  "nextCursor": "string"
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `days` | `array<string(date)>` | sim | Lista de dias com movimentação/lançamentos. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F04 · `POST URLROOT/app-api/v1/finance/mail/preview` — Prévia do resumo ou do comprovante

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `MailRequestsController` → Prévia de "Solicitar por e-mail" / "Solicitar resumo do dia".
- **Para que serve / o que deve devolver:** Montar a prévia do comprovante ou resumo diário sem disparar e-mail. Deve devolver `MailPreview` (selection, destination, payments, totalCents, revision); 422 NO_EMAIL/409 UNPAID/404 NO_ENTRIES.
- **Regra/contrato (OpenAPI):** Consulta sem disparar e-mail. 422 NO_EMAIL · 409 UNPAID · 404 NO_ENTRIES

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `MailSelection` · exemplo ilustrativo gerado do schema

```json
{
  "kind": "DAILY",
  "date": "2026-12-18",
  "paymentId": 1
}
```

- Descrição do schema: DAILY requer apenas date. RECEIPT requer apenas paymentId pago.
- Variações condicionais (`oneOf`): kind=DAILY (obrigatórios: date) | kind=RECEIPT (obrigatórios: paymentId)

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Prévia do resumo ou do comprovante | `MailPreview` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`MailPreview`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "selection": {
    "kind": "DAILY",
    "date": "2026-12-18",
    "paymentId": 1
  },
  "destination": "contato@example.com",
  "payments": [
    {
      "id": 1,
      "status": "PENDING",
      "title": "string",
      "caseNumber": "string",
      "beneficiary": {
        "id": 1,
        "name": "string",
        "cpfMasked": "string",
        "oab": "string"
      },
      "amountCents": 1,
      "serviceDate": "2026-12-18",
      "paidAt": "2026-12-18T09:00:00-03:00",
      "referenceDate": "2026-12-18",
      "receiptAvailable": true
    }
  ],
  "totalCents": 1,
  "revision": 1
}
```

- Descrição do schema: Sempre usar o endereço do cadastro vigente.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `selection` | `MailSelection` | sim | Seleção que define a prévia/solicitação de e-mail (tipo, data, pagamento). |
| `selection.kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `selection.date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `selection.paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |
| `destination` | `string(email)` | sim | Endereço de e-mail de destino da solicitação. |
| `payments` | `array<Payment>` | sim | Lista de lançamentos financeiros selecionados. |
| `payments[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `payments[].status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `payments[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `payments[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `payments[].beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `payments[].beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `payments[].beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `payments[].beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `payments[].beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `payments[].amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `payments[].serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `payments[].paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `payments[].referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `payments[].receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |
| `totalCents` | `integer(int64)` | sim | Valor total em centavos. |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F05 · `POST URLROOT/app-api/v1/finance/mail` — Enfileirar envio ao endereço cadastrado

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `MailRequestsController` → Confirmar "Solicitar envio" (protocolo/fila).
- **Para que serve / o que deve devolver:** Enfileirar o envio do comprovante/resumo ao e-mail cadastrado usando a seleção e a revisão da prévia. Deve devolver `MailRequest` (202) com protocolo/status; 409 MAIL_EXISTS/UNPAID.
- **Regra/contrato (OpenAPI):** Usar revisão da prévia. A unicidade de negócio independe da chave de repetição. Atualizar F06 se já solicitado. 409 MAIL_EXISTS · 409 UNPAID

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `If-Match` | header | sim | `string` | Revisão forte entre aspas obtida na leitura do agregado. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `MailSelection` · exemplo do contrato: `exemplos/F05_comprovante.json`

```json
{
  "kind": "RECEIPT",
  "paymentId": 16
}
```

- Descrição do schema: DAILY requer apenas date. RECEIPT requer apenas paymentId pago.
- Variações condicionais (`oneOf`): kind=DAILY (obrigatórios: date) | kind=RECEIPT (obrigatórios: paymentId)

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |

_Outros exemplos disponíveis no contrato:_ `exemplos/F05_comprovante.json`, `exemplos/F05_dia.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 202 | Enfileirar envio ao endereço cadastrado | `MailRequest` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 412 | Revisão desatualizada | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 202 (`MailRequest`):**

- Exemplo: do contrato `exemplos/F05_comprovante.json`

```json
{
  "id": 25,
  "createdAt": "2027-02-16T10:15:00-03:00",
  "status": "QUEUED",
  "preview": {
    "selection": {
      "kind": "RECEIPT",
      "paymentId": 16
    },
    "destination": "destino@ezdoc.invalid",
    "payments": [
      {
        "id": 16,
        "status": "PAID",
        "title": "Serviço de teste",
        "caseNumber": "PROCESSO-FICTICIO",
        "beneficiary": {
          "id": 23,
          "name": "Pessoa de Teste"
        },
        "amountCents": 12000,
        "serviceDate": "2027-02-15",
        "paidAt": "2027-02-16T10:00:00-03:00",
        "referenceDate": "2027-02-16",
        "receiptAvailable": true
      }
    ],
    "totalCents": 12000,
    "revision": 8
  }
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `createdAt` | `string(date-time)` | sim | Data/hora de criação do registro. |
| `status` | `string enum[QUEUED, SENT, FAILED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `preview` | `MailPreview` | sim | Prévia da solicitação de e-mail (destino, lançamentos, total). |
| `preview.selection` | `MailSelection` | sim | Seleção que define a prévia/solicitação de e-mail (tipo, data, pagamento). |
| `preview.selection.kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `preview.selection.date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `preview.selection.paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |
| `preview.destination` | `string(email)` | sim | Endereço de e-mail de destino da solicitação. |
| `preview.payments` | `array<Payment>` | sim | Lista de lançamentos financeiros selecionados. |
| `preview.payments[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `preview.payments[].status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `preview.payments[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `preview.payments[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `preview.payments[].beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `preview.payments[].beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `preview.payments[].beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `preview.payments[].beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `preview.payments[].beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `preview.payments[].amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `preview.payments[].serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `preview.payments[].paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `preview.payments[].referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `preview.payments[].receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |
| `preview.totalCents` | `integer(int64)` | sim | Valor total em centavos. |
| `preview.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `sentAt` | `string(date-time)` | não | Data/hora de envio da mensagem/ata/e-mail. |
| `failureCode` | `string` | não | Código/motivo da falha no envio de e-mail. |

_Outros exemplos de resposta disponíveis:_ `exemplos/F05_comprovante.json`, `exemplos/F05_dia.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 412 Revisão desatualizada; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F06 · `GET URLROOT/app-api/v1/finance/mail` — Fila e histórico de solicitações próprias

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `MailRequestsController` e `StatementController` (fila e histórico de solicitações de e-mail).
- **Para que serve / o que deve devolver:** Listar a fila/histórico de solicitações de e-mail do próprio usuário. Deve devolver `MailRequests` (itens `MailRequest`, nextCursor).
- **Regra/contrato (OpenAPI):** Fila e histórico de solicitações próprias

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Fila e histórico de solicitações próprias | `MailRequests` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`MailRequests`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "createdAt": "2026-12-18T09:00:00-03:00",
      "status": "QUEUED",
      "preview": {
        "selection": {
          "kind": "DAILY",
          "date": "2026-12-18",
          "paymentId": 1
        },
        "destination": "contato@example.com",
        "payments": [
          {
            "id": 1,
            "status": "PENDING",
            "title": "string",
            "caseNumber": "string",
            "beneficiary": {
              "id": 1,
              "name": "string",
              "cpfMasked": "string",
              "oab": "string"
            },
            "amountCents": 1,
            "serviceDate": "2026-12-18",
            "paidAt": "2026-12-18T09:00:00-03:00",
            "referenceDate": "2026-12-18",
            "receiptAvailable": true
          }
        ],
        "totalCents": 1,
        "revision": 1
      },
      "sentAt": "2026-12-18T09:00:00-03:00",
      "failureCode": "string"
    }
  ],
  "nextCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<MailRequest>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].createdAt` | `string(date-time)` | sim | Data/hora de criação do registro. |
| `items[].status` | `string enum[QUEUED, SENT, FAILED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `items[].preview` | `MailPreview` | sim | Prévia da solicitação de e-mail (destino, lançamentos, total). |
| `items[].preview.selection` | `MailSelection` | sim | Seleção que define a prévia/solicitação de e-mail (tipo, data, pagamento). |
| `items[].preview.selection.kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `items[].preview.selection.date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `items[].preview.selection.paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |
| `items[].preview.destination` | `string(email)` | sim | Endereço de e-mail de destino da solicitação. |
| `items[].preview.payments` | `array<Payment>` | sim | Lista de lançamentos financeiros selecionados. |
| `items[].preview.payments[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].preview.payments[].status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `items[].preview.payments[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].preview.payments[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `items[].preview.payments[].beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `items[].preview.payments[].beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].preview.payments[].beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `items[].preview.payments[].beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `items[].preview.payments[].beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `items[].preview.payments[].amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `items[].preview.payments[].serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `items[].preview.payments[].paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `items[].preview.payments[].referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `items[].preview.payments[].receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |
| `items[].preview.totalCents` | `integer(int64)` | sim | Valor total em centavos. |
| `items[].preview.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `items[].sentAt` | `string(date-time)` | não | Data/hora de envio da mensagem/ata/e-mail. |
| `items[].failureCode` | `string` | não | Código/motivo da falha no envio de e-mail. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### F07 · `GET URLROOT/app-api/v1/finance/mail/{mailId}` — Protocolo e estado do envio

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Financeiro
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Detalhe/protocolo de uma solicitação de e-mail (previsto no contrato; a UI atual já recebe o objeto na fila de F06).
- **Para que serve / o que deve devolver:** Consultar protocolo e estado de uma solicitação de e-mail específica. Deve devolver `MailRequest`; 404 MAIL_UNAVAILABLE.
- **Regra/contrato (OpenAPI):** 404 MAIL_UNAVAILABLE

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `mailId` | path | sim | `integer(int64)` | Identificador da solicitação de e-mail. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Protocolo e estado do envio | `MailRequest` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`MailRequest`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "createdAt": "2026-12-18T09:00:00-03:00",
  "status": "QUEUED",
  "preview": {
    "selection": {
      "kind": "DAILY",
      "date": "2026-12-18",
      "paymentId": 1
    },
    "destination": "contato@example.com",
    "payments": [
      {
        "id": 1,
        "status": "PENDING",
        "title": "string",
        "caseNumber": "string",
        "beneficiary": {
          "id": 1,
          "name": "string",
          "cpfMasked": "string",
          "oab": "string"
        },
        "amountCents": 1,
        "serviceDate": "2026-12-18",
        "paidAt": "2026-12-18T09:00:00-03:00",
        "referenceDate": "2026-12-18",
        "receiptAvailable": true
      }
    ],
    "totalCents": 1,
    "revision": 1
  },
  "sentAt": "2026-12-18T09:00:00-03:00",
  "failureCode": "string"
}
```

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `createdAt` | `string(date-time)` | sim | Data/hora de criação do registro. |
| `status` | `string enum[QUEUED, SENT, FAILED]` | sim | Situação atual do objeto (valores permitidos no enum do campo). |
| `preview` | `MailPreview` | sim | Prévia da solicitação de e-mail (destino, lançamentos, total). |
| `preview.selection` | `MailSelection` | sim | Seleção que define a prévia/solicitação de e-mail (tipo, data, pagamento). |
| `preview.selection.kind` | `string enum[DAILY, RECEIPT]` | sim | Tipo/espécie do objeto (valores permitidos no enum do campo). |
| `preview.selection.date` | `string(date)` | não | Data no formato YYYY-MM-DD. |
| `preview.selection.paymentId` | `integer(int64)` | não | Identificador do lançamento financeiro. |
| `preview.destination` | `string(email)` | sim | Endereço de e-mail de destino da solicitação. |
| `preview.payments` | `array<Payment>` | sim | Lista de lançamentos financeiros selecionados. |
| `preview.payments[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `preview.payments[].status` | `string enum[PENDING, PAID]` | sim | Situação do lançamento: PENDING (a receber) ou PAID (recebido). |
| `preview.payments[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `preview.payments[].caseNumber` | `string` | sim | Número do processo judicial associado ao compromisso. |
| `preview.payments[].beneficiary` | `PersonRef` | sim | Pessoa favorecida pelo lançamento financeiro. |
| `preview.payments[].beneficiary.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `preview.payments[].beneficiary.name` | `string` | sim | Nome completo/nome do objeto. |
| `preview.payments[].beneficiary.cpfMasked` | `string` | não | CPF mascarado para exibição segura (ex.: •••.982.247-••). |
| `preview.payments[].beneficiary.oab` | `string` | não | Número da OAB (com UF), quando aplicável. |
| `preview.payments[].amountCents` | `integer(int64)` | sim | Valor monetário em centavos (inteiro, sem casas decimais). |
| `preview.payments[].serviceDate` | `string(date)` | sim | Data da prestação do serviço. |
| `preview.payments[].paidAt` | `string(date-time)` | não | Data/hora do pagamento. |
| `preview.payments[].referenceDate` | `string(date)` | sim | Data de referência do lançamento financeiro. |
| `preview.payments[].receiptAvailable` | `boolean` | sim | Indica se o comprovante está disponível para pagamento realizado. |
| `preview.totalCents` | `integer(int64)` | sim | Valor total em centavos. |
| `preview.revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `sentAt` | `string(date-time)` | não | Data/hora de envio da mensagem/ata/e-mail. |
| `failureCode` | `string` | não | Código/motivo da falha no envio de e-mail. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Arquivos

### U00 · `GET URLROOT/app-api/v1/files/policy` — Consultar os formatos e a seleção permitidos para este envio

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie
- **Onde é usado no app:** Contrato de upload de arquivos (Ata/RequestForm/Chat). No cliente Android atual o seletor/câmera reais obtêm o arquivo e o mock simula o vínculo; estas rotas serão usadas quando o cliente HTTP real for ligado.
- **Para que serve / o que deve devolver:** Consultar formatos/MIME/câmera, múltiplos arquivos e tamanho máximo para a finalidade/alvo. Deve devolver `FilePolicy`; 403 TARGET_DENIED.
- **Regra/contrato (OpenAPI):** Somente o dono autorizado ou o ticket SUPPLEMENT para aquele pedido. CHAT exige F2. A finalidade pode restringir a lista geral. 403 TARGET_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `purpose` | query | sim | `string enum[MINUTES, SUPPLEMENT, CHAT]` | Finalidade do arquivo/upload (MINUTES, SUPPLEMENT, CHAT). |
| `targetId` | query | sim | `integer(int64)` | Identificador do alvo do arquivo/upload (evento, pedido ou conversa). |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Consultar os formatos e a seleção permitidos para este envio | `FilePolicy` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`FilePolicy`):**

- Exemplo: do contrato `exemplos/U00_formatos.json`

```json
{
  "purpose": "MINUTES",
  "revision": 4,
  "multiple": false,
  "formats": [
    {
      "extensions": [
        "pdf"
      ],
      "mimeTypes": [
        "application/pdf"
      ],
      "camera": false
    },
    {
      "extensions": [
        "jpg",
        "jpeg"
      ],
      "mimeTypes": [
        "image/jpeg"
      ],
      "camera": true
    },
    {
      "extensions": [
        "png"
      ],
      "mimeTypes": [
        "image/png"
      ],
      "camera": true
    },
    {
      "extensions": [
        "doc"
      ],
      "mimeTypes": [
        "application/msword"
      ],
      "camera": false
    },
    {
      "extensions": [
        "docx"
      ],
      "mimeTypes": [
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      ],
      "camera": false
    },
    {
      "extensions": [
        "xls"
      ],
      "mimeTypes": [
        "application/vnd.ms-excel"
      ],
      "camera": false
    },
    {
      "extensions": [
        "xlsx"
      ],
      "mimeTypes": [
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      ],
      "camera": false
    }
  ]
}
```

- Descrição do schema: Sem maxBytes, nenhum teto divulgado. A decisão de aceitação pertence ao servidor. A revisão pode mudar até o envio.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `purpose` | `string enum[MINUTES, SUPPLEMENT, CHAT]` | sim | Finalidade do arquivo: MINUTES, SUPPLEMENT ou CHAT. |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `formats` | `array<AllowedFormat>` | sim | Formatos de arquivo permitidos para esta finalidade. |
| `formats[].extensions` | `array<string>` | sim | Extensões de arquivo aceitas (ex.: pdf, docx, jpg). |
| `formats[].mimeTypes` | `array<string>` | sim | Tipos MIME aceitos. |
| `formats[].camera` | `boolean` | sim | Indica se a câmera é permitida para esta finalidade de arquivo. |
| `multiple` | `boolean` | sim | Indica se múltiplos arquivos são permitidos. |
| `maxBytes` | `integer(int64)` | não | Tamanho máximo permitido do arquivo, em bytes. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U01 · `POST URLROOT/app-api/v1/uploads` — Reservar upload por finalidade

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie, Csrf
- **Onde é usado no app:** Contrato de upload (mesma observação de U00).
- **Para que serve / o que deve devolver:** Reservar um upload para a finalidade (MINUTES/SUPPLEMENT/CHAT) informando nome/MIME/tamanho. Deve devolver `Upload` (201) com id, estado OPEN, nextOffset/chunkBytes; 413/415/403.
- **Regra/contrato (OpenAPI):** Aceitar o catálogo Office, PDF e imagens segundo U00. Sem teto do app. Em tipo recusado, recarregar a política. Ticket restrito somente SUPPLEMENT para o pedido autorizado. 413 FILE_TOO_LARGE · 415 TYPE_DENIED · 403 TARGET_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `UploadStart` · exemplo do contrato: `exemplos/U01_ata.json`

```json
{
  "purpose": "MINUTES",
  "targetId": 13,
  "filename": "exemplo.pdf",
  "mime": "application/pdf",
  "bytes": 20971520
}
```

- Descrição do schema: targetId identifica, respectivamente, compromisso, pedido ou conversa. CHAT só na F2. Nome seguro, tamanho do arquivo em bytes, sem teto fixo do app.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `purpose` | `string enum[MINUTES, SUPPLEMENT, CHAT]` | sim | Finalidade do upload: MINUTES, SUPPLEMENT ou CHAT. |
| `targetId` | `integer(int64)` | sim | Identificador do objeto alvo (evento, oferta, pagamento, etc.). |
| `filename` | `string` | sim | Nome do arquivo com extensão. |
| `mime` | `string` | sim | Tipo MIME do arquivo. |
| `bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |

_Outros exemplos disponíveis no contrato:_ `exemplos/U01_ata.json`, `exemplos/U01_complemento.json`, `exemplos/U01_doc.json`, `exemplos/U01_docx.json`, `exemplos/U01_xls.json`, `exemplos/U01_xlsx.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Reservar upload por finalidade | `Upload` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 413 | Tamanho recusado pelo servidor | `Problem` (`application/problem+json`) |
| 415 | Formato não aceito | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`Upload`):**

- Exemplo: do contrato `exemplos/U01_ata.json`

```json
{
  "id": 30,
  "state": "OPEN",
  "bytes": 20971520,
  "nextOffset": 0,
  "chunkBytes": 1048576,
  "expiresAt": "2027-02-16T15:00:00-03:00"
}
```

- Descrição do schema: nextOffset é o total contíguo já recebido. chunkBytes limita cada bloco de transporte. Após a verificação, READY autoriza o vínculo.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `state` | `string enum[OPEN, SCANNING, READY, REJECTED, CANCELED, LINKED]` | sim | Estado do upload: OPEN, SCANNING, READY, REJECTED, CANCELED ou LINKED. |
| `bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `nextOffset` | `integer(int64)` | sim | Próximo offset (em bytes) esperado para continuar o upload. |
| `chunkBytes` | `integer(int64)` | sim | Tamanho máximo de cada bloco (chunk) de upload em bytes. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

_Outros exemplos de resposta disponíveis:_ `exemplos/U01_ata.json`, `exemplos/U01_complemento.json`, `exemplos/U01_doc.json`, `exemplos/U01_docx.json`, `exemplos/U01_xls.json`, `exemplos/U01_xlsx.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 413 Tamanho recusado pelo servidor; 415 Formato não aceito; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U02 · `PUT URLROOT/app-api/v1/uploads/{uploadId}/chunks/{offset}` — Enviar um bloco a partir do byte indicado

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie, Csrf
- **Onde é usado no app:** Contrato de upload em blocos (mesma observação de U00).
- **Para que serve / o que deve devolver:** Enviar um bloco do arquivo a partir do offset em bytes com X-Chunk-SHA256. Deve devolver `Upload` atualizado; 409 OFFSET_MISMATCH/410 UPLOAD_EXPIRED/422 BAD_DIGEST.
- **Regra/contrato (OpenAPI):** offset em bytes desde zero. X-Chunk-SHA256 do bloco. Repetir o mesmo intervalo com o mesmo hash não duplica bytes. Retomar consultando U03. Escopo restrito apenas SUPPLEMENT no próprio pedido. 409 OFFSET_MISMATCH · 410 UPLOAD_EXPIRED · 422 BAD_DIGEST

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `uploadId` | path | sim | `integer(int64)` | Identificador do upload. |
| `offset` | path | sim | `integer(int64)` | Offset em bytes desde o início do arquivo. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |
| `X-Chunk-SHA256` | header | sim | `string` | SHA-256 do bloco enviado, em hexadecimal. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Corpo da requisição:** conteúdo `application/octet-stream` (binário/bloco), sem JSON.

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Enviar um bloco a partir do byte indicado | `Upload` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Upload`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "id": 1,
  "state": "OPEN",
  "bytes": 1,
  "nextOffset": 1,
  "chunkBytes": 1,
  "expiresAt": "2026-12-18T09:00:00-03:00",
  "reason": "string",
  "file": {
    "id": 1,
    "filename": "string",
    "mime": "string",
    "bytes": 1,
    "sha256": "string",
    "uploadedAt": "2026-12-18T09:00:00-03:00"
  }
}
```

- Descrição do schema: nextOffset é o total contíguo já recebido. chunkBytes limita cada bloco de transporte. Após a verificação, READY autoriza o vínculo.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `state` | `string enum[OPEN, SCANNING, READY, REJECTED, CANCELED, LINKED]` | sim | Estado do upload: OPEN, SCANNING, READY, REJECTED, CANCELED ou LINKED. |
| `bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `nextOffset` | `integer(int64)` | sim | Próximo offset (em bytes) esperado para continuar o upload. |
| `chunkBytes` | `integer(int64)` | sim | Tamanho máximo de cada bloco (chunk) de upload em bytes. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U03 · `GET URLROOT/app-api/v1/uploads/{uploadId}` — Consultar progresso ou análise

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie
- **Onde é usado no app:** Contrato de upload (consulta de progresso/retomada; mesma observação de U00).
- **Para que serve / o que deve devolver:** Consultar o upload (estado OPEN/SCANNING/READY/REJECTED, nextOffset, arquivo). Deve devolver `Upload`; 410 UPLOAD_EXPIRED.
- **Regra/contrato (OpenAPI):**  Escopo restrito apenas SUPPLEMENT no próprio pedido. 410 UPLOAD_EXPIRED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `uploadId` | path | sim | `integer(int64)` | Identificador do upload. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Consultar progresso ou análise | `Upload` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 410 | Prazo ou cursor expirado | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Upload`):**

- Exemplo: do contrato `exemplos/U03_pronto.json`

```json
{
  "id": 30,
  "state": "READY",
  "bytes": 20971520,
  "nextOffset": 20971520,
  "chunkBytes": 1048576,
  "expiresAt": "2027-02-16T15:00:00-03:00",
  "file": {
    "id": 9,
    "filename": "exemplo.pdf",
    "mime": "application/pdf",
    "bytes": 20971520,
    "sha256": "9b54c4bd9040deca12838226f871b6518ad50d70f6187bdd61f9ede4fc54e6fb",
    "uploadedAt": "2027-02-16T09:42:00-03:00"
  }
}
```

- Descrição do schema: nextOffset é o total contíguo já recebido. chunkBytes limita cada bloco de transporte. Após a verificação, READY autoriza o vínculo.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `state` | `string enum[OPEN, SCANNING, READY, REJECTED, CANCELED, LINKED]` | sim | Estado do upload: OPEN, SCANNING, READY, REJECTED, CANCELED ou LINKED. |
| `bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `nextOffset` | `integer(int64)` | sim | Próximo offset (em bytes) esperado para continuar o upload. |
| `chunkBytes` | `integer(int64)` | sim | Tamanho máximo de cada bloco (chunk) de upload em bytes. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 410 Prazo ou cursor expirado; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U05 · `DELETE URLROOT/app-api/v1/uploads/{uploadId}` — Cancelar temporário do solicitante

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie, Csrf
- **Onde é usado no app:** Contrato de upload (cancelar temporário; mesma observação de U00).
- **Para que serve / o que deve devolver:** Cancelar um upload temporário ainda não vinculado. Deve devolver 204; 409 ALREADY_LINKED.
- **Regra/contrato (OpenAPI):** Nunca desvincular documento definitivo. Limpar temporários órfãos por expiração. Escopo restrito apenas SUPPLEMENT no próprio pedido. 409 ALREADY_LINKED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `uploadId` | path | sim | `integer(int64)` | Identificador do upload. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Cancelar temporário do solicitante | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U04 · `POST URLROOT/app-api/v1/uploads/{uploadId}/complete` — Finalizar bytes e iniciar verificação

- **Fase:** 1 · **Escopo:** `AR` · **Tags:** Arquivos
- **Segurança:** Sessao, Restrita, WebCookie, Csrf
- **Onde é usado no app:** Contrato de upload (finalização/análise; mesma observação de U00).
- **Para que serve / o que deve devolver:** Finalizar os bytes enviados com SHA-256 total e iniciar a verificação. Deve devolver `Upload` (202) em análise; 409 INCOMPLETE/422 BAD_DIGEST/415 TYPE_DENIED.
- **Regra/contrato (OpenAPI):** Consultar U03 até READY ou REJECTED. O protocolo de negócio ainda não existe. Escopo restrito apenas SUPPLEMENT no próprio pedido. 409 INCOMPLETE · 422 BAD_DIGEST · 415 TYPE_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `uploadId` | path | sim | `integer(int64)` | Identificador do upload. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `CloseUpload` · exemplo do contrato: `exemplos/U04_finalizar.json`

```json
{
  "sha256": "9b54c4bd9040deca12838226f871b6518ad50d70f6187bdd61f9ede4fc54e6fb"
}
```

- Descrição do schema: Resumo hexadecimal do arquivo completo em ordem. Conferir tamanho declarado e conteúdo no servidor.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 202 | Finalizar bytes e iniciar verificação | `Upload` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 415 | Formato não aceito | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 202 (`Upload`):**

- Exemplo: do contrato `exemplos/U04_finalizar.json`

```json
{
  "id": 30,
  "state": "SCANNING",
  "bytes": 20971520,
  "nextOffset": 20971520,
  "chunkBytes": 1048576,
  "expiresAt": "2027-02-16T15:00:00-03:00"
}
```

- Descrição do schema: nextOffset é o total contíguo já recebido. chunkBytes limita cada bloco de transporte. Após a verificação, READY autoriza o vínculo.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `state` | `string enum[OPEN, SCANNING, READY, REJECTED, CANCELED, LINKED]` | sim | Estado do upload: OPEN, SCANNING, READY, REJECTED, CANCELED ou LINKED. |
| `bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `nextOffset` | `integer(int64)` | sim | Próximo offset (em bytes) esperado para continuar o upload. |
| `chunkBytes` | `integer(int64)` | sim | Tamanho máximo de cada bloco (chunk) de upload em bytes. |
| `expiresAt` | `string(date-time)` | sim | Data/hora de expiração do token, código, oferta ou autorização. |
| `reason` | `string` | não | Motivo textual ou código do motivo (rejeição/suspensão/justificativa de GPS). |
| `file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 415 Formato não aceito; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### U06 · `GET URLROOT/app-api/v1/files/{fileId}/content` — Baixar arquivo após nova verificação de acesso

- **Fase:** 1 · **Escopo:** `A` · **Tags:** Arquivos
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** Contrato de download autenticado de arquivo (comprovantes/documentos/ata; mesma observação de U00).
- **Para que serve / o que deve devolver:** Baixar o conteúdo binário do arquivo após nova verificação de vínculo. Deve devolver 200 com bytes e Content-Disposition seguro; 403 FILE_DENIED/404 FILE_UNAVAILABLE.
- **Regra/contrato (OpenAPI):** Fluxo binário, Content-Disposition com nome seguro. Verificar o vínculo atual com o registro pai em cada acesso. 404 FILE_UNAVAILABLE · 403 FILE_DENIED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `fileId` | path | sim | `integer(int64)` | Parâmetro da requisição. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Baixar arquivo após nova verificação de acesso | binário (application/octet-stream) |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 200:** conteúdo binário/arquivo (application/octet-stream); ver headers `Content-Disposition`/`Content-Type`.

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

## Fase 2 · localização e atendimento

### G01 · `GET URLROOT/app-api/v1/events/{eventId}/location` — Obter o destino e a política de precisão

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `LocationCheckController` (T36 — tela Presença/check-in presencial, ao abrir/localizar).
- **Para que serve / o que deve devolver:** Obter o destino e a política de precisão do check-in presencial (coordenadas, raio, idade máxima, precisão máxima). Deve devolver `GeoContext`; 409 ONLINE_EVENT/403 FEATURE_DISABLED.
- **Regra/contrato (OpenAPI):** 409 ONLINE_EVENT · 403 FEATURE_DISABLED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Obter o destino e a política de precisão | `GeoContext` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`GeoContext`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "latitude": 0.0,
  "longitude": 0.0,
  "radiusMeters": 1,
  "maxAgeSeconds": 1,
  "maxAccuracyMeters": 1
}
```

- Descrição do schema: Coordenadas do destino em par ou ambas ausentes. Retornar apenas para presencial e quando a função estiver ativa.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `latitude` | `number` | não | Latitude em graus decimais. |
| `longitude` | `number` | não | Longitude em graus decimais. |
| `radiusMeters` | `integer(int64)` | sim | Raio permitido em torno do local do compromisso, em metros. |
| `maxAgeSeconds` | `integer(int64)` | sim | Idade máxima aceita para uma leitura de localização, em segundos. |
| `maxAccuracyMeters` | `integer(int64)` | sim | Precisão máxima aceita do GPS, em metros. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### G02 · `POST URLROOT/app-api/v1/events/{eventId}/location-check-ins` — Confirmar presencial com posição ou justificativa

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `LocationCheckController` → Confirmar check-in com GPS ou justificativa manual (T36).
- **Para que serve / o que deve devolver:** Confirmar presença presencial com leitura GPS ou check-in manual justificado, recalculando a distância no servidor. Deve devolver `CheckReceipt` (201/200 com recibo); 422 JUSTIFICATION_REQUIRED/STALE_POSITION/409 CHECK_CLOSED.
- **Regra/contrato (OpenAPI):** Recalcular distância no servidor. Mesma unicidade de E07. Em modo GPS uma chamada presencial a E07 recebe 409 GPS_REQUIRED. Online permanece em E07. Se já houver registro, responder 200 com o recibo original. 422 JUSTIFICATION_REQUIRED · 422 STALE_POSITION · 409 CHECK_CLOSED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | path | sim | `integer(int64)` | Identificador do compromisso. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `GeoCheck` · exemplo do contrato: `exemplos/G02_fora.json`

```json
{
  "confirmed": true,
  "method": "JUSTIFIED",
  "reason": "OUTSIDE",
  "reading": {
    "latitude": 0.0,
    "longitude": 0.0,
    "accuracyMeters": 5,
    "capturedAt": "2027-02-16T07:28:00-03:00"
  },
  "justification": "Entrada alternativa do local da audiência."
}
```

- Descrição do schema: GPS requer leitura válida. JUSTIFIED requer motivo e justificativa. OUTSIDE exige leitura. Sem coleta se negado.
- Variações condicionais (`oneOf`): method=GPS (obrigatórios: reading) | method=JUSTIFIED (obrigatórios: reason, justification)

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `confirmed` | `boolean = True` | sim | Confirmação explícita do usuário para concluir a ação. |
| `method` | `string enum[GPS, JUSTIFIED]` | sim | Método de confirmação: GPS ou JUSTIFIED (check-in manual com justificativa). |
| `reading` | `GeoReading` | não | Leitura de localização (lat/long/precisão/instante da captura). |
| `reading.latitude` | `number` | sim | Latitude em graus decimais. |
| `reading.longitude` | `number` | sim | Longitude em graus decimais. |
| `reading.accuracyMeters` | `number` | sim | Precisão horizontal informada pelo GPS, em metros. |
| `reading.capturedAt` | `string(date-time)` | sim | Data/hora em que a posição foi capturada pelo aparelho. |
| `reason` | `string enum[DENIED, TIMEOUT, OUTSIDE, UNAVAILABLE, IMPRECISE, NO_VENUE]` | não | Motivo do check-in manual: DENIED, TIMEOUT, OUTSIDE, UNAVAILABLE, IMPRECISE ou NO_VENUE. |
| `justification` | `string` | não | Justificativa informada pelo usuário para o check-in manual. |

_Outros exemplos disponíveis no contrato:_ `exemplos/G02_fora.json`, `exemplos/G02_gps.json`, `exemplos/G02_negada.json`

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Presença já registrada pela mesma pessoa. | `CheckReceipt` |
| 201 | Confirmar presencial com posição ou justificativa | `CheckReceipt` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`CheckReceipt`):**

- Exemplo: do contrato `exemplos/G02_fora.json`

```json
{
  "id": 3,
  "eventId": 39,
  "personId": 23,
  "confirmedAt": "2027-02-16T07:30:00-03:00",
  "late": false,
  "method": "JUSTIFIED",
  "revision": 1,
  "distanceMeters": 301,
  "accuracyMeters": 5,
  "justification": "Entrada alternativa do local da audiência."
}
```

- Descrição do schema: Instante e atraso calculados pelo servidor. Distância, precisão e justificativa são privadas, somente na F2, apenas no recibo do próprio autor.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `eventId` | `integer(int64)` | sim | Identificador do compromisso (evento). |
| `personId` | `integer(int64)` | sim | Identificador da pessoa. |
| `confirmedAt` | `string(date-time)` | sim | Data/hora da confirmação da presença. |
| `late` | `boolean` | sim | Indica se o check-in foi registrado após o prazo (em atraso). |
| `method` | `CheckMethod (enum[DECLARATION, ONLINE, GPS, JUSTIFIED])` | sim | Método utilizado para registrar presença (DECLARATION, ONLINE, GPS, JUSTIFIED). |
| `revision` | `integer(int64)` | sim | Revisão do objeto no servidor; usar em If-Match e para detectar conflitos. |
| `distanceMeters` | `number` | não | Distância calculada entre a posição informada e o local do compromisso, em metros. |
| `accuracyMeters` | `number` | não | Precisão horizontal informada pelo GPS, em metros. |
| `justification` | `string` | não | Justificativa informada pelo usuário para o check-in manual. |

_Outros exemplos de resposta disponíveis:_ `exemplos/G02_fora.json`, `exemplos/G02_gps.json`, `exemplos/G02_negada.json`

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### C01 · `GET URLROOT/app-api/v1/chat/threads` — Conversas permitidas e contadores

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `ChatThreadsController` (lista de conversas: Atendimento geral + por compromisso) e `ConversationController` (`api.chatThreads` para validar thread).
- **Para que serve / o que deve devolver:** Listar conversas permitidas (geral e por compromisso) com contadores de não lidas e último horário. Deve devolver `Threads` (items `Thread`, nextCursor); 403 FEATURE_DISABLED/THREAD_REVOKED.
- **Regra/contrato (OpenAPI):** Prover uma conversa geral e uma por compromisso acessível mesmo antes da primeira mensagem.

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `eventId` | query | não | `integer(int64)` | Identificador do compromisso. |
| `cursor` | query | não | `string` | Cursor opaco de paginação retornado na chamada anterior. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Conversas permitidas e contadores | `Threads` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Threads`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "kind": "GENERAL",
      "title": "string",
      "eventId": 1,
      "unread": 1,
      "lastAt": "2026-12-18T09:00:00-03:00"
    }
  ],
  "nextCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Thread>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].kind` | `string enum[GENERAL, EVENT]` | sim | Tipo da conversa: GENERAL (atendimento geral) ou EVENT (por compromisso). |
| `items[].title` | `string` | sim | Título do objeto/mensagem/notificação. |
| `items[].eventId` | `integer(int64)` | não | Identificador do compromisso (evento). |
| `items[].unread` | `integer(int64)` | sim | Quantidade de notificações não lidas. |
| `items[].lastAt` | `string(date-time)` | não | Data/hora da última atividade/mensagem. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### C02 · `GET URLROOT/app-api/v1/chat/threads/{threadId}/messages` — Histórico ou mensagens alteradas desde cursor

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie
- **Onde é usado no app:** `ConversationController` → carregar histórico e sincronizar mensagens (T38).
- **Para que serve / o que deve devolver:** Obter mensagens da conversa (página anterior via before/nextCursor ou alterações via since/syncCursor; nunca ambos). Deve devolver `Messages` (items `Message`, nextCursor, syncCursor); 403 THREAD_REVOKED/422 INVALID_CURSOR.
- **Regra/contrato (OpenAPI):** before usa nextCursor para páginas antigas, since usa syncCursor para mudanças. Não combinar. Ordenar por instante e ID. 403 THREAD_REVOKED · 422 INVALID_CURSOR

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `threadId` | path | sim | `integer(int64)` | Identificador da conversa. |
| `before` | query | não | `string` | Cursor para buscar mensagens anteriores a este ID. |
| `since` | query | não | `string` | Cursor de sincronização para buscar alterações a partir deste ID. |
| `limit` | query | não | `integer(int64)` | Máximo de itens da página. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON:** não possui corpo (nenhum requestBody).

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 200 | Histórico ou mensagens alteradas desde cursor | `Messages` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 200 (`Messages`):**

- Exemplo: ilustrativo gerado do schema

```json
{
  "items": [
    {
      "id": 1,
      "threadId": 1,
      "author": "SELF",
      "sentAt": "2026-12-18T09:00:00-03:00",
      "text": "string",
      "file": {
        "id": 1,
        "filename": "string",
        "mime": "string",
        "bytes": 1,
        "sha256": "string",
        "uploadedAt": "2026-12-18T09:00:00-03:00"
      },
      "state": "SENT"
    }
  ],
  "nextCursor": "string",
  "syncCursor": "string"
}
```

- Descrição do schema: Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `items` | `array<Message>` | sim | Lista de itens da resposta. |
| `items[].id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].threadId` | `integer(int64)` | sim | Identificador da conversa/assunto do chat. |
| `items[].author` | `string enum[SELF, EZDOC]` | sim | Quem enviou: SELF (usuário) ou EZDOC (equipe). |
| `items[].sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `items[].text` | `string` | não | Texto da mensagem ou resposta. |
| `items[].file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `items[].file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `items[].file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `items[].file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `items[].file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `items[].file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `items[].file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `items[].state` | `string enum[SENT, DELIVERED, READ]` | sim | Estado de entrega/leitura: SENT, DELIVERED ou READ. |
| `nextCursor` | `string` | não | Cursor para solicitar a próxima página; nulo quando não há mais itens. |
| `syncCursor` | `string` | sim | Cursor de sincronização incremental de mensagens. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### C03 · `POST URLROOT/app-api/v1/chat/threads/{threadId}/messages` — Enviar texto ou anexo

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `ConversationController` → enviar mensagem de texto e/ou anexo (T38).
- **Para que serve / o que deve devolver:** Enviar mensagem para a conversa (texto e/ou uploadId já concluído), com Idempotency-Key. Deve devolver `Message` (201) com id, ThreadId, autor, estado e anexo; 422 EMPTY_MESSAGE/403 THREAD_REVOKED.
- **Regra/contrato (OpenAPI):** 422 EMPTY_MESSAGE · 403 THREAD_REVOKED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `threadId` | path | sim | `integer(int64)` | Identificador da conversa. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `PostMessage` · exemplo do contrato: `exemplos/C03_mensagem.json`

```json
{
  "text": "Preciso de uma orientação."
}
```

- Descrição do schema: Texto não vazio após trim ou anexo READY do mesmo assunto. Ambos aceitos.

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `text` | `string` | não | Texto da mensagem ou resposta. |
| `uploadId` | `integer(int64)` | não | Identificador do upload temporário. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 201 | Enviar texto ou anexo | `Message` |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno JSON — HTTP 201 (`Message`):**

- Exemplo: do contrato `exemplos/C03_mensagem.json`

```json
{
  "id": 18,
  "threadId": 22,
  "author": "SELF",
  "sentAt": "2027-02-16T10:00:00-03:00",
  "text": "Preciso de uma orientação.",
  "state": "SENT"
}
```

- Descrição do schema: Data e confirmação reais do servidor.

**Campos do retorno:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `threadId` | `integer(int64)` | sim | Identificador da conversa/assunto do chat. |
| `author` | `string enum[SELF, EZDOC]` | sim | Quem enviou: SELF (usuário) ou EZDOC (equipe). |
| `sentAt` | `string(date-time)` | sim | Data/hora de envio da mensagem/ata/e-mail. |
| `text` | `string` | não | Texto da mensagem ou resposta. |
| `file` | `Attachment` | não | Arquivo associado (nome, MIME, tamanho, hash e data de upload). |
| `file.id` | `integer(int64)` | sim | Identificador inteiro do objeto (BIGINT/identity gerado pelo banco). |
| `file.filename` | `string` | sim | Nome do arquivo com extensão. |
| `file.mime` | `string` | sim | Tipo MIME do arquivo. |
| `file.bytes` | `integer(int64)` | sim | Tamanho do arquivo em bytes. |
| `file.sha256` | `string` | sim | Hash SHA-256 (hex) do arquivo/bloco para integridade. |
| `file.uploadedAt` | `string(date-time)` | sim | Data/hora de upload/conclusão do arquivo. |
| `state` | `string enum[SENT, DELIVERED, READ]` | sim | Estado de entrega/leitura: SENT, DELIVERED ou READ. |

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---

### C04 · `PUT URLROOT/app-api/v1/chat/threads/{threadId}/read` — Avançar leitura até mensagem visível

- **Fase:** 2 · **Escopo:** `A` · **Tags:** Fase 2 · localização e atendimento
- **Segurança:** Sessao, WebCookie, Csrf
- **Onde é usado no app:** `ConversationController` → marcar conversa como lida ao abrir/receber mensagens.
- **Para que serve / o que deve devolver:** Avançar o marcador de leitura até a mensagem visível (nunca retrocede). Deve devolver 204 (sem corpo); 403 THREAD_REVOKED.
- **Regra/contrato (OpenAPI):** O marcador nunca retrocede. 403 THREAD_REVOKED

**Parâmetros (path/query/header específicos):**

| Nome | Onde | Obrigatório | Tipo/valores | Descrição |
|---|---|---|---|---|
| `threadId` | path | sim | `integer(int64)` | Identificador da conversa. |
| `Idempotency-Key` | header | sim | `string(uuid)` | Reutilizar para a mesma intenção após falha de transporte. |

_Headers comuns desta operação (ver §0.1): `X-App-Platform`, `X-App-Channel`, `X-App-Version`, `X-App-Build`, `X-Request-Id`._

**Payload JSON (request body):**

- Schema: `ReadThrough` · exemplo ilustrativo gerado do schema

```json
{
  "messageId": 1
}
```

**Campos do payload:**

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| `messageId` | `integer(int64)` | sim | Identificador da mensagem alvo da marcação de leitura. |

**Respostas:**

| HTTP | Descrição | Corpo |
|---|---|---|
| 204 | Avançar leitura até mensagem visível | sem corpo |
| 400 | Parâmetros ou sintaxe inválidos | `Problem` (`application/problem+json`) |
| 401 | Credencial ausente, inválida ou expirada | `Problem` (`application/problem+json`) |
| 403 | Ação não autorizada | `Problem` (`application/problem+json`) |
| 404 | Recurso indisponível | `Problem` (`application/problem+json`) |
| 409 | Conflito de estado ou versão do aplicativo | `Problem` (`application/problem+json`) |
| 422 | Regra de negócio ou campo inválido | `Problem` (`application/problem+json`) |
| 429 | Aguarde antes de repetir | `Problem` (`application/problem+json`) |
| 500 | Erro interno | `Problem` (`application/problem+json`) |
| 503 | Serviço temporariamente indisponível | `Problem` (`application/problem+json`) |

**Retorno HTTP 204:** sem corpo (vazio).

**Erros previstos:** 400 Parâmetros ou sintaxe inválidos; 401 Credencial ausente, inválida ou expirada; 403 Ação não autorizada; 404 Recurso indisponível; 409 Conflito de estado ou versão do aplicativo; 422 Regra de negócio ou campo inválido; 429 Aguarde antes de repetir; 500 Erro interno; 503 Serviço temporariamente indisponível. O corpo de erro segue `Problem` (§0.3).

---
