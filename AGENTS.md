# Instruções Permanentes do Workspace (`KICAD_ANTYGRAVITY`)

Este workspace é dedicado ao desenvolvimento profissional de placas de circuito impresso (PCB) no **KiCad 10**, usando o servidor MCP **`konnect`** (`Konnect-EDA v0.15.0`) e um time de **5 agentes especialistas**.

## 1. Fluxo Obrigatório em Toda Nova Tarefa de PCB
Antes de criar ou editar qualquer esquemático ou PCB, consulte e siga:
1. **Playbook**: `Documentação/playbook_engenharia_pcb.md`
2. **Regras de Esquemático (inclui regras visuais de fios/símbolos)**: `Documentação/regras/regras_esquematico.md`
3. **Regras de PCB & DFM**: `Documentação/regras/regras_pcb_dfm.md`
4. **Tabela de Corrente, Vias e DRC**: `Documentação/regras/tabela_corrente_vias_drc.md`
5. **Lições de Projetos Reais**:
   - `Documentação/regras/licoes_aprendidas_olimex.md` (A64-OLinuXino)
   - `Documentação/regras/licoes_industriais_ciaa.md` (CIAA-NXP)
   - `Documentação/regras/licoes_avancadas_rf_fpga_mcu.md` (Glasgow, HackRF, HadesMicro)

## 2. Agentes Especialistas (`Agentes_Antigravity/`)
Execute cada projeto respeitando os papéis e gates em `Agentes_Antigravity/`:
- `01_schematic_architect.md` → Gate 1: `ERC = 0` + `scripts/auditar_esquematico.py` + revisão visual obrigatória
- `02_pcb_layout_engineer.md` → Sync + Borda + Stackup + Net Classes + Placement
- `03_pcb_router_engineer.md` → Roteamento crítico + Zonas GND
- `04_pcb_qa_auditor.md` → Auditoria independente (modo somente leitura) → Gate 2: `DRC = 0`
- `05_dfm_manufacturing_engineer.md` → Gerbers, Drill, BOM (LCSC), CPL, STEP e PDFs

## 3. Projetos de Referência Locais (`Projetos_Exemplos_IA/`)
- `Glasgow/hardware/boards/glasgow/revD1/` (KiCad 10.0 nativo, 6 camadas FPGA/USB HS)
- `HackRF/hardware/hackrf-one/` (KiCad moderno, 4 camadas RF com blindagem)
- `HadesFCS/Hardware/HadesMicroJLCPCB/` (4 camadas STM32 + IMU JLCPCB)
- `CIAA-Hardware/PCB/NXP/` (4 camadas industrial 24V/opto/RS-485/CAN/relés)
- `OLINUXINO-master/HARDWARE/` (A64-OLinuXino 6 camadas, LCD-DRIVER 2 camadas)

## 4. Ferramentas Ativas
- **MCP Principal (EDA & Layout)**: `konnect` (`C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\bin\konnect.exe`)
- **MCP de Componentes & Estoque**: `pcbparts` (`https://pcbparts.dev/mcp` / `Averyy/pcbparts-mcp`) para busca paramétrica JLCPCB, cotação, pinouts e circuitos de referência
- **KiCad CLI**: `C:\Program Files\KiCad\10.0\bin\kicad-cli.exe` (`10.0.8`)
- **Skills Instaladas**: `C:\Users\Stone\.agents\skills\` (`konnect`, `kicad-schematic`, `kicad-pcb`, `kicad-manufacture`, `kicad-review`, `kicad-library`)
- **Projetos do Usuário**: Salvar sempre em `Projetos/`
