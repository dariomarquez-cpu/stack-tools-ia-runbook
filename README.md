# Stack de herramientas para integrar la IA en el flujo de desarrollos de software

Runbook paso a paso para instalar y configurar el stack de la charla
**"La IA Genera, el Desarrollador Responde"** (2026):

| Capa | Herramienta |
|---|---|
| Agente | OpenCode |
| Compresión de salida | Caveman |
| Compresión de terminal | RTK |
| Grafo AST local | TokenSave (`codebase-memory-mcp`) |
| Proxy y caché | Headroom |
| Especificaciones | OpenSpec |

> **Aviso:** esta es solo una guía de instalación. Puede contener errores o
> pasos desactualizados. Las herramientas cambian seguido: antes de instalar,
> revisá la última versión de cada una (ver sección "Verificar versiones
> nuevas" del RUNBOOK). Las versiones probadas están en la tabla de la
> sección inicial del RUNBOOK.

## Contenido

- [`RUNBOOK.md`](RUNBOOK.md) — guía completa: requisitos, instalación,
  configuración, verificación, problemas comunes, desinstalación y
  publicación en GitHub.
- [`scripts/verify-stack.sh`](scripts/verify-stack.sh) — verifica que cada
  herramienta quede instalada y conectada al agente.

## Inicio rápido

```bash
git clone https://github.com/dariomarquez-cpu/stack-tools-ia-runbook.git
cd stack-tools-ia-runbook
less RUNBOOK.md
bash scripts/verify-stack.sh
```

## Orden de instalación

```text
OpenCode → Caveman → RTK → TokenSave → Headroom → OpenSpec (por proyecto)
```

## Alcance

- Linux y macOS. En Windows se recomienda WSL2.
- Tiempo estimado: 25–40 minutos.
- Requiere una clave de API de un proveedor compatible con OpenAI o
  Anthropic.

## Licencia

MIT. Ver [`LICENSE`](LICENSE).
