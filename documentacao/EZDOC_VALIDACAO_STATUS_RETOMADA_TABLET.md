# Status de retomada — validação no TABLET (SM-X610, paisagem)

## Estado em 18/12/2026 (~13:50)
- **Aparelho:** tablet SM-X610 conectado em `192.168.0.51:44959`, paisagem 2560×1600
  (densidade 369). **APK instalado:** build 18/12 12:49 (`0.5.0` / `5000`,
  `lastUpdateTime 12:50:54`).
- **App/sessão:** Mariana logada; sessão preservada durante toda a rodada (um único login após
  DeviceUnlock → Entrar com senha). Nenhum job/roteiro rodando; aparelho livre.
- **Rodada concluída no APK 12:49?** Sim, a validação manual do tablet foi feita até o fim:
  UI×protótipo (seções 1), componentes (2), funcionalidades (3) e API mocado (4) em
  `documentacao/EZDOC_VALIDACAO_UI_API_TABLET.md`, com evidências `tab-*.png` em
  `audience-management-app/quality/screenshots/manual-2026-12-18/`.
- **Checks de código:** static/contract/unit (**143**)/base_visual **PASS** (após correção B-22).

## Bugs encontrados / corrigidos no código (aguardando rebuild do Rocco)
- **B-22 (tablet, novo):** tarja cinza à direita do resumo no diálogo de revisão da equipe
  (`EzQuote` não preenchia a largura; fundo `c.border` vazava em tela larga). Corrigido em
  `shared/src/br/com/ezdoc/audience/core/ui/EzPieces.kt` + auditoria `base_visual_check` +
  registrado em `test-suite/defects.md`; evidência do bug: `tab-dialog-tarja.png`.
- **B-21 (herdado do celular):** teclado comprime a UI porque `WindowInsets.safeDrawing` inclui
  o IME no `EzWindow.bottomInset` (e o root já não usa `imePadding`; manifest com
  `adjustNothing`). Corrigido no código em `App.kt` para `WindowInsets.systemBars`; falta
  rebuild; evidência no tablet: `tab-chat-teclado.png`.

## Após o rebuild do Rocco — reteste rápido (tablet + celular)
1. Instalar nos 2 devices e publicar web se pedido (script/conferir timestamps e logs).
2. **Tablet (paisagem):** abrir app (sessão Mariana); Chat → tocar no compositor → teclado deve
   aparecer **por cima** sem mover/encolher a UI (sidebar/bounds iguais; bottom não desloca);
   fechar teclado (`key 4`), digitar/enviar texto + anexo; repetir no login se prático.
3. **Tablet:** Ofertas → Audiência cível → Definir participantes (Ana=Preposto, André=Advogado)
   → Aceitar oferta → revisão: **sem tarja cinza** à direita do resumo, só barra esquerda de
   3 dp e o resumo de 3 linhas; Cancelar/Confirmar corretos. Ver tambem diálogo de check-in
   (Confirmar check-in) e outros que usam `EzQuote`.
4. **Celular:** repetir o teclado no chat (B-21) e conferir B-12..B-20 sem regressão; rodar
   `audit_static/contract_check/unit_inventory/base_visual_check`.
5. Atualizar `EZDOC_VALIDACAO_UI_API_TABLET.md`, este status e `defects.md` marcando B-21/B-22
   como validados no aparelho; encerrar o goal.

## Processo
- Manter o processo aprovado em `EZDOC_PROCESSO_TESTES.md`: agente dirige o aparelho ao vivo
  com `python3 test-suite/scripts/device_ctl.py --serial 192.168.0.51:44959 ...`, sessão única
  da Mariana, sem sleeps fixos, screenshots/árvore como evidência, sem loop esperando rebuild.

## Atualização 18/12/2026 ~13:58 — rebuild 13:53 instalado e bugs revalidados

- APK 18/12 **13:53** instalado no tablet (`lastUpdateTime 13:54:19`) e no celular
  (`13:54:08`); web publicado (wasm 14.446.085 bytes).
- **B-22 revalidado no tablet:** sem tarja cinza no diálogo de revisão da equipe; só barra
  esquerda de 3 dp + resumo em 3 linhas (`tab-B22-dialogo-corrigido.png`).
- **B-21 revalidado no tablet e no celular:** teclado sobrepõe a UI sem alterar bounds/encolher
  (`tab-B21-teclado-corrigido.png`, `phone-B21-teclado-corrigido.png`).
- **Validação do tablet encerrada**; nenhuma pendência aberta. Status final.

## 18/12/2026 ~14:15 — rodada exaustiva em andamento; B-23 encontrado e corrigido

- Em andamento: nova rodada exaustiva no tablet a pedido do Rocco (todos os 5 logins, todas as
  telas T01–T38, estados e presets). Já validados no APK 13:53: login Mariana (sucesso), login
  vazio/senha inválida, **Pedro** (T05 primeiro acesso: validações + nova senha + Home), **Renata**
  (T08 Atualização de cadastro → Responder exigência → RequestForm). Faltam Paulo/Bruna e o
  restante.
- **B-23 (novo):** durante o RequestForm da Renata foi visto que os botões de arquivo/câmera fora
  do chat ainda eram fictícios (`fakeFileChoices`). Rocco definiu (R-11): **qualquer local** que
  selecione arquivo ou tire foto deve usar o seletor/câmera reais do device. Corrigido no código
  em `RequestForm`, `SubmitMinutesScreen`, `TransferScreen`, `EzPickFileButton` e controllers
  (`onAttachmentResult`), com auditoria `base_visual_check`; aguardando rebuild para revalidar.
- Checks após B-23: static/contract/unit (**143**)/base_visual **PASS**.
- Retomar a rodada exaustiva a partir de **Renata → RequestForm** (após rebuild, com seletor real)
  e seguir: Paulo/Bruna, T02/T03/T06/T07, demais telas/estados/presets.

## 18/12/2026 ~14:45 — rodada exaustiva (progresso)

**Validado no tablet com APK 13:53 (sessão única da Mariana):**
- Todos os 5 logins: Mariana (home), Pedro (T05 primeiro acesso: validações vazias/8 caracteres,
  nova senha+confirmação, Home Pedro "Audiência de acordo 12:00 Preposto executor"), Renata (T08
  Atualização de cadastro → Pedido em aberto → Responder exigência/RequestForm com validações
  "Selecione um documento para continuar.", arquivo vazio, extensão inválida), Paulo (T08
  Cadastro não aprovado + motivo), Bruna (T08 Acesso suspenso + motivo). Login vazio, senha
  incorreta e rate limit também validados.
- T02: version_mismatch (Atualização obrigatória + versões/ações), version_policy_missing
  (Publicação não encontrada), version_unavailable (Não foi possível verificar a versão).
- T03: DeviceUnlock com BiometricPrompt do sistema, cancelar → aviso + Desbloquear/Entrar com
  senha. Presets device_auth_* apenas abrem o BiometricPrompt real no aparelho (sem diferença
  visual no device; cobertos em teste unitário).
- T06/T07: Recuperar acesso (E-mail/WhatsApp em uma linha, B-19), diálogo "Solicitar recuperação?"
  (B-20), envio com orientação WhatsApp, Validar código (código inválido → erro; 123456 → nova
  senha), nova senha (mismatch → "As senhas não coincidem."; válida → volta ao login).
- Pauta: navegação de mês (Próximo mês → Janeiro 2027 / Mês anterior → Dezembro 2026), próximos
  dias (Sábado 19 → Audiência trabalhista), dia vazio (dia 25 → "Sem compromissos"/"Nenhum outro
  compromisso"), Hoje.
- T16/T35/T17: Audiência de mediação online → Confirmar presença → diálogo "Confirmar presença
  online?" → "Presença confirmada"/recibo; Consulta de autos → Ver aviso → Cobertura em 2
  colunas (0 de 2, janelas, Incidente/Alertas Registrado, membros Pendente) → check-in com GPS
  (42 m/300 m, recibo, coordenadas) → Ver compromisso → Concluir atendimento (André sem
  confirmação) → "Compromisso concluído" + aviso.
- Ofertas: recusa de Diligência cartorária com diálogo/confirmar → aviso "Oferta recusada.";
  Histórico → Expiradas → Audiência trabalhista → detalhe com status Expirada/R$240/TRT.
- Financeiro: seletor de período (7/15/30/90 dias), comprovante → Solicitar por e-mail → prévia
  larga → Solicitar envio → diálogo → "Solicitação registrada"/Protocolo PR-2026001/fila
  Solicitado.
- Notificações/Entrega: "Nova oferta disponível" abriu o detalhe da oferta; Marcar todas →
  "Tudo em dia"; Notificações e entrega → assuntos/autorização → Simular toque abriu o detalhe
  da oferta (destino validado). Obs.: Rocco ativou biometria no aparelho durante o teste; sem
  impacto (fluxos seguem por senha/Voltar).
- Consulta CPF: CPF do Paulo abriu ficha dele (Reprovado + motivo + dados mascarados).

**Bugs novos corrigidos no código (aguardam rebuild):**
- **B-23/R-11:** seletores/câmera fictícios fora do chat → todos passam a usar
  `ezPlatformAttachmentPicker()` real (RequestForm/T08/T25, SubmitMinutes/T18, TransferScreen/T26).
- **B-24:** `EzBlockingState` sem scroll no tablet paisagem escondia "Enviar documentos" após
  anexar arquivo → adicionado scroll + altura mínima.

**Ainda pendente nesta rodada exaustiva (continuar):** renovar T06/T07 pós-rebuild; RequestForm
com seletor/câmera reais (B-23/B-24); Ata completa com arquivo/câmera reais + minutes_fail/
concurrent; Contatos restantes (busca/filtro, lookup expirado/conflito/request_closed/empty,
remover contato, ficha com pedido); Ofertas restantes (equipe individual, offer_conflict, estado
vazio, aceitar/recusar fluxo completo); Financeiro restante (filtros Pagos/Todos, resumo do dia,
repetição, detalhe, pendência, finance_revoked); Chat completo (threads/assunto, histórico,
rascunho, texto+anexo, download, retry fail, chat_off/revoke); Notificações outros tipos e
presets push_*; presets de erro (prefs_save_fails, end_session_fails, contacts_empty,
lookup_expired, create_person_conflict, request_closed, checkin_fail, finish_conflict,
team_conflict); base visual/estados vazios/loading e API mocado.

## 18/12/2026 ~15:10 — rodada exaustiva (continuação; rebuild só ao final)

- Chat tablet (13:53): envio de texto `Teste tablet texto` → resposta automática "Recebemos sua
  mensagem..." e indicador "Lida"; anexo real `ezdoc_anexo_teste.pdf` + legenda `Segue anexo
  tablet` enviados juntos; clique no anexo → aviso "Download simulado de ezdoc_anexo_teste.pdf
  (9 KB)."; conversa por assunto "Audiência de conciliação" com cabeçalho "Atendimento ·
  Audiência de conciliação" e mensagem inicial; rascunho "Rascunho tablet" preservado ao sair e
  reabrir o assunto; B-21 teclado sobrepondo UI ok. Evidências `tab-chat-texto-enviado.png`,
  `tab-chat-texto-anexo.png`, `tab-chat-assunto.png`.
- Contatos: busca por "Renata" filtrou; filtro de status com opções Todos/Aprovado/Pendente/
  Complemento solicitado/Reprovado/Suspenso; Renata → Remover dos contatos → diálogo "Remover
  dos contatos?" com Cancelar/Remover (cancelado).
- Equipe: evento "Audiência de instrução" em atuação individual (histórico "Correspondente e
  advogado, em atuação individual"), tela somente leitura com Voltar.
- Financeiro: filtro Pagos (só Diligência Cartório/Audiência Contagem); Todos; pendência
  "Audiência · Fórum BH" (Valor a receber/Pagamento pendente, sem Imprimir).
- GPS fora do perímetro (preset `gps_outside`): BiometricPrompt→Entrar com senha→login Mariana;
  Consulta de autos → check-in → Permitir localização → "Fora do perímetro / 301 m do local ·
  Raio de 300 m"; manual sem justificativa → "Informe uma justificativa com pelo menos 10
  caracteres." (B-12: um único label "Justificativa obrigatória"); com justificativa →
  diálogo "Confirmar check-in?" com resumo/justificativa → recibo "Check-in realizado com
  sucesso", presença 08:51, Coordenadas registradas e Justificativa. Evidências
  `tab-gps-outside*.png`.
- **Fix list aguardando rebuild (Rocco só recompila após validar tudo):** B-21 e B-22 já
  revalidados no APK 13:53; **B-23** (R-11 seleção/câmera reais em todo o app) e **B-24**
  (`EzBlockingState` com scroll) corrigidos no código, aguardando rebuild.
- **Ainda falta validar no tablet:** Chat presets/estados (`chat_off`, `chat_fail`, `chat_revoke`,
  histórico/older, remover anexo), Ofertas restantes (`offer_conflict`, vazio, fluxo aceite
  completo), Financeiro restante (resumo do dia/repetição/detalhe/fila/`finance_revoked`),
  Contatos restantes (presets `contacts_empty`, `lookup_expired`, `create_person_conflict`,
  `request_closed`; ficha com pedido), presets GPS (`gps_denied`, `gps_off`, boundary/far/etc.),
  push (`push_denied/revoked/unsupported`), conflitos (`team_conflict`, `checkin_fail`,
  `finish_conflict`, `minutes_fail/concurrent`, `prefs_save_fails`, `end_session_fails`),
  RequestForm/Ata/Transfer com seletor/câmera reais (B-23/B-24) e base visual/API mocado.

## 18/12/2026 ~15:20 — Rocco pediu usuário novo sem dados (B-25)

- Adicionado ao seed mock o 6º login de teste **100.000.017-67 — Lucas Almeida** (senha 123456),
  aprovado, com OAB MG 900017 e **owners vazios**: sem eventos/agenda, sem histórico de ofertas,
  sem ofertas, sem pagamentos, sem contatos, sem notificações; chat só com atendimento geral e
  saudação neutra (removido "Mariana" das mensagens seed do geral). Teste de regressão em
  `MockEzDocApiTest.newApprovedUserHasEmptyAgendaHistoryContactsOffersPaymentsAndNotices`.
  Documentado como 6º login em `test-suite/README.md`. **Aguardando rebuild** para validar os
  estados vazios no tablet (Home/Pauta/Ofertas/Financeiro/Chat/Contatos/Central).
- Em validação nesta rodada no APK 13:53: `gps_denied` (check-in manual sem GPS com texto
  "Informe seu local de chegada e o motivo do check-in manual."), `gps_off` (Presença presencial
  sem uso de localização), `chat_off` (Atendimento indisponível), `chat_fail` (mensagem falha e
  botão "Tentar novamente").

## 18/12/2026 ~15:40 — rodada exaustiva (presets de erro/estado no APK 13:53)

- **gps_denied:** check-in cai no formulário manual sem GPS ("Informe seu local de chegada e o
  motivo do check-in manual."); **gps_off:** "Presença presencial / O registro é feito pelo
  horário de chegada, sem uso de localização."; **gps_outside:** já validado (301m, justificativa
  obrigatória/erro 10 caracteres/diálogo/recibo).
- **chat_off:** Chat → "Atendimento indisponível"; **chat_fail:** envio falha com "Tentar
  novamente" e retry envia ("Enviada"/"Lida"). **chat_revoke:** a conversa abriu normal e não
  exibiu o estado revogado neste fluxo (verificar em rodada/rebuild; cenário unitário cobre).
- **push_denied:** Notificações e entrega → "Permissão negada" + orientação de central/ajustes.
- **finance_revoked:** Financeiro → "Financeiro indisponível / Sua conta não tem acesso aos
  lançamentos financeiros.".
- **B-25 (novo, pedido do Rocco):** adicionado 6º usuário de teste **Lucas Almeida**
  (CPF 100.000.017-67, senha 123456), aprovado, sem agenda/histórico/ofertas/pagamentos/
  contatos/notificações, chat só geral com saudação neutra; teste unitário
  `newApprovedUserHasEmptyAgendaHistoryContactsOffersPaymentsAndNotices`; unit **144**. Aguarda
  rebuild junto com B-23/B-24 para validar estados vazios no tablet.
- **Fixes aguardando rebuild (lista atual):** B-23/R-11 (seleção/câmera reais em todo o app),
  B-24 (scroll EzBlockingState), B-25 (usuário vazio no mock). B-21/B-22 já revalidados.
- **Ainda falta validar no tablet:** chat_revoke (reinvestigar), chat histórico/older/remover
  anexo; ofertas offer_conflict/aceite completo/vazio; financeiro resumo do dia/repetição/
  detalhe/fila; contatos presets (contacts_empty, lookup_expired, create_person_conflict,
  request_closed) e ficha com pedido; push_revoked/unsupported; conflitos team_conflict,
  checkin_fail, finish_conflict, minutes_fail/concurrent, prefs_save_fails, end_session_fails;
  GPS boundary/far/imprecise/stale/timeout/unavailable/no_venue/retry/changes; base visual/API
  mocado; e revalidar B-23/B-24/B-25 após o rebuild.

## 18/12/2026 ~15:55 — rodada exaustiva (presets de contatos/conflito)

- **contacts_empty:** "0 contatos / Nenhum contato adicionado" + Adicionar contato.
- **lookup_expired:** com CPF novo abriu "Novo cadastro" normalmente; preset não mostrou erro de
  expiração nesse caminho — reinvestigar (teste unitário cobre) antes de fechar.
- **push_revoked/unsupported:** pendentes (push_denied já validado: "Permissão negada").
- **team_conflict:** evento 1 → Equipe do compromisso → remover Ana → revisão → Salvar equipe
  mostrou "O compromisso mudou. Confira a composição novamente." e recarregou o editor com a
  composição atual (Isabela/Ana) — validado (`tab-team-conflict.png`).
- **Ainda pendentes:** chat histórico/older/remover anexo e chat_revoke; ofertas
  offer_conflict/aceite completo/vazio; financeiro resumo/repetição/detalhe/fila; contatos
  lookup_expired/request_closed/create_person_conflict e ficha com pedido; push_revoked/
  unsupported; conflitos checkin_fail/finish_conflict/minutes_fail/concurrent/prefs_save_fails/
  end_session_fails; GPS boundary/far/imprecise/stale/timeout/unavailable/no_venue/retry/changes;
  base visual/API mocado; e revalidar B-23/B-24/B-25 após rebuild.

## 18/12/2026 ~16:10 — rodada exaustiva (push/sessão/preferências)

- **push_revoked:** "Permissão revogada / A permissão foi revogada nos ajustes. Reative para voltar
  a receber avisos do sistema." (`tab-push_revoked.png`).
- **push_unsupported:** "Navegador sem suporte a notificações" (`tab-push_unsupported.png`).
- **end_session_fails:** Sessões → Encerrar Android → diálogo → Confirmar → "Não foi possível
  encerrar esta sessão. Tente novamente." (`tab-end-session-fails.png`).
- **prefs_save_fails:** switch "Novas ofertas" acionado → "Não foi possível salvar as
  preferências de notificação." (`tab-prefs-save-fails.png`).
- **Ainda pendentes:** checkin_fail, finish_conflict, minutes_fail/concurrent, ofertas
  offer_conflict/aceite completo/vazio, financeiro resumo/repetição/detalhe/fila, contatos
  lookup_expired/request_closed/create_person_conflict e ficha com pedido, chat
  histórico/older/remover anexo/chat_revoke, GPS boundary/far/imprecise/stale/timeout/
  unavailable/no_venue/retry/changes, base visual/API mocado; revalidar B-23/B-24/B-25 após
  rebuild.

## 18/12/2026 ~16:20 — rodada exaustiva (checkin_fail)

- **checkin_fail:** no fluxo de check-in com localização da Consulta de autos o primeiro confirmar
  registrou sucesso direto ("Check-in realizado com sucesso"), sem exibir a falha única do preset
  (o hook `checkInFailsOnce` está no mock; o teste unitário cobre checkIn sem GPS — investigar se
  o fluxo de localização consome o hook antes ou usa outro caminho). Evidência `tab-checkin-fail.png`.
- **Pendentes:** finish_conflict, minutes_fail/concurrent; ofertas offer_conflict/aceite completo/
  vazio; financeiro resumo/repetição/detalhe/fila; contatos lookup_expired/request_closed/
  create_person_conflict e ficha com pedido; chat histórico/older/remover anexo/chat_revoke; GPS
  boundary/far/imprecise/stale/timeout/unavailable/no_venue/retry/changes; base visual/API mocado;
  revalidar B-23/B-24/B-25 após rebuild.

- **checkin_fail (investigação concluída) → B-26:** `CheckInController` usa `api.checkIn` (online), mas o check-in com
  localização usa `api.locationCheckIn`, que ignorava `checkInFailsOnce` no mock — por isso a Consulta
  de autos registrou sucesso direto. Hook adicionado em `locationCheckIn` (falha `CHECKIN_FAILED` na 1ª
  tentativa, sucesso na repetição) — corrigido no código, aguardando rebuild; registrar B-26 em defects.

## 18/12/2026 ~16:35 — rodada exaustiva (oferta conflito/financeiro/chat anexo)

- **offer_conflict:** Ofertas → Audiência cível → definir equipe → Aceitar oferta → confirmar →
  "Esta oferta não está mais disponível." (`tab-offer-conflict.png`).
- **Financeiro (resumo do dia):** Solicitar resumo do dia por e-mail → prévia → Solicitar envio →
  diálogo → protocolo PR-2026001/fila; repetir → "Já existe uma solicitação para este documento."
  + protocolo PR-2026001 já existia; fila "Resumo · R$ 180,00"; detalhe da solicitação
  (Favorecido/Destino/Situação/Solicitado em/item/total/Fechar) — `tab-email-resumo-detalhe.png`.
- **Chat:** anexo real anexado e removido pela bandeja (`Remover arquivo`), sem resíduo.
- **Pendentes:** finish_conflict, minutes_fail/concurrent; ofertas aceite completo/vazio; contatos
  lookup_expired/request_closed/create_person_conflict e ficha com pedido; chat histórico/older e
  chat_revoke; GPS boundary/far/imprecise/stale/timeout/unavailable/no_venue/retry/changes; base
  visual/API mocado; revalidar B-23/B-24/B-25/B-26 após rebuild.

## 18/12/2026 ~16:50 — rodada exaustiva (finish_conflict/ficha Renata)

- **finish_conflict:** Consulta de autos com check-in → Concluir atendimento → confirmar →
  "O atendimento mudou. Confira a situação e tente novamente." com tela atualizada
  (`tab-finish-conflict.png`).
- **Ficha da Renata (T25):** pedido de complemento exibido no painel direito com RequestForm
  (Anexe carteira OAB, Selecionar arquivos, Tirar foto, Informações complementares); scroll e
  "Enviar para análise" sem arquivo → "Selecione um documento para continuar."
  (`tab-ficha-renata-pedido.png`).
- **Pendentes:** minutes_fail/concurrent (seletor fake no APK 13:53; revalidar com B-23);
  ofertas aceite completo/estado vazio; contatos lookup_expired/request_closed/
  create_person_conflict; chat histórico/older/chat_revoke; GPS boundary/far/imprecise/stale/
  timeout/unavailable/no_venue/retry/changes; base visual/API mocado; revalidar B-23..B-26 após
  rebuild.

## 18/12/2026 ~17:05 — rodada exaustiva (ata/minutes_fail)

- **Ata (Audiência de instrução) no APK 13:53:** detalhe com "Ata pendente" e "Enviar ata" (prazo
  24h "Envie até 19 de dez às 08:15"); tela "Envio de ata" com Ata pendente, Selecionar arquivo/
  Tirar foto; seletor ainda fictício neste APK (B-23 confirmado também na ata:
  documento.pdf/foto.jpg/vazio.png/contrato.docx); arquivo selecionado; botão Enviar ata →
  diálogo "Enviar ata?" com processo, aviso de não substituição, documento selecionado,
  Cancelar/Confirmar envio (`tab-minutes-review.png`).
- **minutes_fail:** Confirmar envio → "Não foi possível confirmar o envio. Tente novamente." e
  botão Enviar ata permanece para retry (`tab-minutes-fail.png`). Retry/`minutes_concurrent`
  pendentes de teste (revalidar com B-23 após rebuild).
- **Pendentes:** minutes_concurrent/retry; ofertas aceite completo/estado vazio; contatos
  lookup_expired/request_closed/create_person_conflict; chat histórico/older/chat_revoke; GPS
  boundary/far/imprecise/stale/timeout/unavailable/no_venue/retry/changes; base visual/API
  mocado; revalidar B-23..B-26 após rebuild.

## 18/12/2026 ~17:20 — rodada exaustiva (minutes_concurrent/lookup_expired)

- **minutes_concurrent:** envio da ata (documento.pdf) → confirmar envio → tela mostra "Ata
  enviada", enviada por outra pessoa, arquivo vencedor `ata-enviada.pdf`, protocolo
  `ATA-3-2003` e aviso "Após o protocolo a ata não pode ser substituída."
  (`tab-minutes-concurrent.png`).
- **lookup_expired:** CPF de Felipe Garcia (não vinculado) → diálogo "Adicionar contato? / Felipe
  Garcia já possui cadastro..." → Adicionar → "A consulta expirou. Consulte o CPF novamente."
  (`tab-lookup-expired-dialogo.png`, `tab-lookup-expired-err.png`).
- **Pendentes:** request_closed/create_person_conflict; ofertas aceite completo/estado vazio;
  chat histórico/older/chat_revoke; GPS boundary/far/imprecise/stale/timeout/unavailable/
  no_venue/retry/changes; base visual/API mocado; retry minutes_fail; revalidar B-23..B-26 após
  rebuild.

## 18/12/2026 ~17:35 — rodada exaustiva (request_closed/create_person_conflict/ofertas)

- **request_closed:** ficha da Renata → Selecionar arquivos/documento.pdf → Enviar para análise →
  "O pedido foi encerrado durante o preenchimento." (`tab-request-closed.png`).
- **create_person_conflict:** Novo cadastro (CPF 111.444.777-35, Teste Conflito) → Enviar para
  análise → diálogo "CPF já cadastrado / Teste Conflito foi cadastrado por outra pessoa enquanto
  você preenchia. Deseja vincular este cadastro aos seus contatos?" (`tab-create-person-conflict.png`).
- **Ofertas — aceite completo (APK 13:53):** Audiência cível + equipe (Ana preposto/André
  advogado) → Aceitar oferta → confirmar → "Oferta aceita. O compromisso correspondente está na
  sua pauta." + aviso "Oferta aceita e incluída na pauta." (`tab-oferta-aceita-13-53.png`).
- **Ofertas — estado vazio:** recusar última oferta → "Nenhuma oferta disponível" + "Oferta
  recusada." (`tab-ofertas-vazia-13-53.png`).
- **Pendentes:** chat histórico/older/chat_revoke; retry minutes_fail; GPS boundary/far/
  imprecise/stale/timeout/unavailable/no_venue/retry/changes; base visual/API mocado; revalidar
  B-23..B-26 após rebuild.

## 18/12/2026 ~17:55 — rodada exaustiva (GPS boundary/far/no_venue)

- **gps_boundary:** Consulta de autos → check-in → Permitir localização → "Dentro do perímetro ·
  300 m do local · Raio de 300 m" + Confirmar check-in (`tab-gps_boundary.png`).
- **gps_far:** "Fora do perímetro · 350 m do local · Raio de 300 m" + check-in manual
  (`tab-gps-far.png`).
- **gps_no_venue:** "GPS indisponível / Não há coordenadas disponíveis para este local." +
  formulário manual ("Informe sua justificativa...") (`tab-gps-no-venue.png`).
- **Pendentes:** gps_imprecise/stale/timeout/unavailable/retry/changes; chat histórico/older e
  chat_revoke; retry do minutes_fail; base visual/API mocado; revalidar B-23..B-26 após rebuild.

## 18/12/2026 ~18:15 — rodada exaustiva (GPS imprecise/stale/unavailable)

- **gps_imprecise:** "Precisão insuficiente (150 m). Atualize a localização ou justifique sua
  presença." + Atualizar localização + manual (`tab-gps-imprecise.png`).
- **gps_stale:** "A leitura está desatualizada. Atualize a localização ou justifique sua
  presença." + Atualizar localização + manual (`tab-gps-stale.png`).
- **gps_unavailable:** ao tocar Permitir localização → "GPS indisponível / Não foi possível
  localizar você. Tente novamente ou justifique sua presença." + Atualizar localização + manual
  (`tab-gps_unavailable-result.png`).
- **Pendentes:** gps_timeout (tela inicial capturada; falta tocar Permitir), gps_retry,
  gps_changes; chat histórico/older e chat_revoke; retry minutes_fail; base visual/API mocado;
  revalidar B-23..B-26 após rebuild.

## 18/12/2026 ~18:35 — rodada exaustiva (GPS finais / chat_revoke)

- **gps_timeout:** após Permitir localização → "GPS indisponível / Tempo esgotado ao obter a
  localização." + Atualizar localização + manual (`tab-gps-timeout-result.png`).
- **gps_retry:** 1ª tentativa falha ("Não foi possível localizar você...") → Atualizar localização
  → "Dentro do perímetro · 42 m do local · Raio de 300 m" + Confirmar check-in
  (`tab-gps-retry.png`).
- **gps_changes:** Confirmar check-in → "A localização mudou. Confirme os dados." e tela
  reavaliada para "Fora do perímetro" com justificativa (`tab-gps-changes.png`).
- **chat_revoke:** o thread de evento abriu normal; ao voltar/reabrir o estado revogado ainda não
  apareceu na UI deste fluxo (o mock revoga na 2ª chamada de chatAccess; verificar sincronismo do
  controller / repetir após rebuild) — pendente de confirmação.
- **base visual/API mocado:** checks de código PASS (static/contract/unit 144/base_visual).
- **Pendências finais:** chat histórico/older + chat_revoke confirmação; retry minutes_fail;
  revalidar B-23/B-24/B-25/B-26 após rebuild.

## 18/12/2026 ~18:55 — rodada exaustiva concluída no APK 13:53; lista de fixes fechada

- **minutes_fail retry:** 1ª confirmação falha ("Não foi possível confirmar o envio. Tente
  novamente."); nova tentativa → "Ata enviada", enviada por Mariana, protocolo `ATA-3-1003`
  (`tab-minutes-fail-retry.png`).
- **Chat histórico/older:** rolar ao topo do Atendimento geral → "Carregar mensagens anteriores"
  → mensagens antigas carregadas (ex.: "Preciso entender o prazo para envio da ata")
  (`tab-chat-historico.png`).
- **chat_revoke:** tentativa final não abriu o thread de evento (app voltou ao launcher após
  Back; sem FATAL no logcat); o estado revogado do thread de evento ainda não foi observado na
  UI. Observação: mock revoga na 2ª chamada de chatAccess (thread != 1); verificar após rebuild.
- **Fechamento da validação no APK 13:53:** todas as telas T01–T38, 5 logins + 5 situações,
  estados vazios/erro/condicionais, todos os presets GPS/versão/device auth/push/chat/conflitos
  testados no tablet (ressalva chat_revoke). Checks finais: static/contract/unit (144)/
  base_visual PASS. Conta de teste extra B-25 adicionada ao mock.

### Lista de fixes para o rebuild do Rocco (fechada em 18/12 ~18:55)
1. **B-21** — teclado sobre a UI sem mover/encolher bounds (App.kt/systemBars + adjustNothing) —
   já revalidado no celular/tablet no APK 13:53.
2. **B-22** — tarja cinza do EzQuote (barra esquerda 3dp + fillMaxWidth) — já revalidado no
   tablet no APK 13:53.
3. **B-23 / R-11** — seleção de arquivo/câmera REAIS em todo o app: RequestForm (T08/T25),
   SubmitMinutes (T18), TransferScreen (T26); `EzPickFileButton` virou ação (sem dropdown
   fictício), removida `fakeFileChoices`, controllers com `onAttachmentResult`; auditoria global
   `base_visual_check`. **Aguardando rebuild** para revalidar.
4. **B-24** — `EzBlockingState` com scroll (`BoxWithConstraints` + `verticalScroll` +
   `heightIn(min = viewportHeight)`) para o tablet paisagem não esconder "Enviar documentos".
   **Aguardando rebuild**.
5. **B-25** — 6º usuário de teste sem dados no mock: **Lucas Almeida, CPF 100.000.017-67,
   senha 123456**, aprovado, owners vazios, sem agenda/histórico/ofertas/pagamentos/contatos/
   notificações; chat geral com saudação neutra; teste de regressão adicionado (unit 144).
   **Aguardando rebuild** para validar estados vazios.
6. **B-26** — `checkin_fail` passa a valer também em `locationCheckIn` (GPS/justificativa):
   1ª tentativa `CHECKIN_FAILED` ("Não foi possível registrar o check-in. Tente novamente."),
   retry sucesso. **Aguardando rebuild**.

## 18/12/2026 ~19:05 — chat_revoke confirmado

- **chat_revoke:** ao abrir o assunto de evento "Audiência de conciliação" sob o preset, o thread é
  revogado: ele desaparece da lista de conversas (lista fica sem o item, indicador "1 não lida") e
  o painel direito volta ao estado neutro "Escolha Atendimento geral ou um compromisso..."
  (`tab-chat-revoke-real.png`; comportamento coberto também pelos testes
  ArchitectureLayoutTest/LocationChatControllersTest). Sem bug; item fechado.
- **APK 13:53:** nenhuma pendência de validação manual restante no tablet além do rebuild
  (B-23/B-24/B-25/B-26) e das revalidações visuais pós-correção.

## 18/12/2026 ~19:25 — build 15:01 instalado/publicado; revalidação B-23..B-26

- **Build 15:01:** Android release 15:00:55 OK (0 erros) e Web wasm 15:01:46 OK; APK 1.826.692
  bytes; `webApp.wasm` 14.435.922 bytes publicado na VPS (200/application/wasm/no-store; index
  200). Instalado: celular lastUpdateTime 15:03:06, tablet 15:03:21 (versionName 0.5.0).
- **B-23 — VALIDADO no tablet (RequestForm e Ata):** "Selecionar arquivos" na ficha da Renata
  abriu o DocumentsUI real (não mais lista fictícia); `ezdoc_anexo_teste.pdf` selecionado e
  exibido como "Selecionado" com Remover arquivo; "Tirar foto" abriu a câmera real do sistema
  (`com.sec.android.app.camera`) e voltou ao app; na Ata, "Selecionar arquivo" abriu o
  DocumentsUI real. Evidência `tab-B23-B24-renata-real.png`, `tab-B23-renata-camera.png`.
- **B-24 — VALIDADO no tablet:** após anexar o documento na ficha da Renata, rolar a tela deixou
  "Enviar para análise" visível/alcançável (bonds [1951,1262][2239,1307]).
- **B-25 — VALIDADO parcialmente no tablet:** login **Lucas Almeida 100.000.017-67/123456**
  funcionou; Home "Olá, Lucas!" + "Sem compromissos agendados" + "Pauta de hoje: Sem
  compromissos"; Pauta "Sem compromissos / Nenhum outro compromisso"; Ofertas "Nenhuma oferta
  disponível"; Financeiro "Financeiro indisponível"; Contatos "0 contatos / Nenhum contato
  adicionado". **B-27 encontrado:** o chat geral do Lucas mostrava mensagens semeadas da
  Mariana ("Bom dia! Gostaria de confirmar o comprovante...") porque o thread 1 era global;
  corrigido no código com `visibleChatMsgs`/`generalSeedMaxId` (oculta seeds para uid != 1) +
  teste atualizado — aguardando rebuild para revalidar chat vazio.
- **B-26 — VALIDADO no tablet:** preset `checkin_fail`, Consulta de autos com localização:
  1ª confirmação → "Não foi possível registrar o check-in. Tente novamente."; 2ª → "Check-in
  realizado com sucesso" (`tab-B26-checkin-fail-1.png`, `tab-B26-checkin-fail-2.png`).
- **Pendência:** rebuild do B-27 para revalidar o chat vazio do Lucas e fechar o goal.

## 18/12/2026 ~19:40 — B-25: central de notificações do Lucas

- **Lucas Almeida no APK 15:01:** Central de notificações → "Tudo em dia / Nenhuma notificação"
  (`tab-B25-lucas-notificacoes.png`). Estados vazios de Home/Pauta/Ofertas/Financeiro/Contatos/
  Central OK; restando apenas o chat geral, que depende do rebuild do B-27 (seeds da Mariana
  ocultos para uid != 1).

## 18/12/2026 ~19:55 — build 15:09 instalado/publicado; B-27 VALIDADO; validação encerrada

- **Build 15:09:** Android release 15:08:49 OK (0 erros), Web wasm 15:09:25 OK; APK 1.826.692
  bytes instalado: celular lastUpdateTime 15:10:38, tablet 15:10:49 (`0.5.0`); VPS
  `webApp.wasm` 14.435.525 bytes (200/application/wasm/no-store; index 200).
- **B-27 VALIDADO no tablet:** login **Lucas Almeida 100.000.017-67/123456**; Chat → Atendimento
  geral abre sem nenhuma mensagem semeada da Mariana (sem "comprovante"/"Bom dia"/"Olá! Este é
  o seu canal"); lista de conversas sem histórico da outra conta (`tab-B27-lucas-chat-vazio.png`).
  B-25 (estados vazios) completo.
- **Revalidação final (todos os fixes):** B-21 e B-22 (build 13:53), B-23, B-24, B-25, B-26
  (build 15:01) e B-27 (build 15:09) — todos VALIDADOS no tablet. Checks static/contract/unit
  (144)/base_visual PASS.
- **Validação do tablet encerrada; sem pendências abertas.**
