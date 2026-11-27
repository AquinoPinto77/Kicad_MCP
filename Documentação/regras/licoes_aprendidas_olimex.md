# Lições Aprendidas em Hardware Real (Extraídas do OLINUXINO-master)

Este documento registra decisões reais de engenharia extraídas do histórico de revisões de produção da Olimex ([A64-OLinuXino](file:///c:/KICAD_ANTYGRAVITY/Projetos_Exemplos_IA/OLINUXINO-master/HARDWARE/A64-OLinuXino/README.md)), para que os agentes **não repitam erros clássicos de prototipagem**.

## 1. Alimentação Parasita via Interfaces Externas
- **Problema observado (Rev H)**: O sistema podia ser energizado de forma indesejada (parasita) através de uma porta externa conectada (HDMI), causando comportamento errático no boot/desligamento.
- **Regra para os agentes**: Toda interface externa que carrega pino de `5V` ou IO energizado (HDMI, USB-OTG, UART conectada a outro equipamento) precisa de diodo de bloqueio (ex.: `1N5819`) ou chaveamento adequado para impedir retorno de corrente para o barramento principal.

## 2. Proteção ESD em Interfaces de Campo / Rede
- **Problema observado (Rev H)**: Portas externas como Ethernet PHY e USB sofrem descargas eletrostáticas em uso real.
- **Regra para os agentes**: Incluir matriz de proteção TVS dedicada (ex.: `ESDS314DBVR` ou equivalente de baixa capacitância) o mais próximo possível do conector externo, antes do CI transceiver.

## 3. EMI em Sinais de Clock, eMMC e Ethernet PHY
- **Lições observadas (Rev E, F, G)**:
  - Substituir *ferrite beads* em série em certas linhas digitais por resistores série de `22 Ω` (`0402`) foi mais eficaz e previsível para reduzir emissões de EMI sem degradar o sinal.
  - Colocar resistores série próximos à fonte do sinal (e não na ponta distante) reduz o comprimento da linha não amortecida e melhora a integridade de sinal.
  - Posicionar o capacitor de filtro no lado correto da linha (ex.: `C198` no lado certo de `RGMII_RXCLK`) faz diferença real em alta velocidade.

## 4. Folga Furo-a-Furo (*Drill-to-Drill Clearance*)
- **Problema observado (Rev F)**: Furos muito próximos geram erros de fabricação/quebra de broca ou parede fina entre vias/pads.
- **Regra para os agentes**: Configurar explicitamente folga mínima `drill-to-drill` >= `12 mil` (`0.30 mm`) nas regras de DRC antes de finalizar o roteamento.

## 5. Aterramento de Blindagem Metálica (*EMI Shielding*)
- **Lição observada (Rev F)**: Ao prever blindagem metálica (*metal shield can*) sobre blocos de RF/CPU, abrir a máscara de solda (*solder mask opening*) nos polígonos de `GND` no Top/Bottom ao redor do perímetro da blindagem.

## 6. Conector na Borda e Montagem Mecânica
- **Lição observada (Rev H)**: Ajustar posição do conector HDMI (`20 mils` para dentro da placa) e corrigir *cream/paste layer* + origem do slot MicroSD.
- **Regra para os agentes**: Sempre conferir o alinhamento mecânico do conector com `Edge.Cuts` (se o corpo deve ficar rente à borda ou projetado para fora) e validar a camada de pasta (`F.Paste`) em footprints SMD customizados.

## 7. Serigrafia Clara para Debug e Montagem
- **Lições observadas (Rev D, E, H)**:
  - Adicionar labels de `TX`, `RX`, `GND` na serigrafia do conector UART (inclusive no Bottom se acessível por baixo).
  - Conferir se labels de LEDs (`PWRLED`, `CHGLED`) e resistores próximos não estão trocados ou ambíguos.
  - Renomear test pads para nomes funcionais reais (ex.: `DDR-VCC` em vez de tensão fixa `1.5V` quando a memória pode operar em `1.35V`/`1.5V`).
