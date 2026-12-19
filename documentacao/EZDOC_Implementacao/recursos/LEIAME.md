# EZ-Doc · Recursos originais da V4

A pasta contém os recursos estáticos, os dois geradores do mapa, os temas de referência e um extrator para a edição V4. A reprodução usa Python 3.9 ou posterior, sem pacotes externos. Os comandos abaixo partem da pasta que contém `recursos/`.

## Verificar os recursos recebidos

```powershell
python recursos/extrair_v4.py --conferir
```

A conferência valida os 58 arquivos listados em `SHA256SUMS`, incluindo o manifesto. O script, este guia e a própria lista de hashes ficam fora da lista. A comparação por hash detecta alterações locais. Ela não comprova autoria do pacote.

## Comparar com o ZIP e o HTML originais

Coloque os dois arquivos originais da V4 na pasta de onde executará os comandos ou substitua os nomes por seus caminhos entre aspas. Preserve o ZIP original sem recomprimi-lo, pois o manifesto também registra o hash do arquivo completo.

```powershell
python recursos/extrair_v4.py EZDOC_Codigo_Fonte_App_v4.zip EZDOC_App_Unificado_v4.html --conferir
```

A verificação reconstrói o catálogo em memória e compara todos os 59 arquivos gerados, incluindo `SHA256SUMS`. Uma diferença encerra a execução com erro e identifica a etapa ou o caminho divergente. A extração é estática e não executa o código JavaScript dos arquivos de entrada.

## Extrair novamente para outra pasta

```powershell
python recursos/extrair_v4.py EZDOC_Codigo_Fonte_App_v4.zip EZDOC_App_Unificado_v4.html --saida nova_extracao
```

Use um caminho sem recursos pré-existentes. O processo não sobrescreve os arquivos de destino já presentes. A versão atual confere o formato, a quantidade e a origem dos elementos da V4. Revise as regras ao adotar outro protótipo.

## Ler o resultado

- `manifesto.json` identifica caminho, origem, método de extração, bytes e SHA-256. Registra a área de desenho dos SVGs e o hash das strings embutidas quando aplicável.
- `originais-inline.json` contém os 47 fragmentos estáticos exatos das funções que montam os SVGs no HTML. Consulte a chave `icons/home` para obter, por exemplo, a string original do ícone de início. Cada arquivo XML de `svg/` derivado de um fragmento recebe unicamente o namespace SVG. Os SVGs de fórum e favicon vêm diretamente do ZIP e coincidem com os bytes decodificados do HTML.
- `svg/icons/` contém 43 ícones de uso geral, além de sol, lua e WhatsApp. `svg/logo.svg` contém o símbolo, que a V4 acompanha com o texto EZ-DOC. Há dois desenhos diferentes chamados `court.svg`. O situado em `svg/` é a ilustração. O situado em `svg/icons/` é um pictograma.
- `fontes/` reúne a fonte web e a licença original. Verifique a cobertura de caracteres no destino.
- `temas/tokens.v4.json` apresenta os 134 pares de valores CSS por nome, sem o prefixo `--`. São 132 cores em hexadecimal, uma tripla RGB e uma composição de filtro. Após a importação inicial, as futuras revisões no projeto devem partir do catálogo central escolhido pela equipe. Estes arquivos preservam o estado original da V4.
- `mapas/map.js` contém as duas funções originais que produzem SVG com valores dinâmicos na segunda fase. `mapas/escape.js` contém o auxiliar original usado para codificar o texto do endereço. Para reproduzir a referência em uma página isolada, carregue antes as duas paletas CSS, em seguida o auxiliar e o gerador. Aplique `data-theme="dark"` à raiz para a variante escura. O desenho de ruas é ilustrativo e a malha representa a localização relativa. Os dois scripts são referências para a implementação Kotlin.
- O extrator trata somente os recursos visuais. Regras de tamanho de anexo, calendário de presença, exibição de chat e serviços internos seguem o planejamento atualizado.
