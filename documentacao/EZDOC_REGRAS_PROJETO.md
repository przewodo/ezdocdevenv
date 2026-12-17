# EZ-Doc · Regras do projeto (decisões do Rocco)

Registro normativo das regras dadas pelo Rocco que valem para o app inteiro e para futuras implementações.

## R-01 · Compartilhar, nunca imprimir (17/12/2026)

Em **nenhum lugar do sistema** pode existir "Imprimir" (ou "Impressão"). Toda ação que seria de
impressão é sempre **"Compartilhar"** e deve **abrir a tela de compartilhamento do sistema** para
que a pessoa selecione onde e em qual app quer compartilhar.

- Implementação: bridge multiplataforma `EzShare` em `shared/src/br/com/ezdoc/audience/core/platform/EzShare.kt`
  (`ezPlatformShare().share(subject, text)`):
  - Android: `Intent.ACTION_SEND` + `Intent.createChooser` (folha de compartilhamento do sistema);
  - iOS: `UIActivityViewController` a partir do `rootViewController` da janela ativa;
  - Web (wasmJs): Web Share API (`navigator.share`) com fallback para a área de transferência;
  - Desktop (JVM): não há folha nativa — copia o conteúdo para a área de transferência.
- Primeira aplicação: T31 (comprovante de pagamento) — botão **"Compartilhar comprovante"**.
- Em futuras implementações: ao ver "Imprimir" em tela, protótipo ou caso de teste, trocar por
  "Compartilhar" e abrir a tela de compartilhamento. Registrar divergência em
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
