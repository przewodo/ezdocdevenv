# EZ-Doc · Temas claro e escuro

**Versão 4 · 16 de dezembro de 2026**

O aplicativo abre no modo claro no primeiro acesso. O botão de lua ativa o escuro e o de sol volta ao claro. Ele aparece nas telas de acesso e ao lado das notificações. Em **Meu perfil → Aparência**, as duas opções têm miniaturas que usam as cores reais de cada paleta.

## Como mudar uma cor

Para mudar os botões principais do modo escuro, abra `css/themes/dark.css` e edite o grupo **Identidade e ações**. Na versão entregue, o fundo do botão, o texto e o fundo ao passar o mouse usam os seguintes valores.

```css
--primary: #b6acff;
--on-primary: #1c1547;
--primary-hover: #cec7ff;
```

Salve o arquivo, abra `index.html` e confira **Entrar**, a data selecionada no calendário e **Confirmar check-in**. Esses elementos compartilham a cor principal. Se a alteração for exclusiva de um componente, crie uma variável com o mesmo nome em ambas as paletas e use-a apenas nesse componente.

Para mudar a cor do texto dos links, altere `--accent`. Para o botão do cartão **Próximo compromisso**, ajuste `--art-action` e `--art-action-text`. Os textos de marca e os ícones usam `--brand`.

## Onde editar

| Arquivo | Responsabilidade |
| --- | --- |
| `css/themes/light.css` | Cores do tema claro, base da página e da impressão. |
| `css/themes/dark.css` | Cores do tema escuro quando a página está em uma tela. |
| `css/appearance.css` | Posição dos botões, foco, miniaturas e seletor do perfil. |
| `js/theme.js` | Escolha inicial, armazenamento, sincronização entre abas e criação dos controles. |
| `index.html` | Carrega as paletas e aplica a preferência antes de montar a primeira tela. |
| `js/app.js` | Insere os controles no acesso, no cabeçalho e no perfil. |
| `js/map.js` | Desenha o mapa e o diagrama de GPS com as variáveis `--map-*`. |
| `tools/build.py` | Verifica as paletas e gera um HTML com todas as dependências locais incorporadas. |

Os outros arquivos CSS contêm as regras de cada componente e de layout. Os dois temas compartilham a mesma estrutura e os mesmos pontos de quebra. As ilustrações e o ícone da marca continuam em `assets/`. Os controles de iluminação da ilustração são `--art-filter` e `--art-rgb`. Este último usa três canais RGB separados por espaços para permitir os gradientes.

## Quais variáveis usar

| Elemento | Variáveis |
| --- | --- |
| Fundo geral, cartões, modais e barras | `--bg`, `--surface`, `--surface-raised`, `--navigation` |
| Texto principal, texto secundário e divisórias | `--ink`, `--muted`, `--border` |
| Campos, bordas e foco | `--input-surface`, `--input-border`, `--focus`, `--focus-halo` |
| Seleção, estados e alertas | `--accent-soft`, `--success-*`, `--warning-*`, `--danger-*`, `--toast-*` |
| Equipe, financeiro e chat | `--mode-*`, `--linked-*`, `--summary-*`, `--chat-*` |
| Mapa, notificação do telefone e cor do navegador | `--map-*`, `--push-*`, `--browser-bar` |

Mantenha cada propriedade nas duas paletas, inclusive quando os valores forem iguais. Por exemplo, um novo cartão pode consumir as variáveis existentes.

```css
.resumoAudiencia {
  background: var(--surface);
  color: var(--ink);
  border: 1px solid var(--border);
}
```

## Preferência e privacidade

O módulo grava somente `light` ou `dark` na chave `ezdoc.theme` do `localStorage`. A preferência pertence ao navegador e à origem do aplicativo. Ela permanece ao sair da conta. Pessoas que usam o mesmo navegador e endereço compartilham essa escolha. Abas que compartilham o armazenamento recebem as mudanças pelo evento `storage`.

O modo claro prevalece quando ainda não há preferência ou o valor salvo é inválido. A troca funciona enquanto a página está aberta se o navegador bloquear o armazenamento. Arquivos abertos diretamente no computador podem ter armazenamentos distintos conforme o caminho e o navegador.

A troca atualiza `data-theme` na raiz e os controles da interface. Não exige recarregar a tela. A regra `@media screen` limita a paleta escura à tela. A impressão dos comprovantes usa o tema claro e mantém a escolha anterior ao fechar a impressão.

## Validar e gerar o HTML

Extraia o ZIP inteiro. Abra `index.html` para usar a versão modular. Para validar ou gerar a versão em arquivo único, use Python 3.9 ou posterior na pasta extraída. O gerador usa apenas a biblioteca padrão.

```powershell
python tools/build.py --check
python tools/build.py
```

O primeiro comando confere a correspondência entre as paletas, declarações duplicadas ou vazias, referências sem definição e cores hexadecimais fixas nos estilos de componentes, no mapa e no controlador de tema. O segundo repete a verificação e gera `dist/EZDOC_App_Unificado_v4.html` com CSS, JavaScript, fonte e imagens incorporados. No Windows, se o inicializador instalado for `py`, substitua `python` por `py -3`.

## Conferência após editar

- Alterne as opções com o mouse, toque e teclado. Verifique o contorno de foco.
- Confira o texto sobre os botões normais e ao passar o mouse, os alertas e os erros de formulário.
- Alterne a aparência durante uma justificativa de presença e uma mensagem com anexo. Confira se o conteúdo permanece.
- Verifique as ruas, o raio de 300 m e os pontos dentro e fora do perímetro nos dois temas.
- Gire a tela, recarregue a página e confira a opção marcada em **Meu perfil**.
- Imprima um comprovante a partir do tema escuro e verifique o retorno ao tema escolhido.
- Abra o HTML gerado sem conexão e confira as mesmas telas.

