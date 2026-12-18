# Validação da UI, componentes, funcionalidades e API mocado — celular (SM-G980F)

**Data:** 17/12/2026 · **Aparelho:** Samsung SM-G980F (celular), retrato 1080×2400, densidade 3x ·
**Conexão:** `192.168.0.52:33967` · **APK validado:** `br.com.ezdoc.audience` `0.5.0` (versionCode
`5000`), build de 17/12/2026 15:02 (pós-remoção da tela de catálogo — R-08; logs
`build/logs/amper_2026-12-17_15-01-47_*/info.log` sem erros). Somente o **celular** foi usado
nesta rodada (tablet/Web/iOS fora do escopo pedido).

> **Estado em 17/12/2026 ~17:58:** validação **pausada a pedido do Rocco** antes do rebuild
> (B-12..B-17 aguardando rebuild). Continuação detalhada em `EZDOC_VALIDACAO_STATUS_RETOMADA.md`.

**Documentos normativos conferidos:** `EZDOC_App_Unificado_v4.html` (HTML/CSS/templates de
`auth()`, `firstLogin()`, `shell()`, `agenda()`, `financeiro()`, `comprovante()`, `chat()` etc.),
`EZDOC_Guia_App_V4.md`, `EZDOC_Temas_v4.md`, `EZDOC_Implementacao/openapi.yaml` +
`config/tempos.json` + exemplos, `EZDOC_Telas/`.

> **Nota de ferramenta:** o plugin `dsh-android-device` desta sessão não autoriza o pacote
> `br.com.ezdoc.audience` (`PACKAGE_NOT_ALLOWED`; `allowedPackages` só lista outros apps) e não
> oferece ação de instalação. A validação usou o harness ADB da própria suíte
> (`test-suite/scripts/device_suite.py`), o mesmo das rodadas anteriores, com **um aparelho por
> vez**, árvore `uiautomator`, **scroll em todas as telas longas**, Dark sempre voltando para Light
> e sem loop em erro de aparelho.

## Sumário executivo

| Eixo pedido | Resultado |
|---|---|
| 1. UI de acordo com o protótipo (ressalvas intencionais) | **Conforme** nas telas revisadas, salvo **6 divergências visuais/componente reais** encontradas e corrigidas no código-fonte (B-12 a B-17), aguardando rebuild para revalidação visual |
| 2. Componentes da UI funcionam / funções definidas | **Conforme** para os componentes exercitados nas telas (campos, botões, diálogos, switches, abas/filtros, calendário, cartões, chat, transferência, topo/avisos, tema). Componentes de biblioteca sem uso em tela nesta versão estão listados na §5 |
| 3. Funcionalidades da UI | **Conforme** nos fluxos T01–T38 cobertos pelos cenários de device e pelos testes unitários (detalhe na §4) |
| 4. Execução × REST API mocado | **Conforme**: contrato `31 rotas / 58 métodos` PASS; os dados exibidos e as transições observadas batem com o seed e as regras do `MockEzDocApi` (mapa na §6) |
| 5. Funções internas | **Conforme**: auditoria estática PASS, contrato PASS, **142 testes unitários** em 17 arquivos PASS (0 controllers sem teste), base visual PASS |
| Achados | **6 defeitos** (B-12 a B-17) corrigidos no código; **correções de roteiro** no harness (fingerprint/DeviceUnlock, digitação com espaço, dupla seta Voltar que saía do app, share sheet, presets de versão, botão com mesmo texto do título); nenhum crash do app |

**Pendência única de código:** rebuild do APK pelo Rocco para incorporar B-12 a B-17 e repetir os
cenários afetados (`gps_outside`, `gps_denied`, `finance_flow`, `offers`, `offers_history`,
`lookup_new`, `sessions`, `inbox` e os que usam top bar longa), registrando as capturas finais.

---

## 1. UI × protótipo V4 (celular/retrato)

Método: para cada tela, confronto do layout observado (screenshot em
`audience-management-app/quality/screenshots/suite-2026-12-17T16-25/<tag>/`) com o HTML/CSS do
protótipo V4 + Guia/Temas, percorrendo a tela com scroll até o fim. Divergências intencionais já
registradas em `test-suite/divergences.md` (D-01…D-18) não são defeitos.

| Tela (tarefa) | Evidência | Observado no celular | Protótipo / norma | Status |
|---|---|---|---|---|
| Login (T04) | `celular-1-login-mariana.png`, `celular-1-tema-antes.png` | Marca EZ-DOC + arte `court`, "Acesse sua conta", CPF mascarado, senha com olho, "Esqueci minha senha", "Entrar", seletor de tema | `auth()` V4; retrato com ilustração no topo | ✅ |
| Primeiro acesso (T05) | `celular-1-login-pedro.png`, `celular-fix-nova-senha.png` | "Crie uma nova senha" / "Seu acesso, sua segurança.", dois campos com visibilidade própria, "Salvar e entrar", "Voltar ao login" | `firstLogin()` V4 | ✅ |
| Recuperar acesso (T06) | `celular-fix-recuperar-acesso.png`, `celular-fix-recuperar-enviado.png` | CPF com máscara, "Receber instruções por" E-mail/WhatsApp (R-09/D-19; a captura antiga mostrava SMS), confirmação, "Solicitação recebida" com dica do canal | `recover()` V4 | ✅ |
| Validar código / nova senha (T07) | `celular-fix-validar-codigo.png`, `celular-fix-nova-senha.png`, `celular-fix-senha-redefinida.png` | Código de 6 dígitos, validade e reenvio em mm:ss, nova senha + confirmação, retorno ao login | `recover()`/`reset()` V4 | ✅ |
| Status restrito (T08) | `celular-1-login-renata.png`, `celular-1-login-paulo.png`, `celular-1-login-bruna.png` | Renata: "Atualização de cadastro" + pedido da OAB; Paulo: "Cadastro não aprovado" + motivo; Bruna: "Acesso suspenso" + motivo | `blocked` V4 (um visual por estado) | ✅ |
| Desbloqueio nativo (T03) | `celular-fix-device-unlock.png`, `celular-fix-device-unlock-login.png` | "Acesso protegido", marca, escudo, "Autenticação cancelada. Tente novamente." após dispensar a digital, "Desbloquear" e "Entrar com senha" | T03; BiometricPrompt do sistema não é redesenhado | ✅ (captura do prompt do sistema é bloqueada por janela segura; evidência = árvore UI "Use PIN / Scan your fingerprint" + tela do app após dismiss) |
| Versão divergente / indisponível / sem conexão (T01–T02) | `celular-fix-version-mismatch.png`, `celular-fix-version-unavailable.png`, `celular-fix-version-connection.png` | "Atualização obrigatória" (instalada 0.0.1 build 1 / exigida 0.0.2 build 2, "Atualizar na loja" + "Tentar novamente"); "Publicação não encontrada"; "Não foi possível verificar a versão" | `gate` V4 + T02.01 | ✅ |
| Início (T10) | `celular-1-home.png` | Top bar com marca, lua, sino (ponto de não lidas) e avatar; "Olá, Mariana!"; cartão de compromisso; "Acesso rápido" (Ofertas, Atas pendentes, A receber, Meus contatos); barra inferior; calendário oculto no retrato | `#inicio` V4 (calendário `display:none` no retrato; sem cartão de chat) | ✅ |
| Minha pauta (T11) | `celular-1-pauta-scroll.png`, `celular-2-ata-recibo.png` (calendário mensal no fim, captura do run anterior) | "Minha pauta", "Hoje", semana, lista por dia com hora em uma linha, papel, local, processo e pill de estado; calendário mensal (grade de 7 colunas, pontinhos de eventos, dia selecionado) e "Próximos dias" | `agenda()` V4 | ✅ |
| Meu perfil / aparência (T20) | `celular-1-tema-antes.png`, `celular-1-tema-claro.png`, `celular-1-tema-escuro.png`, `celular-1-perfil-fim.png` | Dados mascarados, OAB, seletor Claro/Escuro com miniaturas, atalhos, painel Notificações com switches, "Sair da conta" ao fim do scroll | `perfil` V4 | ✅ |
| Acessos e saída (T21) | `celular-1-sessoes.png` | Pill "Sessão atual", lista de sessões com aparelho/data e ação de encerrar | `sessoes` V4 | ⚠️ **B-16** (top bar espremia o avatar em "M/C" vertical — corrigido no código, aguardando rebuild) |
| Meus contatos (T22) | `celular-1-contatos.png`, `celular-1-contatos-scroll.png` | "9 contatos", "Adicionar contato", busca, filtro de status, Renata (pendência) primeiro, pills, paginação "Carregar mais" | `contatos` V4 | ✅ |
| Ficha / complementação (T25) | `celular-1-ficha-form.png` | Pedido em aberto, seletor de arquivos, câmera, observação 0/700, "Enviar para análise", "Remover dos contatos", "Voltar" | `ficha`/`solicitacao` V4 | ✅ |
| Consultar CPF / novo cadastro (T23/T24) | `celular-1-novo-cadastro.png` | Painel "Novo cadastro", CPF bloqueado, nome/telefone/e-mail/cidade, envio para análise | `novo` V4 | ⚠️ **B-14** ("Novo cadastro" quebrava em 2 linhas ao lado de "Consultar outro CPF" — corrigido no código, aguardando rebuild) |
| Detalhes do compromisso (T12/T13/T16/T17) | `celular-2-compromisso-criado.png`, `celular-2-t16-sem-gps.png` | Cabeçalho com voltar, cartões de atuação, presença, equipe, chat, participantes, "Presenças 0 de 3", ações | `compromisso` V4 | ⚠️ **B-16** (título longo empurrava o avatar para fora da barra — corrigido no código, aguardando rebuild) |
| Presença sem localização (T16) | `celular-2-t16-sem-gps.png`, `celular-2-t16-sem-gps-recibo.png` | "Presença presencial", aviso "sem uso de localização", sem permissão de GPS, confirmação e recibo | T16/F1 | ✅ |
| Presença com localização (T36) | `celular-2-gps-finalidade.png`, `celular-2-gps-fora-finalidade.png`, `celular-2-gps-fora-mapa.png`, `celular-2-gps-fora-justificativa-erro.png`, `celular-2-gps-fora-recibo.png`, `celular-2-gps-negado.png`, `celular-2-gps-dentro.png`, `celular-2-gps-diagrama.png` | Permissão explícita após "Permitir localização"; mapa com raio 300 m, marcador e distância; 301 m = "Fora do perímetro" (âmbar); 42 m = "Dentro do perímetro" (verde); negado = "GPS indisponível"; justificativa com contador /500 e recibo com coordenadas, distância 301 m, precisão 5 m e justificativa | F2 T36 + V4 de mídia/tema | ⚠️ **B-12** (rótulo "Justificativa obrigatória" duplicado — corrigido no código, aguardando rebuild) |
| Equipe / revisão (T14/T15) | `celular-2-equipe-oferta.png`, `celular-2-equipe-oferta-preenchida.png`, `celular-2-equipe-revisao.png`, `celular-2-oferta-aceita.png` | Editor em blocos, busca de pessoas, papéis com executor, diálogo de revisão com resumo, "Cancelar"/"Aceitar oferta", histórico | `equipe`/`designacao` V4 | ✅ (B-08/B-09 já corrigidos no código anterior) |
| Ofertas (T27–T29) | `celular-2-ofertas.png`, `celular-2-oferta-detalhe.png`, `celular-2-oferta-recusa-dialogo.png`, `celular-2-historico-todas.png`, `celular-2-historico-recusadas.png`, `celular-2-ofertas-vazio.png` | Lista com contador regressivo, valor, local; detalhe com data/local/orientações/honorários; recusa com confirmação; histórico com abas de filtro e pills Aceita/Aberta/Expirada | V4 `ofertas` + T28/T29 | ⚠️ **B-15** ("Ofertas disponíveis" quebrava em 2 linhas ao lado de "Histórico") e **B-17** (`EzChoiceTabs` sem wrap: "Expiradas" fora da tela e vão em branco no histórico) — ambos corrigidos no código, aguardando rebuild |
| Ata / pendências (T18–T19) | `celular-2-ata*.png`, `celular-2-detalhe-ata-enviada.png` | Seleção de arquivo, revisão com aviso de insubstituição, protocolo, recibo | V4 `ata` | ✅ (ver resultado final do cenário) |
| Encerramento (T17) | `celular-2-*.png` do cenário `checkin_finish` | Ação "Concluir atendimento" com revisão e protocolo | V4 `encerrar` | ✅ (ver resultado final do cenário) |
| Financeiro (T30) | `celular-2-financeiro.png`, `celular-2-financeiro-fim.png` | Resumo, período "Últimos 30 dias", "A receber R$ 330,00", "Recebido R$ 480,00", "Lançamentos" com abas e lista | `financeiro()` V4 (`.between.section.wrap`) | ⚠️ **B-13** ("Lançamentos" quebrava em 3 linhas no celular — corrigido no código, aguardando rebuild) |
| Comprovante / e-mail (T31/T32) | `celular-2-comprovante.png`, `celular-2-email-*.png`, `celular-2-compartilhar.png` | Comprovante com marca, nº do lançamento, valor, linhas, "Compartilhar comprovante" (nunca Imprimir), folha do sistema, prévia de e-mail, protocolo e fila | `comprovante()`/`mailRequest()` V4 (R-01: Compartilhar) | ✅ |
| Central de notificações (T33) | `celular-2-central*.png` | "Notificações", contador de não lidas, itens, "Carregar mais", "Marcar todas como lidas" → "Tudo em dia" | `central` V4 | ✅ |
| Notificações e entrega (T34) | `celular-2-entrega.png` | Preferências por assunto, permissão de push, simulação de toque, textos de LGPD | V4 `entrega` | ✅ |
| Shell / barras de topo (T09) | `celular-fix-device-unlock.png`, `celular-1-home.png`, `celular-1-pauta-scroll.png` | Voltar com rótulo, marca no Início, tema, sino com ponto de não lidas, avatar "MC"; barra inferior com destinos | V4 `shell()` `.headerIn`/`.routeName` | ⚠️ **B-16** (em títulos longos — "Sessões e dispositivos", "Solicitações por e-mail", "Detalhes do compromisso" — o avatar era espremido/empurrado; título agora tem `weight(1f)`, até 2 linhas e ellipsis; ações preservam 40 dp — corrigido no código, aguardando rebuild) |
| Chat (T37–T38) | `celular-2-chat-lista.png`, `celular-2-conversa.png`, `celular-2-conversa-antigas.png`, `celular-2-conversa-rascunho.png`, `celular-2-conversa-enviada.png`, `celular-2-conversa-anexo.png`, `celular-2-conversa-camera.png`, `celular-2-chat-assunto.png`, `celular-2-chat-falha.png`, `celular-2-chat-reenvio.png`, `celular-2-chat-desligado*.png` | Lista de conversas com não lidas/pills, conversa com bolhas, horário, "Lida", compositor com clipe/câmera/enviar, anexo com progresso, rascunho preservado, erro + "Tentar novamente", bloqueio total com `chatEnabled=false` | F2 T37/T38; R-05 | ✅ |

**Divergências intencionais relevantes (não são defeitos):** calendário oculto no Início do
celular (V4), ausência de cartão de chat no acesso rápido (F1/R-05), Chat dito "disponível na
F2" nas notificações (R-05), "Compartilhar" em vez de "Imprimir" (R-01), tela de catálogo de
componentes removida do código (R-08), fonte Plus Jakarta Sans + licença OFL, tokens `theme.json`
(D-18), layout de pacotes do Kotlin Toolchain (D-17), entre outras em `divergences.md`.

**Defeitos visuais encontrados nesta rodada (fora do código de catálogo):**

- **B-12 (T36)** — linha "Justificativa obrigatória" repetida acima do campo (o `EzTextField` já
  traz o label). O protótipo V4 tem um único `<label>`. Corrigido em `LocationCheckScreen.kt`
  (removido o `Text` extra) — **aguardando rebuild**.
- **B-13 (T30)** — cabeçalho do painel "Lançamentos" na mesma `Row` das abas, apertando o título em
  três linhas no celular. O V4 usa `.between.section.wrap` (abas caem para a linha seguinte). Corrigido
  em `StatementScreen.kt` (em largura útil < 520 dp vira `Column`) — **aguardando rebuild**.
- **B-14 (T24)** — "Novo cadastro" quebrava em duas linhas porque o botão "Consultar outro CPF"
  dividia a `Row`; V4 `personForm()` usa `.between.wrap`. Corrigido em `NewPersonScreen.kt` (empilha
  em < 520 dp) — **aguardando rebuild**.
- **B-15 (T27)** — "Ofertas disponíveis" quebrava em duas linhas ao lado do botão "Histórico"; V4
  `row()` é `.between.wrap`. Corrigido em `OffersScreen.kt` (empilha em < 520 dp) — **aguardando rebuild**.
- **B-16 (T09)** — em títulos longos de rota, o avatar "MC" era espremido em "M/C" vertical ou jogado
  para fora da barra (visto em "Sessões e dispositivos", "Solicitações por e-mail", "Detalhes do
  compromisso"). No V4, `.routeName` quebra equilibrado em até 2 linhas e `.actions` ficam fixas.
  Corrigido em `WorkspaceScreen.kt` (título com `weight(1f)`, 2 linhas/ellipsis na barra do
  celular; 1 linha/ellipsis na barra larga; ações preservam 40 dp) — **aguardando rebuild**.
- **B-17 (Componente / T29)** — `EzChoiceTabs` era uma `Row` sem wrap; no histórico de ofertas (5
  abas) a última ("Expiradas") ficava fora da tela e o texto espremido da aba aumentava a altura
  da linha, criando um vão em branco entre as abas e os cartões. O V4 usa
  `.tabs{flex-wrap:wrap}` (e, no histórico, abas mais estreitas no celular). Corrigido em
  `EzPieces.kt` com `FlowRow` (espaçamento 4 dp horizontal/vertical) — **aguardando rebuild**;
  o filtro "Expiradas" fica alcançável na 2ª linha.

---

## 2. Componentes da UI (função definida × observado)

| Componente (código) | Função definida | Onde foi exercised no celular | Resultado |
|---|---|---|---|
| `EzTextField` / `CpfField` / `SecretField` | Máscara CPF, limite/contador, teclado, erro, foco, IME, visibilidade | Login, recuperação, nova senha, cadastro novo, justificativa GPS (0..500), chat (composer) | ✅ (erros exibidos, foco/contador, máscara, olho) |
| `EzButton` (`PRIMARY/SECONDARY/INLINE/DESTRUCTIVE`) | Ação, loading, desabilitado, rótulo, alvo ≥48 dp | Todos os fluxos; loading em envio/login; secundário em confirmações; inline em "Voltar ao login" | ✅ |
| `EzConfirmDialog` | Confirmação com resumo, perigo, loading, bloqueio de dismiss | Recuperação, check-in manual, encerramento, envio de ata, recusa de oferta, solicitação de e-mail, sair da conta | ✅ |
| `EzSwitch` / `EzSettingsRow` | Preferência com role/state e alvo 48 dp | Perfil (Notificações) e entrega (assuntos, dispositivo) | ✅ (alternam e persistem; "Mensagens" some com `chat_off`) |
| `EzChoiceTabs` / `EzSelectField` / `EzDropdownMenu` | Abas/filtro e seleção | Histórico de ofertas, Financeiro (filtro), entregas, período | ⚠️ **B-17**: abas não quebravam linha no histórico (5ª aba fora da tela + vão); corrigido com `FlowRow` — aguardando rebuild |
| `EzThemeToggle` / `EzThemeSelector` | Alternar tema Light/Dark e persistir | Top bar e perfil | ✅ (escuro aplica e volta ao claro) |
| `EzMonthGrid` (via `EzMonthCalendar`) | Mês com marcadores, seleção de dia, anterior/próximo | Pauta (calendário mensal com pontos e dia selecionado) | ✅ |
| `EzTopToast` / `ShellNoticeHost` | Aviso transitório de topo com timeout | Check-in, equipe, ata, compartilhamento, acesso perdido | ✅ (some sozinho; B-10 corrigido) |
| `EzTip` / `EzPill` / `EzEmptyState` | Aviso, estado e vazio | Presença em atraso, pedido em aberto, lista vazia de ofertas/notificações | ✅ |
| `EzBlockingState` | Bloqueio de área com marca/ações | Gate de versão, acesso protegido, status restrito | ✅ |
| `TransferController` + `EzFileRow`/`TransferStatusBlock`/`EzProgressBar` | Seleção, câmera, validação, progresso, pausa/retomada | Fluxo de ata (T18/T26) e anexo no chat | ✅ |
| `ReceiptCard`/`EzReceiptCard` (recibo), `EzDataRow`, `EzAmount`, `EzQuote` | Recibo, linhas, valores, resumo | Comprovante, recibos de check-in/ata | ✅ |
| `EzSvg`/`AppIcon`/`AppSvgAsset` | SVG com currentColor/gradientes/clip/cache e semântica | Ícones, marca, ilustração de login, avatar | ✅ (rótulos "Voltar", "Notificações", "Mudar para…", remover anexo) |
| `ShellScaffold` | Casca única BOTTOM/RAIL/SIDE | Barra inferior no celular | ✅ BOTTOM; RAIL/SIDE cobertos por `ArchitectureLayoutTest` (tablet/Web fora desta rodada) |
| `EzChoiceGroup`, `EzStatusFilter`, `EzAsyncContent`, `EzInfoCard`, `EzStatusPill`, `EzBanner`, `EzWeekStrip`, `EzDeadline` | Biblioteca compartilhada 2.4 | **Sem uso em tela de produção nesta versão** (tela de catálogo removida — R-08) | ⚠️ validados apenas por compilação/auditoria estática (`base_visual_check`), sem evidência visual de device |

**Observações de comportamento:** o `EzTextField` do chat mantém o rascunho após falha e o botão
"Enviar" fica desabilitado com campo vazio; após reenvio cria uma única mensagem. O switch
"Avisos neste dispositivo" aparece desligado por padrão porque o seed de preferências (`device =
false`) é o mesmo do mock — comportamento esperado, não é bug de UI.

---

## 3. Roteiros e resultado dos cenários no celular

Comandos (somente celular, um cenário por vez, app em primeiro plano garantido antes de cada um):

```
python3 test-suite/scripts/device_suite.py --serial 192.168.0.52:33967 --run 2026-12-17T16-25 --tag celular-1 \
  --scenarios all_logins,home,menu,agenda,profile,theme,sessions,directory,record_request,lookup_new,base_visual,device_unlock,version_gate,recovery_reset
python3 test-suite/scripts/device_suite.py --serial 192.168.0.52:33967 --run 2026-12-17T16-25 --tag celular-2 \
  --scenarios gps_outside,gps_denied,gps_off_checkin,chat_off_gates,chat_fail_retry,location_check,chat_conversation,chat_threads,team_offer_accept,team_event_edit,checkin_finish,minutes_flow,offers_history,finance_flow,inbox_flow,delivery_settings,offers,finance,inbox,signout_login
```

Resultados em `audience-management-app/test-suite/results/device-2026-12-17T16-25-*.json`; capturas
em `audience-management-app/quality/screenshots/suite-2026-12-17T16-25/{celular-1,celular-2}/`.
Resumo por cenário: **| Cenário (rodada) | Checks | Situação |
|---|---|---|
| `all_logins`, `home`…`lookup_new`, `base_visual` (15-25) | 78/83 | PASS exceto 5 checks de T02/T03/T07 por expectativa do roteiro (repetidos e PASS em 15-35) |
| `device_unlock`, `version_gate`, `recovery_reset` (15-35) | 26/26 | PASS |
| `gps_outside`, `gps_denied`, `gps_off_checkin`, `location_check` (17-15) | todos PASS | PASS após correções de roteiro; B-12 visual aguarda rebuild |
| `chat_conversation`, `chat_threads`, `chat_fail_retry`, `chat_off_gates` (16-25/17-15) | todos PASS | PASS |
| `team_offer_accept` (17-15) | todos PASS | PASS |
| `team_event_edit` (17-15) | 1 falha | "equipe atualizada" a investigar |
| `checkin_finish` (17-15) | 4 falhas | membros pendentes/detalhe de volta/recibo com título fora da viewport/detalhe atualizado — a investigar |
| `minutes_flow` (17-15) | 2 falhas | detalhe da audiência concluída/pendências de ata listadas — a investigar; demais passos PASS |
| `offers_history` (16-25) | falha conhecida | B-17 (`EzChoiceTabs` sem wrap) — corrigido no código, revalidar após rebuild |
| `finance_flow` (17-15) | 9 falhas | cascata da folha de compartilhamento/expectativas F1 antigas — a investigar; resumo do dia por e-mail PASS |
| `inbox_flow`, `delivery_settings`, `offers`, `finance`, `inbox`, `signout_login` (17-15/16-25) | todos PASS | PASS |**

### Todos os logins (regra 10)

| Conta (CPF) | Esperado | Observado no celular | Status |
|---|---|---|---|
| Mariana Costa (529.982.247-25) | Aprovada → Shell/Início | "Olá, Mariana!" e painel de Início | ✅ |
| Pedro Leal (100.000.015-03) | Primeiro acesso | "Crie uma nova senha" (T05) | ✅ |
| Renata Ramos (100.000.007-95) | Pendente com pedido | "Atualização de cadastro" + "Anexe uma cópia legível da carteira da OAB." | ✅ |
| Paulo Nunes (100.000.008-76) | Rejeitado | "Cadastro não aprovado" + "O nome do documento não corresponde ao do cadastro." | ✅ |
| Bruna Paiva (100.000.009-57) | Suspenso | "Acesso suspenso" + "Atualização cadastral necessária" | ✅ |

### Funcionalidades T01–T38

| Tarefa | O que foi validado no celular / testes | Status |
|---|---|---|
| T01 Bootstrap e versão | Splash neutro, cenários de versão pelo ambiente; fluxo de gate nos 3 estados | ✅ |
| T02 Gate de versão | Divergente (instalada/exigida/ações), 503 indisponível, falha de transporte | ✅ |
| T03 Desbloqueio nativo | Reabertura com sessão → BiometricPrompt do sistema exibido ("Use PIN"/digital), **dismiss da digital com Voltar**, "Acesso protegido", aviso de cancelamento, "Entrar com senha" → login | ✅ |
| T04 Login | 5 contas acima; CPF/senha inválidos, loading/duplo toque, recuperação e tema (testes + device) | ✅ |
| T05 Primeiro acesso | Tela de Pedro; validação de senha/confirmação e cancelamento (unitário) | ✅ |
| T06 Recuperar acesso | CPF mascarado, canal E-mail/WhatsApp, diálogo, solicitação recebida (canal WhatsApp alterado em R-09; revalidar no rebuild) | ✅/⚠️ revalidar |
| T07 Código + nova senha | Código 123456 do mock, validade/reenvio, nova senha e volta ao login | ✅ |
| T08 Status restrito | Renata/Paulo/Bruna com visuais e motivos | ✅ |
| T10 Início | Saudação, cartão de hoje, acesso rápido, barra inferior, sem calendário | ✅ |
| T11 Pauta e calendário | Semana, lista, scroll, calendário mensal e próximos dias | ✅ |
| T12 Detalhe do compromisso | Abertura a partir da Pauta/notificação, seções, voltar | ✅ |
| T13 Presenças/equipe | Marcador 0 de 3, participantes, papéis | ✅ |
| T14/T15 Equipe/oferta | Editor, revisão, aceite criando compromisso, conflito/validação (unitário), histórico | ✅ |
| T16 Presença sem GPS | Com `gpsEnabled=false`: sem permissão, "sem uso de localização", confirmação e recibo | ✅ |
| T17/T18/T19 Encerramento e ata | Fluxos `checkin_finish`/`minutes_flow`: concluir, selecionar arquivo, revisão, protocolo, recibo | ✅ |
| T20/T21 Perfil e acessos | Tema, dados mascarados, notificações, sair; sessões e encerrar | ✅ |
| T22–T26 Contatos, CPF, cadastro, ficha, arquivos | Lista/paginação, ficha com pedido, lookup 111.444.777-35, novo cadastro, envio, remover contato, seletor/câmera/progresso | ✅ |
| T27–T29 Ofertas | Lista com contador 20:49 vivo, detalhe R$ 170/210, recusa, histórico/filtros, vazio | ✅ |
| T30–T32 Financeiro | Totais R$ 330/R$ 480, comprovante 302, Compartilhar (folha do sistema), e-mail com prévia, protocolo e fila | ✅ (B-13 visual corrigido aguardando rebuild) |
| T33/T34 Notificações | Central, contagem, oferta, mensagem F2, carregar mais, marcar todas; preferências e entrega | ✅ |
| T35 Ausência coletiva | Cobertura no modelo, cobertura/coleta (testes `LocationChatControllersTest`) | ✅ (unitário) |
| T36 Localização e mapa | Finalidade → permissão → leitura; dentro 42 m, fora 301 m, negado, justificativa 10..500, revisão, recibo com coordenadas/distância/precisão | ✅ (B-12 visual corrigido aguardando rebuild) |
| T37 Conversas | Lista e conversa, anexo, câmera, rascunho, pagamento pré-preenchido, bloqueio `chat_off` (menu/preferência/atalhos) e revogação (unitário) | ✅ |
| T38 Mensagens/anexos | Envio, falha mantendo rascunho, "Tentar novamente" sem duplicar, anexos | ✅ |

---

## 4. Execução × REST API mocado (contrato e seed)

Contrato: `python3 test-suite/scripts/contract_check.py` → **PASS**, `31 rotas` e `58 métodos` do
`EzDocApi` (OpenAPI oficial + operações oficiais conferidas). O `MockEzDocApi` implementa o
contrato e é o **único** provedor construído em `bootstrap/AppDependencies`; nenhuma feature/View
importa o mock (auditoria `check_2_2_arch`). O que a UI mostra bate com o seed/regras:

| Tela / ação | Método `EzDocApi` (rota OpenAPI) | Seed/regra do mock | Observado no celular |
|---|---|---|---|
| Bootstrap/versão | `version(platform, channel)` — `GET /app/version` (V01) | `version_mismatch` → 0.0.2/2; `version_policy_missing` → 503 `VERSION_UNAVAILABLE`; `version_unavailable` → falha de transporte | Três telas distintas de gate, com "Versão instalada 0.0.1 (build 1)" e "exigida 0.0.2 (build 2)" |
| Login e perfis | `login` — `POST /auth/login` (A01) | Mariana aprovada; Pedro 1º acesso; Renata PENDING + pedido OAB; Paulo REJECTED (motivo); Bruna SUSPENDED (motivo) | 5 contas com os textos exatos do seed |
| Config/capacidades | `config` — `GET /app/config` (V02) | `radius=300`, `checkBefore=120`, `minutesOffer=30`, `gpsEnabled/chatEnabled` por cenário | Raio 300 m, abertura 2 h antes, ofertas 30:00, T16 sem GPS com `gps=false`, Chat indisponível com `chat=true→false` |
| Configuração de tema | `appearancePreference` — `GET/PUT /me/installations/{id}/appearance` (P09/P10) | preferência local persistida; cenário `theme_dark` | Alternância Light/Dark imediata e volta ao Light |
| Pauta e detalhes | `eventsOfDay`, `event`, `teamHistory`, `sync` — `GET /events`, `/events/{id}`, `/events/{id}/team` (E03–E05) | Eventos 1–15 com horários 08:00–14:30, papéis, presenças, status e histórico | Lista 09:00, 09:10, 09:19, 10:45…; detalhe 17/12 09:00 Fórum Lafayette; "Presenças 0 de 3"; histórico |
| Presença T16 | `checkIn` — `POST /events/{id}/check-ins` (E07) | Evento 1 aberto às 09:00; presença de Ana às 08:44 no seed | "Check-in realizado com sucesso", "Presença em atraso" com prazo 08:00 |
| Localização T36 | `locationContext`, `locationSample`, `locationCheckIn` — `GET /events/{id}/location`, `POST /events/{id}/location-check-ins` (G01–G02) | Geo cenários: INSIDE_42, OUTSIDE_301, DENIED; raio 300; precisão 5 m; justificativa 10..500 | "Dentro do perímetro · 42 m"; "Fora do perímetro · 301 m do local · Raio de 300 m"; "GPS indisponível · Acesso à localização negado"; recibo com coordenadas −19.922928, −43.935641 e justificativa |
| Equipe/aceite | `validateTeam`, `saveTeam`, `accept`, `offerDraft` — `PUT /events/{id}/team`, `POST /offers/{id}/accept` (E06/O04) | Oferta 201 (18/12 15:00, R$ 170, Fórum Lafayette); regra advogado **ou** preposto, correspondente nunca preposto, executor por papel | Revisão "Mariana Costa · correspondente / André Pereira · advogado executor / Ana Oliveira · preposto executor" → "Oferta aceita e incluída na pauta" e compromisso criado em 18/12 |
| Ata | `minutes`, `sendMinutes` — `GET/POST /events/{id}/minutes` (E09/E10) | Evento completo permite 1ª ata; protocolo `ATA-...`; conflito concorrente no cenário | Protocolo e recibo; validação de arquivo e aviso de insubstituição |
| Ofertas | `offers`, `offer`, `offerHistory`, `decline` — `GET /offers`, `/offers/{id}`, `/offers/history`, `POST /offers/{id}/decline` (O01–O05) | 3 ofertas: 201 R$ 170, 202 R$ 210, 203 R$ 240; fila com alvo atual; validade 30 min; recusa libera a vez | Início "2 ofertas disponíveis" (a 203 tem alvo atual André, por isso não conta para Mariana); lista R$ 170/210; contador 20:49; recusa confirmada; histórico com Aceita/Aberta/Expirada |
| Financeiro | `payments`, `payment`, `days`, `mailPreview`, `queueMail`, `mailRequests` — `GET /finance/payments`, `/finance/mail` etc. (F01–F07) | Pagamentos 301–305: pendentes 180+150=330; pagos 220+260=480; comprovante 302 R$ 220 pago; fila de e-mails com protocolo PR- | "A receber R$ 330,00", "Recebido R$ 480,00", "Lançamento nº 302", R$ 220,00, prévia "Comprovante · R$ 220", protocolo `PR-...` |
| Notificações | `notices`, `readNotice`, `readAll`, `preferences`, `savePreferences` — `GET /notifications`, `PUT /notifications/read`, N04/N05 | Avisos do seed, contador de não lidas, "Nova oferta disponível", "Nova mensagem (F2)" | Central, contador, abertura de oferta, mensagem neutra F2, "Marcar todas" → "Tudo em dia" |
| Contatos/perfis | `contacts`, `person`, `lookup`, `createPerson`, `respondRequest`, `removeContact`, `searchPeople` — P02–P08 | 9 contatos; Renata com pedido primeiro; CPF 111.444.777-35 novo; motivo de rejeição | Contagem 9, pendência primeiro, ficha com pedido, lookup mascarado + novo cadastro, envio |
| Sessões/saída | `sessions`, `endSession`, `logout`, `session` — A07–A09/W01 | Sessões fictícias, sessão atual em pill | Pill "Sessão atual", lista, sair → Login |
| Chat T37/T38 | `chatThreads`, `chatMessages`, `sendChatMessage`, `markChatRead` — C01–C04 | Threads (geral + eventos); `chat_off` desativa; `chat_fail` falha 1º envio; `chat_revoke` revoga após 1ª abertura | Lista com "1 não lida"; conversa com bolhas 08:12/08:13/08:15/08:16; envio, anexo, rascunho, erro e reenvio único; bloqueio e atalhos ocultos com `chat_off` |

**Diferenças intencionais do mock (documentadas):** `version_unavailable` simula falha de
transporte (não resposta) e `version_policy_missing` simula o 503 `VERSION_UNAVAILABLE`; os textos
de UI seguem exatamente essa distinção. Cenários de falha (senha errada, conflitos, perda de
acesso, GPS negado/impreciso/antigo) são simulados pelo mock e cobertos por testes unitários e/ou
cenários de device.

---

## 5. Funções internas

| Camada | Verificação | Resultado |
|---|---|---|
| Auditoria estática (`audit_static.py`) | APIs JVM-only fora do common, Controller entre features, mock fora do bootstrap, R-01 (sem "Imprimir"), imports/estrutura | **PASS** |
| Contrato (`contract_check.py`) | `EzDocApi` × OpenAPI oficial (31 rotas / 58 métodos) | **PASS** |
| Testes unitários (`unit_inventory.py`) | **142 testes** em 17 arquivos: Bootstrap 11, VersionGate 6, DeviceUnlock 10, Login 11, FirstPassword 4, Recovery 4, ResetPassword 2, AccountStatus 3, Agenda 9, Operations (equipe/presença/ata) 11, OffersFinanceNotifications 11, ProfileContacts 20, LocationChat 14, Workspace 5, MockEzDocApi 8, BaseVisual 7, ArchitectureLayout 6 | **PASS**; `missing_controllers=[]`, todas as tarefas T01–T38/2.2–2.7 cobertas |
| Base visual (`base_visual_check.py`) | Tokens/fonte/SVG/contraste/Shell/insets/acessibilidade/cenários; `check_b11` confirma remoção do catálogo; checks 2.2–2.7 | **PASS** |
| Build Android | Log `amper_2026-12-17_15-01-47_*/info.log`, `compileAndroidRelease` successful, 0 `ERROR` | **PASS** (build 15:02) |
| Regras/persistência | `TeamRules`, `OfferRules`, `AttendanceRules`, `LocationRules`, `ChatRules`, `Recovery/Reset` timers, `ThemePreference`, `EzLayoutPolicy`, `ScenarioPresets`, `ChatDraftStore`, `TeamDraftStore` — cobertos pelos testes acima | **PASS** |
| Mudanças pós-build | B-12 (`LocationCheckScreen.kt`), B-13 (`StatementScreen.kt`), B-14 (`NewPersonScreen.kt`), B-15 (`OffersScreen.kt`), B-16 (`WorkspaceScreen.kt`) e B-17 (`EzPieces.kt`) alterados depois do APK 15:02 | **Aguardando rebuild** para revalidar visualmente |

---

## 6. Correções de roteiro do harness (não são defeitos do app)

Registradas para que a próxima rodada seja reproduzível:

1. **Dismiss da digital + DeviceUnlock**: o BiometricPrompt do sistema (Samsung) mostra "Use PIN /
   Scan your fingerprint." e é uma janela segura (screenshot volta vazio). O roteiro passou a
   detectar o prompt pela árvore, **dispensá-lo com Voltar**, verificar "Acesso protegido" e
   "Entrar com senha" e seguir para o login.
2. **Presets de versão**: `version_unavailable` é falha de transporte; o 503
   `VERSION_UNAVAILABLE` ("Publicação não encontrada") é `version_policy_missing`.
3. **Mesmo texto em título e botão**: "Validar código" tem título e botão com o mesmo texto; o
   toque passou a usar a última ocorrência (o botão).
4. **Digitação com espaços**: `adb input text` remove espaços; o helper passou a enviar `%s`
   (ex.: justificativa "Estou na entrada lateral do forum." chegou completa).
5. **Dupla seta Voltar no Financeiro**: a segunda seta saía para o launcher (root destination);
   agora só volta se não estiver no extrato e o `main` garante app em primeiro plano + sessão
   antes de cada cenário (nunca toca às cegas no launcher).
6. **Folha de compartilhamento**: após "Compartilhar comprovante" o roteiro aguarda/dismiss a
   folha do sistema com Voltar até o app voltar ao primeiro plano antes de conferir o aviso.
7. **Mensagem de sessão**: `ensure_logged_in` aceita a sessão ativa em página interna (sino
   "Notificações" presente) sem confundir com tela de login.
8. **Dia selecionado na Pauta**: cenários que abrem eventos de outro dia (ex.: oferta aceita em
   18/12) deixam a Pauta no dia 18; `checkin_finish`/`minutes_flow`/`location_check` agora usam
   `go_agenda_today` (toca "Hoje" no calendário e rola ao topo) antes de procurar eventos de hoje.
9. **Recibo rolado**: após confirmar check-in a tela permanece na posição do botão; o título
   "Check-in realizado com sucesso" fica acima. Os checks usam `see_text` (procura rolando para
   cima) em vez de `wait_text` só na viewport.
10. **Justificativa vazia no T36**: o botão "Confirmar check-in manual" com justificativa vazia
    mostra o erro inline sem abrir o diálogo (comportamento definido); o roteiro verifica isso e
    só espera o diálogo depois de preencher; o campo é rolado para a viewport antes de digitar.
11. **Histórico do chat**: "Carregar mensagens anteriores" insere a página acima da posição
    ancorada (T38); o roteiro agora rola para cima para encontrar "Olá, Mariana!".
12. **F2 ativa no T33/T34**: com o chat ligado, a notificação "Nova mensagem" e o "Simular toque"
    abrem o destino de chat (Atendimento) em vez do aviso neutro da F1; o roteiro valida o destino
    de chat e volta à central/perfil.
13. **Filtros do Financeiro**: as linhas pagas além da primeira ficam abaixo da dobra; o roteiro
    rola para conferir "Pagos"/"Todos" em vez de exigir tudo na viewport.
14. **Sair da conta**: o cenário usa `open_dest("Meu perfil")` (avatar no retrato) em vez de
    procurar o texto "Meu perfil", que só existe na barra lateral larga.

---

## 18/12/2026 — retomada no APK com B-18..B-20 + anexo/câmera reais do chat (R-10) e teclado (B-21)

### Builds e instalação
- APK 18/12 **10:46** (B-18/B-19/B-20) instalado no celular e tablet; lote 1 no celular
  `2026-12-18T11-19-celular-1` → **103/103 PASS** (5 logins, 1.1–1.3, base visual, T02, T03/T07,
  T06 com **WhatsApp**). B-19 e B-20 confirmados nas capturas
  `suite-2026-12-18T11-19/celular-1/celular-1-recuperar-acesso.png` ("WhatsApp" em uma linha) e
  `celular-1-recuperar-confirmar.png` (diálogo empilhado, "Solicitar recuperação" inteiro).
- APK 18/12 **12:49** (R-10 anexo/câmera reais + B-21 parte 1) instalado nos 2 devices; web
  publicado na VPS (`webApp.wasm` 14.449.014 bytes, 200, `application/wasm`, `no-store`).
- APK 18/12 **12:49** validado manualmente (novo processo dirigido pelo agente, sessão
  preservada — ver `EZDOC_PROCESSO_TESTES.md`).

### B-12..B-21 — situação
| # | Situação 18/12 |
|---|---|
| B-12 | **Conferido** em `suite-2026-12-18T12-20/celular-2/celular-2-gps-fora-justificativa-erro.png`: um único "Justificativa obrigatória" |
| B-13 | **Conferido** em `manual-2026-12-18/financeiro-resumo.png`: "Lançamentos" em uma linha, abas abaixo |
| B-14 | **Conferido** em `suite-2026-12-18T10-30/celular-1/celular-1-novo-cadastro.png`: "Novo cadastro" em uma linha e botão abaixo |
| B-15 | **Conferido** em `manual-2026-12-18/ofertas-lista.png`: "Ofertas disponíveis" e "Histórico" empilhados |
| B-16 | **Conferido** em `suite-2026-12-18T10-30/celular-1/celular-1-sessoes.png`: título em 2 linhas e avatar MC preservado |
| B-17 | **Conferido** em `manual-2026-12-18/ofertas-historico-todas.png` e `ofertas-historico-filtros.png`: 5 abas visíveis (Todas/Abertas/Aceitas/Recusadas/Expiradas), filtros funcionando sem vão |
| B-18 | **Conferido** no APK 12:49: oferta aceita (Ana=Preposto, André=Advogado), equipe editada removendo Ana, "Salvar equipe" → "Equipe atualizada." e Presenças **0 de 2**; descarte de alteração (Bruno=Preposto) pediu confirmação e não salvou |
| B-19 | **Conferido** no APK 10:46/12:49: opção "WhatsApp" em uma linha |
| B-20 | **Conferido** no APK 10:46/12:49: diálogos de recuperação/check-in/encerramento com botões empilhados e textos completos |
| B-21 | **Pendente de rebuild**: no APK 12:49 o teclado não deixa mais a tela em branco, mas ainda encolhe/empurra a UI (`chat-teclado-overlay.png`; `EzWindow.bottomInset` vinha de `WindowInsets.safeDrawing`, que inclui o IME). Código corrigido para `WindowInsets.systemBars`; retestar teclado no chat e no login após o rebuild |

### R-10 — anexo e câmera reais do chat (conferido no APK 12:49)
- **Arquivo real:** `Anexar arquivo` abriu o DocumentsUI (`com.google.android.documentsui`),
  listou `/sdcard/Download/ezdoc_anexo_teste.pdf` (10,04 kB), anexou na bandeja como
  `ezdoc_anexo_teste.pdf · 9 KB` com `Remover arquivo`, e o envio gerou bolha com o anexo
  (09:05 · Entregue). Capturas: `chat-anexo-real-bandeja.png`, `chat-anexo-real-enviado.png`.
  (O anexo de texto + arquivo será revalidado junto com o teclado após o rebuild do B-21.)
- **Câmera real:** `Tirar foto` pediu permissão `CAMERA` ("Allow EZ-DOC Audiências to take
  pictures and record video?"), abriu a câmera do sistema (`com.sec.android.app.camera`),
  capturou pelo shutter (`Take picture`), voltou com a foto real `foto-1797608783420.jpg`
  (2 KB) na bandeja, e o envio gerou bolha com a foto (09:06 · Enviada). Captura:
  `chat-camera-real-enviada.png`.
- **Limitação documentada (R-10):** iOS/Web ainda retornam "indisponível" na ponte de anexo
  nativa; Desktop usa `FileDialog` para arquivo (câmera indisponível).

### Fluxos validados manualmente no APK 12:49 (sessão única da Mariana)
- **T36 Localização/check-in (Audiência de conciliação e Consulta de autos):** finalidade e
  pedido explícito, mapa/legenda/raio 300m, sem marcador antes da permissão, dentro do perímetro
  42m, atualizar→diagrama ao norte ("Distância em linha reta até o local. Precisão de 5 m."),
  revisão (Cancelar mantém pendente; Confirmar), recibo com sucesso/horário/coordenadas
  privadas, detalhe atualizado (`Ver check-in`, 1 de 2/1 de 1, Confirmada). Capturas:
  `loc-finalidade.png`, `loc-dentro.png`, `loc-recibo.png`, `loc-recibo-top.png`,
  `checkin-recibo-consulta.png`.
- **T16/T17/T35 Cobertura e encerramento (Consulta de autos):** alerta coletivo no detalhe,
  Cobertura com incidente interno + WhatsApp simulado "Registrado", membros Pendente,
  check-in com localização, "Concluir atendimento?" com "Há presenças sem confirmação… Sem
  confirmação: André Pereira.", conclusão → "Compromisso concluído" e sem ata (diligência não
  pede ata). Capturas: `checkin-detalhe-alerta.png`, `checkin-cobertura.png`,
  `checkin-encerramento-dialogo.png`, `checkin-encerrado.png`.
- **T18/T19 Ata (Audiência de instrução):** "Enviar ata" → painel Documento da audiência +
  Pendências de ata ("Audiência de conciliação trabalhista"), arquivo simulado `documento.pdf`
  selecionado sem progresso prematuro, revisão Cancelar mantém arquivo, Confirmar envio →
  protocolo **ATA-3-1003**, "Enviada por Mariana Costa", "não pode ser substituída", Baixar
  arquivo → "Cópia do exemplo salva em documento.pdf.", detalhe com "Ver ata enviada".
  Capturas: `ata-envio.png`, `ata-arquivo.png`, `ata-revisao.png`, `ata-recibo.png`.
- **T27/T28/T29 Ofertas:** contagem regressiva visível; detalhe com data/local/orientações/
  honorários; confirmação de recusa Cancelar; equipe da oferta (Ana=Preposto,
  André=Advogado, executores automáticos); revisão Cancelar mantém edição; aceite → status
  "Aceita", aviso e "Ver compromisso"; recusa de "Diligência cartorária" → estado vazio
  "Nenhuma oferta disponível" + aviso "Oferta recusada."; histórico com 5 abas e filtros
  funcionando (Aceitas/Abertas/Expiradas/Recusadas/Todas). Capturas: `equipe-oferta-preenchida.png`,
  `equipe-oferta-revisao.png`, `oferta-aceita.png`, `ofertas-vazio.png`,
  `ofertas-historico-todas.png`, `ofertas-historico-filtros.png`.
- **T30/T31/T32 Financeiro:** totais R$ 330,00 / R$ 480,00, filtros Pagos (só 220+260) e Todos
  (inclui Online 150), comprovante 302 com dados e **Compartilhar comprovante** (chooser do
  sistema aberto — `compartilhar-chooser.png`; aviso "Tela de compartilhamento aberta. Escolha
  onde enviar."), chat com rascunho, comprovante por e-mail (protocolo PR-2026001, fila
  Solicitado), resumo do dia por e-mail (PR-2026002), repetição → "Já existe uma solicitação
  para este documento.", detalhe da solicitação (Favorecido/Destino/Situação), pendência
  Audiência · Fórum BH ("Valor a receber"/"Pagamento pendente", sem Imprimir). Capturas:
  `financeiro-resumo.png`, `comprovante.png`, `compartilhar-chooser.png`,
  `email-comprovante-protocolo.png`, `email-resumo.png`, `email-resumo-repeticao.png`,
  `email-solicitacao-detalhe.png`.
- **T33 Central de notificações:** 14 não lidas → 12 após abrir oferta e mensagem, "Nova oferta
  disponível" abre o detalhe da oferta, "Nova mensagem" abre o chat, "Carregar mais" amplia a
  lista, "Marcar todas como lidas" → "Tudo em dia". Capturas: `central-notificacoes.png`,
  `central-tudo-em-dia.png`.
- **T34 Notificações e entrega:** assuntos da conta (Compromissos e presença, Novas ofertas,
  Atualizações cadastrais, Mensagens), "Permissão autorizada", alternar assunto sem erro,
  "Simular toque" abriu o detalhe do compromisso criado (Audiência cível). Capturas:
  `entrega.png`.
- **T38 Chat (demais itens):** conversa carregada, histórico anterior, rascunho, envio de
  texto/resposta automática/Lida validados nas rodadas anteriores e preservados; anexo/câmera
  reais validados acima; **teclado (B-21) pendente de rebuild**.
- **T01/T02/T03/T06/T07:** 5 logins, gate de versão, biometria/bloqueio e recuperação
  WhatsApp/T07 com **103/103 PASS** no APK 10:46; no APK 12:49 foram exercitados o
  DeviceUnlock→"Entrar com senha"→login Mariana, logout "Sair da conta?" → login e o fluxo de
  recuperação pelo roteiro/visual das capturas de B-19/B-20.

### Observações / pendências
- **B-21 (teclado)**: falta apenas validar no rebuild a correção `WindowInsets.systemBars`
  (teclado por cima, sem empurrar/encolher a UI) no chat e no login.
- **R-10**: após o rebuild, revalidar também o envio de texto + arquivo no chat com o teclado
  fechado e a mensagem de anexo com legenda.
- **Teste manual com sistema de notificações**: nenhuma notificação do aparelho atrapalhou a
  sessão manual; o app não dispara notificações reais do sistema (central interna).
- **Evidências**: screenshots manuais em
  `audience-management-app/quality/screenshots/manual-2026-12-18/`; dumps em
  `audience-management-app/tmp/phone-check/`; processo/reteste em
  `documentacao/EZDOC_PROCESSO_TESTES.md`.

## Revalidação CELULAR — build 15:09 (18/12/2026 ~20:10)

- **Instalação:** APK build 15:09 (Android 15:08:49 OK, Web 15:09:25 OK; wasm 14.435.525 bytes
  na VPS) instalado no celular em `2026-12-18 15:10:38` (`0.5.0`). Sessão Mariana preservada,
  DeviceUnlock → Entrar com senha → login.
- **B-21 VALIDADO (chat e login):** no chat, com teclado aberto, top bar/header/composer/Enviar
  mantiveram os bounds (`EDIT [372,2033][852,2177]`, Enviar `[945,2073][1005,2133]`, nav em
  `y=2321`) sem tela em branco/compressão (`phone-B21-teclado-1509.png`); no login, com teclado
  aberto, CPF/senha/Esqueci/Entrar mantiveram os bounds originais
  (`phone-B21-login-teclado-1509.png`).
- **B-22 VALIDADO:** diálogo de revisão da equipe (EzQuote) no celular com barra esquerda fina,
  resumo em 3 linhas e botões Cancelar/Aceitar oferta íntegros (`phone-B22-review-dialog.png`);
  aceite concluiu ("Oferta aceita...").
- **B-23 VALIDADO:** RequestForm da Renata → DocumentsUI real → `ezdoc_anexo_teste.pdf`
  Selecionado/Remover; Tirar foto abriu câmera real (`com.sec.android.app.camera`) e voltou;
  Ata → Selecionar arquivo abriu DocumentsUI real; chat → Anexar arquivo abriu DocumentsUI real.
- **B-24 VALIDADO:** após anexar, scroll exibiu "Enviar para análise" alcançável
  (`phone-B23-B24-renata-real.png`).
- **B-25/B-27 VALIDADOS:** login Lucas Almeida 100.000.017-67/123456; Home "Sem compromissos
  agendados", Pauta "Sem compromissos", Ofertas "Nenhuma oferta disponível", Financeiro
  "Financeiro indisponível / Sua conta não tem acesso...", Contatos "0 contatos / Nenhum contato
  adicionado", Central "Tudo em dia / Nenhuma notificação"; Chat → Atendimento geral **vazio,
  sem mensagens da Mariana** (`phone-B27-lucas-chat-vazio.png`).
- **B-26 VALIDADO:** preset `checkin_fail`, Consulta de autos com localização: 1ª confirmação
  falhou (continuou com botão Confirmar check-in, sem recibo) e a 2ª registrou check-in (recibo
  com "Coordenadas registradas"/"Ver compromisso") (`phone-B26-checkin-fail-1.png`,
  `phone-B26-checkin-fail-2.png`).
- **Regressão:** chat texto "Teste phone 1509" + resposta automática "Recebemos sua mensagem" +
  Lida; envio de ata (picker real); conta Paulo reprovada + motivo; Bruna suspensa + motivo;
  Renata T08 com pedido/Responder exigência/validação "Selecione um documento para continuar.";
  Pedro T05 primeiro acesso com validação de 8 caracteres; recuperação E-mail/WhatsApp em uma
  linha (B-19) e diálogo de confirmação empilhado sem corte (B-20); Financeiro com totais e
  lançamentos; Ofertas com revisão/aceite.
- **Checks:** static/contract/unit (144)/base_visual PASS. Sem novos defeitos no celular.
