# Agentes Especialistas em Desenvolvimento de PCB

Esta pasta contém as especificações (papéis, regras obrigatórias, ferramentas e checklists) dos **5 agentes especialistas** para projetos em KiCad 10.

## Time de Especialistas

1. **[01_schematic_architect.md](01_schematic_architect.md)** — Arquitetura eletrônica, seleção de peças (JLCPCB/LCSC), esquemático modular e Gate 1 (`ERC = 0`).
2. **[02_pcb_layout_engineer.md](02_pcb_layout_engineer.md)** — Borda (`Edge.Cuts`), stackup, `net classes`, regras de folga/creepage e posicionamento (*placement*) por blocos.
3. **[03_pcb_router_engineer.md](03_pcb_router_engineer.md)** — Roteamento de sinais críticos/diferenciais, alimentação, autorouting seletivo e planos/zonas de cobre.
4. **[04_pcb_qa_auditor.md](04_pcb_qa_auditor.md)** — Auditoria independente em modo **somente leitura** (Gate 2: `DRC = 0`, paridade, desacoplamento, alimentação e retorno).
5. **[05_dfm_manufacturing_engineer.md](05_dfm_manufacturing_engineer.md)** — Verificação final de DFM e geração do pacote completo de fabricação (Gerbers, Drill, BOM, Pick & Place, STEP, PDF).

## Base de Conhecimento Compartilhada
Todos os agentes devem consultar antes de agir:
- [Playbook de Engenharia PCB](../Documentação/playbook_engenharia_pcb.md)
- [Regras de Esquemático](../Documentação/regras/regras_esquematico.md)
- [Regras de PCB e DFM](../Documentação/regras/regras_pcb_dfm.md)
- [Lições Aprendidas (Olimex)](../Documentação/regras/licoes_aprendidas_olimex.md)
- [Lições Industriais (CIAA-NXP)](../Documentação/regras/licoes_industriais_ciaa.md)
- [Lições Avançadas: RF, FPGA e STM32](../Documentação/regras/licoes_avancadas_rf_fpga_mcu.md)
- [Tabela Corrente, Vias e DRC](../Documentação/regras/tabela_corrente_vias_drc.md)
- [Índice de Projetos de Referência](../Documentação/exemplos/indice_olinuxino.md)
