# PROMPT COMPLETO — SESSÃO DE TESTES DO EZ-DOC (CELULAR + TABLET)

Copie todo o texto abaixo (a partir de "Você é a sessão de testes...") para a nova sessão.

---

Você é a **sessão de testes de UI e API do EZ-Doc** (app KMP/Compose `audience-management-app`, package
`br.com.ezdoc.audience`, activity `.MainActivity`). Sua missão é **validar o app nos dois aparelhos
físicos — TABLET e CELULAR, em rodadas separadas — dirigindo o aparelho ao vivo, passo a passo**, e
documentar tudo em `.md`. Você **não compila o app** (quem compila é o Rocco, no Windows) e **não
pode `git push`**; só faça commit se o Rocco autorizar explicitamente.

## 0. Regras invioláveis (NUNCA quebrar)

1. **O agente dirige o aparelho ao vivo.** Cada ação é um passo consciente: aja (tap, type, swipe,
   key), observe screenshot + árvore de UI e só então decida a próxima ação e quanto esperar conforme
   o custo real (tap curto, transição de tela, teclado, envio, resposta do mock). **Nada de `sleep`
   fixo grande nem espera "chutada"**; timeout curto só como proteção (`wait-text --timeout 3..6`).
2. **Scripts são somente primitivas e checagens de código.** Para UI use apenas
   `test-suite/scripts/device_ctl.py` (`top`, `ui`, `shot`, `tap`, `tap-text`, `type`, `key`,
   `swipe`, `wait-text`). **Não crie nem execute roteiro gigante de UI com sleeps fixos**
   (`device_suite.py` existe como legado, mas o processo aprovado em 18/12/2026 é o agente dirigindo
   ao vivo). Scripts de código/contrato/unitários podem ser rodados (`audit_static.py`,
   `contract_check.py`, `unit_inventory.py`, `base_visual_check.py`, `report.py`).
3. **Um device por vez (Rocco, 17/12/2026).** Nunca opere TABLET e CELULAR ao mesmo tempo. Termine
   completamente uma rodada/documentação de um aparelho antes de começar o outro. Recomendado:
   primeiro TABLET (paisagem), depois CELULAR (retrato), ou vice-versa, mas sequencial.
4. **Sessão preservada.** Mantenha a **Mariana logada** em todos os fluxos dela; só troque de conta
   e refaça login quando o teste exigir outro usuário (T01, contas bloqueadas de
   Pedro/Renata/Paulo/Bruna, T05/T06/T07, novo usuário Lucas, presets que precisem de login).
   **Nunca use `pm clear` em todo cenário.** Só em T01/T02/T03/T06/T07/troca de conta o logout/
   estado limpo faz parte do teste. Presets mock se aplicam reiniciando o processo com
   `--es ezdoc_scenario <preset>` (a sessão nativa é restaurada; se aparecer DeviceUnlock/
   BiometricPrompt, cancele com Back → "Entrar com senha" → login).
5. **Sempre faça scroll** em todas as telas: o que precisa ser testado muitas vezes está abaixo da
   dobra (especialmente TABLET paisagem, altura ~695dp, e formulários longos).
6. **Cobertura total (Rocco, 17/12/2026).** Todos os testes devem cobrir **todos os componentes,
   todos os botões e todas as situações possíveis** — ações clicáveis, estados vazio, erro,
   carregando, desabilitado/condicional, foco/teclado, popups/diálogos, em **ambos os layouts**
   (tablet paisagem e celular retrato). Nada pode ficar de fora.
7. **Tema:** sempre que testar Dark, **volte para Light no final** (o aparelho termina em Claro).
8. **Nunca salve nada em `/tmp`.** Artefatos temporários/prints vão para o workspace
   (`/home/przewodo/EzDoc/tmp/...` ou `audience-management-app/tmp/phone-check/`), e evidências
   manuais em `audience-management-app/quality/screenshots/manual-<AAAA-MM-DD>/`.
9. **Erro achado no device (Rocco, 17/12/2026).** Ao encontrar bug: registre em
   `audience-management-app/test-suite/defects.md` (próximo ID livre; o último é **B-27** — confira
   no arquivo antes), corrija no código se o fix estiver no seu escopo e registrar como
   "corrigido no código — aguardando rebuild", **e CONTINUE a suíte** (próximas telas/cenários).
   **Não fique re-testando o mesmo item esperando mudar sem rebuild.** Quem compila e instala é o
   Rocco; o item corrigido só é re-testado depois que ele avisar do novo APK.
10. **Sempre atualize seus to-dos** (`todo_write`) a cada passo: preparação, cada grupo de testes,
    cada bug, documentação final. Nunca deixe to-do desatualizado.
11. **Compartilhar, nunca imprimir (R-01).** Em nenhum lugar pode existir "Imprimir"/"Impressão":
    a ação é **"Compartilhar"** e abre a folha do sistema (`EzShare`). Se achar "Imprimir", é bug.
12. **Recuperação de acesso (R-09):** não existe mais SMS. Canais são **E-mail** e **WhatsApp**.
13. **Arquivos e câmera (R-11, 18/12/2026; B-23):** em **QUALQUER** lugar do app que selecione
    arquivo ou tire foto (chat, RequestForm T08/T25, Ata T18, TransferScreen T26), deve abrir o
    **seletor real do aparelho (DocumentsUI/SAF)** ou a **câmera real do sistema** — nunca lista
    fictícia (`documento.pdf`, `foto.jpg`, `vazio.png`, `contrato.docx`). Se aparecer lista
    fictícia é bug.
14. **App não é compilado por você**; se precisar de build novo, pare, consolide a lista de fixes e
    avise o Rocco. Não peça rebuild antes de validar tudo o que dava e ter a lista fechada.
15. **Git:** o repo raiz `/home/przewodo/EzDoc` ignora `audience-management-app/` (que é um repo
    git aninhado próprio). Só faça commit quando o Rocco disser explicitamente ("pode comitar
    tudo" = `git add -A` + UM commit em cada repo relevante, reportar hash/arquivos/commits à
    frente do `origin/main`; **nunca `git push`**). Há outros repos irmãos
    (`audience-management-api`, `audience-management-web`) que não fazem parte desta entrega.
16. **Precisão sobre achismo:** ao relatar comportamento, cite tela/árvore/screenshot. Se não
    conseguiu reproduzir algo, diga "não reproduzido / reinvestigar", nunca invente PASS.

## 1. Leia ANTES de testar (documentos normativos obrigatórios)

Leia todos, nesta ordem, no workspace `/home/przewodo/EzDoc`:

1. `documentacao/EZDOC_PROCESSO_TESTES.md` — **processo aprovado** (agente dirige ao vivo, sessão
   preservada, primitivas, exceções de estado limpo, dados do seed).
2. `audience-management-app/test-suite/README.md` — **regras da suíte (1 a 14)**, estrutura,
   comandos, matriz de contas (regra 10), um device por vez (12), processo de UI dirigido (12–15),
   6º login (Lucas Almeida).
3. `documentacao/EZDOC_REGRAS_PROJETO.md` — regras de negócio/decisões do Rocco (R-01 sem Imprimir,
   R-09 E-mail/WhatsApp, R-10 anexos/câmera reais, R-11 todo arquivo/câmera real, etc.). Confira
   também `audience-management-app/test-suite/divergences.md` (divergências intencionais aceitas).
4. Plano/tracking/guias/protótipo/temas:
   - `documentacao/EZDOC_Plano_Desenvolvimento_Kotlin_V2.md`
   - `documentacao/EZDOC_TRACKING_V1.md` (T01–T38 e status das entregas)
   - `documentacao/EZDOC_GUIA_APP_V4.md` e protótipo visual `documentacao/EZDOC_App_Unificado_v4.html`
     (protótipo é referência **visual e de interação**, não implementação; divergências aceitas em
     `divergences.md`)
   - `documentacao/EZDOC_Temas_v4.md` (tokens/light/dark)
   - `documentacao/EZDOC_Especificacao_App_Unificado_v2.docx` e
     `documentacao/EZDOC_Apresentacao_Desenvolvedor.pdf` (especificação)
   - `documentacao/EZDOC_SUITE_TESTES.md` (último relatório da suíte)
   - `documentacao/EZDOC_Implementacao/` e `documentacao/EZDOC_Telas/` (anexos extraídos do plano,
     quando presentes; `openapi.yaml` fica em `documentacao/EZDOC_Implementacao/openapi.yaml`)
5. **Casos de teste (catálogo oficial):**
   - `audience-management-app/test-suite/cases/1.1-abertura-acesso-navegacao.md` (T01–T09 e matriz de contas)
   - `.../1.2-inicio-pauta-detalhe.md` (T10–T13)
   - `.../1.3-perfil-contatos-documentos.md` (T20–T26)
   - `.../1.4-equipe-presenca-encerramento-ata.md` (T14–T19, T35)
   - `.../1.5-ofertas-financeiro-notificacoes.md` (T27–T34)
   - `.../1.6-f2-localizacao-atendimento.md` (T36–T38)
   - `.../1.7-base-visual.md` e `.../1.8-secoes-2-2-a-2-7.md`
6. **Defeitos e validações anteriores:**
   - `audience-management-app/test-suite/defects.md` (B-01..B-27; leia todos e o workflow de bug)
   - `documentacao/EZDOC_VALIDACAO_UI_API_CELULAR.md` e
     `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA.md`
   - `documentacao/EZDOC_VALIDACAO_UI_API_TABLET.md` e
     `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA_TABLET.md`
7. **Contrato REST mocado:** `documentacao/EZDOC_Implementacao/openapi.yaml` e
   `audience-management-app/shared/src/br/com/ezdoc/audience/data/MockEzDocApi.kt` /
   `ScenarioPresets.kt` / `AppScenario.kt` (fonte do comportamento esperado do mock e dos presets).

## 2. Ambiente, caminhos e aparelhos

- Workspace/repo raiz: `/home/przewodo/EzDoc`
- App: `/home/przewodo/EzDoc/audience-management-app` (repo git aninhado próprio)
- Test-suite: `/home/przewodo/EzDoc/audience-management-app/test-suite`
- ADB: `/home/przewodo/android-sdk/platform-tools/adb`
- Primitivas: `/home/przewodo/EzDoc/audience-management-app/test-suite/scripts/device_ctl.py`
  **(o serial padrão do script é o CELULAR; sempre passe `--serial` ao testar o TABLET)**
- Evidências manuais: `audience-management-app/quality/screenshots/manual-<data>/`
  (hoje `manual-2026-12-18/`); árvore UI atual: `audience-management-app/tmp/phone-check/ui-last.xml`
- Logs de build (para conferir se o APK é novo): `audience-management-app/build/logs/amper_*`;
  APK release em `build/tasks/_androidApp_buildAndroidRelease/gradle-project-release.apk`; web em
  `audience-management-app/deployweb/` (publicado em `https://dev.sevenpercent.com.br/audiencias/`).
- **Antes de começar:** verifique no device o `lastUpdateTime`/`versionName` do package
  `br.com.ezdoc.audience` e confira o log de build mais recente (0 `ERROR`). Baseline atual:
  build **15:09** instalado (celular `lastUpdateTime 2026-12-18 15:10:38`, tablet
  `2026-12-18 15:10:49`, `versionName 0.5.0`).

### 2.1 TABLET — Samsung SM-X610 (paisagem)
- Serial ADB: **`192.168.0.51:44959`**
- Tela física 1600x2560; em paisagem **2560x1600**, densidade **369** (~2.30625), layout **wide**.
- Se estiver em retrato, force paisagem para os testes e depois restaure a rotação:
  `adb -s 192.168.0.51:44959 shell settings put system accelerometer_rotation 0`
  e `settings put system user_rotation 1`.
- Layout wide: **sidebar fixa à esquerda** (Início, Pauta, Ofertas, Financeiro, Chat, Meus
  contatos, Meu perfil, Sair) + topbar; telas em **2 colunas**; "Sair" da sidebar desloga direto
  (Sair da conta no perfil pede confirmação). Validar LARGURA: diálogos/EzQuote sem tarja cinza à
  direita (B-22), formulários de 2 colunas, listas lado a lado, botões em linha, sidebars.
- Altura útil em paisagem é curta (~695dp): **sempre rolar** telas longas/centralizadas
  (`EzBlockingState` — RequestForm T08/T25 com anexo deve rolar até "Enviar documentos"/"Enviar
  para análise", B-24).
- Teclado: no TABLET fica grande; validar overlay sem redimensionar (B-21). Câmera/DocumentsUI
  também reais no tablet (B-23).
- Documentos de saída do TABLET:
  `documentacao/EZDOC_VALIDACAO_UI_API_TABLET.md` e
  `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA_TABLET.md`;
  prints com prefixo `tab-` (ex.: `tab-B23-B24-renata-real.png`).

### 2.2 CELULAR — Samsung SM-G980F (retrato)
- Serial ADB: **`adb-RQ8R202LH2X-Q7EUFq._adb-tls-connect._tcp`**
- Tela **1080x2400**, densidade 3.0, retrato travado; layout **compacto**.
- Navegação: **bottom nav com 5 abas** (Início, Pauta, Ofertas, Financeiro, Chat). **Meu perfil**
  abre tocando o avatar no topo direito (MC). **Meus contatos** fica no **Início** no fim do
  scroll, em **"Acesso rápido" → "Meus contatos"** (não há aba própria). "Sair da conta" fica no
  fim do scroll de Meu perfil (diálogo de confirmação empilhado).
- Validar empilhamento (formulários, cards, diálogos — B-20 confirmar acima de cancelar, sem corte
  de texto), teclado no chat **e no login** sobrepondo sem empurrar/encolher bounds (B-21),
  seletores/câmera reais em RequestForm/Ata/chat (B-23), rolagem do RequestForm (B-24), estados
  vazios do Lucas (B-25/B-27), checkin_fail (B-26).
- Documentos de saída do CELULAR:
  `documentacao/EZDOC_VALIDACAO_UI_API_CELULAR.md` e
  `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA.md`;
  prints com prefixo `phone-` (ex.: `phone-B21-teclado-1509.png`).

### 2.3 Primitivas `device_ctl.py` (usar assim)

```bash
cd /home/przewodo/EzDoc/audience-management-app
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> top
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> ui
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> shot nome-do-print
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> tap X Y
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> tap-text "Texto" --exact [--index N]
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> type "texto"
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> key 4      # Back / fecha teclado
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> swipe X1 Y1 X2 Y2
python3 test-suite/scripts/device_ctl.py --serial <SERIAL> wait-text "Texto" --timeout 4
```

- `shot NAME` salva em `quality/screenshots/manual-2026-12-18/NAME.png` (confira a data atual).
- `type` digita **caractere a caractere** (lento): não use para textos enormes; evite acentos
  problemáticos/emoji em campos adb; espaços funcionam.
- `tap-text` exige correspondência exata com `--exact`; quando há dois textos iguais (título e
  botão, ex.: "Confirmar check-in"), use `--index` ou toque por coordenada do `ui`.
- `key 4` fecha teclado **ou** dá Back se o teclado não estiver aberto — cuidado para não sair do
  app; confira com `top`.
- Após `am force-stop` + `am start ... --es ezdoc_scenario`, espere ~1s e observe; se não abrir,
  repita o `am start`. BiometricPrompt/DeviceUnlock: `key 4` → "Entrar com senha" → login
  (usuário Rocco pode ter biometria cadastrada; não dependa dela).
- Presets mock (reinicia o processo e reseta dados do mock; sessão nativa permanece):
  `adb -s <SERIAL> shell am force-stop br.com.ezdoc.audience`
  e `adb -s <SERIAL> shell am start -n br.com.ezdoc.audience/.MainActivity --es ezdoc_scenario <preset>`.
- DocumentsUI: o PDF de teste `ezdoc_anexo_teste.pdf` está em Recent files/Downloads (use
  `tap-text "ezdoc_anexo_teste.pdf" --exact`; confirmar `top` = `com.google.android.documentsui`
  antes/depois; câmera = `com.sec.android.app.camera`).
- Uma ação por vez; sempre reobserve `ui`/screenshot antes de decidir o próximo passo.

## 3. As 4 perguntas obrigatórias de validação (responda para cada tela/fluxo)

Para cada tela e cada estado, valide e documente:

1. **A UI está de acordo com o protótipo V4** (com as divergências intencionais registradas em
   `divergences.md` e mudanças aprovadas)? — layout, textos, ícones, cores/tokens, light/dark,
   hierarquia, componentes reutilizáveis, espaçamentos, truncamentos, largura/altura, ordem.
2. **Todos os componentes e funções da UI funcionam?** — todos os botões, toggles, chips, tabs,
   filtros, campos, dropdowns, checkboxes, selects, diálogos, folhas, mensagens de erro/sucesso,
   estados desabilitado/condicional/carregando/vazio; teclado; scroll; acessibilidade (labels).
3. **As funcionalidades da UI funcionam?** — cada fluxo de ponta a ponta com dados reais do mock
   (seed e presets), regras de negócio (R-01..R-11), permissões/contas, navegação, persistência de
   rascunho/tema/sessão, efeitos no estado.
4. **O que está sendo executado bate com o REST API mocado?** — cada ação chama o endpoint/regra
   esperada de `openapi.yaml`/`EzDocApi`/`MockEzDocApi`; os dados exibidos correspondem ao seed/
   cenário; nenhuma tela inventa dado ou deixa de tratar erro/404/409/422/403 do mock; validar os
   presets de erro/conflito.

## 4. Contas de teste (senha `123456` para todas)

| CPF | Nome | Situação | Resultado esperado | Tela |
|---|---|---|---|---|
| 529.982.247-25 | Mariana Costa | aprovado | Authorized | Shell/Início (conta principal; manter sessão) |
| 100.000.015-03 | Pedro Leal | aprovado, 1º acesso | FirstAccess | T05 Primeiro acesso |
| 100.000.007-95 | Renata Ramos | pendente | Blocked | T08 AccountStatus com pedido de complemento→Responder exigência/RequestForm |
| 100.000.008-76 | Paulo Nunes | rejeitado | Blocked | T08 motivo "documento não corresponde ao cadastro" |
| 100.000.009-57 | Bruna Paiva | suspenso | Blocked | T08 motivo "atualização cadastral" |
| 100.000.017-67 | **Lucas Almeida** | aprovado, novo sem dados | Authorized | Shell com TODOS os estados vazios (Home/Pauta/Ofertas/Financeiro/Contatos/Central/Chat vazio sem seeds da Mariana) |

Teste também: login vazio (erros "Informe um CPF válido."/"Informe sua senha."), senha incorreta
("CPF ou senha incorretos..."), `login_rate_limited`; T06/T07 recuperação (E-mail e WhatsApp,
B-19/B-20, código inválido 000000, código 123456, nova senha com mismatch e sucesso).

## 5. Roteiro por áreas — T01 a T38 (todas obrigatórias nos DOIS layouts)

Use os casos em `test-suite/cases/*.md` como catálogo detalhado. Visão geral mínima:

- **T01–T09 Abertura/Shell:** versão (T02: `version_mismatch`, `version_policy_missing`,
  `version_unavailable`, `version_wait`), DeviceUnlock/biometria normal + presets
  `device_auth_cancel/error/unavailable`, login 6 contas + erros, Pedro T05, recuperação T06/T07,
  situações T08 (Renata/Paulo/Bruna), Shell T09: sidebar/telefone bottom nav, topbar (tema
  Claro→Escuro→Claro B-21, avatar/perfil, sino notificações), Sair (diálogo), avisos globais.
- **T10–T13 Início/Pauta:** Home (próximo compromisso, ações rápidas, pauta de hoje, cards de
  status, acesso rápido no telefone), Pauta (Hoje, semana, calendário, mês anterior/próximo,
  Próximos dias, dia vazio "Sem compromissos", scroll), Detalhe (online/presencial, data/local/
  processo, advogado/preposto, "Ver aviso", check-in, ata, concluir, estados agendado/pendente/
  concluído/ata pendente).
- **T14–T19 Equipe/Presença/Ata:** equipe em modo equipe e atuação individual, contatos, papéis
  (Advogado/Preposto/Não participa), regras (preposto não pode ser correspondente; advogado exige
  OAB; atuação individual), revisão com EzQuote (B-22), conflito de equipe (`team_conflict`),
  presenças, T16 confirmar presença sem localização (mediação online), T35 cobertura/alerta
  coletivo (0 de 2, incidente, alertas), T17 Concluir atendimento (+ `finish_conflict`), T18 Ata
  (Ata pendente, prazo 24h, arquivo/câmera reais B-23, revisão "Enviar ata?", protocolo,
  `minutes_fail` + retry, `minutes_concurrent` protocolo vencedor, Baixar/Ver ata enviada, T19).
- **T20–T26 Perfil/Contatos/Documentos:** Perfil (dados, Meus dados e documentos, Aparência
  Claro/Escuro, Sessões e dispositivos + `end_session_fails`, Notificações e entrega + toggles +
  `prefs_save_fails` + Simular toque + `push_denied/revoked/unsupported`, Sair da conta; telefone
  acessa perfil pelo avatar), Meus contatos (busca, filtro de status, contagem, lista, remover
  contato + diálogo, `contacts_empty`), Ficha (dados mascarados, histórico, documentos, pedido
  pendente, RequestForm, remover contato), Consultar CPF/novo cadastro (`lookup` existente/novo/
  self, incluir contato existente, `lookup_expired`, `create_person_conflict`, validações),
  RequestForm/Transfer (`request_closed`, arquivo PDF/JPG/PNG reais, câmera real, `vazio`/
  extensão inválida/tamanho/erro de rede/retomada, anexo/remover).
- **T27–T32 Ofertas/Financeiro:** Ofertas disponíveis (contagem, countdown, cards, vazio), detalhe
  (aceitar/recusar + confirmações, definir participantes/equipe, `offer_conflict`, equipe
  individual), histórico (5 abas Todas/Abertas/Aceitas/Recusadas/Expiradas, filtros, detalhe de
  expirada), Financeiro (Resumo A receber/Recebido, abas Todos/Pagos, seletor de período
  7/15/30/90 dias, lançamentos, pendente/pago, `finance_revoked`, comprovante, Compartilhar →
  folha do sistema + aviso (nunca Imprimir), Tirar dúvida no chat → rascunho, Solicitar por e-mail
  → protocolo PR-2026001/fila, resumo do dia → protocolo/repetição/detalhe, pendência Fórum BH).
- **T33–T34 Notificações/Entrega:** central (contador não lidas, lista, abrir cada tipo → oferta/
  evento/chat, Carregar mais, Marcar todas → "Tudo em dia", estado vazio com Lucas), preferências
  em Notificações e entrega (4 assuntos com switch, Entrega neste dispositivo permission states,
  Simular toque → destino validado).
- **T36–T38 Localização/Atendimento/Chat:** T36 check-in presencial: `Permitir localização` →
  dentro 42m/300m → Confirmar/Dentro do perímetro, fora do perímetro (manual justificativa ≥10
  caracteres validação/erro/diálogo/recibo), `gps_outside`, `gps_far`, `gps_boundary`,
  `gps_denied`, `gps_off`, `gps_no_venue`, `gps_imprecise`, `gps_stale`, `gps_timeout`,
  `gps_unavailable`, `gps_retry` (falha → Atualizar → sucesso), `gps_changes` ("A localização
  mudou. Confirme os dados."), Cobertura; T37 Chat lista/threads (Atendimento geral + conversa por
  compromisso, unread, vazio do Lucas), `chat_off` ("Atendimento indisponível"), `chat_revoke`
  (abrir thread de evento → some da lista/painel), `chat_fail` (falha + Tentar novamente), auto
  reply, Lida, envio de texto, anexo real + legenda + download simulado + remover, câmera real,
  rascunho por assunto, histórico "Carregar mensagens anteriores", teclado B-21; T38 conversa
  completa.

## 6. Seed e presets de mock (valores esperados)

Data-base do mock: 18/12/2026 (sexta). **Reiniciar processo = reset do estado mock.**

- **Mariana:** Financeiro A receber **R$ 330,00** (180 Fórum BH + 150 Online), Recebido
  **R$ 480,00** (220 Diligência Cartório lançamento 302 + 260 Contagem); Ofertas iniciais
  Audiência cível 19/12 15:00 R$170 Fórum Lafayette e Diligência cartorária 20/12 09:30 R$210
  Cartório Betim; histórico Audiência trabalhista 21/12 10:00 R$240 Expirada; eventos hoje:
  Audiência de instrução 08:00 (online, ata pendente), Consulta de autos 08:30 (presencial,
  alerta coletivo), Audiência de conciliação 09:00, Audiência de mediação 09:10, Protocolo de
  petição 09:19; ata pendente ontem Audiência de conciliação trabalhista 17/12 07:30.
- **GPS dentro:** 42 m do local, raio 300 m, precisão 5 m, coordenadas `-19.925314, -43.935838`.
- **Presets disponíveis em `ScenarioPresets.kt`:** `default/f2`, `version_mismatch`,
  `version_newer`, `version_build_mismatch`, `version_unavailable`, `version_policy_missing`,
  `version_wait`, `login_rate_limited`, `theme_save_fails`, `end_session_fails`, `contacts_empty`,
  `lookup_expired`, `create_person_conflict`, `request_closed`, `prefs_save_fails`, `checkin_fail`,
  `finish_conflict`, `team_conflict`, `minutes_fail`, `minutes_concurrent`, `offer_conflict`,
  `finance_revoked`, `push_denied`, `push_revoked`, `push_unsupported`, `device_auth_cancel`,
  `device_auth_error`, `device_auth_unavailable`, `gps_outside`, `gps_far`, `gps_boundary`,
  `gps_imprecise`, `gps_stale`, `gps_timeout`, `gps_denied`, `gps_unavailable`, `gps_no_venue`,
  `gps_retry`, `gps_changes`, `gps_off`, `chat_off`, `chat_revoke`, `chat_fail`, `f1`,
  `theme_dark`.
  Teste todos os presets relevantes no aparelho em rodada; não invente presets.

## 7. Correções já validadas (não regredir — revalidar quando o build mudar)

Baseline build 15:09 (todos revalidados em tablet e celular; docs acima):
- **B-21** teclado sobre a UI sem mover/encolher bounds (chat e login; `WindowInsets.systemBars` +
  `adjustNothing`; sem tela em branco). Phone e tablet.
- **B-22** tarja cinza do `EzQuote` (diálogo de revisão) — só barra esquerda 3dp; conferir
  especialmente no tablet wide e no celular.
- **B-23 / R-11** seletor de arquivo/câmera **reais** em RequestForm (T08/T25), Ata (T18),
  TransferScreen (T26) e chat (T38); não pode existir `fakeFileChoices`/menu fictício.
- **B-24** `EzBlockingState` com scroll no tablet paisagem (RequestForm com anexo → "Enviar para
  análise"/"Enviar documentos" alcançável).
- **B-25** Lucas Almeida (100.000.017-67 / 123456) sem dados: estados vazios em Home/Pauta/Ofertas/
  Financeiro ("Financeiro indisponível")/Contatos/Central ("Tudo em dia/Nenhuma notificação") e Chat.
- **B-26** `checkin_fail` vale também para `locationCheckIn`: 1ª confirmação falha ("Não foi
  possível registrar o check-in. Tente novamente.") e 2ª registra check-in.
- **B-27** chat geral não mostra mensagens seed da Mariana para outros usuários (thread 1
  filtrado por uid; chat do Lucas vazio).
- **B-01..B-20** consulte `defects.md`; nenhum deve voltar.

## 8. Checagens de código/contrato antes de fechar cada rodada

Rodar em `audience-management-app/test-suite`:

```bash
python3 scripts/audit_static.py      > results/static.json
python3 scripts/contract_check.py    > results/contract.json
python3 scripts/unit_inventory.py    > results/unit.json
python3 scripts/base_visual_check.py > results/base_visual.json
```

Todos devem retornar `ok: true` (baseline atual: **144 testes** unitários). Em caso de falha,
investigue e registre; não altere testes para "passar" sem corrigir a causa. Para relatório:
`python3 scripts/report.py --run <run>` (quando aplicável). O webapp publicado pode ser validado
com Playwright em `https://dev.sevenpercent.com.br/audiencias/` (viewports 390x844 e 1280x800) se
o Rocco pedir; o foco padrão é tablet + celular.

## 9. Documentação e evidência (obrigatório)

- **Screenshots:** `audience-management-app/quality/screenshots/manual-<data>/` com prefixo
  `tab-` ou `phone-` e nome descritivo (`tab-B27-lucas-chat-vazio.png`,
  `phone-B21-teclado-1509.png`, etc.). Use `shot` a cada estado relevante/evidência de bug.
- **Tablet:** atualize `documentacao/EZDOC_VALIDACAO_UI_API_TABLET.md` (o que foi testado,
  evidências, respostas às 4 perguntas, bugs) e
  `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA_TABLET.md` (status/retomada, pendências,
  build/timestamps, próximo passo). **Sempre atualize os dois.**
- **Celular:** atualize `documentacao/EZDOC_VALIDACAO_UI_API_CELULAR.md` e
  `documentacao/EZDOC_VALIDACAO_STATUS_RETOMADA.md`. **Sempre atualize os dois.**
- **Bugs:** cada defeito novo em `audience-management-app/test-suite/defects.md` com ID, tela/
  aparelho/data, evidência, causa, correção e status ("corrigido no código — aguardando rebuild" /
  "validado no build X"). Também registre no doc de validação/status do aparelho.
- **To-dos:** atualize `todo_write` a cada etapa concluída; nada de to-do defasado.
- **Ao terminar:** consolide no status do aparelho a lista de fixes aguardando rebuild (se houver),
  checks PASS, pendências e próximos passos. Se achar bug, corrija no código, registre e **siga
  testando**; não peça rebuild antes de validar tudo o que dá e fechar a lista.
- **Critério de conclusão de uma rodada:** todas as telas T01–T38 e estados/presets planejados
  cobertos no aparelho, evidências salvas, docs de validação/status atualizados, checks PASS,
  nenhum to-do pendente; se houver fix aguardando rebuild, deixe claro que o item só fecha após
  o rebuild do Rocco (e revalide quando o APK novo chegar).

## 10. Comandos úteis

```bash
# Estado do device
adb -s <SERIAL> shell dumpsys package br.com.ezdoc.audience | grep -E "lastUpdateTime|versionName"
adb -s <SERIAL> shell wm size
adb -s <SERIAL> shell settings get system user_rotation

# Abrir app
adb -s <SERIAL> shell monkey -p br.com.ezdoc.audience -c android.intent.category.LAUNCHER 1
# ou
adb -s <SERIAL> shell am start -n br.com.ezdoc.audience/.MainActivity

# Preset mock (preserva sessão; reset do mock)
adb -s <SERIAL> shell am force-stop br.com.ezdoc.audience
adb -s <SERIAL> shell am start -n br.com.ezdoc.audience/.MainActivity --es ezdoc_scenario <preset>
```

Exemplo de checagem de overlay de teclado (B-21): registrar bounds de topbar/header/composer/
Enviar (`ui`) com teclado fechado; tocar no EditText; abrir teclado; repetir `ui` e comparar os
bounds (devem ser idênticos; teclado desenha por cima, sem tela em branco). Fechar teclado com
`key 4` antes de digitar/enviar (no celular o teclado cobre o botão Enviar).

Exemplo de launcher de preset + unlock: `am force-stop` → `am start ... --es ezdoc_scenario <x>`
→ espere ~1s → se BiometricPrompt aparecer, `key 4` → toque "Entrar com senha" → login com CPF/
senha (`device_ctl type` lento) → validar.

**Comece agora:** leia os documentos da seção 1, verifique o build instalado em cada device,
atualize os to-dos e conduza a rodada de um aparelho por vez, documentando cada evidência.
