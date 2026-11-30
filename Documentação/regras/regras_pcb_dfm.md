?# Regras de Engenharia para PCB & DFM (KiCad)

Estas regras guiam os agentes `pcb-layout-engineer`, `pcb-router-engineer`, `pcb-qa-auditor` e `dfm-manufacturing-engineer`.

## 1. Regras Gerais de Fabricação (Padrão Seguro JLCPCB / Fábricas Comuns)

Salvo especificação de processo HDI/avançado, adotar limites conservadores para garantir alto rendimento e baixo custo:

| Parâmetro | Mínimo Absoluto (2-4 camadas padrão) | Recomendado (Segurança DFM) |
| --- | --- | --- |
| Largura de trilha (sinal) | `0.127 mm` (5 mil) | `0.15 mm` – `0.20 mm` (6–8 mil) |
| Folga entre trilhas (*clearance*) | `0.127 mm` (5 mil) | `0.15 mm` – `0.20 mm` |
| Via padrão (diâmetro / furo) | `0.45 mm / 0.20 mm` | `0.60 mm / 0.30 mm` (ou `0.75/0.40`) |
| Via de potência / GND | `0.60 mm / 0.30 mm` | `0.75 mm / 0.40 mm` ou `0.90 mm / 0.60 mm` |
| Folga trilha → borda (`Edge.Cuts`) | `0.30 mm` | `0.50 mm` |
| Folga furo → furo (*drill-to-drill*) | `0.30 mm` (12 mil) | `0.50 mm` |
| Folga zona de cobre (`zone_clearance`) | `0.20 mm` | `0.25 mm` – `0.30 mm` |

> **Limites Oficiais JLCPCB (`1 oz`)**:
>
> - **1–2 camadas**: trilha/folga mín. `0.10 mm` (4 mil), annular ring rec. `≥ 0.25 mm` (mín. `0.18 mm`).
> - **4+ camadas**: trilha/folga mín. `0.09 mm` (3.5 mil), annular ring rec. `≥ 0.20 mm` (mín. `0.15 mm`).
> - **2 oz cobre**: mín. `0.16 mm` (2L) / `0.15 mm` (4+L).
> - **Furos**: broca mecânica mín. `0.15 mm` (recomendado `≥ 0.20 mm`, passos de `0.05 mm`); NPTH mín. `≥ 0.45 mm` de margem.
> - **Referência Olimex (`A64-OLinuXino` Rev H)**: Em placa de 6 camadas, usou `trace_min = 0.1066 mm`, `zone_clearance = 0.254 mm` e vias `0.45/0.3` até `0.9/0.6`. Para placas de estudo/freelance de 2 ou 4 camadas, manter os valores **Recomendados** (`>= 0.15 mm`, via `0.60/0.30 mm`) garante rendimento máximo sem custo extra.

## 2. Stackup Recomendado

- **2 Camadas**: `F.Cu` (Sinais + Alimentação roteada) / `B.Cu` (Plano de `GND` o mais contínuo possível + cruzamentos curtos).
- **4 Camadas (Padrão Moderno para MCU/USB/RF)**:
  - `F.Cu`: Sinais + componentes principais
  - `In1.Cu`: **Plano sólido de `GND`** (sem cortes sob sinais rápidos!)
  - `In2.Cu`: Planos/ilhas de alimentação (`+3V3`, `+5V`)
  - `B.Cu`: Sinais secundários / retorno

## 3. Posicionamento (*Placement*)

- **Ordem de prioridade**:
  1. Borda da placa (`Edge.Cuts`) e furos de fixação (*mounting holes*) com folga mecânica.
  2. Conectores externos (USB, alimentação, headers, antenas) ancorados nas bordas corretas.
  3. CIs principais (MCU, PMIC/Reguladores, Transceivers) agrupados por fluxo lógico de sinal.
  4. **Capacitores de desacoplamento**: colados ao pino `VDD` e com via direta para o plano de `GND`.
  5. **Cristais / Osciladores**: o mais próximo possível dos pinos do MCU, sem trilhas de outros sinais passando por baixo; cercados por `GND` (*guard ring*).
  6. **Fontes chaveadas (Buck/Boost)**: loop de alta corrente (`CIN` → `SW` → `L` → `COUT`) mínimo e compacto; manter sinais analógicos/sensíveis afastados do nó `SW`.
- **Sem sobreposição de Courtyards**: Zero colisão entre `F.CrtYd` / `B.CrtYd` de footprints.

## 4. Roteamento (*Routing*)

- **Ângulos**: Apenas `45°` (nunca `90°` agudos em trilhas de sinal ou alta frequência).
- **Ordem de roteamento**:
  1. Pares diferenciais (USB, Ethernet, HDMI, MIPI) — roteamento acoplado, mesmo comprimento e sobre plano de referência contínuo.
  2. Clocks e sinais rápidos (SPI, SDIO/eMMC, I2S).
  3. Alimentação (largura dimensionada pela corrente; nunca usar trilha fina de `0.15 mm` para alimentar a placa toda).
  4. Sinais gerais de baixa velocidade (GPIO, I2C, UART, LEDs).
- **Proibido cruzar fendas no plano de referência**: Nunca passar sinal rápido ou diferencial por cima de uma divisão no plano de `GND` subjacente.
- **Vias de costura (*GND stitching vias*)**: Adicionar vias ligando planos de `GND` em regiões de retorno de sinal, perto de conectores e ao redor de blocos RF.

## 5. Zonas de Cobre, Serigrafia e Máscara

- **Zonas preenchidas**: Sempre executar `refill_zones` antes do DRC final e exportação. Remover ilhas isoladas (*dead copper*) se não forem conectadas a `GND`.
- **Serigrafia (`Silkscreen`)**:
  - Nenhum texto (`F.SilkS` / `B.SilkS`) sobre pads expostos ou furos.
  - Identificar claramente polaridade de diodos/capacitores, pino 1 de CIs/conectores, pinagem de headers (ex.: `TX`, `RX`, `GND`, `3V3`), nome e revisão da placa.

## 6. Gate de Saída (Obrigatório)

- **DRC = 0 erros** via `kicad-cli` (incluindo *unconnected items* = 0 e *schematic parity* = OK).
