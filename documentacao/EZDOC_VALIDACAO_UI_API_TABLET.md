# EZ-Doc — Validação UI × protótipo × API mocado no TABLET (SM-X610)

Validação dirigida pelo agente no tablet físico **Samsung Galaxy Tab S9 FE+ (`SM-X610`,
`192.168.0.51:44959`)**, em **paisagem (2560×1600, densidade 369)**, seguindo
`EZDOC_PROCESSO_TESTES.md`: agente opera o aparelho ao vivo com
`device_ctl.py --serial 192.168.0.51:44959`, sessão preservada da Mariana (um único login
após DeviceUnlock), sem sleeps fixos, com scroll em todas as telas e evidências em
`audience-management-app/quality/screenshots/manual-2026-12-18/tab-*.png`.

- **APK instalado no tablet:** 0.5.0 / versionCode 5000, build 18/12 12:49
  (`lastUpdateTime=2026-12-18 12:50:54`). Inclui B-12..B-20 e R-10 (anexo/câmera reais do
  chat); **não inclui** B-21 (`systemBars`) nem B-22 (`EzQuote`), que aguardam rebuild.
- **Checks de código:** `audit_static` PASS, `contract_check` PASS, `unit_inventory` PASS
  (**143 testes**), `base_visual_check` PASS (inclui nova checagem B-22).
- **Escopo desta rodada:** UI × protótipo V4 em paisagem, componentes/funções, funcionalidades
  e correspondência com o REST API mocado, incluindo os ajustes do desenvolvimento (R-08 sem
  catálogo, R-09 WhatsApp em vez de SMS, R-10 anexo/câmera reais no chat, regra de equipe
  advogado OU preposto, chat F2).

## 1) UI de acordo com o protótipo V4 (paisagem / wide)

| Tela / componente | Verificação no tablet | Resultado / evidência |
|---|---|---|
| Login T01 | Duas colunas: arte/court à esquerda, formulário de 414 dp à direita, CPF/Senha, Entrar | **OK** — `tab-login.png` |
| Shell wide T09 | Sidebar fixa (225 dp) com Início, Pauta, Ofertas, Financeiro, Chat, Meus contatos, Meu perfil, Sair; top bar com marca/título/tema/sino (sem avatar, perfil no menu) | **OK** — `tab-home.png` |
| Início T10/T11 | Saudação, hero "Próximo compromisso", calendário à direita, Pauta de hoje + Acesso rápido em 2 colunas | **OK** — `tab-home.png` |
| Tema | Claro → Escuro → Claro pelo botão do topo, sem recriar tela e terminando em Claro (regra 8) | **OK** — `tab-home-escuro.png`, `tab-home-claro.png` |
| Pauta T12/T13 | Coluna esquerda: alerta "Sem presença confirmada", semana, lista por dia; direita: calendário do mês + "Próximos dias"; rolagem funciona | **OK** — `tab-pauta.png`, `tab-pauta-scroll.png` |
| Detalhe do compromisso T14/T15 | Duas colunas: dados/processo/data/local/honorários/orientações à esquerda; Atendimento, check-in, equipe, participantes e presenças à direita | **OK** — `tab-evento-detalhe.png`, `tab-evento-scroll.png`, `tab-evento-ata.png` |
| Contatos T20 | Lista em tabela larga: contagem, "Adicionar contato", busca, filtro de status, linhas com iniciais/nome/CPF mascarado/status, "Carregar mais" | **OK** — `tab-contatos.png`, `tab-contatos-scroll.png` |
| Ficha do contato T22/T23 | Cabeçalho + dados em duas colunas (CPF/telefone/e-mail/localidade/OAB/especialidade), documentos e pedido à direita, ações Remover/Voltar | **OK** — `tab-ficha-renata.png`, `tab-ficha-scroll.png` |
| Consulta CPF / Novo cadastro T24 | Consulta em duas colunas (form CPF + regras "Conta única"); "Novo cadastro" com cabeçalho e "Consultar outro CPF" na mesma linha, campos à esquerda e ações à direita | **OK** — `tab-consulta-cpf.png`, `tab-novo-cadastro.png`, `tab-novo-cadastro-scroll.png` |
| Ofertas T27/T28 | Cartões de oferta lado a lado em 2 colunas com contagem regressiva ticando (25:39→25:38); "Ofertas disponíveis" e "Histórico" na mesma linha | **OK** — `tab-ofertas.png` |
| Histórico de ofertas T29 | 5 abas (Todas/Abertas/Aceitas/Recusadas/Expiradas) em uma linha, linhas largas com status/ações; filtros funcionando | **OK** — `tab-historico.png`, `tab-historico-filtros.png` |
| Equipe (oferta/evento) T14/T15 | Editor em duas colunas: contatos com papéis à esquerda; resumo Advogados/Prepostos/executores e ações à direita | **OK** — `tab-equipe-oferta.png`, `tab-equipe-oferta-preenchida.png`, `tab-equipe-revisao.png` |
| Diálogos | Diálogos de revisão/confirmação em largura de tabela com Cancelar/Confirmar em linha; **porém** o bloco de citação mostrou tarja cinza à direita no diálogo de revisão (ver B-22) | **B-22 encontrado** — `tab-dialog-tarja.png` |
| Presença T36 | Duas colunas: mapa/finalidade/legenda/coordenadas à esquerda; dados do compromisso e Confirmar check-in à direita | **OK** — `tab-location.png`, `tab-location-scroll.png`, `tab-location-dentro.png`, `tab-checkin-recibo.png` |
| Ata T18 | Duas colunas: dados do compromisso + "Pendências de ata" à esquerda; "Documento da audiência"/arquivo/foto/enviar à direita | **OK** — `tab-ata-envio.png` |
| Financeiro T30/T31 | Totais "A receber R$ 330,00" e "Recebido R$ 480,00" lado a lado; "Lançamentos" + abas na mesma linha; comprovante em duas colunas (recibo à esquerda, ações à direita) | **OK** — `tab-financeiro.png`, `tab-comprovante.png` |
| E-mail de comprovante T32 | Prévia larga com item/total, e-mail e ações Cancelar/Solicitar envio | **OK** — `tab-email-comprovante.png` |
| Perfil T09/T34 | Duas colunas: dados pessoais/"Meus dados e documentos" à esquerda; Aparência, Meus contatos, Sessões e dispositivos, Notificações e entrega (assuntos inline) e Sair da conta à direita | **OK** — `tab-perfil.png`, `tab-perfil-scroll.png` |
| Sessões e dispositivos | Lista larga com sessão atual + outras sessões (Web/Chrome, Android, iOS) e Encerrar; diálogo "Encerrar sessão?" | **OK** — `tab-sessoes.png` |
| Central de notificações T33 | Lista larga com contagem de não lidas, itens e "Marcar todas como lidas"; estado vazio "Tudo em dia" | **OK** — `tab-notificacoes.png`, `tab-notificacoes-tudo-em-dia.png` |
| Chat T37/T38 | Duas colunas: lista de conversas (com contadores de não lidas) à esquerda e conversa/estado vazio à direita; conversa aberta ocupa a área com composer com clipe/câmera/campo/enviar | **OK** — `tab-chat-lista.png`, `tab-chat-conversa.png` |
| Teclado (B-21) | No APK 12:49 o teclado ainda encolhe/empurra a UI (safeDrawing inclui IME); correção `systemBars` aguarda rebuild | **B-21 pendente** — `tab-chat-teclado.png` |

Ressalvas intencionais já conhecidas (não são divergências): sem tela de catálogo (R-08),
recuperação sem SMS e com WhatsApp (R-09/D-19), chat na F2, anexo/câmera reais como anexo
(R-10), equipe com advogado OU preposto, ações de comprovante "Compartilhar" (nunca
"Imprimir").

## 2) Todos os componentes da UI e suas funções

- **Navegação/shell:** sidebar navega para todas as rotas (Início, Pauta, Ofertas, Financeiro,
  Chat, Meus contatos, Meu perfil) e mantém sessão; top bar tema alterna Claro/Escuro; sino abre
  a central; Voltar empilha corretamente; barra de rolagem/longe funciona em todas as telas.
- **Listas e cartões:** contatos com busca/filtro/paginação "Carregar mais"; Pauta com alerta +
  semana + dias + calendário + próximos dias; ofertas com contador regressivo; histórico com
  abas e filtros; notificações com "Carregar mais" e "Marcar todas como lidas"; caixa de
  e-mail com prévia e envio.
- **Formulários:** login (CPF mascarado/senha), consulta CPF (máscara + consulta), novo
  cadastro com campos e ações, registro de justificativa/observação.
- **Diálogos:** revisão de equipe/oferta, confirmar check-in, concluir atendimento, encerrar
  sessão, recusar oferta, descartar alterações, confirmação de e-mail — todos abrem, cancelam e
  confirmam corretamente (B-22 afeta só o visual da citação no tablet).
- **Seleções de papel/abas/switch:** menu de papel (Não participa/Advogado/Preposto) funciona
  na linha do contato; abas de histórico; opções de aparência; assuntos de notificação.
- **Anexos/câmera (R-10):** testados no tablet — ver seção 3.

## 3) Funcionalidades (comportamento observado no tablet, sessão única da Mariana)

- **Login/T03:** app abriu com DeviceUnlock (BiometricPrompt do sistema); Voltar → "Entrar com
  senha" → login Mariana em paisagem; sessão mantida em todos os fluxos seguintes.
- **Ofertas/T27/T28/T29:** "Audiência cível" aberta; equipe definida (Ana=Preposto,
  André=Advogado) → revisão mostrando "Mariana Costa · correspondente / André Pereira ·
  advogado executor / Ana Oliveira · preposto executor" → aceite → status "Aceita" + aviso
  "Oferta aceita e incluída na pauta."; "Ver compromisso" abriu o detalhe criado; histórico
  filtrou corretamente (Aceitas/Recusadas vazias antes do aceite, Abertas com as 2 ofertas,
  Expiradas com a trabalhista, Todas com as 3).
- **Equipe/T15 (B-18):** no compromisso criado, removida Ana (advogado só) → revisão "Deixará de
  participar deste compromisso / Ana Oliveira" → "Salvar equipe" → detalhe com Presenças
  **0 de 2** (Ana fora, Mariana + André), confirmando a regra advogado OU preposto e a correção
  do mock.
- **Localização/check-in/T36:** em "Consulta de autos", "Fazer check-in" abriu finalidade;
  "Permitir localização" mostrou "Dentro do perímetro", 42 m do local · raio 300 m, "Você ·
  42 m", "Sua posição", "Atualizar localização"; confirmação abriu diálogo; recibo exibiu
  "Check-in realizado com sucesso", "Presença registrada em 18 de dez · 08:52", coordenadas
  registradas e distância 42 m/precisão 5 m.
- **Contatos/T20–T24:** 9 contatos com pendência primeiro (Renata), busca/filtro, "Carregar
  mais" revelou Isabela/João; Renata abriu com CPF/telefone/e-mail mascarados, OAB,
  especialidade, Notificações/Documentos e pedido de complementação; "Adicionar contato" abriu
  consulta de CPF; CPF novo `111.444.777-35` abriu "Novo cadastro" com dados mascarados e
  "Enviar para análise".
- **Ata/T18:** detalhe de "Audiência de instrução" mostrou "Ata pendente" e "Enviar ata";
  tela de envio com "Documento da audiência", "Pendências de ata" (Audiência de conciliação
  trabalhista 17/12 07:30) e ações Selecionar arquivo/Tirar foto/Enviar ata.
- **Financeiro/T30–T32:** totais 330/480; "Lançamentos" em uma linha com abas; "Diligência ·
  Cartório" (lançamento 302, R$ 220) abriu comprovante com Serviço/Data/Processo/Favorecido;
  "Compartilhar comprovante" abriu o chooser do sistema (`com.android.intentresolver`) e ao
  voltar exibiu "Tela de compartilhamento aberta. Escolha onde enviar."; "Solicitar por e-mail"
  abriu "Comprovante por e-mail" com contato1@example.com e ações.
- **Chat/T37/T38 + R-10:** lista com 2 não lidas e conversa por assunto; "Atendimento geral"
  abriu a conversa; **anexo real** via DocumentsUI (`ezdoc_anexo_teste.pdf`, 10,04 kB em
  Downloads) → bandeja com nome e "Remover arquivo" → bolha enviada (`Enviada`); **foto real**
  via permissão `CAMERA` ("While using the app") → câmera do sistema (`com.sec.android.app.camera`,
  shutter "Take picture") → `foto-1797612550814.jpg` na bandeja → bolha enviada. Evidências:
  `tab-chat-anexo-bandeja.png`, `tab-chat-anexo-enviado.png`, `tab-chat-camera-bandeja.png`,
  `tab-chat-camera-enviada.png`.
- **Perfil/Sessões/Notificações/T33/T34:** perfil em duas colunas; Aparência Claro/Escuro;
  assuntos e permissão inline; Sessões encerrou Android (diálogo → lista sem Android); central
  marcou todas como lidas → "Tudo em dia".
- **Teclado (B-21):** abrir o teclado no chat no APK 12:49 ainda comprime a IR (sidebar perde
  itens inferiores); `tab-chat-teclado.png`; aguarda rebuild com `WindowInsets.systemBars`.

## 4) UI × REST API mocado

| Fluxo | API mock / contrato | Observado na UI do tablet |
|---|---|---|
| Sessão/login | `POST /auth/login` (Mariana), sessão restaurada do armazenamento nativo | Home "Olá, Mariana!", dados da conta do seed |
| Ofertas | `GET /offers` (2 disponíveis), `POST /offers/{id}/accept` (equipe + evento criado), histórico | 2 cartões iniciais (R$170 Audiência cível 19/12 15:00; R$210 Diligência cartorária 20/12 09:30), contador 30 min; aceite gerou evento `5012516-21.2026.8.13.0024` Agendado R$170; histórico passou a mostrar Aceita + demais |
| Equipe | `POST /events/{id}/team` com regra advogado OU preposto | removida Ana → 200 refletido em Presenças 0 de 2 e histórico; sem "compromisso mudou" |
| Presença/check-in | Localização simulada 42 m / raio 300 m; `POST /events/{id}/checkin` | "Dentro do perímetro", 42 m, recibo com horário 08:52 e coordenadas -19.925314, -43.935838; evento passa a Confirmada |
| Contatos | `GET /people` (9), paginação, `GET /people/{id}`, consulta CPF | 9 contatos, Renata com CPF •••.000.007-•• e pedido de complemento; CPF novo abriu cadastro |
| Ata | `GET /events/{id}` (ata pendente), pendências | Ata pendente + Audiência de conciliação trabalhista pendente |
| Financeiro | `GET /payments` (330 a receber / 480 recebido), `POST /mail-requests` | Totais 330,00/480,00; 3 lançamentos (180 pendente, 220 pago, 150/260 conforme seed); comprovante 302; e-mail do cadastro contato1@example.com |
| Notificações | central/notificações do seed + ações de leitura | 16 não lidas após ações da sessão; abrir itens/“Marcar todas” zerou para "Tudo em dia" |
| Chat/anexos | `GET /chat/threads`, `GET/POST /chat/threads/{id}/messages` com anexo | conversa geral e por compromisso; anexo `ezdoc_anexo_teste.pdf` e foto `foto-…jpg` enviados como anexo na bolha |

Conferido também que o tablet executa o **mesmo contrato mock** do celular (mesmos valores de
seed, mesmos textos de estado e mesmas respostas de erro), sem divergência de dados.

## Bugs encontrados nesta rodada no tablet

- **B-22 (novo, tablet):** tarja cinza à direita do resumo no diálogo de revisão da equipe —
  `EzQuote` não preenchia a largura com a superfície; o fundo `c.border` sobrava em tela larga.
  **Corrigido no código** (`EzPieces.kt`: `fillMaxWidth()` + barra esquerda de 3 dp; auditoria
  em `base_visual_check`) — aguardando rebuild para revalidar no tablet.
- **B-21 (herdado do celular):** teclado comprime a UI no APK 12:49 (`WindowInsets.safeDrawing`
  inclui IME em `bottomInset`). **Corrigido no código** (`WindowInsets.systemBars` em `App.kt`)
  — aguardando rebuild para revalidar no tablet.

## Evidências
Todas em `audience-management-app/quality/screenshots/manual-2026-12-18/` com prefixo `tab-`:
`tab-login`, `tab-home`, `tab-home-escuro`, `tab-home-claro`, `tab-pauta`, `tab-pauta-scroll`,
`tab-evento-detalhe`, `tab-evento-scroll`, `tab-evento-ata`, `tab-contatos`,
`tab-contatos-scroll`, `tab-ficha-renata`, `tab-ficha-scroll`, `tab-consulta-cpf`,
`tab-novo-cadastro`, `tab-novo-cadastro-scroll`, `tab-ofertas`, `tab-historico`,
`tab-historico-filtros`, `tab-equipe-oferta`, `tab-equipe-oferta-preenchida`,
`tab-equipe-revisao`, `tab-oferta-aceita`, `tab-equipe-atualizada`, `tab-dialog-tarja`,
`tab-location`, `tab-location-scroll`, `tab-location-dentro`, `tab-checkin-dialogo`,
`tab-checkin-recibo`, `tab-financeiro`, `tab-comprovante`, `tab-compartilhar`,
`tab-email-comprovante`, `tab-chat-lista`, `tab-chat-conversa`, `tab-chat-anexo-bandeja`,
`tab-chat-anexo-enviado`, `tab-chat-camera-bandeja`, `tab-chat-camera-enviada`,
`tab-chat-teclado`, `tab-perfil`, `tab-perfil-scroll`, `tab-sessoes`, `tab-notificacoes`,
`tab-notificacoes-tudo-em-dia`, `tab-ata-envio`.

## Revalidação pós-rebuild — APK 18/12 13:53 (instalado 13:54 no tablet e celular)

- **Build:** Android release 13:52–13:53 (0 erros), inclui B-21 (`WindowInsets.systemBars` em
  `App.kt`) e B-22 (`EzQuote` com `fillMaxWidth` + barra esquerda de 3 dp). Tablet
  `lastUpdateTime 13:54:19`; celular `13:54:08`; web `webApp.wasm` 14.446.085 bytes publicado.
- **B-22 — VALIDADO no tablet:** diálogo de revisão da equipe ("Audiência cível · 19 de dez às
  15:00") agora mostra o resumo em 3 linhas com **apenas a barra vertical cinza fina à
  esquerda** e o restante na superfície clara, sem tarja cinza à direita; botões Cancelar /
  Aceitar oferta íntegros. Evidência: `tab-B22-dialogo-corrigido.png` (comparar com
  `tab-dialog-tarja.png` do bug).
- **B-21 — VALIDADO no tablet:** com o teclado aberto no chat, todos os bounds permaneceram
  idênticos aos de teclado fechado (sidebar com Meu perfil/Sair, top bar, header, composer em
  `[901,1471][2289,1581]` e Enviar em `[2361,1501][2407,1547]`); o teclado sobrepõe a UI sem
  empurrar/encolher. Evidência: `tab-B21-teclado-corrigido.png`.
- **B-21 — VALIDADO no celular:** no chat, com teclado aberto, top bar/header/composer/Enviar
  mantiveram os mesmos bounds (`EDIT [372,2033][852,2177]`, Enviar `[945,2073][1005,2133]`,
  nav inferior em `y=2321`); nenhuma tela em branco nem compressão. Evidência:
  `phone-B21-teclado-corrigido.png`.
- **Checks de código:** static/contract/unit (143)/base_visual PASS.
- **Conclusão:** validação do tablet (UI×protótipo, componentes, funcionalidades e API mocado)
  concluída e os dois defeitos abertos (B-21 e B-22) revalidados nos aparelhos.

## Rodada exaustiva (18/12 ~14:10) — em andamento

- Auditoria completa pedida pelo Rocco (todos os 5 logins, telas T01–T38, componentes, estados
  vazios/erro/carregando, presets mock e API mocado) em execução no tablet.
- Já validados no APK 13:53: validação de login vazio (`Informe um CPF válido.` / `Informe sua
  senha.`), senha incorreta (`CPF ou senha incorretos...`), login Mariana, **Pedro** (T05 primeiro
  acesso em paisagem: validação de 8 caracteres, nova senha + confirmação, Home do Pedro com
  "Audiência de acordo 12:00 Preposto executor"), **Renata** (T08 "Atualização de cadastro",
  Pedido em aberto, Responder exigência e formulário de complementação com validação
  "Selecione um documento para continuar.").
- **B-23 encontrado (R-11):** os seletores de arquivo/câmera fora do chat (RequestForm, Ata,
  TransferScreen) ainda usavam lista fictícia; corrigido no código para usar o seletor/câmera
  reais em todo o app; aguardando rebuild (`tab-renata-seletor.png` como evidência do bug).
- Restante da rodada exaustiva pendente (Paulo/Bruna, T02/T03/T06/T07, telas/estados/presets).

## Rodada exaustiva — atualização 18/12 ~14:45 (em andamento)

- **Logins (todos os 5):** Mariana, Pedro (T05 primeiro acesso com validação e nova senha),
  Renata (T08 complementação), Paulo (T08 reprovado), Bruna (T08 suspenso) — OK; login vazio,
  senha inválida e rate limit OK.
- **T02/T03/T06/T07:** version_mismatch/policy_missing/unavailable; DeviceUnlock normal com
  BiometricPrompt cancelado → Desbloquear/Entrar com senha; recuperação WhatsApp/E-mail (B-19/B-20),
  código inválido, código correto, nova senha com mismatch e sucesso — OK.
- **Pauta:** navegação de meses, próximos dias, dia vazio (Sem compromissos), Hoje — OK.
- **Presença:** mediação online (Confirmar presença/diálogo/recibo), cobertura 2 colunas (T35),
  check-in GPS 42m/300m/recibo, encerramento (T17) com ausente — OK.
- **Ofertas/Financeiro/Notificações/Entrega/Consulta CPF:** recusa/expiração de oferta,
  solicitação de e-mail com protocolo PR-2026001, notificação abrindo oferta, marcar todas → Tudo
  em dia, Simular toque abrindo oferta, ficha de Paulo reprovado — OK.
- **Bugs abertos corrigidos no código aguardando rebuild:** B-23 (seleção/câmera reais em todo o
  app — R-11) e B-24 (`EzBlockingState` com scroll no tablet). Evidências:
  `tab-renata-seletor.png`, `tab-renata-enviado.png`.
- **Pendências:** ver lista em `EZDOC_VALIDACAO_STATUS_RETOMADA_TABLET.md` (RequestForm/Ata reais,
  Chat completo, presets de erro/push/GPS externos/chat_off/revoke, financeiro restante,
  contatos restantes, base visual e API mocado).

## Revalidação build 15:01 (18/12/2026 ~19:25) — B-23, B-24, B-25, B-26

- **B-23 VALIDADO (RequestForm e Ata):** "Selecionar arquivos" abre o DocumentsUI real; PDF
  `ezdoc_anexo_teste.pdf` anexado como "Selecionado" com Remover; "Tirar foto" abre a câmera real
  (`com.sec.android.app.camera`); "Selecionar arquivo" da Ata abre o DocumentsUI real
  (`tab-B23-B24-renata-real.png`, `tab-B23-renata-camera.png`).
- **B-24 VALIDADO:** após anexar, scroll da ficha da Renata exibe "Enviar para análise" alcançável.
- **B-25 VALIDADO (exceto chat — B-27):** login Lucas Almeida 100.000.017-67/123456; Home,
  Pauta, Ofertas, Financeiro, Contatos e Central vazios ("Sem compromissos agendados", "Sem
  compromissos", "Nenhuma oferta disponível", "Financeiro indisponível", "0 contatos / Nenhum
  contato adicionado", "Tudo em dia / Nenhuma notificação").
- **B-26 VALIDADO:** `checkin_fail` com localização: 1ª tentativa "Não foi possível registrar o
  check-in. Tente novamente."; retry "Check-in realizado com sucesso"
  (`tab-B26-checkin-fail-1.png`, `tab-B26-checkin-fail-2.png`).
- **B-27 (novo, encontrado no B-25):** chat geral do Lucas mostrava mensagens semeadas da
  Mariana; corrigido no mock (`visibleChatMsgs`/`generalSeedMaxId`, oculta seeds para uid != 1;
  teste atualizado) — **aguardando rebuild** para revalidar o chat vazio do Lucas e fechar o goal.

## Revalidação B-27 — build 15:09 (18/12/2026 ~19:55)

- Instalado nos 2 devices (celular 15:10:38, tablet 15:10:49) e web publicado (wasm 14.435.525
  bytes, 200/application/wasm/no-store). No tablet, Lucas Almeida → Chat → Atendimento geral
  abre **sem mensagens semeadas da Mariana** (`tab-B27-lucas-chat-vazio.png`). B-25 completo.
- Todos os defeitos B-21..B-27 validados no tablet; validação encerrada.
