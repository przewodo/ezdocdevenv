dez. 22, 2026

## **Reunião em 22 de dez. de 2026 às 13:04 BRT**

### **Resumo**

Database architecture and duplicate data handling strategies were reviewed with AI tools and app integration workflows.

**Arquitetura e Dados Duplicados**  
A equipe analisou a modelagem de dados do sistema e identificou tabelas legadas duplicadas para correspondentes, advogados e prepostos. Ficou definido que o sistema deve priorizar o registro ativo com o menor ID para mitigar inconsistências.

**Uso de Inteligência Artificial**  
O desenvolvimento conta com o suporte de uma harness baseada em inteligência artificial para automação de código, testes de segurança e migrações. A ferramenta gerencia fluxos de trabalho e integra modelos externos para otimizar os processos.

**Integração e Próximas Releases**  
O repositório do aplicativo foi estruturado com automações no GitHub Actions para compilação e deploy em múltiplas plataformas. A release foi confirmada como factível com prazos viáveis para a entrega final.

### **Decisões**

## Alinhada

* **Critério de seleção para registros duplicados** Ficou estabelecido que registros com status inativo devem ser ignorados e, em caso de duplicidade de cadastros ativos, deve-se considerar sempre o registro com o menor identificador.

* **Envio posterior de documento da OAB** Acordou-se que o envio do documento da OAB poderá ser realizado posteriormente, mantendo o cadastro com status pendente até que o arquivo seja enviado.

* **Cadastro inicial de usuários como correspondentes** Acordou-se que os usuários serão cadastrados inicialmente apenas como correspondentes, permitindo a posterior habilitação dos perfis específicos de advogado ou preposto.

* **Uso de identificador mínimo para cadastros duplicados** Acordou-se que o cadastro ativo com o menor identificador será considerado para correspondentes com registros duplicados.

* **Adiamento da refatoração estrutural do banco de dados** Ficou decidido que a refatoração completa para unificar as tabelas em uma única estrutura de pessoas não será realizada neste momento.

* **Agendamento das publicações para sextas-feira à noite** Estabeleceu-se que as publicações dos aplicativos ocorrerão às sextas-feiras, a partir das 22h, para viabilizar as aprovações nas lojas.

* **Proibição de alterações diretas no banco** Ficou estabelecido que nenhuma modificação em banco de dados ou em código de produção será realizada diretamente sem coordenação prévia e inclusão em script automatizado.

### **Próximas etapas**

- [ ] \[Rodrigo Moré Przewodowski\] Implementar a regra de vinculação de cadastro: na API do aplicativo para buscar correspondentes ativos pelo CPF e associar a conta ao registro de menor ID.

- [ ] \[Rodrigo Moré Przewodowski\] Solicitar a reversão da chave genérica: no arquivo Docker Compose para que o sistema utilize as variáveis configuradas no arquivo dotenv.

- [ ] \[Rodrigo Moré Przewodowski\] Criar um agente genérico de monitoramento: no Hindsight para acompanhar outras sessões e gerar relatórios sem poluir a memória da agente pessoal Firmina.

- [ ] \[Rodrigo Moré Przewodowski\] Aumentar a memória da máquina virtual Ubuntu: de 8 GB para 16 GB para evitar quedas e falhas de carregamento da harness ao abrir históricos de chat extensos.

- [ ] \[Rodrigo Moré Przewodowski\] Verificar a automação de upload para Android: avaliando a possibilidade de configurar o envio automatizado do aplicativo de forma semelhante aos fluxos de iOS, Linux e MacOS.

- [ ] \[Rodrigo Moré Przewodowski\] Conversar com Pedro sobre modificações no banco de dados: para alinhar que nenhuma alteração em produção deve ser feita fora do código da API ou sem avisar previamente para inclusão nos scripts de migração.

- [ ] \[Rodrigo Moré Przewodowski\] Criar fluxo de recuperação de senha por e-mail no aplicativo: incluindo o template HTML e o redirecionamento direto via link para a tela de confirmação no app com o código já preenchido.

- [ ] \[Rodrigo Moré Przewodowski\] Criar rotas de API para o financeiro e documentos no aplicativo: reutilizando as regras existentes do sistema para consultar o financeiro, baixar documentos e enviá-los anexados em um template HTML por e-mail.

- [ ] \[Rodrigo Moré Przewodowski\] Transferir a documentação de falhas de segurança para o repositório da Edoc: movendo os registros de vulnerabilidades encontrados durante os testes automatizados que atualmente estão em seu repositório pessoal de desenvolvimento.

- [ ] \[tech tech\] Revisar a branch de desenvolvimento: criada por Rodrigo Moré Przewodowski para verificar os scripts SQL de migração e a documentação do modelo ER do banco de dados.

- [ ] \[tech tech\] Realizar o merge das alterações do aplicativo: para o ambiente de testes assim que Rodrigo Moré Przewodowski solicitar.

- [ ] \[tech tech\] Revisar a branch do repositório do aplicativo: conforme solicitado por Rodrigo Moré Przewodowski para verificar o código atualizado e comitado.

- [ ] \[tech tech\] Revisar a estrutura do código e scripts de banco de dados do aplicativo na branch: verificando a organização dentro de source modules e API scripts DB para validar a conformidade com o padrão do sistema até amanhã.

- [ ] \[tech tech\] Avaliar o uso das ferramentas DeepSeek Harness e Hindsight: para acelerar tarefas de refatoração, migração de dados e testes automatizados no desenvolvimento.

- [ ] \[Unassigned\] Corrigir as falhas de segurança do banco de dados: em produção, removendo o uso do usuário root e restringindo permissões e exposições identificadas nos testes.

- [ ] \[Unassigned\] Criar um módulo no sistema: para gerenciar o status de aprovação, rejeição ou suspensão dos cadastros realizados no aplicativo.

### **Detalhes**

**Estrutura de Contas e Tabelas Legadas do Sistema**: Rodrigo Moré Przewodowski levantou dúvidas sobre a arquitetura do sistema e a modelagem de dados para o aplicativo, destacando que os usuários se cadastrarão como correspondentes e poderão atuar também como advogados ou prepostos. Foi apontado por Rodrigo Moré Przewodowski que a tabela \`app\_account\` está vinculada diretamente ao correspondente por meio de CPF, e-mail e OAB, exigindo o envio de documentos para aprovação. Ao analisar o banco de dados, Rodrigo Moré Przewodowski identificou tabelas separadas para advogados, correspondentes e prepostos, todas contendo dados duplicados.

---

**Tratamento de Registros Duplicados e Soft Delete**: tech tech explicou que o sistema utiliza a coluna ativo para soft delete, orientando a desconsiderar registros marcados como falsos ou zerados. Embora uma atualização recente impeça novas inserções duplicadas, os dados duplicados legados ainda persistem nas tabelas. tech tech indicou que, diante de duplicidades ativas, deve-se considerar o registro com o menor ID, visto que a interface web e scripts de limpeza priorizam os registros mais antigos. Rodrigo Moré Przewodowski confirmou que implementará a lógica de buscar o registro ativo com o menor ID correspondente ao CPF para realizar o vínculo com a conta do aplicativo.

---

**Regras de Negócio para Correspondentes, Advogados e Prepostos**: Rodrigo Moré Przewodowski argumentou que, segundo a concepção do aplicativo, todo usuário pode atuar como correspondente e exercer funções de advogado ou preposto em audiências específicas. tech tech ponderou que nem todo advogado ou preposto é um correspondente, pois correspondentes possuem acesso a dados sensíveis e realizam o gerenciamento de equipes. Para solucionar a separação entre as três entidades legadas, tech tech mencionou a criação prévia de uma tabela denominada pessoa, que centraliza o cadastro e serve de base para as regras aplicadas aos papéis de correspondente, advogado ou preposto. Rodrigo Moré Przewodowski reconheceu a utilidade da tabela pessoa para gerenciar os múltiplos papéis exercidos pelo mesmo usuário no contexto de quarterização.

---

**Integração de Tabelas Específicas do Aplicativo e Autenticação**: Rodrigo Moré Przewodowski detalhou que as tabelas exclusivas do aplicativo utilizam o prefixo app para gerenciar autenticação, rotação de senhas, tentativas e sessões, operando em conjunto com o restante do sistema legado. tech tech orientou que a tabela principal de consulta deve ser sempre a de correspondentes, baseando-se no ID mais antigo em caso de duplicidade. Rodrigo Moré Przewodowski especificou que a tabela \`app\_account\` armazenará apenas o identificador do correspondente, CPF para autenticação, hash de senha, status de aprovação, razão de status e controles de revisão e login, enquanto os demais dados permanecem na tabela de correspondentes. tech tech acrescentou que o cadastro deve solicitar o número da OAB e o CPF para que o sistema consulte o correspondente correspondente e vincule o menor ID.

---

**Validação de Cadastro por CPF e Documentação na Branch**: Rodrigo Moré Przewodowski confirmou que a busca de usuários cadastrados será feita exclusivamente por CPF, desconsiderando alterações em e-mails e telefones para a validação inicial. Rodrigo Moré Przewodowski relatou que já possui contas de teste configuradas com diferentes status de aprovação e informou que adicionou à branch de trabalho o terceiro script de migração em SQL, juntamente com documentação em formato HTML interativo e arquivos MD gerados a partir do dump fornecido. tech tech reforçou que a diretriz do menor ID deve ser mantida para mitigar inconsistências decorrentes de dados legados duplicados. Rodrigo Moré Przewodowski relatou ter integrado com sucesso a API no software com alterações pontuais em exceções e módulos, permitindo a execução local do aplicativo.

---

**Envio de Documentos de OAB no Cadastro e Vulnerabilidades de Segurança**: Sobre o envio da OAB, tech tech sugeriu que o cadastro permaneça com status pendente e aguardando o envio de arquivos, permitindo que o usuário envie a documentação posteriormente de forma autônoma para a avaliação da equipe interna. Rodrigo Moré Przewodowski relatou resultados de testes de invasão realizados no ambiente de produção com autorização prévia, apontando falhas críticas como bancos de dados operando com o usuário root e ausência de restrições contra comandos de exclusão de bases de dados. tech tech e Rodrigo Moré Przewodowski discutiram que a API do aplicativo contará com camadas adicionais de proteção por meio de tokens e rotação de senhas para isolar o sistema de vulnerabilidades herdadas da aplicação legada.

---

**Utilização de Ferramentas de Inteligência Artificial para Desenvolvimento e Testes**: Rodrigo Moré Przewodowski detalhou a utilização de um ambiente local baseado em inteligência artificial (Harness) configurado com múltiplos agentes especializados em segurança, API e geração de código. Rodrigo Moré Przewodowski explicou que os agentes colaboram entre si para identificar brechas de segurança, gerar DTOs, entidades, guards, interceptors e documentações padronizadas alinhadas ao módulo de advogados. A ferramenta executa commits automáticos na branch de desenvolvimento com base em regras estabelecidas, permitindo o gerenciamento simultâneo de múltiplos fluxos de trabalho. tech tech e Rodrigo Moré Przewodowski discutiram aspectos de configuração baseada em plugins, garantindo que atualizações do núcleo e manutenções ocorram de forma isolada para preservar as modificações realizadas.

---

**Integração de Modelo de Visão e Gerenciamento de Plugins**: Rodrigo Moré Przewodowski explicou a criação de um recurso para selecionar um modelo de visão utilizando a ferramenta GPT quando a LLM local não consegue ler imagens. A funcionalidade envia a imagem e o prompt para o modelo externo, que devolve a interpretação textual para a IA local processar o contexto completo. Rodrigo Moré Przewodowski detalhou a estrutura de plugins que devem persistir após o reboot da harness, como o Qdrant para banco de dados vetorial e o Hindsight que atua como um cérebro compartilhado entre agentes.

---

**Visualização e Estrutura de Memória Compartilhada no Hindsight**: Rodrigo Moré Przewodowski demonstrou o painel de controle do Hindsight, exibindo uma interface tridimensional que interliga informações e histórico de tarefas dos agentes. O sistema armazena experiências passadas e modelos mentais estruturados, permitindo que os agentes consultem projetos anteriores em chats novos sem perder o aprendizado prévio e impedindo a repetição de erros anteriores.

---

**Custos de API e Bancos de Memória Dedicados**: tech tech questionou sobre a necessidade de pagamento para manter a memória ativa, ao que Rodrigo Moré Przewodowski esclareceu que os custos ocorrem por token utilizado via OpenRouter com gasto máximo estimado entre 10 e 20 dólares mensais. Rodrigo Moré Przewodowski explicou que a arquitetura separa memórias específicas, como o banco de dados da assistente pessoal Firmina via Telegram, de outros ambientes voltados para código e relatórios.

---

**Armazenamento de Dados e Ciclo de Autoaprendizagem**: Rodrigo Moré Przewodowski afirmou que o consumo de espaço em disco é inferior a 500 GB, pois o sistema abstrai e grava documentos e experiências de forma otimizada. Rodrigo Moré Przewodowski descreveu a operação de um plugin de auto learning abstraction, que injeta automaticamente informações relevantes recuperadas do Qdrant e Hindsight antes de processar os prompts dos usuários.

---

**Organização por Workspaces e Geração Automatizada de Código**: Rodrigo Moré Przewodowski destacou a divisão de workspaces e chats para manter o foco em partes distintas do sistema, como API e app, utilizando o agente Trident. Rodrigo Moré Przewodowski relatou que não escreve códigos manualmente da forma tradicional, pois treinou a LLM local com todo o repositório de projetos para estruturar códigos seguindo padrões como MVC e separação de UI.

---

**Estabilidade da Máquina Virtual e Limitações de Recursos**: tech tech comentou sobre os hábitos atuais de desenvolvimento, enquanto Rodrigo Moré Przewodowski apresentou o aplicativo da academia Waves antes de sofrer uma queda na harness devido ao tamanho do chat e insuficiência de recursos na máquina virtual. Rodrigo Moré Przewodowski mencionou a implementação de controle de acesso por login e senha na harness e a necessidade de elevar a memória do Ubuntu de 8 GB para 16 GB.

---

**Automação de Testes, Homologação e Deploy**: Rodrigo Moré Przewodowski detalhou scripts automatizados em que a IA executa commits, realiza backups do banco de dados e do backend, e valida as alterações em ambientes de homologação na VPS antes de aplicar em produção. Rodrigo Moré Przewodowski explicou que as interações ocorrem em linguagem natural com diretrizes rígidas que proíbem alterações diretas em produção sem aprovação e testes prévios.

---

**Execução de Testes Diretos em Dispositivos Móveis e Navegadores**: Rodrigo Moré Przewodowski demonstrou a capacidade de o agente instalar arquivos APK via debug sem fio em um aparelho Samsung, capturar screenshots e preencher campos para testar aplicações diretamente no hardware ou navegador sem intervenção manual.

---

**Preferência por Harness e Flexibilidade de Subscrições**: Rodrigo Moré Przewodowski expressou preferência pela DeepSeek Harness por não possuir vínculo restrito a um único fornecedor, permitindo integrar assinaturas do Claude ou GPT mediante instalação de plugins. Rodrigo Moré Przewodowski comparou a IA a um estagiário inteligente capaz de antecipar questões complexas de segurança e hash.

---

**Especificações de Hardware e Modelos LLM Locais**: Rodrigo Moré Przewodowski recomendou modelos baseados na arquitetura Qwen executados em uma GPU RTX 3090 com 24 GB de VRAM adquirida em 2019 ou 2020, enquanto tech tech mencionou possuir 8 GB dedicados na GPU e 32 GB de RAM. Rodrigo Moré Przewodowski destacou que os modelos locais não possuem censura e operam a 50 ou 60 tokens por segundo, contrastando com a velocidade de 350 a 400 tokens por segundo da API do DeepSeek.

---

**Resolução Automatizada de Jogos de Puzzle**: Rodrigo Moré Przewodowski compartilhou um teste prático em que a LLM local resolveu 20 jogos de um puzzle de gatinhos seguindo regras rígidas em 3 a 4 minutos por partida, enquanto a API do DeepSeek concluiu o mesmo processo em 1 minuto e meio, automatizando a abertura de aplicativos, leitura de telas e cliques.

---

**Consumo de Energia Elétrica e Sistema Fotovoltaico Independente**: Rodrigo Moré Przewodowski apresentou dados de consumo de energia exibindo um pico de 15,10 kW em um dia de uso intenso da IA local, frente a uma média diária do PC de 9,58 e média geral da residência de 2,3. Para mitigar custos e evitar interrupções causadas por picos de energia da CEMIG, Rodrigo Moré Przewodowski instalou um sistema solar próprio com baterias e inversor operando 24/7.

---

**Análise de Custos de Tokens com APIs e Comparativo Financeiro**: Rodrigo Moré Przewodowski analisou volumes de tokens superiores a 2 bilhões em aplicativos e apresentou custos de API de 4176 dólares, ressaltando que o cache hit de 99% responde por apenas 1% do custo total. Rodrigo Moré Przewodowski comparou os gastos atuais com os custos históricos de renderização 3D de R\$ 870 mensais, justificando o investimento na infraestrutura solar.

---

**Configuração de Monitoramento de Sistema e Painéis Visuais**: Rodrigo Moré Przewodowski detalhou que o sistema solar opera totalmente isolado da rede pública e explicou o uso de ferramentas como Rainmeter para exibir dados de CPU, painéis solares, inversor e baterias em tempo real, além do PowerToys para gerenciamento de janelas.

---

**Regras de Negócio para Cadastro de Correspondentes e Advogados**: Rodrigo Moré Przewodowski e tech tech alinharam o fluxo de desenvolvimento para o sistema de cadastro de correspondentes e advogados, determinando que a IA deve buscar CPFs ativos, selecionar o ID menor e permitir a habilitação de perfis específicos. tech tech orientou que o cadastro de advogados deve consultar a tabela correspondente utilizando o número da OAB.

---

**Validação de CPFs e Tratamento de OAB**: Rodrigo Moré Przewodowski e tech tech discutiram a obrigatoriedade de CPF para cadastros, definindo que novos cadastros sem o documento serão gerados do zero. Sobre os advogados que possuem apenas a OAB, Rodrigo Moré Przewodowski propôs remover caracteres especiais como barras, dois-pontos e pontos para realizar a verificação de existência do profissional no sistema.

---

**Modelagem de Dados para Pessoas e Perfis**: tech tech explicou que a base de dados possui uma entidade comum de pessoa com um ID compartilhado devido à complexidade de refatorar a aplicação para separar perfis. Rodrigo Moré Przewodowski detalhou o modelo ideal, que consistiria em unificar as tabelas em uma única tabela de pessoa associada a um enum com os papéis de correspondente, advogado e preposto, dependendo da diligência, mantendo os históricos.

---

**Regras para Prepostos e Cadastro de CNPJ**: tech tech esclareceu que prepostos não possuem OAB, e o campo de CNPJ foi adicionado recentemente a pedido de Pedro para atender correspondentes que solicitam faturamento via CNPJ, embora seja uma prática esporádica. Rodrigo Moré Przewodowski sugeriu separar as empresas do correspondente, registrando razão social, nome fantasia e CNPJ vinculados.

---

**Gestão de Faturamento e Identificador Próprio**: tech tech relatou que o faturamento é realizado por scripts criados por Pedro, incluindo uma nova demanda de identificador próprio para faturar diretamente no cliente do cliente (como o AIBank) em vez do cliente direto do escritório (como a Gois). Rodrigo Moré Przewodowski alinhou o entendimento de que esses faturamentos externos redirecionam para entidades específicas desvinculadas de prepostos.

---

**Inconsistências e Duplicidades no Banco de Dados**: Rodrigo Moré Przewodowski apontou diversas inconsistências e duplicidades na tabela de 14.000 diligências, questionando as chaves estrangeiras e a estrutura atual que vincula registros a correspondentes, advogados e prepostos separadamente. tech tech justificou que a separação evitou uma reestruturação pesada na aplicação e na tabela OS. Para mitigar duplicidades no aplicativo, Rodrigo Moré Przewodowski concordou em adotar o registro ativo com o menor ID.

---

**Reestruturação das Tabelas de Participantes em Diligências**: Rodrigo Moré Przewodowski criticou a existência de campos de controle de status ativo e inativo nas tabelas de diligência e sugeriu unificar a estrutura em uma tabela de participantes de diligências utilizando o ID da diligência, o ID da pessoa e o tipo de participação com chaves únicas compostas. tech tech reconheceu a validade teórica da proposta, mas ponderou o impacto nas estruturas existentes.

---

**Papéis Operacionais de Correspondente, Advogado e Preposto**: tech tech explicou que o correspondente é um parceiro que contrata equipes de advogados e prepostos, sendo obrigatório nas diligências juntamente com o advogado, enquanto o preposto é opcional e serve para representar empresas ou pessoas físicas nas audiências. Rodrigo Moré Przewodowski confirmou o entendimento sobre a atuação combinada desses papéis conforme a necessidade da audiência.

---

**Histórico de Alterações e Duplicações de Cadastros**: tech tech explicou que o campo ativo ou inativo nas tabelas de diligência advogado e diligência preposto serve para manter o histórico quando um profissional é substituído em uma OS. Rodrigo Moré Przewodowski criticou a duplicação integral de cadastros com novos telefones e mesmos CPFs em vez de reutilizar registros, ao que tech tech atribuiu à ausência de checagens na plataforma original.

---

**Estrutura da Tabela de Clientes**: tech tech definiu que a tabela de clientes armazena os escritórios de advocacia contratantes, como a Gois, que contratam a Isidoc. Rodrigo Moré Przewodowski propôs concentrar as informações de clientes na tabela principal de pessoa com dados adicionais como vencimento de fatura, enquanto tech tech diferenciou o cliente do correspondente, sendo este último tratado como um parceiro remunerado.

---

**Centralização em Pessoa e Visão CRM**: Rodrigo Moré Przewodowski defendeu a adoção de um modelo padrão de CRM onde todas as entidades (clientes, correspondentes, advogados e prepostos) giram em torno de uma tabela central de pessoa, tipada entre física e jurídica, com CPFs e CNPJs unificados. tech tech concordou com a premissa, mas destacou que implementações passadas priorizaram soluções locais devido a integrações complexas com Discord e rotinas de faturamento criadas por Pedro.

---

**Mapeamento da Tabela Pessoa e WBA Contract ID**: tech tech detalhou que a tabela de pessoa centraliza o identificador WBA contract ID e o contato de WhatsApp para simplificar as integrações. Rodrigo Moré Przewodowski alinhou que utilizará a regra de filtrar registros ativos com o menor ID para cadastros no aplicativo, enquanto tech tech esclareceu que o vínculo das outras tabelas aponta para a tabela de pessoa de forma reversa.

---

**Repositório do Aplicativo e Automação de Builds no GitHub**: Rodrigo Moré Przewodowski informou que criou um repositório dedicado exclusivamente para o aplicativo, configurando GitHub Actions para automatizar a compilação e o deploy para iOS, Linux, macOS e Android. Rodrigo Moré Przewodowski sugeriu agendar publicações para sexta-feira a partir das 22 horas para garantir tempo de aprovação nas lojas de aplicativos.

---

**Revisão de Código e Sistema de Migrações**: Rodrigo Moré Przewodowski pediu para tech tech revisar a estrutura de módulos de API e scripts de banco de dados no branch atual. Rodrigo Moré Przewodowski propôs implementar um sistema de migração manual baseado em numeração sequencial para controlar a execução das versões de SQL, comparando com o funcionamento do Microsoft Entity Framework e ALMIC.

---

**Modificações em Banco de Dados e Padrões de Desenvolvimento**: Rodrigo Moré Przewodowski e tech tech discutiram as modificações no banco de dados da aplicação. Rodrigo Moré Przewodowski determinou que nenhuma alteração direta no banco de dados de produção pode ser feita fora do código ou sem a consulta prévia a Rodrigo Moré Przewodowski ou tech tech, visando preservar a automação e a confiabilidade do sistema. tech tech comentou que tentou realizar refatorações por conta própria anteriormente, mas teve que interromper o processo devido ao atraso nas tarefas. Rodrigo Moré Przewodowski solicitou que tech tech revise a estrutura desenvolvida para garantir a conformidade com os padrões da aplicação.

---

**Uso de Ferramentas de Automação e Testes Automatizados**: Rodrigo Moré Przewodowski recomendou que tech tech utilize o depsic harness para acelerar os processos, estimando que a refatoração completa, a migração de dados e os contratos de API podem ser concluídos em um período de uma a duas semanas. Rodrigo Moré Przewodowski destacou que a criação de qualquer item exige testes unitários, testes de API, de código e testes de interface de usuário executados por inteligência artificial para assegurar a confiabilidade do software.

---

**Regras de Check-in e Permissões de Correspondentes**: Rodrigo Moré Przewodowski explicou a regra de check-in implementada, na qual check-ins fora da área permitida são permitidos desde que seja fornecida uma justificativa por escrito. No aspecto de permissões, Rodrigo Moré Przewodowski esclareceu que apenas correspondentes podem visualizar a situação financeira, de modo que atuar como preposto em outro local não concede essa visibilidade financeira automaticamente, exigindo o vínculo direto com o correspondente.

---

**Gerenciamento de Branch e Reutilização de Componentes**: Rodrigo Moré Przewodowski informou que os problemas de merge tendem a ser mínimos na branch, pois não há alterações nas tabelas existentes do banco de dados, ocorrendo apenas a criação de novos elementos e chaves estrangeiras. As tabelas exclusivas da aplicação utilizam o prefixo app, enquanto as funcionalidades e objetos de transferência de dados já existentes no sistema são reutilizados para evitar consumo excessivo de banda, com a criação de objetos de transferência de dados separados restrita aos casos em que a aplicação necessita de informações específicas.

---

**Recuperação de Senha e Integração de Mensagens**: Rodrigo Moré Przewodowski detalhou o fluxo de recuperação de senha por e-mail, SMS ou WhatsApp, que emprega o auxiliar de envio de e-mails e o integrador de mensagens do sistema. Como próximos passos, o link recebido por e-mail no telefone abrirá diretamente a tela do aplicativo com o código de verificação já inserido, necessitando apenas da confirmação por parte do usuário.

---

**Viabilidade de Release e Integração com Hindsite**: tech tech questionou sobre a viabilidade da release na data planejada, e Rodrigo Moré Przewodowski confirmou que o prazo é totalmente factível, visto que as telas estão prontas e restam apenas pequenas rotas de API a serem desenvolvidas. Rodrigo Moré Przewodowski recomendou o uso do hindsite, especificando que a ferramenta ocupa cerca de 1 gigabyte com 60.000 a 70.000 registros de memória além das tabelas de vetorização, e sugeriu a utilização do modelo GPT OS 20B via Open Router por ser a opção mais econômica para rodar dentro do hindsite e realizar resumos e consolidações automáticas.

---

**Testes de Segurança e Varredura de Vulnerabilidades com Modelos de Linguagem**: Rodrigo Moré Przewodowski relatou testes de segurança conduzidos com modelos de linguagem desprovidos de travas de restrição, capazes de analisar códigos-fonte e testar URLs e APIs em busca de vulnerabilidades, tendo identificado falhas em que o vazamento de um cookie de autenticação permitiria comandos de exclusão de banco de dados. As varreduras foram aplicadas inclusive ao site da Easyoc vinculado ao sistema web a pedido de Pedro durante um evento de confraternização, rodando por cerca de 10 a 15 horas para documentar falhas.

---

**Evolução no Fluxo de Programação com Agentes de Inteligência Artificial**: Rodrigo Moré Przewodowski comentou sobre a mudança na própria forma de programar nos últimos 12 meses, passando do uso de VS Code com Codex para ferramentas de harness, o que permitiu criar habilidades e plug-ins específicos para agentes de inteligência artificial. Rodrigo Moré Przewodowski explicou que utiliza IDs de sessões e histórico de mensagens para manter o contexto entre diferentes chats, além de capacitar os agentes a navegar na internet e resolver testes do tipo CAPTCHA do Google de forma autônoma.

*Revise as anotações do Gemini para checar se estão corretas. [Confira dicas e saiba como o Gemini faz anotações](https://support.google.com/meet/answer/14754931)*

*Como está a qualidade de **destas observações?** [Responda a uma breve pesquisa](https://google.qualtrics.com/jfe/form/SV_5bXzKQfylMIhSXc?confid=Tq3ch-7g7Oodp7wJ3RCiDxIYOAIIigIgABgFCA&detailLevel=standard&hasImages=False&entryPoint=footerMain&isGoogler=False&lang=pt-BR) para nos dar seu feedback, incluindo o quanto as observações foram úteis para o que você precisa.*