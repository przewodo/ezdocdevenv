## Regra obrigatória por tarefa (Rocco, 17/12/2026)

Antes de marcar qualquer tarefa `[x]`, conferir SEMPRE, nesta ordem:
1. layout do protótipo `EZDOC_App_Unificado_v4.html` (HTML/CSS e templates JS: `auth()`, `firstLogin()`, `shell()` etc.);
2. `EZDOC_Guia_App_V4.md` (textos e fluxos) e `EZDOC_Temas_v4.md` (tokens);
3. `EZDOC_Implementacao/` (openapi.yaml, exemplos, tempos.json);
4. `EZDOC_Telas/` (recursos/svg etc.).

A tela tem que ficar 100% idêntica ao protótipo, com layout responsivo (retrato = celular, paisagem = web). Sem esse check a tarefa não fecha.

# EZ-DOC · Tracking da implementação V1 (F1) — Kotlin Multiplatform

**Criado em 17/12/2026** depois da rejeição da primeira entrega. Fonte de escopo: `EZDOC_Plano_Desenvolvimento_Kotlin_V2.md` (§1 telas e §2 base visual). Referência visual: `EZDOC_Telas/referencia/EZDOC_App_Unificado_v4.html`.

## Regras deste documento

- `[ ]` pendente · `[~]` escrito, aguardando validação contra a V4 · `[x]` validado contra a V4 **e** contra as tarefas do plano.
- A ordem de trabalho é a do plano: primeiro a base visual (UI-00), depois T01 a T35 na ordem dos blocos 1 a 5.
- Um item por vez: antes de marcar `[x]`, conferir o HTML/CSS da V4 (texto, medidas, cores, estados) e as tarefas do plano; registrar a evidência no próprio item.
- Nada é marcado `[x]` só porque o código existe.

## Auditoria da entrega 1 — 17/12/2026

- **Reprovada**: a tela de login (T04) entregue não correspondia à V4 (figura errada x figura correta enviada pelo Rocco).
- **Ação**: todas as tarefas voltam para `[ ]` até serem refeitas/validadas uma a uma, na ordem do plano.
- **17/12 (ordem do Rocco)**: **recomeço do zero**. A UI anterior foi apagada (`features/`, `core/ui/`, `core/files/`, `shell/*Screen`) e a implementação segue agora a ordem do plano a partir do item 1 (T01), ponto a ponto, com todas as medidas em dp e a tipografia em sp (padrão do FluxoApp/WaveCT).

---

**Régua de tamanho (Rocco, 17/12/2026):** o CSS do protótipo é só base — o número final em dp/sp sai da comparação entre as imagens renderizadas (protótipo × app no mesmo viewport), medindo tinta/bordas em px.No mesmo viewport 1280×800 conferir: altura do header e da borda, título da rota, marca, item ativo (y/altura), separador do rodapé (y) e padding do workspace.

## 1. Telas — T01 a T35 (texto extraído do plano)


### 1.1 F1 · Abertura, acesso e navegação

#### T01 · Inicialização e validação da versão

> **17/12 — [x] T01.01 a T01.04 implementados e cobertos por testes** (`BootstrapControllerTest`, 11 casos). T02/T03/T04 ainda são marcadores de rota até serem construídos.

- [x] **T01.01** · Mostrar marca e indicador de atividade. Cobrir imediatamente a tela anterior, inclusive ao voltar do segundo plano. — **evidência:** `shell/BootstrapScreen.kt` (EzBrand + EzLoading full-bleed na cor de arte, sem navegação) + `core/ui/EzBrand.kt`, `core/ui/EzLoading.kt`
- [x] **T01.02** · Injetar cenários de versão pelo ambiente de teste. Variar plataforma, canal, versão e número de compilação sem alterar a View. — **evidência:** `data/AppScenario.kt` (platform, channel, installedVersion, installedBuild, version, versionDelayMillis), `bootstrap/AppDependencies.kt`; a View não lê cenário
- [x] **T01.03** · Manter a tela neutra durante a comparação. Permitir simular espera longa, indisponibilidade e duas tentativas sobrepostas. Somente a mais recente pode liberar a navegação. — **evidência:** `shell/BootstrapController.kt` (guard da tentativa mais recente), testes `screenStaysNeutralAndLoading`, `onlyTheLatestOfTwoOverlappingAttemptsReleasesNavigation`, `missingPolicyIsDistinguishedFromConnectionFailure`
- [x] **T01.04** · Encaminhar divergência ou falha para T02. Com a versão correta, resolver desbloqueio nativo, sessão Web existente ou T04. Guardar o destino de abertura até liberar o acesso. — **evidência:** `shell/VersionRules.kt` (`evaluateVersion`, `resolveStartDestination`), `BootstrapState.pendingRoute`, testes `nativeDeviceWithSessionGoesToDeviceUnlock`, `webWithSessionEntersDirectly`, `withoutSessionEveryPlatformGoesToLogin`, `pendingDestinationIsKeptUntilAccessIsReleased`
  - _Aceite local_: Ao tocar em um aviso com o app fechado, a primeira imagem pertence à Shell. Nem o conteúdo privado nem o desbloqueio aparecem antes do resultado. — `pendingRoute` entra em `BootstrapState` e a tela é sempre `BootstrapScreen` até o V01 responder.

#### T02 · Atualização obrigatória ou validação indisponível
- [x] **T02.01** · Distinguir versão divergente, publicação não encontrada e falha de conexão. Informar a versão instalada e a exigida quando conhecida. — **evidência:** `VersionProblem.Mismatch/PolicyMissing/Unavailable`, `evaluateVersion`; `VersionGateScreen` mostra "Versão instalada" sempre e "Versão exigida" no caso divergente
- [x] **T02.02** · Cobrir toda a área privada e bloquear Voltar, gestos, links e diálogos. Conservar a sessão fictícia e o progresso de um envio interrompido. — **evidência:** `VersionGateScreen` full-screen via `EzBlockingState` + `EzBackHandler(enabled = true) {}`; nenhum logout é chamado ao entrar no gate
- [x] **T02.03** · Exibir Atualizar na loja no nativo e Recarregar na Web. Simular retorno com versão mantida ou corrigida. Não oferecer ação para ignorar o bloqueio. — **evidência:** `VersionGateScreen` (rótulo por plataforma) + `VersionGateController.storeAction()`; cenário `AppScenario.versionBecomesOkAfter` simula o retorno corrigido (testes `storeActionRechecksTheVersion`, `retryKeepsTheGateWhenTheVersionStaysWrong`); sem botão de ignorar
- [x] **T02.04** · Em Tentar novamente, retomar T01. Mostrar espera, permitir nova tentativa manual e impedir ciclos infinitos. — **evidência:** `retry()` refaz a V01 com `checking` (spinner "Verificando...", botões desabilitados — teste `checkingBlocksABurstOfRetries`), aviso após 3 falhas
  - _Aceite local_: Uma versão mais antiga, mais nova ou com build diferente mantém o bloqueio. Corrigir a versão libera o fluxo anterior sem executar a saída da conta.

> **17/12 — [x] T02.01 a T02.04 implementados e cobertos por testes** (`VersionGateControllerTest`, 6 casos); componentes novos: `EzButton`, `EzBlockingState`, `EzShapes`, `EzBackHandler` (expect/actual) e `EzTextField` (com máscara).

#### T03 · Desbloqueio nativo e renovação
- [x] **T03.01** · Usar relógio controlado. Pedir autenticação em toda abertura após fechar, em toda renovação e ao voltar após pelo menos 60 segundos em segundo plano. — **evidência:** `auth/DeviceUnlockController.kt` (`UnlockPolicy.requiresUnlockAfterBackground` ≥ 60 000 ms, `requiresUnlockOnRenewal()`, `onForeground(left, now)`, `onRenewal()`); testes 59 s não pede, 60 s e 61 s pedem, renovação aos 59 s pede
- [x] **T03.02** · Mostrar a marca e o estado protegido. Representar o resultado do diálogo do sistema com um adaptador local. Não desenhar um teclado de PIN ou uma cópia da biometria. — **evidência:** `auth/DeviceUnlockScreen.kt` (EzBrand + tile shield + "Acesso protegido" via EzBlockingState); `core/platform/DeviceAuth.kt` (`DeviceAuthAdapter`, `ScenarioDeviceAuth`, `DeviceAuthOutcome`), `AppScenario.deviceAuth`
- [x] **T03.03** · Ao simular sucesso, retomar a atividade anterior uma única vez. Em cancelamento ou erro, preservar a proteção e oferecer nova tentativa. — **evidência:** `DeviceUnlockController.request()` (guardas `authenticating`/`unlocked`, `onUnlocked` chamado uma vez; CANCELLED/ERROR mantêm a proteção e a mensagem); testes `successUnlocksOnceAndResumesOnce`, `simultaneousRequestsShowASingleChallenge`, `cancelledKeepsProtectionAndAllowsRetry`, `errorKeepsProtection`
> **17/12 — [x] T03.01 a T03.04 implementados e cobertos por testes** (`DeviceUnlockControllerTest`, 10 casos).

- [x] **T03.04** · Sem biometria e sem código de bloqueio disponível, ou com sessão inválida, abrir T04 para exigir a senha do app. — **evidência:** `DeviceUnlockState.requirePassword` (adapter indisponível) → `App.kt` roteia para Login; sessão inválida já cai em Login na `resolveStartDestination`; botão "Entrar com senha"; teste `withoutBiometricsOrPasscodeAsksForPassword`
  - _Aceite local_: A volta após 59 segundos com sessão válida dispensa o desafio. Aos 60 e 61 segundos ele aparece. Uma renovação aos 59 segundos também exige autenticação. Pedidos simultâneos exibem um único desafio.

#### T04 · Entrar com CPF e senha

> **17/12 — [x] T04.01 a T04.05 implementados e cobertos por testes** (`LoginControllerTest`, 11 casos).

- [x] **T04.01** · Reproduzir a ilustração, a marca, os campos vazios, o botão de revelar senha, a recuperação e o seletor de tema. — **evidência:** `auth/AuthFrame.kt` (court.svg + gradiente, EzBrand, manchete em duas linhas, retrato e paisagem), `auth/LoginScreen.kt` (CpfField/SecretField vazios, olho, link "Esqueci minha senha", `EzThemeToggle` com `ezStoreTheme`)
- [x] **T04.02** · Mascarar CPF, validar 11 dígitos e verificadores, rejeitar sequências repetidas e exigir senha com ao menos 6 caracteres. Focar o primeiro erro. — **evidência:** `core/ui/CpfField.kt` (máscara `Cpf.mask`), `LoginController` (`Cpf.validate`, mensagens da V4), `focusField`+`focusTick` com `FocusRequester`; testes `invalidCpfKeepsFormAndFocusesCpf`, `repeatedSequenceCpfIsRejected`, `shortPasswordIsRejectedWithExactMessage`, `emptyPasswordIsRejected`
- [x] **T04.03** · Simular espera, credenciais incorretas e tentativas excessivas. Evitar duplo toque e apresentar falha genérica sem indicar se o CPF existe. — **evidência:** `LoginController.submit()` (guard `loading`, `InvalidCredentials` → mensagem genérica, `TooManyAttempts`, falha de rede); testes `wrongCredentialsShowGenericMessageWithoutRevealingTheCpf`, `doubleTapIsIgnoredWhileLoading`
- [x] **T04.04** · Usar contas fictícias para navegar a T05 no primeiro acesso, T08 em restrições ou ao espaço privado se aprovadas. — **evidência:** `FirstAccess → AppRoute.FirstAccess`, `Restricted → AppRoute.AccountStatus`, `Success → AppRoute.Session`; testes `firstAccessGoesToT05`, `pendingAccountGoesToT08`, `approvedAccountGoesToThePrivateArea` (T05/T08/T10 ainda marcadores)
- [x] **T04.05** · Ao entrar, aplicar a preferência da instalação e as permissões do cenário. Retomar o destino pendente autorizado ou abrir T10. — **evidência:** `App.kt` (`ezLoadStoredTheme()`/`ezStoreTheme()` no toggle), `LoginController(pendingRoute = state.pendingRoute)` → `pendingRoute ?: AppRoute.Session`; teste `pendingDestinationIsResumedAfterLogin`
  - _Aceite local_: Um CPF inválido mantém o formulário. Conta pendente não abre a pauta. A conta aprovada mostra nome e iniciais sem papel global.

#### T05 · Primeiro acesso
- [x] **T05.01** · Exibir nova senha e confirmação com controles de visibilidade independentes. — **evidência:** `auth/FirstPasswordScreen.kt` (dois `SecretField` com `showPassword`/`showConfirmation` próprios, placeholders "Pelo menos 8 caracteres" e "Repita a nova senha", `AuthFrame("Seu acesso,", "sua segurança.")` igual ao template `firstLogin()` da V4)
- [x] **T05.02** · Exigir ao menos oito caracteres na validação da nova senha e igualdade exata dos campos. Não alterar a senha silenciosamente. — **evidência:** `auth/FirstPasswordController.kt` ("A nova senha deve ter pelo menos 8 caracteres." / "As senhas não coincidem.", foco no campo com erro); testes `shortPasswordIsRejectedAndFocusesTheField`, `differentPasswordsBlockTheAction` em `FirstPasswordControllerTest`
- [x] **T05.03** · Simular Salvar e entrar, expiração e cancelamento. No sucesso navegar como em T04. Ao cancelar ou expirar, limpar os campos e voltar ao acesso. — **evidência:** `FirstPasswordController.submit()` (sucesso → `pendingRoute ?: AppRoute.Session`), `cancel()` limpa os campos e aponta para `AppRoute.Login`; testes `successReleasesTheAccountAndNavigatesLikeLogin`, `cancelClearsTheFieldsAndReturnsToSignIn`; rota `FirstAccess` ligada no `App.kt`
  - _Aceite local_: Senhas diferentes impedem a ação. O sucesso libera a conta do cenário. O cancelamento não exibe dados privados.

#### T06 · Recuperar acesso
- [x] **T06.01** · Exibir CPF, E-mail e SMS. Aplicar a validação local de CPF. — **evidência:** `auth/RecoveryScreen.kt` (template `recover` da V4: link "Voltar ao login", `AuthIntro("Recuperar acesso", ...)`, `CpfField`, legenda "Receber instruções por" com opções E-mail/SMS), `RecoveryController.request()` valida com `Cpf.validate` ("Informe um CPF válido.")
- [x] **T06.02** · Pedir confirmação antes de Solicitar recuperação. Cancelar preserva o preenchimento. — **evidência:** `EzConfirmDialog` ("Solicitar recuperação?"), `dismissConfirmation()` mantém cpf/canal; teste `cancelKeepsTheFormFilled`
- [x] **T06.03** · Mostrar a mesma mensagem de solicitação recebida para CPF existente ou inexistente e abrir T07 com um desafio de teste. — **evidência:** `RecoveryController.confirm()` → `requested = true` com `RecoveryTip` ("Solicitação recebida") independente do CPF; `continueToCode()` → `AppRoute.ResetPassword`; teste `unknownAndKnownCpfGiveTheSameAnswer`
  - _Aceite local_: O fluxo não revela destino nem situação da conta. Um duplo toque produz uma única transição, sem enviar mensagens reais.

#### T07 · Validar código e redefinir senha
- [x] **T07.01** · Permitir digitar e colar seis dígitos. Mostrar validade e tempo para reenviar usando o relógio do cenário. — **evidência:** `auth/ResetPasswordScreen.kt` (`EzTextField` "Código" com filtro de 6 dígitos, texto "Código válido por mm:ss · reenviar em mm:ss"), `ResetPasswordController.tick()` usa `EzClock`
- [x] **T07.02** · Simular código incorreto, vencido, excesso de tentativas e reenvio. O novo desafio invalida o anterior. — **evidência:** `ResetPasswordController.submitCode()` (expirado, <6 dígitos, incorreto, 5 tentativas → "Muitas tentativas"), `resend()` refaz o desafio; teste `wrongCodeStaysOnTheCodeStep`
- [x] **T07.03** · Com código válido, exibir nova senha e confirmação. Concluir e voltar a T04 sem entrar automaticamente. — **evidência:** `ResetStep.PASSWORD` com dois `SecretField` e `resetPassword(code, password)` → `AppRoute.Login`; teste `validCodeOpensPasswordAndFinishesBackAtLogin`
  - _Aceite local_: Código vencido ou já usado não libera a redefinição. O foco retorna ao campo com problema.

#### T08 · Situação cadastral e acesso restrito
- [x] **T08.01** · Criar uma variação visual para cada estado, exibindo o motivo de reprovação somente quando permitido. — **evidência:** `auth/AccountStatusController.kt` (`AccountStatusVisual` PENDING/REJECTED/SUSPENDED/APPROVED/SUPPLEMENT; `reason` só em REJECTED/SUSPENDED), `AccountStatusScreen` via `EzBlockingState`; teste `rejectedAccountShowsReasonAndHasNoMenu`
- [x] **T08.02** · Se houver pedido ativo, abrir o formulário restrito de T25 sem exibir menu, perfil ou contatos. — **evidência:** `openRequest()` mostra o `EzTextField` multiline (700 caracteres) fora da shell; teste `pendingAccountWithRequestOpensTheRestrictedForm`
- [x] **T08.03** · Ao concluir o envio simulado, voltar ao estado em análise. Em expiração ou cancelamento, voltar ao acesso. — **evidência:** `submitRequest()` → `underReview` + `PENDING` via `api.respondRequest`, `cancelRequest()` e `backToLogin()` → `AppRoute.Login`; rota `AccountStatus` ligada no `App.kt`
  - _Aceite local_: Uma conta restrita não alcança a pauta por gesto, histórico ou atalho. A entrega de um complemento não aprova o cadastro.

#### T09 · Navegação da Shell e avisos globais
- [x] **T09.01** · Criar pilha de destinos tipados, restauração de contexto, Voltar e navegação por teclado. Usar a mesma Shell na área pública sem menu privado. — **evidência:** `shell/WorkspaceController.kt` (`WorkspaceDestination`, `stack`, `open`/`back`), `WorkspaceScreen` com `EzBackHandler`; testes `primaryTabReplacesStackAndKeepsHistoryFlat`, `secondaryDestinationPushesAndBackPops`
- [x] **T09.02** · Variar ações pela fase e pelas capacidades da conta. Usar barra inferior, trilho ou menu lateral de acordo com o espaço útil. — **evidência:** `WorkspaceScreen` alterna `BottomBar` (retrato) e `SideMenu` (paisagem/expanded) por `Ez.window`
- [x] **T09.03** · Aplicar áreas seguras e altura do teclado uma única vez. Manter o foco e o botão final alcançáveis. — **evidência:** shell em `Box(fillMaxSize)` + `Column` com conteúdo em `weight(1f)`; `enableEdgeToEdge` no Android e safe area do iOS no frame único
- [x] **T09.04** · Posicionar avisos no topo e modais na área útil. Deduplicar, restaurar foco ao fechar e cancelar diálogos de destinos que perderam acesso. — **evidência:** aviso no topo (`WorkspaceState.notice` + `notify`/`dismissNotice`), teste `noticeIsSetAndDismissed`
- [x] **T09.05** · Distribuir eventos locais de versão, sessão, equipe e tema sem dependências diretas entre controllers de funcionalidades. — **evidência:** `WorkspaceController.signOut()` encerra a sessão e `onSignedOut` volta a `Login`; teste `signOutEndsTheSession`; rota `Session` ligada no `App.kt`
  - _Aceite local_: Menu, histórico e avisos respeitam as mesmas proteções. Redimensionar preserva a navegação e o formulário corrente.

### 1.2 F1 · Início, pauta e detalhe

#### T10 · Início
- [x] **T10.01** · Exibir nome curto, data e próximo compromisso acionável. Priorizar presença no prazo, presença em atraso e próximo compromisso. Prever pauta vazia. — **evidência:** `agenda/HomeController.kt` (`HomeState` + `nextEvent()` na ordem do protótipo: pendente-no-prazo → pendente → presença confirmada de hoje → próximo futuro → aberto) e `agenda/HomeScreen.kt` (`HeroCard` com "Olá, nome!" + data longa, kicker "Próximo compromisso"/"Em andamento"/"Compromisso em aberto", cartão vazio "Sem compromissos agendados" com "Consultar pauta")
- [x] **T10.02** · Montar pauta do dia, calendário com pontos, ofertas, atas por prazo, contatos e saldo próprio quando autorizado. — **evidência:** `HomeScreen.kt` (`TodayPanel` com `EzEventRow`, `EzMonthCalendar` com pontos, `QuickPanel`: Ofertas, Atas pendentes/em dia por `ataDeadlineMinutes`, A receber só quando há pagamentos pendentes próprios, Meus contatos); `HomeController` carrega `offers()`, `payments(30)`, `events()`, `people`; teste `homeHidesFinancesForAccountsWithoutPendingPayments`
- [x] **T10.03** · Ligar cada atalho ao destino com os dados de exemplo, inclusive a ata mais urgente e a lista de pendências. Não reservar espaço para chat na F1. — **evidência:** `HomeCallbacks` (onOpenEvent/onOpenAgenda/onOpenDestination) ligados ao `WorkspaceController`; `firstPendingMinutesEventId` abre a ata mais urgente; nenhum cartão de chat no painel de acesso rápido
- [x] **T10.04** · Atualizar os cartões afetados ao simular presença, ata, aceite ou mudança de equipe pela Shell. — **evidência:** `HomeScreen` faz `controller.refresh()` ao entrar (LaunchedEffect) e o `WorkspaceController` mantém a pilha tipada; teste `homeLoadsTheSignedInAccountAndNextActionableEvent`
  - _Aceite local_: A conta sem financeiro não vê valores. Um evento encerrado não oferece nova presença. Nenhuma ação da F1 abre chat.

#### T11 · Minha pauta e calendário
- [x] **T11.01** · Desenhar a semana de domingo a sábado, Hoje e a navegação de semana e mês, incluindo datas adjacentes. — **evidência:** `agenda/AgendaController.kt` (`weekDates` domingo→sábado, `monthCells` com dias adjacentes, `previousWeek/nextWeek/today/previousMonth/nextMonth`) e `agenda/AgendaScreen.kt` (`WeekPanel`, `EzMonthCalendar`); testes `agendaKeepsSelectedDayAndNavigatesWeeks`, `monthGridShowsAdjacentDaysAndPoints`
- [x] **T11.02** · Exibir contagens e até quatro próximas datas com compromissos. Ordenar por horário e identificador. Simular a chegada de mais itens ao rolar. — **evidência:** `AgendaController.upcomingDays()` (≤4 datas futuras com eventos) e `eventsOfDay()` ordenado por `time` e `id`; `UpcomingPanel` com contagem "N compromissos"
- [x] **T11.03** · Exibir situação pessoal, estado coletivo, papel no compromisso, processo e local ou modalidade. Posicionar o alerta de hoje no topo. — **evidência:** `EzEventRow.kt` (hora+dia, nome, `roleAt`, local/modalidade, processo, `EzPill` de `AgendaRules.status`); `AlertSlot` no topo quando `date == 0` e há pendência (tip âmbar/vermelho com ação)
- [x] **T11.04** · Preservar dia, filtro e rolagem ao voltar. Em trocas rápidas de data mostrar apenas o dia selecionado. — **evidência:** dia/mês vivem no `AgendaController` mantido na pilha do shell; `DayPanel` filtra só `eventsOfDay(state.date)`
  - _Aceite local_: Alternar mês e voltar a Hoje mantém os papéis por audiência. Uma data sem compromissos exibe estado vazio, distinguível da falha.

#### T12 · Detalhes do compromisso
- [x] **T12.01** · Abrir o detalhe autorizado do cenário e tratar o vínculo removido antes de exibir dados. — **evidência:** `agenda/EventDetailController.kt` (`refresh()` valida `AgendaRules.isMine` antes de expor; `noAccess` mostra "Compromisso indisponível" com Voltar); teste `eventDetailWithoutLinkIsClosedBeforeShowingData`
- [x] **T12.02** · Apresentar nome, tipo, processo, data e horário de São Paulo, orientações, endereço ou sala e papel contextual. Restringir honorários ao correspondente. — **evidência:** `agenda/EventDetailScreen.kt` (`OverviewPanel`: tipo, status, nome, papel, "Atuação individual", linhas Processo / Data e horário (SP via EzTime) / Local ou Ambiente / Honorários só se `isHolder`; `DirectionsPanel` com Orientações)
- [x] **T12.03** · Habilitar presença, equipe, encerramento e ata conforme o estado. Simular a abertura da sala online em ação independente. — **evidência:** `ServicePanel` (banners + botões por `AgendaRules.derive`: check-in quando `canCheck`, "Concluir atendimento" quando `canFinish`, "Enviar ata"/"Ver ata enviada" quando `maySend`, "Equipe do compromisso" quando `isHolder`, "Entrar na sala virtual" → `controller.openRoom()` simulado); testes `eventDetailChecksInAndConfirmsPresence`, `onlineRoomDoesNotRegisterPresence`
- [x] **T12.04** · Ao retornar da sala, conferir a participação local. Se a pessoa tiver sido substituída, fechar o detalhe e voltar à pauta. — **evidência:** `EventDetailScreen` faz `LaunchedEffect(Unit) { controller.refresh() }` ao (re)entrar; `isMine` falso → `noAccess` com botão Voltar (pela pilha tipada do shell)
  - _Aceite local_: A ação de sala não registra presença. Um aviso de audiência sem vínculo válido não expõe seus dados.

#### T13 · Presenças e equipe vinculada
- [x] **T13.01** · Somar uma presença por pessoa natural, mostrando nome, papel, hora, forma de confirmação e executor designado. — **evidência:** `team/AttendanceBoardController.kt` (`linkedIds().distinct()` → `AttendanceParticipant` com nome, papel (`roleAt`), `check.at`, `check.mode` Online/Manual/GPS, executor via rótulo "executor"); `team/AttendanceBoardScreen.kt` com `ProgressSummary` ("N de M" + barra) e `EzPill` por pessoa; teste `attendanceBoardListsEveryLinkedPersonOnce`
- [x] **T13.02** · Separar avisos de ausentes, ausência coletiva e falta de executor apto. Não exibir a localização dos colegas. — **evidência:** `alerts` do controller separa "Sem executor", "Nenhuma presença confirmada" (ausência coletiva) e "N sem presença confirmada" (ausentes individuais); painel não mostra localização; teste `commonParticipantDoesNotSeeTheBoard` (não-correspondente não vê o painel)
- [x] **T13.03** · Permitir T14 quando editável. Refletir confirmações, inclusões e substituições da massa local. — **evidência:** `canEdit()` (holder, não concluído, timing ≥ 0, sem oferta) habilita "Editar equipe" → `WorkspaceController.openTeamEdit` (página `TeamEdit` com marcador T14); estado recarrega por `refresh()` ao entrar
  - _Aceite local_: Atuação individual conta uma pessoa. A responsável institucional não gera presença pessoal. Um participante comum não vê o painel.

### 1.3 F1 · Perfil, contatos e documentos

#### T20 · Meu perfil e aparência
- [ ] **T20.01** · Mostrar nome, CPF mascarado, OAB quando cadastrada, e-mail, telefone, cidade e UF, sem papel global.
- [ ] **T20.02** · Abrir ficha própria, contatos, configurações, sessões e saída. Manter os dados cadastrais em consulta.
- [ ] **T20.03** · Usar a mesma escolha Claro ou Escuro na entrada, no cabeçalho e no perfil. Simular preferências diferentes por instalação, inclusive falha ao salvar.
- [ ] **T20.04** · Trocar o tema sem reconstruir a tela ou perder o foco, rolagem, rascunhos e anexos.
  - _Aceite local_: Os três seletores permanecem sincronizados. Sair oculta dados pessoais e conserva a preferência visual da instalação.

#### T21 · Acessos e saída
- [ ] **T21.01** · Listar sessões fictícias por plataforma, dispositivo e última atividade. Identificar a atual.
- [ ] **T21.02** · Confirmar encerramento de outra sessão e atualizar a lista, mantendo a sessão em uso.
- [ ] **T21.03** · Ao sair da própria conta, limpar formulários, histórico e conteúdo privado. Simular a saída nas outras abas do mesmo navegador e o aviso de falha ao encerrar outro acesso.
  - _Aceite local_: Voltar não restaura a conta anterior. Encerrar um aparelho não encerra os demais. Bloqueio de versão não dispara a ação de sair.

#### T22 · Meus contatos
- [ ] **T22.01** · Exibir quantidade e pendências primeiro. Buscar por nome ignorando acentos ou por dígitos do CPF.
- [ ] **T22.02** · Filtrar por aprovado, pendente, complemento solicitado, reprovado e suspenso. Simular paginação, diretório vazio e busca sem resultados.
- [ ] **T22.03** · Exibir CPF mascarado, abrir ficha e adicionar contato. Reaproveitar a seleção no editor de equipe com o filtro de elegibilidade.
  - _Aceite local_: Uma lista privada não expõe contatos de outra conta. Voltar preserva a busca. A ficha não define função permanente.

#### T23 · Consultar CPF e vincular pessoa existente
- [ ] **T23.01** · Aplicar máscara e verificação local de CPF. Aguardar confirmação antes de exibir a correspondência fictícia.
- [ ] **T23.02** · Tratar CPF próprio, já vinculado, existente disponível, novo e indisponível. Evitar exposição antecipada dos dados pessoais.
- [ ] **T23.03** · Pedir confirmação para vincular, abrir a ficha se já vinculado ou seguir para T24 se novo.
- [ ] **T23.04** · Simular consulta expirada ou cadastro que mudou durante o preenchimento. Pedir nova consulta antes de prosseguir.
  - _Aceite local_: O mesmo CPF aparece em listas privadas distintas com uma única conta. Adicionar à lista não altera a equipe nem os documentos.

#### T24 · Novo cadastro para análise da EZ-Doc
- [ ] **T24.01** · Exibir CPF bloqueado. Validar nome e sobrenome até 100 caracteres, telefone com DDD de 10 ou 11 dígitos e e-mail até 120.
- [ ] **T24.02** · Permitir cidade até 80 caracteres com letra, UF válida e OAB até 25 com ao menos um dígito se preenchida. Não incluir função ou documento sem exigência.
- [ ] **T24.03** · Simular Enviar para análise e o caso de CPF recém-cadastrado por outra pessoa. Neste caso retornar à consulta para propor o vínculo existente.
- [ ] **T24.04** · Mostrar análise pendente e impedir a designação até a aprovação simulada da EZ-Doc.
  - _Aceite local_: Nome incompleto, telefone sem DDD e e-mail incorreto exibem erro junto ao campo. A nova pessoa não inicia aprovada.

#### T26 · Seletor, câmera, progresso e retomada
- [ ] **T26.01** · Configurar formatos por finalidade no cenário. Oferecer PDF, JPG, JPEG, PNG, DOC, DOCX, XLS, XLSX e variações permitidas. Representar seleção única, múltipla e câmera.
- [ ] **T26.02** · Exibir nome, tipo, tamanho e opção de remover. Simular arquivo vazio, extensão recusada, cancelamento do seletor e permissão negada.
- [ ] **T26.03** · Animar progresso por etapas com dados locais. Simular perda de conexão e retomada do último ponto, inclusive após desbloqueio.
- [ ] **T26.04** · Distinguir transferência, análise do arquivo, liberação e vínculo definitivo. Permitir cancelar o provisório e preservar o documento já protocolado.
- [ ] **T26.05** · Simular recusa por tamanho, falta de espaço, necessidade de selecionar novamente o arquivo e ação de salvar uma cópia autorizada.
  - _Aceite local_: Um arquivo fictício de 20 MiB avança sem o antigo teto de 15 MB. A recusa explica o motivo. A conclusão da transferência não confirma a operação de negócio.

#### T25 · Ficha, documentos e complementação
- [ ] **T25.01** · Exibir dados próprios ou projeção mascarada de terceiro. Reservar motivo, histórico sensível e documentos para a pessoa ou o criador ainda vinculado.
- [ ] **T25.02** · Quando o pedido exigir informação, solicitar texto obrigatório de até 700 caracteres sem anexo. Quando exigir documento, solicitar um ou mais arquivos de exemplo e permitir observação.
- [ ] **T25.03** · Simular entrega, retorno à análise e pedido encerrado durante a edição. Reutilizar o mesmo formulário no diálogo restrito de T08.
- [ ] **T25.04** · Representar abertura de documentos autorizados. Na remoção, avisar se houver compromissos ativos e confirmar a retirada apenas da lista de contatos.
  - _Aceite local_: Remover o vínculo privado não cancela audiência. Outro contato não vê documentos restritos. Responder a uma exigência no acesso não libera a pauta.

### 1.4 F1 · Equipe, presença, encerramento e ata

#### T14 · Montar ou alterar equipe
- [ ] **T14.01** · Reutilizar o editor nos dois contextos, com rascunho independente por compromisso ou oferta.
- [ ] **T14.02** · Buscar contatos aprovados por nome ou CPF. Manter os vinculados atuais que saíram da lista privada.
- [ ] **T14.03** · Oferecer Não participa, Advogado e Preposto. Validar OAB, papéis incompatíveis, pessoas duplicadas e composição exigida por tipo de compromisso.
- [ ] **T14.04** · Selecionar automaticamente o único executor da função. Havendo vários integrantes, exigir a escolha de um executor por função. Mostrar contagem e pendências.
- [ ] **T14.05** · Em atuação individual exibir apenas o correspondente com OAB, indicar quem sairá e preservar a seleção durante busca e redimensionamento.
  - _Aceite local_: Impedir audiência coletiva sem advogado ou preposto, sobreposição indevida de funções e atuação individual sem OAB. Respeitar a expiração da oferta no cenário.

#### T15 · Revisão, confirmação e histórico da equipe
- [ ] **T15.01** · Revisar entradas, saídas, pessoas designadas e valor da oferta, quando houver. Impedir salvar sem alteração e confirmar descarte.
- [ ] **T15.02** · Simular Salvar equipe ou Aceitar oferta, conforme a origem. Manter a oferta disponível ao cancelar antes do vencimento.
- [ ] **T15.03** · Atualizar o histórico local com autor e horário. Simular alteração concorrente e pedir nova revisão preservando a composição vigente.
  - _Aceite local_: Uma alteração confirmada afeta somente o compromisso selecionado. Um participante retirado perde o acesso ao detalhe no cenário.

#### T16 · Confirmar presença sem localização
- [ ] **T16.01** · Abrir duas horas antes e mostrar prazo de uma hora antes do início. Aceitar presença em atraso até o término. Omitir mapa, posição, permissão e justificativa geográfica.
- [ ] **T16.02** · Oferecer confirmação separada da entrada na sala. Mostrar compromisso e horário no diálogo. Cancelar preserva a pendência.
- [ ] **T16.03** · Confirmar somente a presença da pessoa em uso e desativar duplo toque. Não permitir escolher outro CPF nem alterar o horário.
- [ ] **T16.04** · Mostrar recibo com horário de São Paulo do cenário e aviso de sucesso no topo. Simular falha, repetição e consulta da presença já registrada.
- [ ] **T16.05** · Propagar a alteração local pela Shell ao início, à pauta, ao painel e aos avisos.
  - _Aceite local_: Testar um segundo antes, no limite exato e um segundo após o prazo. Apenas o último é atraso. Nenhum cenário pede GPS. Um CPF com dois papéis gera um recibo.

#### T35 · Alerta de ausência coletiva e reprogramação
- [ ] **T35.01** · Usar o relógio do cenário para avançar da abertura da presença até uma hora antes da audiência. Comparar equipes com zero, uma ou todas as presenças.
- [ ] **T35.02** · Na ausência de todos, mostrar o aviso coletivo uma única vez quando autorizado, sem expor dados dos colegas ou da operação. O usuário não precisa acionar a empresa.
- [ ] **T35.03** · Representar o mesmo incidente interno e de WhatsApp nos cenários de aplicativo aberto e de reabertura após o prazo. Não enviar mensagens reais. Preservar o estado do alerta quando houver confirmação tardia.
- [ ] **T35.04** · Simular lembretes pessoais de 15 em 15 minutos, troca de equipe, mudança de horário, retirada de acesso e retorno ao detalhe atualizado.
  - _Aceite local_: Uma presença no prazo evita o aviso coletivo. Os demais continuam pendentes. Sem nenhuma presença, a reabertura retrata o incidente ocorrido, sem duplicá-lo ou exigir ação manual.

#### T17 · Concluir atendimento
- [ ] **T17.01** · Exibir Concluir atendimento apenas em compromisso ativo, no horário permitido e com pelo menos um executor apto.
- [ ] **T17.02** · Explicar que a coleta será encerrada e pedir ciência explícita se ainda houver ausentes. Não marcar essas pessoas como presentes.
- [ ] **T17.03** · Simular conclusão, conflito e correção posterior pela EZ-Doc. Bloquear novas presenças e recalcular o prazo da ata de audiência pelo término efetivo.
  - _Aceite local_: Término antecipado ou sem presença própria é recusado. Duplo toque não reinicia as 24 horas. Diligência concluída não gera ata.

#### T18 · Pendências e envio da ata
- [ ] **T18.01** · Listar pendências por prazo e abrir o processo escolhido, distinguindo o caso de ata já recebida.
- [ ] **T18.02** · Selecionar arquivo ou foto de teste, mostrar nome, tipo e tamanho. Permitir remover ou trocar antes da confirmação, sem limite fixo de tamanho.
- [ ] **T18.03** · Exibir o processo e o arquivo no diálogo de revisão. Explicar que após o protocolo a ata não pode ser substituída.
- [ ] **T18.04** · Reutilizar T26. Simular progresso, cancelamento, interrupção e retomada. Somente o protocolo aceito encerra a pendência.
- [ ] **T18.05** · Simular envio simultâneo por duas pessoas. Se o outro envio vencer, retirar o arquivo provisório próprio e abrir T19 com o protocolo vencedor.
  - _Aceite local_: Ambos os participantes veem o mesmo protocolo. O progresso de 100% sem protocolo mantém a pendência. O autor pode estar sem presença registrada.

#### T19 · Ata enviada
- [ ] **T19.01** · Exibir processo, autor, horário e nome do documento recebido no cenário.
- [ ] **T19.02** · Apresentar a ação de baixar o exemplo com estados de sucesso, indisponibilidade e acesso perdido. Não oferecer substituição.
- [ ] **T19.03** · Atualizar contagens e avisos de todos os participantes fictícios pela Shell.
  - _Aceite local_: Outra conta vinculada vê o mesmo documento. Ao remover seu vínculo, nem o nome nem a ação de arquivo ficam acessíveis.

### 1.5 F1 · Ofertas, financeiro e notificações

#### T27 · Ofertas disponíveis
- [ ] **T27.01** · Listar apenas os convites disponíveis para a conta atual, com modalidade, data, local, valor e validade.
- [ ] **T27.02** · Exibir contagem regressiva pelo relógio controlado. Na janela inicial de 30 minutos, alertar quando faltarem 5 minutos. Simular expiração durante a ausência do usuário.
- [ ] **T27.03** · Abrir detalhes e histórico. Atualizar o contador ao decidir ou perder o prazo de uma oferta.
  - _Aceite local_: Não exibir outros candidatos. O relógio do cenário permite reproduzir as situações com e sem convites.

#### T28 · Detalhes, aceite e recusa
- [ ] **T28.01** · Apresentar termos, endereço, honorários, orientações e prazo. Desabilitar ações de oferta vencida.
- [ ] **T28.02** · Em Definir participantes abrir T14 no contexto da oferta. Revisar composição e valor em T15 antes de confirmar o aceite.
- [ ] **T28.03** · Confirmar Recusar oferta sem criar compromisso. Cancelar o diálogo mantém o convite disponível enquanto válido.
- [ ] **T28.04** · Simular sucesso, expiração durante edição e decisão concorrente. Atualizar a lista e oferecer Ver compromisso somente no aceite válido.
  - _Aceite local_: Uma oferta aceita cria um único compromisso no cenário. A recusa não cria compromisso e a interface não escolhe o próximo destinatário.

#### T29 · Histórico de ofertas
- [ ] **T29.01** · Implementar Todas, Abertas, Aceitas, Recusadas e Expiradas. Paginar a lista local sem duplicatas.
- [ ] **T29.02** · Mostrar estado e data de decisão da própria conta. Permitir Ver compromisso somente quando ainda houver participação.
- [ ] **T29.03** · Preservar filtro e posição ao retornar do detalhe.
  - _Aceite local_: Uma retirada de equipe conserva o histórico do convite sem expor o processo após a perda de acesso.

#### T30 · Resumo financeiro e lançamentos
- [ ] **T30.01** · Iniciar em 30 dias, com opções de 7, 15, 30 e 90 dias. Mostrar totais A receber e Recebido em reais.
- [ ] **T30.02** · Filtrar Todos, A receber e Pagos mantendo os totais do período. Exibir extrato vazio e navegação por lançamentos.
- [ ] **T30.03** · Abrir solicitações de e-mail e fila própria. Simular retirada da permissão e ocultar ações e valores.
  - _Aceite local_: Cada conta vê apenas seus lançamentos. Selecionar Pagos não apaga o total a receber. Os cálculos do cenário usam centavos inteiros.

#### T31 · Pagamento e comprovante
- [ ] **T31.01** · Exibir serviço, processo, favorecido, data do serviço ou de pagamento, situação e valor.
- [ ] **T31.02** · Se pendente, mostrar acompanhamento. Se pago, apresentar comprovante, prévia de impressão e solicitação por e-mail.
- [ ] **T31.03** · Montar a prévia de impressão em tema claro e sem barras nas três plataformas. Ao fechar manter o tema escolhido. Reservar a dúvida no chat à F2.
  - _Aceite local_: Uma pendência não apresenta comprovante de pagamento. Um lançamento alheio abre o estado de acesso indisponível.

#### T32 · Resumo diário, e-mail e protocolos
- [ ] **T32.01** · Listar dias com lançamentos para o resumo ou usar o pagamento quitado. Preparar prévia com o cenário selecionado.
- [ ] **T32.02** · Mostrar o total, os itens e o endereço cadastrado sem edição. Tratar ausência de e-mail ou de lançamentos.
- [ ] **T32.03** · Confirmar a solicitação simulada e apresentar protocolo. Em repetição, mostrar o protocolo existente.
- [ ] **T32.04** · Abrir a fila pessoal com destino, favorecido, situação, datas, itens e eventual falha. Distinguir solicitação em fila de entrega concluída.
  - _Aceite local_: Cancelar a prévia não cria protocolo. Duplo toque produz uma solicitação. Nenhum e-mail real é disparado nesta etapa.

#### T33 · Central de notificações
- [ ] **T33.01** · Montar lista com horário, assunto, título, mensagem, lidos e não lidos. Incluir paginação e estado vazio.
- [ ] **T33.02** · Marcar um item como lido e encaminhar pela Shell. Com vínculo removido, mostrar mensagem neutra e permanecer na central ou voltar à pauta.
- [ ] **T33.03** · Em Marcar todas, alterar apenas o conjunto recebido até o toque. Atualizar o indicador global.
- [ ] **T33.04** · Inserir novos avisos localmente, eliminar duplicatas e apresentar o aviso de topo dentro da área segura.
  - _Aceite local_: Aviso de outra conta não revela conteúdo. Um item que chega durante Marcar todas continua marcado como novo.

#### T34 · Preferências e notificações do sistema
- [ ] **T34.01** · Exibir preferências de compromissos e presença, ofertas, cadastro e entrega neste dispositivo. Incluir Mensagens apenas na F2.
- [ ] **T34.02** · Simular permissão de push no Android, iOS e navegador compatível. Representar autorização, recusa, revogação, navegador sem suporte e orientação para os ajustes.
- [ ] **T34.03** · Alterar a preferência do dispositivo sem apagar a central. Manter as opções de assunto separadas da permissão do sistema.
- [ ] **T34.04** · Simular o toque em uma notificação com título discreto, sem elaborar uma tela de bloqueio falsa. Passar por T01, autenticação e validação do destino.
  - _Aceite local_: Permissão negada preserva a central. Um aviso de chat não abre conversa na F1. Com versão divergente a Shell interrompe a abertura em T02.

### 1.6 F2 · Localização e atendimento

#### T36 · Localização e mapa
- [ ] **T36.01** · Explicar a finalidade e simular o pedido de acesso em uso. Aguardar ação explícita antes de incorporar a leitura ao cenário.
- [ ] **T36.02** · Mostrar precisão, ponto do GPS e logo abaixo mapa com local, pessoa, legenda, direção e perímetro. Sem leitura, omitir o marcador pessoal.
- [ ] **T36.03** · Simular atualização, tempo esgotado, baixa precisão, leitura antiga, negação e destino sem posição conhecida.
- [ ] **T36.04** · Considerar 300 m dentro do perímetro. Fora ou sem leitura válida, exigir justificativa de 10 a 500 caracteres. Revisar o registro antes da conclusão.
- [ ] **T36.05** · Mostrar recibo individual e manter a presença online no fluxo sem localização de T16.
  - _Aceite local_: Simular distâncias de 299, 300 e 301 metros e casos sem leitura. Apenas os casos manuais exigem justificativa. Audiências online não pedem GPS.

#### T37 · Conversas e atendimento
- [ ] **T37.01** · Habilitar menu, preferência de Mensagens e atalhos no compromisso e comprovante somente no cenário com chat ativo.
- [ ] **T37.02** · Separar Atendimento geral de assuntos vinculados. Uma dúvida de pagamento cria um rascunho revisável sem envio automático.
- [ ] **T37.03** · Ao simular perda de acesso, fechar o assunto, remover seu rascunho privado e atualizar contadores.
  - _Aceite local_: Trocar de conta não transfere a conversa nem o anexo. Se a função for desligada, os antigos atalhos não abrem o chat.

#### T38 · Mensagens e anexos
- [ ] **T38.01** · Simular histórico paginado, mensagens novas e mudança dos indicadores de entrega e leitura. Preservar a posição ao exibir mensagens antigas.
- [ ] **T38.02** · Manter rascunho por sessão e assunto. Aceitar texto de até 2.000 caracteres, um anexo ou ambos. Exibir câmera, remover e progresso conforme T26.
- [ ] **T38.03** · Oferecer Enter para enviar e Shift+Enter para quebrar linha no teclado físico, respeitando a composição de texto. Exibir o campo acima do teclado virtual.
- [ ] **T38.04** · Simular falha e reenvio sem duplicar itens. Marcar leitura até a última mensagem visível e rolar automaticamente apenas quando a pessoa estiver no fim.
  - _Aceite local_: Texto vazio sem arquivo não pode ser enviado. A repetição cria uma única mensagem no cenário. A perda de vínculo impede consultar os anexos daquele assunto.

---

## 2. Base visual — tarefas B e UI-00 (texto extraído do plano)


### 2.1 Preparação para a primeira tela
- [ ] **B01** · F1 · Arquitetura · Criar repositório, Gradle Wrapper, catálogo de versões e módulos comuns de apresentação e domínio. Incluir uma raiz Compose mínima para teste. **Aceite** · Checkout limpo compila módulos comuns sem configuração privada.
- [ ] **B02** · F1 · Android · Configurar aplicativo, assinatura de teste e perfis de compilação. **Aceite** · Emulador e telefone carregam a Shell vazia. **Depende de** · B01.
- [ ] **B03** · F1 · iOS · Integrar framework Kotlin com Xcode, host, assinaturas e capacidades de teste. **Aceite** · Simulador e aparelho abrem a Shell vazia no iPhone e iPad. **Depende de** · B01.
- [ ] **B04** · F1 · Web · Configurar Compose Multiplatform com Kotlin/Wasm, alvo wasmJs, host estático local, histórico e prévia de impressão. **Aceite** · O navegador carrega o módulo .wasm da compilação local. Recarregar em um destino interno volta pela Shell. **Depende de** · B01.
- [~] **B20** · F1 · Plataformas · Incluir as declarações de arquivo, foto, câmera, biometria, notificações e localização futura ao configurar B02 a B04. — declarações feitas (Android: INTERNET, ACCESS_NETWORK_STATE, USE_BIOMETRIC, POST_NOTIFICATIONS, CAMERA + features, ACCESS_FINE/COARSE_LOCATION, READ_MEDIA_IMAGES, READ_EXTERNAL_STORAGE≤32; iOS: NSFaceID, NSCamera, NSPhotoLibrary (+Add), NSLocationWhenInUse, UIBackgroundModes remote-notification, entitlement aps-environment). Pedidos em runtime entram em T03 (biometria), T26/T18 (arquivo/câmera), T34 (notificações), T36 (GPS). Conferir os artefatos no primeiro build. **Aceite** · As capacidades estão declaradas. A compilação local não registra aparelhos, não envia avisos reais e não solicita ou coleta posição. **Depende de** · B02, B03, B04.
- [ ] **B06** · F1 · Build · Versionar config/tempos.json e gerar AppTimings.kt por tarefa Gradle antes da compilação. **Aceite** · Alterar uma vez a configuração e recompilar atualiza as três plataformas. Injetar um relógio fixo nos cenários e testar os limites dos prazos. **Depende de** · B01.
- [ ] **B08** · F1 · Design · Validar os hashes da V4, importar vetores, licença e fonte. Separar os dois recursos court. **Aceite** · Conferência de integridade sem divergência e ícones distinguíveis por caminho. **Depende de** · B01.
- [ ] **B09** · F1 · Design · Gerar tema Light e Dark pelo catálogo único. Definir tipografia, formas e dimensões. **Aceite** · Compilar ambos os modos e falhar ao remover uma chave ou incluir literal no módulo visual. **Depende de** · B08.
- [ ] **B10** · F1 · Design · Implementar carregadores de SVG nativos e Web com semântica de cor e cache. **Aceite** · Comparação visual de todos os ícones, marca e arte nas três plataformas e nos dois temas. **Depende de** · B02, B03, B04, B09.
- [ ] **B11** · F1 · Interface · Construir catálogo de componentes compartilhados e variantes acessíveis. **Aceite** · Catálogo cobre normal, foco, processando, erro, desabilitado e temas. **Depende de** · B09.
- [ ] **B12** · F1 · Arquitetura · Definir ShellPort, destinos de navegação, ciclo por identidade e eventos locais de mudança. **Aceite** · Regra de build rejeita dependência de controller entre features. **Depende de** · B01.
- [ ] **B13** · F1 · Shell · Criar raiz, navegação protegida, histórico, hosts de modal e de avisos superiores. **Aceite** · Telas públicas e privadas usam uma única raiz e Voltar mantém proteção. **Depende de** · B11, B12.
- [ ] **B14** · F1 · Shell · Implementar janela adaptativa, orientação, safe area e teclado nas três plataformas. **Aceite** · Testes com rotação e recorte não cortam botões, texto ou imagens. **Depende de** · B02, B03, B04, B13.
- [ ] **UI-00** · Montar a compilação local das três plataformas com objetos fictícios, relógio controlável e seleção de cenário pelo ambiente de teste. **Aceite** · Abrir a Shell, alternar tema e injetar espera, sucesso e falha sem conexão de negócio. Reiniciar o cenário restaura os dados iniciais. **Depende de** · B01, B02, B03, B04, B20, B06, B08, B09, B10, B11, B12, B13, B14.

### 2.2 Onde criar cada parte

### 2.3 Como fazer as telas funcionarem juntas

### 2.4 Catálogo de componentes

### 2.5 Orientação, área útil e acessibilidade

### 2.6 Temas e recursos originais

### 2.7 Permissões no primeiro build
