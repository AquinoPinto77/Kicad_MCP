# Lições Industriais de Hardware (Extraídas do `CIAA-NXP`)

Referência real extraída de [ciaa-nxp.kicad_pcb](file:///c:/KICAD_ANTYGRAVITY/Projetos_Exemplos_IA/CIAA-Hardware/PCB/NXP/ciaa-nxp.kicad_pcb) (4 camadas, 443 componentes, 376 nets, 8.704 trilhas, 13 folhas hierárquicas).

## 1. Net Classes Industriais Reais (Padrão `CIAA-NXP`)

| Net Class | Largura de Trilha | Clearance | Via (Pad / Furo) | Aplicação |
|---|---|---|---|---|
| `Default` | `0.254 mm` (10 mil) | `0.2032 mm` (8 mil) | `0.635 / 0.254 mm` | Sinais lógicos gerais |
| `POWER-IN` (`+24V`) | `0.762 mm` (30 mil) | `0.2032 mm` | `0.635 / 0.254 mm` | Entrada industrial `24 V` |
| `POWER-OUT` (`+5V`) | `0.508 mm` (20 mil) | `0.2032 mm` | `0.635 / 0.254 mm` | Barramento `5 V` |
| `RS485-CAN` | `0.254 mm` (10 mil) | **`0.254 mm` (10 mil)** | `0.635 / 0.254 mm` | Barramentos diferenciais industriais |
| `Terminal Block` | `0.508 mm` (20 mil) | `0.2032 mm` | `0.635 / 0.254 mm` | Entradas digitais de campo |
| `USB` | `0.381 mm` (15 mil) | `0.2032 mm` | `0.635 / 0.254 mm` | Sinais USB |
| **Zonas de Cobre** | — | **`0.508 mm` (20 mil)** | — | Folga generosa contra curtos em campo |

## 2. Topologias de Proteção Industrial (Obrigatórias para Placas de Campo)

### A. Entrada de Alimentação `24 V` → `5 V` → `3.3 V` (`fuente.sch`)
- **Proteção de entrada**: Fusível rearmável **PTC** (`PTS18126V300`) + **TVS bidirecional** (`P6SMB33CA`) + diodos de proteção/inversão (`MURS360T3G` / Schottky `B540C-13-F`).
- **Regulação em 2 estágios**: Buck (`LM2596-5.0` com indutor `47 µH` e bulk `470 µF` / `330 µF`) para `5 V`, seguido de LDO (`NCP1117ST33T3G`) para `3.3 V` limpo de lógica/analógico.

### B. Entradas Digitais `24 V` (`din.sch`)
- **Isolação galvânica** com optoacopladores (ex.: `PS2805-4` bidirecional, permite entrada NPN/PNP).
- Resistores limitadores de corrente dimensionados (`2.2 kΩ` / `3.3 kΩ`) + LED indicador de estado por canal.

### C. Saídas Digitais & Relés (`dout.sch`)
- **Relés** (`G5V-2-DC5`) acionados por MOSFET/driver (`NDS7002A` / `MCP1416`) com **diodo flyback** (`LL4148`) obrigatório em paralelo com a bobina.
- **Fusível PTC** (`PTS12066V100`) em série nas saídas expostas a curto em campo.

### D. Barramentos RS-485 e CAN (`rsS485_rs232_can.sch`)
- **RS-485**: Transceiver (`SN65HVD1176DR`) + **TVS dedicado** (`PSD12C`) + resistores de polarização (*fail-safe*) e **jumper para resistor de terminação** (`120 Ω`).
- **CAN**: Transceiver (`TJA1040`) + **TVS dedicado de baixa capacitância** (`PESD1CAN`) + terminação *split* (`60 Ω + 60 Ω`) selecionável por jumper.

## 3. Organização Multi-Folhas (Padrão 13 Folhas)
Em projetos médios/grandes, separar **1 folha por subsistema**:
`Raiz` → `cpu` + `mem` + `fuente` + `din` + `dout` + `analog` + `analog_out` + `rs485_rs232_can` + `ethernet` + `usb_otg` + `gpio`.
