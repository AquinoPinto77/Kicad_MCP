# Lições Avançadas: RF, FPGA, STM32 e Alta Densidade

Extraído diretamente dos projetos reais em KiCad moderno baixados em `Projetos_Exemplos_IA/`:
- **[Glasgow revD1](file:///c:/KICAD_ANTYGRAVITY/Projetos_Exemplos_IA/Glasgow/hardware/boards/glasgow/revD1/glasgow.kicad_pro)** — KiCad **10.0** nativo (6 camadas, 598 nets, 9 folhas `.kicad_sch`)
- **[HackRF One](file:///c:/KICAD_ANTYGRAVITY/Projetos_Exemplos_IA/HackRF/hardware/hackrf-one/hackrf-one.kicad_pro)** — 4 camadas RF/SDR (379 nets, 4 folhas `.kicad_sch`)
- **[HadesMicroJLCPCB](file:///c:/KICAD_ANTYGRAVITY/Projetos_Exemplos_IA/HadesFCS/Hardware/HadesMicroJLCPCB/HadesMicroJLCPCB.kicad_pcb)** — 4 camadas STM32 + IMU otimizada para JLCPCB (61 nets)

---

## 1. Comparativo Real de Regras de Fabricação (Extraído dos `.kicad_pro`)

| Projeto / Classe | Camadas | `min_trace` | `min_clearance` | `min_via` (Pad/Furo) | `hole_to_hole` | Par Diferencial (`W / Gap`) |
|---|---|---|---|---|---|---|
| **Glasgow revD1** (FPGA BGA / 6L) | 6 | `0.09 mm` | `0.09 mm` (`0.10` padrão) | `0.30 / 0.20 mm` (`0.45 / 0.30` padrão) | `0.25 mm` | `0.20 / 0.25 mm` |
| **HackRF One** (RF / 4L) | 4 | `0.127 mm` (5 mil) | `0.127 mm` (5 mil) | `0.4572 / 0.254 mm` (18/10 mil) | `0.254 mm` (10 mil) | `0.2032 / 0.127 mm` (8/5 mil) |
| **Nossa Base Segura (2L/4L JLCPCB)** | 2–4 | `0.15 mm` | `0.15 mm` | `0.60 / 0.30 mm` | `0.30 mm` | Calcular conforme stackup |

> **Regra para os agentes**: Só descer para `0.09 mm` / via `0.30/0.20 mm` (estilo `Glasgow revD1`) quando houver **BGA de passo fino** e processo 4–6 camadas compatível. Para placas comuns de MCU/sensores, manter o mínimo de `0.15 mm` e via `0.60/0.30 mm`.

---

## 2. Arquitetura Modular de Esquemático (KiCad 10 Moderno)

Tanto o **Glasgow revD1** quanto o **HackRF One** são **exemplos modernos em `.kicad_sch`** que os agentes podem abrir 100% pelo MCP `konnect`:
- **Glasgow revD1 (9 folhas)**: `glasgow.kicad_sch` (raiz) → `power` + `fpga` + `usb` + `ram_lvds` + `level_shifters` + `io_buffer` + `adc`.
- **HackRF One (4 folhas)**: `hackrf-one.kicad_sch` (raiz) → `frontend` (RF) + `baseband` (ADC/DAC) + `mcu`.

**Lição prática**: Separar fisicamente **RF / Analógico sensível (`frontend` / `adc`)** de **Digital rápido (`fpga` / `mcu` / `usb`)** e **Potência (`power`)** tanto nas folhas do esquemático quanto nas regiões da PCB!

---

## 3. Diretivas para RF, USB High-Speed e MCU + IMU
- **RF (`HackRF One`)**:
  - 4 camadas com planos de referência contínuos sob linhas RF e de clock.
  - Blindagem física e separação clara entre estágio de entrada RF (*frontend*), banda base e microcontrolador.
- **FPGA / USB HS / LVDS (`Glasgow revD1`)**:
  - Pares diferenciais acoplados (`0.20 mm` largura / `0.25 mm` gap no stackup de 6 camadas).
  - *Level shifters* e bancos de I/O isolados por domínio de tensão.
- **Controladores de Voo / MCU + IMU (`HadesMicroJLCPCB`)**:
  - Placa 4 camadas compacta seguindo restrições padrão da JLCPCB, isolando ruído de alimentação chaveada dos sensores inerciais (IMU).
  - **Padrão visual observado**: 4 furos M3 nos cantos arredondados cercados por vias de costura, MCU centralizado, cristal colado ao lado do MCU, capacitores de desacoplamento encostados em cada face do chip e conectores nas bordas com serigrafia limpa.

## 4. Padrões Visuais de Layout Observados nas Renderizações 3D
- **Anel de Blindagem RF (`HackRF One`)**: Contorno com abertura de máscara de solda + vias de costura ao redor do bloco RF e MCU a 45° para encurtar barramentos.
- **Keepout de Antena PCB (`A64-OLinuXino`)**: Manter área livre de cobre sob antenas impressas na borda da placa.
- **Isolamento de Potência/Relés (`CIAA-NXP`)**: Agrupar relés e bornes de campo em bordas/quadrantes dedicados, separados da lógica central.
