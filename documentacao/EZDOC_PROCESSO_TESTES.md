# EZ-Doc — Processo de teste de UI no celular (novo método, 18/12/2026)

Aprovado pelo Rocco em 18/12/2026 depois da validação do chat/teclado. Substitui o roteiro
gigante de UI com `sleep` fixo e `pm clear` em todo cenário.

## Regras do processo

1. **O agente dirige o celular ao vivo, sempre.** Cada ação é um passo consciente: eu ajo,
   observo screenshot + árvore de UI e decido a próxima ação e a espera conforme o custo real
   daquela ação (tap curto, transição de tela, teclado subindo, envio de mensagem, resposta do
   mock). Sem `sleep` fixo grande nem espera "chutada"; timeout curto só como proteção.
2. **Sessão preservada.** A Mariana fica logada em todos os fluxos dela. Só troco de conta e
   refaço login quando o teste exige outro usuário (matriz dos 5 logins, telas bloqueadas de
   Pedro/Renata/Paulo/Bruna, T06/T07 de recuperação/senha). Nada de `pm clear` em todo cenário.
   Quando o cenário precisa de um preset mock (GPS fora/negado, chat desligado, versão
   divergente etc.), reinicio o processo com `am start ... --es ezdoc_scenario <preset>` — a
   sessão nativa é restaurada pelo próprio app.
3. **Scripts só para código e primitivas.** Testes de código/contrato/unitários continuam em
   script (`audit_static.py`, `contract_check.py`, `unit_inventory.py`, `base_visual_check.py`).
   Para operar o aparelho uso apenas `test-suite/scripts/device_ctl.py` (tap, tap-text, type,
   key, swipe, shot, ui, wait-text curto) — sem regra de negócio nem roteiro de tela dentro do
   script.
4. **Exceções de estado limpo:** T01 (todos os logins), T02 (gate de versão), T03
   (biometria/bloqueio), T06/T07 (recuperação/nova senha) e qualquer troca de usuário podem
   encerrar sessão/limpar o necessário — nesses o logout/login faz parte do teste.
5. **Documentação e evidência são do agente:** cada situação validada fica em `.md` com
   screenshots/árvore de UI em `audience-management-app/quality/screenshots/manual-<data>/`
   (e/ou roteiro quando fizer sentido), sempre rolando as telas para ver tudo.
6. **Notificação do sistema não invalida o teste:** se uma notificação/outro app roubar o
   foco, eu recupero o app (Voltar/relançar), reobservo a tela e repito a ação.

## Perguntas e respostas que fecharam o processo (18/12/2026)

- **Quem dirige o celular?** Rocco: "Você dirija sempre o celular."
- **Sessão/contas?** Rocco: "Exatamente. Se necessitar troca de usuário, refaça o login; caso
  contrário não tem essa necessidade." Manter Mariana logada; evitar `pm clear`; aceitar
  reinício de processo com preset mock preservando a sessão.
- **Esperas?** Rocco: "Exatamente" — sem sleeps fixos; observar o custo de cada ação e avançar
  quando a UI mostrou o resultado, com timeout curto de proteção.
- **Scripts?** Rocco: "Exatamente" — scripts só para testes de código/contrato/unitários e
  coleta de primitivas; UI conduzida e documentada pelo agente em `.md`.
- **Estado limpo?** Rocco: "Sim, exatamente isso" — T01/T02/T03/T06/T07 e trocas de usuário
  podem encerrar sessão/limpar.

## Primitivas do aparelho (`test-suite/scripts/device_ctl.py`)

Serial padrão: `adb-RQ8R202LH2X-Q7EUFq._adb-tls-connect._tcp` (celular SM-G980F). Uso:

```bash
python3 test-suite/scripts/device_ctl.py top
python3 test-suite/scripts/device_ctl.py ui                # textos/descrições/Edits + bounds
python3 test-suite/scripts/device_ctl.py shot nome          # salva em quality/screenshots/manual-2026-12-18
python3 test-suite/scripts/device_ctl.py tap-text "Texto" --exact [--index N]
python3 test-suite/scripts/device_ctl.py tap X Y
python3 test-suite/scripts/device_ctl.py type "texto"      # adb input text (espaços viram %s)
python3 test-suite/scripts/device_ctl.py key 4             # Back (fecha teclado/volta)
python3 test-suite/scripts/device_ctl.py swipe X1 Y1 X2 Y2
python3 test-suite/scripts/device_ctl.py wait-text "Texto" --timeout 4
```

`ui-last.xml` fica em `audience-management-app/tmp/phone-check/ui-last.xml`. Prints manuais em
`audience-management-app/quality/screenshots/manual-2026-12-18/`.

## Roteiro rápido de reteste (ordem que evita logins/processos repetidos)

1. Instalar APK novo no celular; abrir; se aparecer DeviceUnlock/BiometricPrompt, Voltar →
   "Entrar com senha" → login Mariana (`52998224725` / `123456`) **uma vez só**.
2. **Mariana logada, tudo na mesma sessão:**
   - Início/Pauta (scroll até o fim), Perfil (tema Escuro→Claro, Sessões, Notificações e
     entrega → alternar assunto, Simular toque), Contatos/ficha/consulta CPF/novo cadastro
     (rolar).
   - Ofertas: aceitar "Audiência cível" definindo Ana=Preposto e André=Advogado → revisão →
     aceitar; Histórico (5 abas incl. "Expiradas"), filtros Todas/Abertas/Aceitas/Recusadas/
     Expiradas; recusar "Diligência cartorária" → vazio; Histórico/Recusadas.
   - Compromisso criado: Equipe do compromisso → remover Ana (advogado só) → Salvar equipe →
     "Equipe atualizada." e Presenças "0 de 2"; editar de novo (Bruno=Preposto) → Voltar ao
     compromisso → descartar.
   - Pauta → Audiência de instrução (ata): Enviar ata → arquivo simulado `documento.pdf` →
     revisão Cancelar/Confirmar → protocolo `ATA-3-1003`, Baixar arquivo, Ver ata enviada.
   - Pauta → Audiência de conciliação (09:00): Fazer check-in → Permitir localização (dentro
     42m/300m, atualizar→diagrama N) → revisão cancelar/confirmar → recibo/coordenadas →
     Ver compromisso → Concluir atendimento (André sem registro) → Compromisso concluído.
   - Pauta → Consulta de autos (08:30): Ver aviso (Cobertura/Incidente/Alerta interno/WhatsApp
     simulado/Registrado, membros Pendente) → check-in/recibo → Concluir atendimento.
   - Financeiro (conferir "Lançamentos" em uma linha): abas Todos/Pagos; comprovante
     Diligência · Cartório (Compartilhar → chooser + aviso; Tirar dúvida no chat → rascunho;
     Solicitar por e-mail → protocolo PR-2026001; fila); resumo do dia (PR-2026002; repetir →
     "já existia uma solicitação"); detalhe da solicitação; pendência Audiência · Fórum BH.
   - Central de notificações: contador, abrir oferta/mensagem, Carregar mais, Marcar todas →
     Tudo em dia.
   - Chat (Atendimento geral): anexar PDF real de `/sdcard/Download/ezdoc_anexo_teste.pdf`
     (DocumentsUI) → bandeja com tamanho/remover → enviar → bolha; câmera (permissão CAMERA →
     app câmera → foto `foto-<ms>.jpg`) → enviar; digitar texto/teclado (B-21 abaixo).
   - Só no fim: Meu perfil → Sair da conta → confirmar → login Mariana de novo.
3. **Troca de usuário / estado limpo só quando for o teste:** all_logins (Pedro/Renata/Paulo/
   Bruna), T03 biometria, T02 versão, T06/T07 recuperação (WhatsApp) — aí sim logout/limpar.
4. **Presets mock (reinício preservando sessão, sem `pm clear`):**
   `adb shell am start -n br.com.ezdoc.audience/.MainActivity --es ezdoc_scenario <preset>`
   (ex.: `gps_outside`, `gps_denied`, `gps_off`, `chat_off`, `chat_fail`,
   `version_mismatch`, `version_policy_missing`, `version_unavailable`,
   `device_auth_cancel`, `device_auth_error`, `device_auth_unavailable`).
5. **Checagens de código antes de fechar:** `audit_static.py`, `contract_check.py`,
   `unit_inventory.py` (143 testes), `base_visual_check.py`.

## Dados do seed para não redescobrir

- Financeiro (Mariana): A receber R$ 330,00 (180 pendente Fórum BH + 150 pendente Online);
  Recebido R$ 480,00 (220 pago Diligência Cartório lançamento 302 + 260 pago Contagem).
- Ofertas iniciais: Audiência cível (19/12 15:00, R$ 170, Fórum Lafayette) e Diligência
  cartorária (20/12 09:30, R$ 210, Betim); histórico também tem Audiência trabalhista
  (21/12 10:00, R$ 240, Expirada).
- Eventos de hoje (18/12): Audiência de instrução 08:00 (online, ata pendente), Consulta de
  autos 08:30 (presencial, alerta coletivo), Audiência de conciliação 09:00 (presencial),
  Audiência de mediação 09:10, Protocolo de petição 09:19. Ata pendente de ontem: Audiência
  de conciliação trabalhista 17/12 07:30.
- GPS simulado dentro do perímetro: 42 m do local, raio 300 m, precisão 5 m; coordenadas
  `-19.925314, -43.935838`.

## Pendência aberta desta rodada

- **B-21 (teclado)**: APK 12:49 já não fica em branco, mas o teclado ainda encolhe/empurra a
  UI porque `WindowInsets.safeDrawing` inclui o IME no `EzWindow.bottomInset`. Código já
  corrigido para usar `WindowInsets.systemBars` (IME só informativo em `imeInset`); falta
  rebuild. Reteste rápido após o rebuild: abrir chat → tocar no compositor → teclado aparece
  **por cima** e a UI não se move (bounds de topo/composer/nav iguais aos de teclado fechado,
  bottom nav atrás do teclado); digitar com `type`, fechar teclado (`key 4`), enviar; repetir
  no login.
