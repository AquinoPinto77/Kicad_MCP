# Índice de Projetos de Referência (`OLINUXINO-master`)

> **Importante para os agentes**: Os projetos abaixo estão salvos em `C:\KICAD_ANTYGRAVITY\Projetos_Exemplos_IA\OLINUXINO-master\HARDWARE\` e foram criados originalmente no KiCad 5 (`.sch` / `.pro` legados + `.kicad_pcb`). **Use-os como referência de arquitetura, stackup, modularidade e lições de hardware**, não copie arquivos `.sch` legados diretamente para projetos KiCad 10.

## Projetos Principais para Consulta

| Projeto | Caminho Relativo (`HARDWARE/...`) | O que consultar nele |
|---|---|---|
| **A64-OLinuXino (Rev H)** | `A64-OLinuXino/1. Latest hardware revision` | Placa 6 camadas (`F.Cu/In1/In2/In3/In4/B.Cu`), 459 componentes, 448 nets. Referência de: divisão modular em 4 folhas, proteção HDMI/TVS Ethernet, EMI em eMMC/clock, stackup e changelog completo (`A64-OLinuXino/README.md`). |
| **A20-OLinuXino-LIME2** | `A20-OLinuXino-LIME2` | Referência de placa SoC ARM com Ethernet Gigabit, SATA, HDMI, PMIC e gerenciamento de energia com bateria. |
| **A10-OLinuXino-LIME** | `A10-OLinuXino-LIME` | Referência compacta de roteamento denso com DDR3, USB, HDMI e conectores de expansão. |
| **H3-OLinuXino** | `H3-OLinuXino` | Referência de SBC compacto com USB, Ethernet e alimentação. |
| **LCD-DRIVER** | `LCDs/LCD-DRIVER` | Referência excelente de placa menor/periférica (conversores/driver de display) e evolução entre revisões B → C → D. |
| **Lime2-SATA** | `Lime2-SATA` | Referência de placa de extensão / interface de alta velocidade (pares diferenciais SATA e conectores). |
| **RT5350F-OLinuXino** | `RT5350F-OLinuXino` | Referência de roteamento RF / Wi-Fi e Ethernet em placa compacta. |
| **iMX233-OLinuXino-NANO / Mini** | `iMX233-OLinuXino-NANO` | Referência de placa minimalista e de baixo custo com poucos componentes. |

## Como o Agente Deve Usar Este Índice
1. Identifique qual domínio do seu projeto atual se aproxima de uma referência acima (ex.: alimentação + bateria, RF/antena, alta velocidade/diferencial, placa periférica simples).
2. Leia primeiro o `README.md` da pasta escolhida (se existir) para absorver as correções de revisão.
3. Inspecione o `.kicad_pcb` apenas para consultar **regras de setup, stackup, larguras de trilha, vias e organização espacial** — nunca carregue o arquivo inteiro de milhões de bytes na janela de contexto.
