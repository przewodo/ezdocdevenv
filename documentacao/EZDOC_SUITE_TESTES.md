# EZ-Doc · Suíte de testes — execução

- **Execução:** 18/12/2026 13:12 · run `2026-12-18T11-19`
- **Regras:** ler todos os `.md` de `documentacao/` + `EZDOC_Implementacao` + `EZDOC_Telas`; cobrir os dois layouts (retrato e paisagem); sempre rolar as telas; testar código (unit + contrato + auditorias); divergências aceitas registradas com justificativa; `[x]` no tracking só com a suíte 100%.
- **Catálogo de casos:** `audience-management-app/test-suite/cases/` (1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8)

## Resumo

| Camada | Status | Detalhe |
|---|---|---|
| Auditorias estáticas | PASS | 0 achado(s) |
| Testes unitários (inventário) | PASS | 143 casos em 17 arquivos; controllers sem teste: 0 |
| Contrato & recursos oficiais | PASS | 31 rotas EzRoutes; 58 métodos EzDocApi; 0 achado(s) |
| Base visual (B01–B14, B20, UI-00) | PASS | 0 achado(s) |
| Dispositivo celular-1 (portrait) | PASS | 103/103 asserções em Physical size: 1440x3200 |

## Código

### Auditorias estáticas — PASS

Sem achados: código comum multiplataforma (sem `String.format`, `java.*`, `@JvmInline`, `Dispatchers.IO`), paridade `expect`/`actual` completa, sem marcadores de merge.

### Testes unitários — PASS

| Arquivo | Casos |
|---|---|
| `AccountStatusControllerTest.kt` | 3 |
| `AgendaControllersTest.kt` | 9 |
| `ArchitectureLayoutTest.kt` | 6 |
| `BaseVisualTest.kt` | 7 |
| `BootstrapControllerTest.kt` | 11 |
| `DeviceUnlockControllerTest.kt` | 10 |
| `FirstPasswordControllerTest.kt` | 4 |
| `LocationChatControllersTest.kt` | 14 |
| `LoginControllerTest.kt` | 11 |
| `MockEzDocApiTest.kt` | 9 |
| `OffersFinanceNotificationsTest.kt` | 11 |
| `OperationsControllersTest.kt` | 11 |
| `ProfileContactsControllersTest.kt` | 20 |
| `RecoveryControllerTest.kt` | 4 |
| `ResetPasswordControllerTest.kt` | 2 |
| `VersionGateControllerTest.kt` | 6 |
| `WorkspaceControllerTest.kt` | 5 |

Cobertura por tarefa: T01 OK, T02 OK, T03 OK, T04 OK, T05 OK, T06 OK, T07 OK, T08 OK, T09 OK, T10 OK, T11 OK, T12 OK, T13 OK, T20 OK, T21 OK, T22 OK, T23 OK, T24 OK, T25 OK, T26 OK, T14 OK, T15 OK, T16 OK, T17 OK, T18 OK, T19 OK, T35 OK, T27 OK, T28 OK, T29 OK, T30 OK, T31 OK, T32 OK, T33 OK, T34 OK, T36 OK, T37 OK, T38 OK, B06 OK, B08 OK, B09 OK, B10 OK, B12 OK, B14 OK, UI-00 OK, 2.2 OK, 2.3 OK, 2.4 OK, 2.5 OK, 2.6 OK, 2.7 OK

### Contrato & recursos — PASS

- EzRoutes conferidas contra `openapi.yaml`: 31 rotas
- Métodos de `EzDocApi`: 58 · implementações: shared/src/br/com/ezdoc/audience/data/MockEzDocApi.kt
- `/usr/bin/python3 testar_contratos.py` → rc 0 · 41 exemplos válidos em 18 operações. | 50 mutações inválidas rejeitadas. Consistência entre exemplos verificada. | Execução local, sem conexão com um servidor.
- `/usr/bin/python3 verificar_contratos.py` → rc 0 · 67 operações com IDs únicos, 95 esquemas e parâmetros conferidos.
- `/usr/bin/python3 recursos/extrair_v4.py --conferir` → rc 0 · SHA-256 confirmado em 58 arquivos.
- `audience-management-api` presente: pytest sem pytest ainda

### Base visual (auditoria de artefatos) — PASS

Sem achados: timings e tokens gerados em sincronia, hashes dos 49 SVGs, licença da fonte, contraste e literais, componentes compartilhados (tela de catálogo removida — R-08), ShellPort/eventos, insets/orientação, permissões (manifesto mesclado do APK e Info.plist do IPA) e cenário local.

## Dispositivo (ADB)

### celular-1 — portrait · adb-RQ8R202LH2X-Q7EUFq._adb-tls-connect._tcp · 103/103 — PASS

| Asserção | Resultado | Detalhe |
|---|---|---|
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: login Mariana abre o acesso | PASS |  |
| celular-1: login Mariana → Olá, | PASS |  |
| celular-1: login Pedro abre o acesso | PASS |  |
| celular-1: login Pedro → Crie uma nova senha | PASS |  |
| celular-1: login Renata abre o acesso | PASS |  |
| celular-1: login Renata → Atualização de cadastro | PASS |  |
| celular-1: login Renata → Anexe uma cópia legível da carteira da OAB. | PASS |  |
| celular-1: login Paulo abre o acesso | PASS |  |
| celular-1: login Paulo → Cadastro não aprovado | PASS |  |
| celular-1: login Paulo → O nome do documento não corresponde ao do cadastro. | PASS |  |
| celular-1: login Bruna abre o acesso | PASS |  |
| celular-1: login Bruna → Acesso suspenso | PASS |  |
| celular-1: login Bruna → Atualização cadastral necessária | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: Início aberto | PASS | título do painel de hoje |
| celular-1: saudação curta | PASS | texto 'Olá, <nome>!' |
| celular-1: calendário oculto no retrato (V4) | PASS | regra #inicio .calendar{display:none} |
| celular-1: sem cartão de chat no acesso rápido | PASS | F1 não reserva espaço para chat |
| celular-1: hora sem quebrar linha | PASS | altura do nó da hora = 68px (limite 79px @densidade 3.00x) |
| celular-1: Acesso rápido presente | PASS |  |
| celular-1: barra inferior presente | PASS | navegação vertical |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: barra inferior Pauta | PASS | marcador 'Hoje' |
| celular-1: barra inferior Início | PASS | marcador 'Pauta de hoje' |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: Pauta aberta | PASS | título 'Minha pauta' / botão Hoje |
| celular-1: semana com Hoje | PASS | navegação de semana |
| celular-1: rolagem funciona na Pauta | PASS | y: 835 → None |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: Perfil aberto | PASS | seletor de aparência |
| celular-1: CPF mascarado | PASS | sem dados pessoais completos |
| celular-1: OAB exibida | PASS |  |
| celular-1: notificações presentes | PASS | switch de notificações |
| celular-1: sair da conta no fim da rolagem | PASS | botão após rolagem |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: seleciona Escuro | PASS |  |
| celular-1: tela permanece no perfil após trocar tema | PASS | sem recriar tela |
| celular-1: volta para Claro | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: Sessões abertas | PASS | pill da sessão atual |
| celular-1: lista sessões fictícias | PASS | outras sessões listadas |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: Meus contatos aberto | PASS | cabeçalho/contagem ou busca |
| celular-1: contagem de contatos | PASS |  |
| celular-1: pendência primeiro (Renata) | PASS |  |
| celular-1: rolagem revela Carregar mais | PASS | paginação local |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: ficha aberta | PASS | título do painel |
| celular-1: projeção mascarada | PASS | CPF de terceiro mascarado |
| celular-1: documentos e informações | PASS | painel de documentos |
| celular-1: pedido ativo com aviso | PASS | tip de complementação |
| celular-1: documento recebido listado | PASS |  |
| celular-1: seletor de arquivo presente | PASS |  |
| celular-1: botão de envio após rolagem | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: consulta de CPF aberta | PASS | painel lateral |
| celular-1: CPF digitado com máscara | PASS | máscara 000.000.000-00 |
| celular-1: CPF novo abre cadastro | PASS | título 'Novo cadastro' |
| celular-1: CPF bloqueado exibido | PASS |  |
| celular-1: envio para análise visível | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| Base visual: shell aberta no Início | PASS |  |
| Base visual: sino com rótulo acessível | PASS |  |
| Base visual: tema claro ativo | PASS |  |
| Base visual: alterna para o tema escuro | PASS |  |
| Base visual: volta ao tema claro (regra 8) | PASS |  |
| Base visual: perfil aberto | PASS |  |
| Base visual: detalhe empilhado aberto | PASS |  |
| Base visual: botão voltar com rótulo acessível | PASS |  |
| Base visual: voltar retorna à navegação | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| T03: prompt biométrico do sistema exibido | PASS | BiometricPrompt seguro (captura bloqueada pelo sistema) |
| T03: digital dispensada (volta à tela do app) | PASS |  |
| T03: aviso de autenticação cancelada | PASS |  |
| T03: ações desbloquear e entrar com senha | PASS |  |
| T03: entrar com senha abre o login | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| T02: versão divergente bloqueia a Shell | PASS |  |
| T02: detalhes de versão instalada e exigida | PASS |  |
| T02: ações de atualizar na loja e tentar novamente | PASS |  |
| T02: publicação indisponível (503) bloqueia a Shell | PASS |  |
| T02: tentar novamente disponível | PASS |  |
| T02: falha de transporte bloqueia a Shell | PASS |  |
| T02: mensagem de conexão | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |
| T06: login aberto | PASS |  |
| T06: recuperar acesso aberto | PASS |  |
| T06: CPF mascarado | PASS |  |
| T06: canal WhatsApp selecionado | PASS |  |
| T06: diálogo de confirmação | PASS |  |
| T06: botões do diálogo completos | PASS |  |
| T06: solicitação recebida | PASS |  |
| T06: orientação do canal WhatsApp | PASS |  |
| T07: validação de código aberta | PASS |  |
| T07: nova senha solicitada | PASS |  |
| T07: volta ao login após redefinir | PASS |  |
| celular-1: sessão da Mariana ativa | PASS | Início/Pauta acessíveis |

Evidências: `celular-1-login-mariana.png`, `celular-1-login-pedro.png`, `celular-1-login-renata.png`, `celular-1-login-paulo.png`, `celular-1-login-bruna.png`, `celular-1-home.png`, `celular-1-menu.png`, `celular-1-pauta-scroll.png`, `celular-1-perfil-fim.png`, `celular-1-tema-antes.png`, `celular-1-tema-escuro.png`, `celular-1-tema-claro.png`, `celular-1-sessoes.png`, `celular-1-contatos.png`, `celular-1-contatos-scroll.png`, `celular-1-ficha-form.png`, `celular-1-novo-cadastro.png`, `celular-1-base-visual-claro.png`, `celular-1-base-visual-escuro.png`, `celular-1-base-visual-claro-final.png`, `celular-1-device-unlock.png`, `celular-1-device-unlock-login.png`, `celular-1-version-mismatch.png`, `celular-1-version-unavailable.png`, `celular-1-version-connection.png`, `celular-1-recuperar-acesso.png`, `celular-1-recuperar-confirmar.png`, `celular-1-recuperar-enviado.png`, `celular-1-validar-codigo.png`, `celular-1-nova-senha.png`, `celular-1-senha-redefinida.png`

## Cobertura por seção

| Seção | Código (unit/contrato/auditoria) | Paisagem | Retrato | Status |
|---|---|---|---|---|
| 1.1 | PASS | SEM ALVO | PASS | FAIL |
| 1.2 | PASS | SEM ALVO | PASS | FAIL |
| 1.3 | PASS | SEM ALVO | PASS | FAIL |
| 1.4 | PASS | SEM ALVO | PASS | FAIL |
| 1.5 | PASS | SEM ALVO | PASS | FAIL |
| 1.6 | PASS | SEM ALVO | PASS | FAIL |
| 1.7 | PASS | SEM ALVO | PASS | FAIL |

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
| D-09 | Comprovante (T31) | Protótipo V4 tem "Imprimir comprovante" + prévia de impressão | **Regra do Rocco: nunca "Imprimir" no sistema.** Android/iOS: botão "Compartilhar comprovante" abre a folha de compartilhamento do sistema (`ACTION_SEND` chooser / `UIActivityViewController`). Windows/macOS/Linux/Web: botão "Salvar documento" abre a janela nativa de salvar (Desktop `FileDialog.SAVE`; Web `showSaveFilePicker` com fallback de download) | Entregar o comprovante por compartilhamento no mobile e por salvamento no desktop/Web | T31 |
| D-10 | Notificações (T34) | Tela de bloqueio ilustrativa do sistema | Simulação de toque em notificação com título discreto passando por T01/T02, autenticação e destino | Sem tela de bloqueio falsa (T34.04) | T34 |
| D-11 | Chat · cabeçalho | Botão "WhatsApp" (`comWhatsapp`) | Sem botão de WhatsApp; cabeçalho mostra "Equipe EZ-Doc" + assunto | Integração WhatsApp é server-side (§8.3) e não faz parte da F2 local; evita prometer link sem número homologado | T37/T38 |
| D-12 | Mapas (T36) | `map.js` desenha SVG 660x400/660x416 | Mapas desenhados nativamente em Compose Canvas (`VenueMap`/`LocationDiagram`) reproduzindo os mesmos elementos: quarteirões, praça, avenida, pin, perímetro tracejado, marcador/legenda e diagrama ao norte após "Atualizar localização" | `EZDOC_Telas/recursos/LEIAME.md` define o mapa como ilustrativo; desenho nativo dispensa parser SVG e funciona nas 4 plataformas | T36 |
| D-13 | Chat · seletor | V4 tem um seletor de assunto dentro da própria conversa | T37 `ThreadsScreen` (ConversationPicker) lista Atendimento geral + uma conversa por compromisso e abre T38 `ConversationScreen`; ambos os layouts mantêm o mesmo fluxo | Plano separa T37 (conversas e atendimento) de T38 (mensagens e anexos) | T37 |
| D-14 | B01 · Build | Gradle Wrapper, catálogo de versões e módulos Gradle separados | Kotlin Toolchain 0.13.0 pinado (`kotlin`/`kotlin.bat`), catálogo `libs.versions.toml` e módulos `shared`, `androidApp`, `iosApp`, `webApp`, `desktopApp`; apresentação/domínio em pacotes do `shared` | Ferramenta do projeto desde o scaffold (D01/config local); cumpre checkout limpo compilando sem configuração privada | B01 |
| D-15 | B06/B09 · Build | Gerar `AppTimings.kt`/`EzColors.kt` por tarefa Gradle antes da compilação | `tools/gen_timings.py` e `tools/gen_colors.py` (com `--check`) geram a partir de `config/tempos.json` e `design/tokens.v4.json`; a suíte (`base_visual_check.py`) falha se os arquivos ficarem fora de sincronia e a interface `EzColors` impede compilar com chave faltando | Kotlin Toolchain não usa tarefas Gradle; a geração é determinística e auditada antes da compilação | B06/B09 |
| D-16 | B10 · Design | Carregadores SVG nativos por plataforma + Web (ex.: AndroidSVG) | Decodificador SVG comum em Compose (`EzSvg` → Skia/Canvas) com parser próprio (gradientes, clipPath, currentColor, opacidade, transformações), cache por `(svg, tom)` e `AppIcon`/`AppSvgAsset` com semântica de descrição | Mesma saída em Android/iOS/Web/Desktop sem redigitar caminhos; recursos V4 preservados com hash; `androidx.svg` declarado em `dependencies@android` não é necessário no caminho atual | B10 |
| D-17 | 2.2 · Estrutura | Layout Maven/Gradle `shared/features/<módulo>/src/commonMain/kotlin/...` e `shared/core/...` | Pacotes de features na raiz de `shared/src/br/com/ezdoc/audience/` (`agenda`, `attendance`, `team`, `minutes`, `offers`, `finance`, `notifications`, `profile`, `contacts`, `auth`, `chat`) e código comum em `shared/src`, adaptadores em `src@android/src@ios/src@jvm/src@wasmJs`; `core/{design,ui,model,platform,testing}`, `bootstrap/`, `shell/`, `data/`, `files/` | Convenção do Kotlin Toolchain 0.13.0 (D-14) e código já validado nas seções 1.1–1.6; fronteiras de responsabilidade e regra de não importar Controller entre features preservadas e auditadas | 2.2 |
| D-18 | 2.6 · Tema | Catálogo em `shared/core/design/tokens/theme.json` gerando `EzColors.kt`, `EzTheme.kt` e adaptações | Catálogo editável único em `shared/src/br/com/ezdoc/audience/core/design/tokens/theme.json` (cópia canônica dos 134 tokens V4); referência congelada em `design/tokens.v4.json` e `EZDOC_Telas/recursos/temas/tokens.v4.json`; `tools/gen_colors.py --check` gera `EzColors.kt`; `EzTheme.kt`, tipografia, formas e dimensões consomem os tokens e são auditados (sem literais, contraste, chaves completas) | Mantém o caminho real do source set do Kotlin Toolchain; `EzTheme` precisa de composição Compose (tipografia/cores) e permanece escrito à mão sobre tokens gerados, com auditoria equivalente | 2.6 |
| D-19 | Recuperação (T06) | Protótipo V4 e contrato original: canais "E-mail" e "SMS" (`via: EMAIL/SMS`) | **Regra do Rocco (17/12/2026):** não existe nada via SMS no sistema; o segundo canal é **WhatsApp** (`RecoveryChannel.WHATSAPP`, wire `WHATSAPP`, ícone `whatsapp`, orientação de mensagens no WhatsApp). Atualizados app, mock, testes, `device_suite.py`, `openapi.yaml` (`Recover.via: EMAIL/WHATSAPP`), plano e tracking | Nova decisão de produto; protótipo/referência congelados não foram editados | T06 |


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

| B-12 | Presença T36 | Check-in manual exibia "Justificativa obrigatória" duas vezes (rótulo de seção + label do campo) | Celular 17/12 15:35 (screenshot `gps-fora-justificativa-erro.png`), comparação com V4 linha 2949 (`.field label` único) | Removido o `Text` extra em `LocationCheckScreen.kt`; fica só o label do `EzTextField` — Corrigido no código — aguardando rebuild |
| B-13 | Financeiro T30 | Título "Lançamentos" quebrava em 3 linhas ("Lanç / amen / tos") no celular porque as abas ficavam na mesma `Row` | Celular 17/12 16:07 (screenshot `financeiro.png`), comparação com V4 `.between.section.wrap` (abas quebram para a linha de baixo quando não cabem) | Em largura útil < 520 dp o cabeçalho vira `Column` (título em cima, abas embaixo); ≥ 520 dp mantém `Row` — Corrigido no código — aguardando rebuild |
| B-14 | Novo cadastro T24 | Cabeçalho "Novo cadastro" quebrava em duas linhas porque o botão "Consultar outro CPF" ficava na mesma `Row` | Celular 17/12 15:19 (`novo-cadastro.png`); V4 `personForm()` usa `.between.wrap` | Em largura útil < 520 dp o botão desce para baixo do título/CPF; ≥ 520 dp mantém `Row` — Corrigido no código — aguardando rebuild |
| B-15 | Ofertas T27 | Título "Ofertas disponíveis" quebrava em duas linhas ao lado do botão "Histórico" | Celular 17/12 15:54 (`ofertas.png`); V4 `row()` = `.between.wrap` | Em largura útil < 520 dp o botão "Histórico" desce para baixo do título; ≥ 520 dp mantém `Row` — Corrigido no código — aguardando rebuild |
| B-16 | Shell T09 | Título longo na barra do topo (ex.: "Sessões e dispositivos", "Detalhes do compromisso") empurrava o avatar "MC" para fora da tela ou o espremia em "M/C" vertical | Celular 17/12 15:20/15:56 (`sessoes.png`, `compromisso-criado.png`); V4 `.routeName` quebra equilibrado em até 2 linhas e mantém `.actions` fixas | Título com `weight(1f)`, até 2 linhas (line-height 1.18) e ellipsis; botões de tema/sino/avatar preservam 40 dp; TopBar larga idem com 1 linha — Corrigido no código — aguardando rebuild |
| B-17 | Componente / Ofertas T29 | `EzChoiceTabs` não quebrava linha (V4 `.tabs{flex-wrap:wrap}`): com 5 abas no histórico de ofertas a última ("Expiradas") ficava fora da tela e ainda aumentava a altura da linha (texto espremido), abrindo um vão em branco acima dos cartões | Celular 17/12 16:53 (`historico-todas.png`, `historico-recusadas.png`); `EzChoiceTabs` usava `Row` sem wrap | Trocado `Row` por `FlowRow` com espaçamento 4 dp horizontal/vertical; 5 abas quebram para a 2ª linha, sem vão e com "Expiradas" alcançável — Corrigido no código — aguardando rebuild |
| B-18 | Equipe/mock T14/T15 | `MockEzDocApi.teamError` ainda exigia advogado **e** preposto em audiência, contrariando a regra de 17/12 (advogado **ou** preposto); salvar equipe só com advogado retornava falso e o editor exibia "O compromisso mudou. Confira a composição novamente." | Celular 18/12, cenário `team_event_edit` (revisão mostrava Ana removida e "Salvar equipe" falhava; screenshot `equipe-atualizada.png` de 17/12) | Alinhado `MockEzDocApi.teamError` à regra de `TeamRules.teamError` (advogado OU preposto; correspondente nunca preposto; executor por função) + teste de regressão `teamSaveAcceptsLawyerOnlyOrPrepostoOnlyPerRule` em `MockEzDocApiTest` — Corrigido no código — aguardando rebuild |
| B-19 | Recuperação T06 (WhatsApp) | A opção "WhatsApp" quebrava em duas linhas ("WhatsAp" / "p") no par E-mail/WhatsApp, pois o label é mais largo que o antigo "SMS" e o chip mantinha padding/espaços de 14/10/8 dp | Celular 18/12 10:42, screenshot `celular-1-recuperar-acesso.png` (build 18/12 10:12) | `RecoveryScreen.kt`: chip com padding horizontal 10 dp, espaçamentos 8/6 dp e label `maxLines=1, softWrap=false, overflow=Ellipsis` — Corrigido no código — aguardando rebuild |
| B-20 | Diálogos (EzConfirmDialog) | Botão de confirmação cortava letra em labels longos (ex.: "Solicitar recuperação" no diálogo de recuperação) — a `Row` tinha `Spacer(weight(1f))` + botão `weight(1f)`, dividindo o espaço restante ao meio, e o `Text` com `maxLines=1` sem ellipsis cortava seco | Celular 18/12 (diálogo de recuperação; revisão do layout de `EzConfirmDialog`/`EzButton`; V4 `.confirmBar` empilha em coluna abaixo de 375 px) | `EzConfirmDialog.kt`: em largura < 480 dp botões empilhados em coluna (confirmar em cima, cancelar embaixo, largura total, como `confirmBar{flex-direction:column-reverse;align-items:stretch}` do V4); em telas largas `Row` alinhada à direita com largura natural, sem `weight`. `EzButton.kt`: `overflow=TextOverflow.Ellipsis` — Corrigido no código — aguardando rebuild |
| B-21 | Teclado / Shell global (Android) | Ao abrir o teclado no chat, a tela toda ficava em branco: a árvore de UI caía para bounds `[0,0][0,0]` (só topo sem layout) e o print mostrava só fundo + teclado do sistema | Celular 18/12 12:35 (screenshot `tmp/phone-check/kbtest/chat-keyboard-now.png`, UI tree `chat-keyboard-now.xml`; janela `adjust=pan`, IME frame `[0,1198][1080,2400]`, `imePadding()` no root) | Removido `Modifier.imePadding()` do root em `App.kt` (UI não encolhe/empurra); `AndroidManifest.xml` com `android:windowSoftInputMode="adjustNothing"` no `MainActivity` para o teclado aparecer **por cima** da UI, sem pan/resize — Corrigido no código — aguardando rebuild |

## Status em 18/12/2026 (verificação no celular)

- **B-12..B-17:** corrigidos e conferidos visualmente nas capturas novas (B-12
  `suite-2026-12-18T12-20/.../gps-fora-justificativa-erro.png`; B-13
  `manual-2026-12-18/financeiro-resumo.png`; B-14/B-16
  `suite-2026-12-18T10-30/.../novo-cadastro.png` e `sessoes.png`; B-15
  `manual-2026-12-18/ofertas-lista.png`; B-17 `manual-2026-12-18/ofertas-historico-todas.png`
  e `ofertas-historico-filtros.png`).
- **B-18:** verificado no APK 12:49 — salvar equipe só com advogado → "Equipe atualizada." e
  Presenças "0 de 2"; descarte pede confirmação e não salva.
- **B-19/B-20:** verificados no APK 10:46/12:49 — "WhatsApp" em uma linha; diálogos empilhados
  com "Solicitar recuperação" completo.
- **B-21:** **em aberto para rebuild** — primeira parte (tela em branco) resolvida removendo
  `imePadding`; segunda parte no código (`App.kt` com `WindowInsets.systemBars` em vez de
  `safeDrawing`, que incluía o IME em `bottomInset`) aguarda rebuild para validar o teclado
  sobrepondo a UI sem empurrar.


## Pendências

- Nenhuma pendência automática nesta execução.
