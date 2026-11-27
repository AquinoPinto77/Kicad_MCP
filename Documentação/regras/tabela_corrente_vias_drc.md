# Tabela Prática: Corrente, Trilhas, Vias e Regras de DRC (KiCad 10)

Guia quantitativo obrigatório para `pcb-layout-engineer` e `pcb-router-engineer`. **Nunca chutar largura de trilha ou tamanho de via.**

---

## 1. Largura de Trilha por Corrente (Cobre 1 oz / 35 µm, ΔT = 10 °C)

Valores baseados em **IPC-2221 / IPC-2152** para camadas externas (`F.Cu` / `B.Cu`).  
> **Regra de segurança**: Para **camadas internas (`In1.Cu` / `In2.Cu`)**, usar aproximadamente o **dobro da largura** (ou subir para cobre 2 oz), pois a dissipação térmica é menor.

| Corrente Máxima | Largura Mínima (`1 oz`, Externa) | Largura Recomendada (Segura) | Uso Típico |
|---|---|---|---|
| Até `0.3 A` | `0.15 mm` (6 mil) | `0.20 mm` (8 mil) | Sinais digitais, I2C, SPI, UART, GPIO |
| `0.5 A` | `0.25 mm` (10 mil) | `0.30 mm` (12 mil) | Alimentação local de sensores / LDO pequeno |
| `1.0 A` | `0.45 mm` (18 mil) | `0.50 mm` – `0.60 mm` | Barramento `+3V3` / `+5V` de placa MCU |
| `1.5 A` | `0.70 mm` (28 mil) | `0.80 mm` (32 mil) | USB-C / regulador médio |
| `2.0 A` | `0.95 mm` (38 mil) | `1.00 mm` – `1.20 mm` | Entrada `5V` / barramento principal |
| `3.0 A` | `1.50 mm` (60 mil) | `1.80 mm` – `2.00 mm` | Fontes Buck, drivers de motor pequenos |
| `5.0 A` | `2.70 mm` (106 mil) | `3.00 mm`+ *(ou plano/polígono)* | Potência alta (preferir **zona de cobre / polígono**) |

---

## 2. Medidas de Vias (Diâmetro Externo / Furo) e Capacidade de Corrente

| Tipo de Via | Pad / Furo (`mm`) | Corrente Segura por Via | Quando Usar |
|---|---|---|---|
| **Sinal compacto (HDI/BGA leve)** | `0.45 / 0.20` | `~0.6 A` | Somente quando faltar espaço (checar custo extra na fábrica; JLCPCB 4+ camadas aceita 0.20 mm, 2 camadas padrão cobra extra abaixo de 0.30 mm) |
| **Sinal padrão (JLCPCB 2 camadas grátis)** | `0.60 / 0.30` | `~1.0 A` | **Padrão recomendado** para sinais gerais e *GND stitching* |
| **Potência leve / Alimentação** | `0.75 / 0.40` | `~1.4 A` | Trilhas de `+3V3`, `+5V`, retorno de LDO |
| **Potência média / Alta** | `0.90 / 0.60` | `~2.0 A` | Barramentos de `1.5 A – 2 A` (**usar 2 a 4 vias em paralelo** para `>= 2 A`) |

> **Regra de ouro**: Se uma trilha de `2 A` ou `3 A` precisa trocar de camada, **nunca use apenas 1 via**. Coloque **2 a 4 vias em paralelo** (`0.75/0.40` ou `0.90/0.60`).

---

## 3. Folga (*Clearance*) e *Creepage* por Tensão (Net Classes)

| Tensão de Trabalho entre Nets | *Clearance* Mínimo Recomendado | Observação |
|---|---|---|
| `0 V – 15 V` (Lógica / 3.3V / 5V / 12V) | `0.15 mm` – `0.20 mm` | Padrão DFM seguro (`6–8 mil`) |
| `15 V – 30 V` (24V industrial) | `0.25 mm` – `0.30 mm` | Criar Net Class `PWR_24V` |
| `30 V – 50 V` (48V PoE / Bateria) | `0.50 mm` | Criar Net Class `PWR_48V` |
| `50 V – 100 V` | `0.80 mm` – `1.00 mm` | Aumentar também distância da borda |
| `> 100 V` / `110–230 VAC` (Rede elétrica) | `>= 2.5 mm` – `3.2 mm` (com *slots* se necessário) | **Obrigatório** consultar norma IPC-2221 / IEC 60950-62368 |

---

## 4. Valores Padrão de DRC para Configurar no KiCad via MCP (`konnect`)

Antes de rotear qualquer placa nova (2 ou 4 camadas padrão JLCPCB), o `pcb-layout-engineer` deve configurar via `set_design_rules` e `set_predefined_sizes`:

- **`set_design_rules` (mínimos globais do `.kicad_pro`)**:
  - `min_clearance`: `0.15` mm
  - `min_trace_width`: `0.15` mm
  - `min_via_size`: `0.60` mm
  - `min_via_drill`: `0.30` mm
  - `min_hole_to_hole`: `0.30` mm (12 mil — lição Olimex Rev F)
- **`set_predefined_sizes` (escada de trilhas e vias no editor)**:
  - `track_widths`: `[0.0, 0.15, 0.20, 0.25, 0.40, 0.50, 0.80, 1.00, 1.50, 2.00]`
  - `via_dimensions`: `[[0.0, 0.0], [0.60, 0.30], [0.75, 0.40], [0.90, 0.60]]`
- **Gate Final (`run_drc`)**:
  - `errors == 0`
  - `unconnected_items == 0`
  - `schematic_parity == true`
