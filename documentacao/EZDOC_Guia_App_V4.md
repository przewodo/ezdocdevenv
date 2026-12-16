# EZ-Doc · Guia do aplicativo

**Versão 4 · 16 de dezembro de 2026**

Guia de uso e validação da interface Web em computadores, tablets e celulares, nas orientações vertical e horizontal.

## 1. Abrir o aplicativo

| O que você recebeu | Como abrir |
| --- | --- |
| HTML avulso | Abra `EZDOC_App_Unificado_v4.html` no navegador. O arquivo inclui a fonte, as ilustrações e o código da interface. |
| Código-fonte | Extraia todo o conteúdo de `EZDOC_Codigo_Fonte_App_v4.zip`. Abra `index.html` na pasta extraída. |

No primeiro acesso, selecione **Entrar** com os dados já preenchidos de **Mariana Costa**. Se precisar digitá-los, use o CPF **529.982.247-25** e a senha **123456**.

A pauta de exemplo começa às 8h50 e o relógio avança em tempo real. Os horários deste guia se referem ao dia inicial. Para repetir um cenário desde o começo sem apagar seus registros, abra o arquivo em uma nova sessão privada.

> Use somente dados e arquivos fictícios. O aplicativo funciona localmente. Mantenha o mesmo arquivo e o mesmo navegador ao comparar o que duas contas veem.

## 2. Trocar o tema

O primeiro acesso usa o tema **Claro (Light)**. O tema **Escuro (Dark)** pode ser ativado antes ou depois de entrar.

| Onde | Como trocar |
| --- | --- |
| Tela de acesso | Toque na lua para ativar o escuro ou no sol para voltar ao claro. |
| Cabeçalho | Use o botão ao lado do sino de notificações. |
| Meu perfil → Aparência | Selecione a miniatura **Claro** ou **Escuro**. A opção marcada mostra o tema em uso. |

A mudança é imediata. A preferência fica salva no navegador e continua valendo ao sair da conta. Abas que compartilham o mesmo armazenamento acompanham a mudança. Se o armazenamento local estiver bloqueado, a escolha dura enquanto a página estiver aberta. A impressão de comprovantes usa a paleta clara.

**Teste de continuidade**

1. Em **Chat**, digite uma mensagem e anexe um arquivo fictício, sem enviá-lo.
2. Troque o tema pelo cabeçalho. Confira se o texto e o anexo permanecem no lugar.
3. Gire a tela ou redimensione a janela. Verifique a adaptação do layout.
4. Remova o arquivo, apague o rascunho e recarregue a página. Confira a preferência em **Meu perfil → Aparência**.

## 3. Acesso e contas de teste

Para mudar de pessoa, selecione as iniciais no cabeçalho, escolha **Sair da conta** e confirme. Use o CPF da tabela e a senha inicial **123456**. A conta de Pedro exige a criação de uma nova senha. Depois da alteração, use a senha escolhida.

Para testar a recuperação, abra **Esqueci minha senha**, informe o CPF, escolha **E-mail** ou **SMS** e selecione **Solicitar recuperação**. A versão local permite conferir as mensagens e a confirmação desse fluxo. O envio real depende do serviço de autenticação.

| Conta | CPF de teste | Exemplo de validação |
| --- | --- | --- |
| Mariana Costa | 529.982.247-25 | Quatro formas de participação na mesma pauta. |
| André Pereira | 100.000.002-80 | Advogado às 9h e correspondente às 10h45. |
| Ana Oliveira | 100.000.003-61 | Preposta às 9h e correspondente amanhã às 14h. |
| João Mendes | 100.000.004-42 | Correspondente às 9h10 e advogado às 10h45. |
| Felipe Garcia | 100.000.005-23 | Audiência das 9h15 sob responsabilidade institucional da EZ-Doc. |
| Lívia Santos | 100.000.006-04 | Outra participante das 9h15, com confirmação independente. |
| Renata Ramos | 100.000.007-95 | Documento solicitado, acesso à pauta ainda bloqueado. |
| Paulo Nunes | 100.000.008-76 | Cadastro reprovado com motivo. |
| Bruna Paiva | 100.000.009-57 | Acesso suspenso. |
| Bruno Teixeira | 100.000.012-52 | Preposto às 9h10 e correspondente às 10h30. |
| Pedro Leal | 100.000.015-03 | Troca obrigatória de senha no primeiro acesso. |
| Isabela Andrade | 100.000.016-86 | Participação nas audiências das 9h e das 10h30. |

## 4. Consultar a pauta e identificar os papéis

O CPF identifica uma conta. O papel de cada pessoa é definido na composição de cada audiência. Cabeçalho, perfil, cadastro e lista de contatos mostram dados pessoais sem atribuir um título permanente. A pauta e os detalhes identificam a atuação da pessoa no compromisso selecionado.

| Forma de atuação | Correspondente | Advogados | Prepostos | Presença |
| --- | --- | --- | --- | --- |
| Em equipe | Uma pessoa | Uma ou mais pessoas | Uma ou mais pessoas | Cada CPF confirma separadamente |
| Individual | Uma pessoa | A própria pessoa que atua como correspondente | Nenhum | Uma única confirmação |

Em equipe, as pessoas de cada grupo são distintas. Um contato pode ser correspondente em outra audiência, mesmo que aqui seja advogado ou preposto. A inclusão ou remoção de um contato não reescreve as participações que já constam na pauta. Um pedido de substituição afeta somente o compromisso indicado.

Entre como Mariana e abra **Pauta**. Compare a função exibida em cada compromisso.

| Horário | Atuação de Mariana | O que validar |
| --- | --- | --- |
| 8h | Correspondente e advogada, sozinha | Um registro de presença e uma ata pendente. |
| 9h | Correspondente em equipe | Dois advogados e uma preposta. Acompanhamento de presença, honorários e gestão dos participantes. |
| 9h10 | Advogada na equipe de João | Orientações e confirmação online separada do link da sala. Honorários e edição da equipe restritos a João. |
| 10h45 | Preposta na equipe de André | Confirmação individual e consulta das orientações. A edição e os honorários pertencem a André. |
| 12h | Correspondente em equipe | Dois advogados e dois prepostos. Cada pessoa confirma a própria presença. |
| 14h30 | Correspondente e advogada, sozinha | Escolha **Equipe do compromisso** para comparar os dois modos de atuação. |

## 5. Equipe, contatos e cadastro

### Alterar a composição de uma audiência

1. Em **Pauta**, selecione a audiência de amanhã às 10h e abra **Equipe do compromisso**.
2. Na opção **Em equipe**, altere os participantes. Cada contato pode ficar de fora ou assumir uma função naquele compromisso. Retire todos os prepostos e tente **Salvar equipe**. O app indica o que falta e impede o salvamento da composição incompleta.
3. Selecione **Atuação individual**. O resumo deve mostrar apenas Mariana, com as duas atribuições. Antes de confirmar, confira quem deixará de participar.
4. Cancele a confirmação para manter a equipe salva ou confirme para aplicar a mudança só a essa audiência. Consulte o histórico. Confira que a audiência das 10h45 continua mostrando Mariana como preposta.

### Cadastrar ou consultar uma pessoa

Em **Meus contatos**, consulte o CPF 100.000.014-14 para cadastrar uma nova pessoa. O formulário não pede uma função. O cadastro fica pendente até a análise da EZ-Doc. Um CPF já existente é reaproveitado. Uma solicitação da EZ-Doc libera o envio de informações ou documentos, conforme o pedido.

A lista de contatos de cada pessoa é privada. O participante de uma audiência não herda acesso aos contatos, compromissos ou pagamentos das outras pessoas. O financeiro reúne apenas os lançamentos próprios. Os honorários de cada audiência são visíveis a quem é correspondente nela. Uma substituição atualiza as ações disponíveis e os avisos.

## 6. Registrar presença

A janela abre **duas horas antes** da audiência. Cada pessoa vinculada recebe lembretes a cada **15 minutos** até confirmar, deixar a equipe ou ocorrer o encerramento. Quem acumula os papéis de correspondente e advogado confirma uma única vez.

Se faltar **uma hora** e ninguém tiver confirmado, o aplicativo registra um alerta para a operação da EZ-Doc. Uma confirmação evita esse alerta coletivo. As demais pessoas continuam com suas próprias pendências. Cabe à EZ-Doc decidir sobre a substituição no sistema interno.

### Cenários na pauta de Mariana

| Horário | Cenário | Como conferir |
| --- | --- | --- |
| 9h | Presencial, dentro do raio de 300 m | Abra **Fazer check-in**, confira o ponto no mapa e selecione **Confirmar check-in**. Revise a confirmação antes de concluir. |
| 8h30 | Fora do perímetro | Tente **Confirmar check-in manual** com a justificativa vazia. Confira o erro e escreva pelo menos 10 caracteres para prosseguir. |
| 9h19 | GPS indisponível | Verifique a mensagem de localização e o campo de justificativa obrigatória. |
| 9h10 | Online | Use **Confirmar presença**. A entrada na sala é uma ação independente e a presença dispensa GPS. |

O mapa inicial é ilustrativo. **Atualizar localização** solicita permissão ao navegador e pode substituir a posição inicial pela localização do dispositivo. Confira os exemplos antes de usar esse botão.

## 7. Encerrar a audiência e enviar a ata

Após o término, **qualquer participante vinculado** pode enviar a ata. O prazo de **24 horas** conta a partir do encerramento da audiência. Se a ata continuar pendente após o prazo, os lembretes se repetem a cada **30 minutos** até o primeiro envio.

### Conferir a baixa da pendência para toda a equipe

1. Com Mariana, abra na **Pauta** a audiência de ontem às **7h30**.
2. Escolha **Enviar ata** e depois **Selecionar arquivo**. Use um PDF, JPG ou PNG fictício de até 15 MB.
3. Selecione **Enviar ata** e confira o processo e o nome do arquivo. Para testar apenas o diálogo, cancele nesta etapa.
4. Para concluir o teste, selecione **Confirmar envio**. A ata passa a integrar a audiência e o aplicativo não permite substituí-la.
5. Saia da conta e entre como João Mendes no mesmo navegador. Abra a mesma audiência. Confira a opção **Ver ata enviada** e a ausência de uma nova cobrança.

## 8. Ofertas, financeiro e atendimento

### Ofertas

Abra uma oferta disponível e confira data, local, honorários e tempo restante. Em **Definir participantes**, escolha a forma de atuação e revise a equipe. Selecione **Aceitar oferta** para abrir a confirmação. Cancelar nessa etapa mantém a oferta disponível até o vencimento. Após confirmar, use **Ver compromisso** para consultar a pauta. Para testar a recusa, use outra oferta disponível.

### Financeiro

Escolha o período de 7, 15, 30 ou 90 dias e alterne entre **Todos**, **A receber** e **Pagos**. Abra um lançamento pago e use **Imprimir comprovante**. Com o tema escuro ativo, confira a prévia clara e feche a impressão para retornar ao tema escolhido.

### Chat e notificações

Em **Chat**, selecione **Atendimento geral** ou um compromisso em **Conversa**. Confira o assunto antes de anexar um documento ou tirar uma foto. O sino do cabeçalho abre as notificações. Em **Meu perfil → Notificações**, revise as opções de compromissos e presença, ofertas, mensagens e atualizações cadastrais.

## 9. Regras adicionais da versão 4

A composição de audiência é conferida tanto no salvamento local quanto no recebimento de uma atualização da EZ-Doc. A conta tem dados cadastrais e contatos. Cada compromisso guarda a pessoa correspondente, as listas de participantes e o histórico de mudanças.

- A escolha de um executor por função mantém os demais participantes vinculados e responsáveis pela própria presença.
- O número da OAB é opcional para criar a conta. A seleção de advogado e a atuação individual exigem o número cadastrado.
- Qualquer pessoa aprovada que cumpra os critérios da oferta pode entrar na fila. Os exemplos usam região e prazo de 30 minutos por pessoa.
- A exigência de advogado e preposto vale para audiências em equipe. As diligências mantêm a flexibilidade de incluir apenas um acompanhante.
- A EZ-Doc pode ser a responsável institucional por uma audiência própria, como a das 9h15. A entidade não gera um check-in pessoal.
- Para marcar o encerramento localmente, quem responde pelo compromisso ou executa o atendimento precisa ter confirmado presença e aguardado o horário previsto. Se houver presenças pendentes, a confirmação avisa que a coleta será encerrada.

## 10. Arquivos e manutenção

O código-fonte mantém as cores dos temas em `css/themes/light.css` e `css/themes/dark.css`. O controlador `js/theme.js` armazena a preferência na chave `ezdoc.theme`, separada dos dados da conta. Para instruções sobre as paletas e a geração do HTML, consulte `EZDOC_Temas_v4.md` ou `docs/TEMAS.md` dentro do ZIP.

| Módulo do código-fonte | Responsabilidade |
| --- | --- |
| `js/store.js` e `js/data.js` | Dados, parâmetros, relógio e armazenamento. |
| `js/roles.js` | Papel por compromisso, regras de composição e aplicação das mudanças. |
| `js/team.js` e `js/people.js` | Editor da equipe, contatos e cadastro por CPF. |
| `js/agenda.js` e `js/map.js` | Pauta, presença, localização e ata. |
| `js/comercial.js` | Ofertas, aceite, financeiro e atendimento. |
| `js/app.js`, `js/actions.js` e `js/updates.js` | Interface, navegação, notificações e atualização local a partir de dados do sistema interno. |
| `css/themes/`, `css/appearance.css` e `js/theme.js` | Paletas, seletor de aparência e preferência do navegador. |
| `css/` e `assets/` | Layout responsivo, identidade visual, ilustração e fonte. |

## 11. Limites da versão local

O painel interno da EZ-Doc fica fora do aplicativo. Autenticação, análise de cadastros, substituições, mensagens externas, pagamentos e comunicação com o sistema central dependem das integrações de produção. A sala virtual e o WhatsApp usam destinos de exemplo.

A validação em Chromium cobre janelas de celular, tablet e computador. Avisos com o aplicativo fechado, segurança dos documentos, envio simultâneo de atas em aparelhos diferentes e permissões nativas ainda dependem de integração com o servidor e testes em Android e iOS.
