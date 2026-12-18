# Status de retomada — validação da UI/API no celular (17/12/2026)

**Parada solicitada pelo Rocco em 17/12/2026 (~17:58).** Nenhum teste rodando; aparelho celular
SM-G980F (192.168.0.52:33967) ficou no app com a sessão da Mariana ativa (fim do cenário
`signout_login`). Tablet não foi tocado nesta rodada.

## Estado atual

- **APK no celular:** `br.com.ezdoc.audience` 0.5.0 / versionCode 5000, build de 17/12 15:02
  (`build/logs/amper_2026-12-17_15-01-47_*/info.log`, 0 erros). Inclui a remoção do catálogo
  (R-08), mas **não inclui** as correções B-12..B-17 feitas depois no código-fonte.
- **Fonte atual:** `audience-management-app` com B-12..B-17 corrigidos e verificações de código
  passando (`audit_static` PASS, `contract_check` PASS 31 rotas/58 métodos, `unit_inventory` PASS
  142 testes/17 arquivos, `base_visual_check` PASS). **Precisa de rebuild pelo Rocco.**
- **Documentação:** `documentacao/EZDOC_VALIDACAO_UI_API_CELULAR.md` (validação completa; seções
  1–6 + anexo de roteiros; tabela de cenários ainda com resultados parciais descritos abaixo).
  `test-suite/defects.md` atualizado com B-12..B-17.

## Rodadas feitas no celular (resultados em `audience-management-app/test-suite/results/`)

| Rodada / tag | Resultado | Conteúdo |
|---|---|---|
| `2026-12-17T15-25-celular-1` | 78/83 | `all_logins` (5 contas), home, menu, agenda, profile, theme, sessions, directory, record_request, lookup_new, base_visual; falhas eram expectativas do roteiro em T02/T03/T07 |
| `2026-12-17T15-35-celular-fix` | 26/26 PASS | `device_unlock` (dismiss da digital + Entrar com senha), `version_gate` (divergente, 503 indisponível, falha de transporte), `recovery_reset` (T06/T07) |
| `2026-12-17T16-25-celular-2` | 165/206 | rodada completa do lote 2 (F2 GPS/chat, equipe, checkin, ata, ofertas histórico, financeiro, inbox, entrega, saída) — revelou B-12..B-17 e várias correções de roteiro; cenários já corrigidos foram repetidos em `17-15`; `offers_history` segue falhando só por **B-17** (aguardando rebuild) |
| `2026-12-17T17-15-celular-2b` | 171/187 (16 falhas) | repetição com roteiro corrigido: `gps_outside`, `gps_denied`, `gps_off_checkin`, `location_check`, `chat_conversation`, `chat_threads`, `team_offer_accept`, `team_event_edit`, `checkin_finish`, `minutes_flow`, `finance_flow`, `inbox_flow`, `delivery_settings`, `signout_login` |

Todos os 5 logins passaram (Mariana/Início, Pedro/primeiro acesso, Renata/Atualização de
cadastro, Paulo/rejeitado, Bruna/suspenso).

## Falhas ainda abertas na última rodada (`17-15 celular-2b`, 16 checks)

1. **`team_event_edit`** — 1 check: "equipe atualizada" (o editor, revisão, regra advogado sem
   preposto e descarte passaram; provável texto/rolagem da confirmação de salvamento).
2. **`checkin_finish`** — 4 checks: "membros pendentes" (cobertura), "detalhe de volta", "recibo
   do check-in com localização" (título fora da viewport?), "detalhe atualizado com presença"
   (provável rolagem/expectativa; o encerramento e o aviso de ausência passaram).
3. **`minutes_flow`** — 2 checks: "detalhe da audiência concluída" (texto "Ata pendente"/"Enviar
   ata" antes de abrir o envio — o envio, revisão, protocolo, recibo, download e retorno
   passaram) e "pendências de ata listadas" (rolagem/expectativa).
4. **`finance_flow`** — 9 checks: a folha de compartilhamento abriu e o restante do comprovante
   passou, mas falharam "aviso de compartilhamento", "chat reservado à F2" (com F2 ativa o texto
   antigo de F1 não existe mais), "comprovante por e-mail"/"prévia"/"confirmação"/"protocolo"/
   "fila"/"extrato lista" e "fila tem resumo e comprovante" — investigar se é cascata da folha de
   compartilhamento/rolagem ou expectativas F1 antigas (o resumo do dia por e-mail passou).
5. **`offers_history`** (na rodada 16-25, não repetido em 17-15) — falha conhecida por **B-17**
   (`EzChoiceTabs` sem wrap; 5ª aba fora da tela + vão). Corrigido no código; revalidar após
   rebuild.

## Correções de código aguardando rebuild (B-12..B-17)

- **B-12** `attendance/LocationCheckScreen.kt` — removido rótulo duplicado "Justificativa obrigatória".
- **B-13** `finance/StatementScreen.kt` — "Lançamentos" + abas empilham em < 520 dp (V4 `.between.wrap`).
- **B-14** `contacts/NewPersonScreen.kt` — cabeçalho "Novo cadastro" + botão empilham em < 520 dp.
- **B-15** `offers/OffersScreen.kt` — "Ofertas disponíveis" + "Histórico" empilham em < 520 dp.
- **B-16** `shell/WorkspaceScreen.kt` — top bar: título com `weight(1f)`, até 2 linhas/ellipsis na
  barra do celular (1 linha na larga) e ações (tema/sino/avatar) preservadas em 40 dp.
- **B-17** `core/ui/EzPieces.kt` — `EzChoiceTabs` agora usa `FlowRow` (wrap como V4 `.tabs`).

## Correções de roteiro já aplicadas no `device_suite.py`

`all_logins` (Renata = "Atualização de cadastro", espaços com `%s`), dismiss do BiometricPrompt
(Use PIN/Scan your fingerprint → Voltar) + "Entrar com senha", presets de versão corretos
(`version_policy_missing` = 503; `version_unavailable` = falha de transporte), toque no botão
"Validar código" (índice -1), guarda de primeiro plano + sessão antes de cada cenário, fim do
duplo Back que saía do app no Financeiro, dismiss da folha de compartilhamento, `go_agenda_today`
(tocar "Hoje" na Pauta), `see_text` para recibos rolados, rolagem para cima após "Carregar
mensagens anteriores", expectativas F2 no inbox/entrega (chat abre conversa; "Mensagens" visível;
simular toque abre destino de chat/pauta), filtros do Financeiro com rolagem e `open_dest("Meu
perfil")` no `signout_login`.

## Próximos passos (retomar aqui)

1. Rocco faz **rebuild do APK** (e Web, se quiser publicar) com o código atual.
2. Instalar no celular (e, se pedido, tablet) e rodar a suíte completa final no celular:
   - lote 1: `all_logins,home,menu,agenda,profile,theme,sessions,directory,record_request,lookup_new,base_visual,device_unlock,version_gate,recovery_reset`
   - lote 2: `gps_outside,gps_denied,gps_off_checkin,location_check,chat_conversation,chat_threads,team_offer_accept,team_event_edit,checkin_finish,minutes_flow,offers_history,finance_flow,inbox_flow,delivery_settings,offers,finance,inbox,signout_login`
3. Investigar as 16 falhas restantes de `17-15` (itens 1–4 acima) confrontando screenshot/árvore UI;
   corrigir roteiro ou código conforme o caso (sem loop: registrar e seguir).
4. Conferir visualmente B-12..B-17 nas capturas novas (Pauta/Justificativa, Financeiro, Novo
   cadastro, Ofertas, top bar longa, Histórico de ofertas com "Expiradas").
5. Atualizar `EZDOC_VALIDACAO_UI_API_CELULAR.md` (tabela de cenários/resultados finais), rodar
   `report.py --run <nova rodada>`, atualizar tracking/regras se necessário e encerrar.

## Alteração de requisito 17/12/2026 — SMS → WhatsApp (R-09 / D-19)

A pedido do Rocco, não existe mais nada via SMS no sistema: o T06 passou a oferecer **E-mail** e
**WhatsApp** (`RecoveryChannel.WHATSAPP`, wire `WHATSAPP`, ícone `whatsapp`, orientação de
mensagens no WhatsApp). Alterados: `RecoveryController.kt`, `RecoveryScreen.kt`,
`RecoveryControllerTest.kt`, `test-suite/scripts/device_suite.py` (cenário `recovery_reset`),
`openapi.yaml` (`Recover.via`), plano, tracking, regras (R-09) e divergências (D-19). **Precisa de
rebuild** e, na retomada, repetir `recovery_reset` para validar o canal WhatsApp e atualizar as
capturas/docs (as capturas e resultados antigos ainda mostram "SMS"). Checks de código devem ser
rodados antes de fechar.

## Atualização 18/12/2026 10:50 — retomada no APK novo (build 18/12 10:12)

- **Lote 1 concluído no celular:** `2026-12-18T10-30-celular-1` → **102/102 PASS** (5 logins,
  1.1–1.3, base visual, T02, T03/T07 e **T06 com WhatsApp** — checks de canal e orientação
  WhatsApp passaram).
- **Lote 2** iniciado (`2026-12-18T10-30-celular-2`) e **interrompido** após o Rocco apontar dois
  defeitos visuais vistos nas capturas de 18/12:
  - **B-19** — opção "WhatsApp" quebrando em duas linhas ("WhatsAp" / "p") em
    `celular-1-recuperar-acesso.png`.
  - **B-20** — botão de confirmação de diálogo cortando letra em label longo (ex.: "Solicitar
    recuperação") por causa de `Spacer(weight(1f))` + botão `weight(1f)` no `EzConfirmDialog`
    (e `Text` sem ellipsis no `EzButton`).
- Também encontrado e corrigido no código antes do lote 2:
  - **B-18** — `MockEzDocApi.teamError` ainda exigia advogado **e** preposto (regra antiga),
    fazendo "Salvar equipe" falhar com "O compromisso mudou..." no `team_event_edit`; alinhado à
    regra advogado **ou** preposto + teste de regressão (unitário agora **143 testes**).
- **Correções de roteiro** feitas para o lote 2: membros da cobertura com scroll, recibos/títulos
  com `see_text`, pendências de ata com scroll, detecção real da folha de compartilhamento,
  aviso de compartilhamento com scroll, chat do comprovante abre conversa com rascunho (F2) e
  volta ao comprovante.
- **Estado do código:** B-18, B-19 e B-20 corrigidos; `audit_static`, `contract_check`,
  `unit_inventory` (143) e `base_visual_check` **PASS**. **Precisa de novo rebuild do APK** para
  revalidar B-18..B-20 e rodar o lote 2 completo no celular.
- Job de device parado; celular devolvido ao launcher.

## 18/12/2026 11:04 — rodada interrompida (celular em uso pelo Rocco)

- APK novo instalado no celular e no tablet: build 18/12 **10:46** (inclui B-18, B-19, B-20; phone
  `lastUpdateTime=2026-12-18 10:47:49`) e web publicado (wasm 14.481.266 bytes).
- Checks de código após B-18..B-20: static/contract/unit (**143 testes**)/base_visual **PASS**.
- Lote 1 iniciado no celular (`run 2026-12-18T10-55`, tag `celular-1`): 5 logins + 1.1–1.3 +
  base visual rodaram; porém a partir de ~11:02 o celular estava em uso pelo Rocco (WhatsApp
  aberto em primeiro plano) e a suíte foi **interrompida imediatamente** (job cancelado, celular
  devolvido ao launcher) para não interferir. **Essa rodada não gerou JSON de resultado** —
  repetir o lote 1 inteiro no próximo uso com o celular livre.
- Lote 2 (com os cenários novos de recuperação/equipe/financeiro e B-18..B-20) ainda **não
  executado** no APK 10:46.
- Próximo passo ao retomar: confirmar que o celular está livre → rodar lote 1 (`all_logins,home,
  menu,agenda,profile,theme,sessions,directory,record_request,lookup_new,base_visual,
  device_unlock,version_gate,recovery_reset`) e lote 2 completo no APK 10:46; validar
  visualmente B-12..B-20 nas novas capturas; atualizar `EZDOC_VALIDACAO_UI_API_CELULAR.md` +
  report.

## 18/12/2026 ~12:05 — novo requisito do Rocco: anexo e câmera reais no chat

- Lote 1 no APK 10:46 concluído: `2026-12-18T11-19-celular-1` → **103/103 PASS**; B-19 (WhatsApp em
  uma linha) e B-20 (diálogo com botões empilhados e "Solicitar recuperação" inteiro) confirmados
  visualmente nas capturas `celular-1-recuperar-acesso.png` e `celular-1-recuperar-confirmar.png`.
- Lote 2 (`2026-12-18T11-45-celular-2`) estava em andamento (GPS/chat_off/chat_fail/location_check
  já capturados) quando o Rocco definiu: **os botões de anexar (clipe) e câmera do chat devem ser
  100% funcionais pegando arquivo do device; o arquivo sempre vai como anexo no chat**. Rodada
  interrompida para implementar; precisa de rebuild e nova rodada do lote 2.

### Implementação do anexo/câmera reais do chat (R-10) — 18/12/2026

- Novo expect/actual `core/platform/AttachmentPicker.kt`: `EzDeviceFile`, `EzAttachmentResult`
  (`Picked`/`Cancelled`/`PermissionDenied`/`Unavailable`/`Failed`), `EzAttachmentPicker`
  (`pickFile`/`takePhoto`) e `ezPlatformAttachmentPicker()`.
- **Android real:** `EzAndroidAttachmentPicker` com `ActivityResultContracts.OpenDocument` (SAF),
  `TakePicturePreview` (câmera do sistema) e `RequestPermission(CAMERA)` só no toque da câmera;
  lê nome/tamanho/MIME reais via `ContentResolver`/`OpenableColumns`; salva a foto JPEG no cache
  (`chat_photos/foto-<millis>.jpg`); registrado/destacado no `MainActivity`.
- **Desktop:** `FileDialog` real para arquivo; câmera indisponível. **iOS/Web:** fallback
  `Unavailable` (ponte nativa pendente) — documentado em R-10.
- **Chat:** `ConversationScreen` usa `attachmentPicker.pickFile/takePhoto(controller::onAttachmentResult)`;
  removida a lista fictícia do chat. `ConversationController.onAttachmentResult` mapeia o resultado
  e `attachPhoto(FakeFile)` anexa a foto; envio continua mandando o arquivo como anexo
  (`attachmentName/Mime/Bytes`). Testes em `LocationChatControllersTest` atualizados e ampliados.
- **Roteiro:** `chat_conversation` agora envia um PDF real para `/sdcard/Download` e usa o seletor
  do sistema; a câmera abre o app de câmera e captura uma foto real; ambos os anexos precisam
  aparecer na bandeja e na bolha enviada.
- **Estado:** `audit_static`, `contract_check`, `unit_inventory` (143), `base_visual_check` PASS;
  **aguardando rebuild** para validar no celular (seletor DocumentsUI + câmera + notificações).

## 18/12/2026 ~12:40 — B-21: teclado deixava o chat em branco; regra: teclado por cima da UI

- **Evidência (Rocco no celular + reprodução):** com o teclado aberto no chat
  (`Atendimento geral`), a tela inteira ficava em branco e a árvore de UI caía para
  `bounds=[0,0][0,0]` em todos os nós (só a barra do topo existia no dump, sem layout).
  Capturas em `tmp/phone-check/kbtest/chat-keyboard-now.png` e
  `chat-keyboard-before.png`; dump em `chat-keyboard-now.xml`.
- **Causa:** o root aplicava `Modifier.imePadding()` (o layout encolhia/era empurrado) junto com a
  janela Android em `adjust=pan` (IME frame `[0,1198][1080,2400]`, janela full `1080x2400`).
- **Regra do Rocco (18/12):** o teclado **não pode empurrar a UI para cima** — ele deve aparecer
  **por cima** da UI, sem redimensionar nem deslocar a tela.
- **Correção no código:** removido `Modifier.imePadding()` do root (`App.kt`);
  `AndroidManifest.xml` com `android:windowSoftInputMode="adjustNothing"` no `MainActivity`.
  Auditoria `base_visual_check` atualizada (B21: proíbe imePadding no root e exige adjustNothing).
  **Aguardando rebuild** para validar no celular (abrir/fechar teclado no chat e conferir UI intacta,
  composer/teclado por cima).
- Lote 2 (`2026-12-18T12-20-celular-2`) foi morto pelo Rocco durante `chat_fail_retry` para
  tratarmos esse bug antes de continuar; checks static/contract/unit(143)/base_visual PASS após a
  correção.

## 18/12/2026 — novo processo de teste aprovado pelo Rocco

- O **agente dirige o celular ao vivo**, passo a passo, decidindo espera e próxima ação pela
  observação (screenshot + árvore de UI); sem roteiros de UI com sleeps fixos.
- **Sessão preservada:** Mariana fica logada nos fluxos dela; só troca conta/refaz login quando o
  teste exige outro usuário (T01, contas bloqueadas, T06/T07). Sem `pm clear` geral; reinício com
  preset mock preserva a sessão nativa.
- Scripts só para código/contrato/unitários (`audit_static`, `contract_check`, `unit_inventory`,
  `base_visual_check`) e primitivas do device (`device_ctl.py`). Documentação de UI feita pelo
  agente em `.md` com evidências.
- **B-21** (teclado em branco / teclado por cima da UI) corrigido no código aguardando rebuild;
  testes seguem no APK 12:12 para as demais funcionalidades e para o chat com anexo/câmera reais
  (sem abrir teclado até o rebuild).

### B-21 segunda parte — 18/12/2026 (safeDrawing inclui IME)

- No APK 12:49 a tela não ficava mais em branco, mas o teclado **empurrava/encolhia** a UI
  (composer/nav subiam para y=1119 e o teclado começava em 1198; evidência
  `chat-teclado-overlay.png` / `tmp/phone-check/chat-kb.xml`). Causa: `WindowInsets.safeDrawing`
  inclui o IME, então `EzWindow.bottomInset` virava 400dp e o `BottomBar`/shell subia.
- Correção: `App.kt` passa a usar `WindowInsets.systemBars` para as bordas seguras (sem IME) e
  mantém `WindowInsets.ime` apenas informativo em `EzWindow.imeInset`; auditoria
  `base_visual_check` atualizada. **Aguardando novo rebuild** para validar que o teclado sobrepõe
  a UI sem deslocar nada (chat e login).
- APK 12:49 instalado nos 2 devices e web publicado (wasm 14.449.014 bytes). Testes manuais no
  celular já validados neste APK: T36 localização/check-in completo (finalidade, mapa, dentro do
  perímetro 42m/300m, atualizar→diagrama N, revisão cancelar/confirmar, recibo/coordenadas);
  chat R-10 com arquivo real `ezdoc_anexo_teste.pdf` (DocumentsUI → bandeja 9 KB → bolha
  Entregue) e foto real da câmera `foto-<ms>.jpg` (permissão CAMERA → app câmera → bolha).
- Fluxo interrompido no meio: editor de equipe da oferta "Audiência cível" com dropdown de papel
  da Ana aberto (Não participa/Advogado/Preposto), após re-login da Mariana (sessão restaurada,
  troca de tela de bloqueio por senha).

## Estado em 18/12/2026 ~13:05 — APK 12:49 instalado nos 2 devices, web publicado

- **APK no celular e tablet:** build 18/12 **12:49** (`lastUpdateTime` celular 12:50:43; 0.5.0 /
  5000); `webApp.wasm` publicado na VPS (14.449.014 bytes, 200, `application/wasm`,
  `no-store`).
- **Checks de código:** static/contract/unit (**143**)/base_visual **PASS** (auditoria B-21
  atualizada para `systemBars` + `adjustNothing`, sem `imePadding`/`safeDrawing`).
- **Validado no APK 12:49 (manual, sessão única da Mariana, novo processo):** R-10 arquivo real
  (DocumentsUI) e câmera real (permissão + app câmera + foto `foto-<ms>.jpg`), T36
  localização/check-in, T16/T17/T35 cobertura/encerramento, T18/T19 ata + protocolo
  ATA-3-1003, T27/T28/T29 ofertas/equipe/histórico/filtros/recusa, T30/T31/T32 financeiro
  (compartilhar, chat, e-mails PR-2026001/2, repetição, detalhe, pendência), T33 central,
  T34 entrega/toque simulado, T38 chat texto/anexo/foto (teclado pendente); B-12..B-20
  conferidos visualmente (B-18 resolvido: "Equipe atualizada." / 0 de 2).
- **Pendente único de código/rebuild:** **B-21** — no APK 12:49 o teclado não fica mais em
  branco, mas ainda encolhe/empurra a UI (`WindowInsets.safeDrawing` inclui o IME). Código já
  usa `WindowInsets.systemBars`; falta rebuild e reteste rápido (teclado sobre a UI no chat e
  login; depois texto+anexo no chat).
- **Processo de teste documentado:** `documentacao/EZDOC_PROCESSO_TESTES.md` (regras,
  perguntas/respostas, primitivas `device_ctl.py`, roteiro rápido de reteste, seed de dados).
- **Evidências:** `audience-management-app/quality/screenshots/manual-2026-12-18/` e
  `audience-management-app/tmp/phone-check/`; lote 1 103/103 em
  `test-suite/results/device-2026-12-18T11-19-celular-1.json`.

## 18/12/2026 ~13:58 — rebuild 13:53 instalado; B-21 revalidado no celular

- APK 18/12 **13:53** instalado no celular (`lastUpdateTime 13:54:08`) e tablet
  (`13:54:19`); web `webApp.wasm` 14.446.085 bytes publicado na VPS.
- **B-21 revalidado no celular:** chat com teclado aberto mantém top bar/header/composer/nav
  nos mesmos bounds, sem tela em branco nem compressão (`phone-B21-teclado-corrigido.png`).
- **B-21/B-22 revalidados no tablet** e documentados em `EZDOC_VALIDACAO_UI_API_TABLET.md`.
- Validação do tablet encerrada (goal concluído).

## 18/12/2026 ~20:10 — revalidação do CELULAR no build 15:09 concluída

- Build 15:09 instalado no celular (`lastUpdateTime 15:10:38`, `0.5.0`); sessão Mariana mantida.
- Revalidados no celular: **B-21** (teclado chat+login sem mover bounds), **B-22** (EzQuote no
  diálogo de revisão), **B-23** (DocumentsUI/câmera reais em RequestForm, Ata e chat), **B-24**
  (scroll até Enviar para análise), **B-25/B-27** (Lucas Almeida: todos os estados vazios,
  incluindo chat sem seeds da Mariana), **B-26** (`checkin_fail`: 1ª falha, 2ª sucesso).
- Regressão OK: chat texto/resposta/Lida, ata, contas Paulo/Bruna/Renata/Pedro, recuperação
  WhatsApp (B-19/B-20), financeiro, ofertas/revisão/aceite. Sem novos defeitos no celular.
- **Validação do celular encerrada; sem pendências abertas.**
