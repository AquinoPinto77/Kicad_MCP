# Regras de Engenharia para Esquemático (KiCad)

Estas regras são **obrigatórias** para o agente `schematic-architect` e auditadas pelo `pcb-qa-auditor`.

## 1. Arquitetura e Organização
- **Regra Visual (Legibilidade Obrigatória)**:
  - **Sempre usar fios reais (`wires`)** para ligar componentes próximos (ex.: capacitores de carga do MAX3232, barramento de entrada `5V`, resistores série `R8`/`R9`, pinos de GND de conectores).
  - **Sempre usar símbolos de potência (`power:+5V`, `power:+3V3`, `power:GND`)** em vez de repetir texto de `net_label` em cada pino.
  - **Folga de símbolos de potência**: `PWR_FLAG` em trilhos positivos (`+5V`, `+3V3`) deve ser ligado por um fio ou rotacionado `180°` (nunca na mesma coordenada de `+5V`/`+3V3`). Símbolos `GND` devem ter pelo menos `7.62 mm` livres abaixo para não encostar em fios ou labels vizinhos.
  - **Espaçamento mínimo**: Manter pelo menos `15–20 mm` de folga entre passivos e o corpo de CIs/conectores para **nenhum texto/label encostar no corpo do componente**.
  - **Revisão visual obrigatória**: Após `ERC = 0`, exportar/renderizar o esquemático e verificar visualmente se não há texto ou símbolo encavalado antes de aprovar.
- **Folhas hierárquicas por domínio**: Projetos com mais de 1 bloco funcional devem ser divididos em folhas hierárquicas claras (ex.: `Power_Supply`, `MCU_Core`, `Interfaces_USB_Comms`, `Sensors_IO`), seguindo o padrão modular observado no `A64-OLinuXino`.
- **Nomenclatura explícita de Nets**:
  - Alimentação: `+5V_IN`, `+5V`, `+3V3`, `+1V8`, `GND`, `GNDA` (nunca deixar trilhas de potência como `Net-(U1-Pad1)`).
  - Sinais diferenciais: sufixo `_P` e `_N` (ex.: `USB_D_P`, `USB_D_N`, `ETH_TX_P`, `ETH_TX_N`).
  - Barramentos e I/O: nomes funcionais claros (`I2C1_SDA`, `I2C1_SCL`, `SPI0_MOSI`, `UART0_TX`).
- **Sem conexões implícitas ambíguas**: Todo pino não utilizado de um CI deve receber explicitamente uma flag `No-Connect` (`X`), exceto se conectado a um pull-up/pull-down ou GND conforme datasheet.

## 2. Alimentação e Desacoplamento
- **Desacoplamento por pino de alimentação**: Cada pino `VDD` / `VCC` / `AVDD` de CIs digitais e analógicos deve ter **1 capacitor cerâmico de 100 nF** (X7R/X5R, tensão >= 2x a nominal) o mais próximo possível do pino.
- **Capacitor Bulk**: Toda entrada de alimentação da placa e saída de regulador (LDO/Buck) deve ter capacitor bulk (ex.: `10 µF` a `47 µF`) conforme especificado no datasheet do regulador.
- **Proteção contra alimentação parasita e inversão**:
  - Interfaces externas com alimentação própria (ex.: HDMI, USB-OTG, UART externa) devem prever diodo Schottky/ideal ou bloqueio para não energizar a placa parasitariamente (lição aprendida da Olimex `A64-OLinuXino` Rev H).
  - Entrada DC principal deve ter proteção contra inversão de polaridade e sobrecorrente/ESD quando aplicável.

## 3. Proteções e Integridade de Sinal
- **ESD/TVS em todas as portas externas**: Portas USB, Ethernet, HDMI, botões expostos e conectores de campo devem incluir diodos TVS adequados à velocidade do barramento (baixa capacitância para USB/Ethernet).
- **Pull-ups e Pull-downs**:
  - Barramentos I2C (`SDA`, `SCL`): pull-ups obrigatórios (tipicamente `2.2 kΩ` a `4.7 kΩ` para 3.3 V).
  - Pinos críticos de boot/reset (`BOOT0`, `NRST`, `EN`): estado definido por resistor de pull-up/pull-down; nunca flutuantes.
- **Resistores série de amortecimento / EMI**: Em linhas de clock rápido, SPI/eMMC ou TX Ethernet, considerar resistores série `22 Ω` a `33 Ω` próximos à fonte do sinal para controle de borda e EMI.
- **Test Points e Debug**: Incluir `GND` e sinais principais (`3V3`, `5V`, `TX/RX`, `SWDIO/SWCLK`) em test points ou header de debug acessível.

## 4. Seleção de Componentes (BOM Saudável)
- **Footprints padronizados e reais**: Priorizar pacotes SMD comuns (`0603` ou `0402` para passivos; evitar `0201` salvo extrema necessidade de densidade).
- **Disponibilidade**: Sempre que possível, validar part numbers (ex.: LCSC/JLCPCB) e evitar componentes obsoletos ou sem estoque.
- **Valores completos nos símbolos**: Todo símbolo deve ter `Reference`, `Value` (com tolerância/tensão quando crítico, ex. `100nF/16V`), e `Footprint` preenchido antes de gerar o netlist/PCB.

## 5. Gate de Saída (Obrigatório)
- **ERC = 0 erros** via `kicad-cli` (ou tool `run_erc`).
- Avisos (*warnings*) residuais devem ser justificados explicitamente antes de sincronizar para a PCB.

## 6. Protocolo Obrigatório de Reconstrução a partir de PDF ou Imagem
Sempre que um esquemático for fornecido por **PDF ou imagem** para reconstrução no KiCad:
1. **Etapa 1 — Transcrição antes de desenhar (PROIBIDO desenhar ou inventar conexões antes da aprovação)**:
   - Se for imagem, rodar primeiro `scripts/recortar_imagem.ps1` para ampliar os blocos.
   - Produzir:
     1. **Lista de componentes**: referência, valor ou código, tipo e página.
     2. **Tabela de conexões em CSV** (`tabela_conexoes.csv` na pasta do projeto): colunas `Componente,Valor_Codigo,Pino,Nome_Pino,Rede_ou_Destino,Status,Observacao_Usuario` para edição/conferência direta do usuário.
     3. **Lista de alimentação, terra, junções, cruzamentos e pinos sem conexão**.
     4. **Lista de trechos duvidosos ou ilegíveis**, com página e localização aproximada.
   - Marcar cada conclusão como **`CONFIRMADA`**, **`DÚVIDA`** ou **`ILEGÍVEL`**.
   - **Não** deduzir conexão apenas por ser comum; **não** inventar números de pinos ou valores; se não der para distinguir cruzamento de junção, **perguntar antes de continuar**.
   - **Parar e aguardar conferência/aprovação do usuário** antes de recriar no KiCad.
2. **Etapa 2 — Reconstrução e Validação Pós-Aprovação**:
   - Recriar o esquemático no KiCad fielmente.
   - Conferir os pinos com os **datasheets dos componentes exatos**.
   - Rodar `ERC` (`run_erc`) + `scripts/auditar_esquematico.py`.
   - Exportar PDF/imagem e **comparar visualmente** o esquemático renderizado com o PDF/imagem original.
   - Listar todas as diferenças e pendências; **nunca declarar o circuito correto ou pronto para fabricação apenas porque o ERC passou**.
