# EZ-Doc · Regras do projeto (decisões do Rocco)

Registro normativo das regras dadas pelo Rocco que valem para o app inteiro e para futuras implementações.

## R-01 · Compartilhar no mobile, Salvar documento no desktop/Web — nunca imprimir (atualizada 18/12/2026)

Em **nenhum lugar do sistema** pode existir "Imprimir" (ou "Impressão"). Toda ação que seria de
impressão é entregue por `EzShare`: no **Android/iOS** é **"Compartilhar"** e abre a folha de
compartilhamento do sistema; no **Windows/macOS/Linux/Web** não existe folha de compartilhamento de
documentos, então a ação vira **"Salvar documento"** e abre a janela nativa de salvar.

- Implementação: bridge multiplataforma `EzShare` em `shared/src/br/com/ezdoc/audience/core/platform/EzShare.kt`
  (`ezPlatformShare().deliverDocument(subject, text, fileName)`):
  - Android: `Intent.ACTION_SEND` + `Intent.createChooser` (folha de compartilhamento do sistema);
  - iOS: `UIActivityViewController` a partir do `rootViewController` da janela ativa;
  - Desktop (JVM — Windows/macOS/Linux): `documentAction = SAVE`; `FileDialog.SAVE` nativo e gravação do documento `.txt` (UTF-8);
  - Web (wasmJs): `documentAction = SAVE`; `showSaveFilePicker` (File System Access API) com fallback de download via `<a download>`.
- O rótulo do botão vem de `EzShare.receiptActionLabel`: **"Compartilhar comprovante"** no Android/iOS e
  **"Salvar documento"** no Desktop/Web; o ícone também muda (`share` vs `download`).
- Primeira aplicação: T31 (comprovante de pagamento) — botão **"Compartilhar comprovante"** / **"Salvar documento"**.
- Em futuras implementações: ao ver "Imprimir" em tela, protótipo ou caso de teste, aplicar a mesma
  divisão por plataforma. Registrar divergência em
  `audience-management-app/test-suite/divergences.md` quando o protótipo V4 mostrar "Imprimir".

## R-02 · Equipe (T14/T15) — composição e executores (17/12/2026)

- A equipe precisa ter **ou um advogado ou um preposto** (não é obrigatório ter os dois).
- O **correspondente pode ser o advogado** (atuação individual), mas **nunca preposto**.
- Toda função presente na equipe precisa do seu **executor** (1 integrante = executor automático;
  vários integrantes = escolha explícita de um executor por função).

## R-03 · Testes em dispositivos

- Rodar **um device por vez**, sempre em sequência (nunca dois devices ao mesmo tempo).
- Ao encontrar erro no device: corrigir no código, registrar em `defects.md`/relatório como
  "corrigido no código — aguardando rebuild" e continuar a suíte (sem loop).
- Todos os logins existentes são testados (senha `123456` para todas as contas).

## R-04 · Configuração local do app: desabilitada com tarja (17/12/2026)

Não existe mais a etapa de configurar a aplicação localmente (repositório/Gradle Wrapper, config de
build Android/iOS, host estático local, compilação local das três plataformas): o ambiente já está
montado e o host é online em `https://dev.sevenpercent.com.br/audiencias`. No plano e no tracking,
as tarefas desse grupo (**B01, B02, B03, B04 e UI-00**) ficam **riscadas com tarja** (`~~…~~`) e
marcadas como desabilitadas, apenas para registrar que existiram um dia.

## R-05 · F2 · Localização e atendimento (T36–T38) — capacidades independentes

- **Capacidades independentes (Q18):** `gpsEnabled` e `chatEnabled` vêm do servidor/configuração
  (`AppSettings`, `AppScenario`). Cada uma pode ser ligada/desligada sozinha.
- **GPS (T36):** só em compromisso presencial com `gpsEnabled`. A finalidade é explicada e a leitura
  só entra no cenário após ação explícita ("Permitir localização"). Sem leitura não há marcador
  pessoal no mapa. Raio 300 m: 299/300 dentro, 301 fora. Fora ou sem leitura válida (negada, tempo
  esgotado, indisponível, baixa precisão >100 m, leitura antiga >60 s, destino sem coordenadas)
  exige justificativa de 10 a 500 caracteres e motivo no `GeoCheck` (`JUSTIFIED`). Revisão antes de
  concluir; recibo individual guarda distância, precisão e coordenadas. O servidor recalcula a
  distância e recusa E07 em presencial com GPS ativo (409 GPS_REQUIRED). **Audiência online nunca
  pede GPS** (fica no fluxo T16). Com `gpsEnabled=false`, presencial usa o fluxo T16 sem localização.
- **Chat (T37/T38):** com `chatEnabled=false` nenhum menu, preferência "Mensagens", atalho ou aviso
  abre o chat (aviso de chat mantém a mensagem neutra da F1). Com chat ativo: Atendimento geral +
  uma conversa por compromisso acessível (mesmo antes da primeira mensagem), rascunho por
  conta+assunto (nunca compartilhado entre contas; removido em saída da conta e em perda de acesso),
  texto até 2000 caracteres, um anexo ou texto+anexo via T26 (câmera/remover/progresso), Enter envia
  e Shift+Enter quebra linha no teclado físico. Envio usa chave de idempotência (reenvio não
  duplica). Leitura avança até a última mensagem visível e nunca retrocede; rolagem automática só
  quando a pessoa está no fim. Dúvida de pagamento (comprovante) abre rascunho revisável sem envio.

## R-06 · Base visual (B01–B14, B20, UI-00) destravada e implementada (18/12/2026)

Por pedido explícito do Rocco em 18/12/2026, a **Base visual** deixou de ficar desabilitada: B01, B02,
B03, B04, B20, B06, B08, B09, B10, B11, B12, B13, B14 e UI-00 foram implementadas/conferidas e
destravadas no plano e no tracking (a R-04 permanece apenas como registro histórico da decisão de
17/12). Foram entregues: catálogo de componentes (`EzCatalogScreen`, aberto só pelo ambiente local
`catalog`), `FeatureController`/`ShellPort`/`AppEvent` com regra de auditoria contra Controller entre
features, hosts de aviso/modal da Shell, insets numa única origem (`EzWindow` + `imePadding` + CSS
safe areas), orientação por plataforma, geração auditada de `AppTimings`/`EzColors`, 49 SVGs V4 com
hash e licença da fonte, e seleção de cenário por ambiente (`ezdoc_scenario` no Android,
`?scenario=` na Web, `EZDOC_SCENARIO` no Desktop/iOS). Suíte: `scripts/base_visual_check.py`,
`BaseVisualTest` (7 testes) e casos `1.7`; rodada device `base_visual`/`catalog_visual` pendente do
rebuild do APK/web.

## R-07 · Seções 2.2 a 2.7 implementadas (18/12/2026)

Por pedido do Rocco, as seções **2.2 a 2.7** do plano foram implementadas por completo:
`ShellController` + `ShellScaffold` (2.2), publicação de `AppEvent` pelos controllers via
`ShellPort` e `core/testing/TestFixtures` (2.3), catálogo completo de componentes com os que
faltavam (`EzAsyncContent`, `EzChoiceGroup`, `EzStatusFilter`, `EzInfoCard`, `EzStatusPill`,
`EzReceiptCard`, `EzBanner`, `EzTopToast`, `EzMonthGrid`, `EzWeekStrip`, `EzDeadline`, campos com
limite/IME, diálogo com resumo/perigo/loading, botão destrutivo — 2.4), layout responsivo por largura
útil com trilho 600–839, trava vertical de telefone em contêiner centralizado, alvos de 48dp,
semântica/live regions e altura expansível para fonte ampliada (2.5), catálogo canônico
`theme.json` + `ThemePreference` + cmap da fonte + auditoria R-01 (2.6) e matriz de interações
externas simuladas sem pedidos no primeiro acesso (2.7). Suíte: `ArchitectureLayoutTest`,
`base_visual_check.py` ampliado e casos `1.8`; rodada device/web aguarda rebuild.

## R-09 · Recuperação de acesso por WhatsApp, sem SMS (Rocco, 17/12/2026)

Não existe nenhum fluxo por SMS no sistema. A recuperação de acesso (T06/T07) tem dois canais:
**E-mail** e **WhatsApp** (enum `RecoveryChannel.EMAIL`/`WHATSAPP`; wire `EMAIL`/`WHATSAPP` no
`Recover`; ícone `whatsapp`; orientação "Confira as mensagens enviadas pelo WhatsApp para o número
cadastrado."). Textos, mock, testes, `device_suite.py`, OpenAPI (`Recover.via`) e plano foram
atualizados. O protótipo congelado (`EZDOC_App_Unificado_v4.html`) ainda cita SMS — divergência
intencional registrada em `divergences.md` D-19. Não reintroduzir SMS.

## R-10 · Anexo e câmera do chat reais no aparelho (Rocco, 18/12/2026)

Os botões de **anexar (clipe)** e **câmera** do chat (T38) devem ser 100% funcionais pegando o
arquivo real do aparelho (não usar a lista fictícia `fakeFileChoices` no chat). O arquivo escolhido
ou a foto capturada **sempre vai como anexo na mensagem do chat** (nome, tamanho e MIME reais no
`sendChatMessage`). Implementação: `core/platform/AttachmentPicker.kt` (expect), Android real com
`ActivityResultContracts.OpenDocument` (SAF) + `TakePicturePreview` + permissão `CAMERA` concedida
somente ao tocar a câmera + `EzAndroidAttachmentPicker.register/detach` no `MainActivity`; Desktop
com `FileDialog`; iOS/Web ainda respondem "indisponível" (ponte nativa pendente). Testes unitários
cobrem o mapeamento `Picked/Cancelled/PermissionDenied/Unavailable/Failed`; roteiro
`chat_conversation` valida arquivo real (`ezdoc_anexo_teste.pdf` em Downloads) e foto real.

## R-11 · Seleção de arquivo e câmera sempre reais no aparelho (Rocco, 18/12/2026)

Em **qualquer local do aplicativo** que peça para selecionar um arquivo ou tirar foto
(complementação de cadastro T08/T25, envio de ata T18, transferência T26, chat T38, etc.),
o botão deve abrir o **seletor de arquivos real do aparelho** ou a **câmera real** — nunca uma
lista fictícia de arquivos (`fakeFileChoices`) nem foto simulada. O arquivo/foto escolhido é
anexado com nome/tamanho/MIME reais e a validação de formato/tamanho/arquivo vazio continua a
mesma. Implementação: `ezPlatformAttachmentPicker()` (`core/platform/AttachmentPicker.kt`) usada
em `RequestForm` (T08/T25), `SubmitMinutesScreen` (T18), `TransferScreen` (T26) e
`ConversationScreen` (T38); controllers recebem `EzAttachmentResult` via
`onAttachmentResult`. Android: SAF `OpenDocument` + `TakePicturePreview` + permissão CAMERA no
toque. Desktop: `FileDialog`. iOS/Web ainda fallback indisponível (ponte nativa pendente).

## R-12 · Build-time REST API environment LOCAL | TEST | PRODUCTION (Rocco, 19/12/2026)

A compilação do app em **todas as plataformas** escolhe o ambiente da API REST por parâmetro
`-Environment LOCAL|TEST|PRODUCTION`, que grava constantes de compilação em
`shared/src/br/com/ezdoc/audience/core/config/ApiBuildConfig.kt` (arquivo gerado por
`scripts/set-build-environment.ps1`):

- `LOCAL` → `URLROOT = "http://192.168.0.3:5000"` (`CHANNEL = "TEST"`);
- `TEST` → `URLROOT = "https://ez-doc-test.com.br"` (`CHANNEL = "TEST"`);
- `PRODUCTION` → `URLROOT = "https://ez-doc.com.br"` (`CHANNEL = "PRODUCTION"`).

`URLROOT` fica sem barra final porque toda rota de `EzRoutes` começa em `/v1`; `API_ROOT` é
`URLROOT + "/v1"` e `ApiBuildConfig.url(path)` monta a URL absoluta. Scripts de release
(`release-android.ps1`, `release-store.ps1`, `release-web.ps1`, `release-desktop.ps1`) usam
`PRODUCTION` por padrão; `debug-android.ps1` e `run-android.ps1` usam `LOCAL` por padrão; todos
chamam o helper antes do build. Os workflows `ios-release.yml`, `linux-release.yml` e
`macos-release.yml` têm input `environment` com as mesmas três opções (default `PRODUCTION`).
`ApiBuildConfig` é exposto em `AppDependencies.apiUrlRoot`/`buildEnvironment`/`channel` e
`EzRoutes.url(path)`; teste `ApiBuildConfigTest` e `base_visual_check.py` conferem o mapeamento.

## R-13 · Estrutura do módulo `app-api` (backend) — Rocco, 19/12/2026

As rotas REST do aplicativo ficam em `audience-management-api/src/modules/app-api/v1` — uma pasta por recurso do contrato (`auth`, `me`, `contacts`, ...) — seguindo exatamente a estrutura dos demais módulos do `audience-management-api` (ex.: `src/modules/advogado/`): `dto/`, `entities/`, `mappers/`, `<recurso>.controller.ts`, `<recurso>.module.ts` e `<recurso>.service.ts`. O prefixo de rota é **`app-api/v1/`** — fica no `@Controller('app-api/v1/<recurso>')` (ex.: `@Controller('app-api/v1/auth')` → `URL_ROOT/app-api/v1/auth/login`; sem `setGlobalPrefix`, que quebraria as 145 rotas atuais). Decisão do Rocco em 22/12/2026: a rota da API do app é sempre `<URL_ROOT>/app-api/v1/*`. O módulo raiz do app-api é registrado em `src/app.module.ts`. Ver `audience-management-api/src/modules/app-api/v1/README.md`.


## R-14 · Ofertas — distribuição, aceite, recusa e expiração (Rocco, 23/12/2026)

Regras escritas pelo Rocco para o responsável pela API (fonte para a implementação das ofertas —
O01–O05):

> A API que vai mostrar as ofertas e o tempo de aceite, se nao aceitar no tempo em aberto, tem que fazer a oferta para as proximas pessoas (que pode ser uma ou mais) (se ninguem da lista aceitou no tempo habil, a oferta deve ser encaminhada para outros correspondentes)
>
> se a oferta for disparada para mais de uma pessoa ao mesmo tempo e nenhuma aceitar, o sistema deve fazer o o ferta para os proximos correspondentes.
>
> se alguem recustar mas a oferta for para mais de uma pessoa, para quem recusou, ela nao fica mais disponivel
>
> se foi so para uma pessoa, o sistema tem que mandar a oferta para outras pessoas quando esta pessoa recusar ou o tempo de aceitar expirou

## R-15 · Banco de teste (staging2 DigitalOcean) — Rocco, 23/12/2026

O banco de **teste** do app fica no DigitalOcean App Platform (staging2), não no banco local:

- **URL_ROOT da API (ambiente de teste):** `https://audience-management-staging2-api-flrtv.ondigitalocean.app` (rotas do app: `https://audience-management-staging2-api-flrtv.ondigitalocean.app/app-api/v1/*`; WebSocket `wss://audience-management-staging2-api-flrtv.ondigitalocean.app/app-api/v1/auth/session-events`).
- **Host:** `audience-management-staging-2-db-postgresql-do-user-20066477-0.a.db.ondigitalocean.com`
- **Porta:** `25060`
- **Database:** `audience-management-db`
- **Usuário:** `audience-management-staging-srv`
- **Conexão:** exige SSL (`sslmode=require`); a senha **não** é versionada (o GitHub Push Protection bloqueia segredo no commit) — valor guardado na memória do agente (Qdrant/Hindsight) e pedido ao Rocco quando necessário. Host/porta/database/usuário em `documentacao/senhas.txt` (seção "Banco de teste staging2 (DigitalOcean)").
- **Estado conferido em 23/12/2026 (somente leitura):** PostgreSQL 17.12; 41 tabelas em `public`; **nenhuma tabela `app_*`** ainda (migrations 000–004 do app-api ainda não aplicadas lá).

Este é o DB de teste (staging2); o banco local (`192.168.0.3:5432/audience`, container `audience-postgres`) continua sendo o dev/local e o `restore_database.ps1` é LOCAL ONLY.
