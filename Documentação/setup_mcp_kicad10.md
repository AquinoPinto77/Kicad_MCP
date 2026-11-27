# Setup do Servidor MCP `konnect` (Konnect-EDA v0.15.0) + KiCad 10

## 1. O que já foi instalado e configurado
- **Repositório clonado**: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\repo`
- **Executável MCP (Rust)**: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\bin\konnect.exe` (`konnect 0.15.0`)
- **Pacote Plugin PCM para KiCad 10**: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\releases\konnect-pcm-v0.15.0-windows.zip`
- **Configuração MCP do Antigravity**: `C:\Users\Stone\.gemini\config\mcp_config.json` (servidor `"konnect"` já registrado)
- **KiCad 10 detectado**: `C:\Program Files\KiCad\10.0\bin\kicad-cli.exe` (`10.0.8`)

## 2. O que falta fazer no KiCad 10 (apenas 1 vez)
1. Abra o **KiCad 10**.
2. Vá em **Preferences → Plugins** e marque **Enable KiCad API** (isso habilita o socket IPC para os agentes editarem a PCB em tempo real com Undo/Redo).
3. *(Opcional/Recomendado)* Vá em **Plugin and Content Manager → Install from File...** e selecione:
   `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\releases\konnect-pcm-v0.15.0-windows.zip`
4. Reinicie o KiCad 10 (e abra uma nova conversa/recarregue o MCP no Antigravity se o servidor `konnect` ainda não aparecer listado).

## 3. Referências Úteis
- Catálogo completo das 228 tools: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\repo\tool-directory.md`
- Correções de CPL para JLCPCB: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\repo\docs\JLCPCB_CPL_CORRECTIONS.md`
- Troubleshooting oficial: `C:\KICAD_ANTYGRAVITY\Repositorios GITHUB\Konnect-EDA\repo\docs\TROUBLESHOOTING.md`
