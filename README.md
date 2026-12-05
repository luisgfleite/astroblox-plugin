# AstroBlox para Codex e Claude Code

Crie **VFX, modelos 3D, interfaces animadas, animações R15, efeitos sonoros e músicas** para Roblox a partir de uma descrição, e instale tudo no Roblox Studio pelo seu agente.

Versão 1.11.0 · [astroblox.site](https://astroblox.site)

## Instalar com um comando

Instala ou atualiza o plugin no Claude Code (inclusive o do app Claude) e no Codex, confere o Git e o Node.js e liga a atualização automática no Claude Code.

Windows (PowerShell):

```powershell
irm https://astroblox.site/instalar.ps1 | iex
```

macOS e Linux:

```bash
curl -fsSL https://astroblox.site/instalar.sh | sh
```

## Instalar no Codex

```bash
codex plugin marketplace add luisgfleite/astroblox-plugin
codex plugin add astroblox@astroblox
```

## Instalar no Claude Code

```
/plugin marketplace add luisgfleite/astroblox-plugin
/plugin install astroblox@astroblox
```

## Começar

1. Peça algo ao agente, por exemplo: *"crie uma aura de fogo azul para o meu personagem"*.
2. O agente mostra um código de 8 letras. Aprove em [astroblox.site/conectar](https://astroblox.site/conectar) com a sua conta AstroBlox.
3. Veja o orçamento em créditos, aprove e o agente gera e instala no Studio (ative o servidor MCP do Roblox Studio em **Assistant → Manage MCP Servers**).

Presets do catálogo são gratuitos. Gerações originais usam os créditos do seu plano: [planos](https://astroblox.site/#planos) · [guia completo](https://astroblox.site/guia).

## Atualizar

Rode de novo o comando de instalação e feche e abra o agente. À mão:

```bash
codex plugin marketplace upgrade astroblox
claude plugin update astroblox@astroblox
```

Dentro do Claude Code: `/plugin` → Installed → astroblox → Update now. `/plugin marketplace update` sozinho só atualiza a lista, não o plugin. O agente avisa quando sai uma versão nova.

---
O uso do AstroBlox segue os [Termos de uso](https://astroblox.site/termos). Veja [LICENSE](plugins/astroblox/LICENSE).
