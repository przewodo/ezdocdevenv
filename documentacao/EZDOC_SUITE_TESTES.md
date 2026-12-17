# EZ-Doc · Suíte de testes — execução

- **Execução:** 17/12/2026 13:43 · run `2026-12-17T13-15`
- **Regras:** ler todos os `.md` de `documentacao/` + `EZDOC_Implementacao` + `EZDOC_Telas`; cobrir os dois layouts (retrato e paisagem); sempre rolar as telas; testar código (unit + contrato + auditorias); divergências aceitas registradas com justificativa; `[x]` no tracking só com a suíte 100%.
- **Catálogo de casos:** `audience-management-app/test-suite/cases/` (1.1, 1.2, 1.3, 1.4, 1.5)

## Resumo

| Camada | Status | Detalhe |
|---|---|---|
| Auditorias estáticas | PASS | 0 achado(s) |
| Testes unitários (inventário) | PASS | 115 casos em 14 arquivos; controllers sem teste: 0 |
| Contrato & recursos oficiais | PASS | 30 rotas EzRoutes; 51 métodos EzDocApi; 0 achado(s) |
| Dispositivo celular (portrait) | PASS | 26/26 asserções em Physical size: 1440x3200 |
| Dispositivo tablet (landscape) | FAIL | 43/44 asserções em Physical size: 1600x2560 |

## Código

### Auditorias estáticas — PASS

Sem achados: código comum multiplataforma (sem `String.format`, `java.*`, `@JvmInline`, `Dispatchers.IO`), paridade `expect`/`actual` completa, sem marcadores de merge.

### Testes unitários — PASS

| Arquivo | Casos |
|---|---|
| `AccountStatusControllerTest.kt` | 3 |
| `AgendaControllersTest.kt` | 9 |
| `BootstrapControllerTest.kt` | 11 |
| `DeviceUnlockControllerTest.kt` | 10 |
| `FirstPasswordControllerTest.kt` | 4 |
| `LoginControllerTest.kt` | 11 |
| `MockEzDocApiTest.kt` | 8 |
| `OffersFinanceNotificationsTest.kt` | 11 |
| `OperationsControllersTest.kt` | 11 |
| `ProfileContactsControllersTest.kt` | 20 |
| `RecoveryControllerTest.kt` | 4 |
| `ResetPasswordControllerTest.kt` | 2 |
| `VersionGateControllerTest.kt` | 6 |
| `WorkspaceControllerTest.kt` | 5 |

Cobertura por tarefa: T01 OK, T02 OK, T03 OK, T04 OK, T05 OK, T06 OK, T07 OK, T08 OK, T09 OK, T10 OK, T11 OK, T12 OK, T13 OK, T20 OK, T21 OK, T22 OK, T23 OK, T24 OK, T25 OK, T26 OK, T14 OK, T15 OK, T16 OK, T17 OK, T18 OK, T19 OK, T35 OK, T27 OK, T28 OK, T29 OK, T30 OK, T31 OK, T32 OK, T33 OK, T34 OK

### Contrato & recursos — PASS

- EzRoutes conferidas contra `openapi.yaml`: 30 rotas
- Métodos de `EzDocApi`: 51 · implementações: shared/src/br/com/ezdoc/audience/data/MockEzDocApi.kt
- `/usr/bin/python3 testar_contratos.py` → rc 0 · 41 exemplos válidos em 18 operações. | 50 mutações inválidas rejeitadas. Consistência entre exemplos verificada. | Execução local, sem conexão com um servidor.
- `/usr/bin/python3 verificar_contratos.py` → rc 0 · 67 operações com IDs únicos, 95 esquemas e parâmetros conferidos.
- `/usr/bin/python3 recursos/extrair_v4.py --conferir` → rc 0 · SHA-256 confirmado em 58 arquivos.
- `audience-management-api` presente: pytest sem pytest ainda

## Dispositivo (ADB)

### celular — portrait · 192.168.0.52:33967 · 26/26 — PASS

| Asserção | Resultado | Detalhe |
|---|---|---|
| celular: Início aberto | PASS | título do painel de hoje |
| celular: saudação curta | PASS | texto 'Olá, <nome>!' |
| celular: calendário oculto no retrato (V4) | PASS | regra #inicio .calendar{display:none} |
| celular: sem cartão de chat no acesso rápido | PASS | F1 não reserva espaço para chat |
| celular: hora sem quebrar linha | PASS | altura do nó da hora = 68px (limite 79px @densidade 3.00x) |
| celular: Acesso rápido presente | PASS |  |
| celular: barra inferior presente | PASS | navegação vertical |
| celular: barra inferior Pauta | PASS | marcador 'Hoje' |
| celular: barra inferior Início | PASS | marcador 'Pauta de hoje' |
| celular: Pauta aberta | PASS | título 'Minha pauta' / botão Hoje |
| celular: semana com Hoje | PASS | navegação de semana |
| celular: rolagem funciona na Pauta | PASS | y: 835 → None |
| celular: Perfil aberto | PASS | seletor de aparência |
| celular: CPF mascarado | PASS | sem dados pessoais completos |
| celular: OAB exibida | PASS |  |
| celular: notificações presentes | PASS | switch de notificações |
| celular: sair da conta no fim da rolagem | PASS | botão após rolagem |
| celular: seleciona Escuro | PASS |  |
| celular: tela permanece no perfil após trocar tema | PASS | sem recriar tela |
| celular: volta para Claro | PASS |  |
| celular: Sessões abertas | PASS | pill da sessão atual |
| celular: lista sessões fictícias | PASS | outras sessões listadas |
| celular: Meus contatos aberto | PASS | cabeçalho/contagem ou busca |
| celular: contagem de contatos | PASS |  |
| celular: pendência primeiro (Renata) | PASS |  |
| celular: rolagem revela Carregar mais | PASS | paginação local |

Evidências: `celular-home.png`, `celular-menu.png`, `celular-pauta-scroll.png`, `celular-perfil-fim.png`, `celular-tema-antes.png`, `celular-tema-escuro.png`, `celular-tema-claro.png`, `celular-sessoes.png`, `celular-contatos.png`, `celular-contatos-scroll.png`

### tablet — landscape · 192.168.0.86:36533 · 43/44 — FAIL

| Asserção | Resultado | Detalhe |
|---|---|---|
| tablet: Início aberto | PASS | título do painel de hoje |
| tablet: saudação curta | PASS | texto 'Olá, <nome>!' |
| tablet: calendário com pontos | PASS | calendário/acesso rápido |
| tablet: sem cartão de chat no acesso rápido | PASS | F1 não reserva espaço para chat |
| tablet: hora sem quebrar linha | FAIL | altura do nó da hora = 104px (limite 58) |
| tablet: Acesso rápido presente | PASS |  |
| tablet: rolagem funciona no Início | PASS | y de 'Pauta de hoje': 1342 → None |
| tablet: menu Pauta | PASS | marcador 'Hoje' |
| tablet: menu Meus contatos | PASS | marcador 'contatos' |
| tablet: menu Meu perfil | PASS | marcador 'Aparência' |
| tablet: menu Início | PASS | marcador 'Pauta de hoje' |
| tablet: Pauta aberta | PASS | título 'Minha pauta' / botão Hoje |
| tablet: semana com Hoje | PASS | navegação de semana |
| tablet: rolagem funciona na Pauta | PASS | y: 1099 → None |
| tablet: Perfil aberto | PASS | seletor de aparência |
| tablet: CPF mascarado | PASS | sem dados pessoais completos |
| tablet: OAB exibida | PASS |  |
| tablet: notificações presentes | PASS | switch de notificações |
| tablet: sair da conta no fim da rolagem | PASS | botão após rolagem |
| tablet: seleciona Escuro | PASS |  |
| tablet: tela permanece no perfil após trocar tema | PASS | sem recriar tela |
| tablet: volta para Claro | PASS |  |
| tablet: Sessões abertas | PASS | pill da sessão atual |
| tablet: lista sessões fictícias | PASS | outras sessões listadas |
| tablet: Meus contatos aberto | PASS | cabeçalho/contagem ou busca |
| tablet: contagem de contatos | PASS |  |
| tablet: pendência primeiro (Renata) | PASS |  |
| tablet: rolagem revela Carregar mais | PASS | paginação local |
| tablet: ficha aberta | PASS | título do painel |
| tablet: projeção mascarada | PASS | CPF de terceiro mascarado |
| tablet: documentos e informações | PASS | painel de documentos |
| tablet: pedido ativo com aviso | PASS | tip de complementação |
| tablet: documento recebido listado | PASS |  |
| tablet: seletor de arquivo presente | PASS |  |
| tablet: botão de envio após rolagem | PASS |  |
| tablet: consulta de CPF aberta | PASS | painel lateral |
| tablet: CPF digitado com máscara | PASS | máscara 000.000.000-00 |
| tablet: CPF novo abre cadastro | PASS | título 'Novo cadastro' |
| tablet: CPF bloqueado exibido | PASS |  |
| tablet: envio para análise visível | PASS |  |
| tablet: confirmação de saída | PASS |  |
| tablet: volta ao login | PASS |  |
| tablet: CPF completo no login | PASS | 11 dígitos com máscara |
| tablet: login de volta | PASS |  |

Evidências: `tablet-home.png`, `tablet-home-scroll.png`, `tablet-menu.png`, `tablet-pauta-scroll.png`, `tablet-perfil-fim.png`, `tablet-tema-antes.png`, `tablet-tema-escuro.png`, `tablet-tema-claro.png`, `tablet-sessoes.png`, `tablet-contatos.png`, `tablet-contatos-scroll.png`, `tablet-ficha-form.png`, `tablet-novo-cadastro.png`, `tablet-login.png`

## Cobertura por seção

| Seção | Código (unit/contrato/auditoria) | Paisagem | Retrato | Status |
|---|---|---|---|---|
| 1.1 | PASS | FAIL | PASS | FAIL |
| 1.2 | PASS | PASS | PASS | PASS |
| 1.3 | PASS | PASS | PASS | PASS |
| 1.4 | PASS | PASS | PASS | PASS |
| 1.5 | PASS | PASS | PASS | PASS |

## Divergências aceitas


| # | Tela / componente | V4 | App | Justificativa | Tarefa |
|---|---|---|---|---|---|
| D-01 | Home · Acesso rápido | Cartão "Atendimento" (chat) | Cartão omitido; no lugar não há espaço reservado para chat | F1 não abre chat (T10.03) | T10 |
| D-02 | Perfil · coluna direita | Apenas Aparência, Meus contatos e Notificações | Inclui linha "Sessões e dispositivos" | Entrada de T21 (extensão proposta no plano) | T21 |
| D-03 | Pauta · título do cabeçalho | "Minha pauta" (names.pauta) | "Minha pauta" (igual); item do menu continua "Pauta" | Mantido como no protótipo | T11 |
| D-04 | Sessões e dispositivos | Não existe no protótipo | Tela própria em lista com pill "Este aparelho" e Encerrar | T21 (extensão proposta) | T21 |
| D-05 | Hero do Início | min-height 260 px; conteúdo pode exceder | heightIn(min) para nunca cortar o botão | Evita corte de texto em telas menores | T10 |
| D-06 | Linha da pauta | Hora 15 px com padding 17 | Coluna de hora dimensionada pelo conteúdo (HH:MM nunca quebra) | Legibilidade em qualquer escala de fonte | T11 |
| D-07 | Check-in (T16) | Mapa, GPS, raio de 300 m e justificativa geográfica | Confirmação sem localização (só data/hora de chegada) | F1 sem localização (T16.01) | T16 |
| D-08 | Chat (F1) | Área de atendimento por conversa | Item do menu mantém o destino com marcador "Atendimento por chat (F2)" | F1 não abre chat (T10.03/T31.03/T33) | T10 |
| D-09 | Comprovante (T31) | Protótipo V4 tem "Imprimir comprovante" + prévia de impressão | **Regra do Rocco (17/12/2026): nunca "Imprimir" no sistema.** Botão "Compartilhar comprovante" abre a folha de compartilhamento do sistema (Android `ACTION_SEND` chooser, iOS `UIActivityViewController`, Web Share API com clipboard de fallback; Desktop copia para a área de transferência por não ter folha nativa) | Permitir escolher onde e em qual app compartilhar, em todas as plataformas | T31 |
| D-10 | Notificações (T34) | Tela de bloqueio ilustrativa do sistema | Simulação de toque em notificação com título discreto passando por T01/T02, autenticação e destino | Sem tela de bloqueio falsa (T34.04) | T34 |


## Defeitos


| # | Tarefa | Descrição | Encontrado em | Status |
|---|---|---|---|---|
| B-01 | T10/T11 | Hora quebrando em duas linhas ("08:0/0") no painel Pauta de hoje e Pauta (largura fixa 56 dp) | Tablet 17/12 11:55 | Corrigido no código (coluna dimensionada pelo conteúdo, `maxLines=1, softWrap=false`) — aguarda rebuild |
| B-02 | T25 | "Enviar para análise" falhava na ficha de terceiro: `respondRequest` respondia pela sessão em vez do `personId` da ficha | Tablet 17/12 11:48 | Corrigido no código (`respondRequest(personId, text, fileNames)`) — aguarda rebuild |
| B-03 | T26/T23 | Dropdown de seleção (status/arquivos) sem contraste sobre os cards | Tablet 17/12 11:47 | Corrigido no código (`EzDropdownMenu` em `surfaceRaised` com sombra) — aguarda rebuild |
| B-04 | T25 | Ficha sem documentos ocupava só meia largura; terceiro sem documentos ficava com coluna direita vazia | Tablet 17/12 11:52 | Corrigido no código (grid `.ppl-record` do V4) — aguarda rebuild |
| B-05 | T24 | Cadastro novo exibia "Especialidade: Cível" (default do modelo) | Tablet 17/12 11:52 | Corrigido no código (`specialty = ""` em `createPerson`) — aguarda rebuild |
| B-06 | T13 | Tela Participantes diferente do `designacao` (título "Presenças" com contador/barra) | Tablet 17/12 11:20 | Corrigido no código (layout `designacao`) — aguarda rebuild |

| B-07 | Ofertas | O contador regressivo do cartão de oferta ficava congelado na lista (ex.: 29:19) enquanto a tela estava aberta | O `OfferCard` recebia parâmetros estáveis (oferta + instância do relógio) e o Compose pulava a recomposição; o valor do relógio só era lido dentro do próprio cartão | `OfferCard` agora recebe `nowMillis` (estado que tica a cada 1 s em `OffersScreen`) e usa `OfferRules.viewAt/remainingSecondsAt`; o cartão recomputa prazo/aviso a cada segundo e some ao expirar | Corrigido no código — aguardando rebuild |

| B-08 | Equipe (T15) | Diálogo de revisão repetia a linha do correspondente ("Mariana Costa · correspondente" duas vezes) | `TeamEditorController.submit` prefixava o correspondente além da lista que já o inclui | Resumo passa a ser montado apenas de `TeamRules.members`, sem prefixo duplicado e sem sufixo "executor" no correspondente | Corrigido no código — aguardando rebuild |
| B-09 | Equipe (T14) | Regra exigia preposto em audiência | `TeamRules.teamError` portava a exigência de advogado + preposto | Regra do Rocco (17/12/2026): a equipe precisa ter **ou advogado ou preposto** (nunca os dois obrigatórios); o correspondente pode ser o advogado (atuação individual), mas **nunca preposto**; toda função presente precisa do seu executor (1 integrante = executor automático). `TeamRules.teamError/nextTeam/pendingNotes`, `TeamEditorScreen` e testes atualizados | Corrigido no código — aguardando rebuild |

| B-10 | Shell (T09) | Aviso de topo (pill) ficava na tela indefinidamente até a próxima navegação | `WorkspaceScreen` desenhava `state.notice` sem temporizador | `LaunchedEffect(notice?.id)` com `delay(3500)` + `controller.dismissNotice()` (toast do V4 some sozinho) | Corrigido no código — aguardando rebuild |
| B-11 | Ata (T18) | Após escolher o arquivo a tela mostrava "Enviando arquivo · 0%", "Retomar envio" e o arquivo duplicado antes de confirmar o envio | `TransferController.pick` levava o estágio para TRANSFERRING já na seleção e a tela desenhava `EzFileRow` + `TransferStatusBlock` juntos | Seleção agora só guarda o arquivo (`transfer.clear()` após validar); `TransferStatusBlock` aparece apenas durante o envio real (re-pick + start no "Confirmar envio"); `EzFileRow` some durante o envio; falha limpa a transferência para permitir novo envio | Corrigido no código — aguardando rebuild |



## Pendências

- [ ] tablet: tablet: hora sem quebrar linha — altura do nó da hora = 104px (limite 58)
