# EZ-Doc · Plano de desenvolvimento em Kotlin

**V2 · 16 de dezembro de 2026 · Android, iOS e Web em Kotlin/Wasm · Referência visual V4**

**Primeira entrega do desenvolvedor** · Um aplicativo em Compose Multiplatform com as 35 telas e fluxos da fase 1 navegáveis nas três plataformas. O usuário consegue entrar, agir, cancelar, corrigir, voltar e ver o efeito das ações em outras telas com dados fictícios. A equipe de produto revisa o fluxo completo antes de iniciar o desenho das APIs.

O trabalho de REST começa **somente depois do aceite [UI-F1](#UI-F1)**. Primeiro levantar as ações e definir as rotas a partir da interface aprovada. Em seguida detalhar e validar os contratos com a EZ-Doc. Só então implementar os serviços, conectar o app e homologar. As propostas das seções 4 e 5 ficam reservadas para essa revisão. Não iniciar contratos em paralelo com as telas nem integrar uma tela assim que ela ficar pronta.

| Ordem | Trabalho do desenvolvedor | Condição de saída |
| --- | --- | --- |
| 1 | Ler o [mapa das telas](#telas), extrair a referência da [V4](#anexo) no modo `telas` e preparar a [base visual](#design) | [UI-00](#UI-00) com Shell, componentes, temas e dados locais |
| 2 | Construir [T01 a T35](#telas) na ordem dos blocos 1 a 5 | Todas as ações e ligações funcionam com cenários locais |
| 3 | Executar as [jornadas de revisão](#aceite), corrigir falhas e registrar a aprovação | [UI-F1](#UI-F1) com evidências em Android, iOS e Web |
| 4 | Levantar [ações e rotas REST](#rest) da interface aprovada | [REST-F1](#REST-F1) com rastreabilidade por ação |
| 5 | Fechar [contratos e exemplos](#contratos) com o backend | [B05](#B05) com a revisão acordada |
| 6 | Integrar [MVC e Shell](#arquitetura), [recursos dos dispositivos](#integracoes) e [servidor](#servidor) | [Tarefas de integração](#execucao) concluídas por operação e tela |
| 7 | Homologar a F1 e preparar distribuição | [Q15](#Q15) após validação real nos três destinos |
| 8 | Repetir o ciclo para [T36 a T38](#T36) | UI-F2 → REST-F2 → CON-F2 → integração → Q18 |

**Como acompanhar** · Marcar as caixas neste próprio Markdown e registrar responsável, data, revisão e evidência junto à tarefa. Os números identificam o trabalho. A primeira tabela e as dependências definem a sequência. As caixas começam abertas. Consultar o [registro de decisões](#decisoes) para distinguir regras do produto de propostas técnicas.

**Escopo** · O app atende os participantes. A operação administrativa continua no sistema interno da EZ-Doc. Uma conta por CPF, com funções definidas por audiência. A fase 1 inclui presença sem GPS, documentos, notificações e financeiro. A fase 2 acrescenta localização e chat. O HTML da V4 é a referência visual. O produto Web é o aplicativo Kotlin/Wasm compilado, com a mesma interface e os mesmos controllers compartilhados dos aplicativos nativos.

<a id="telas"></a>
## 1. Telas e tarefas de interface

A V4 reúne 20 destinos de navegação. As fichas separam também controles compartilhados, formulários, modais, permissões, estados bloqueantes e novos fluxos que exigem teste próprio. A divisão em 35 fichas da F1 e três da F2 evita criar uma página independente para cada diálogo. Todas as telas pertencem à Shell.

**Ordem dos blocos** · Após a [base local](#design), construir as telas de cima para baixo na ordem da tabela. T22 precede a montagem de equipe em T14. T26 antecede a ficha T25 e a ata T18. O alerta T35 é testado junto do check-in T16. Uma referência a uma tela posterior é uma saída a conectar até o aceite do fluxo. Não criar atalhos de teste na interface do participante.

| Bloco | Tela ou fluxo na ordem de construção | Módulo | Tarefas |
| --- | --- | --- | --- |
| 1 | [T01](#T01) · Inicialização e validação da versão | shell | 4 |
| 1 | [T02](#T02) · Atualização obrigatória ou validação indisponível | shell | 4 |
| 1 | [T03](#T03) · Desbloqueio nativo e renovação | auth | 4 |
| 1 | [T04](#T04) · Entrar com CPF e senha | auth | 5 |
| 1 | [T05](#T05) · Primeiro acesso | auth | 3 |
| 1 | [T06](#T06) · Recuperar acesso | auth | 3 |
| 1 | [T07](#T07) · Validar código e redefinir senha | auth | 3 |
| 1 | [T08](#T08) · Situação cadastral e acesso restrito | auth | 3 |
| 1 | [T09](#T09) · Navegação da Shell e avisos globais | shell | 5 |
| 2 | [T10](#T10) · Início | agenda | 4 |
| 2 | [T11](#T11) · Minha pauta e calendário | agenda | 4 |
| 2 | [T12](#T12) · Detalhes do compromisso | agenda | 4 |
| 2 | [T13](#T13) · Presenças e equipe vinculada | team | 3 |
| 3 | [T20](#T20) · Meu perfil e aparência | profile | 4 |
| 3 | [T21](#T21) · Acessos e saída | auth | 3 |
| 3 | [T22](#T22) · Meus contatos | contacts | 3 |
| 3 | [T23](#T23) · Consultar CPF e vincular pessoa existente | contacts | 4 |
| 3 | [T24](#T24) · Novo cadastro para análise da EZ-Doc | contacts | 4 |
| 3 | [T26](#T26) · Seletor, câmera, progresso e retomada | files | 5 |
| 3 | [T25](#T25) · Ficha, documentos e complementação | contacts | 4 |
| 4 | [T14](#T14) · Montar ou alterar equipe | team | 5 |
| 4 | [T15](#T15) · Revisão, confirmação e histórico da equipe | team | 3 |
| 4 | [T16](#T16) · Confirmar presença sem localização | attendance | 5 |
| 4 | [T35](#T35) · Alerta de ausência coletiva e reprogramação | attendance | 4 |
| 4 | [T17](#T17) · Concluir atendimento | attendance | 3 |
| 4 | [T18](#T18) · Pendências e envio da ata | minutes | 5 |
| 4 | [T19](#T19) · Ata enviada | minutes | 3 |
| 5 | [T27](#T27) · Ofertas disponíveis | offers | 3 |
| 5 | [T28](#T28) · Detalhes, aceite e recusa | offers | 4 |
| 5 | [T29](#T29) · Histórico de ofertas | offers | 3 |
| 5 | [T30](#T30) · Resumo financeiro e lançamentos | finance | 3 |
| 5 | [T31](#T31) · Pagamento e comprovante | finance | 3 |
| 5 | [T32](#T32) · Resumo diário, e-mail e protocolos | finance | 4 |
| 5 | [T33](#T33) · Central de notificações | notifications | 4 |
| 5 | [T34](#T34) · Preferências e notificações do sistema | notifications | 4 |
| 6 | [T36](#T36) · Localização e mapa | attendance | 5 |
| 6 | [T37](#T37) · Conversas e atendimento | chat | 3 |
| 6 | [T38](#T38) · Mensagens e anexos | chat | 4 |

**Concluir uma ficha T** · Executar as subtarefas na ordem, testar a View e o Controller com dados em memória e demonstrar o aceite local. Tratar carregamento, conteúdo, vazio, erro recuperável, acesso perdido e envio em andamento onde aplicáveis. Usar avisos no topo da área útil, erro junto ao campo e foco no primeiro erro. Validar Light, Dark, texto ampliado, teclado, Voltar e troca de conta. As informações de outra sessão nunca ficam visíveis. Uma tela pode ser concluída sem acesso à infraestrutura da empresa.

**Referências visuais** · Para cada ficha, localizar a tela ou o diálogo na V4 usando a referência indicada. Aplicar a regra deste plano quando o comportamento do protótipo for diferente. Em telas novas, usar os mesmos componentes e proporções. Não exibir moldura de celular, assinaturas de protótipo, seletores de cenário ou rótulos de demonstração.

### 1.1 F1 · Abertura, acesso e navegação

Abrir a Shell com um destino pendente e entrar por uma conta aprovada, uma pendente e uma de acesso restrito.

<a id="T01"></a>
#### T01 · Inicialização e validação da versão

**Entrada** · Primeira tela da Shell em abertura normal, retorno protegido ou toque em uma notificação.  
**Referência V4** · Novo  
**Implementação** · `shell` / `BootstrapScreen.kt` / `BootstrapController.kt`  
**Componentes** · Brand, LoadingState  
**Depende de** · [UI-00](#UI-00)

- [ ] **T01.01** · Mostrar marca e indicador de atividade. Cobrir imediatamente a tela anterior, inclusive ao voltar do segundo plano.
- [ ] **T01.02** · Injetar cenários de versão pelo ambiente de teste. Variar plataforma, canal, versão e número de compilação sem alterar a View.
- [ ] **T01.03** · Manter a tela neutra durante a comparação. Permitir simular espera longa, indisponibilidade e duas tentativas sobrepostas. Somente a mais recente pode liberar a navegação.
- [ ] **T01.04** · Encaminhar divergência ou falha para T02. Com a versão correta, resolver desbloqueio nativo, sessão Web existente ou T04. Guardar o destino de abertura até liberar o acesso.

**Aceite local** · Ao tocar em um aviso com o app fechado, a primeira imagem pertence à Shell. Nem o conteúdo privado nem o desbloqueio aparecem antes do resultado.

<a id="T02"></a>
#### T02 · Atualização obrigatória ou validação indisponível

**Entrada** · Versão incompatível ou conferência indisponível no início ou durante o uso.  
**Referência V4** · Novo  
**Implementação** · `shell` / `VersionGateScreen.kt` / `VersionGateController.kt`  
**Componentes** · BlockingState, PrimaryAction, Retry  
**Depende de** · [UI-00](#UI-00) · [T01](#T01)

- [ ] **T02.01** · Distinguir versão divergente, publicação não encontrada e falha de conexão. Informar a versão instalada e a exigida quando conhecida.
- [ ] **T02.02** · Cobrir toda a área privada e bloquear Voltar, gestos, links e diálogos. Conservar a sessão fictícia e o progresso de um envio interrompido.
- [ ] **T02.03** · Exibir Atualizar na loja no nativo e Recarregar na Web. Simular retorno com versão mantida ou corrigida. Não oferecer ação para ignorar o bloqueio.
- [ ] **T02.04** · Em Tentar novamente, retomar T01. Mostrar espera, permitir nova tentativa manual e impedir ciclos infinitos.

**Aceite local** · Uma versão mais antiga, mais nova ou com build diferente mantém o bloqueio. Corrigir a versão libera o fluxo anterior sem executar a saída da conta.

<a id="T03"></a>
#### T03 · Desbloqueio nativo e renovação

**Entrada** · Android e iOS, após T01, com acesso anterior no aparelho.  
**Referência V4** · Novo  
**Implementação** · `auth` / `DeviceUnlockScreen.kt` / `DeviceUnlockController.kt`  
**Componentes** · Brand, BlockingState, Retry  
**Depende de** · [UI-00](#UI-00) · [T01](#T01) · [T02](#T02)

- [ ] **T03.01** · Usar relógio controlado. Pedir autenticação em toda abertura após fechar, em toda renovação e ao voltar após pelo menos 60 segundos em segundo plano.
- [ ] **T03.02** · Mostrar a marca e o estado protegido. Representar o resultado do diálogo do sistema com um adaptador local. Não desenhar um teclado de PIN ou uma cópia da biometria.
- [ ] **T03.03** · Ao simular sucesso, retomar a atividade anterior uma única vez. Em cancelamento ou erro, preservar a proteção e oferecer nova tentativa.
- [ ] **T03.04** · Sem biometria e sem código de bloqueio disponível, ou com sessão inválida, abrir T04 para exigir a senha do app.

**Aceite local** · A volta após 59 segundos com sessão válida dispensa o desafio. Aos 60 e 61 segundos ele aparece. Uma renovação aos 59 segundos também exige autenticação. Pedidos simultâneos exibem um único desafio.

<a id="T04"></a>
#### T04 · Entrar com CPF e senha

**Entrada** · Primeiro uso, sessão ausente, saída da conta ou aparelho sem proteção disponível.  
**Referência V4** · login  
**Implementação** · `auth` / `LoginScreen.kt` / `LoginController.kt`  
**Componentes** · AuthFrame, CpfField, SecretField, ThemeToggle, Submit  
**Depende de** · [UI-00](#UI-00) · [T01](#T01)

- [ ] **T04.01** · Reproduzir a ilustração, a marca, os campos vazios, o botão de revelar senha, a recuperação e o seletor de tema.
- [ ] **T04.02** · Mascarar CPF, validar 11 dígitos e verificadores, rejeitar sequências repetidas e exigir senha com ao menos 6 caracteres. Focar o primeiro erro.
- [ ] **T04.03** · Simular espera, credenciais incorretas e tentativas excessivas. Evitar duplo toque e apresentar falha genérica sem indicar se o CPF existe.
- [ ] **T04.04** · Usar contas fictícias para navegar a T05 no primeiro acesso, T08 em restrições ou ao espaço privado se aprovadas.
- [ ] **T04.05** · Ao entrar, aplicar a preferência da instalação e as permissões do cenário. Retomar o destino pendente autorizado ou abrir T10.

**Aceite local** · Um CPF inválido mantém o formulário. Conta pendente não abre a pauta. A conta aprovada mostra nome e iniciais sem papel global.

<a id="T05"></a>
#### T05 · Primeiro acesso

**Entrada** · Conta aprovada que ainda usa a senha inicial.  
**Referência V4** · primeiro  
**Implementação** · `auth` / `FirstPasswordScreen.kt` / `FirstPasswordController.kt`  
**Componentes** · AuthFrame, SecretField, InlineError  
**Depende de** · [UI-00](#UI-00) · [T04](#T04)

- [ ] **T05.01** · Exibir nova senha e confirmação com controles de visibilidade independentes.
- [ ] **T05.02** · Exigir ao menos oito caracteres na validação da nova senha e igualdade exata dos campos. Não alterar a senha silenciosamente.
- [ ] **T05.03** · Simular Salvar e entrar, expiração e cancelamento. No sucesso navegar como em T04. Ao cancelar ou expirar, limpar os campos e voltar ao acesso.

**Aceite local** · Senhas diferentes impedem a ação. O sucesso libera a conta do cenário. O cancelamento não exibe dados privados.

<a id="T06"></a>
#### T06 · Recuperar acesso

**Entrada** · Esqueci minha senha em T04.  
**Referência V4** · recuperar  
**Implementação** · `auth` / `RecoveryScreen.kt` / `RecoveryController.kt`  
**Componentes** · AuthFrame, CpfField, ChoiceGroup, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T04](#T04)

- [ ] **T06.01** · Exibir CPF, E-mail e WhatsApp. Aplicar a validação local de CPF.
- [ ] **T06.02** · Pedir confirmação antes de Solicitar recuperação. Cancelar preserva o preenchimento.
- [ ] **T06.03** · Mostrar a mesma mensagem de solicitação recebida para CPF existente ou inexistente e abrir T07 com um desafio de teste.

**Aceite local** · O fluxo não revela destino nem situação da conta. Um duplo toque produz uma única transição, sem enviar mensagens reais.

<a id="T07"></a>
#### T07 · Validar código e redefinir senha

**Entrada** · Conclusão proposta para a recuperação iniciada em T06.  
**Referência V4** · Extensão proposta da recuperação  
**Implementação** · `auth` / `ResetPasswordScreen.kt` / `ResetPasswordController.kt`  
**Componentes** · CodeField, Countdown, SecretField  
**Depende de** · [UI-00](#UI-00) · [T06](#T06)

- [ ] **T07.01** · Permitir digitar e colar seis dígitos. Mostrar validade e tempo para reenviar usando o relógio do cenário.
- [ ] **T07.02** · Simular código incorreto, vencido, excesso de tentativas e reenvio. O novo desafio invalida o anterior.
- [ ] **T07.03** · Com código válido, exibir nova senha e confirmação. Concluir e voltar a T04 sem entrar automaticamente.

**Aceite local** · Código vencido ou já usado não libera a redefinição. O foco retorna ao campo com problema.

<a id="T08"></a>
#### T08 · Situação cadastral e acesso restrito

**Entrada** · Acesso de conta pendente, com exigência, reprovada ou suspensa.  
**Referência V4** · login · diálogos  
**Implementação** · `auth` / `AccountStatusScreen.kt` / `AccountStatusController.kt`  
**Componentes** · StatusPanel, ConfirmDialog, RestrictedForm  
**Depende de** · [UI-00](#UI-00) · [T04](#T04)

- [ ] **T08.01** · Criar uma variação visual para cada estado, exibindo o motivo de reprovação somente quando permitido.
- [ ] **T08.02** · Se houver pedido ativo, abrir o formulário restrito de T25 sem exibir menu, perfil ou contatos.
- [ ] **T08.03** · Ao concluir o envio simulado, voltar ao estado em análise. Em expiração ou cancelamento, voltar ao acesso.

**Aceite local** · Uma conta restrita não alcança a pauta por gesto, histórico ou atalho. A entrega de um complemento não aprova o cadastro.

<a id="T09"></a>
#### T09 · Navegação da Shell e avisos globais

**Entrada** · Raiz de todas as telas. A navegação completa aparece apenas após a liberação do acesso.  
**Referência V4** · shell  
**Implementação** · `shell` / `WorkspaceScreen.kt` / `WorkspaceController.kt`  
**Componentes** · TopBar, NavigationBar, NavigationRail, Avatar, ToastHost, DialogHost  
**Depende de** · [UI-00](#UI-00) · [T01](#T01) · [T04](#T04)

- [ ] **T09.01** · Criar pilha de destinos tipados, restauração de contexto, Voltar e navegação por teclado. Usar a mesma Shell na área pública sem menu privado.
- [ ] **T09.02** · Variar ações pela fase e pelo status da conta. Usar barra inferior, trilho ou menu lateral de acordo com o espaço útil.
- [ ] **T09.03** · Aplicar áreas seguras e altura do teclado uma única vez. Manter o foco e o botão final alcançáveis.
- [ ] **T09.04** · Posicionar avisos no topo e modais na área útil. Deduplicar, restaurar foco ao fechar e cancelar diálogos de destinos que perderam acesso.
- [ ] **T09.05** · Distribuir eventos locais de versão, sessão, equipe e tema sem dependências diretas entre controllers de funcionalidades.

**Aceite local** · Menu, histórico e avisos respeitam as mesmas proteções. Redimensionar preserva a navegação e o formulário corrente.

### 1.2 F1 · Início, pauta e detalhe

Partir do calendário, abrir um compromisso e identificar os participantes sem dar uma função global à conta.

<a id="T10"></a>
#### T10 · Início

**Entrada** · Após entrar ou selecionar Início.  
**Referência V4** · inicio  
**Implementação** · `agenda` / `HomeScreen.kt` / `HomeController.kt`  
**Componentes** · Greeting, HeroCard, Calendar, EventRow, QuickAction  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T10.01** · Exibir nome curto, data e próximo compromisso acionável. Priorizar presença no prazo, presença em atraso e próximo compromisso. Prever pauta vazia.
- [ ] **T10.02** · Montar pauta do dia, calendário com pontos, ofertas, atas por prazo, contatos e saldo próprio quando autorizado.
- [ ] **T10.03** · Ligar cada atalho ao destino com os dados de exemplo, inclusive a ata mais urgente e a lista de pendências. Não reservar espaço para chat na F1.
- [ ] **T10.04** · Atualizar os cartões afetados ao simular presença, ata, aceite ou mudança de equipe pela Shell.

**Aceite local** · A conta sem financeiro não vê valores. Um evento encerrado não oferece nova presença. Nenhuma ação da F1 abre chat.

<a id="T11"></a>
#### T11 · Minha pauta e calendário

**Entrada** · Menu, calendário do início ou retorno de um compromisso.  
**Referência V4** · pauta  
**Implementação** · `agenda` / `AgendaScreen.kt` / `AgendaController.kt`  
**Componentes** · WeekStrip, MonthGrid, DateHeader, EventRow, EmptyState  
**Depende de** · [UI-00](#UI-00) · [T10](#T10)

- [ ] **T11.01** · Desenhar a semana de domingo a sábado, Hoje e a navegação de semana e mês, incluindo datas adjacentes.
- [ ] **T11.02** · Exibir contagens e até quatro próximas datas com compromissos. Ordenar por horário e identificador. Simular a chegada de mais itens ao rolar.
- [ ] **T11.03** · Exibir situação pessoal, estado coletivo, papel no compromisso, processo e local ou modalidade. Posicionar o alerta de hoje no topo.
- [ ] **T11.04** · Preservar dia, filtro e rolagem ao voltar. Em trocas rápidas de data mostrar apenas o dia selecionado.

**Aceite local** · Alternar mês e voltar a Hoje mantém os papéis por audiência. Uma data sem compromissos exibe estado vazio, distinguível da falha.

<a id="T12"></a>
#### T12 · Detalhes do compromisso

**Entrada** · Pessoa vinculada à audiência, executora ou não.  
**Referência V4** · detalhe  
**Implementação** · `agenda` / `EventDetailScreen.kt` / `EventDetailController.kt`  
**Componentes** · EventHeader, MetadataRow, RoleLabel, ActionGroup, Banner  
**Depende de** · [UI-00](#UI-00) · [T11](#T11)

- [ ] **T12.01** · Abrir o detalhe autorizado do cenário e tratar o vínculo removido antes de exibir dados.
- [ ] **T12.02** · Apresentar nome, tipo, processo, data e horário de São Paulo, orientações, endereço ou sala e papel contextual. Restringir honorários ao correspondente.
- [ ] **T12.03** · Habilitar presença, equipe, encerramento e ata conforme o estado. Simular a abertura da sala online em ação independente.
- [ ] **T12.04** · Ao retornar da sala, conferir a participação local. Se a pessoa tiver sido substituída, fechar o detalhe e voltar à pauta.

**Aceite local** · A ação de sala não registra presença. Um aviso de audiência sem vínculo válido não expõe seus dados.

<a id="T13"></a>
#### T13 · Presenças e equipe vinculada

**Entrada** · Painel do responsável autorizado no compromisso.  
**Referência V4** · detalhe · designacao  
**Implementação** · `team` / `AttendanceBoardScreen.kt` / `AttendanceBoardController.kt`  
**Componentes** · ParticipantRow, StatusPill, ProgressSummary  
**Depende de** · [UI-00](#UI-00) · [T12](#T12)

- [ ] **T13.01** · Somar uma presença por pessoa natural, mostrando nome, papel, hora, forma de confirmação e executor designado.
- [ ] **T13.02** · Separar avisos de ausentes, ausência coletiva e falta de executor apto. Não exibir a localização dos colegas.
- [ ] **T13.03** · Permitir T14 quando editável. Refletir confirmações, inclusões e substituições da massa local.

**Aceite local** · Atuação individual conta uma pessoa. A responsável institucional não gera presença pessoal. Um participante comum não vê o painel.

### 1.3 F1 · Perfil, contatos e documentos

Usar o seletor de anexos em T25. Completar também o retorno de T08 à ficha restrita.

<a id="T20"></a>
#### T20 · Meu perfil e aparência

**Entrada** · Conta aprovada, pelo avatar ou menu.  
**Referência V4** · perfil  
**Implementação** · `profile` / `ProfileScreen.kt` / `ProfileController.kt`  
**Componentes** · Avatar, DataRow, ThemeSelector, SettingsRow  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T20.01** · Mostrar nome, CPF mascarado, OAB quando cadastrada, e-mail, telefone, cidade e UF, sem papel global.
- [ ] **T20.02** · Abrir ficha própria, contatos, configurações, sessões e saída. Manter os dados cadastrais em consulta.
- [ ] **T20.03** · Usar a mesma escolha Claro ou Escuro na entrada, no cabeçalho e no perfil. Simular preferências diferentes por instalação, inclusive falha ao salvar.
- [ ] **T20.04** · Trocar o tema sem reconstruir a tela ou perder o foco, rolagem, rascunhos e anexos.

**Aceite local** · Os três seletores permanecem sincronizados. Sair oculta dados pessoais e conserva a preferência visual da instalação.

<a id="T21"></a>
#### T21 · Acessos e saída

**Entrada** · Menu do perfil da própria conta.  
**Referência V4** · perfil · sair e extensão proposta  
**Implementação** · `auth` / `SessionsScreen.kt` / `SessionsController.kt`  
**Componentes** · SessionRow, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T20](#T20)

- [ ] **T21.01** · Listar sessões fictícias por plataforma, dispositivo e última atividade. Identificar a atual.
- [ ] **T21.02** · Confirmar encerramento de outra sessão e atualizar a lista, mantendo a sessão em uso.
- [ ] **T21.03** · Ao sair da própria conta, limpar formulários, histórico e conteúdo privado. Simular a saída nas outras abas do mesmo navegador e o aviso de falha ao encerrar outro acesso.

**Aceite local** · Voltar não restaura a conta anterior. Encerrar um aparelho não encerra os demais. Bloqueio de versão não dispara a ação de sair.

<a id="T22"></a>
#### T22 · Meus contatos

**Entrada** · Lista privada de uma conta aprovada.  
**Referência V4** · prepostos  
**Implementação** · `contacts` / `DirectoryScreen.kt` / `DirectoryController.kt`  
**Componentes** · SearchField, StatusFilter, PersonRow, EmptyState  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T22.01** · Exibir quantidade e pendências primeiro. Buscar por nome ignorando acentos ou por dígitos do CPF.
- [ ] **T22.02** · Filtrar por aprovado, pendente, complemento solicitado, reprovado e suspenso. Simular paginação, diretório vazio e busca sem resultados.
- [ ] **T22.03** · Exibir CPF mascarado, abrir ficha e adicionar contato. Reaproveitar a seleção no editor de equipe com o filtro de elegibilidade.

**Aceite local** · Uma lista privada não expõe contatos de outra conta. Voltar preserva a busca. A ficha não define função permanente.

<a id="T23"></a>
#### T23 · Consultar CPF e vincular pessoa existente

**Entrada** · Adicionar contato em T22.  
**Referência V4** · cadastro · consulta  
**Implementação** · `contacts` / `ContactLookupScreen.kt` / `ContactLookupController.kt`  
**Componentes** · CpfField, MatchCard, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T22](#T22)

- [ ] **T23.01** · Aplicar máscara e verificação local de CPF. Aguardar confirmação antes de exibir a correspondência fictícia.
- [ ] **T23.02** · Tratar CPF próprio, já vinculado, existente disponível, novo e indisponível. Evitar exposição antecipada dos dados pessoais.
- [ ] **T23.03** · Pedir confirmação para vincular, abrir a ficha se já vinculado ou seguir para T24 se novo.
- [ ] **T23.04** · Simular consulta expirada ou cadastro que mudou durante o preenchimento. Pedir nova consulta antes de prosseguir.

**Aceite local** · O mesmo CPF aparece em listas privadas distintas com uma única conta. Adicionar à lista não altera a equipe nem os documentos.

<a id="T24"></a>
#### T24 · Novo cadastro para análise da EZ-Doc

**Entrada** · CPF consultado sem cadastro anterior.  
**Referência V4** · cadastro · novo  
**Implementação** · `contacts` / `NewPersonScreen.kt` / `NewPersonController.kt`  
**Componentes** · PersonForm, PhoneField, RegionField, InlineError  
**Depende de** · [UI-00](#UI-00) · [T23](#T23)

- [ ] **T24.01** · Exibir CPF bloqueado. Validar nome e sobrenome até 100 caracteres, telefone com DDD de 10 ou 11 dígitos e e-mail até 120.
- [ ] **T24.02** · Permitir cidade até 80 caracteres com letra, UF válida e OAB até 25 com ao menos um dígito se preenchida. Não incluir função ou documento sem exigência.
- [ ] **T24.03** · Simular Enviar para análise e o caso de CPF recém-cadastrado por outra pessoa. Neste caso retornar à consulta para propor o vínculo existente.
- [ ] **T24.04** · Mostrar análise pendente e impedir a designação até a aprovação simulada da EZ-Doc.

**Aceite local** · Nome incompleto, telefone sem DDD e e-mail incorreto exibem erro junto ao campo. A nova pessoa não inicia aprovada.

<a id="T26"></a>
#### T26 · Seletor, câmera, progresso e retomada

**Entrada** · Componente de ata, complementação e conversa da F2. Usar apenas metadados e arquivos fictícios.  
**Referência V4** · Componente transversal  
**Implementação** · `files` / `TransferScreen.kt` / `TransferController.kt`  
**Componentes** · FilePicker, CameraAction, Progress, Retry, FileRow  
**Depende de** · [UI-00](#UI-00) · [T01](#T01)

- [ ] **T26.01** · Configurar formatos por finalidade no cenário. Oferecer PDF, JPG, JPEG, PNG, DOC, DOCX, XLS, XLSX e variações permitidas. Representar seleção única, múltipla e câmera.
- [ ] **T26.02** · Exibir nome, tipo, tamanho e opção de remover. Simular arquivo vazio, extensão recusada, cancelamento do seletor e permissão negada.
- [ ] **T26.03** · Animar progresso por etapas com dados locais. Simular perda de conexão e retomada do último ponto, inclusive após desbloqueio.
- [ ] **T26.04** · Distinguir transferência, análise do arquivo, liberação e vínculo definitivo. Permitir cancelar o provisório e preservar o documento já protocolado.
- [ ] **T26.05** · Simular recusa por tamanho, falta de espaço, necessidade de selecionar novamente o arquivo e ação de salvar uma cópia autorizada.

**Aceite local** · Um arquivo fictício de 20 MiB avança sem o antigo teto de 15 MB. A recusa explica o motivo. A conclusão da transferência não confirma a operação de negócio.

<a id="T25"></a>
#### T25 · Ficha, documentos e complementação

**Entrada** · Ficha autorizada ou formulário restrito de T08.  
**Referência V4** · cadastro · ficha ou modal restrito  
**Implementação** · `contacts` / `PersonRecordScreen.kt` / `PersonRecordController.kt`  
**Componentes** · DataRow, StatusPanel, RequestForm, FileTray, Timeline, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T23](#T23) · [T26](#T26)

- [ ] **T25.01** · Exibir dados próprios ou projeção mascarada de terceiro. Reservar motivo, histórico sensível e documentos para a pessoa ou o criador ainda vinculado.
- [ ] **T25.02** · Quando o pedido exigir informação, solicitar texto obrigatório de até 700 caracteres sem anexo. Quando exigir documento, solicitar um ou mais arquivos de exemplo e permitir observação.
- [ ] **T25.03** · Simular entrega, retorno à análise e pedido encerrado durante a edição. Reutilizar o mesmo formulário no diálogo restrito de T08.
- [ ] **T25.04** · Representar abertura de documentos autorizados. Na remoção, avisar se houver compromissos ativos e confirmar a retirada apenas da lista de contatos.

**Aceite local** · Remover o vínculo privado não cancela audiência. Outro contato não vê documentos restritos. Responder a uma exigência no acesso não libera a pauta.

### 1.4 F1 · Equipe, presença, encerramento e ata

Alterar equipe e verificar o efeito na pauta. Percorrer presença no prazo, atraso, substituição, encerramento e ata.

<a id="T14"></a>
#### T14 · Montar ou alterar equipe

**Entrada** · Correspondente de um compromisso ou destinatário de uma oferta.  
**Referência V4** · designacao  
**Implementação** · `team` / `TeamEditorScreen.kt` / `TeamEditorController.kt`  
**Componentes** · ModeSelector, ContactPicker, RoleSelector, ExecutorSelector, SummaryCard  
**Depende de** · [UI-00](#UI-00) · [T12](#T12) · [T22](#T22)

- [ ] **T14.01** · Reutilizar o editor nos dois contextos, com rascunho independente por compromisso ou oferta.
- [ ] **T14.02** · Buscar contatos aprovados por nome ou CPF. Manter os vinculados atuais que saíram da lista privada.
- [ ] **T14.03** · Oferecer Não participa, Advogado e Preposto. Validar OAB, papéis incompatíveis, pessoas duplicadas e composição exigida por tipo de compromisso.
- [ ] **T14.04** · Selecionar automaticamente o único executor da função. Havendo vários integrantes, exigir a escolha de um executor por função. Mostrar contagem e pendências.
- [ ] **T14.05** · Em atuação individual exibir apenas o correspondente com OAB, indicar quem sairá e preservar a seleção durante busca e redimensionamento.

**Aceite local** · Impedir audiência coletiva sem advogado ou preposto, sobreposição indevida de funções e atuação individual sem OAB. Respeitar a expiração da oferta no cenário.

<a id="T15"></a>
#### T15 · Revisão, confirmação e histórico da equipe

**Entrada** · Rascunho válido em T14 ou consulta de equipe salva.  
**Referência V4** · designacao · modal  
**Implementação** · `team` / `TeamReviewScreen.kt` / `TeamReviewController.kt`  
**Componentes** · DiffList, Timeline, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T14](#T14)

- [ ] **T15.01** · Revisar entradas, saídas, pessoas designadas e valor da oferta, quando houver. Impedir salvar sem alteração e confirmar descarte.
- [ ] **T15.02** · Simular Salvar equipe ou Aceitar oferta, conforme a origem. Manter a oferta disponível ao cancelar antes do vencimento.
- [ ] **T15.03** · Atualizar o histórico local com autor e horário. Simular alteração concorrente e pedir nova revisão preservando a composição vigente.

**Aceite local** · Uma alteração confirmada afeta somente o compromisso selecionado. Um participante retirado perde o acesso ao detalhe no cenário.

<a id="T16"></a>
#### T16 · Confirmar presença sem localização

**Entrada** · Presencial e online para todos os vinculados na F1.  
**Referência V4** · checkin · F1  
**Implementação** · `attendance` / `CheckInScreen.kt` / `CheckInController.kt`  
**Componentes** · EventHeader, DeadlineBanner, ConfirmDialog, ReceiptCard  
**Depende de** · [UI-00](#UI-00) · [T12](#T12)

- [ ] **T16.01** · Abrir duas horas antes e mostrar prazo de uma hora antes do início. Aceitar presença em atraso até o término. Omitir mapa, posição, permissão e justificativa geográfica.
- [ ] **T16.02** · Oferecer confirmação separada da entrada na sala. Mostrar compromisso e horário no diálogo. Cancelar preserva a pendência.
- [ ] **T16.03** · Confirmar somente a presença da pessoa em uso e desativar duplo toque. Não permitir escolher outro CPF nem alterar o horário.
- [ ] **T16.04** · Mostrar recibo com horário de São Paulo do cenário e aviso de sucesso no topo. Simular falha, repetição e consulta da presença já registrada.
- [ ] **T16.05** · Propagar a alteração local pela Shell ao início, à pauta, ao painel e aos avisos.

**Aceite local** · Testar um segundo antes, no limite exato e um segundo após o prazo. Apenas o último é atraso. Nenhum cenário pede GPS. Um CPF com dois papéis gera um recibo.

<a id="T35"></a>
#### T35 · Alerta de ausência coletiva e reprogramação

**Entrada** · Avisos em T11 e T12, sem botão de WhatsApp nem aba de atendimento na F1.  
**Referência V4** · Avisos na pauta e no detalhe  
**Implementação** · `attendance` / `CoverageStatusScreen.kt` / `CoverageStatusController.kt`  
**Componentes** · Banner, Deadline, StatusPill  
**Depende de** · [UI-00](#UI-00) · [T16](#T16)

- [ ] **T35.01** · Usar o relógio do cenário para avançar da abertura da presença até uma hora antes da audiência. Comparar equipes com zero, uma ou todas as presenças.
- [ ] **T35.02** · Na ausência de todos, mostrar o aviso coletivo uma única vez quando autorizado, sem expor dados dos colegas ou da operação. O usuário não precisa acionar a empresa.
- [ ] **T35.03** · Representar o mesmo incidente interno e de WhatsApp nos cenários de aplicativo aberto e de reabertura após o prazo. Não enviar mensagens reais. Preservar o estado do alerta quando houver confirmação tardia.
- [ ] **T35.04** · Simular lembretes pessoais de 15 em 15 minutos, troca de equipe, mudança de horário, retirada de acesso e retorno ao detalhe atualizado.

**Aceite local** · Uma presença no prazo evita o aviso coletivo. Os demais continuam pendentes. Sem nenhuma presença, a reabertura retrata o incidente ocorrido, sem duplicá-lo ou exigir ação manual.

<a id="T17"></a>
#### T17 · Concluir atendimento

**Entrada** · A partir do horário previsto, para correspondente ou executor com presença própria.  
**Referência V4** · detalhe · confirmação  
**Implementação** · `attendance` / `FinishScreen.kt` / `FinishController.kt`  
**Componentes** · AttendanceSummary, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T16](#T16)

- [ ] **T17.01** · Exibir Concluir atendimento apenas em compromisso ativo, no horário permitido e com pelo menos um executor apto.
- [ ] **T17.02** · Explicar que a coleta será encerrada e pedir ciência explícita se ainda houver ausentes. Não marcar essas pessoas como presentes.
- [ ] **T17.03** · Simular conclusão, conflito e correção posterior pela EZ-Doc. Bloquear novas presenças e recalcular o prazo da ata de audiência pelo término efetivo.

**Aceite local** · Término antecipado ou sem presença própria é recusado. Duplo toque não reinicia as 24 horas. Diligência concluída não gera ata.

<a id="T18"></a>
#### T18 · Pendências e envio da ata

**Entrada** · Qualquer pessoa vinculada após o término de uma audiência, inclusive quem não executa.  
**Referência V4** · ata  
**Implementação** · `minutes` / `SubmitMinutesScreen.kt` / `SubmitMinutesController.kt`  
**Componentes** · DeadlineBanner, DocumentPicker, UploadProgress, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T12](#T12) · [T26](#T26)

- [ ] **T18.01** · Listar pendências por prazo e abrir o processo escolhido, distinguindo o caso de ata já recebida.
- [ ] **T18.02** · Selecionar arquivo ou foto de teste, mostrar nome, tipo e tamanho. Permitir remover ou trocar antes da confirmação, sem limite fixo de tamanho.
- [ ] **T18.03** · Exibir o processo e o arquivo no diálogo de revisão. Explicar que após o protocolo a ata não pode ser substituída.
- [ ] **T18.04** · Reutilizar T26. Simular progresso, cancelamento, interrupção e retomada. Somente o protocolo aceito encerra a pendência.
- [ ] **T18.05** · Simular envio simultâneo por duas pessoas. Se o outro envio vencer, retirar o arquivo provisório próprio e abrir T19 com o protocolo vencedor.

**Aceite local** · Ambos os participantes veem o mesmo protocolo. O progresso de 100% sem protocolo mantém a pendência. O autor pode estar sem presença registrada.

<a id="T19"></a>
#### T19 · Ata enviada

**Entrada** · Pessoas vinculadas após o primeiro envio aceito.  
**Referência V4** · ata · recibo  
**Implementação** · `minutes` / `MinutesReceiptScreen.kt` / `MinutesReceiptController.kt`  
**Componentes** · ReceiptCard, FileRow, DownloadAction  
**Depende de** · [UI-00](#UI-00) · [T18](#T18)

- [ ] **T19.01** · Exibir processo, autor, horário e nome do documento recebido no cenário.
- [ ] **T19.02** · Apresentar a ação de baixar o exemplo com estados de sucesso, indisponibilidade e acesso perdido. Não oferecer substituição.
- [ ] **T19.03** · Atualizar contagens e avisos de todos os participantes fictícios pela Shell.

**Aceite local** · Outra conta vinculada vê o mesmo documento. Ao remover seu vínculo, nem o nome nem a ação de arquivo ficam acessíveis.

### 1.5 F1 · Ofertas, financeiro e notificações

Aceitar uma oferta e encontrá-la na pauta. Verificar os recibos e a entrada por avisos.

<a id="T27"></a>
#### T27 · Ofertas disponíveis

**Entrada** · Área de ofertas do participante elegível.  
**Referência V4** · ofertas  
**Implementação** · `offers` / `OffersScreen.kt` / `OffersController.kt`  
**Componentes** · OfferCard, Countdown, EmptyState  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T27.01** · Listar apenas os convites disponíveis para a conta atual, com modalidade, data, local, valor e validade.
- [ ] **T27.02** · Exibir contagem regressiva pelo relógio controlado. Na janela inicial de 30 minutos, alertar quando faltarem 5 minutos. Simular expiração durante a ausência do usuário.
- [ ] **T27.03** · Abrir detalhes e histórico. Atualizar o contador ao decidir ou perder o prazo de uma oferta.

**Aceite local** · Não exibir outros candidatos. O relógio do cenário permite reproduzir as situações com e sem convites.

<a id="T28"></a>
#### T28 · Detalhes, aceite e recusa

**Entrada** · Detalhe de uma oferta destinada à pessoa atual.  
**Referência V4** · oferta · designacao  
**Implementação** · `offers` / `OfferDetailScreen.kt` / `OfferDetailController.kt`  
**Componentes** · EventHeader, OfferTimer, Fee, TeamEditor, ConfirmDialog  
**Depende de** · [UI-00](#UI-00) · [T27](#T27) · [T15](#T15)

- [ ] **T28.01** · Apresentar termos, endereço, honorários, orientações e prazo. Desabilitar ações de oferta vencida.
- [ ] **T28.02** · Em Definir participantes abrir T14 no contexto da oferta. Revisar composição e valor em T15 antes de confirmar o aceite.
- [ ] **T28.03** · Confirmar Recusar oferta sem criar compromisso. Cancelar o diálogo mantém o convite disponível enquanto válido.
- [ ] **T28.04** · Simular sucesso, expiração durante edição e decisão concorrente. Atualizar a lista e oferecer Ver compromisso somente no aceite válido.

**Aceite local** · Uma oferta aceita cria um único compromisso no cenário. A recusa não cria compromisso e a interface não escolhe o próximo destinatário.

<a id="T29"></a>
#### T29 · Histórico de ofertas

**Entrada** · Histórico em Ofertas.  
**Referência V4** · historico  
**Implementação** · `offers` / `OfferHistoryScreen.kt` / `OfferHistoryController.kt`  
**Componentes** · FilterTabs, OfferRow, StatusPill  
**Depende de** · [UI-00](#UI-00) · [T27](#T27)

- [ ] **T29.01** · Implementar Todas, Abertas, Aceitas, Recusadas e Expiradas. Paginar a lista local sem duplicatas.
- [ ] **T29.02** · Mostrar estado e data de decisão da própria conta. Permitir Ver compromisso somente quando ainda houver participação.
- [ ] **T29.03** · Preservar filtro e posição ao retornar do detalhe.

**Aceite local** · Uma retirada de equipe conserva o histórico do convite sem expor o processo após a perda de acesso.

<a id="T30"></a>
#### T30 · Resumo financeiro e lançamentos

**Entrada** · Conta com acesso financeiro como correspondente ou favorecido.  
**Referência V4** · financeiro  
**Implementação** · `finance` / `StatementScreen.kt` / `StatementController.kt`  
**Componentes** · MoneySummary, PeriodPicker, FilterTabs, PaymentRow  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T30.01** · Iniciar em 30 dias, com opções de 7, 15, 30 e 90 dias. Mostrar totais A receber e Recebido em reais.
- [ ] **T30.02** · Filtrar Todos, A receber e Pagos mantendo os totais do período. Exibir extrato vazio e navegação por lançamentos.
- [ ] **T30.03** · Abrir solicitações de e-mail e fila própria. Simular retirada da permissão e ocultar ações e valores.

**Aceite local** · Cada conta vê apenas seus lançamentos. Selecionar Pagos não apaga o total a receber. Os cálculos do cenário usam centavos inteiros.

<a id="T31"></a>
#### T31 · Pagamento e comprovante

**Entrada** · Lançamento da própria pessoa.  
**Referência V4** · comprovante  
**Implementação** · `finance` / `PaymentDetailScreen.kt` / `PaymentDetailController.kt`  
**Componentes** · ReceiptCard, DataRow, PrintAction  
**Depende de** · [UI-00](#UI-00) · [T30](#T30)

- [ ] **T31.01** · Exibir serviço, processo, favorecido, data do serviço ou de pagamento, situação e valor.
- [ ] **T31.02** · Se pendente, mostrar acompanhamento. Se pago, apresentar comprovante, prévia de impressão e solicitação por e-mail.
- [ ] **T31.03** · Montar a prévia de impressão em tema claro e sem barras nas três plataformas. Ao fechar manter o tema escolhido. Reservar a dúvida no chat à F2.

**Aceite local** · Uma pendência não apresenta comprovante de pagamento. Um lançamento alheio abre o estado de acesso indisponível.

<a id="T32"></a>
#### T32 · Resumo diário, e-mail e protocolos

**Entrada** · Resumo por dia ou comprovante pago.  
**Referência V4** · financeiro · comprovante · modais  
**Implementação** · `finance` / `MailRequestsScreen.kt` / `MailRequestsController.kt`  
**Componentes** · DatePicker, PreviewList, ConfirmDialog, RequestHistory  
**Depende de** · [UI-00](#UI-00) · [T30](#T30) · [T31](#T31)

- [ ] **T32.01** · Listar dias com lançamentos para o resumo ou usar o pagamento quitado. Preparar prévia com o cenário selecionado.
- [ ] **T32.02** · Mostrar o total, os itens e o endereço cadastrado sem edição. Tratar ausência de e-mail ou de lançamentos.
- [ ] **T32.03** · Confirmar a solicitação simulada e apresentar protocolo. Em repetição, mostrar o protocolo existente.
- [ ] **T32.04** · Abrir a fila pessoal com destino, favorecido, situação, datas, itens e eventual falha. Distinguir solicitação em fila de entrega concluída.

**Aceite local** · Cancelar a prévia não cria protocolo. Duplo toque produz uma solicitação. Nenhum e-mail real é disparado nesta etapa.

<a id="T33"></a>
#### T33 · Central de notificações

**Entrada** · Sino, contador ou abertura de aviso simulado.  
**Referência V4** · notificacoes  
**Implementação** · `notifications` / `InboxScreen.kt` / `InboxController.kt`  
**Componentes** · NoticeRow, Badge, EmptyState, TopToast  
**Depende de** · [UI-00](#UI-00) · [T09](#T09)

- [ ] **T33.01** · Montar lista com horário, assunto, título, mensagem, lidos e não lidos. Incluir paginação e estado vazio.
- [ ] **T33.02** · Marcar um item como lido e encaminhar pela Shell. Com vínculo removido, mostrar mensagem neutra e permanecer na central ou voltar à pauta.
- [ ] **T33.03** · Em Marcar todas, alterar apenas o conjunto recebido até o toque. Atualizar o indicador global.
- [ ] **T33.04** · Inserir novos avisos localmente, eliminar duplicatas e apresentar o aviso de topo dentro da área segura.

**Aceite local** · Aviso de outra conta não revela conteúdo. Um item que chega durante Marcar todas continua marcado como novo.

<a id="T34"></a>
#### T34 · Preferências e notificações do sistema

**Entrada** · Preferências de conta e de instalação. A notificação bloqueada da V4 é referência do sistema operacional.  
**Referência V4** · perfil · lockscreen  
**Implementação** · `notifications` / `DeliverySettingsScreen.kt` / `DeliverySettingsController.kt`  
**Componentes** · SwitchRow, PermissionHint, SettingsAction  
**Depende de** · [UI-00](#UI-00) · [T33](#T33)

- [ ] **T34.01** · Exibir preferências de compromissos e presença, ofertas, cadastro e entrega neste dispositivo. Incluir Mensagens apenas na F2.
- [ ] **T34.02** · Simular permissão de push no Android, iOS e navegador compatível. Representar autorização, recusa, revogação, navegador sem suporte e orientação para os ajustes.
- [ ] **T34.03** · Alterar a preferência do dispositivo sem apagar a central. Manter as opções de assunto separadas da permissão do sistema.
- [ ] **T34.04** · Simular o toque em uma notificação com título discreto, sem elaborar uma tela de bloqueio falsa. Passar por T01, autenticação e validação do destino.

**Aceite local** · Permissão negada preserva a central. Um aviso de chat não abre conversa na F1. Com versão divergente a Shell interrompe a abertura em T02.

### 1.6 F2 · Localização e atendimento

Iniciar somente depois de Q15. Repetir o ciclo de interface e aceite da fase com cenários locais de localização e conversa.

<a id="T36"></a>
#### T36 · Localização e mapa

**Entrada** · Somente em compromisso presencial da F2, com leituras geográficas de teste.  
**Referência V4** · checkin · GPS  
**Implementação** · `attendance` / `LocationCheckScreen.kt` / `LocationCheckController.kt`  
**Componentes** · LocationStatus, VenueMap, Legend, Retry, ReasonField  
**Depende de** · [Q15](#Q15) · [T16](#T16)

- [ ] **T36.01** · Explicar a finalidade e simular o pedido de acesso em uso. Aguardar ação explícita antes de incorporar a leitura ao cenário.
- [ ] **T36.02** · Mostrar precisão, ponto do GPS e logo abaixo mapa com local, pessoa, legenda, direção e perímetro. Sem leitura, omitir o marcador pessoal.
- [ ] **T36.03** · Simular atualização, tempo esgotado, baixa precisão, leitura antiga, negação e destino sem posição conhecida.
- [ ] **T36.04** · Considerar 300 m dentro do perímetro. Fora ou sem leitura válida, exigir justificativa de 10 a 500 caracteres. Revisar o registro antes da conclusão.
- [ ] **T36.05** · Mostrar recibo individual e manter a presença online no fluxo sem localização de T16.

**Aceite local** · Simular distâncias de 299, 300 e 301 metros e casos sem leitura. Apenas os casos manuais exigem justificativa. Audiências online não pedem GPS.

<a id="T37"></a>
#### T37 · Conversas e atendimento

**Entrada** · F2. Atendimento geral, por compromisso ou por dúvida financeira.  
**Referência V4** · chat · seletor  
**Implementação** · `chat` / `ThreadsScreen.kt` / `ThreadsController.kt`  
**Componentes** · ConversationPicker, UnreadBadge, EmptyState  
**Depende de** · [Q15](#Q15) · [T34](#T34) · [T31](#T31)

- [ ] **T37.01** · Habilitar menu, preferência de Mensagens e atalhos no compromisso e comprovante somente no cenário com chat ativo.
- [ ] **T37.02** · Separar Atendimento geral de assuntos vinculados. Uma dúvida de pagamento cria um rascunho revisável sem envio automático.
- [ ] **T37.03** · Ao simular perda de acesso, fechar o assunto, remover seu rascunho privado e atualizar contadores.

**Aceite local** · Trocar de conta não transfere a conversa nem o anexo. Se a função for desligada, os antigos atalhos não abrem o chat.

<a id="T38"></a>
#### T38 · Mensagens e anexos

**Entrada** · F2, em um assunto autorizado da conversa.  
**Referência V4** · chat · mensagens  
**Implementação** · `chat` / `ConversationScreen.kt` / `ConversationController.kt`  
**Componentes** · MessageBubble, Composer, AttachmentTray, ScrollToLatest  
**Depende de** · [Q15](#Q15) · [T37](#T37) · [T26](#T26)

- [ ] **T38.01** · Simular histórico paginado, mensagens novas e mudança dos indicadores de entrega e leitura. Preservar a posição ao exibir mensagens antigas.
- [ ] **T38.02** · Manter rascunho por sessão e assunto. Aceitar texto de até 2.000 caracteres, um anexo ou ambos. Exibir câmera, remover e progresso conforme T26.
- [ ] **T38.03** · Oferecer Enter para enviar e Shift+Enter para quebrar linha no teclado físico, respeitando a composição de texto. Exibir o campo acima do teclado virtual.
- [ ] **T38.04** · Simular falha e reenvio sem duplicar itens. Marcar leitura até a última mensagem visível e rolar automaticamente apenas quando a pessoa estiver no fim.

**Aceite local** · Texto vazio sem arquivo não pode ser enviado. A repetição cria uma única mensagem no cenário. A perda de vínculo impede consultar os anexos daquele assunto.

<a id="design"></a>
## 2. Base visual compartilhada

### 2.1 Preparação para a primeira tela

> **18/12/2026 — Base visual implementada (Rocco):** B01, B02, B03, B04 e UI-00 foram destravadas e implementadas/conferidas junto com B06, B08–B14 e B20 (ver `EZDOC_TRACKING_V1.md` §2 e `EZDOC_REGRAS_PROJETO.md` R-06). A nota de 17/12 (R-04) permanece apenas como registro histórico.

Na [seção 11](#anexo), executar a extração padrão e abrir `EZDOC_Telas/referencia/EZDOC_App_Unificado_v4.html` para comparação. Em `EZDOC_Telas`, executar `python recursos/extrair_v4.py --conferir`. Conservar os arquivos originais. Construir desde a primeira tela no código Kotlin do produto, com os mesmos componentes que serão distribuídos.

As tarefas abaixo preparam a apresentação. B02, B03 e B04 podem avançar juntas. Usar apenas os arquivos estáticos da aplicação Web ao navegar. Não é necessário obter credenciais, configurar o ambiente da empresa ou aguardar outro time.

<a id="B01"></a>

- [ ] **B01** · F1 · Arquitetura · Criar repositório, Gradle Wrapper, catálogo de versões e módulos comuns de apresentação e domínio. Incluir uma raiz Compose mínima para teste. **Aceite** · Checkout limpo compila módulos comuns sem configuração privada.


<a id="B02"></a>

- [ ] **B02** · F1 · Android · Configurar aplicativo, assinatura de teste e perfis de compilação. **Aceite** · Emulador e telefone carregam a Shell vazia. **Depende de** · B01.


<a id="B03"></a>

- [ ] **B03** · F1 · iOS · Integrar framework Kotlin com Xcode, host, assinaturas e capacidades de teste. **Aceite** · Simulador e aparelho abrem a Shell vazia no iPhone e iPad. **Depende de** · B01.


<a id="B04"></a>

- [ ] **B04** · F1 · Web · Configurar Compose Multiplatform com Kotlin/Wasm, alvo wasmJs, host estático local, histórico e prévia de impressão. **Aceite** · O navegador carrega o módulo .wasm da compilação local. Recarregar em um destino interno volta pela Shell. **Depende de** · B01.


<a id="B20"></a>

- [ ] **B20** · F1 · Plataformas · Incluir as declarações de arquivo, foto, câmera, biometria, notificações e localização futura ao configurar B02 a B04. Conferir os artefatos no primeiro build. **Aceite** · As capacidades estão declaradas. A compilação local não registra aparelhos, não envia avisos reais e não solicita ou coleta posição. **Depende de** · B02, B03, B04.

<a id="B06"></a>

- [ ] **B06** · F1 · Build · Versionar config/tempos.json e gerar AppTimings.kt por tarefa Gradle antes da compilação. **Aceite** · Alterar uma vez a configuração e recompilar atualiza as três plataformas. Injetar um relógio fixo nos cenários e testar os limites dos prazos. **Depende de** · B01.

<a id="B08"></a>

- [ ] **B08** · F1 · Design · Validar os hashes da V4, importar vetores, licença e fonte. Separar os dois recursos court. **Aceite** · Conferência de integridade sem divergência e ícones distinguíveis por caminho. **Depende de** · B01.

<a id="B09"></a>

- [ ] **B09** · F1 · Design · Gerar tema Light e Dark pelo catálogo único. Definir tipografia, formas e dimensões. **Aceite** · Compilar ambos os modos e falhar ao remover uma chave ou incluir literal no módulo visual. **Depende de** · B08.

<a id="B10"></a>

- [ ] **B10** · F1 · Design · Implementar carregadores de SVG nativos e Web com semântica de cor e cache. **Aceite** · Comparação visual de todos os ícones, marca e arte nas três plataformas e nos dois temas. **Depende de** · B02, B03, B04, B09.

<a id="B11"></a>

- [ ] **B11** · F1 · Interface · Construir catálogo de componentes compartilhados e variantes acessíveis. **Aceite** · Catálogo cobre normal, foco, processando, erro, desabilitado e temas. **Depende de** · B09.

<a id="B12"></a>

- [ ] **B12** · F1 · Arquitetura · Definir ShellPort, destinos de navegação, ciclo por identidade e eventos locais de mudança. **Aceite** · Regra de build rejeita dependência de controller entre features. **Depende de** · B01.

<a id="B13"></a>

- [ ] **B13** · F1 · Shell · Criar raiz, navegação protegida, histórico, hosts de modal e de avisos superiores. **Aceite** · Telas públicas e privadas usam uma única raiz e Voltar mantém proteção. **Depende de** · B11, B12.

<a id="B14"></a>

- [ ] **B14** · F1 · Shell · Implementar janela adaptativa, orientação, safe area e teclado nas três plataformas. **Aceite** · Testes com rotação e recorte não cortam botões, texto ou imagens. **Depende de** · B02, B03, B04, B13.

<a id="UI-00"></a>

- [ ] **UI-00** · Montar a compilação local das três plataformas com objetos fictícios, relógio controlável e seleção de cenário pelo ambiente de teste. **Aceite** · Abrir a Shell, alternar tema e injetar espera, sucesso e falha sem conexão de negócio. Reiniciar o cenário restaura os dados iniciais. **Depende de** · B01, B02, B03, B04, B20, B06, B08, B09, B10, B11, B12, B13, B14.


### 2.2 Onde criar cada parte

| Local | Responsabilidade nesta etapa |
| --- | --- |
| `apps/androidApp`, `apps/iosApp`, `apps/webApp` | Abrir a mesma raiz Compose em cada destino. O host Web inicializa o módulo .wasm. |
| `shared/bootstrap` | Montar as dependências por construtor. Somente a variante local recebe os cenários. |
| `shared/shell` | T01, T02 e T09. `ShellController` governa as entradas, a janela, os avisos, o histórico e os eventos entre módulos. |
| `shared/core/design` e `shared/core/ui` | Gerar os temas e expor componentes parametrizados por tipo, estado e comportamento. |
| `shared/core/files` | T26, seleção, progressos e recuperação local de uma interrupção. |
| `shared/features/<módulo>` | Criar um pacote por módulo indicado na seção 1. Adiar `chat` e os componentes de GPS até a F2. |
| `shared/core/testing` | Somente na montagem local ou nos testes. Objetos de exemplo, relógio, eventos de troca de conta e falhas controladas. |
| `quality/screenshots` | Evidências por revisão, ficha, cenário, tamanho, orientação, tema e plataforma. |

Dentro de cada módulo, manter código compartilhado em `src/commonMain/kotlin/<namespace>/`. Separar os adaptadores de janela e recursos por `androidMain`, `iosMain` e `wasmJsMain`. Manter testes comuns em `commonTest`. Um tipo principal por arquivo. Compartilhar comportamento por interfaces pequenas, composição e delegação.

Para T16, por exemplo, criar `model/Attendance.kt` e `model/AttendanceWindow.kt` para as regras. Separar `view/CheckInScreen.kt` dos componentes `CheckInReceipt.kt` e `AttendanceDeadline.kt`. Em `controller/`, separar `CheckInController.kt`, `CheckInAction.kt`, `CheckInState.kt` e `CheckInEffect.kt`. Em `repository/AttendanceRepository.kt`, modelar as operações da pessoa no domínio. A implementação local fica no código de teste. Repetir a estrutura apenas onde houver responsabilidade real.

### 2.3 Como fazer as telas funcionarem juntas

A View recebe um estado e emite ações. O Controller valida a intenção, evita dois envios, altera o estado e comunica a Shell. Um repositório em memória por cenário conserva as alterações entre as telas. As Views não conhecem a origem dos dados. Não importar o Controller de outra funcionalidade.

```kotlin
interface FeatureController<S, A> {
    val state: StateFlow<S>
    fun dispatch(action: A)
}

interface ShellPort {
    fun navigate(route: AppRoute)
    fun publish(event: AppEvent)
    fun back()
}

sealed interface AppEvent {
    data class AttendanceSaved(val eventId: String) : AppEvent
    data class TeamChanged(val eventId: String) : AppEvent
    data class MinutesFiled(val eventId: String) : AppEvent
    data class OfferAccepted(val eventId: String) : AppEvent
    data class AccessLost(val eventId: String) : AppEvent
    data object SessionEnded : AppEvent
}
```

**Exemplo em T16** · A pessoa escolhe Confirmar presença. Cancelar mantém o compromisso pendente. Confirmar faz o Controller consultar o relógio do cenário e atualizar a participação certa. Ao receber o comprovante, o Controller publica `AttendanceSaved(eventId)`. A Shell atualiza T10, T11, T12 e T13. Voltar e reabrir a audiência deve mostrar o mesmo horário. Testar também espera, falha recuperável e retirada do vínculo com o diálogo aberto.

Guardar as mudanças por conta e compromisso em um único cenário. Um exemplo estático diferente em cada tela esconderia erros de navegação. Usar uma única identidade em quatro compromissos, alternando funções. Em T18, permitir que outra pessoa do mesmo cenário protocole primeiro. A troca de conta limpa o estado privado visível, mas preserva fatos compartilhados que o próximo participante tem permissão de consultar.

Fixar a hora de São Paulo no relógio de teste e avançá-la sem esperar minutos reais. Executar testes de recarga e reabertura com o estado inicial explicitamente preparado pelo ambiente. Para alterações de layout, preservar filtros, aba, rolagem e conteúdo em edição. Ao testar uma falha, o próprio roteiro injeta a próxima resposta local. Nenhum desses controles aparece na interface do participante.

### 2.4 Catálogo de componentes

| Componente reutilizável | Parâmetros e variações | Uso principal |
| --- | --- | --- |
| ShellScaffold e AuthFrame | tipo de navegação, política de áreas seguras, ações, título, arte | Todas as rotas e fluxo público |
| AppIcon e Brand | chave SVG, papel de cor, tamanho visual, descrição, decoração | Ícones, marca e botões |
| AppButton e IconAction | prioridade, destrutivo, progresso, ícone, texto, habilitação | Entrada, envio, aceite e cancelamento |
| FormField | máscara, teclado, visibilidade, limite, erro, foco e ação do teclado | CPF, senha, telefone, e-mail, código, justificativa e texto |
| ChoiceGroup, StatusFilter e Tabs | opções tipadas, seleção, variante compacta, contagem | Canal, equipe, extrato, ofertas, preferências e tema |
| AsyncContent | carregamento, falha, vazio, conteúdo, nova tentativa e atualização parcial | Telas com consulta |
| InfoCard, DataRow e StatusPill | ícone, rótulo, valor, estado semântico, ação de linha | Cadastro, evento, equipe, histórico e financeiro |
| ConfirmDialog | título, corpo, resumo, ação, risco, cancelamento e envio | Check-in, término, exclusão de vínculo, oferta, equipe e ata |
| TopToast e Banner | severidade, identificador, duração, ação e anúncio acessível | Avisos transitórios e pendências persistentes |
| MonthGrid, WeekStrip e Deadline | data, fuso, contagens, dia selecionado, relógio e instante limite | Início, pauta, presença, oferta e ata |
| TeamEditor | contexto de oferta ou compromisso, elegibilidade, modo, revisão e alterações | Mesma regra no aceite e na troca de equipe |
| AttachmentPicker e TransferPanel | finalidade, seleção única ou múltipla, foto, progresso, cancelamento | Ata, documentos e chat |
| ReceiptCard e PrintLayout | tipo, autoria, horário, arquivo, modo de impressão e privacidade | Presença, ata e pagamentos |

Um componente que passa a exigir combinações contraditórias deve ganhar variantes tipadas ou componentes menores. A regra de decisão permanece no Controller. Por exemplo, o mesmo diálogo recebe um resumo distinto para encerrar atendimento e confirmar o envio de ata.

### 2.5 Orientação, área útil e acessibilidade

| Contexto | Política | Critério |
| --- | --- | --- |
| Android em aparelho classificado como telefone | Solicitar apenas retrato na Activity. Tratar a política pelo tipo de dispositivo, separadamente da largura atual da janela. | Girar o aparelho não deve trocar para interface horizontal em telefone. Se o sistema ignorar a trava, preservar a composição de telefone em contêiner vertical centralizado. |
| iPhone | Declarar somente `UIInterfaceOrientationPortrait` para telefone e alinhar o controller raiz. | Sem paisagem ou retrato invertido. Testar ao voltar de câmera e autenticação. |
| Tablet Android, dobrável expandido e iPad | Permitir retrato e paisagem. No iPad configurar as orientações correspondentes em `UISupportedInterfaceOrientations~ipad`. | Usar a janela corrente, inclusive tela dividida. Um tablet estreito usa uma coluna sem se tornar um telefone com trava. |
| Navegador, inclusive no telefone | Adaptar à janela e à orientação conforme o requisito de navegadores. | Redimensionar, girar, aplicar zoom e voltar pelo histórico sem exigir reinício. |

A orientação nativa pode ser limitada pelo sistema, principalmente em janelas grandes e dispositivos dobráveis Android. A garantia do produto deve ser testada na matriz física. Se a rotação for imposta pelo SO, manter a experiência de retrato do telefone sem esticar a interface. Na classificação proposta, dobrável fechado usa a política de telefone e aberto usa a de tablet [A3, I3].

- **Uma origem dos insets** · A Shell mede topo, recorte, navegação, região segura, dobradiça e teclado. Android usa insets de desenho seguro e IME. iOS usa safe area e interseção com o teclado. Web usa viewport utilizável, áreas seguras CSS e observação de redimensionamento. Retirar cada região uma vez. Quando teclado e navegação se sobrepõem usar a união efetiva, sem somar duas vezes [A4, I4].
- **Composição responsiva proposta** · Abaixo de 600 unidades lógicas, uma coluna e navegação inferior. De 600 a 839, trilho e uma ou duas colunas apenas se houver largura útil. A partir de 840, menu lateral e painéis complementares. Medir a área que sobra ao conteúdo. Se não couberem duas colunas com pelo menos 320 unidades úteis cada, retornar a uma. Usar dp no Android, unidades lógicas da UI no nativo e CSS px na Web. Quebras são parâmetros de layout, independentes da trava de orientação.
- **Formulários e leitura** · Limitar linha de formulário em desktop, preservar a proporção das imagens e levar rolagem ao corpo. Não reduzir todos os elementos por uma escala global. Permitir quebra de nome, e-mail, processo e títulos longos. Manter botões de pelo menos 48 unidades lógicas como meta do projeto e aceitar fonte ampliada até 200%. Validar contraste, alto contraste, navegação por teclado, TalkBack e VoiceOver sem depender apenas de cor.
- **Recursos do sistema** · O app hospeda todas as suas telas na Shell, inclusive erros e diálogos. Permissões, biometria, loja, seletor, impressão e notificação da tela bloqueada pertencem ao sistema ou navegador. A Shell controla o retorno e revalida o acesso.

### 2.6 Temas e recursos originais

**Fonte editável única** · Importar a base extraída em `shared/core/design/tokens/theme.json` e gerar `EzColors.kt`, `EzTheme.kt` e adaptações a partir dela. As folhas CSS da V4 são cópias de referência. Não editar cores em Views, controllers, CSS Web paralelo ou no Kotlin gerado. Validar contraste, chaves faltantes e semântica de ação e texto. O seletor grava LIGHT ou DARK para a instalação. Aplicar a escolha local imediatamente, inclusive antes de entrar. Simular preferência divergente entre instalações e preservar a escolha explícita mais recente. Em instalação sem preferência iniciar em Light. Imprimir em Light sem alterar a escolha geral.

**Carregamento de SVG no Android** · O carregador padrão de drawable de Compose Multiplatform tem restrição a SVG no Android [K2]. Manter os SVGs originais como arquivos, ler os bytes por chave e usar um adaptador com decodificador SVG compatível por plataforma. Provar currentColor, opacidade, viewBox, gradientes e máscaras com a arte real. Não redigitar caminhos como ImageVector nem trocar os desenhos por ícones semelhantes. O cache do pictograma inclui chave, escala, tom e tema. No Web e no iOS conferir a mesma saída e a licença da fonte.

#### Inventário de origem

O anexo deste Markdown contém os arquivos em `recursos/`. A extração confrontou o HTML avulso com o código-fonte da V4. Os três itens em Base64 correspondem, byte por byte, a dois SVGs e uma fonte WOFF2. O catálogo completo contém **49 SVGs estáticos**. O mapa dinâmico é tratado separadamente.

| Origem | Entrega em `recursos/` | Aplicação |
| --- | --- | --- |
| `js/data.js` e `js/app.js` | `svg/icons/`, 43 desenhos do catálogo | Navegação, ações e estados |
| `js/theme.js` e `js/comercial.js` | `svg/icons/sun.svg`, `moon.svg` e `whatsapp.svg` | Aparência. O WhatsApp da V4 é preservado como recurso de arquivo, sem atalho na F1 |
| `js/app.js` | `svg/logo.svg` | Símbolo com três camadas de opacidade. Compor ao lado do texto vivo **EZ-DOC** em Plus Jakarta Sans, peso 800, espaçamento de −0,055 em |
| `assets/` | `svg/court.svg` e `svg/favicon.svg` | Ilustração do fórum e ícone do navegador |
| `assets/fonts/` | `fontes/plus-jakarta-sans-latin-wght-normal.woff2` e `fontes/LICENSE` | Tipografia da interface, pesos variáveis de 200 a 800. Manter a licença ao distribuir |
| `js/map.js` e função `e` de `js/data.js` | `mapas/map.js` e `mapas/escape.js` | Referência de geometria e textos para a fase 2 |

**Fidelidade dos vetores.** Os 47 fragmentos originalmente embutidos no HTML estão preservados em `originais-inline.json`. Nos respectivos arquivos avulsos, o extrator adiciona somente a declaração XML `xmlns`. O manifesto registra o hash de cada representação. Conservar os caminhos, o `viewBox`, as opacidades, a espessura e os acabamentos. Identificar os recursos pelo caminho completo para distinguir a ilustração `svg/court.svg` do pictograma `svg/icons/court.svg`.

#### Uso por tela e estado

Os nomes curtos da tabela correspondem a `svg/icons/<nome>.svg`. Os elementos comuns da Shell são compartilhados pelas telas. Ações ausentes ou bloqueadas seguem as regras de fase, acesso e estado da respectiva tela.

| Tela ou estado | Recursos e comportamento |
| --- | --- |
| Acesso, primeiro acesso e recuperação | Símbolo e ilustração do fórum. `user`, `lock`, `eye`, `hide`, `arrow`, `back`, `mail` e `phone`. Alternar o olho conforme a visibilidade da senha |
| Shell e navegação | `home`, `calendar`, `briefcase`, `wallet`, `users`, `user`, `bell`, `chevron`, `back` e `logout`. As iniciais do avatar são texto |
| Aparência | `moon` oferece mudar para escuro. `sun` oferece mudar para claro. No perfil, cada opção exibe seu próprio símbolo |
| Início e calendário | Ilustração do fórum no destaque. `calendar`, `clock`, `pin`, `external`, `user`, `left`, `chevron`, `briefcase`, `file`, `wallet` e `users` |
| Pauta e detalhe | `calendar`, `pin` para endereço, `external` para sala, `file` para processo, `wallet` para honorários autorizados, `users` para equipe e `alert` para pendência |
| Participantes de audiência e de oferta | `users` para equipe, `user` para atuação individual, `search` para contatos, `check` para salvar e `back` para retornar |
| Presença na fase 1 | `clock`, `user`, `checkcircle` e `external` quando houver sala. Exibir confirmação sem mapa, distância, solicitação de GPS ou justificativa geográfica |
| Ata e anexos | `upload`, `camera`, `file`, `x`, `send`, `download`, `checkcircle` e `arrow`. Distinguir seleção, remoção, envio, recebimento e download |
| Ofertas, detalhe e histórico | `history`, `briefcase`, `clock`, `calendar`, `pin`, `file`, `users` e `arrow` |
| Financeiro, comprovante e e-mail | `clock`, `checkcircle`, `chevron`, `briefcase`, `calendar`, `file`, `user`, `mail`, `print` e marca na impressão |
| Perfil, contatos, cadastro e documentos | `user`, `briefcase`, `phone`, `mail`, `pin`, `users`, `plus`, `search`, `shield`, `paperclip`, `file`, `upload`, `download`, `check` e `x` |
| Notificações, avisos e confirmações | `bell`, ícone do assunto, `chevron`, `check`, `checkcircle`, `alert`, `info` e `x`. A prévia de bloqueio da V4 orienta o conteúdo da notificação do sistema |
| Fase 2, GPS e chat | `target`, `pin`, `refresh` e `alert` para localização. `message`, `paperclip`, `camera`, `file`, `x` e `send` para conversa |

O catálogo inclui também `court`, `filter`, `help` e `menu` para referência. A presença de um arquivo na pasta não cria uma ação nova. Para telas novas sem equivalente na V4, usar apenas símbolos adequados à função e sinalizar à equipe de design as lacunas de identidade.

#### Integração e validação

1. Importar `recursos/temas/tokens.v4.json` **uma vez** como base do catálogo central editável do aplicativo. Cada uma das 134 propriedades possui valores `light` e `dark`, incluindo 46 propriedades de mapa reservadas à fase 2. Os arquivos `temas/light.css` e `temas/dark.css` servem como referência congelada da V4. Gerar os adaptadores de todas as plataformas pelo mesmo catálogo do aplicativo.
2. Interpretar `#RGB`, `#RRGGBB` e `#RRGGBBAA` corretamente. Na conversão para uma representação ARGB, mover o último byte de alfa para o início. Tratar `art-rgb` como três canais e `art-filter` como efeito da ilustração. Validar chaves equivalentes nos dois modos e impedir literais de cor nas telas.
3. Carregar os arquivos locais por um componente compartilhado com chave de recurso, tamanho, cor semântica e descrição acessível. Resolver `currentColor` na renderização. A cor de um ícone no menu selecionado pode diferir do ícone usado em um botão. Manter as cores originais do favicon e da ilustração. Aplicar gradientes, corte e filtro no contêiner da arte, preservando a proporção 840 × 560.
4. Comparar a renderização de cada plataforma com a V4. Validar ícones 24 × 24, marca 42 × 44, linhas de 1,85 e de 1,8 unidades e gradientes do fórum. Essas são referências vetoriais, independentes da área de toque. Conferir a tipografia com nomes acentuados, valores em reais e datas. Se o carregador exigir outro formato de fonte, gerar uma cópia derivada da mesma família e conferir métricas e pesos antes da homologação.
5. Na fase 2, tomar `streetMap` (660 × 400) como ilustração de referência e `locationDiagram` (660 × 416) como referência do diagrama orientado ao norte. Reaproveitar as geometrias estáticas, parametrizar rótulos, direção, distância e raio e omitir o marcador pessoal quando a posição estiver indisponível. O desenho fixo das ruas só se aplica aos exemplos da V4. A posição real exige dados geográficos do compromisso. Manter a confirmação online independente de GPS.
6. Conferir o conteúdo do pacote com `python recursos/extrair_v4.py --conferir`. O arquivo `recursos/LEIAME.md` explica como repetir a extração usando os dois originais. Para aceitar a entrega, exigir conferência de integridade e comparação visual em ambos os temas, no celular em retrato e nos tablets e navegadores nas duas orientações.

### 2.7 Permissões no primeiro build

B20 prepara os manifestos e as descrições de uso já no primeiro build. Declarar notificações no iOS e preparar os recursos do navegador. Usar seletores de documentos e de fotos. Nesta etapa, simular na Shell o resultado de cada interação externa, inclusive cancelamento e indisponibilidade. A F1 inteira permite confirmar presença sem localização.

Trecho proposto de `AndroidManifest.xml` para a captura própria. Não solicitar leitura ampla do armazenamento. Um seletor de documentos já concede acesso ao item escolhido. Conservar a concessão de leitura para retomada somente onde for permitida ou usar uma cópia temporária protegida. Não solicitar acesso permanente à localização, contatos do telefone ou SMS [A5–A8].

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-feature android:name="android.hardware.camera.any" android:required="false" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
</manifest>
```

Mesclar as entradas acima no manifesto do projeto. Para o iOS, informar em português no `Info.plist` o motivo de cada pedido. Exemplos de textos a validar na distribuição [I5–I9].

| Chave | Texto para a pessoa |
| --- | --- |
| NSFaceIDUsageDescription | Use o Face ID para proteger o acesso à sua conta EZ-Doc. |
| NSCameraUsageDescription | Use a câmera para fotografar uma ata ou um documento solicitado. |
| NSLocationWhenInUseUsageDescription | Use sua localização para conferir a distância até o local da audiência ao confirmar a presença. |

Antes de distribuir, inspecionar manifesto mesclado, configurações assinadas e efetivo uso de cada permissão. Testar autorização negada, permanente, parcial, revogada externamente e aparelho sem recurso. Não pedir todas as permissões em sequência no primeiro acesso.

<a id="aceite"></a>
## 3. Revisão da experiência navegável

### 3.1 Roteiros da fase 1

Partir de um conjunto reproduzível de dados fictícios. Executar as jornadas pela navegação normal, inclusive os desvios de erro, sem abrir telas diretamente pelo ambiente de desenvolvimento. Repetir nos três destinos nos casos aplicáveis. Cada linha descreve uma verificação local. A entrega efetiva de mensagens, a validação de credenciais e o envio de arquivos serão verificados na homologação integrada.

| Roteiro | Percurso e ação | Evidência esperada |
| --- | --- | --- |
| J01 · Entrada | T01 → T02 → T01 → T03 ou T04 → T09 → T10. Variar build, indisponibilidade, sessão e destino pendente. | Bloqueio cobre o conteúdo. Tentar novamente libera o destino só após validação. Na volta nativa, testar 59, 60 e 61 segundos. |
| J02 · Credenciais | T04 → T05 e T04 → T06 → T07 → T04. Digitar CPF inválido, cancelar, expirar código e corrigir senha. | Foco no primeiro erro, aviso no topo, confirmação antes do envio e acesso final pelo caminho correto. |
| J03 · Exigência | T04 → T08 → T25 → T26 → T25 → T08. Alternar pedido de texto e pedido de documento. | O protocolo local retorna à análise. Nenhum atalho libera o financeiro ou a pauta. |
| J04 · Conta e contatos | T09 → T20 → T21. Depois T22 → T23 → T24 ou T25. Trocar tema, retirar sessão, vincular CPF existente e simular aprovação. | Tema por instalação. Conta única, vínculos privados distintos, cadastro em análise sem título permanente. |
| J05 · Equipe | T10 → T11 → T12 → T13 → T14 → T15 → T12. Revisar e cancelar antes de confirmar. | Em equipe, um correspondente, pelo menos um advogado e um preposto, pessoas distintas. Individual, uma pessoa como correspondente e advogada. Cada pessoa confirma uma vez. |
| J06 · Prazos | T12 → T16 → T35 → T13. Em uma audiência às 14h, testar 11h59, 12h, 12h59min59s, 13h e 13h00min01s. Abrir a sala online separadamente. | Abre às 12h. Às 13h ainda está no prazo. Depois, registrar atraso até encerrar. Com zero presenças no corte, mostrar o cenário de escalada e eventual substituição. Lembrete a cada 15 minutos para quem falta. |
| J07 · Ata | T16 → T17 → T18 → T26 → T19 → T10. Encerrar às 15h20, corrigir o término e avançar o relógio. Simular dois autores. | Prazo de 24 h pelo término efetivo, lembretes de 30 em 30 minutos após vencimento. Primeiro protocolo encerra a pendência para todos. Só transferir os bytes mantém a pendência. |
| J08 · Oferta | T27 → T28 → T14 → T15 → T29 → T11. Aceitar, recusar e expirar em execuções separadas. | Só o aceite confirmado cria compromisso. O histórico acompanha a decisão e os controles vencidos desaparecem. |
| J09 · Financeiro | T30 → T31 → T32. Aplicar filtros, visualizar comprovante, imprimir em Light a partir de Dark e confirmar o pedido de e-mail. | Valores e filtros coerentes, dados privados isolados, protocolo único e nenhuma mensagem real. |
| J10 · Avisos | T33 → T34 → T01 → T09 → T12. Negar permissão, simular aviso recebido e entrar com o vínculo revogado. | A central permanece útil. A Shell protege o destino. A notificação do aparelho é representada pelo cenário de teste e não vira uma página interna. |

### 3.2 Critérios para aprovar a interface

O revisor deve conseguir percorrer as jornadas sem ajuda do desenvolvedor. Reprovar se algum botão terminar em tela vazia, se houver texto de demonstração, se uma ação compartilhada tiver efeito somente na tela atual ou se não houver caminho de recuperação. Corrigir a ficha afetada e repetir os roteiros relacionados.

<a id="UI-01"></a>

- [ ] **UI-01** · Percorrer J01 a J10 e voltar pelos caminhos alternativos. **Aceite** · Todas as telas estão acessíveis de forma autorizada, sem atalhos de desenvolvimento. Conferir efeitos cruzados e navegação protegida. **Depende de** · T01 a T35.

<a id="UI-02"></a>

- [ ] **UI-02** · Comparar os dois temas com a V4 em telefone Android e iPhone em retrato, tablet Android e iPad nas duas orientações e navegador estreito e largo. **Aceite** · Anexar capturas com conteúdo normal, textos longos, fonte ampliada, teclado, áreas seguras, diálogos e avisos no topo. **Depende de** · T01 a T35.

<a id="UI-03"></a>

- [ ] **UI-03** · Testar digitação, foco, leitor de tela, toque duplo, espera, vazio, cancelamento e perda de acesso. **Aceite** · Sem corte de controles nem exposição de dados. A navegação completa funciona sem tráfego de negócio. No navegador, conferir o carregamento do módulo Wasm. **Depende de** · T01 a T35.

<a id="UI-F1"></a>

- [ ] **UI-F1** · **Aprovar a interface completa da fase 1.** Registrar a revisão aprovada dos três builds e as evidências. **Aceite** · T01 a T35 concluídas localmente, roteiros e variações aprovados, nenhuma ligação provisória. Somente este aceite libera o levantamento das rotas da F1. **Depende de** · UI-01, UI-02, UI-03.

### 3.3 Revisão futura da fase 2

Manter a fase 1 livre de dependências da fase 2. Ao iniciar T36 a T38, reutilizar o trabalho de interface já entregue e simular as novas capacidades. Nenhuma funcionalidade de GPS ou chat precisa ser concluída para aprovar a F1.

<a id="UI-F2"></a>

- [ ] **UI-F2** · **Aprovar a experiência de GPS e chat.** Percorrer T12 → T36 com mapa e distâncias de 299, 300 e 301 m, permissão negada, justificativa e audiência online sem GPS. Percorrer T37 → T38 → T26 com reenvio e perda de acesso. **Aceite** · Repetir a matriz visual, registrar o retorno aos fluxos da F1 e obter o aceite das novas fichas antes de definir suas rotas. **Depende de** · Q15, T36, T37, T38.

### 3.4 Registro no próprio documento

| Marco | Responsável e data | Revisão Android, iOS e Web | Evidências e pendências | Resultado |
| --- | --- | --- | --- | --- |
| UI-F1 | A preencher | A preencher | J01 a J10 e UI-01 a UI-03 | Em aberto |
| UI-F2 | A preencher | A preencher | GPS e chat | Em aberto |

Se uma revisão exigir ajuste, reabrir as tarefas atingidas, corrigir a experiência e repetir a validação antes de registrar a aprovação. Ao fechar o marco, guardar a referência da versão do código. Uma mudança posterior de regra deve indicar as fichas e os testes afetados.

**Fim do trabalho de interface da fase.** Se o respectivo aceite ainda estiver aberto, o próximo passo é concluir as telas ou resolver as pendências da revisão.

<a id="rest"></a>
## 4. Levantamento das ações e desenho das rotas REST

**Quando iniciar** · Para a fase 1, somente após [UI-F1](#UI-F1). Para o adicional da fase 2, somente após [UI-F2](#UI-F2). O inventário a seguir é uma proposta herdada do planejamento anterior. Conferir cada operação contra as telas aprovadas. Uma alteração necessária no catálogo deve partir do fluxo aceito. Adiar a modelagem do corpo das mensagens até a seção 5.

### 4.1 Derivar operações a partir da experiência aprovada

1. Percorrer os roteiros com a revisão aprovada. Para cada gesto, abertura, atualização de fundo e retomada, registrar quem executa, o que precisa consultar ou alterar e qual resultado aparece.
2. Separar interação puramente visual, função do sistema operacional, leitura de negócio e alteração de negócio. Reunir intenções iguais, mesmo quando partirem de telas diferentes.
3. Atribuir a cada operação remota um identificador, método, caminho relativo a `{URLROOT}/app-api/v1`, escopo e telas consumidoras. Revisar permissões por participação, sessão ou instalação.
4. Incluir as operações sem botão visível, como a verificação de versão na abertura e a reconciliação de presenças. Remover da lista ativa as hipóteses que não correspondam ao produto e manter o histórico dos IDs.

| Origem aprovada | Intenção | Tratamento proposto |
| --- | --- | --- |
| T12 → T16 | Consultar a janela e o vínculo | E04 lê o detalhe do compromisso para abrir o fluxo. |
| T16 | Abrir ou cancelar o modal | Ação local. Cancelar não registra presença. |
| T16 | Confirmar a própria presença | E07 registra a intenção uma vez, independentemente do número de papéis. |
| T12 | Entrar na sala de audiência online | Abertura do link autorizado, sem consequência sobre o check-in. |
| T35 | Conferir a falta coletiva no prazo | V03 informa o monitoramento autorizado. E11 complementa a atuação automática do servidor. |
| T18 e T26 | Selecionar, transferir e protocolar a ata | Seleção local. Operações de arquivo U00 a U05 cuidam da transferência. E09 consulta e E10 protocola a ata. |

### 4.2 Inventário por ação

As tabelas listam 61 operações para a F1 e seis adicionais para a F2. Uma tela de F2 pode reutilizar operações já entregues na F1. As colunas de telas mostram todos os consumidores previstos. Uma referência a T36, T37 ou T38 nunca antecipa uma entrega da F2.

#### Shell e sessão

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [V01](#V01) | Obter a versão ativa antes de qualquer ação | `GET /app/version` | [T01](#T01) · [T02](#T02) · [T09](#T09) |
| [V02](#V02) | Carregar parâmetros e canais pós-login | `GET /app/config` | [T04](#T04) · [T09](#T09) |
| [V03](#V03) | Consultar alterações autorizadas desde o cursor | `GET /sync` | [T04](#T04) · [T09](#T09) · [T33](#T33) · [T35](#T35) |
| [A01](#A01) | Entrar com CPF e senha | `POST /auth/login` | [T03](#T03) · [T04](#T04) · [T08](#T08) |
| [A02](#A02) | Rotacionar os tokens de uma sessão | `POST /auth/refresh` | [T03](#T03) |
| [A03](#A03) | Substituir senha inicial e obter sessão | `POST /auth/first-password` | [T05](#T05) |
| [A04](#A04) | Solicitar ou reenviar código | `POST /auth/recovery` | [T06](#T06) · [T07](#T07) |
| [A05](#A05) | Validar o código | `POST /auth/recovery/verify` | [T07](#T07) |
| [A06](#A06) | Trocar senha e revogar sessões anteriores | `POST /auth/recovery/reset` | [T07](#T07) |
| [A07](#A07) | Sair da instalação ou sessão atual do navegador | `DELETE /auth/sessions/current` | [T21](#T21) |
| [A08](#A08) | Listar acessos do próprio CPF | `GET /auth/sessions` | [T21](#T21) |
| [A09](#A09) | Revogar outra sessão do mesmo CPF | `DELETE /auth/sessions/{sessionId}` | [T21](#T21) |
| [W01](#W01) | Restaurar a sessão Web em recarga ou nova aba | `GET /auth/web/session` | [T01](#T01) · [T09](#T09) |
| [W02](#W02) | Renovar sessão Web ainda válida | `POST /auth/web/renew` | [T09](#T09) |

#### Conta e contatos

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [P01](#P01) | Perfil, identificação mascarada e acesso à navegação | `GET /me` | [T04](#T04) · [T09](#T09) · [T20](#T20) |
| [P02](#P02) | Ficha pessoal ou contato acessível | `GET /people/{personId}` | [T20](#T20) · [T23](#T23) · [T25](#T25) |
| [P03](#P03) | Pesquisar apenas nos próprios contatos | `POST /contacts/search` | [T14](#T14) · [T22](#T22) · [T28](#T28) |
| [P04](#P04) | Consultar CPF completo e válido | `POST /contacts/lookup` | [T23](#T23) · [T24](#T24) |
| [P05](#P05) | Vincular cadastro existente | `POST /contacts/links` | [T23](#T23) |
| [P06](#P06) | Criar pessoa e vínculo em análise | `POST /contacts` | [T24](#T24) |
| [P07](#P07) | Remover somente vínculo privado | `DELETE /contacts/{personId}` | [T25](#T25) |
| [P08](#P08) | Responder exigência do cadastro | `POST /people/{personId}/requests/{requestId}/responses` | [T08](#T08) · [T25](#T25) |

#### Aparência, alertas e dispositivos

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [P09](#P09) | Buscar preferência desta instalação | `GET /me/installations/{installationId}/appearance` | [T04](#T04) · [T20](#T20) |
| [P10](#P10) | Gravar escolha explícita do tema | `PUT /me/installations/{installationId}/appearance` | [T04](#T04) · [T20](#T20) |
| [N01](#N01) | Listar avisos e contador de não lidos | `GET /notifications` | [T09](#T09) · [T10](#T10) · [T33](#T33) · [T34](#T34) |
| [N02](#N02) | Marcar um aviso próprio como lido | `PUT /notifications/{noticeId}/read` | [T33](#T33) |
| [N03](#N03) | Marcar o conjunto já recebido | `PUT /notifications/read` | [T33](#T33) |
| [N04](#N04) | Obter preferências por assunto | `GET /me/notification-preferences` | [T20](#T20) · [T34](#T34) · [T37](#T37) |
| [N05](#N05) | Salvar preferências por assunto | `PUT /me/notification-preferences` | [T34](#T34) · [T37](#T37) |
| [N06](#N06) | Registrar ou atualizar o canal autorizado | `PUT /me/push/{installationId}` | [T04](#T04) · [T34](#T34) |
| [N07](#N07) | Desativar entregas nesta instalação | `DELETE /me/push/{installationId}` | [T21](#T21) · [T34](#T34) |

#### Pauta, equipe, presença e ata

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [E01](#E01) | Resumo pessoal e atalhos | `GET /home` | [T10](#T10) |
| [E02](#E02) | Marcadores e próximas datas | `GET /agenda/calendar` | [T10](#T10) · [T11](#T11) |
| [E03](#E03) | Lista da pauta e filtro de pendências | `GET /events` | [T10](#T10) · [T11](#T11) · [T18](#T18) |
| [E04](#E04) | Detalhes e ações autorizadas | `GET /events/{eventId}` | [T12](#T12) · [T13](#T13) · [T16](#T16) · [T17](#T17) · [T29](#T29) · [T35](#T35) · [T36](#T36) |
| [E05](#E05) | Equipe, presença e histórico permitido | `GET /events/{eventId}/team` | [T12](#T12) · [T13](#T13) · [T14](#T14) · [T15](#T15) |
| [E06](#E06) | Substituir a composição inteira | `PUT /events/{eventId}/team` | [T15](#T15) |
| [E07](#E07) | Registrar a própria presença sem GPS | `POST /events/{eventId}/check-ins` | [T16](#T16) |
| [E08](#E08) | Registrar término efetivo | `POST /events/{eventId}/finish` | [T17](#T17) |
| [E09](#E09) | Consultar estado e protocolo da ata | `GET /events/{eventId}/minutes` | [T18](#T18) · [T19](#T19) |
| [E10](#E10) | Protocolar a primeira ata válida | `POST /events/{eventId}/minutes` | [T18](#T18) |
| [E11](#E11) | Solicitar conferência de ausência coletiva | `POST /events/{eventId}/coverage-alerts` | [T35](#T35) |

#### Ofertas

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [O01](#O01) | Convites ativos em ordem de expiração | `GET /offers` | [T27](#T27) |
| [O02](#O02) | Termos, validade e situação da oferta | `GET /offers/{offerId}` | [T14](#T14) · [T28](#T28) · [T29](#T29) |
| [O03](#O03) | Histórico pessoal de ofertas | `GET /offers/history` | [T27](#T27) · [T29](#T29) |
| [O04](#O04) | Aceitar e vincular a equipe | `POST /offers/{offerId}/accept` | [T15](#T15) · [T28](#T28) |
| [O05](#O05) | Recusar e liberar a vez seguinte | `POST /offers/{offerId}/decline` | [T28](#T28) |

#### Financeiro

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [F01](#F01) | Extrato pessoal | `GET /finance/payments` | [T30](#T30) |
| [F02](#F02) | Lançamento e dados para impressão | `GET /finance/payments/{paymentId}` | [T31](#T31) |
| [F03](#F03) | Dias com movimentação do favorecido | `GET /finance/days` | [T32](#T32) |
| [F04](#F04) | Prévia do resumo ou do comprovante | `POST /finance/mail/preview` | [T31](#T31) · [T32](#T32) |
| [F05](#F05) | Enfileirar envio ao endereço cadastrado | `POST /finance/mail` | [T32](#T32) |
| [F06](#F06) | Fila e histórico de solicitações próprias | `GET /finance/mail` | [T30](#T30) · [T32](#T32) |
| [F07](#F07) | Protocolo e estado do envio | `GET /finance/mail/{mailId}` | [T32](#T32) |

#### Arquivos

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [U00](#U00) | Consultar os formatos e a seleção permitidos para este envio | `GET /files/policy` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U01](#U01) | Reservar upload por finalidade | `POST /uploads` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U02](#U02) | Enviar um bloco a partir do byte indicado | `PUT /uploads/{uploadId}/chunks/{offset}` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U03](#U03) | Consultar progresso ou análise | `GET /uploads/{uploadId}` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U04](#U04) | Finalizar bytes e iniciar verificação | `POST /uploads/{uploadId}/complete` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U05](#U05) | Cancelar temporário do solicitante | `DELETE /uploads/{uploadId}` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| [U06](#U06) | Baixar arquivo após nova verificação de acesso | `GET /files/{fileId}/content` | [T19](#T19) · [T25](#T25) · [T26](#T26) · [T38](#T38) |

#### Fase 2 · localização e atendimento

| Operação | Intenção | Método e caminho após `/app-api/v1` | Telas |
| --- | --- | --- | --- |
| [G01](#G01) | Obter o destino e a política de precisão | `GET /events/{eventId}/location` | [T36](#T36) |
| [G02](#G02) | Confirmar presencial com posição ou justificativa | `POST /events/{eventId}/location-check-ins` | [T36](#T36) |
| [C01](#C01) | Conversas permitidas e contadores | `GET /chat/threads` | [T37](#T37) |
| [C02](#C02) | Histórico ou mensagens alteradas desde cursor | `GET /chat/threads/{threadId}/messages` | [T38](#T38) |
| [C03](#C03) | Enviar texto ou anexo | `POST /chat/threads/{threadId}/messages` | [T38](#T38) |
| [C04](#C04) | Avançar leitura até mensagem visível | `PUT /chat/threads/{threadId}/read` | [T38](#T38) |

<a id="REST-F1"></a>

- [ ] **REST-F1** · Fechar a relação entre jornadas, ações de negócio e rotas da F1. **Aceite** · Toda ação remota aprovada tem uma operação identificada. Para cada operação existe uma tela, um evento ou um fluxo de inicialização que a justifique. Registrar divergências e atualizar a lista antes de detalhar payloads. **Depende de** · UI-F1.

<a id="REST-F2"></a>

- [ ] **REST-F2** · Conferir os acréscimos de localização e chat, a reutilização das rotas da F1 e o desligamento independente das capacidades. **Aceite** · Rotas adicionais ligadas às ações aprovadas e manutenção do check-in online separado do GPS. **Depende de** · UI-F2.

<a id="contratos"></a>
## 5. Contratos REST, campos e exemplos

**Início por fase** · Depois de REST-F1 ou REST-F2, trabalhar apenas nas operações daquela fase. Extrair o modo `completo` do [anexo](#anexo) para consultar a proposta OpenAPI, os exemplos e os testes. Conferir os tipos nas tabelas abaixo. Nenhum esquema previamente incluído dispensa a revisão conjunta com o servidor oficial.

Para cada operação, especificar parâmetros de caminho e consulta, cabeçalhos, autorização, campos obrigatórios e opcionais, cardinalidade, resultado, códigos de falha, efeito de repetição e estado exibido na tela. Combinar com a equipe da EZ-Doc como representar ausência de valor e conflito. Incluir um exemplo válido e um inválido por operação no fechamento. Registrar no mesmo documento qualquer ajuste aceito.

### 5.1 Regras de transporte

- Definir `URLROOT` por ambiente na composição da aplicação, sem barra final. Toda rota relativa deste catálogo começa em **`{URLROOT}/app-api/v1`**. A chamada V01 em produção fica em `GET {URLROOT}/app-api/v1/app/version?platform=ANDROID&channel=PRODUCTION`. O host é fornecido pela EZ-Doc. Não gravar credenciais na configuração.
- Publicar apenas por HTTPS. Usar JSON UTF-8 e nomes de campo em inglês com mensagens apresentadas em pt-BR. O aplicativo usa REST para todos os dados e comandos de negócio, inclusive sincronização, preferências, notificações, recibos e transferências. Não conectar o cliente ao banco, a filas internas ou a um SDK que funcione como banco paralelo.
- Desenhar um SVG local, abrir um seletor, mudar foco, pedir biometria, expandir um cartão, imprimir dados já autorizados, girar a tela ou cancelar um diálogo sem efeito persistente são ações locais. A loja e a sala online usam URLs validadas. O WhatsApp de operação é acionado exclusivamente pelo servidor. Push é transporte de aviso. Todo conteúdo e autorização são obtidos pela API.
- Na primeira carga não há requisição funcional antes de V01. Na Web o navegador precisa antes carregar o documento e os arquivos estáticos. V01 é a primeira chamada da aplicação. Enviar `X-Request-Id` UUID em todas as operações. Nas demais, enviar também `X-App-Platform`, `X-App-Channel`, `X-App-Version` e `X-App-Build`. Não confiar nos cabeçalhos como prova de identidade.
- Respostas sensíveis e V01 usam `Cache-Control: no-store`. Não registrar senha, OTP, token, CPF completo, URL de inscrição, coordenadas, mensagem ou arquivo em logs e telemetria. Usar ID de rastreio e código de falha. Configurar CORS para origens exatas e cabeçalhos necessários, inclusive os de revisão e bloco. Não incluir tokens em URL.
- Todo retorno de erro HTTP segue o formato JSON de problema. Os bytes de U02 e U06 usam application/octet-stream. Cada alteração usa `Idempotency-Key` UUID. Enviar também em POST de consulta para manter a interface uniforme. Gerar uma chave por intenção e preservá-la em tentativas da mesma operação. Uma nova confirmação gera outra chave. Manter resultados com escopo do autor, método, rota e impressão criptográfica do corpo. Nunca registrar corpos de senha em claro. Em autenticação proteger repetições por prazo curto e não liberar uma resposta secreta apenas com a chave. Responder `409 IDEMPOTENCY_CONFLICT` se a mesma chave identificar conteúdo diferente.
- Onde a tabela indica **rev**, enviar `If-Match` com a revisão numérica entre aspas, como `"7"`. Corresponde ao ETag forte do agregado indicado. Atualização condicional falha em `412 STALE_REVISION`. Buscar o estado atual, apresentar diferenças e pedir nova decisão. A versão da publicação do app, a revisão do negócio e a versão `/v1` do contrato são independentes.
- Paginar por cursor opaco ligado ao usuário e aos filtros. Proposta de 25 itens por página quando `limit` estiver ausente, intervalo de 1 a 100. Sem `nextCursor`, a lista terminou. Ordem estável por chave funcional e ID. Nova pesquisa reinicia o cursor. `410 CURSOR_EXPIRED` exige recarga limpa.
- Guardar valores em centavos de real com inteiro de 64 bits. Serializar instantes RFC 3339 com Z ou deslocamento explícito, normalizar para UTC no servidor e datas civis no horário do servidor de São Paulo. Transportar o nome de fuso IANA. Exibir hora de São Paulo inclusive quando o aparelho usar outro fuso. Usar o relógio do servidor e o tempo monotônico decorrido para contadores. O servidor resolve qualquer divergência.
- Proposta inicial de timeout de conexão de 10 segundos, resposta comum de 30 segundos e inatividade por bloco de 60 segundos. Configurar por ambiente. Em GET transitório, tentar novamente até duas vezes com atraso crescente e aleatório. Respeitar `Retry-After`. Uma mutação incerta exige reconciliação ou repetição com a mesma chave. Não repetir automaticamente recusa, credencial errada nem erro de validação.

### 5.2 Autorização

| Código | Credencial | Limite a aplicar no servidor |
| --- | --- | --- |
| P | Sem token de acesso | Versão ou etapa pública de autenticação. Aplicar limites por origem e identidade protegida. |
| T | Segredo de renovação no corpo protegido por TLS | Somente A02, vinculado à sessão e à instalação. |
| R | Bearer restrito | FIRST_ACCESS só chama A03. SUPPLEMENT só alcança P08 e U01 a U05 do pedido próprio. Tickets temporários com finalidade e expiração. |
| X | Bearer de redefinição | Somente A06, após validar o código e antes do consumo da prova. |
| W | Cookie de sessão do navegador | W01 e W02. Nas mutações por cookie exigir também X-CSRF-Token e validar Origin. |
| A | Bearer de acesso no nativo ou sessão W na Web | Conta ativa, sessão atual e permissão específica sobre o recurso. |
| AR | A ou R de complementação | Verificar a relação do autor com o pedido antes de cada operação, inclusive retomada. |

Nenhum campo do corpo escolhe o autor da ação. Resolver a identidade no servidor. Revalidar a participação, aprovação, finalidade, destinatário e estado da sessão mesmo quando o cliente recebeu um botão habilitado. A API do aplicativo não expõe rotas administrativas de aprovação, substituição institucional ou publicação de versão.

### 5.3 Assinaturas por operação

Cada ID corresponde a um `operationId` no arquivo `openapi.yaml`. Nas tabelas, o prefixo da seção 5.1 está implícito. Os parâmetros entre chaves pertencem ao caminho. `?` dentro do contrato indica campo opcional. `—` indica ausência de corpo. Um código 204 nunca contém JSON. As colunas mostram o sucesso principal. Os sucessos alternativos e erros de domínio constam nas tarefas API da seção 9 e na especificação incorporada.

#### Shell e sessão

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="V01"></a>**V01** | `GET /app/version` | P | `platform:Platform channel:Channel` | — | `200 VersionPolicy` | [T01](#T01) · [T02](#T02) · [T09](#T09) |
| <a id="V02"></a>**V02** | `GET /app/config` | A | — | — | `200 Config` | [T04](#T04) · [T09](#T09) |
| <a id="V03"></a>**V03** | `GET /sync` | A | `cursor?:str` | — | `200 Sync` | [T04](#T04) · [T09](#T09) · [T33](#T33) · [T35](#T35) |
| <a id="A01"></a>**A01** | `POST /auth/login` | P | — | `Credentials` | `200 LoginResult` | [T03](#T03) · [T04](#T04) · [T08](#T08) |
| <a id="A02"></a>**A02** | `POST /auth/refresh` | T | — | `Renew` | `200 NativeSession` | [T03](#T03) |
| <a id="A03"></a>**A03** | `POST /auth/first-password` | R | — | `NewPassword` | `200 Session` | [T05](#T05) |
| <a id="A04"></a>**A04** | `POST /auth/recovery` | P | — | `Recover` | `202 RecoveryAck` | [T06](#T06) · [T07](#T07) |
| <a id="A05"></a>**A05** | `POST /auth/recovery/verify` | P | — | `VerifyCode` | `200 ResetProof` | [T07](#T07) |
| <a id="A06"></a>**A06** | `POST /auth/recovery/reset` | X | — | `NewPassword` | `204` | [T07](#T07) |
| <a id="A07"></a>**A07** | `DELETE /auth/sessions/current` | A | — | — | `204` | [T21](#T21) |
| <a id="A08"></a>**A08** | `GET /auth/sessions` | A | `cursor?:str limit?:count` | — | `200 Sessions` | [T21](#T21) |
| <a id="A09"></a>**A09** | `DELETE /auth/sessions/{sessionId}` | A | — | — | `204` | [T21](#T21) |
| <a id="W01"></a>**W01** | `GET /auth/web/session` | W | — | — | `200 WebSession` | [T01](#T01) · [T09](#T09) |
| <a id="W02"></a>**W02** | `POST /auth/web/renew` | W | — | — | `200 WebSession` | [T09](#T09) |

#### Conta e contatos

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="P01"></a>**P01** | `GET /me` | A | — | — | `200 Self` | [T04](#T04) · [T09](#T09) · [T20](#T20) |
| <a id="P02"></a>**P02** | `GET /people/{personId}` | A | — | — | `200 PersonDetail` | [T20](#T20) · [T23](#T23) · [T25](#T25) |
| <a id="P03"></a>**P03** | `POST /contacts/search` | A | — | `ContactFilter` | `200 Contacts` | [T14](#T14) · [T22](#T22) · [T28](#T28) |
| <a id="P04"></a>**P04** | `POST /contacts/lookup` | A | — | `CpfLookup` | `200 LookupResult` | [T23](#T23) · [T24](#T24) |
| <a id="P05"></a>**P05** | `POST /contacts/links` | A | — | `LinkContact` | `201 Contact` | [T23](#T23) |
| <a id="P06"></a>**P06** | `POST /contacts` | A | — | `NewContact` | `201 PersonDetail` | [T24](#T24) |
| <a id="P07"></a>**P07** | `DELETE /contacts/{personId}` | A · rev | — | — | `204` | [T25](#T25) |
| <a id="P08"></a>**P08** | `POST /people/{personId}/requests/{requestId}/responses` | AR · rev | — | `SupplementReply` | `202 ReviewReceipt` | [T08](#T08) · [T25](#T25) |

#### Aparência, alertas e dispositivos

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="P09"></a>**P09** | `GET /me/installations/{installationId}/appearance` | A | — | — | `200 Appearance ou 204` | [T04](#T04) · [T20](#T20) |
| <a id="P10"></a>**P10** | `PUT /me/installations/{installationId}/appearance` | A | — | `Appearance` | `200 Appearance` | [T04](#T04) · [T20](#T20) |
| <a id="N01"></a>**N01** | `GET /notifications` | A | `noticeId?:id cursor?:str limit?:count` | — | `200 Notices` | [T09](#T09) · [T10](#T10) · [T33](#T33) · [T34](#T34) |
| <a id="N02"></a>**N02** | `PUT /notifications/{noticeId}/read` | A | — | — | `200 Unread` | [T33](#T33) |
| <a id="N03"></a>**N03** | `PUT /notifications/read` | A | — | `MarkAll` | `200 Unread` | [T33](#T33) |
| <a id="N04"></a>**N04** | `GET /me/notification-preferences` | A | — | — | `200 Preferences` | [T20](#T20) · [T34](#T34) · [T37](#T37) |
| <a id="N05"></a>**N05** | `PUT /me/notification-preferences` | A · rev | — | `PrefUpdate` | `200 Preferences` | [T34](#T34) · [T37](#T37) |
| <a id="N06"></a>**N06** | `PUT /me/push/{installationId}` | A | — | `Subscription` | `204` | [T04](#T04) · [T34](#T34) |
| <a id="N07"></a>**N07** | `DELETE /me/push/{installationId}` | A | — | — | `204` | [T21](#T21) · [T34](#T34) |

#### Pauta, equipe, presença e ata

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="E01"></a>**E01** | `GET /home` | A | — | — | `200 Home` | [T10](#T10) |
| <a id="E02"></a>**E02** | `GET /agenda/calendar` | A | `month:dia after:date` | — | `200 Calendar` | [T10](#T10) · [T11](#T11) |
| <a id="E03"></a>**E03** | `GET /events` | A | `from?:date to?:date filter?:ALL / MINUTES_DUE / CHECK_DUE cursor?:str limit?:count` | — | `200 Events` | [T10](#T10) · [T11](#T11) · [T18](#T18) |
| <a id="E04"></a>**E04** | `GET /events/{eventId}` | A | — | — | `200 Event` | [T12](#T12) · [T13](#T13) · [T16](#T16) · [T17](#T17) · [T29](#T29) · [T35](#T35) · [T36](#T36) |
| <a id="E05"></a>**E05** | `GET /events/{eventId}/team` | A | — | — | `200 Team` | [T12](#T12) · [T13](#T13) · [T14](#T14) · [T15](#T15) |
| <a id="E06"></a>**E06** | `PUT /events/{eventId}/team` | A · rev | — | `TeamInput` | `200 Team` | [T15](#T15) |
| <a id="E07"></a>**E07** | `POST /events/{eventId}/check-ins` | A | — | `CheckInput` | `201 CheckReceipt ou 200` | [T16](#T16) |
| <a id="E08"></a>**E08** | `POST /events/{eventId}/finish` | A · rev | — | `FinishInput` | `200 Event` | [T17](#T17) |
| <a id="E09"></a>**E09** | `GET /events/{eventId}/minutes` | A | — | — | `200 MinutesView` | [T18](#T18) · [T19](#T19) |
| <a id="E10"></a>**E10** | `POST /events/{eventId}/minutes` | A | — | `MinutesInput` | `201 MinutesReceipt` | [T18](#T18) |
| <a id="E11"></a>**E11** | `POST /events/{eventId}/coverage-alerts` | A | — | `CoverageSignal` | `200 CoverageResult` | [T35](#T35) |

#### Ofertas

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="O01"></a>**O01** | `GET /offers` | A | `cursor?:str limit?:count` | — | `200 Offers` | [T27](#T27) |
| <a id="O02"></a>**O02** | `GET /offers/{offerId}` | A | — | — | `200 Offer` | [T14](#T14) · [T28](#T28) · [T29](#T29) |
| <a id="O03"></a>**O03** | `GET /offers/history` | A | `status?:OfferState cursor?:str limit?:count` | — | `200 Offers` | [T27](#T27) · [T29](#T29) |
| <a id="O04"></a>**O04** | `POST /offers/{offerId}/accept` | A · rev | — | `TeamInput` | `201 Accepted` | [T15](#T15) · [T28](#T28) |
| <a id="O05"></a>**O05** | `POST /offers/{offerId}/decline` | A · rev | — | — | `200 Offer` | [T28](#T28) |

#### Financeiro

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="F01"></a>**F01** | `GET /finance/payments` | A | `days:period status?:PENDING / PAID cursor?:str limit?:count` | — | `200 Statement` | [T30](#T30) |
| <a id="F02"></a>**F02** | `GET /finance/payments/{paymentId}` | A | — | — | `200 Payment` | [T31](#T31) |
| <a id="F03"></a>**F03** | `GET /finance/days` | A | `cursor?:str limit?:count` | — | `200 BillingDates` | [T32](#T32) |
| <a id="F04"></a>**F04** | `POST /finance/mail/preview` | A | — | `MailSelection` | `200 MailPreview` | [T31](#T31) · [T32](#T32) |
| <a id="F05"></a>**F05** | `POST /finance/mail` | A · rev | — | `MailSelection` | `202 MailRequest` | [T32](#T32) |
| <a id="F06"></a>**F06** | `GET /finance/mail` | A | `cursor?:str limit?:count` | — | `200 MailRequests` | [T30](#T30) · [T32](#T32) |
| <a id="F07"></a>**F07** | `GET /finance/mail/{mailId}` | A | — | — | `200 MailRequest` | [T32](#T32) |

#### Arquivos

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="U00"></a>**U00** | `GET /files/policy` | AR | `purpose:MINUTES / SUPPLEMENT / CHAT targetId:id` | — | `200 FilePolicy` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U01"></a>**U01** | `POST /uploads` | AR | — | `UploadStart` | `201 Upload` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U02"></a>**U02** | `PUT /uploads/{uploadId}/chunks/{offset}` | AR | — | `binary` | `200 Upload` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U03"></a>**U03** | `GET /uploads/{uploadId}` | AR | — | — | `200 Upload` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U04"></a>**U04** | `POST /uploads/{uploadId}/complete` | AR | — | `CloseUpload` | `202 Upload` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U05"></a>**U05** | `DELETE /uploads/{uploadId}` | AR | — | — | `204` | [T18](#T18) · [T25](#T25) · [T26](#T26) · [T38](#T38) |
| <a id="U06"></a>**U06** | `GET /files/{fileId}/content` | A | — | — | `200 binary` | [T19](#T19) · [T25](#T25) · [T26](#T26) · [T38](#T38) |

#### Fase 2 · localização e atendimento

| ID | Método e rota após /app-api/v1 | Acesso | Consulta | Corpo | Sucesso | Telas |
| --- | --- | --- | --- | --- | --- | --- |
| <a id="G01"></a>**G01** | `GET /events/{eventId}/location` | A | — | — | `200 GeoContext` | [T36](#T36) |
| <a id="G02"></a>**G02** | `POST /events/{eventId}/location-check-ins` | A | — | `GeoCheck` | `201 CheckReceipt ou 200` | [T36](#T36) |
| <a id="C01"></a>**C01** | `GET /chat/threads` | A | `eventId?:id cursor?:str limit?:count` | — | `200 Threads` | [T37](#T37) |
| <a id="C02"></a>**C02** | `GET /chat/threads/{threadId}/messages` | A | `before?:str since?:str limit?:count` | — | `200 Messages` | [T38](#T38) |
| <a id="C03"></a>**C03** | `POST /chat/threads/{threadId}/messages` | A | — | `PostMessage` | `201 Message` | [T38](#T38) |
| <a id="C04"></a>**C04** | `PUT /chat/threads/{threadId}/read` | A | — | `ReadThrough` | `204` | [T38](#T38) |

### 5.4 Como ler os tipos

O contrato completo é legível nas tabelas desta seção. O anexo do próprio Markdown inclui também a especificação OpenAPI 3.1, legível por ferramentas. Os exemplos JSON ilustram transporte e dados sintéticos. Substituir `URLROOT` pelo host configurado. Os DTOs têm campos obrigatórios por padrão. `nome?:tipo` indica omissão permitida. Omitir em vez de enviar null. Colchetes indicam lista, que pode estar vazia salvo regra explícita. Tipos entre alternativas são enumerações exatas. Não enviar campos desconhecidos. Uma restrição de permissão sempre pode retirar um campo opcional.

| Tipo curto | Formato de transporte |
| --- | --- |
| id | String UUID. Os IDs em caminhos são UUID, exceto offset, que é inteiro não negativo. |
| str, secret, bool | Texto UTF-8 não vazio salvo exceção expressa, segredo opaco sem registro em logs e booleano JSON, respectivamente. |
| num, pos, count | Inteiro de 64 bits não negativo, positivo e inteiro de 1 a 100, respectivamente. |
| date, dia, at | Data YYYY-MM-DD, mês YYYY-MM e instante RFC 3339 com fuso explícito. |
| url, email | URL absoluta HTTPS autorizada ou e-mail válido de até 120 caracteres. |
| cpf, fone, uf | String de 11 dígitos com verificação de CPF, telefone de 10 ou 11 dígitos com DDD, sigla brasileira de duas letras. |
| name, city, oab | Nome completo de 4 a 100 caracteres, cidade até 80 e registro até 25 com pelo menos um dígito. |
| senha, nova, check | Senha de acesso com pelo menos 6 caracteres, nova senha com pelo menos 8, código de seis dígitos como texto. |
| txt, msg, obs | Complemento até 700 caracteres, mensagem até 2.000 e justificativa de 10 a 500, depois de aparar espaços externos. |
| period | Inteiro de 7, 15, 30 ou 90 dias. |
| lat, lon, meters | Graus decimais entre −90 e 90 ou −180 e 180. Distância em metros não negativa. |
| sha, binary | SHA-256 hexadecimal minúsculo de 64 posições e conteúdo bruto application/octet-stream. |

### 5.5 Respostas e tratamento de falhas

As respostas de sucesso usam o status indicado na rota e devolvem `X-Request-Id`. HTTP 201 indica criação, 202 indica processamento ainda pendente e 204 não tem corpo. Os erros seguem `application/problem+json` [R1]. O cliente interpreta `code` e identifica o campo por `errors[].path`. Nunca depender do texto para tomar decisões.

| Situação | Tratamento |
| --- | --- |
| 400 ou 422 | Corrigir sintaxe ou campos. Reter valores não sensíveis, focar o primeiro problema e não repetir a mesma entrada automaticamente. |
| 401 | Em login informar credenciais inválidas de forma genérica. Nas demais rotas protegidas tentar uma única renovação autorizada. Se revogada, proteger a tela e solicitar acesso. |
| 403 ou 404 | Ocultar o objeto e revalidar direitos. Não revelar que uma pessoa ou processo privado existe. |
| 409 | Separar pelo código. APP_VERSION_MISMATCH bloqueia pela Shell sem logout. MINUTES_ALREADY_SENT consulta E09. Outros conflitos recarregam o recurso correto. |
| 410 ou 412 | Renovar consulta, desafio ou reserva expirada. Em revisão divergente não sobrescrever. |
| 413 ou 415 | Exibir recusa de tamanho ou formato definida pelo servidor, voltar à seleção e reconsultar U00. |
| 429, 500 ou 503 | Respeitar intervalo, preservar intenção e apresentar nova tentativa segura. Na consulta de versão manter a barreira. |
| Rede interrompida | Não registrar sucesso fictício. Reconciliar no servidor antes de repetir. Mostrar ação de nova tentativa. |

**Regras condicionais de payload**

- `LoginResult` só contém `session` quando AUTHORIZED. FIRST_ACCESS e SUPPLEMENT usam ticket restrito com vencimento. O segundo também informa o pedido e a pessoa. REJECTED devolve motivo. Estados pendentes e suspensos não emitem sessão de acesso.
- `Session` usa `NativeSession` no Android e iOS e `WebSession` na Web. Na Web a sessão é emitida em Set-Cookie e o JSON não inclui tokens de acesso e renovação nativos. W01 obtém o token CSRF que protege mutações com cookie, inclusive W02.
- `TeamInput` em SOLO exige lawyerIds com o próprio ID, leadLawyerId igual ao titular, representativeIds vazio e sem leadRepresentativeId. Em TEAM validar no servidor a modalidade, a elegibilidade, a disjunção das listas e a pertença de cada executor à sua lista. O cliente não escolhe o correspondente por campo oculto.
- `CheckInput` requer exatamente `{"confirmed":true}`. O servidor determina a pessoa e o horário. Se houver registro válido anterior, E07 e G02 retornam 200 com o mesmo recibo. Se for novo, retornam 201. Em `GeoCheck` a localização só pode existir na F2 presencial.
- `SupplementReply` só aceita anexos prontos do pedido correto. Para INFO enviar texto sem arquivos. `PostMessage` exige ao menos texto útil ou um único ID de upload. `MailSelection` exige somente date com DAILY ou somente paymentId com RECEIPT.
- O app manda `uploadId` ou `uploadIds` ao criar o registro final. Os endpoints de download usam `fileId` do anexo efetivamente publicado. Não confundir os dois IDs.
- Os campos de pedidos, formulários e arquivos são validados novamente no servidor. Validar esquemas isoladamente não confirma autorização, unicidade ou condições temporais.

### 5.6 Dicionário completo de payloads

| Tipo | Campos e cardinalidade | Regra complementar |
| --- | --- | --- |
| `Accepted` | `offerId:id` `eventId:id` `acceptedAt:at` | O servidor cria um compromisso ou atribui o já existente uma única vez. |
| `AccountStatus` | `PENDING / APPROVED / SUPPLEMENT / REJECTED / SUSPENDED` | — |
| `AllowedFormat` | `extensions:[str]` `mimeTypes:[str]` `camera:bool` | Extensões minúsculas sem ponto. O servidor informa a relação por finalidade. A câmera gera imagem, nunca arquivo de escritório. |
| `Appearance` | `mode:LIGHT / DARK` | Preferência da instalação no aparelho ou perfil de navegador. As contas naquele dispositivo compartilham a última escolha e a API valida a associação à instalação. |
| `Area` | `ME / HOME / AGENDA / TEAMS / OFFERS / FINANCE / CONTACTS / NOTICES / CHAT / CONFIG / SESSIONS` | — |
| `Attachment` | `id:id` `filename:str` `mime:str` `bytes:pos` `sha256:sha` `uploadedAt:at` | Referência opaca. Autorização e finalidade validadas novamente na associação e no download. |
| `BillingDates` | `days:[date]` `nextCursor?:str` | — |
| `Calendar` | `month:dia` `days:[CalendarDay]` `upcoming:[CalendarDay]` | Dias no fuso da pauta. Omitir dias sem itens. upcoming traz até quatro datas posteriores com compromisso. |
| `CalendarDay` | `date:date` `total:num` `pending:num` | — |
| `Channel` | `PRODUCTION / TEST` | — |
| `CheckInput` | `confirmed:bool` | Fase 1. Requer true. Identidade e horário vêm do servidor. O esquema rejeita localização, usuário e horário fornecidos pelo cliente. |
| `CheckMethod` | `DECLARATION / ONLINE / GPS / JUSTIFIED` | — |
| `CheckReceipt` | `id:id` `eventId:id` `personId:id` `confirmedAt:at` `late:bool` `method:CheckMethod` `revision:pos` `distanceMeters?:meters` `accuracyMeters?:meters` `justification?:obs` | Instante e atraso calculados pelo servidor. Distância, precisão e justificativa são privadas, somente na F2, apenas no recibo do próprio autor. |
| `CheckState` | `NOT_OPEN / OPEN / OVERDUE / CONFIRMED / CLOSED / EXEMPT` | — |
| `CloseUpload` | `sha256:sha` | Resumo hexadecimal do arquivo completo em ordem. Conferir tamanho declarado e conteúdo no servidor. |
| `Config` | `zone:str` `serverTime:at` `checkOpensMin:num` `checkDueMin:num` `checkRepeatMin:pos` `escalationMin:num` `minutesDueHours:pos` `minutesRepeatMin:pos` `offerWindowMin:pos` `gpsEnabled:bool` `chatEnabled:bool` `radiusMeters?:pos` `fileTypes:[str]` `timingPolicyId:str` | fileTypes é um resumo das extensões ativas. U00 é a regra por destino. Os instantes de cada compromisso prevalecem sobre os padrões. |
| `Contact` | `person:PersonRef` `status:AccountStatus` `city?:city` `region?:uf` `revision:pos` | — |
| `ContactFilter` | `term?:str` `status?:AccountStatus` `cursor?:str` `limit?:count` | — |
| `Contacts` | `items:[Contact]` `nextCursor?:str` `total:num` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `CoverageResult` | `state:CREATED / EXISTING / COVERED / CLOSED` `checkedAt:at` `incidentId?:id` | CREATED ou EXISTING indica um único incidente da operação. Nenhum dado de colegas, destinatário ou segredo do provedor. |
| `CoverageSignal` | `scheduleRevision:pos` | Versão do agendamento que originou a checagem. O servidor confirma o relógio e a contagem oficial. Não inclui telefone nem texto livre. |
| `CoverageWatch` | `eventId:id` `scheduleRevision:pos` `dueAt:at` | O backend sinaliza registros ativos e autorizados cujo prazo deve ser monitorado em primeiro plano. |
| `CpfLookup` | `cpf:cpf` | — |
| `Credentials` | `cpf:cpf` `password:senha` `installationId:id` | installationId aleatório por instalação nativa ou perfil local do navegador, compartilhado entre abas. Nenhum identificador de hardware. |
| `DeviceSession` | `sessionId:id` `platform:Platform` `deviceLabel:str` `lastSeenAt:at` `current:bool` | — |
| `Event` | `summary:EventRow` `rights:EventRights` `instructions:str` `owner:PersonRef` `court?:str` `parties?:[str]` `address?:str` `room?:Link` `feeCents?:num` `team?:Team` `opensAt:at` `dueAt:at` `attendance?:CheckReceipt` `endedAt?:at` `minutesDueAt?:at` `minutes?:MinutesReceipt` `serverTime:at` `coverageAlert:bool` `missingExecutor:bool` `hasMissing?:bool` `scheduleRevision:pos` `coverageDueAt:at` | Dados condicionais conforme canal e autorização. Omitir honorários de terceiros e links revogados. |
| `EventRights` | `checkIn:bool` `finish:bool` `editTeam:bool` `viewTeam:bool` `viewFee:bool` `sendMinutes:bool` `readMinutes:bool` `join:bool` | O servidor recalcula direitos em toda ação. A resposta não permite autoatribuição. |
| `EventRow` | `id:id` `title:str` `kind:HEARING / DILIGENCE` `channel:IN_PERSON / ONLINE` `startsAt:at` `zone:str` `caseNumber:str` `place:str` `roles:[Role]` `executor:bool` `status:SCHEDULED / FINISHED / CANCELED` `checkStatus:CheckState` `minutesStatus:MinutesState` `revision:pos` | — |
| `Events` | `items:[EventRow]` `nextCursor?:str` `total:num` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `FieldIssue` | `path:str` `code:str` `message:str` | path é JSON Pointer para um campo. Erros textuais nunca carregam os valores sensíveis. |
| `FilePolicy` | `purpose:MINUTES / SUPPLEMENT / CHAT` `revision:pos` `formats:[AllowedFormat]` `multiple:bool` `maxBytes?:pos` | Sem maxBytes, nenhum teto divulgado. A decisão de aceitação pertence ao servidor. A revisão pode mudar até o envio. |
| `FinishInput` | `acceptMissing:bool` | Confirmar de modo explícito o encerramento da coleta se ainda houver ausentes. |
| `GeoCheck` | `confirmed:bool` `method:GPS / JUSTIFIED` `reading?:GeoReading` `reason?:DENIED / TIMEOUT / OUTSIDE / UNAVAILABLE / IMPRECISE / NO_VENUE` `justification?:obs` | GPS requer leitura válida. JUSTIFIED requer motivo e justificativa. OUTSIDE exige leitura. Sem coleta se negado. |
| `GeoContext` | `latitude?:lat` `longitude?:lon` `radiusMeters:pos` `maxAgeSeconds:pos` `maxAccuracyMeters:pos` | Coordenadas do destino em par ou ambas ausentes. Retornar apenas para presencial e quando a função estiver ativa. |
| `GeoReading` | `latitude:lat` `longitude:lon` `accuracyMeters:meters` `capturedAt:at` | Amostra somente em primeiro plano, por iniciativa do usuário. Precisão em metros. |
| `Home` | `serverTime:at` `next?:EventRow` `today:[EventRow]` `pendingMinutes:[EventRow]` `offersCount:num` `unreadCount:num` `receivableCents?:num` | Lista curta do dia. Priorizar presença aberta no prazo, em atraso e próximo compromisso. A lista completa fica na pauta. |
| `Link` | `label:str` `url:url` | Somente domínios e esquemas autorizados pelo serviço. |
| `LinkContact` | `lookupId:id` | — |
| `LoginResult` | `outcome:AUTHORIZED / FIRST_ACCESS / SUPPLEMENT / PENDING / REJECTED / SUSPENDED` `session?:Session` `restrictedToken?:secret` `expiresAt?:at` `reason?:str` `request?:Supplement` `personId?:id` | Somente após credenciais válidas. AUTHORIZED emite sessão. FIRST_ACCESS e SUPPLEMENT emitem autorização limitada e temporária. Outros estados nunca recebem tokens. |
| `LookupResult` | `result:SELF / LINKED / AVAILABLE / NEW / UNAVAILABLE` `person?:PersonRef` `lookupId?:id` `expiresAt?:at` | AVAILABLE e NEW devolvem lookupId temporário ligado ao solicitante e CPF. Retorno mínimo para terceiros. |
| `MailPreview` | `selection:MailSelection` `destination:email` `payments:[Payment]` `totalCents:num` `revision:pos` | Sempre usar o endereço do cadastro vigente. |
| `MailRequest` | `id:id` `createdAt:at` `status:QUEUED / SENT / FAILED` `preview:MailPreview` `sentAt?:at` `failureCode?:str` | — |
| `MailRequests` | `items:[MailRequest]` `nextCursor?:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `MailSelection` | `kind:DAILY / RECEIPT` `date?:date` `paymentId?:id` | DAILY requer apenas date. RECEIPT requer apenas paymentId pago. |
| `MarkAll` | `through:str` | Usar highWatermark da primeira página. Não marcar mensagens posteriores. |
| `Message` | `id:id` `threadId:id` `author:SELF / EZDOC` `sentAt:at` `text?:msg` `file?:Attachment` `state:SENT / DELIVERED / READ` | Data e confirmação reais do servidor. |
| `Messages` | `items:[Message]` `nextCursor?:str` `syncCursor:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `MinutesInput` | `uploadId:id` | Arquivo validado da finalidade MINUTES, ligado à mesma audiência. |
| `MinutesReceipt` | `id:id` `eventId:id` `sentAt:at` `author:PersonRef` `file:Attachment` | Primeiro envio aceito encerra a pendência de toda a audiência. |
| `MinutesState` | `NOT_REQUIRED / WAITING_END / DUE / OVERDUE / SENT` | — |
| `MinutesView` | `eventId:id` `status:MinutesState` `dueAt?:at` `canSend:bool` `receipt?:MinutesReceipt` | — |
| `NativeSession` | `sessionId:id` `accountId:id` `accessToken:secret` `expiresAt:at` `refreshToken:secret` `refreshExpiresAt:at` | Somente Android e iOS. Tokens opacos, rotação no sucesso e renovação protegida por autenticação local. |
| `NewContact` | `lookupId:id` `name:name` `phone:fone` `email:email` `city?:city` `region?:uf` `oab?:oab` | Nome e sobrenome. Revalidar CPF da consulta, contato único por dono, cidade e UF válidas, OAB opcional. Sem papel global. |
| `NewPassword` | `newPassword:nova` | A confirmação de senha é comparada no cliente. Não duplicar o segredo no corpo. |
| `Notice` | `id:id` `title:str` `body:str` `topic:AGENDA / OFFER / REGISTRATION / MESSAGE / FINANCE` `createdAt:at` `readAt?:at` `target:HOME / AGENDA / EVENT / CHECK / MINUTES / OFFER / PAYMENT / CONTACT / PROFILE / CHAT` `targetId?:id` | Alvo conhecido e ID opaco, sem URL arbitrária. Validar acesso ao abrir o aviso. |
| `Notices` | `items:[Notice]` `nextCursor?:str` `unread:num` `highWatermark:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `Offer` | `id:id` `kind:HEARING / DILIGENCE` `title:str` `channel:ONLINE / IN_PERSON` `startsAt:at` `zone:str` `address:str` `feeCents:num` `instructions?:str` `status:OfferState` `offeredAt:at` `expiresAt:at` `warningAt:at` `serverTime:at` `revision:pos` `eventId?:id` `decidedAt?:at` | Projeção do convite pessoal. Sem os demais candidatos. Só devolver eventId se ainda visível. |
| `OfferState` | `OPEN / ACCEPTED / DECLINED / EXPIRED` | — |
| `Offers` | `items:[Offer]` `nextCursor?:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `Participation` | `person:PersonRef` `roles:[Role]` `executor:bool` `checkedAt?:at` `method?:CheckMethod` `eligible:bool` | Uma linha por pessoa. Dois papéis só para correspondente e advogado em atuação individual. |
| `Payment` | `id:id` `status:PENDING / PAID` `title:str` `caseNumber:str` `beneficiary:PersonRef` `amountCents:num` `serviceDate:date` `paidAt?:at` `referenceDate:date` `receiptAvailable:bool` | BRL. referenceDate é a data de pagamento para pago ou do serviço para pendente. |
| `PersonDetail` | `person:Contact` `phone?:fone` `email?:email` `reason?:str` `request?:Supplement` `documents?:[Attachment]` `timeline?:[Stamp]` `canRemove:bool` `canReply:bool` `activeLinks:num` `ownCpf?:cpf` `maskedPhone?:str` `maskedEmail?:str` `specialty?:str` | Para a própria pessoa, ownCpf, phone e email podem ser completos. Para terceiros só maskedPhone e maskedEmail. Motivo, pedido, anexos e respostas exigem titularidade ou criação com vínculo ainda ativo. |
| `PersonRef` | `id:id` `name:str` `cpfMasked?:str` `oab?:oab` | Projeção contextual. Ocultar documentos e dados de contato sem autorização. |
| `Platform` | `ANDROID / IOS / WEB / WINDOWS / MACOS / LINUX` | — |
| `PostMessage` | `text?:msg` `uploadId?:id` | Texto não vazio após trim ou anexo READY do mesmo assunto. Ambos aceitos. |
| `PrefUpdate` | `agenda:bool` `offers:bool` `registration:bool` `messages?:bool` | Substituir preferências ativas sem apagar as ainda não disponíveis. |
| `Preferences` | `agenda:bool` `offers:bool` `registration:bool` `messages?:bool` `revision:pos` `installationEnabled:bool` | messages ativo só na F2. installationEnabled reflete a inscrição consultada. FINANCE vai à central sem push por padrão. Ocultar uma notificação externa não altera o registro da central. |
| `Problem` | `type:str` `title:str` `status:pos` `code:str` `traceId:id` `detail?:str` `errors?:[FieldIssue]` `currentRevision?:pos` `retryAfterSeconds?:num` | application/problem+json. Código estável, título localizável e rastreio seguro. Nunca enviar pilha de execução ou segredo. |
| `ReadThrough` | `messageId:id` | — |
| `Recover` | `cpf:cpf` `via:EMAIL / WHATSAPP` | — |
| `RecoveryAck` | `challengeId:id` `expiresAt:at` `resendAt:at` | Envelope indistinguível, inclusive para CPF inexistente. Não revelar telefone ou e-mail. |
| `Renew` | `refreshToken:secret` `installationId:id` | Apresentar somente após liberação da credencial local nas plataformas nativas. Nunca enviar dados biométricos. |
| `ResetProof` | `resetToken:secret` `expiresAt:at` | Uso único e exclusivo para redefinir a senha. |
| `ReviewReceipt` | `requestId:id` `status:RECEIVED / IN_REVIEW` `receivedAt:at` | — |
| `Role` | `CORRESPONDENT / LAWYER / REPRESENTATIVE` | — |
| `Self` | `id:id` `name:str` `cpfMasked:str` `email:email` `phone:fone` `oab?:oab` `city?:city` `region?:uf` `status:AccountStatus` `revision:pos` | — |
| `Session` | `NativeSession ou WebSession` | NativeSession em Android/iOS ou WebSession em Web. Nunca ambas. |
| `Sessions` | `items:[DeviceSession]` `nextCursor?:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `Stamp` | `at:at` `label:str` `actor?:str` | Exibir nomes e detalhes somente quando autorizados. |
| `Statement` | `items:[Payment]` `nextCursor?:str` `receivableCents:num` `paidCents:num` `periodStart:date` `periodEnd:date` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `Subscription` | `installationId:id` `provider:FCM / APNS / WEBPUSH` `token?:secret` `endpoint?:url` `p256dh?:secret` `auth?:secret` | FCM/APNS exigem token. WEBPUSH exige endpoint, p256dh e auth. Validar destinos do provedor e impedir requisições a endereços privados. |
| `Supplement` | `id:id` `kind:INFO / DOCUMENT` `description:str` `revision:pos` | — |
| `SupplementReply` | `text?:txt` `uploadIds?:[id]` | INFO exige texto não vazio. DOCUMENT exige pelo menos um upload liberado do tipo solicitado. Texto opcional neste caso. |
| `Sync` | `cursor:str` `invalidate:[Area]` `serverTime:at` `coverageWatches?:[CoverageWatch]` | Sinaliza quais consultas refazer. Sem cópias de dados revogados. Cursor expirado obriga sincronização completa. |
| `Team` | `revision:pos` `mode:TEAM / SOLO` `owner:PersonRef` `participants:[Participation]` `editable:bool` `changes?:[Stamp]` `institutional:bool` | participants inclui o correspondente pessoa física uma única vez e exclui a instituição. eligible indica aptidão atual. Restrito ao responsável autorizado. |
| `TeamInput` | `mode:TEAM / SOLO` `lawyerIds:[id]` `representativeIds:[id]` `leadLawyerId?:id` `leadRepresentativeId?:id` | O servidor determina o correspondente. SOLO usa apenas o próprio ID em lawyerIds e leadLawyerId, lista de prepostos vazia. TEAM exige responsáveis pelas funções preenchidas. |
| `Thread` | `id:id` `kind:GENERAL / EVENT` `title:str` `eventId?:id` `unread:num` `lastAt?:at` | Conversa geral ou por compromisso autorizado. Nunca misturar os rascunhos das contas. |
| `Threads` | `items:[Thread]` `nextCursor?:str` | Sem nextCursor, a coleção terminou. Ordem determinística por critério informado e ID. |
| `Unread` | `unread:num` | — |
| `Upload` | `id:id` `state:OPEN / SCANNING / READY / REJECTED / CANCELED / LINKED` `bytes:pos` `nextOffset:num` `chunkBytes:pos` `expiresAt:at` `reason?:str` `file?:Attachment` | nextOffset é o total contíguo já recebido. chunkBytes limita cada bloco de transporte. Após a verificação, READY autoriza o vínculo. |
| `UploadStart` | `purpose:MINUTES / SUPPLEMENT / CHAT` `targetId:id` `filename:str` `mime:str` `bytes:pos` | targetId identifica, respectivamente, compromisso, pedido ou conversa. CHAT só na F2. Nome seguro, tamanho do arquivo em bytes, sem teto fixo do app. |
| `VerifyCode` | `challengeId:id` `code:check` | — |
| `VersionPolicy` | `platform:Platform` `channel:Channel` `version:str` `build:pos` `revision:pos` `updateUrl:url` `serverTime:at` `message:str` `timingPolicyId?:str` | Uma política ativa por plataforma e canal. Comparar o par versão e build compilados. Sem usuário ou token. |
| `WebSession` | `sessionId:id` `accountId:id` `expiresAt:at` `csrfToken:secret` | Sessão mantida por cookie de sessão seguro emitido pelo servidor. O navegador não recebe refreshToken no JSON. |

### 5.7 Exemplos para o desenvolvedor

Os cabeçalhos comuns, a autenticação e os nomes de parâmetros constam na seção 5.1. Aqui o foco está nos corpos. Nos exemplos incorporados, o envelope separa o pedido HTTP do retorno. Os identificadores são fictícios. Os cenários são independentes e podem compartilhar IDs sem compor uma sequência temporal.

**V01 · Versão e build coincidem**

`GET URLROOT/app-api/v1/app/version?platform=ANDROID&channel=TEST`

Retorno HTTP 200

```json
{
  "platform": "ANDROID",
  "channel": "TEST",
  "version": "1.0.0",
  "build": 100,
  "revision": 1,
  "updateUrl": "https://ezdoc.invalid/app/android",
  "serverTime": "2027-02-16T07:00:00-03:00",
  "message": "Confira a versão do aplicativo.",
  "timingPolicyId": "ezdoc-tempos-001"
}
```

**W01 · Recarga com cookie de sessão**

`GET URLROOT/app-api/v1/auth/web/session`

Retorno HTTP 200

```json
{
  "sessionId": "488225b6-0c8c-5eb6-a0f2-133bb773772f",
  "accountId": "90e265ad-5f93-545b-9c22-00a7548c0aa9",
  "expiresAt": "2027-02-16T17:00:00-03:00",
  "csrfToken": "<CSRF>"
}
```

**E06 · Composição de audiência · grupo**

`PUT URLROOT/app-api/v1/events/4bdb0752-6af2-5155-9fe5-ef564dd4a5f9/team`

```json
{
  "mode": "TEAM",
  "lawyerIds": [
    "bcb310be-244b-5fa6-8186-d21021543cc4"
  ],
  "representativeIds": [
    "e756f8e5-b208-545f-b0d7-08a9bf9435db"
  ],
  "leadLawyerId": "bcb310be-244b-5fa6-8186-d21021543cc4",
  "leadRepresentativeId": "e756f8e5-b208-545f-b0d7-08a9bf9435db"
}
```

Retorno HTTP 200

```json
{
  "revision": 3,
  "mode": "TEAM",
  "owner": {
    "id": "a07c99e4-fe94-5ebc-9d11-cc91e780e60e",
    "name": "Pessoa de Teste"
  },
  "participants": [
    {
      "person": {
        "id": "a07c99e4-fe94-5ebc-9d11-cc91e780e60e",
        "name": "Pessoa de Teste"
      },
      "roles": [
        "CORRESPONDENT"
      ],
      "executor": false,
      "eligible": true
    },
    {
      "person": {
        "id": "bcb310be-244b-5fa6-8186-d21021543cc4",
        "name": "Pessoa A"
      },
      "roles": [
        "LAWYER"
      ],
      "executor": true,
      "eligible": true
    },
    {
      "person": {
        "id": "e756f8e5-b208-545f-b0d7-08a9bf9435db",
        "name": "Pessoa B"
      },
      "roles": [
        "REPRESENTATIVE"
      ],
      "executor": true,
      "eligible": true
    }
  ],
  "editable": true,
  "institutional": false
}
```

**E07 · Presença presencial declarada sem localização**

`POST URLROOT/app-api/v1/events/4bdb0752-6af2-5155-9fe5-ef564dd4a5f9/check-ins`

```json
{
  "confirmed": true
}
```

Retorno HTTP 201

```json
{
  "id": "c7ad206a-8fe8-59e8-900d-ef975ffc41db",
  "eventId": "4bdb0752-6af2-5155-9fe5-ef564dd4a5f9",
  "personId": "a07c99e4-fe94-5ebc-9d11-cc91e780e60e",
  "confirmedAt": "2027-02-16T07:30:00-03:00",
  "late": false,
  "method": "DECLARATION",
  "revision": 1
}
```

**E11 · Conferência sem presença no prazo**

`POST URLROOT/app-api/v1/events/4bdb0752-6af2-5155-9fe5-ef564dd4a5f9/coverage-alerts`

```json
{
  "scheduleRevision": 3
}
```

Retorno HTTP 200

```json
{
  "state": "CREATED",
  "checkedAt": "2027-02-16T13:00:00-03:00",
  "incidentId": "58ad672b-247b-449f-83df-c7d0f9013d3a"
}
```

**U01 · Reserva de documento DOCX autorizada pelo backend**

`POST URLROOT/app-api/v1/uploads`

```json
{
  "purpose": "MINUTES",
  "targetId": "4bdb0752-6af2-5155-9fe5-ef564dd4a5f9",
  "filename": "anexo.docx",
  "mime": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  "bytes": 20971520
}
```

Retorno HTTP 201

```json
{
  "id": "b110499a-9266-5287-aae7-55ccb15e0a03",
  "state": "OPEN",
  "bytes": 20971520,
  "nextOffset": 0,
  "chunkBytes": 1048576,
  "expiresAt": "2027-02-16T15:00:00-03:00"
}
```

**E10 · Primeira ata aceita para toda a equipe**

`POST URLROOT/app-api/v1/events/4bdb0752-6af2-5155-9fe5-ef564dd4a5f9/minutes`

```json
{
  "uploadId": "c1f1ae8e-ebef-552d-b462-473312aace2a"
}
```

Retorno HTTP 201

```json
{
  "id": "45fb916c-9471-58b5-b3a8-839e7692ff40",
  "eventId": "4bdb0752-6af2-5155-9fe5-ef564dd4a5f9",
  "sentAt": "2027-02-16T09:43:00-03:00",
  "author": {
    "id": "a07c99e4-fe94-5ebc-9d11-cc91e780e60e",
    "name": "Pessoa de Teste"
  },
  "file": {
    "id": "3b7af565-afc4-5631-9740-00975631ae7e",
    "filename": "exemplo.pdf",
    "mime": "application/pdf",
    "bytes": 20971520,
    "sha256": "9b54c4bd9040deca12838226f871b6518ad50d70f6187bdd61f9ede4fc54e6fb",
    "uploadedAt": "2027-02-16T09:42:00-03:00"
  }
}
```

**E10 · Outro envio venceu a disputa. Consultar E09**

`POST URLROOT/app-api/v1/events/4bdb0752-6af2-5155-9fe5-ef564dd4a5f9/minutes`

```json
{
  "uploadId": "cfeca2ac-5e5a-5489-8c10-b5bdbb294a44"
}
```

Retorno HTTP 409

```json
{
  "type": "https://ezdoc.invalid/problems/MINUTES_ALREADY_SENT",
  "title": "A ata já foi recebida.",
  "status": 409,
  "code": "MINUTES_ALREADY_SENT",
  "traceId": "69859870-7f1f-58f2-a538-5ffcc7357b6f"
}
```

### 5.8 Aprovação dos contratos por fase

<a id="B05"></a>

- [ ] **B05** · **Fechar os contratos da F1 com a EZ-Doc.** Validar as assinaturas com as telas já aprovadas, os exemplos, os erros, os ambientes, as permissões e os destinatários. **Aceite** · Equipes do app e do backend registraram a revisão da especificação e os exemplos aceitos. Executar os testes documentados na seção 9.7. A integração da F1 fica liberada a partir daqui. **Depende de** · REST-F1.

<a id="CON-F2"></a>

- [ ] **CON-F2** · Fechar apenas os acréscimos e alterações da F2 após a revisão da interface e das rotas de GPS e chat. **Aceite** · Confirmar formatos, controles de acesso, erros, compatibilidade com a F1 e testes dos exemplos. **Depende de** · REST-F2.

| Fase | Revisão das telas | Revisão das rotas | Contratos e exemplos | Responsáveis e data |
| --- | --- | --- | --- | --- |
| F1 | UI-F1 em aberto | REST-F1 em aberto | B05 em aberto | A preencher |
| F2 | UI-F2 em aberto | REST-F2 em aberto | CON-F2 em aberto | A preencher |

<a id="arquitetura"></a>
## 6. Integração do aplicativo Kotlin

**Ponto de partida** · Após B05 na F1 ou CON-F2 na F2, estender a estrutura já funcional da seção 2. Manter Views, componentes, controllers e eventos da Shell. Implementar os adaptadores reais, a tradução de respostas e a comunicação de rede. Trocar as dependências na composição do aplicativo. Impedir que a montagem com dados de teste seja distribuída.

A ordem de desenvolvimento não altera a ordem de inicialização em produção. A validação de versão pela Shell continua sendo a primeira chamada funcional. Após login autorizado, conciliar a preferência por instalação com P09 e P10, priorizando a escolha explícita pendente até sua confirmação.

### 6.1 Limites de responsabilidade

A base definida usa Kotlin Multiplatform e Compose Multiplatform nas três plataformas. Propõem-se Coroutines, kotlinx.serialization e cliente Ktor com mecanismo por plataforma. Compartilhar UI, regras e controllers em commonMain. Compilar Android, iOS e Web separadamente, com adaptadores nativos de segurança, janela, arquivos e notificações. A Web deve passar por uma prova de compatibilidade e acessibilidade como primeira tarefa de homologação de Compose Web. O alvo Web de produção é Kotlin/Wasm (wasmJs). Verificar compatibilidade WasmGC antes de homologar [K1, K3].

| Elemento | Responsabilidade | Evitar |
| --- | --- | --- |
| Model | Entidades imutáveis, objetos de valor, validação, repositórios e regras locais de apresentação | Guardar uma função global no usuário ou decidir no dispositivo quem tem permissão definitiva |
| View | Receber estado, desenhar com componentes e emitir intenções tipadas | Usar HTTP, localizar outra tela ou ler diretamente armazenamento seguro |
| Controller | Receber ação, invocar repositório, coordenar fluxo, publicar estado e efeitos | Concentrar outras funcionalidades no mesmo arquivo ou criar dependência direta entre módulos |
| ShellController | Compor módulos, arbitrar entrada, versão, sessão, rotas, eventos, janela e overlays | Implementar cadastro, detectar valor de honorários ou conhecer o JSON de cada tela |
| Gateway REST | Serializar DTO, chamar a rota contratada e traduzir status, problemas e cancelamento | Replicar autenticação ou repetir comandos inseguros em cada tela |
| Adaptador de plataforma | Fornecer acesso a biometria, janela, seletor, impressão, push, localização e navegador | Vazar objetos Android ou Apple no código de domínio compartilhado |

**Organização do repositório** · Cada caminho usa um módulo Gradle ou pacote bem delimitado. Dividir unidades compiláveis conforme dependências e tempo de build. Um tipo público principal por arquivo. Arquivos gerados ficam em diretório de build, sem edição manual.

```text
apps/
  androidApp/                   Activity, AndroidManifest e inicialização
  iosApp/                       host Xcode, Info.plist, entitlements e delegates
  webApp/                       host HTTPS, carregamento, navegação e impressão
shared/
  bootstrap/                    composição das dependências e ambientes
  shell/
    api/                        ShellPort, AppRoute, AppEvent, GateState
    controller/                 ShellController e coordenadores internos
    view/                       ShellRoot, Bootstrap, VersionGate, Workspace
    model/                      sessão, versão, janela e destino pendente
    api/rest/                   VersionApi, ConfigApi, SyncApi
  core/
    model/                      Money, Cpf, Clock, Cursor e tipos compartilhados
    network/                    HttpClientFactory, RequestPolicy, ProblemMapper
    security/                   SessionVault, DeviceUnlockPort, SecretRedactor
    platform/                   InsetsPort, PickerPort, NotificationsPort
    design/                     tokens, tema, tipografia e recursos
    ui/                         componentes visuais compartilhados
    files/                      upload, download, retomada, hash e seleção
    testing/                    fakes, fixtures, relógio e comparadores
  features/
    auth/      profile/         contacts/      notifications/
    agenda/    team/            attendance/    minutes/
    offers/    finance/         chat/
contracts/
  openapi.yaml                  fonte versionada dos contratos REST
  exemplos/                     cargas sintéticas por operação
quality/
  screenshots/                  referências por tela, plataforma, tamanho e tema
  tests/                        jornadas, contratos e regressão
```

Em cada módulo Kotlin, colocar os pacotes comuns em `src/commonMain/kotlin/<namespace>/`. Adaptadores separados em `androidMain`, `iosMain` e `wasmJsMain` conforme o destino. Testes compartilhados em `commonTest` e verificações dependentes do sistema nos alvos correspondentes. Organizar T01, T02 e T09 em `shell`. T26 pertence a `core/files`. As outras fichas apontam para `features/<módulo>`.

### 6.2 Modelo obrigatório por funcionalidade

Exemplo real da ficha T16. Usar a mesma decomposição nas outras fichas. O controller pode ser compartilhado entre diálogo e tela quando fazem parte da mesma transação. Não duplicar uma API já definida no módulo que possui o contrato.

```text
attendance/src/commonMain/kotlin/<namespace>/attendance/
  model/Attendance.kt
  model/AttendanceWindow.kt
  model/AttendancePolicy.kt
  controller/CheckInController.kt
  controller/CheckInAction.kt
  controller/CheckInState.kt
  controller/CheckInEffect.kt
  view/CheckInScreen.kt
  view/components/CheckInReceipt.kt
  view/components/AttendanceDeadline.kt
  api/AttendanceApi.kt
  api/KtorAttendanceApi.kt
  contracts/request/CheckInputDto.kt
  contracts/response/CheckReceiptDto.kt
  mapper/AttendanceMapper.kt
  repository/AttendanceRepository.kt
  repository/RemoteAttendanceRepository.kt
  di/AttendanceModule.kt
attendance/src/commonTest/kotlin/<namespace>/attendance/
  controller/CheckInControllerTest.kt
  repository/AttendanceContractTest.kt
  model/AttendancePolicyTest.kt
```

1. Definir o objeto de valor do domínio, como `Cpf`, `Money` ou `EventId`. Usar tipos distintos para IDs que possam ser confundidos.
2. Separar o DTO recebido da entidade apresentada. O mapper converte datas, enumerações e ausências. Rejeitar campos obrigatórios inválidos. Um estado de permissão desconhecido mantém a ação desabilitada.
3. Criar interface curta por responsabilidade. Injetar dependências pelo construtor. Reusar por composição, interfaces e delegação. Usar herança apenas onde existe substituição válida de comportamento. Evitar uma classe base que conheça todas as regras.
4. O Controller oferece um `StateFlow<State>` somente leitura e uma entrada `dispatch(Action)`. Para estados mutuamente exclusivos usar `sealed interface`. Efeitos pontuais, como abrir o seletor ou o pedido de autenticação, usam identificador de consumo. Cancelar a coroutine e liberar recursos ao sair do escopo.
5. Em cada View receber estado e callback. Guardar no controller a seleção, o formulário e a intenção de envio. Manter os recursos de arquivo em um repositório de transferência. Na restauração persistir apenas IDs e referências permitidas, revalidando no backend.
6. Testar o Controller com relógio e respostas falsas. Testar o adaptador HTTP com os JSON deste documento. Testar a View nos dois temas com estados reais e vazios.

### 6.3 Comunicação através da Shell

Reusar as interfaces e os eventos apresentados na seção 2.3. Manter os componentes da seção 2.4 e as regras de layout e acessibilidade da seção 2.5.

Exemplo de fluxo de T16. A View envia `Confirm`. O Controller verifica se já está enviando, recupera a intenção e chama o repositório E07. Ao receber o recibo, publica `AttendanceSaved`. A Shell marca os dados afetados como desatualizados e avisa os módulos inscritos. O início consulta E01, a pauta E03 e o detalhe E04 somente se estiverem visíveis. O módulo de presença nunca importa um Controller da pauta.

| Evento | Consequência dirigida pela Shell |
| --- | --- |
| Equipe alterada ou substituída | Invalidar detalhe, painel, presença, equipe e atalhos. Rever vínculo antes de reapresentar. |
| Presença confirmada | Atualizar calendário, pendências e contadores. Suprimir o lembrete individual. |
| Ata protocolada | Atualizar todos os resumos e remover a ação de envio, inclusive se outra sessão venceu. |
| Oferta aceita ou expirada | Recarregar ofertas e histórico. Em aceite, atualizar a pauta e encaminhar pelo ID oficial. |
| Revogação ou suspensão | Cobrir a UI, cancelar leituras, fechar modais e eliminar dados privados afetados antes de navegar. |
| Tema alterado ou janela redimensionada | Recalcular composição sem perder rascunho, posição ou chamada em andamento. |
| Sessão encerrada | Cancelar escopos e eliminar estado da identidade anterior. Não limpar paletas ou recursos públicos. |

Toda resposta carrega o contexto local da conta, geração da sessão e ID da consulta. Descartar retorno tardio de outro contexto. A navegação só transporta identificadores, nunca senhas, arquivos ou dados pessoais completos. Atualizações externas entram pela API V03 e pelos avisos do sistema, sempre roteadas pela Shell.

<a id="wasm"></a>
### 6.4 Web de produção em Kotlin/Wasm

**Artefato exigido** · A aplicação Web é compilada para WebAssembly com o alvo Kotlin `wasmJs` e UI Compose Multiplatform. O navegador carrega o módulo compilado `.wasm` e os recursos gerados. O HTML de inicialização serve de hospedeiro. A Shell, os controllers e as telas vivem no projeto Kotlin. O HTML navegável V4 incorporado no anexo é uma referência de design e fluxos e não integra a distribuição de produção. Não embutir o protótipo em iframe ou WebView.

**Estrutura do destino** · Definir `:webApp` como módulo da pasta `apps/webApp` no `settings.gradle.kts`. O exemplo supõe esse nome lógico no Gradle. O plugin Kotlin Multiplatform, o plugin Compose Multiplatform e o compilador Compose devem usar um conjunto de versões compatíveis, fixado no catálogo do repositório [K1, K3].

```kotlin
// apps/webApp/build.gradle.kts — parte do bloco de destinos
kotlin {
    wasmJs {
        browser()
        binaries.executable()
    }
}
```

- `apps/webApp/src/wasmJsMain/kotlin/.../Main.kt` monta a raiz Compose e o ShellController. `commonMain` contém a UI compartilhada. Adaptadores de histórico, cookie, upload em blocos, Web Push, impressão e viewport se concentram em `wasmJsMain`. JavaScript auxiliar para integração do navegador deve ficar isolado, inclusive no service worker.
- `apps/webApp/src/wasmJsMain/resources/index.html` fornece o hospedeiro mínimo, viewport, metadados de instalação e o ponto de montagem exigido pela versão escolhida de Compose. Não duplicar navegação, tema ou controles de negócio em HTML.
- No Windows, a partir da raiz do repositório, conferir a tarefa registrada e gerar a distribuição de produção com o Gradle Wrapper. Em macOS ou Linux o equivalente usa `./gradlew`. Este é o procedimento para o projeto a implementar, não um build já produzido.

```powershell
.\gradlew.bat :webApp:tasks --all
.\gradlew.bat :webApp:wasmJsBrowserDistribution
```

A saída esperada, segundo a convenção Gradle para esse diretório de módulo, é `apps/webApp/build/dist/wasmJs/productionExecutable/`. Confirmar o destino com a versão do plugin fixada. Publicar **a pasta gerada completa**, incluindo módulos Wasm, carregador, arquivos auxiliares e recursos. Não presumir nomes fixos nem um único binário. Validar a existência de ao menos um arquivo `.wasm` e sua execução real [K3].

| Verificação da distribuição | Condição de aceite |
| --- | --- |
| Servidor e CDN | HTTPS, Content-Type `application/wasm` nos módulos Wasm, MIME adequado nos scripts e resposta real de arquivo, sem redirecionar módulos ausentes para o HTML da aplicação [W3]. |
| Pacote e cache | Publicar todos os arquivos de uma revisão antes de trocar o ponto de entrada. Usar caminhos com hash ou diretórios de versão, sem misturar carregador antigo com Wasm novo. Revalidar a entrada e o service worker. |
| Rotas e atualização | Reescrever rotas de navegação interna para o hospedeiro, excluindo `/app-api/v1` e arquivos estáticos. Em F5 sobre uma audiência, executar V01, restaurar sessão por W01 e validar o vínculo antes de abrir. |
| Versão obrigatória | Ler versão e build embutidos no próprio módulo, sem usar a versão exigida pela API como se fosse a versão instalada. Ao atualizar, carregar os artefatos novos, validar o novo par e manter o cookie. |
| Compatibilidade | Validar WasmGC e demais capacidades exigidas pelos navegadores suportados. Quando incompatível, informar como atualizar o navegador antes de tentar abrir a UI. Não desviar para a V4 ou para uma segunda aplicação HTML. |
| Falha de rede | Exibir recuperação mínima se o módulo nem chegou a carregar. Com o módulo disponível, a Shell bloqueia pela falha de V01. Nunca armazenar respostas privadas de `/v1` no cache de distribuição. |

**Prova de entrega** · Anexar ao registro do build o hash dos módulos, versão e build, saída de compilação, captura da rede com o Wasm carregado com o tipo correto e evidência de V01 como primeira chamada funcional. Validar alteração do build sem alterar o número público, recarga sem logout e abertura por link direto.

<a id="shell"></a>
### 6.5 Shell integrada e ordem de inicialização

```mermaid
flowchart TD
    A[Iniciar Shell ou retornar] --> B[GET V01 sem cache]
    B --> C{Versão válida e igual?}
    C -->|Sem resposta| D[Bloquear e oferecer nova tentativa]
    C -->|Diferente| E[Atualizar sem encerrar a sessão]
    D --> B
    E --> B
    C -->|Sim| P{Plataforma}
    P -->|Web| Q[Consultar W01]
    Q -->|Válida| K[Carregar permissões]
    Q -->|Ausente| J[CPF e senha]
    P -->|Nativa| R{Retorno abaixo de 60 s e acesso válido?}
    R -->|Sim| K
    R -->|Não| F{Sessão nativa recuperável?}
    F -->|Sim| G[Autenticar no aparelho]
    G -->|Sucesso| H[Renovar com A02]
    G -->|Cancelada| I[Continuar bloqueado]
    I --> G
    G -->|Indisponível| J
    F -->|Não| J
    H -->|Inválida| J
    H -->|Válida| K
    J -->|Aprovada| K
    J -->|Restrita| L[Primeiro acesso ou exigência]
    K --> M[Resolver destino e exibir tela]
```

O diagrama descreve inicialização completa e retorno nativo protegido. O retorno Web à mesma aba ainda aberta revalida versão e sessão sem simular uma nova carga. O desbloqueio por versão não substitui o desbloqueio da pessoa. O primeiro uso exige credenciais da EZ-Doc. Quando o sistema oferece autenticação local, exigir a confirmação nativa também para estabelecer o vínculo protegido antes da primeira exibição de dados. Não reproduzir a janela de biometria em Compose.

- **Fonte da verdade** · Identificar versão pública, plataforma, canal e build no artefato assinado. Exigir comparação exata da versão e do build por plataforma e canal. Versão superior também bloqueia. Nunca usar uma comparação “maior ou igual”. O endpoint público não exige bearer, e o servidor recusa as demais rotas incompatíveis antes de executar efeitos.
- **Falha de versão** · Qualquer `409 APP_VERSION_MISMATCH` leva a T02. Uma falha de política não produz `401` fictício. Não revogar, não zerar o cofre, não enviar nova renovação enquanto bloqueado. Em retomada, reconsultar versão, autenticar conforme necessário e verificar recursos atuais. Uma sessão que expirou ou foi revogada por causa independente pode exigir credenciais.
- **Atualização Web** · Após sinalização de nova versão, oferecer recarga do pacote publicado. Preservar a sessão por cookie seguro. Reexecutar V01 e depois W01. Se a nova compilação ainda não estiver disponível, manter T02, permitir nova tentativa manual e impedir loop de recarga. Servir o bootstrap sem cache persistente e os arquivos por hash. Não transferir tokens pela URL.
- **Operação em curso** · Suspender novas chamadas de negócio. Não presumir que o cancelamento do transporte desfez uma gravação. Ao voltar, consultar recibo, compromisso ou offset antes de repetir. Renovação concorrente usa exclusão mútua e uma única fila de requisições. Nenhuma operação repetida pode ganhar nova chave de intenção automaticamente.
- **Cobertura de entradas** · Testar link externo, push, reabertura, Voltar, lista de recentes, botão da loja, conta restrita, tela com modal aberto e atualização obrigatória no meio do upload.

### 6.6 Autenticação e renovação

| Situação | Ação da Shell |
| --- | --- |
| Primeiro uso sem vínculo confiável | Exigir CPF e senha. Não usar senha preenchida ou identidade fixa da V4. Criar vínculo local somente após sucesso e autenticação do aparelho quando disponível. |
| Abertura nativa após fechar | Cobrir o app antes de ir ao fundo. Em toda nova abertura, validar a versão, exigir autenticação local e renovar a sessão, mesmo que a saída tenha sido rápida. |
| Retorno nativo do segundo plano | Medir tempo monotônico. Com 60 segundos ou mais, autenticar novamente. Com menos de 60 segundos, revalidar versão e liberar se a sessão continuar válida. Renovação sempre exige prova local. Tempo desconhecido exige nova prova. Bloquear leitura de cache privado anterior. |
| Renovação com app nativo visível | Antes de usar o segredo de renovação, exigir a prova local. Se houver vários pedidos em paralelo, aguardar um único desafio. Se o app estiver em segundo plano, adiar até a volta. |
| Cancelamento, falha ou bloqueio pelo sistema | Continuar bloqueado. Usar a opção de credencial oferecida pelo SO. Sem método disponível ou segredo utilizável, exigir a senha do app. Não considerar uma tentativa cancelada como sucesso. |
| Retorno do próprio seletor, câmera ou diálogo de autenticação | Correlacionar a operação solicitada e consumir o retorno uma única vez. Ao voltar de câmera ou seletor por 60 segundos ou mais, aplicar a proteção antes de mostrar o arquivo. O próprio diálogo de autenticação nunca dispara um ciclo recursivo. |
| Web, F5, nova aba ou retorno | V01 precede W01. Com sessão válida no mesmo navegador, dispensar CPF e senha. Sem sessão, solicitar credenciais. W02 prolonga sessão válida. |
| Saída explícita, redefinição ou suspensão | Revogar no backend conforme escopo. Cancelar trabalhos, limpar tokens, marcadores de conta, rascunhos e arquivos privados temporários. |

**Android** · Usar AndroidX BiometricPrompt, verificar autenticadores disponíveis e a compatibilidade das combinações com a API mínima. Preferir biometria forte e `DEVICE_CREDENTIAL` com Android Keystore para proteger a chave que libera a renovação. Implementar o caminho compatível de credencial do sistema quando a combinação não for suportada. O PIN, padrão ou senha do aparelho jamais é digitado em campo da EZ-Doc [A1, A2].

**iOS** · Usar `LAContext` e a política `deviceOwnerAuthentication` para biometria ou código. Proteger o segredo no Keychain com controle de presença e acesso restrito ao dispositivo desbloqueado. Integrar a avaliação ao acesso real ao segredo para não gerar dois diálogos. Tratar chave invalidada, logout e remoção do bloqueio do aparelho [I1, I2].

**Web** · O servidor cria o cookie de sessão `__Host-ezdoc` com `HttpOnly; Secure; SameSite=Lax; Path=/`, sem Domain, Expires nem Max-Age na emissão. Preferir URLROOT na mesma origem por proxy. O cliente omite credenciais em V01, solicita W01 nas novas cargas e mantém apenas o token CSRF em memória. Em sessão por cookie, validar Origin e exigir `X-CSRF-Token` nos comandos mutáveis. Validar Origin também nos comandos pré-login. A01 e A03 entregam WebSession no navegador. A02 só existe no fluxo nativo. Em F5, nova aba ou recarga de atualização, reutilizar a mesma sessão. A07 invalida o cookie no servidor e nas abas. Revalidar em restauração de histórico antes de redesenhar. Não guardar senha, refresh ou acesso em localStorage [W1, W2, S1].

**Limite do navegador** · O objetivo é solicitar CPF e senha após o fechamento completo, preservando recargas e outras abas. Um navegador pode restaurar cookies de sessão quando reinicia. A aplicação não consegue provar o fechamento em todos os navegadores. Não usar unload, temporizador por aba ou o fechamento de uma aba como logout. Testar encerramento normal e restauração de sessão separadamente. Revogação e expiração de segurança no servidor prevalecem. Em dispositivo compartilhado orientar a usar Sair da conta.

**Proposta de segurança a validar** · Tokens opacos, acesso de 15 minutos, renovação com rotação e prazo máximo de 30 dias para nativo e sessão Web renovável enquanto usada, com limite de segurança a ser aprovado pela equipe do servidor. Ticket de primeiro acesso ou complemento de 15 minutos e código de recuperação de 10 minutos, reenvio a partir de 60 segundos e até cinco tentativas por desafio. Configurar no servidor. Reutilização ilegítima de segredo rotacionado revoga a família comprometida. Não enviar impressão digital, rosto, PIN ou imagem biométrica à API. As durações são premissas de engenharia sujeitas à política da EZ-Doc [S1, S2].

<a id="integracoes"></a>
## 7. Integrações e validação das permissões

### 7.1 Capacidades por plataforma

Declarar as capacidades necessárias na F1. Pedir permissão ao usuário somente ao executar uma ação que a utilize. O binário da F1 jamais lê ou envia coordenadas. A ausência de permissão de localização não pode interferir no aceite, na pauta, no envio da ata ou na confirmação de presença da F1.

| Capacidade | Android | iOS | Web |
| --- | --- | --- | --- |
| Rede e sessão | INTERNET, tráfego HTTPS e cofre nativo | HTTPS, Keychain, LocalAuthentication | HTTPS, cookie de sessão e proteção de origem |
| Biometria e código | USE_BIOMETRIC, AndroidX e cofre | NSFaceIDUsageDescription e política de autenticação do proprietário | CPF e senha na abertura sem sessão |
| Seleção e salvamento | Seletor do sistema para documentos, Photo Picker para fotos e destino escolhido para salvar. Usar URI de conteúdo. | UIDocumentPicker e acesso concedido ao item, PHPicker para fotos. Liberar o acesso ao concluir. | Seletor de arquivo com tipos vindos de U00. Seleção múltipla apenas quando autorizada. |
| Câmera | CAMERA para captura própria. Declarar hardware opcional e oferecer seletor em caso de recusa. | NSCameraUsageDescription, acesso contextual. Se passar a gravar na fototeca, avaliar a permissão de adição. | Captura compatível ou seletor de arquivo. Oferecer alternativa se o dispositivo não tiver câmera. |
| Notificações da F1 | Configurar FCM, canais, POST_NOTIFICATIONS onde exigida, registro e rotação do token. | Push Notifications, entitlement APNs por ambiente, autorização e registro. | Service worker, Push API e Notifications quando suportado. Solicitar por gesto explícito. |
| GPS preparado | ACCESS_COARSE_LOCATION e ACCESS_FINE_LOCATION no manifesto. Só solicitar na F2 em uso. | NSLocationWhenInUseUsageDescription desde a F1. Solicitar só na F2. | HTTPS e geolocalização do navegador apenas na F2 presencial. |

As declarações iniciais e descrições de uso já foram preparadas em B20, conforme a seção 2.7. Nesta etapa ligar os adaptadores reais e exercitar permissões e recusas nos aparelhos.

### 7.2 Envio de documentos e fotos

**Política de formatos** · U00 informa as extensões e tipos aceitos por finalidade. A seleção inicial contempla os tipos abaixo e comporta outras extensões que a EZ-Doc habilitar, sem editar cada tela. O propósito MINUTES recebe um documento, SUPPLEMENT recebe um ou mais conforme a solicitação e CHAT aceita um anexo por mensagem na F2. Não bloquear só porque o seletor não informou MIME. Confirmar o formato real no servidor. Um arquivo executável renomeado não deve ser aceito.

| Extensões iniciais | MIME esperado |
| --- | --- |
| PDF | `application/pdf` |
| JPG e JPEG | `image/jpeg` |
| PNG | `image/png` |
| DOC e DOCX | `application/msword` e `application/vnd.openxmlformats-officedocument.wordprocessingml.document` |
| XLS e XLSX | `application/vnd.ms-excel` e `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet` |

1. Antes de abrir o seletor, obter U00 com finalidade e ID do recurso-alvo. O retorno pode informar `maxBytes`. Ausência significa que o backend não publicou teto. Não introduzir 15 MB ou outro limite local. Validar arquivo não vazio, nome, extensão, tipo disponível e acesso de leitura. Usar `Long` para bytes e offsets.
2. U01 reserva um ID de upload. Guardar a relação entre usuário, sessão, finalidade, alvo, referência local, tamanho e próximo byte confirmado. Ler em fluxo. Se o dispositivo não informar o comprimento, obter por cópia protegida temporária antes da reserva e explicar eventual falta de espaço.
3. U02 envia um bloco binário por vez como `application/octet-stream`. O primeiro offset é zero. `chunkBytes` é o tamanho máximo do bloco indicado pelo backend, sem relação com o tamanho máximo do documento. Informar `X-Chunk-SHA256` do bloco e a chave idempotente. A resposta JSON contém o próximo offset. Nunca marcar progresso por bytes ainda não reconhecidos.
4. Se a resposta se perder, usar U03 e continuar do offset aceito. Preservar hash incremental ou recalculá-lo lendo novamente os blocos necessários. Conferir integridade do arquivo reaberto. Se o acesso local expirou, pedir nova seleção e validar que corresponde ao original. Ao cancelar, U05 elimina o temporário quando possível.
5. U04 envia em JSON o SHA-256 do arquivo completo. O backend confere comprimento, assinatura do formato, política e análise de segurança. U03 acompanha `SCANNING` até `READY`, `REJECTED` ou expiração. `READY` não equivale a ata protocolada.
6. Para associar, usar o ID da reserva em E10, P08 ou C03, nunca o conteúdo em Base64. Verificar finalidade, dono, vínculo atual e consumo único. Após o protocolo, usar `file.id` em U06 com nova autorização. O servidor remove temporários vencidos, sem remover o documento definitivo.
7. Em 413 apresentar a recusa do servidor. Em 415 consultar a política atual. Em 409 por offset repetir a consulta de progresso. Em 410 pedir nova reserva. Em 401 proteger a tela e renovar antes de prosseguir. Em 403 revalidar a participação, interromper a transferência e apagar as referências privadas que perderam autorização.

**Exemplo de transporte** · Arquivo de 20 MiB e blocos de 1 MiB, apenas para demonstrar o cálculo. São 20 blocos. Se o primeiro foi aceito, o segundo usa offset 1048576. Um erro após o envio do segundo bloco pode produzir nextOffset 1048576 ou 2097152. Usar o valor de U03. Em U06 o sucesso é binário, com nome higienizado. Todas as falhas REST são JSON. Não abrir macros nem executar conteúdo incorporado a documentos.

### 7.3 Central, push e operação

- **F1 ativa** · Central em todas as plataformas, push Android e iOS e Web Push quando permitido. Registrar destinos por instalação. Remover associação ao sair, trocar de conta, perder permissão ou receber indicação de token inválido. Não exigir autorização de push para marcar presença. A central permanece consultável.
- **Navegação** · Entregar título neutro e `noticeId`. Ao abrir, validar versão e autenticação e obter N01 filtrado por ID. Se a pessoa não tem mais acesso, mostrar a central ou pauta. Não exibir CPF, partes ou dados de processo na tela bloqueada. Não depender da entrega pontual do push por parte do SO.
- **Servidor** · Registrar um aviso por destinatário e ocorrência, mesmo com o aplicativo fechado. Para cada destino autorizado, manter tentativas idempotentes e estado de entrega. Preferências silenciam a apresentação externa. A obrigação continua visível na central. O número de WhatsApp da operação e as credenciais do WhatsApp ficam no serviço da EZ-Doc.
- **F1 sem atendimento no aplicativo** · Não criar aba, botão ou conversa de WhatsApp. O envio automático para a operação é uma integração do backend. O SVG do WhatsApp permanece no inventário de origem. Retirar também chamadas de chat do detalhe, atalhos do início, comprovante, preferências e links de mensagem.
- **F2** · Ativar GPS e chat por capacidades independentes. Para o chat manter REST com histórico paginado e consulta incremental. Push pode acelerar V03 ou C02 após autenticação. Para GPS usar leitura em primeiro plano, exibir mapa sob o ponto, recalcular distância na API e permitir justificativa segundo T36.

<a id="servidor"></a>
## 8. Responsabilidades do servidor oficial

A equipe da EZ-Doc implementará o serviço a partir dos payloads, regras e testes. O aplicativo não determina a linguagem, framework, fornecedor de push ou banco do servidor. A tabela abaixo é um modelo lógico. O arquivo `versoes.sql` do anexo é uma referência opcional para PostgreSQL, sem dados de implantação.

### 8.1 Publicação de versão

| Campo | Regra |
| --- | --- |
| platform e channel | Chave composta. ANDROID, IOS, WEB, WINDOWS, MACOS ou LINUX. Isolar teste de produção. |
| version_name e build_number | Texto de versão e número de build positivo. A equipe deve manter uma sequência numérica de builds nos três pipelines. Comparação exata apenas com a respectiva linha. |
| revision | Crescente a cada publicação. Alteração condicional com a revisão lida pelo serviço interno. |
| update_url e message | Endereço HTTPS previamente permitido para a loja ou a origem Web da plataforma. Mensagem localizada e ação de atualização. |
| changed_at e changed_by | Instante de gravação e autor administrativo obtido no servidor. Histórico imutável por revisão. |

A API pública V01 lê a tabela corrente e inclui o relógio do servidor. A publicação pertence exclusivamente à operação interna. Em uma única transação, atualizar a linha esperada e registrar o histórico. Uma linha ausente resulta em indisponibilidade bloqueante. Configurar a revisão de tempos da implantação no serviço e expor seu identificador em V01 e V02.

**Sequência da publicação** · Preparar backend compatível e política de tempos, homologar o artefato instalado, confirmar disponibilidade real nas lojas ou CDN para o público daquele canal, só então ativar a versão obrigatória. A igualdade exata torna arriscada uma liberação gradual. Não alterar a versão exigida antes de a atualização estar acessível. Em incidente, validar se a versão anterior ainda é instalável. Quando não for possível voltar, publicar uma correção com novo build, registrar o motivo e manter o bloqueio seguro até a liberação.

<details>
<summary>SQL de referência da tabela de versão e do histórico</summary>

```sql
-- PostgreSQL de referência. Aplicar por migração no serviço oficial.
-- Não inserir versões fictícias na inicialização. Sem linha, retornar 503.
BEGIN;

CREATE TABLE app_version_current (
    platform       varchar(7)  NOT NULL CHECK (platform IN ('ANDROID','IOS','WEB','WINDOWS','MACOS','LINUX')),
    channel        varchar(10) NOT NULL CHECK (channel IN ('PRODUCTION','TEST')),
    version_name   text NOT NULL CHECK (length(btrim(version_name)) > 0 AND version_name = btrim(version_name)),
    build_number   bigint NOT NULL CHECK (build_number > 0),
    revision       bigint NOT NULL DEFAULT 1 CHECK (revision > 0),
    update_url     text NOT NULL CHECK (update_url LIKE 'https://%'),
    message        text NOT NULL CHECK (length(btrim(message)) > 0),
    changed_at     timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by     text NOT NULL CHECK (length(btrim(changed_by)) > 0),
    PRIMARY KEY (platform, channel)
);

CREATE TABLE app_version_history (
    platform       varchar(7) NOT NULL,
    channel        varchar(10) NOT NULL,
    revision       bigint NOT NULL,
    version_name   text NOT NULL,
    build_number   bigint NOT NULL,
    update_url     text NOT NULL,
    message        text NOT NULL,
    changed_at     timestamptz NOT NULL,
    changed_by     text NOT NULL,
    PRIMARY KEY (platform, channel, revision)
);

CREATE FUNCTION ezdoc_record_version() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF (NEW.platform, NEW.channel) IS DISTINCT FROM (OLD.platform, OLD.channel) THEN
            RAISE EXCEPTION 'A chave da publicação não pode ser alterada';
        END IF;
        NEW.revision := OLD.revision + 1;
    ELSE
        NEW.revision := 1;
    END IF;
    NEW.changed_at := clock_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER ezdoc_before_release
BEFORE INSERT OR UPDATE ON app_version_current
FOR EACH ROW EXECUTE FUNCTION ezdoc_record_version();

CREATE FUNCTION ezdoc_audit_version() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO app_version_history
        (platform, channel, revision, version_name, build_number, update_url, message, changed_at, changed_by)
    VALUES
        (NEW.platform, NEW.channel, NEW.revision, NEW.version_name, NEW.build_number,
         NEW.update_url, NEW.message, NEW.changed_at, NEW.changed_by);
    RETURN NEW;
END;
$$;

CREATE TRIGGER ezdoc_after_release
AFTER INSERT OR UPDATE ON app_version_current
FOR EACH ROW EXECUTE FUNCTION ezdoc_audit_version();

COMMIT;

-- Leitura parametrizada de V01. O ambiente determina quais canais são aceitos.
-- SELECT platform, channel, version_name AS "version", build_number AS "build",
--        revision, update_url AS "updateUrl", message, clock_timestamp() AS "serverTime"
-- FROM app_version_current WHERE platform = $1 AND channel = $2;

-- Publicação pelo serviço interno, após autorização e verificação da loja/CDN.
-- A revisão esperada evita sobrescrever uma publicação concorrente.
-- UPDATE app_version_current
-- SET version_name = $3, build_number = $4, update_url = $5, message = $6, changed_by = $7
-- WHERE platform = $1 AND channel = $2 AND revision = $8 RETURNING revision;
-- Exigir exatamente uma linha afetada. Para publicação inicial usar INSERT simples.
-- No rollback, publicar novamente os valores ainda instaláveis com nova revisão.
-- Dar ao usuário de leitura apenas SELECT na tabela corrente.
-- A identidade do publicador vem do servidor. Não expor escrita ao aplicativo.
```

</details>

### 8.2 Tempos compartilhados e relógio oficial

**Arquivo único** · Manter `config/tempos.json` no repositório. É o mesmo arquivo utilizado para gerar uma classe imutável no build Kotlin e para entregar a política à equipe do backend. Não manter cópias editáveis dentro de telas. Em mudança, atribuir novo `policyId`, validar o arquivo, recompilar os três destinos e entregar a mesma revisão com o pacote do serviço. A publicação deve conferir identificador e hash nos dois lados.

**Hora oficial** · O servidor determina o instante, com calendário de **São Paulo, GMT−3**, zona `America/Sao_Paulo`. Gravar instantes absolutos, usar RFC 3339 com deslocamento `-03:00` ou UTC equivalente no transporte e converter a data civil no servidor. Usar o mesmo dia para prazos, ofertas, pauta, e-mails e comprovantes. Não alterar prazos por viagem, ajuste manual do relógio do telefone ou mudança de fuso do navegador. O relógio monotônico local mede intervalos de UX, como os 60 segundos em segundo plano. Ele não decide a validade de um ato.

**Precedência** · Os campos `opensAt`, `dueAt`, `coverageDueAt`, `minutesDueAt` e `expiresAt` são calculados no servidor. Se o arquivo compilado estiver defasado, sinalizar a divergência, reconsultar configuração e usar os instantes oficiais. Sem estado confiável, não fabricar confirmação local. Proposta para alterações em produção: preservar a política de compromissos em andamento e aplicar nova revisão a novos agendamentos. Migração retroativa deve ser explícita e auditada.

```json
{
  "schemaVersion": 1,
  "policyId": "ezdoc-tempos-001",
  "zone": "America/Sao_Paulo",
  "timeSource": "SERVER",
  "attendance": {
    "opensBeforeMinutes": 120,
    "dueBeforeMinutes": 60,
    "individualReminderMinutes": 15,
    "noAttendanceAlertBeforeMinutes": 60,
    "allowLateUntilFinished": true
  },
  "minutes": {
    "dueAfterEndHours": 24,
    "overdueReminderMinutes": 30
  },
  "offers": {
    "windowMinutes": 30,
    "warningCapMinutes": 5,
    "warningFraction": 0.2
  },
  "session": {
    "nativeBackgroundLockSeconds": 60,
    "accessLifetimeMinutes": 15,
    "nativeRefreshMaxDays": 30,
    "restrictedTicketMinutes": 15,
    "recoveryCodeMinutes": 10,
    "recoveryResendSeconds": 60
  },
  "transport": {
    "connectSeconds": 10,
    "responseSeconds": 30,
    "chunkIdleSeconds": 60,
    "maxReadRetries": 2,
    "syncActiveSeconds": 30,
    "verifyUploadSeconds": 3,
    "chatActiveSeconds": 5
  },
  "phase2": {
    "radiusMeters": 300,
    "gpsTimeoutSeconds": 15,
    "gpsMaxAgeSeconds": 60,
    "gpsMaxAccuracyMeters": 100
  }
}
```

Alterar durações somente no arquivo acima. Validar números positivos, abertura anterior ao vencimento, aviso de oferta dentro da janela e fração entre zero e um. Os valores de transporte, prova temporária, precisão de GPS e duração dos tokens são propostas configuráveis. A duração de segundo plano, as janelas e a cadência de presença e ata seguem as decisões de produto.

### 8.3 Linha do tempo e ausência coletiva

Exemplo de audiência presencial ou online marcada para **14h de São Paulo**, com término registrado às **15h20**.

| Horário | Comportamento obrigatório |
| --- | --- |
| Antes das 12h | Exibir horário de abertura. E07 recusa confirmação prematura. |
| 12h | Abrir 120 minutos antes. Disparar primeiro aviso a cada CPF natural ativo que ainda não confirmou. |
| 12h15, 12h30 e 12h45 | Repetir somente para pendentes, de 15 em 15 minutos. |
| 13h exatas | Último instante no prazo. Se o total de pessoas com presença válida for zero, registrar um incidente, avisar internamente e acionar WhatsApp para a operação. |
| Após 13h até o encerramento | Continuar permitindo presença, agora com late=true. Manter lembretes individuais de 15 em 15 minutos enquanto houver pendência. Não repetir o incidente coletivo a cada aviso. |
| A partir das 14h | Um correspondente ou executor com presença própria pode concluir se houver executor apto. Avisar se restarem ausentes. |
| 15h20 | Registrar encerramento efetivo, terminar coleta e iniciar prazo da ata se for audiência. |
| Dia seguinte às 15h20 | Vencimento de 24 horas do término. Confirmar se já há protocolo. Se estiver pendente, iniciar avisos de atraso. |
| Dia seguinte às 15h50, 16h20 e seguintes | Repetir a cada 30 minutos enquanto a ata estiver ausente. O primeiro envio aceito cancela todas as pendências desse compromisso. |

**Responsabilidade do agendador** · Agendar no backend, sem depender do estado do aplicativo. Na verificação de cobertura, obter bloqueio transacional do compromisso e da revisão de horário. Levar em conta confirmações aceitas até o instante limite, inclusive. Aplicar o mesmo ordenamento de gravação para a confirmação e o verificador. Se o job atrasar, reconstruir o estado no prazo, registrar o atraso e informar eventual regularização posterior. Uma confirmação no prazo de qualquer vinculado evita o alerta coletivo, inclusive a de um correspondente que não executa. As outras pessoas continuam devendo presença.

**Uma ocorrência** · O app ativo pode solicitar a conferência E11 com a revisão vigente. O agendador interno e E11 usam a mesma regra e a mesma chave única `(eventId, scheduleRevision, NO_CHECKIN_DEADLINE)`. O horário informado pelo cliente jamais dispara o incidente. Em uma transação criar o registro interno e agendar as duas entregas, sistema da empresa e WhatsApp da operação. O disparo é iniciado no mesmo ciclo, sem esperar a entrega de um canal para iniciar o outro. A entrega externa pode atrasar. Registrar o ID do provedor, deduplicar, retentar falhas transitórias e encaminhar falha definitiva para verificação humana. Se o app estiver fechado, o job executa a mesma verificação.

Exemplo de evento de integração interna. Não é uma rota de administração acessível pelo app.

```json
{
  "type": "NO_CHECKIN_DEADLINE",
  "incidentId": "58ad672b-247b-449f-83df-c7d0f9013d3a",
  "eventId": "4bdb0752-6af2-5155-9fe5-ef564dd4a5f9",
  "scheduleRevision": 3,
  "startsAt": "2027-02-16T14:00:00-03:00",
  "dueAt": "2027-02-16T13:00:00-03:00",
  "confirmedCount": 0,
  "channels": ["INTERNAL", "WHATSAPP_OPERATIONS"]
}
```

**Substituição e reprogramação** · A EZ-Doc decide a substituição no sistema interno. Revogar permissões de retirados, preservar a trilha histórica, alertar os incluídos imediatamente e não transferir check-in de uma pessoa a outra. Corrigir o horário ou a modalidade incrementa a revisão de agenda, cancela avisos antigos e recalcula os novos. A proposta para um reagendamento após presença é exigir decisão explícita do sistema interno sobre manter ou recolher nova confirmação. Um vínculo criado após o limite recebe oportunidade de confirmação tardia até o término, com a origem da substituição auditada. Ausência de executor apto gera evento distinto, mesmo quando já houve alguma confirmação.

**Correção de término** · O sistema interno pode corrigir o instante com autor, motivo, valor antigo, novo e revisão. Recalcular o vencimento como término corrigido + 24 h. Cancelar jobs obsoletos. Se o novo prazo estiver vencido, gerar uma única ocorrência corrente e agendar a próxima. Se a ata já existe, manter o protocolo e não reabrir a pendência. Publicar invalidação por V03 e avisar os vinculados afetados.

### 8.4 Invariantes de dados e concorrência

| Agregado | Regra que a equipe do servidor deve garantir |
| --- | --- |
| Pessoa e contato | Um CPF normalizado por conta. Relação privada única por dono e contato. OAB é habilitação cadastral. Papéis ficam no vínculo do compromisso. |
| Equipe coletiva | Um correspondente, pelo menos um advogado e um preposto, todos distintos. Em cada função de execução escolher um executor ativo, preservando os demais vínculos. Aprovação e OAB para advogados. |
| Atuação individual | Mesmo CPF correspondente e advogado, sem qualquer outro participante, com OAB e um único check-in. Correspondente nunca é preposto na mesma audiência. |
| Exceções herdadas | Para diligência em equipe, ao menos um acompanhante, sem ata. A EZ-Doc pode ser responsável institucional sem presença física da entidade. Confirmar essas exceções em homologação. |
| Presença | Unicidade por compromisso e pessoa, independente de função ou aparelho. Guardar vínculo e revisão históricos. Em eventual reconfirmação por reprogramação, manter somente uma confirmação válida por pessoa para a revisão vigente. |
| Oferta | Pode ser disparada para um ou mais correspondentes elegíveis ao mesmo tempo (regra R-14 em `EZDOC_REGRAS_PROJETO.md`). Janela de aceite em aberto com aviso final quando restar o menor entre 5 min e 20% da janela; aceite somente com agora anterior a `expiresAt`. Se ninguém da lista aceitar dentro do tempo hábil (lista de um ou mais correspondentes), a oferta é encaminhada para outros correspondentes (próximas pessoas, uma ou mais). Oferta para **mais de um** ao mesmo tempo: quem recusar não recebe mais aquela oferta; oferta para **um**: recusa ou expiração do tempo manda para os próximos correspondentes. Alterar equipe, convite, compromisso e notificações atomicamente. |
| Ata | Restrição única no ID da audiência. Confirmar titularidade do arquivo, situação READY e vínculo. Vencedor cria protocolo e cancela avisos. Em conflito, retornar 409 com MINUTES_ALREADY_SENT e permitir E09 à pessoa autorizada. |
| Arquivos | Reserva separada do documento definitivo. Escopo pelo autor, finalidade e alvo. Não armazenar extensão como única prova de conteúdo. Não entregar URL pública permanente. |
| Financeiro | Autorizar por favorecido. Valores sempre originados no servidor. Uma solicitação por usuário, finalidade, data e pagamento quando aplicável. Falha de entrega permite retentativa controlada do protocolo existente. |
| Notificações | Chave de deduplicação por fato, revisão, destinatário, canal e janela. Antes de enviar, rever a condição para não avisar quem já resolveu a pendência. |
| Auditoria | Registrar quem, qual operação, objeto, instante de servidor, revisão, resultado e ID de correlação. Não copiar credencial, documento integral ou coordenadas para logs. |

**Mudanças do sistema interno** · Receber revisão de cadastro, suspensão, alteração de orientação, horário, equipe ou endereço, cancelamento e correção de término por sincronização. A edição de uma audiência em equipe pelo usuário é permitida ao correspondente até o início previsto, inclusive, enquanto não concluída. A operação interna pode corrigir depois. Um alerta de acesso perdido interrompe a tela e o rascunho daquele registro mesmo com modal aberto. Em alterações sem revogação, preservar dados em edição e exigir revisão antes de gravar.

<a id="execucao"></a>
## 9. Integração, testes e liberação

Estas tarefas começam depois do fechamento dos contratos da fase correspondente. O histórico da tarefa T registra o aceite da interface local. O histórico de INT-T registra o comportamento com o sistema oficial. Não duplicar a View ao fazer a troca das fontes de dados.

| Identificador | Responsabilidade | Evidência para marcar |
| --- | --- | --- |
| T e UI | Interface já aprovada nas seções 1 a 3 | Build local, roteiro e capturas |
| REST-F1 e REST-F2 | Desenho das rotas da fase | Ações e telas rastreáveis |
| B05 e CON-F2 | Revisão conjunta dos contratos | Formatos, permissões e exemplos aceitos |
| B de integração | Infraestrutura e serviços | Componente testado na revisão contratada |
| API | Operação compartilhada pelas telas | Um pedido válido, resposta esperada, caso negativo e teste de consumo |
| INT-T | Ligar uma ficha do app à implementação real | Repetir o roteiro local com a mesma interface e dados de homologação |
| Q | Regressão e liberação | Resultado por plataforma e canal, com evidências anonimizadas |

### 9.1 Base de integração da F1

A equipe Kotlin cria as implementações remotas. A equipe da EZ-Doc implementa o backend. Depois de B05, as duas frentes podem trabalhar em paralelo. B16 cobre a estrutura e a desserialização dos adaptadores. A comprovação de cada operação contra o serviço real fica nas tarefas API. Configurar a publicação em B29 não autoriza distribuir antes de Q15.

<a id="B07"></a>

- [ ] **B07** · F1 · Build · Injetar URLROOT, plataforma, canal, versão pública e build. Isolar segredos. **Aceite** · Pipeline impede host de teste em produção e build vazio. **Depende de** · B01, B05.

<a id="B15"></a>

- [ ] **B15** · F1 · Rede · Configurar cliente HTTP, formatos, serialização, erros, timeout e autenticação por escopo. **Aceite** · Requisições controladas validam cabeçalhos, falha, repetição e logs sem segredos. **Depende de** · B05, B07.

<a id="B16"></a>

- [ ] **B16** · F1 · Rede · Criar DTO, mapper e repositório por operação, com testes de contrato por módulo. **Aceite** · Cada operação da F1 tem teste que desserializa sucesso e falha. Usar as tarefas API específicas. **Depende de** · B15, B05.

<a id="B17"></a>

- [ ] **B17** · F1 · Servidor · Disponibilizar registro de publicação, histórico, consulta inicial e barreira em todas as rotas protegidas. **Aceite** · Versão divergente impede efeitos sem revogar sessão. Falha de política bloqueia o acesso. **Depende de** · B05, B06, B07.

<a id="B18"></a>

- [ ] **B18** · F1 · Segurança · Implementar cofre nativo, autenticação local e proteção de recentes. **Aceite** · O app não acessa segredo sem prova, nem expõe conteúdo na tela de recentes. **Depende de** · B02, B03, B12, B05.

<a id="B19"></a>

- [ ] **B19** · F1 · Segurança · Integrar cookie seguro, CSRF, sincronização entre abas e saída Web. **Aceite** · F5 conserva sessão válida e a revogação afeta todas as abas da mesma sessão. **Depende de** · B04, B15, B05.

<a id="B21"></a>

- [ ] **B21** · F1 · Arquivos · Implementar leitura incremental, temporários protegidos, hash, offset e restauração após interrupção. **Aceite** · Enviar arquivo acima de 15 MB, interromper, retomar e confirmar integridade no servidor. **Depende de** · B15, B20, B05.

<a id="B22"></a>

- [ ] **B22** · F1 · Servidor · Garantir identidade por CPF, autorização por objeto e revogação por sessão. **Aceite** · Testes com duas contas impedem leitura cruzada, inclusive em arquivos, pessoas e pagamentos. **Depende de** · B05.

<a id="B23"></a>

- [ ] **B23** · F1 · Servidor · Implementar alterações de equipe, relatório de presença, aceite e protocolo da ata em transações. **Aceite** · Corridas de duas sessões elegem somente um aceite e uma ata. Participação revogada interrompe acesso. **Depende de** · B22, B05.

<a id="B24"></a>

- [ ] **B24** · F1 · Servidor · Entregar o arquivo de tempos e o hash de B06 à equipe do backend. Agendar abertura, lembretes, alertas de ausência, vencimento de ata e expiração de oferta. **Aceite** · Com todos os clientes fechados e relógio de teste, os horários e a deduplicação são respeitados. **Depende de** · B06, B23, B05.

<a id="B25"></a>

- [ ] **B25** · F1 · Servidor · Integrar aviso interno e WhatsApp da operação, com fila, chave de negócio e reentrega controlada. **Aceite** · Job e requisições simultâneas produzem um incidente e entregas rastreáveis por canal. **Depende de** · B24, B05.

<a id="B26"></a>

- [ ] **B26** · F1 · Notificações · Registrar FCM, APNs e Web Push, preferências, central e destinos autorizados. **Aceite** · Cada ambiente de homologação recebe aviso permitido com app fechado ou mostra a central em caso de recusa. **Depende de** · B20, B22, B05.

<a id="B27"></a>

- [ ] **B27** · F1 · Sincronização · Conectar V03, expiração de cursor e notificações às invalidações da Shell. **Aceite** · Uma retirada de equipe interrompe o detalhe durante a edição sem perder dados alheios. **Depende de** · B12, B15, B22, B05.

<a id="B28"></a>

- [ ] **B28** · F1 · Qualidade · Integrar testes unitários, contratos, acessibilidade e capturas comparativas ao pipeline. **Aceite** · Uma quebra de contrato ou de recurso visual impede promoção automática. **Depende de** · B05, B10, B14, B16.

<a id="B32"></a>

- [ ] **B32** · F1 · Web Wasm · Gerar distribuição de produção pelo Gradle, verificar módulo .wasm e publicar o conjunto completo por revisão no ambiente de homologação. **Aceite** · Servidor retorna application/wasm. Captura comprova execução Wasm e V01 como primeira chamada funcional. **Depende de** · B04, B07, B13, B05.

<a id="B33"></a>

- [ ] **B33** · F1 · Web Wasm · Testar cache frio, cache antigo, falha de carregamento, F5 em rota interna, atualização de build e Web Push. **Aceite** · Sem mistura de revisões. Versão antiga permanece bloqueada. Após atualização W01 recupera a sessão e o vínculo é revalidado. **Depende de** · B32, B19, B26, B05.

<a id="B29"></a>

- [ ] **B29** · F1 · Publicação · Configurar distribuição por ambiente, ativos Web por hash e política de compatibilidade. **Aceite** · Plano de atualização, restauração e revisão registrados para cada plataforma. **Depende de** · B17, B28, B33, B05.

### 9.2 Operações da F1

Para cada operação implementar DTO, adaptador, mapeamento e teste de consumo no app. No servidor, implementar a autorização por objeto e os efeitos previstos. Conferir respostas de erro e repetição. O ID da operação remete à assinatura na seção 5.

#### Shell e sessão

<a id="API-V01"></a>

- [ ] **API-V01** · [V01](#V01) · Obter a versão ativa antes de qualquer ação. Sem cache. Política ausente, inválida ou indisponível bloqueia com repetição. Sem redirecionamento automático. O servidor usa configuração de ambiente para separar produção e testes. Falhas a cobrir · 503 VERSION_UNAVAILABLE. **Depende de** · B05, B15.

<a id="API-V02"></a>

- [ ] **API-V02** · [V02](#V02) · Carregar parâmetros e canais pós-login. Preservar flags da fase contratada. Revalidar após retorno e mudança de parâmetros. **Depende de** · B05, B15.

<a id="API-V03"></a>

- [ ] **API-V03** · [V03](#V03) · Consultar alterações autorizadas desde o cursor. Sem cursor, obter base antes das leituras iniciais. Consultar no retorno e após push. Cursor isolado por usuário. Falhas a cobrir · 410 CURSOR_EXPIRED. **Depende de** · B05, B15.

<a id="API-A01"></a>

- [ ] **API-A01** · [A01](#A01) · Entrar com CPF e senha. Resposta genérica para credenciais inválidas. Sucesso de transporte não implica liberação da Shell. Na Web, apenas AUTHORIZED instala cookie HttpOnly e devolve WebSession. Falhas a cobrir · 401 INVALID_CREDENTIALS (sempre genérico — CPF inexistente, senha errada ou bloqueio por tentativas; o login nunca responde 429). **Depende de** · B05, B15.

<a id="API-A02"></a>

- [ ] **API-A02** · [A02](#A02) · Rotacionar os tokens de uma sessão. Renovação em fila única. A mesma tentativa repetida com chave original não deve rodar duas rotações. Segredo de renovação no corpo, sem Authorization. Falhas a cobrir · 401 REFRESH_INVALID · 401 REPLAY · 403 SUSPENDED. **Depende de** · B05, B15.

<a id="API-A03"></a>

- [ ] **API-A03** · [A03](#A03) · Substituir senha inicial e obter sessão. Exigir permissão FIRST_ACCESS e conta ainda aprovada. Consumir ticket. Na Web, emitir cookie de sessão e devolver WebSession. Falhas a cobrir · 410 TICKET_EXPIRED · 422 WEAK_PASSWORD. **Depende de** · B05, B15.

<a id="API-A04"></a>

- [ ] **API-A04** · [A04](#A04) · Solicitar ou reenviar código. Reenvio explícito cria outro desafio e invalida o anterior. Falhas a cobrir · — resposta 202 neutra sempre (CPF inexistente, conta não aprovada, falha de envio, reenvio em espera ou bloqueio temporário); nunca 429. **Depende de** · B05, B15.

<a id="API-A05"></a>

- [ ] **API-A05** · [A05](#A05) · Validar o código.  Falhas a cobrir · 422 WRONG_CODE · 410 EXPIRED_CODE (bloqueio temporário responde 422 WRONG_CODE, nunca 429). **Depende de** · B05, B15.

<a id="API-A06"></a>

- [ ] **API-A06** · [A06](#A06) · Trocar senha e revogar sessões anteriores. Voltar ao login, inclusive após redefinição bem-sucedida. Falhas a cobrir · 410 RESET_EXPIRED · 422 WEAK_PASSWORD. **Depende de** · B05, B15.

<a id="API-A07"></a>

- [ ] **API-A07** · [A07](#A07) · Sair da instalação ou sessão atual do navegador. Revogar família de renovação e vínculo de push nesta sessão. Descartar credenciais e dados privados locais. Na Web remover o cookie e sinalizar saída às outras abas da mesma sessão. **Depende de** · B05, B15.

<a id="API-A08"></a>

- [ ] **API-A08** · [A08](#A08) · Listar acessos do próprio CPF. **Depende de** · B05, B15.

<a id="API-A09"></a>

- [ ] **API-A09** · [A09](#A09) · Revogar outra sessão do mesmo CPF. Para a atual usar A07. Falhas a cobrir · 409 CURRENT_SESSION · 404 SESSION_UNKNOWN. **Depende de** · B05, B15.

<a id="API-W01"></a>

- [ ] **API-W01** · [W01](#W01) · Restaurar a sessão Web em recarga ou nova aba. Somente após V01. Cookie de sessão da mesma origem, sem renovar credenciais inválidas. Não aceitar token em URL. Falhas a cobrir · 401 NO_WEB_SESSION. **Depende de** · B05, B15.

<a id="API-W02"></a>

- [ ] **API-W02** · [W02](#W02) · Renovar sessão Web ainda válida. Exigir cookie e X-CSRF-Token. Coordenar abas. Em renovação concorrente, consultar W01 antes de solicitar credenciais. Falhas a cobrir · 401 NO_WEB_SESSION · 403 INVALID_CSRF. **Depende de** · B05, B15.

#### Conta e contatos

<a id="API-P01"></a>

- [ ] **API-P01** · [P01](#P01) · Perfil, identificação mascarada e acesso à navegação. **Depende de** · B05, B15.

<a id="API-P02"></a>

- [ ] **API-P02** · [P02](#P02) · Ficha pessoal ou contato acessível. O ETag desta ficha representa o vínculo. A revisão da exigência é independente. Falhas a cobrir · 404 PERSON_UNAVAILABLE. **Depende de** · B05, B15.

<a id="API-P03"></a>

- [ ] **API-P03** · [P03](#P03) · Pesquisar apenas nos próprios contatos. Busca por nome ou CPF em corpo para evitar CPF na URL. Pendências primeiro, depois nome e ID. Em T14 adquirir páginas de aprovados e combinar com integrantes atuais de E05. Falhas a cobrir · 422 INVALID_FILTER. **Depende de** · B05, B15.

<a id="API-P04"></a>

- [ ] **API-P04** · [P04](#P04) · Consultar CPF completo e válido. Restringir, limitar, auditar e mascarar. Não listar pessoas fora da agenda privada. Falhas a cobrir · 422 INVALID_CPF · 429 LOOKUP_RATE. **Depende de** · B05, B15.

<a id="API-P05"></a>

- [ ] **API-P05** · [P05](#P05) · Vincular cadastro existente. Sem permissão para sobrescrever o cadastro. Vínculo único. Falhas a cobrir · 409 CONTACT_CHANGED · 410 LOOKUP_EXPIRED. **Depende de** · B05, B15.

<a id="API-P06"></a>

- [ ] **API-P06** · [P06](#P06) · Criar pessoa e vínculo em análise. Transação única. Em disputa repetir a consulta e pedir confirmação para vincular. Falhas a cobrir · 409 CPF_EXISTS · 410 LOOKUP_EXPIRED · 422 INVALID_PERSON. **Depende de** · B05, B15.

<a id="API-P07"></a>

- [ ] **API-P07** · [P07](#P07) · Remover somente vínculo privado. Nunca excluir conta, histórico ou compromissos. Notificar o contato. If-Match usa person.revision de P02 para o vínculo. Falhas a cobrir · 409 LINK_CHANGED. **Depende de** · B05, B15.

<a id="API-P08"></a>

- [ ] **API-P08** · [P08](#P08) · Responder exigência do cadastro. Revisão restrita só no pedido autorizado. Consumir uploads e encerrar a autorização temporária. If-Match usa request.revision de A01 ou P02. Ticket FIRST_ACCESS proibido. Falhas a cobrir · 409 REQUEST_CLOSED · 422 EVIDENCE_REQUIRED. **Depende de** · B05, B15.

#### Aparência, alertas e dispositivos

<a id="API-P09"></a>

- [ ] **API-P09** · [P09](#P09) · Buscar preferência desta instalação. Sem preferência responder 204. Prevalece a escolha local explícita mais recente do pré-login. Validar instalação ativa. **Depende de** · B05, B15.

<a id="API-P10"></a>

- [ ] **API-P10** · [P10](#P10) · Gravar escolha explícita do tema. Não transmitir paleta, só o modo. Conferir a instalação associada à sessão. **Depende de** · B05, B15.

<a id="API-N01"></a>

- [ ] **API-N01** · [N01](#N01) · Listar avisos e contador de não lidos. Ordenar por criação decrescente, depois ID. Com noticeId, localizar somente o aviso próprio, sem cursor. Se inacessível, coleção vazia. **Depende de** · B05, B15.

<a id="API-N02"></a>

- [ ] **API-N02** · [N02](#N02) · Marcar um aviso próprio como lido.  Falhas a cobrir · 404 NOTICE_UNKNOWN. **Depende de** · B05, B15.

<a id="API-N03"></a>

- [ ] **API-N03** · [N03](#N03) · Marcar o conjunto já recebido. **Depende de** · B05, B15.

<a id="API-N04"></a>

- [ ] **API-N04** · [N04](#N04) · Obter preferências por assunto. Identificar a instalação pela sessão. A configuração efetiva combina inscrição, permissão do sistema e preferências. **Depende de** · B05, B15.

<a id="API-N05"></a>

- [ ] **API-N05** · [N05](#N05) · Salvar preferências por assunto. **Depende de** · B05, B15.

<a id="API-N06"></a>

- [ ] **API-N06** · [N06](#N06) · Registrar ou atualizar o canal autorizado. Comparar ID da URL, corpo e instalação autenticada. Desvincular associação anterior desse destino. Falhas a cobrir · 422 INVALID_SUBSCRIPTION. **Depende de** · B05, B15.

<a id="API-N07"></a>

- [ ] **API-N07** · [N07](#N07) · Desativar entregas nesta instalação. A central segue disponível e a permissão do sistema é independente. **Depende de** · B05, B15.

#### Pauta, equipe, presença e ata

<a id="API-E01"></a>

- [ ] **API-E01** · [E01](#E01) · Resumo pessoal e atalhos. Somente dados pessoais permitidos. receivableCents soma todos os saldos próprios em aberto. **Depende de** · B05, B15.

<a id="API-E02"></a>

- [ ] **API-E02** · [E02](#E02) · Marcadores e próximas datas. **Depende de** · B05, B15.

<a id="API-E03"></a>

- [ ] **API-E03** · [E03](#E03) · Lista da pauta e filtro de pendências. Datas inclusivas. Ordenar por início e ID. Filtrar somente vínculos ativos ou histórico autorizado. Em MINUTES_DUE sem período, buscar todas as pendências por vencimento. from e to formam um par obrigatório para os demais filtros. Falhas a cobrir · 422 INVALID_RANGE. **Depende de** · B05, B15.

<a id="API-E04"></a>

- [ ] **API-E04** · [E04](#E04) · Detalhes e ações autorizadas.  Falhas a cobrir · 404 EVENT_UNAVAILABLE. **Depende de** · B05, B15.

<a id="API-E05"></a>

- [ ] **API-E05** · [E05](#E05) · Equipe, presença e histórico permitido. Restrito ao correspondente autorizado. Exibir presença por CPF sem coordenadas ou justificativa de terceiros. Falhas a cobrir · 403 TEAM_PRIVATE. **Depende de** · B05, B15.

<a id="API-E06"></a>

- [ ] **API-E06** · [E06](#E06) · Substituir a composição inteira. Somente correspondente enquanto editável. Rever a equipe anterior, auditar, recalcular permissões, invalidar acessos e notificar em uma transação. If-Match usa Team.revision de E05. Falhas a cobrir · 409 TEAM_LOCKED · 422 INVALID_TEAM. **Depende de** · B05, B15.

<a id="API-E07"></a>

- [ ] **API-E07** · [E07](#E07) · Registrar a própria presença sem GPS. Validação temporal e de vínculo na gravação. Se já existe, responder 200 com o mesmo registro. Nunca marcar entrada pelo link da sala. Presencial com F2 ativa exige G02 e rejeita E07 com 409 GPS_REQUIRED. Falhas a cobrir · 409 CHECK_NOT_OPEN · 409 CHECK_CLOSED · 403 LINK_REVOKED. **Depende de** · B05, B15.

<a id="API-E08"></a>

- [ ] **API-E08** · [E08](#E08) · Registrar término efetivo. Congelar presenças, gravar endedAt no servidor e calcular minutesDueAt apenas para audiência. If-Match usa summary.revision de E04. hasMissing informa se é necessário confirmar ausências sem expor a equipe. Falhas a cobrir · 409 MISSING_PENDING · 409 NOT_STARTED · 403 FINISH_DENIED. **Depende de** · B05, B15.

<a id="API-E09"></a>

- [ ] **API-E09** · [E09](#E09) · Consultar estado e protocolo da ata. **Depende de** · B05, B15.

<a id="API-E10"></a>

- [ ] **API-E10** · [E10](#E10) · Protocolar a primeira ata válida. Qualquer vinculado. Em disputa buscar E09. Um protocolo, um arquivo e cancelamento dos avisos para todos. Falhas a cobrir · 409 MINUTES_ALREADY_SENT · 409 EVENT_NOT_FINISHED · 422 INVALID_UPLOAD. **Depende de** · B05, B15.

<a id="API-E11"></a>

- [ ] **API-E11** · [E11](#E11) · Solicitar conferência de ausência coletiva. Um sinal do cliente ativo complementa o agendador do servidor. Se não houver confirmações, registrar incidente, notificação interna e evento para WhatsApp na mesma transação. Um incidente por agendamento. Falhas a cobrir · 409 TOO_EARLY · 409 SCHEDULE_CHANGED · 403 LINK_REVOKED. **Depende de** · B05, B15.

#### Ofertas

<a id="API-O01"></a>

- [ ] **API-O01** · [O01](#O01) · Convites ativos em ordem de expiração. **Depende de** · B05, B15.

<a id="API-O02"></a>

- [ ] **API-O02** · [O02](#O02) · Termos, validade e situação da oferta. A revisão do convite é a base para O04 e O05. Falhas a cobrir · 404 OFFER_UNAVAILABLE. **Depende de** · B05, B15.

<a id="API-O03"></a>

- [ ] **API-O03** · [O03](#O03) · Histórico pessoal de ofertas. Omitir status para Todas. Ordenar por recebimento decrescente. **Depende de** · B05, B15.

<a id="API-O04"></a>

- [ ] **API-O04** · [O04](#O04) · Aceitar e vincular a equipe. Comparar agora < expiresAt, dono atual da vez e equipe em uma transação. Gerar evento de atualização para a pauta. Falhas a cobrir · 410 OFFER_EXPIRED · 409 ALREADY_ASSIGNED · 422 INVALID_TEAM. **Depende de** · B05, B15.

<a id="API-O05"></a>

- [ ] **API-O05** · [O05](#O05) · Recusar e liberar a vez seguinte.  Falhas a cobrir · 410 OFFER_EXPIRED · 409 OFFER_DECIDED. **Depende de** · B05, B15.

> **Regras de distribuição/aceite/recusa/expiração das ofertas:** ver **R-14** em `documentacao/EZDOC_REGRAS_PROJETO.md` (oferta para um ou mais correspondentes ao mesmo tempo; rotação para os próximos; quem recusa numa oferta multi-destinatário não recebe mais aquela oferta).

#### Financeiro

<a id="API-F01"></a>

- [ ] **API-F01** · [F01](#F01) · Extrato pessoal. Totais do período antes da filtragem. Ordenar por data de referência decrescente. Falhas a cobrir · 403 FINANCE_DENIED. **Depende de** · B05, B15.

<a id="API-F02"></a>

- [ ] **API-F02** · [F02](#F02) · Lançamento e dados para impressão. Impressão local apenas quando pago e com receiptAvailable. Falhas a cobrir · 404 PAYMENT_UNAVAILABLE. **Depende de** · B05, B15.

<a id="API-F03"></a>

- [ ] **API-F03** · [F03](#F03) · Dias com movimentação do favorecido. **Depende de** · B05, B15.

<a id="API-F04"></a>

- [ ] **API-F04** · [F04](#F04) · Prévia do resumo ou do comprovante. Consulta sem disparar e-mail. Falhas a cobrir · 422 NO_EMAIL · 409 UNPAID · 404 NO_ENTRIES. **Depende de** · B05, B15.

<a id="API-F05"></a>

- [ ] **API-F05** · [F05](#F05) · Enfileirar envio ao endereço cadastrado. Usar revisão da prévia. A unicidade de negócio independe da chave de repetição. Atualizar F06 se já solicitado. Falhas a cobrir · 409 MAIL_EXISTS · 409 UNPAID. **Depende de** · B05, B15.

<a id="API-F06"></a>

- [ ] **API-F06** · [F06](#F06) · Fila e histórico de solicitações próprias. **Depende de** · B05, B15.

<a id="API-F07"></a>

- [ ] **API-F07** · [F07](#F07) · Protocolo e estado do envio.  Falhas a cobrir · 404 MAIL_UNAVAILABLE. **Depende de** · B05, B15.

#### Arquivos

<a id="API-U00"></a>

- [ ] **API-U00** · [U00](#U00) · Consultar os formatos e a seleção permitidos para este envio. Somente o dono autorizado ou o ticket SUPPLEMENT para aquele pedido. CHAT exige F2. A finalidade pode restringir a lista geral. Falhas a cobrir · 403 TARGET_DENIED. **Depende de** · B05, B15.

<a id="API-U01"></a>

- [ ] **API-U01** · [U01](#U01) · Reservar upload por finalidade. Aceitar o catálogo Office, PDF e imagens segundo U00. Sem teto do app. Em tipo recusado, recarregar a política. Ticket restrito somente SUPPLEMENT para o pedido autorizado. Falhas a cobrir · 413 FILE_TOO_LARGE · 415 TYPE_DENIED · 403 TARGET_DENIED. **Depende de** · B05, B15.

<a id="API-U02"></a>

- [ ] **API-U02** · [U02](#U02) · Enviar um bloco a partir do byte indicado. offset em bytes desde zero. X-Chunk-SHA256 do bloco. Repetir o mesmo intervalo com o mesmo hash não duplica bytes. Retomar consultando U03. Escopo restrito apenas SUPPLEMENT no próprio pedido. Falhas a cobrir · 409 OFFSET_MISMATCH · 410 UPLOAD_EXPIRED · 422 BAD_DIGEST. **Depende de** · B05, B15.

<a id="API-U03"></a>

- [ ] **API-U03** · [U03](#U03) · Consultar progresso ou análise.  Escopo restrito apenas SUPPLEMENT no próprio pedido. Falhas a cobrir · 410 UPLOAD_EXPIRED. **Depende de** · B05, B15.

<a id="API-U04"></a>

- [ ] **API-U04** · [U04](#U04) · Finalizar bytes e iniciar verificação. Consultar U03 até READY ou REJECTED. O protocolo de negócio ainda não existe. Escopo restrito apenas SUPPLEMENT no próprio pedido. Falhas a cobrir · 409 INCOMPLETE · 422 BAD_DIGEST · 415 TYPE_DENIED. **Depende de** · B05, B15.

<a id="API-U05"></a>

- [ ] **API-U05** · [U05](#U05) · Cancelar temporário do solicitante. Nunca desvincular documento definitivo. Limpar temporários órfãos por expiração. Escopo restrito apenas SUPPLEMENT no próprio pedido. Falhas a cobrir · 409 ALREADY_LINKED. **Depende de** · B05, B15.

<a id="API-U06"></a>

- [ ] **API-U06** · [U06](#U06) · Baixar arquivo após nova verificação de acesso. Fluxo binário, Content-Disposition com nome seguro. Verificar o vínculo atual com o registro pai em cada acesso. Falhas a cobrir · 404 FILE_UNAVAILABLE · 403 FILE_DENIED. **Depende de** · B05, B15.

### 9.3 Integração por tela da F1

Cada ID INT-T usa a tela já aprovada, B16 e as tarefas API indicadas em **Operações**. Quando a mesma rota serve a várias fichas, integrar o adaptador uma só vez e testar a apresentação em cada contexto.

<a id="INT-T01"></a>

- [ ] **INT-T01** · [T01](#T01) · Inicialização e validação da versão. **Operações** · [V01](#V01) · [W01](#W01). Impedir tráfego automático de SDKs e restauração de sessão até concluir a verificação. Na Web seguir para W01 depois da igualdade. **Aceite integrado** · Com sessão válida e aviso recebido, a captura de rede mostra V01 primeiro. Nenhum dado, biometria ou conteúdo do destino aparece durante a espera. **Depende de** · B16, B17, B32 e tarefas API das operações acima.

<a id="INT-T02"></a>

- [ ] **INT-T02** · [T02](#T02) · Atualização obrigatória ou validação indisponível. **Operações** · [V01](#V01). **Aceite integrado** · Testar versão anterior, posterior, build distinto, política inválida, tempo esgotado e retorno com versão correta. A divergência não chama logout nem apaga a credencial de renovação. **Depende de** · B16, B17 e tarefas API das operações acima.

<a id="INT-T03"></a>

- [ ] **INT-T03** · [T03](#T03) · Desbloqueio nativo e renovação. **Operações** · [A02](#A02) · [A01](#A01). **Aceite integrado** · Dois pedidos simultâneos de renovação causam no máximo um diálogo e uma rotação. Cancelar não revela a pauta. Sem PIN e sem biometria, a senha do aplicativo continua disponível. **Depende de** · B16, B18 e tarefas API das operações acima.

<a id="INT-T04"></a>

- [ ] **INT-T04** · [T04](#T04) · Entrar com CPF e senha. **Operações** · [A01](#A01) · [V02](#V02) · [V03](#V03) · [P01](#P01) · [P09](#P09) · [P10](#P10) · [N06](#N06). Respeitar o intervalo de repetição. FIRST_ACCESS leva a T05 e as demais restrições a T08. Com AUTHORIZED, obter configuração, sincronização e perfil antes de retomar o destino. **Aceite integrado** · CPF inválido não trafega. Credencial válida de conta pendente não dispara leitura da pauta. O topo exibe nome e iniciais sem papel global. **Depende de** · B16, B18, B19, B26 e tarefas API das operações acima.

<a id="INT-T05"></a>

- [ ] **INT-T05** · [T05](#T05) · Primeiro acesso. **Operações** · [A03](#A03). **Aceite integrado** · Nos erros de confirmação ou ticket vencido, nenhuma tela interna é liberada. Após troca bem-sucedida, a senha anterior deixa de funcionar. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T06"></a>

- [ ] **INT-T06** · [T06](#T06) · Recuperar acesso. **Operações** · [A04](#A04). Guardar o desafio somente em memória e usar a resposta neutra. **Aceite integrado** · Não revelar CPF cadastrado, destino ou situação da conta. Duplo clique não envia dois códigos. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T07"></a>

- [ ] **INT-T07** · [T07](#T07) · Validar código e redefinir senha. **Operações** · [A04](#A04) · [A05](#A05) · [A06](#A06). Calcular a expiração pela hora oficial e substituir o desafio em cada reenvio. **Aceite integrado** · Código anterior e prova consumida não funcionam. O usuário faz login com a nova senha sem receber acesso automático. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T08"></a>

- [ ] **INT-T08** · [T08](#T08) · Situação cadastral e acesso restrito. **Operações** · [A01](#A01) · [P08](#P08). Limitar o contexto ao pedido autorizado. Ao enviar, eliminar a credencial restrita. **Aceite integrado** · Uma tentativa direta de abrir financeiro ou qualquer audiência com o ticket de complemento é recusada no servidor e na Shell. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T09"></a>

- [ ] **INT-T09** · [T09](#T09) · Navegação da Shell e avisos globais. **Operações** · [V01](#V01) · [V02](#V02) · [V03](#V03) · [P01](#P01) · [N01](#N01) · [W01](#W01) · [W02](#W02). **Aceite integrado** · O mesmo destino aberto por menu, notificação e histórico obedece às mesmas proteções. Redimensionar não recria a Shell nem duplica requisições. **Depende de** · B16, B19, B27 e tarefas API das operações acima.

<a id="INT-T10"></a>

- [ ] **INT-T10** · [T10](#T10) · Início. **Operações** · [E01](#E01) · [E02](#E02) · [N01](#N01) · [E03](#E03). **Aceite integrado** · Um usuário sem acesso financeiro não recebe valores privados. Um evento encerrado não oferece nova presença. Não há atalho para chat na F1. **Depende de** · B16, B27 e tarefas API das operações acima.

<a id="INT-T11"></a>

- [ ] **INT-T11** · [T11](#T11) · Minha pauta e calendário. **Operações** · [E02](#E02) · [E03](#E03). **Aceite integrado** · Alterar mês, voltar a Hoje e abrir compromissos com papéis diferentes não muda o perfil. Data sem compromissos exibe vazio, não erro. **Depende de** · B16, B27 e tarefas API das operações acima.

<a id="INT-T12"></a>

- [ ] **INT-T12** · [T12](#T12) · Detalhes do compromisso. **Operações** · [E04](#E04) · [E05](#E05). **Aceite integrado** · Abrir a sala nunca marca presença. Um link antigo de pessoa substituída volta à pauta sem revelar o conteúdo. **Depende de** · B16, B22, B27 e tarefas API das operações acima.

<a id="INT-T13"></a>

- [ ] **INT-T13** · [T13](#T13) · Presenças e equipe vinculada. **Operações** · [E04](#E04) · [E05](#E05). **Aceite integrado** · Um CPF em atuação individual soma uma pessoa. A entidade institucional não gera presença pessoal. Participante comum não recebe o painel. **Depende de** · B16, B23 e tarefas API das operações acima.

<a id="INT-T14"></a>

- [ ] **INT-T14** · [T14](#T14) · Montar ou alterar equipe. **Operações** · [E05](#E05) · [P03](#P03) · [O02](#O02). Separar rascunhos por ID e revisão. Não criar audiência no servidor antes do aceite da oferta. **Aceite integrado** · Impedir equipe sem preposto ou advogado em audiência coletiva, mesmo CPF em duas funções incompatíveis e modo individual sem OAB. O botão de oferta respeita o prazo. **Depende de** · B16, B23 e tarefas API das operações acima.

<a id="INT-T15"></a>

- [ ] **INT-T15** · [T15](#T15) · Revisão, confirmação e histórico da equipe. **Operações** · [E05](#E05) · [E06](#E06) · [O04](#O04). Gravar por E06 na equipe de um compromisso ou diretamente por O04 na oferta. **Aceite integrado** · Cancelar não altera vínculos nem aceita oferta. Confirmar muda somente a audiência selecionada, revoga acesso de removidos e dispara atualização da pauta. **Depende de** · B16, B23, B27 e tarefas API das operações acima.

<a id="INT-T16"></a>

- [ ] **INT-T16** · [T16](#T16) · Confirmar presença sem localização. **Operações** · [E04](#E04) · [E07](#E07). Ler o horário oficial e a situação do próprio vínculo. Enviar confirmação individual por E07, sem posição. **Aceite integrado** · Com localização desativada o fluxo é idêntico. Testar exatamente no prazo, um segundo antes e um depois, retirada do vínculo e repetição simultânea nos dois dispositivos. **Depende de** · B16, B23, B24 e tarefas API das operações acima.

<a id="INT-T17"></a>

- [ ] **INT-T17** · [T17](#T17) · Concluir atendimento. **Operações** · [E04](#E04) · [E08](#E08). **Aceite integrado** · Uma conclusão antecipada ou sem presença é recusada. A segunda tentativa não reinicia as 24 h. Diligência encerrada não cria ata. **Depende de** · B16, B23, B24 e tarefas API das operações acima.

<a id="INT-T18"></a>

- [ ] **INT-T18** · [T18](#T18) · Pendências e envio da ata. **Operações** · [E03](#E03) · [E09](#E09) · [U00](#U00) · [U01](#U01) · [U02](#U02) · [U03](#U03) · [U04](#U04) · [U05](#U05) · [E10](#E10). Consultar E09 antes de anexar. Executar E10 apenas em READY. Se outra pessoa vencer, cancelar o provisório próprio e atualizar E09. **Aceite integrado** · Dois CPFs enviando ao mesmo tempo produzem um protocolo único. O carregamento de bytes isolado não encerra a pendência e a falta de presença do autor não bloqueia a ata. **Depende de** · B16, B21, B23 e tarefas API das operações acima.

<a id="INT-T19"></a>

- [ ] **INT-T19** · [T19](#T19) · Ata enviada. **Operações** · [E09](#E09) · [U06](#U06). **Aceite integrado** · Outra conta vinculada enxerga o mesmo documento. Uma conta removida não recebe arquivo nem metadados. **Depende de** · B16, B21, B23 e tarefas API das operações acima.

<a id="INT-T20"></a>

- [ ] **INT-T20** · [T20](#T20) · Meu perfil e aparência. **Operações** · [P01](#P01) · [P02](#P02) · [P09](#P09) · [P10](#P10) · [N04](#N04). Conciliar P09 e P10 por instalação, preservando uma preferência local que aguarda confirmação. **Aceite integrado** · Alternar em três pontos mantém a mesma aparência. Dados pessoais não ficam visíveis ao sair e o tema continua disponível. **Depende de** · B16, B19 e tarefas API das operações acima.

<a id="INT-T21"></a>

- [ ] **INT-T21** · [T21](#T21) · Acessos e saída. **Operações** · [A07](#A07) · [A08](#A08) · [A09](#A09) · [N07](#N07). Revogar sessão e inscrição em uma transação na saída. N07 serve ao desligamento independente. Havendo falha, limpar a exibição privada e indicar pendência de revogação. **Aceite integrado** · Voltar após sair nunca restaura dados. Revogar um aparelho não encerra os demais. Abas com a mesma sessão Web acompanham a saída. Bloqueio de versão não percorre a rotina de saída. **Depende de** · B16, B18, B19 e tarefas API das operações acima.

<a id="INT-T22"></a>

- [ ] **INT-T22** · [T22](#T22) · Meus contatos. **Operações** · [P03](#P03). **Aceite integrado** · Contatos de outro usuário não aparecem. Nenhum resultado define função permanente. Ao retornar, preservar filtros da conta atual. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T23"></a>

- [ ] **INT-T23** · [T23](#T23) · Consultar CPF e vincular pessoa existente. **Operações** · [P04](#P04) · [P05](#P05) · [P02](#P02). Confirmar a inclusão com o código temporário de consulta. Uma associação existente abre a ficha. **Aceite integrado** · O mesmo CPF pode estar em várias listas privadas com uma só conta. Vincular não muda equipe ou documentos. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T24"></a>

- [ ] **INT-T24** · [T24](#T24) · Novo cadastro para análise da EZ-Doc. **Operações** · [P06](#P06) · [P04](#P04). Se outro cadastro vencer a disputa, repetir P04 e pedir confirmação do vínculo. **Aceite integrado** · Nome incompleto, telefone sem DDD e e-mail inválido impedem envio. Um novo cadastro não começa aprovado nem exige papel. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T25"></a>

- [ ] **INT-T25** · [T25](#T25) · Ficha, documentos e complementação. **Operações** · [P02](#P02) · [P07](#P07) · [P08](#P08) · [U00](#U00) · [U01](#U01) · [U02](#U02) · [U03](#U03) · [U04](#U04) · [U05](#U05) · [U06](#U06). INFO exige texto sem anexo. DOCUMENT exige ao menos um arquivo. Conferir a credencial de cada finalidade antes de gravar. **Aceite integrado** · A remoção não cancela audiência. Um terceiro sem vínculo de criação não visualiza anexos. A resposta restrita não abre a conta após ser enviada. **Depende de** · B16, B21, B22 e tarefas API das operações acima.

<a id="INT-T26"></a>

- [ ] **INT-T26** · [T26](#T26) · Seletor, câmera, progresso e retomada. **Operações** · [U00](#U00) · [U01](#U01) · [U02](#U02) · [U03](#U03) · [U04](#U04) · [U05](#U05) · [U06](#U06). Obter U00 por finalidade e destino. Ler o arquivo incrementalmente e reconciliar o último bloco confirmado antes de retomar. **Aceite integrado** · Um anexo permitido superior a 15 MB chega ao servidor. Um arquivo rejeitado não produz ata. Repetir bloco e perder conexão no último byte não corrompe o conteúdo. **Depende de** · B16, B21 e tarefas API das operações acima.

<a id="INT-T27"></a>

- [ ] **INT-T27** · [T27](#T27) · Ofertas disponíveis. **Operações** · [O01](#O01) · [O03](#O03). **Aceite integrado** · A conta nunca vê a fila de terceiros. Alterar o relógio local não muda o direito de aceitar. **Depende de** · B16, B24 e tarefas API das operações acima.

<a id="INT-T28"></a>

- [ ] **INT-T28** · [T28](#T28) · Detalhes, aceite e recusa. **Operações** · [O02](#O02) · [O04](#O04) · [O05](#O05) · [P03](#P03). Confirmar valor e equipe antes de O04. O05 recusa a oferta sem criar compromisso. **Aceite integrado** · Um único convite aceito produz somente um compromisso. Recusa ou expiração libera a fila no servidor. O app não escolhe o próximo usuário. **Depende de** · B16, B23, B24 e tarefas API das operações acima.

<a id="INT-T29"></a>

- [ ] **INT-T29** · [T29](#T29) · Histórico de ofertas. **Operações** · [O03](#O03) · [O02](#O02) · [E04](#E04). **Aceite integrado** · Retirar um participante preserva o histórico do convite e não concede acesso ao processo atual. **Depende de** · B16, B23 e tarefas API das operações acima.

<a id="INT-T30"></a>

- [ ] **INT-T30** · [T30](#T30) · Resumo financeiro e lançamentos. **Operações** · [F01](#F01) · [F06](#F06). **Aceite integrado** · O titular vê apenas seus lançamentos. O filtro Pagos não apaga o total pendente. Valores usam centavos inteiros. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T31"></a>

- [ ] **INT-T31** · [T31](#T31) · Pagamento e comprovante. **Operações** · [F02](#F02) · [F04](#F04). **Aceite integrado** · Pagamento pendente nunca produz comprovante de quitação. Trocar o ID para o lançamento de outro usuário é recusado. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T32"></a>

- [ ] **INT-T32** · [T32](#T32) · Resumo diário, e-mail e protocolos. **Operações** · [F03](#F03) · [F04](#F04) · [F05](#F05) · [F06](#F06) · [F07](#F07). Buscar a prévia autorizada e guardar o protocolo do pedido confirmado. **Aceite integrado** · Dois cliques, ou dois aparelhos solicitando o mesmo documento, não geram dois e-mails. Cancelar a prévia não envia nada. **Depende de** · B16, B22 e tarefas API das operações acima.

<a id="INT-T33"></a>

- [ ] **INT-T33** · [T33](#T33) · Central de notificações. **Operações** · [N01](#N01) · [N02](#N02) · [N03](#N03) · [V03](#V03). Marcar o aviso e revalidar o destino antes de abri-lo pela Shell. **Aceite integrado** · Um aviso de uma conta nunca abre dados de outra. A notificação que chegou durante Marcar todas permanece nova. **Depende de** · B16, B26, B27 e tarefas API das operações acima.

<a id="INT-T34"></a>

- [ ] **INT-T34** · [T34](#T34) · Preferências e notificações do sistema. **Operações** · [N04](#N04) · [N05](#N05) · [N06](#N06) · [N07](#N07) · [N01](#N01). Atualizar inscrição em troca de token ou permissão. Reconciliar preferências da instalação. **Aceite integrado** · Push negado mantém central e prazos. Um destino de chat na F1 não abre conversa. Abrir um aviso com versão diferente leva a T02. **Depende de** · B16, B26 e tarefas API das operações acima.

<a id="INT-T35"></a>

- [ ] **INT-T35** · [T35](#T35) · Alerta de ausência coletiva e reprogramação. **Operações** · [V03](#V03) · [E04](#E04) · [E11](#E11). Usar V03 e sinalizar por E11 com o app aberto. Repetir com todos os clientes fechados para verificar o agendador independente. **Aceite integrado** · Uma confirmação em tempo evita o alerta coletivo. Os demais continuam devendo presença. Sem nenhuma, a operação recebe um incidente e uma tentativa de entrega por canal, com repetição controlada em caso de falha. **Depende de** · B16, B24, B25, B27 e tarefas API das operações acima.

<a id="INT-F1"></a>

- [ ] **INT-F1** · Consolidar a integração da F1. **Aceite** · Todos os testes de consumo e de interface integrada passam, e os pacotes distribuíveis não carregam dados, relógios ou adaptadores de cenário. **Depende de** · tarefas da seção 9.1, 61 operações da F1 e INT-T01 a INT-T35.

### 9.4 Homologação da F1

Usar credenciais de homologação e dados fictícios ou anonimizados. Não enviar mensagens de teste ao telefone real da operação. Testes de relógio controlado devem ocorrer em ambiente isolado.

<a id="Q01"></a>

- [ ] **Q01** · F1 · Versão · Testar igualdade, diferença de build, versão superior, erro de servidor, offline e recarga. **Aceite** · A primeira operação é V01. Tela protegida sem logout na divergência. Retomar só após igualdade. **Depende de** · T01, T02, INT-F1.

<a id="Q02"></a>

- [ ] **Q02** · F1 · Segurança · Abrir o app frio, retornar após 59, 60 e 61 segundos e renovar com chamadas concorrentes. **Aceite** · Somente o retorno abaixo de 60 segundos sem renovação dispensa a prova. Senha do app quando não há recurso. **Depende de** · T03, T04, INT-F1.

<a id="Q03"></a>

- [ ] **Q03** · F1 · Web · Testar F5, aba nova, fechar uma aba, fechar navegador, restaurar abas e encerrar outro acesso. **Aceite** · F5 e nova aba conservam login. Fechamento normal sem restauração volta ao login. Registrar exceção de cookies restaurados. **Depende de** · T21, INT-F1.

<a id="Q04"></a>

- [ ] **Q04** · F1 · Cadastro · Testar CPF inválido, repetido, criação simultânea e pedido restrito antes do login. **Aceite** · Conta única por CPF. Ticket restrito não abre pauta nem anexos de outra pessoa. **Depende de** · T05, T06, T07, T08, T25, INT-F1.

<a id="Q05"></a>

- [ ] **Q05** · F1 · Papéis · Usar o mesmo CPF como correspondente, advogado, preposto e individual em quatro audiências. **Aceite** · Perfil neutro e direitos distintos por compromisso. Nenhuma permissão ou honorário vaza. **Depende de** · T15, T20, T25, INT-F1.

<a id="Q06"></a>

- [ ] **Q06** · F1 · Equipe · Remover último preposto, misturar funções, tentar atuação individual sem OAB e substituir um vinculado. **Aceite** · Rejeitar combinações inválidas e impedir o removido de usar um link antigo. **Depende de** · T14, T15, INT-F1.

<a id="Q07"></a>

- [ ] **Q07** · F1 · Prazo · Simular T−121, T−120, T−61, T−60 e T−59 minutos e término em presencial e online. **Aceite** · Fora da janela recusar. No limite aceitar. Após limite marcar atraso. Nenhuma coleta de GPS. Link de sala não confirma presença. **Depende de** · T16, INT-F1.

<a id="Q08"></a>

- [ ] **Q08** · F1 · Alertas · Simular zero, uma ou todas as presenças, aplicativos fechados, E11 simultânea e falha de WhatsApp. **Aceite** · Um incidente somente com zero. Tentativas de canal independentes. Lembretes individuais cessam para cada confirmado. **Depende de** · T35, B25, INT-F1.

<a id="Q09"></a>

- [ ] **Q09** · F1 · Ata · Corrigir o término, avançar 24 horas e mais 30 minutos, protocolar duas atas simultâneas. **Aceite** · Vencimento acompanha o horário corrigido. Um vencedor, demais veem o recibo e não recebem novos avisos. **Depende de** · T17, T18, T19, INT-F1.

<a id="Q10"></a>

- [ ] **Q10** · F1 · Arquivos · Subir PDF, imagens, DOCX, XLS e XLSX, um arquivo de 20 MiB, tipo rejeitado, conexão perdida e bloco repetido. **Aceite** · Respeitar política oficial. Sem teto fixo do cliente ou arquivo definitivo incompleto. **Depende de** · T26, INT-F1.

<a id="Q11"></a>

- [ ] **Q11** · F1 · Ofertas · Aceitar em dois aparelhos, recusar, expirar durante edição e perder elegibilidade. **Aceite** · Uma equipe válida por aceite. Transição para o próximo destinatário somente no servidor. **Depende de** · T28, T29, INT-F1.

<a id="Q12"></a>

- [ ] **Q12** · F1 · Financeiro · Trocar filtros, verificar valores privados, imprimir em Dark e pedir um e-mail duas vezes. **Aceite** · Totais corretos, impressão clara e um protocolo por documento. **Depende de** · T30, T31, T32, INT-F1.

<a id="Q13"></a>

- [ ] **Q13** · F1 · Push · Negar permissões, trocar token, trocar CPF e abrir link expirado com versão divergente. **Aceite** · Central funciona em todas as plataformas. Nenhum aviso ou acesso indevido e nenhum destino passa à frente da Shell. **Depende de** · T33, T34, B26, INT-F1.

<a id="Q14"></a>

- [ ] **Q14** · F1 · Interface · Comparar telas e estados em Light e Dark, com teclado, zoom, rotação, leitor de tela e navegação por foco. **Aceite** · Sem corte, distorção ou perda de rascunho. Cores e recursos vieram dos catálogos centrais. **Depende de** · T09, T20, B28, INT-F1.

<a id="Q15"></a>

- [ ] **Q15** · F1 · Liberação · Homologar o pacote assinado e o build Web com empresa, equipe mobile e operação. **Aceite** · Ausência de chat e GPS ativo na F1, Push e alarmes verificados. Registrar evidências por canal antes de publicar. **Depende de** · B29, Q01, Q02, Q03, Q04, Q05, Q06, Q07, Q08, Q09, Q10, Q11, Q12, Q13, Q14, INT-F1.

### 9.5 Integração e homologação da F2

Após Q15, concluir T36 a T38 com cenários locais, aprovar UI-F2, definir REST-F2 e validar CON-F2. Só então executar as tarefas abaixo. Os testes integrados da F2 reutilizam as operações já implementadas na F1.

<a id="B30"></a>

- [ ] **B30** · F2 · Localização · Ligar adaptadores em uso, política, permissão e coordenadas do destino oficial à presença. **Aceite** · O cliente da F1 não acessa posição. O da F2 só solicita para compromisso presencial. **Depende de** · B20, B23, CON-F2.

<a id="B31"></a>

- [ ] **B31** · F2 · Chat · Integrar histórico REST, sincronização incremental, rascunhos, recibos e anexos privados. **Aceite** · Vínculo perdido invalida leitura e envio. Não há dependência de socket ou banco paralelo. **Depende de** · B21, B26, B27, CON-F2.

Para cada operação implementar DTO, adaptador, mapeamento e teste de consumo no app. No servidor, implementar a autorização por objeto e os efeitos previstos. Conferir respostas de erro e repetição. O ID da operação remete à assinatura na seção 5.

#### Fase 2 · localização e atendimento

<a id="API-G01"></a>

- [ ] **API-G01** · [G01](#G01) · Obter o destino e a política de precisão.  Falhas a cobrir · 409 ONLINE_EVENT · 403 FEATURE_DISABLED. **Depende de** · CON-F2, B30.

<a id="API-G02"></a>

- [ ] **API-G02** · [G02](#G02) · Confirmar presencial com posição ou justificativa. Recalcular distância no servidor. Mesma unicidade de E07. Em modo GPS uma chamada presencial a E07 recebe 409 GPS_REQUIRED. Online permanece em E07. Se já houver registro, responder 200 com o recibo original. Falhas a cobrir · 422 JUSTIFICATION_REQUIRED · 422 STALE_POSITION · 409 CHECK_CLOSED. **Depende de** · CON-F2, B30.

<a id="API-C01"></a>

- [ ] **API-C01** · [C01](#C01) · Conversas permitidas e contadores. Prover uma conversa geral e uma por compromisso acessível mesmo antes da primeira mensagem. **Depende de** · CON-F2, B31.

<a id="API-C02"></a>

- [ ] **API-C02** · [C02](#C02) · Histórico ou mensagens alteradas desde cursor. before usa nextCursor para páginas antigas, since usa syncCursor para mudanças. Não combinar. Ordenar por instante e ID. Falhas a cobrir · 403 THREAD_REVOKED · 422 INVALID_CURSOR. **Depende de** · CON-F2, B31.

<a id="API-C03"></a>

- [ ] **API-C03** · [C03](#C03) · Enviar texto ou anexo.  Falhas a cobrir · 422 EMPTY_MESSAGE · 403 THREAD_REVOKED. **Depende de** · CON-F2, B31.

<a id="API-C04"></a>

- [ ] **API-C04** · [C04](#C04) · Avançar leitura até mensagem visível. O marcador nunca retrocede. Falhas a cobrir · 403 THREAD_REVOKED. **Depende de** · CON-F2, B31.

Cada ID INT-T usa a tela já aprovada, B16 e as tarefas API indicadas em **Operações**. Quando a mesma rota serve a várias fichas, integrar o adaptador uma só vez e testar a apresentação em cada contexto.

<a id="INT-T36"></a>

- [ ] **INT-T36** · [T36](#T36) · Localização e mapa. **Operações** · [E04](#E04) · [G01](#G01) · [G02](#G02). Revalidar política e posição com G01 e G02. Online permanece em E07. **Aceite integrado** · Testar 299 m, 300 m, 301 m, leitura antiga e permissão negada. O servidor impede burlar a verificação chamando E07 em presencial com GPS ativo. **Depende de** · B16, B30 e tarefas API das operações acima.

<a id="INT-T37"></a>

- [ ] **INT-T37** · [T37](#T37) · Conversas e atendimento. **Operações** · [C01](#C01) · [N04](#N04) · [N05](#N05). **Aceite integrado** · Outra conta no mesmo dispositivo não herda conversa ou anexo. A navegação antiga permanece desabilitada quando a função está desligada. **Depende de** · B16, B31 e tarefas API das operações acima.

<a id="INT-T38"></a>

- [ ] **INT-T38** · [T38](#T38) · Mensagens e anexos. **Operações** · [C02](#C02) · [C03](#C03) · [C04](#C04) · [U00](#U00) · [U01](#U01) · [U02](#U02) · [U03](#U03) · [U04](#U04) · [U05](#U05) · [U06](#U06). Conferir a associação e a autorização do arquivo por tópico antes de exibir ou baixar. **Aceite integrado** · Texto vazio sem arquivo não é enviado. O reenvio após perda da resposta cria uma mensagem. O servidor bloqueia acesso ao anexo após retirada. **Depende de** · B16, B31 e tarefas API das operações acima.

<a id="INT-F2"></a>

- [ ] **INT-F2** · Consolidar a integração da F2. **Aceite** · Todos os testes de consumo e de interface integrada passam, e os pacotes distribuíveis não carregam dados, relógios ou adaptadores de cenário. **Depende de** · B30, B31, seis operações adicionais e INT-T36 a INT-T38.

<a id="Q16"></a>

- [ ] **Q16** · F2 · GPS · Testar 299, 300 e 301 metros, leitura antiga, negada, sem local, online e tentativa de usar E07 indevidamente. **Aceite** · Distância oficial no servidor, justificativa exigida nos casos manuais e nenhuma localização no online. **Depende de** · T36, INT-F2.

<a id="Q17"></a>

- [ ] **Q17** · F2 · Chat · Enviar texto, anexo e ambos com perda de rede, troca de conta e retirada de vínculo. **Aceite** · Sem duplicatas, leitura por assunto, acesso revogado e anexo privado. **Depende de** · T37, T38, INT-F2.

<a id="Q18"></a>

- [ ] **Q18** · F2 · Liberação · Habilitar cada capacidade isoladamente e em conjunto. Repetir os testes compatíveis da F1. **Aceite** · As duas capacidades podem ser revertidas separadamente sem quebrar a pauta ou a presença online. **Depende de** · Q15, Q16, Q17, INT-F2.

### 9.6 Matriz mínima de homologação proposta

| Ambiente | Variações a incluir | Evidência |
| --- | --- | --- |
| Android telefone | 320, 360, 412 unidades de largura, câmera frontal ou recorte, gesto e botões, rotação física | Retrato preservado, teclado não encobre a ação, biometria e PIN reais |
| iPhone | Tela compacta e grande, área do indicador de início e recorte superior | Retrato, Face ID ou Touch ID quando disponível, código do aparelho e retorno da câmera |
| Android tablet e iPad | Retrato, paisagem, divisão de tela e teclado físico | Grid, menu, áreas seguras, diálogos, anexos e rascunhos preservados |
| Web | Chrome, Edge, Safari e Firefox com suporte homologado. Larguras de 320, 768, 1024, 1440 e 1920 px, retrato e paisagem | F5, histórico, sessão restaurada, zoom, impressão, uploads e permissões |
| Todos | Claro e escuro, dados ausentes, textos extensos, leitor de tela, foco e conexão lenta | Capturas comparadas à V4 e vídeo dos fluxos críticos |

### 9.7 Conferir o material dos contratos e manter a rastreabilidade

1. Na revisão da seção 5, executar a extração em modo `completo`. Trabalhar na pasta `EZDOC_Implementacao`. O modo padrão de telas dispensa as dependências de testes de contrato.
2. Abrir `openapi.yaml` com uma ferramenta compatível com OpenAPI 3.1. Conferir os nomes, tipos, paginação, revisões, transações, repetição segura e falhas. No diretório `exemplos/`, `context` e `scenario` identificam os casos de teste e ficam fora da mensagem da API.
3. Executar os comandos abaixo para conferir os exemplos e a consistência estrutural da proposta. Os arquivos contêm também as hipóteses da F2. O teste estrutural do pacote não implica aceite dessas hipóteses. Cobrir os casos restantes antes de fechar o contrato de cada fase.
4. Ao mudar uma regra, vincular a mudança ao ID da ficha, ao roteiro, à ação, ao contrato e ao teste de integração. Atualizar as tabelas, exemplos e a especificação na mesma revisão. Manter os IDs publicados. Registrar uma transição para alterações incompatíveis.
5. Se o anexo for modificado, recompor os dados incorporados e atualizar a assinatura SHA-256 no extrator. Preservar os originais gráficos da V4. Repetir as duas extrações em diretórios novos e conferir a integridade antes de distribuir este único documento.

```powershell
python recursos/extrair_v4.py --conferir
python -m pip install "jsonschema[format]>=4.18,<5" "PyYAML>=6,<7"
python testar_contratos.py
python verificar_contratos.py
```

<a id="decisoes"></a>
## 10. Decisões, limites e referências

### 10.1 Registro das decisões

| ID | Decisão incorporada |
| --- | --- |
| D01 | Kotlin Multiplatform, Compose Multiplatform nas três plataformas, UI e Controllers compartilhados com MVC e OOP. A saída Web obrigatória é Kotlin/Wasm com wasmJs. |
| D02 | Presença da F1 independente de GPS, abre duas horas antes, vence uma hora antes e aceita atraso até o encerramento. |
| D03 | Cada pessoa confirma, inclusive não executores. Lembretes individuais a cada 15 minutos. Uma presença em tempo evita a escalada coletiva. |
| D04 | Nenhuma integração de atendimento ao usuário na F1. Chat e GPS ficam para F2. WhatsApp operacional é fluxo de servidor. |
| D05 | REST JSON em URLROOT/app-api/v1. A equipe da EZ-Doc implementa o backend. Os payloads deste plano passam por validação após a aprovação das telas e o levantamento das rotas. |
| D06 | Igualdade de versão e build por plataforma, bloqueio sem logout, nova tentativa se indisponível e atualização pela loja ou Web. |
| D07 | Após o primeiro login, prova nativa em toda abertura e renovação. Retorno do segundo plano exige prova a partir de 60 segundos. Sem recurso, senha do app. |
| D08 | Preservar login no F5 e em outras abas. Solicitar credenciais após fechamento normal do navegador. Documentada a exceção de restauração de sessão pelo navegador. |
| D09 | Sessões simultâneas independentes, com revogação dos outros acessos pelo usuário. |
| D10 | Tema por dispositivo com persistência de preferência na API. As cores vêm de um catálogo único no projeto. |
| D11 | Blocos binários retomáveis, controle REST JSON, PDF, imagens e documentos de escritório, inclusive DOCX, XLS e XLSX. Sem teto local. |
| D12 | F1 com central nas três plataformas, push Android e iOS, Web Push quando suportado e permitido. |
| D13 | Término registrado no app por correspondente ou executor com presença. Correção pela EZ-Doc no sistema interno. Primeira ata de qualquer vinculado resolve para todos. |
| D14 | Backend avisa a operação e aciona WhatsApp automaticamente, independente de haver app aberto. REST do app complementa o agendador. |
| D15 | Um arquivo versionado de tempos compilado com o app e fornecido ao backend. Sempre usar o horário do servidor de São Paulo, GMT−3. |
| D16 | Em cada fase, concluir e aprovar a interface navegável inteira, definir as rotas REST, fechar os contratos, integrar e homologar, nessa ordem. |

### 10.2 Pontos de homologação técnica

São propostas de engenharia os nomes de rotas e tipos, formato de autenticação, desafio de recuperação por código, prazos de segurança, intervalos técnicos, estrutura física das tabelas, telas de sessão, limites de largura, classificação de dobráveis e política de precisão do GPS. A equipe deve conferir as versões mínimas de sistemas e navegadores, as credenciais dos provedores, URLs oficiais, destinatário do WhatsApp da operação e domínios autorizados. Não gravar segredos ou números de homologação no pacote final do app.

Antes de iniciar produção, pactuar a política de retenção e proteção de dados, a exibição de detalhes em notificações, a reconfirmação após reagendamento e a transição entre publicações. O plano não implementa o aplicativo, o painel interno ou o serviço oficial. Testes de arquivos e contratos não substituem testes de integração, distribuição e hardware.

### 10.3 Referências técnicas

- K1 · Kotlin, [compatibilidade e versões do Compose Multiplatform](https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html) e [Web com Kotlin](https://kotlinlang.org/docs/web-overview.html).
- K2 · Kotlin, [uso de recursos multiplataforma e restrição de SVG no Android](https://kotlinlang.org/docs/multiplatform/compose-multiplatform-resources-usage.html).
- K3 · Kotlin, [gerar e publicar Kotlin/Wasm](https://kotlinlang.org/docs/wasm-get-started.html).
- A1 · Android, [diálogo de biometria e credencial do aparelho](https://developer.android.com/identity/sign-in/biometric-auth).
- A2 · Android, [Keystore](https://developer.android.com/privacy-and-security/keystore).
- A3 · Android, [orientação e janelas grandes](https://developer.android.com/about/versions/17/changes/ff-restrictions-ignored).
- A4 · Android, [áreas de sistema no Compose](https://developer.android.com/develop/ui/compose/system/insets).
- A5 · Android, [acesso a arquivos pelo seletor](https://developer.android.com/training/data-storage/shared/documents-files).
- A6 · Android, [permissões mínimas](https://developer.android.com/privacy-and-security/minimize-permission-requests).
- A7 · Android, [localização](https://developer.android.com/develop/sensors-and-location/location/permissions).
- A8 · Android, [permissão de notificações](https://developer.android.com/develop/ui/views/notifications/notification-permission).
- I1 · Apple, [autenticação do proprietário](https://developer.apple.com/documentation/localauthentication/lapolicy/deviceownerauthentication).
- I2 · Apple, [Keychain, Face ID e Touch ID](https://developer.apple.com/documentation/localauthentication/accessing-keychain-items-with-face-id-or-touch-id).
- I3 · Apple, [orientações suportadas](https://developer.apple.com/documentation/bundleresources/information-property-list/uisupportedinterfaceorientations).
- I4 · Apple, [área segura de uma View](https://developer.apple.com/documentation/uikit/uiview/safearealayoutguide).
- I5 · Apple, [descrição do uso de Face ID](https://developer.apple.com/documentation/bundleresources/information-property-list/nsfaceidusagedescription).
- I6 · Apple, [uso da câmera](https://developer.apple.com/documentation/bundleresources/information-property-list/nscamerausagedescription).
- I7 · Apple, [localização durante o uso](https://developer.apple.com/documentation/bundleresources/information-property-list/nslocationwheninuseusagedescription).
- I8 · Apple, [seletor de fotos](https://developer.apple.com/documentation/photosui/phpickerviewcontroller) e [acesso a documentos](https://developer.apple.com/documentation/uikit/providing-access-to-directories).
- I9 · Apple, [registro no APNs](https://developer.apple.com/documentation/usernotifications/registering-your-app-with-apns).
- W1 · MDN, [cookies e restauração de sessão](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Cookies).
- W2 · MDN, [armazenamento por aba](https://developer.mozilla.org/en-US/docs/Web/API/Window/sessionStorage) e [localização em contexto seguro](https://developer.mozilla.org/en-US/docs/Web/API/Geolocation/getCurrentPosition).
- W3 · MDN, [inicialização de WebAssembly e MIME](https://developer.mozilla.org/en-US/docs/WebAssembly/Reference/JavaScript_interface/instantiateStreaming_static).
- S1 · OWASP, [controle de sessões](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html).
- S2 · IETF, [RFC 9700, proteção e rotação de tokens](https://www.rfc-editor.org/rfc/rfc9700.html).
- R1 · [OpenAPI 3.1](https://spec.openapis.org/oas/v3.1.0.html) e [RFC 9457 para erros HTTP](https://www.rfc-editor.org/rfc/rfc9457.html).

<a id="anexo"></a>
## 11. Anexo técnico incorporado neste mesmo Markdown

A leitura e o acompanhamento das tarefas terminam na seção 10. Este anexo torna o documento independente da conversa original. Ele contém os arquivos exatos que o desenvolvedor pode importar para o projeto. Não é preciso baixar um segundo arquivo. Para consultar apenas o texto, mantenha o anexo recolhido.

| Caminho após a extração | Finalidade |
| --- | --- |
| `referencia/EZDOC_App_Unificado_v4.html` | Protótipo navegável original para comparação. A UI de GPS e chat da V4 fica reservada à F2. |
| `recursos/svg/` e `recursos/originais-inline.json` | Vetores avulsos e fragmentos originais, sem redesenho. |
| `recursos/fontes/`, `recursos/temas/` e `recursos/mapas/` | Fonte e licença, valores originais das duas paletas e referência do mapa dinâmico. |
| `recursos/manifesto.json` e `recursos/extrair_v4.py` | Inventário, hashes e ferramenta de conferência. Usar o modo de verificação dos arquivos incluídos. |
| `config/tempos.json` | Fonte única de prazos para recompilação e entrega ao servidor. |
| `openapi.yaml` e `exemplos/` | Especificação REST e exemplos JSON de sucesso e erro. |
| `versoes.sql` | Referência opcional de versão por plataforma, canal e histórico. |
| `testar_contratos.py` e `verificar_contratos.py` | Testes locais dos exemplos e da consistência estrutural dos contratos. |

**Escolha da etapa** · Executar primeiro com `etapa = "telas"`. Esse modo recupera apenas a referência V4, os recursos visuais e os tempos em `EZDOC_Telas`. Com as telas aprovadas e as rotas levantadas, executar novamente com `etapa = "completo"` para obter todo o material em `EZDOC_Implementacao`. Os dois modos preservam o conteúdo original. Cada pasta de destino deve ser nova.

**Como recuperar os arquivos** · Mantenha o Markdown original em UTF-8. Em uma pasta contendo este documento, copie o bloco Python abaixo para um arquivo temporário de extensão .py e execute-o com Python 3.10 ou posterior na mesma pasta. O bloco usa apenas a biblioteca padrão, confere a integridade do conteúdo e extrai para uma pasta nova. Nenhum código do anexo é executado na extração. Se o arquivo tiver sido renomeado, ajuste apenas o nome na linha `doc`. Se for usar um wiki, guarde a versão original para que o editor não remova o bloco codificado.

```python
from pathlib import Path, PurePosixPath
import base64, hashlib, io, re, zipfile

doc = Path("EZDOC_Plano_Desenvolvimento_Kotlin_V2.md")
source = doc.read_text(encoding="utf-8")
match = re.search(r"(?ms)^EZDOC_DATA_BEGIN\n(.*?)^EZDOC_DATA_END$", source)
if not match:
    raise ValueError("Anexo não encontrado ou texto incompleto.")
data = base64.b64decode("".join(match.group(1).split()), validate=True)
digest = "36e80696999d79cdfe7f3c926bca98a32dcbd3c819a8432424a08ea63dcd8b3e"
if hashlib.sha256(data).hexdigest() != digest:
    raise ValueError("Anexo alterado. Recupere o Markdown original.")
etapa = "telas"
if etapa not in ("telas", "completo"):
    raise ValueError("Escolha telas ou completo.")
dest = Path("EZDOC_Telas" if etapa == "telas" else "EZDOC_Implementacao")
with zipfile.ZipFile(io.BytesIO(data)) as package:
    for item in package.infolist():
        path = PurePosixPath(item.filename)
        if path.is_absolute() or ".." in path.parts or ":" in item.filename or "\\" in item.filename:
            raise ValueError("Nome de arquivo inesperado.")
    if package.testzip() is not None:
        raise ValueError("Anexo corrompido.")
    dest.mkdir(exist_ok=False)
    for item in package.infolist():
        visual = item.filename.startswith(("referencia/", "recursos/"))
        if etapa == "completo" or visual or item.filename == "config/tempos.json":
            package.extract(item, dest)

print("Diretório criado", dest.resolve())
```

No modo `telas`, abra `referencia/EZDOC_App_Unificado_v4.html` e siga a [seção 2](#design). No modo `completo`, confira a [seção 9.7](#execucao). O protótipo traz dados de teste e utiliza o comportamento da V4. A regra de implementação é a deste documento, inclusive nos pontos em que o HTML antigo mostra um fluxo diferente.

<details>
<summary>Dados para extração local · Base64 · preservar este bloco ao editar</summary>

```text
EZDOC_DATA_BEGIN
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
vEvj9nptvyuTAa/plfJO8HfTRt9aSZPaXHA/s9JWG7fMajXX13L+dqkt9w2xczzoo7NYf88L82VGnpRn5rJvF9lj5sScZXmitI5mtS+tRWNS8j2zyOzP+/z6
PB9o2VOzZNLu9FAt76adXkcxip/T7eRcaekDp9bgmE+Nli05M2HWs9Z00Fi2jXptQzHeVpzsS+JIP/bt80FtG/NZVS1KU3XSzzc650JhuD0UO9NGe3KYbpvv
Gf699D7oZt4zy1HG0UE1vR+m5pji3ls2qLuMOSryoMR39fl60y/NykIna5ayZ1B9cmW1OLTq/qlvbgGovL9TW660cDSj6pqdjTeh1c/VuUvTWaNTVwGkiYB9
P3ctlR577/RsfIa3d+VPlfcOVmbF9n2xY0+1RUnr7s+CWLVtxi3o+/xo3eMmq92p0DlwQ62aEYTcflldevS4oVrG6DDorkfCMcMVPz2qPDRFhhkcGrXhIFve
CqZd2rbHTKvcqL2XK3alwLnlXl/cKO5n11Q2p+pSqzXb0/6qtICfg2Kd6jDz6bl06n0KjeEwWxV7u1pDXk2N5qJmbqfTjdGr6GbPHp92U9XfHTt8ucawapOZ
srZIsc54Mq4tV7b/rpSUXOv9ZM4PeT93WJ+3VV5m1fFBWrRMVn9f1vdOZ+Mb4+56uh6sj/px7Sy5zb5beK+u6mVvt1OyC202aHjdijTNN8qM0tyfu6PSzD8t
3uWNrW/pTNPJndZc92iUrKrf7Imrbl9taa3DygSsIFfePz9pSeWqnC6cPo+94nHuC5rTOzA0xRWL53WtuttQ/CnPabv1DP6trCu7cil7XA3yTuFMS93VYnsa
LtiF1Ac953L1tl9cNFWxzmvF03izPi03buU48o9FOVv77I+cvTrLL4kir/uLyd4QKs3eUJxx/sjMLMEEHk+7LQXknYG+HB7qRWktCLXuSdtPqp1cfyo0ZurK
X+fqWme/syZzb7b6zHVPXNkXejJnNxx+dcjSmQWVWzB14VgeHovq6WQftkyPfW85lamNf1awu92obtGbf2rjyr63a2jydK3NzsogU+wUpr72ro7r7zMmI286
NbctbKb0Zrdsjlrv7c9sWRzum03lc93Q2FyZduZlSslt3/m+0XNGVnk27RlrtikxtCj79Krd89yD4+T1w6ldpCvavFapGueScFjMs15mmZP3lZPoyPL4+Fli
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
b24uc3ZnUEsBAhQDFAAAAAgAlJaQXaArd2atAAAA8QAAABwAAAAAAAAAAAAAAKSBF0sBAHJlY3Vyc29zL3N2Zy9pY29ucy9jbG9jay5zdmdQSwECFAMUAAAA
CACUlpBdT2n3ZLUAAAD7AAAAHAAAAAAAAAAAAAAApIH+SwEAcmVjdXJzb3Mvc3ZnL2ljb25zL2NvdXJ0LnN2Z1BLAQIUAxQAAAAIAJSWkF0uO2PVqgAAAOkA
AAAfAAAAAAAAAAAAAACkge1MAQByZWN1cnNvcy9zdmcvaWNvbnMvZG93bmxvYWQuc3ZnUEsBAhQDFAAAAAgAlJaQXY0wg2O6AAAAEwEAAB8AAAAAAAAAAAAA
AKSB1E0BAHJlY3Vyc29zL3N2Zy9pY29ucy9leHRlcm5hbC5zdmdQSwECFAMUAAAACACUlpBdDzmG8cAAAAAWAQAAGgAAAAAAAAAAAAAApIHLTgEAcmVjdXJz
b3Mvc3ZnL2ljb25zL2V5ZS5zdmdQSwECFAMUAAAACACUlpBdNT9oRsEAAAAkAQAAGwAAAAAAAAAAAAAApIHDTwEAcmVjdXJzb3Mvc3ZnL2ljb25zL2ZpbGUu
c3ZnUEsBAhQDFAAAAAgAlJaQXW6mvLOjAAAA3gAAAB0AAAAAAAAAAAAAAKSBvVABAHJlY3Vyc29zL3N2Zy9pY29ucy9maWx0ZXIuc3ZnUEsBAhQDFAAAAAgA
lJaQXS9dLEPAAAAADwEAABsAAAAAAAAAAAAAAKSBm1EBAHJlY3Vyc29zL3N2Zy9pY29ucy9oZWxwLnN2Z1BLAQIUAxQAAAAIAJSWkF2yZ95OygAAABsBAAAb
AAAAAAAAAAAAAACkgZRSAQByZWN1cnNvcy9zdmcvaWNvbnMvaGlkZS5zdmdQSwECFAMUAAAACACUlpBd/SA9f6sAAADsAAAAHgAAAAAAAAAAAAAApIGXUwEA
cmVjdXJzb3Mvc3ZnL2ljb25zL2hpc3Rvcnkuc3ZnUEsBAhQDFAAAAAgAlJaQXR80+MC6AAAADgEAABsAAAAAAAAAAAAAAKSBflQBAHJlY3Vyc29zL3N2Zy9p
Y29ucy9ob21lLnN2Z1BLAQIUAxQAAAAIAJSWkF0UT0ERrwAAAPgAAAAbAAAAAAAAAAAAAACkgXFVAQByZWN1cnNvcy9zdmcvaWNvbnMvaW5mby5zdmdQSwEC
FAMUAAAACACUlpBd4VPaPJkAAADUAAAAGwAAAAAAAAAAAAAApIFZVgEAcmVjdXJzb3Mvc3ZnL2ljb25zL2xlZnQuc3ZnUEsBAhQDFAAAAAgAlJaQXThSSIi/
AAAAEAEAABsAAAAAAAAAAAAAAKSBK1cBAHJlY3Vyc29zL3N2Zy9pY29ucy9sb2NrLnN2Z1BLAQIUAxQAAAAIAJSWkF0M0qYJrAAAAOgAAAAdAAAAAAAAAAAA
AACkgSNYAQByZWN1cnNvcy9zdmcvaWNvbnMvbG9nb3V0LnN2Z1BLAQIUAxQAAAAIAJSWkF0uK9oWtQAAAAYBAAAbAAAAAAAAAAAAAACkgQpZAQByZWN1cnNv
cy9zdmcvaWNvbnMvbWFpbC5zdmdQSwECFAMUAAAACACUlpBdrQkjjZ4AAADeAAAAGwAAAAAAAAAAAAAApIH4WQEAcmVjdXJzb3Mvc3ZnL2ljb25zL21lbnUu
c3ZnUEsBAhQDFAAAAAgAlJaQXaFnHDjDAAAAHAEAAB4AAAAAAAAAAAAAAKSBz1oBAHJlY3Vyc29zL3N2Zy9pY29ucy9tZXNzYWdlLnN2Z1BLAQIUAxQAAAAI
AJSWkF3u/qgFrwAAAAEBAAAbAAAAAAAAAAAAAACkgc5bAQByZWN1cnNvcy9zdmcvaWNvbnMvbW9vbi5zdmdQSwECFAMUAAAACACUlpBdeC2k+q8AAAD1AAAA
IAAAAAAAAAAAAAAApIG2XAEAcmVjdXJzb3Mvc3ZnL2ljb25zL3BhcGVyY2xpcC5zdmdQSwECFAMUAAAACACUlpBdAiCBALIAAAAAAQAAHAAAAAAAAAAAAAAA
pIGjXQEAcmVjdXJzb3Mvc3ZnL2ljb25zL3Bob25lLnN2Z1BLAQIUAxQAAAAIAJSWkF1jvFDfxwAAABYBAAAaAAAAAAAAAAAAAACkgY9eAQByZWN1cnNvcy9z
dmcvaWNvbnMvcGluLnN2Z1BLAQIUAxQAAAAIAJSWkF0ufBkDngAAANcAAAAbAAAAAAAAAAAAAACkgY5fAQByZWN1cnNvcy9zdmcvaWNvbnMvcGx1cy5zdmdQ
SwECFAMUAAAACACUlpBdZpzQhsoAAAAtAQAAHAAAAAAAAAAAAAAApIFlYAEAcmVjdXJzb3Mvc3ZnL2ljb25zL3ByaW50LnN2Z1BLAQIUAxQAAAAIAJSWkF38
2a32ugAAAA8BAAAeAAAAAAAAAAAAAACkgWlhAQByZWN1cnNvcy9zdmcvaWNvbnMvcmVmcmVzaC5zdmdQSwECFAMUAAAACACUlpBdLg9916oAAADwAAAAHQAA
AAAAAAAAAAAApIFfYgEAcmVjdXJzb3Mvc3ZnL2ljb25zL3NlYXJjaC5zdmdQSwECFAMUAAAACACUlpBdFWQ8Ja0AAADrAAAAGwAAAAAAAAAAAAAApIFEYwEA
cmVjdXJzb3Mvc3ZnL2ljb25zL3NlbmQuc3ZnUEsBAhQDFAAAAAgAlJaQXfacWNO/AAAAEwEAAB0AAAAAAAAAAAAAAKSBKmQBAHJlY3Vyc29zL3N2Zy9pY29u
cy9zaGllbGQuc3ZnUEsBAhQDFAAAAAgAlJaQXfenPlHWAAAATwEAABoAAAAAAAAAAAAAAKSBJGUBAHJlY3Vyc29zL3N2Zy9pY29ucy9zdW4uc3ZnUEsBAhQD
FAAAAAgAlJaQXcReKDjAAAAAJAEAAB0AAAAAAAAAAAAAAKSBMmYBAHJlY3Vyc29zL3N2Zy9pY29ucy90YXJnZXQuc3ZnUEsBAhQDFAAAAAgAlJaQXVOkLCeq
AAAA9QAAAB0AAAAAAAAAAAAAAKSBLWcBAHJlY3Vyc29zL3N2Zy9pY29ucy91cGxvYWQuc3ZnUEsBAhQDFAAAAAgAlJaQXUWv9qiyAAAA+QAAABsAAAAAAAAA
AAAAAKSBEmgBAHJlY3Vyc29zL3N2Zy9pY29ucy91c2VyLnN2Z1BLAQIUAxQAAAAIAJSWkF2eC5PxywAAACQBAAAcAAAAAAAAAAAAAACkgf1oAQByZWN1cnNv
cy9zdmcvaWNvbnMvdXNlcnMuc3ZnUEsBAhQDFAAAAAgAlJaQXQfhL9K4AAAABwEAAB0AAAAAAAAAAAAAAKSBAmoBAHJlY3Vyc29zL3N2Zy9pY29ucy93YWxs
ZXQuc3ZnUEsBAhQDFAAAAAgAlJaQXcGfArzPAAAANQEAAB8AAAAAAAAAAAAAAKSB9WoBAHJlY3Vyc29zL3N2Zy9pY29ucy93aGF0c2FwcC5zdmdQSwECFAMU
AAAACACUlpBdLaCo3aAAAADbAAAAGAAAAAAAAAAAAAAApIEBbAEAcmVjdXJzb3Mvc3ZnL2ljb25zL3guc3ZnUEsBAhQDFAAAAAgAlJaQXUnkokG1AAAABQEA
ABUAAAAAAAAAAAAAAKSB12wBAHJlY3Vyc29zL3N2Zy9sb2dvLnN2Z1BLAQIUAxQAAAAIAJSWkF2Ol1uFfgYAADsRAAAXAAAAAAAAAAAAAACkgb9tAQByZWN1
cnNvcy90ZW1hcy9kYXJrLmNzc1BLAQIUAxQAAAAIAJSWkF0bRAaTLAYAAMgPAAAYAAAAAAAAAAAAAACkgXJ0AQByZWN1cnNvcy90ZW1hcy9saWdodC5jc3NQ
SwECFAMUAAAACACUlpBdetNQzNAHAAANJQAAHQAAAAAAAAAAAAAApIHUegEAcmVjdXJzb3MvdGVtYXMvdG9rZW5zLnY0Lmpzb25QSwECFAMUAAAACAA9mJBd
WaHK32UCAADrBAAAGgAAAAAAAAAAAAAApIHfggEAZXhlbXBsb3MvQTAxX2Fwcm92YWRhLmpzb25QSwECFAMUAAAACAA9mJBdSXywh3wCAADwBAAAHQAAAAAA
AAAAAAAApIF8hQEAZXhlbXBsb3MvQTAxX2NvbXBsZW1lbnRvLmpzb25QSwECFAMUAAAACAA9mJBd9wy1VdMBAACbAwAAGgAAAAAAAAAAAAAApIEziAEAZXhl
bXBsb3MvQTAxX3BlbmRlbnRlLmpzb25QSwECFAMUAAAACAA9mJBdISb89g4CAAADBAAAGgAAAAAAAAAAAAAApIE+igEAZXhlbXBsb3MvQTAxX3ByaW1laXJv
Lmpzb25QSwECFAMUAAAACAA9mJBdSy8F1O8BAADJAwAAGwAAAAAAAAAAAAAApIGEjAEAZXhlbXBsb3MvQTAxX3JlcHJvdmFkYS5qc29uUEsBAhQDFAAAAAgA
PZiQXYUjWWLSAQAAnwMAABoAAAAAAAAAAAAAAKSBrI4BAGV4ZW1wbG9zL0EwMV9zdXNwZW5zYS5qc29uUEsBAhQDFAAAAAgAPZiQXQeUz5xLAgAAmgQAABcA
AAAAAAAAAAAAAKSBtpABAGV4ZW1wbG9zL0EwM190cm9jYS5qc29uUEsBAhQDFAAAAAgAPZiQXWIxOOsvAgAAgwQAABoAAAAAAAAAAAAAAKSBNpMBAGV4ZW1w
bG9zL0MwM19tZW5zYWdlbS5qc29uUEsBAhQDFAAAAAgAPZiQXZdUSGgvAwAABgkAABcAAAAAAAAAAAAAAKSBnZUBAGV4ZW1wbG9zL0UwNl9ncnVwby5qc29u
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
AAAAAAAApIGn2wEAZXhlbXBsb3MvVTAzX3Byb250by5qc29uUEsBAhQDFAAAAAgAPZiQXd9uTpxFAgAAigQAABsAAAAAAAAAAAAAAKSBP94BAGV4ZW1wbG9z
L1UwNF9maW5hbGl6YXIuanNvblBLAQIUAxQAAAAIAMSZkF0yjcqf4wEAAPkDAAAXAAAAAAAAAAAAAACkgb3gAQBleGVtcGxvcy9WMDFfYXRpdmEuanNvblBL
AQIUAxQAAAAIAMSZkF0RfwYFAwIAACsEAAAcAAAAAAAAAAAAAACkgdXiAQBleGVtcGxvcy9WMDFfZGl2ZXJnZW50ZS5qc29uUEsBAhQDFAAAAAgAPZiQXfdY
zNqxAQAARgMAAB4AAAAAAAAAAAAAAKSBEuUBAGV4ZW1wbG9zL1YwMV9pbmRpc3Bvbml2ZWwuanNvblBLAQIUAxQAAAAIAMSZkF0ZuZUE0gEAAGgDAAAYAAAA
AAAAAAAAAACkgf/mAQBleGVtcGxvcy9XMDFfc2Vzc2FvLmpzb25QSwECFAMUAAAACADEmZBd/hpLHC0CAAAgBAAAGQAAAAAAAAAAAAAApIEH6QEAZXhlbXBs
b3MvVzAyX3Jlbm92YXIuanNvblBLAQIUAxQAAAAIACKQkF0QFmBftKkBABx9BAAmAAAAAAAAAAAAAACkgWvrAQByZWZlcmVuY2lhL0VaRE9DX0FwcF9Vbmlm
aWNhZG9fdjQuaHRtbFBLBQYAAAAAbABsAHoeAABjlQMAAAA=
EZDOC_DATA_END
```

</details>
