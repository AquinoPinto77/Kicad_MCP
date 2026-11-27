# Playbook de Engenharia Moderna de PCB (Fluxo Ponta a Ponta)

Este é o fluxo padrão que orquestra os **5 agentes especialistas** em `Agentes_Antigravity/`, usando **Konnect-EDA (`v0.15.0`)** como motor principal no KiCad 10 e **KiCad-AI-Assistant (`kcaa`)** como complemento de roteamento ponto-a-ponto e skills.

## Visão Geral do Pipeline (com Gates de Qualidade)

```text
[1. Requisitos]
      │
      ▼
[2. schematic-architect] ──► Gate 1: ERC = 0 erros + BOM/Footprints validados
      │
      ▼
[3. pcb-layout-engineer] ──► Sync PCB + Borda + Stackup + Net Classes + Placement
      │
      ▼
[4. pcb-router-engineer] ──► Sinais Críticos (PNS/A*) + Gerais (Freerouting/Manual) + Zonas GND
      │
      ▼
[5. pcb-qa-auditor]      ──► Gate 2 (Read-Only): DRC = 0 + Paridade + Auditoria Decoupling/Power
      │                      (Se falhar: retorna para Etapa 3 ou 4)
      ▼
[6. dfm-manufacturing]   ──► Gerbers + Drill + BOM (LCSC) + Pick&Place + STEP + PDF
```

## Regras de Ouro do Fluxo
1. **Nunca pular Gates**: Não sincronizar para PCB com erro de ERC; não gerar Gerbers com erro de DRC ou itens desconectados (`unconnected > 0`).
2. **Snapshots antes de mutações grandes**: Sempre salvar uma versão/checkpoint do projeto antes de autorouting ou refatorações grandes de placement.
3. **Economia de Contexto**:
   - Usar os toolsets sob demanda do `Konnect-EDA` (começar com o starter kit e ativar apenas a categoria da etapa atual).
   - Consultar os guias locais em `Repositorios GITHUB/KiCad-AI-Assistant-main/KiCad-AI-Assistant-main/kicad_plugin/skills/` apenas para a operação em curso.
4. **Atualização Contínua**: Todo erro inédito descoberto no ERC, DRC ou fabricação deve ser adicionado em `Documentação/licoes_aprendidas_projetos.md` para evoluir os agentes.
