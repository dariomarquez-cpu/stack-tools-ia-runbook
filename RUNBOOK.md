# Stack de herramientas para integrar la IA en el flujo de desarrollos de software

Runbook de instalación y configuración del stack presentado en la charla
**"La IA Genera, el Desarrollador Responde"**: OpenCode como agente,
Caveman, RTK, TokenSave y Headroom como capas de compresión, y OpenSpec
como capa de especificación.

| Campo | Valor |
|---|---|
| Versión del runbook | 1.0 |
| Fecha de verificación | 2026-12-01 |
| Sistemas objetivo | Linux, macOS (Windows: WSL2 recomendado) |
| Tiempo estimado | 25–40 minutos |
| Nivel | Intermedio (manejo de terminal y variables de entorno) |

Versiones probadas al escribir esta guía, y la última versión publicada
al 2026-12-02:

| Herramienta | Probada | Última publicada |
|---|---|---|
| OpenCode | 2.4.3 | 2.4.3 (npm `@opencode/cli`) |
| Caveman | 5.1.0 | 5.1.0 |
| RTK | 1.0.1 | 1.3.0 |
| codebase-memory-mcp (TokenSave) | 0.9.0 | 0.12.1 |
| Headroom | 0.44.0 | 0.45.0 |
| OpenSpec | 1.14.1 | 2.2.0 (1.x en la prueba) |

> **Aviso:** esta es una guía de instalación, no una garantía. Puede tener
> errores, comandos que cambiaron o pasos incompletos. Las herramientas se
> actualizan seguido; verificá siempre la versión actual antes de instalar
> y revisá la documentación oficial enlazada al final. Si algo falla, mirá
> primero [Problemas comunes](#11-problemas-comunes).

### Verificar versiones nuevas

Antes de instalar, consultá la última versión de cada herramienta:

```bash
gh release view --repo sst/opencode --json tagName -q .tagName   # referencia de GitHub; OpenCode 2.x se instala con el script
npm view @opencode/cli version                                   # OpenCode 2.x
gh release view --repo JuliusBrussee/caveman --json tagName -q .tagName
gh release view --repo rtk-ai/rtk --json tagName -q .tagName
npm view codebase-memory-mcp version
gh release view --repo headroomlabs-ai/headroom --json tagName -q .tagName
npm view @fission-ai/openspec version                            # OpenSpec 2.x requiere Node 22.20+
```

Si una versión nueva cambió comandos o rutas, la sección correspondiente
de esta guía puede estar desactualizada.

---

## 0. Qué vas a instalar

El stack tiene cinco capas. Cada una ataca una fuga de contexto distinta.

| Capa | Herramienta | Qué hace | Repositorio |
|---|---|---|---|
| Agente | OpenCode | Host donde corren los agentes y las skills | `sst/opencode` |
| Salida | Caveman | Comprime las respuestas del modelo (sin tocar código) | `JuliusBrussee/caveman` |
| Terminal | RTK | Filtra `stdout`/`stderr` de comandos antes del contexto | `rtk-ai/rtk` |
| Descubrimiento | TokenSave (`codebase-memory-mcp`) | Grafo AST local: busca símbolos sin leer archivos enteros | `DeusData/codebase-memory-mcp` |
| Proxy | Headroom | Comprime payloads y alinea la caché de prompts | `headroomlabs-ai/headroom` |
| Especificación | OpenSpec | Specs versionadas junto al código, flujo `/opsx-*` | `Fission-AI/OpenSpec` |

Orden recomendado de instalación:

```text
OpenCode → Caveman → RTK → TokenSave → Headroom → OpenSpec (por proyecto)
```

OpenCode va primero porque las demás herramientas escriben configuración
en su directorio. OpenSpec va último porque se inicializa por repositorio,
no de forma global.

---

## 1. Requisitos previos

### 1.1 Software base

| Requisito | Versión mínima | Uso |
|---|---|---|
| `git` | 2.30+ | Clonar e inicializar repositorios |
| `curl` | cualquiera | Instaladores |
| Node.js | 18+ (22.20+ para OpenSpec 2.x vía npm) | Caveman, OpenSpec |
| Python | 3.10+ | Headroom |
| `uv` | última | Aislar Headroom en un entorno de herramientas |
| `ripgrep` (`rg`) | 11+ | Filtros de RTK y búsquedas |

Verificación rápida:

```bash
git --version
node --version
python3 --version
curl --version | head -1
rg --version | head -1
```

Si falta `ripgrep`:

```bash
# macOS
brew install ripgrep

# Debian / Ubuntu
sudo apt install ripgrep

# Fedora
sudo dnf install ripgrep
```

### 1.2 Instalar `uv` (gestor de herramientas Python)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Reiniciá la terminal y verificá:

```bash
uv --version
```

### 1.3 Windows

Usá **WSL2** con Ubuntu. Los instaladores de este runbook asumen shell
POSIX. Si trabajás en PowerShell nativo, solo Caveman, RTK y
codebase-memory-mcp tienen instalador propio para Windows; Headroom y
OpenSpec requieren pasos adicionales.

### 1.4 Clave de API del proveedor

Necesitás una clave de al menos un proveedor compatible con OpenAI o
Anthropic (OpenAI, Anthropic, DeepSeek, OpenRouter, etc.). Guardala en una
variable de entorno; **nunca** en un archivo que vayas a versionar.

Ejemplo para DeepSeek:

```bash
# Agregar a ~/.zshrc o ~/.bashrc
export DEEPSEEK_API_KEY="sk-..."
```

```bash
source ~/.zshrc   # o ~/.bashrc
```

---

## 2. Instalar OpenCode

### 2.1 Instalación

Opción recomendada (script oficial):

```bash
curl -fsSL https://opencode.ai/v2/install | bash
```

Alternativas:

```bash
# Homebrew
brew install anomalyco/tap/opencode-v2

# npm (requiere Node 18+)
npm install -g @opencode/cli
```

### 2.2 Verificación

```bash
opencode --version
```

Abrí el agente dentro de un proyecto:

```bash
cd ~/proyectos/mi-app
opencode
```

Dentro de la TUI, conectá el proveedor con `/connect` y elegí el modelo.
Salí con `Ctrl+C` o `/exit`.

### 2.3 Dónde vive la configuración

| Ruta | Contenido |
|---|---|
| `~/.config/opencode/opencode.json` | Servidores MCP y plugins |
| `~/.config/opencode/opencode.jsonc` | Proveedor y modelo por defecto |
| `~/.config/opencode/AGENTS.md` | Reglas globales que lee cada sesión |
| `~/.config/opencode/skills/` | Skills instaladas |
| `~/.config/opencode/plugins/` | Plugins instalados |

En OpenCode 2.x la clave de MCP es `mcp.servers`. En OpenCode 1.x era
`mcp.<nombre>`. Las secciones siguientes muestran ambas formas.

---

## 3. Instalar Caveman (compresión de salida)

Caveman elimina cortesías, recaps y prosa decorativa de las respuestas.
El código, los comandos y los errores quedan intactos.

### 3.1 Instalación

Instalador oficial, fijado a la versión 5.1.0:

```bash
curl -fsSL https://raw.githubusercontent.com/JuliusBrussee/caveman/v5.1.0/install.sh | bash
```

Instalación solo para OpenCode:

```bash
npx -y github:JuliusBrussee/caveman -- --only opencode
```

> En npm 12 o superior, `npx` bloquea paquetes de Git por defecto.
> Agregá `--allow-git=root`:
> `npx --allow-git=root -y github:JuliusBrussee/caveman -- --only opencode`.

El instalador hace tres cosas:

1. Copia las skills a `~/.config/opencode/skills/`.
2. Instala el plugin nativo en `~/.config/opencode/plugins/caveman/`.
3. Agrega el bloque caveman a `~/.config/opencode/AGENTS.md`.

### 3.2 Verificación

Abrí OpenCode y escribí:

```text
/caveman
```

La respuesta debe empezar por la conclusión, sin saludo ni cierre.
Comandos disponibles:

| Comando | Efecto |
|---|---|
| `/caveman` | Modo normal comprimido |
| `/ultracave` | Fragmentos, cada hecho una vez |
| `/megacave` | Chino clásico (文言文) |
| `/caveman-commit` | Mensaje de commit en formato Conventional Commits |
| `/caveman-review` | Revisión comprimida, un hallazgo por línea |
| `/caveman-help` | Tarjeta de referencia |
| `stop caveman` / `normal mode` | Volver a prosa normal |

### 3.3 Modo por defecto

Para que cada sesión nueva arranque en caveman:

```bash
mkdir -p ~/.config/caveman
cat > ~/.config/caveman/config.json <<'EOF'
{ "defaultMode": "caveman" }
EOF
```

Valores válidos: `caveman`, `ultracave`, `megacave`, `off`.

### 3.4 Desinstalar

```bash
npx -y github:JuliusBrussee/caveman -- --uninstall
```

---

## 4. Instalar RTK (compresión de terminal)

RTK intercepta comandos como `git status`, `cargo test` o `npm run build`
y entrega solo la señal: errores, resumen y líneas relevantes.

> **Aviso de nombre:** existen dos proyectos llamados `rtk`. Este es
> **Rust Token Killer** (`rtk-ai/rtk`), un proxy de tokens. El otro,
> `reachingforthejack/rtk`, genera tipos de Rust y no sirve para esto.
> Verificación: `rtk gain` debe mostrar el panel de ahorro.

### 4.1 Instalación

```bash
# Linux / macOS (instala en ~/.local/bin)
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/master/install.sh | sh

# Homebrew
brew install rtk-ai/tap/rtk

# Windows (PowerShell)
winget install rtk-ai.rtk
```

Si `~/.local/bin` no está en el `PATH`:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 4.2 Inicialización

Para Claude Code (global, todos los proyectos):

```bash
rtk init -g
```

Para OpenCode (instala además el plugin nativo):

```bash
rtk init -g --opencode
```

Para un solo proyecto, sin hook global:

```bash
cd ~/proyectos/mi-app
rtk init
```

Esto crea `.rtk/filters.toml` en el proyecto y una sección RTK en
`CLAUDE.md`.

### 4.3 Verificación

```bash
rtk --version     # debe imprimir rtk 1.x
rtk gain          # panel de ahorro acumulado
rtk gain --help   # opciones de reporte
```

Después de unos días de uso, `rtk gain` muestra tokens de entrada,
tokens de salida, tokens ahorrados y porcentaje por comando.

### 4.4 Filtros propios

Los filtros globales viven en `~/.config/rtk/filters.toml`. Los de
proyecto en `.rtk/filters.toml` y tienen prioridad.

```toml
schema_version = 1

[filters.mi-herramienta]
description = "Compacta la salida de mi-herramienta"
match_command = "^mi-herramienta\\b"
strip_ansi = true
strip_lines_matching = ["^\\s*$", "^\\s*INFO\\b"]
max_lines = 40
```

### 4.5 Desinstalar

```bash
rtk init -g --uninstall
brew uninstall rtk        # o: rm ~/.local/bin/rtk
```

---

## 5. Instalar TokenSave (grafo AST local)

TokenSave es el nombre que usa la charla para **codebase-memory-mcp**: un
servidor MCP que indexa el repositorio en un grafo SQLite local (símbolos,
llamadas, rutas, dependencias) y responde consultas exactas en lugar de
leer archivos completos.

### 5.1 Instalación

macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.sh | bash
```

Windows (PowerShell):

```powershell
Invoke-WebRequest -Uri https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.ps1 -OutFile install.ps1
.\install.ps1
```

Alternativas:

```bash
pip install codebase-memory-mcp
# o
npm install -g codebase-memory-mcp
```

### 5.2 Configurar el agente

El instalador detecta OpenCode, Claude Code, Codex y otros clientes. Para
revisar o repetir la configuración:

```bash
codebase-memory-mcp install
```

Flags útiles:

| Flag | Efecto |
|---|---|
| `-y` | Acepta todos los clientes detectados |
| `--no-hooks` | Registra el MCP sin hooks de sesión |
| `--hooks` | Reactiva los hooks |
| `--dry-run` | Muestra qué escribiría, sin cambios |

### 5.3 Configuración manual para OpenCode

Si preferís no usar el instalador, agregá el servidor a
`~/.config/opencode/opencode.json`.

OpenCode 2.x:

```json
{
  "mcp": {
    "servers": {
      "codebase-memory-mcp": {
        "type": "local",
        "command": ["/home/TU_USUARIO/.local/bin/codebase-memory-mcp"]
      }
    }
  }
}
```

OpenCode 1.x:

```json
{
  "mcp": {
    "codebase-memory-mcp": {
      "type": "local",
      "command": ["/home/TU_USUARIO/.local/bin/codebase-memory-mcp"]
    }
  }
}
```

Reemplazá la ruta por la salida de:

```bash
which codebase-memory-mcp
```

### 5.4 Indexar el proyecto

Reiniciá OpenCode y pedile en lenguaje natural:

```text
Index this project
```

O usá la herramienta MCP `index_repository`. El índice queda en
`~/.cache/codebase-memory-mcp/`.

Herramientas que expone el servidor:

| Herramienta | Para qué |
|---|---|
| `search_graph` | Buscar funciones, clases, rutas por patrón |
| `trace_path` | Ver quién llama o qué llama una función |
| `get_code_snippet` | Leer el código de un símbolo puntual |
| `query_graph` | Consultas tipo Cypher |
| `get_architecture` | Resumen de alto nivel del proyecto |
| `search_code` | Grep aumentado por el grafo |
| `index_repository` | Indexar o reindexar |
| `detect_changes` | Impacto de cambios sin commitear |

### 5.5 Verificación

```bash
codebase-memory-mcp --version
```

En OpenCode, `opencode` → pedir "Index this project" → luego
"¿Quién llama a `<función>`?" y confirmar que responde con archivo y
línea.

### 5.6 Visualización opcional

```bash
codebase-memory-mcp daemon start --open --port=9749
```

Abre `http://127.0.0.1:9749` con el grafo en 3D. Para detenerlo:

```bash
codebase-memory-mcp daemon stop
```

### 5.7 Desinstalar

```bash
codebase-memory-mcp uninstall
```

Conserva los índices por defecto. Para borrarlos:

```bash
codebase-memory-mcp uninstall -y --delete-indexes
```

---

## 6. Instalar Headroom (proxy y caché)

Headroom es la capa más profunda: un proxy local que comprime payloads
de herramientas, alinea prefijos de caché y permite recuperar el contenido
original bajo demanda (CCR).

### 6.1 Instalación

```bash
uv tool install "headroom-ai[all]"
```

Alternativa con `pipx`:

```bash
pipx install "headroom-ai[all]"
```

Verificación:

```bash
headroom --version    # headroom, version 0.44.x
headroom doctor
```

### 6.2 Envolver OpenCode

La forma más simple de dejar todo el tráfico bajo el proxy:

```bash
headroom wrap opencode
```

`wrap` hace lo siguiente:

1. Arranca el proxy en `http://127.0.0.1:8787` (o reutiliza uno activo).
2. Escribe el proveedor `headroom` en `~/.config/opencode/opencode.json`.
3. Registra las herramientas MCP `headroom_compress`, `headroom_retrieve`
   y `headroom_stats`.
4. Hace backup del config en `opencode.json.headroom-backup`.
5. Lanza OpenCode con esa configuración.

Si usás un proveedor compatible con OpenAI que no es OpenAI (DeepSeek,
OpenRouter, Together, gateway propio), indicale el upstream:

```bash
headroom wrap opencode --openai-api-url https://api.deepseek.com/v1
```

Sin ese flag, las claves que no son de OpenAI terminan en
`401 Incorrect API key provided`.

### 6.3 Instalación persistente

Si no querés escribir `headroom wrap` en cada sesión:

```bash
headroom install apply \
  --preset persistent-service \
  --scope provider \
  --providers manual \
  --target opencode
```

Esto deja el proxy como servicio y el proveedor escrito en el config de
OpenCode.

Para deshacer:

```bash
headroom unwrap opencode
```

### 6.4 Configuración resultante

`wrap` escribe un bloque equivalente a este en
`~/.config/opencode/opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "headroom/claude-sonnet-4-6",
  "providers": {
    "headroom": {
      "package": "@opencode/ai/providers/openai-compatible",
      "name": "Headroom Proxy",
      "settings": {
        "baseURL": "http://127.0.0.1:8787/v1",
        "apiKey": "TU_CLAVE_DEL_PROVEEDOR"
      },
      "models": {
        "claude-sonnet-4-6": {
          "name": "Claude Sonnet 4.6",
          "limit": { "context": 200000, "output": 16000 }
        }
      }
    }
  }
}
```

No copies y pegues este bloque a ciegas: dejá que `wrap` lo genere y
ajustá solo el modelo por defecto o los límites.

### 6.5 Verificación

```bash
headroom doctor
headroom savings          # ahorro acumulado
headroom dashboard        # panel en el navegador
```

`headroom doctor` devuelve código 1 cuando hay advertencias, aunque no haya
fallas. Es normal si todavía no envolviste un agente: el reporte muestra
`not routed` y `0 failure(s)`.

Durante una sesión, pedile a OpenCode:

```text
headroom_stats
```

Debe devolver el estado del proxy y las métricas de compresión.

### 6.6 Nota sobre otros agentes

| Agente | Comando |
|---|---|
| Claude Code | `headroom wrap claude` |
| Codex CLI | `headroom wrap codex` |
| Cursor | `headroom wrap cursor` (imprime instrucciones) |
| Copilot | `headroom wrap copilot` |
| Aider | `headroom wrap aider` |

---

## 7. Instalar OpenSpec (especificaciones por proyecto)

OpenSpec agrega una capa de especificación antes del código: `proposal`,
`specs`, `design` y `tasks` versionados en Git. Se inicializa **por
repositorio**.

### 7.1 Instalación

```bash
curl -fsSL https://openspec.dev/cli/install.sh | sh
```

Alternativas:

```bash
npm install -g @fission-ai/openspec@latest   # requiere Node 22.20+
brew install openspec
```

Verificación:

```bash
openspec --version
```

### 7.2 Inicializar un proyecto

```bash
cd ~/proyectos/mi-app
openspec init --tools opencode
```

`init` crea:

```text
openspec/
├── config.yaml
├── specs/
└── changes/
    └── archive/
.opencode/
├── commands/       # /opsx-propose, /opsx-apply, ...
└── skills/         # openspec-propose, openspec-apply-change, ...
```

La consola imprime el comando exacto que corresponde a tu versión. En
OpenSpec 1.x son `/opsx-propose`, `/opsx-apply`, `/opsx-archive`,
`/opsx-explore`. En OpenSpec 2.x pasan a `/openspec-propose`,
`/openspec-apply-change`, `/openspec-archive-change`,
`/openspec-explore`.

### 7.3 Flujo de trabajo

| Paso | Comando 1.x | Comando 2.x | Qué hace |
|---|---|---|---|
| Explorar | `/opsx-explore` | `/openspec-explore` | Analiza el código, sin modificarlo |
| Proponer | `/opsx-propose <idea>` | `/openspec-propose <idea>` | Crea `proposal.md`, `specs/`, `design.md`, `tasks.md` |
| Aplicar | `/opsx-apply` | `/openspec-apply-change` | Implementa las tareas del plan |
| Verificar | `openspec validate <cambio>` (estructura) o `/opsx-verify` (contraste, requiere perfil ampliado) | `/openspec-verify-change` (perfil ampliado) | Valida estructura, formato y contraste con escenarios |
| Sincronizar specs | `/opsx-sync` | — (lo hace el archive) | Fusiona los delta specs en `openspec/specs/` sin archivar |
| Archivar | `/opsx-archive` | `/openspec-archive-change` | Mueve el cambio a `changes/archive/` y fusiona deltas |

`/opsx-sync` **no verifica**: solo sincroniza delta specs con las specs
principales. `openspec validate` valida estructura y formato, pero no
contrasta el código con los escenarios. Para eso existe `/opsx-verify`,
que **no viene en el perfil por defecto**: hay que habilitarlo (ver 7.6).

Regla de oro: **ningún cambio de código sin `proposal` aprobado por un
humano**. El agente propone, la persona decide.

### 7.4 Comandos CLI útiles

```bash
openspec list                     # cambios activos
openspec list --specs             # specs principales
openspec show <cambio>            # detalle de un cambio
openspec validate <cambio>        # validar estructura
openspec archive <cambio>         # archivar y fusionar deltas
openspec config profile           # perfiles de workflow
openspec update                   # refrescar skills del agente
```

### 7.5 Habilitar `/opsx-verify` (perfil ampliado)

El perfil `core` instala seis comandos: `explore`, `propose`, `apply`,
`update`, `sync` y `archive`. **`verify` no está incluido.** No hace falta
crear el comando a mano: OpenSpec lo trae, pero hay que activarlo.

Opción interactiva (requiere TTY):

```bash
openspec config profile
```

Marcá `verify` en la lista (podés sumar `new`, `continue`, `ff`,
`bulk-archive`, `onboard`); el perfil pasa a `custom`. Después, dentro del
proyecto:

```bash
openspec update
```

Opción no interactiva: obtené la ruta del config global y editá el archivo.

```bash
openspec config path
```

Dejá `profile: "custom"` y agregá `verify` a `workflows`:

```json
{
  "profile": "custom",
  "workflows": [
    "propose",
    "explore",
    "apply",
    "update",
    "sync",
    "archive",
    "verify"
  ]
}
```

Después:

```bash
openspec update
```

Verificación:

```bash
ls .opencode/commands | grep verify
# opsx-verify.md
```

El comando aparece como `/opsx-verify`. Su descripción oficial:
"Verify implementation matches change artifacts before archiving".

### 7.6 Desinstalar

OpenSpec no tiene desinstalador global. Borrá el CLI y la carpeta del
proyecto:

```bash
npm uninstall -g @fission-ai/openspec
rm -rf openspec .opencode/commands/opsx-* .opencode/skills/openspec-*
```

---

## 8. Configuración consolidada

Después de todos los pasos, tu entorno debería verse así.

### 8.1 `~/.config/opencode/opencode.json` (MCP)

Si tenés una entrada `codebase-memory-mcp` directamente bajo `mcp`, fuera
de `servers`, es un residuo de OpenCode 1.x. Borrala y dejá solo la de
`mcp.servers`.

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "codebase-memory-mcp": {
        "type": "local",
        "command": ["/home/TU_USUARIO/.local/bin/codebase-memory-mcp"]
      },
      "headroom": {
        "type": "local",
        "command": ["/home/TU_USUARIO/.local/bin/headroom", "mcp", "serve"]
      }
    }
  }
}
```

### 8.2 `~/.config/opencode/opencode.jsonc` (proveedor)

Lo genera `headroom wrap opencode`. Solo ajustá:

- `model`: el modelo por defecto.
- `providers.headroom.models`: los modelos que querés exponer.

### 8.3 `~/.config/opencode/AGENTS.md`

Caveman y codebase-memory-mcp agregan bloques delimitados por marcadores.
No borres los marcadores (`<!-- caveman-begin -->`,
`<!-- codebase-memory-mcp:start -->`): los instaladores los necesitan para
actualizar sin duplicar.

### 8.4 `~/.config/rtk/filters.toml`

Filtros globales. Vacío al inicio; agregá entradas cuando un comando
genere ruido recurrente.

---

## 9. Verificación end-to-end

Ejecutá el script incluido:

```bash
bash scripts/verify-stack.sh
```

O verificá a mano, en este orden:

```bash
# 1. Binarios
opencode --version
rtk --version
headroom --version
codebase-memory-mcp --version
openspec --version

# 2. RTK operativo
rtk gain

# 3. Headroom operativo
headroom doctor

# 4. MCP registrados
grep -n "codebase-memory-mcp" ~/.config/opencode/opencode.json
grep -n "headroom" ~/.config/opencode/opencode.json

# 5. Skills de Caveman
ls ~/.config/opencode/skills | grep caveman

# 6. OpenSpec en un proyecto
cd ~/proyectos/mi-app && openspec list
```

Checklist funcional (todo debe pasar):

- [ ] `opencode` abre y responde con un modelo.
- [ ] `/caveman` responde comprimido.
- [ ] `rtk gain` muestra panel con datos.
- [ ] OpenCode ve las herramientas `search_graph` y `trace_path`.
- [ ] "Index this project" termina sin error.
- [ ] `headroom dashboard` abre y muestra tráfico.
- [ ] `openspec list` responde en el proyecto inicializado.

---

## 10. Flujo de trabajo diario

### 10.1 Arranque de cuatro pasos

| Paso | Comando | Resultado |
|---|---|---|
| 1 | `codebase-memory-mcp` → indexar proyecto | Grafo AST actualizado |
| 2 | `rtk gain` | Confirmar que el filtro de terminal está activo |
| 3 | `headroom wrap opencode` | Sesión con proxy y caché |
| 4 | `/caveman` | Respuestas comprimidas |

### 10.2 Ciclo con OpenSpec

```text
/opsx-explore          → entender el problema
/opsx-propose <idea>   → proposal + specs + design + tasks
(humano aprueba)
/opsx-apply            → implementación tarea por tarea
openspec validate <cambio>  → validar estructura y formato de escenarios
/opsx-verify <cambio>  → contrastar implementación vs escenarios (opcional, ver 7.5)
/opsx-sync             → fusionar delta specs en specs/ (opcional)
/opsx-archive          → archivar el cambio y fusionar deltas
```

Si usás OpenSpec 2.x, reemplazá los comandos por `/openspec-explore`,
`/openspec-propose`, `/openspec-apply-change` y
`/openspec-archive-change`. La verificación es
`/openspec-verify-change`. En 1.x, `/opsx-verify` requiere habilitar el
workflow (ver 7.5); sin eso, la única validación disponible es
`openspec validate`.

### 10.3 Qué esperar

Números de la charla, medidos en sesiones reales:

| Combinación | Ahorro |
|---|---|
| Solo RTK | 30–50 % |
| RTK + Caveman | 55–70 % |
| RTK + Caveman + TokenSave | 70–85 % |
| Stack completo + Headroom | 88–92 % |

El ahorro depende del tipo de tarea. Tareas de exploración y comandos de
build ahorran más; conversación corta ahorra menos.

---

## 11. Problemas comunes

| Síntoma | Causa probable | Solución |
|---|---|---|
| `rtk gain` falla pero `rtk --version` anda | Instalaste Rust Token Killer por error o otro proyecto `rtk` | `cargo uninstall rtk` y reinstalar desde `rtk-ai/rtk` |
| `401 Incorrect API key` con Headroom y DeepSeek | Proveedor OpenAI-compatible sin upstream | `headroom wrap opencode --openai-api-url https://api.deepseek.com/v1` |
| OpenCode no ve los MCP | Config en formato 1.x sobre 2.x, o MCP no reiniciado | Usar `mcp.servers`, reiniciar OpenCode |
| `search_graph` no existe | Servidor MCP no registrado | `codebase-memory-mcp install` y reiniciar |
| `/opsx-propose` no aparece | OpenSpec no inicializado en ese proyecto | `openspec init --tools opencode` |
| Caveman no engancha | Plugin no cargado o falta `node` | Reinstalar con `--only opencode`; verificar Node 18+ |
| `headroom doctor` falla por puerto | Puerto 8787 ocupado | `headroom proxy --port 8788` y ajustar `baseURL` |
| `Index this project` tarda mucho | Repo grande o `node_modules` incluido | Agregar exclusiones en `.gitignore`; indexar subcarpetas |
| `pgrep: pattern longer than 15 characters` | Aviso de `pgrep` en Linux, no es error | Ignorar; el comando continúa |

---

## 12. Actualizar y desinstalar

### 12.1 Actualizar

```bash
# OpenCode
curl -fsSL https://opencode.ai/v2/install | bash

# Caveman
npx -y github:JuliusBrussee/caveman

# RTK
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/master/install.sh | sh

# TokenSave (re-ejecutar el instalador)
curl -fsSL https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.sh | bash

# Headroom
uv tool upgrade headroom-ai

# OpenSpec
openspec install      # instalación standalone
# o: npm install -g @fission-ai/openspec@latest
```

### 12.2 Desinstalar todo

```bash
npx -y github:JuliusBrussee/caveman -- --uninstall
rtk init -g --uninstall
codebase-memory-mcp uninstall
headroom unwrap opencode
uv tool uninstall headroom-ai
npm uninstall -g @fission-ai/openspec
```

---

## 13. Publicar este runbook en GitHub

Objetivo: un repositorio público con el runbook, el README, el script de
verificación y la licencia.

### 13.1 Preparar el repositorio local

```bash
# Dentro de la carpeta con los archivos del runbook
git init -b main
git add .
git commit -m "docs: runbook del stack de herramientas para el flujo de desarrollo"
```

Antes de commitear, revisá que no haya secretos:

```bash
grep -rn "sk-\|api_key\|API_KEY=" . --include="*.md" --include="*.sh"
```

El `.gitignore` ya excluye `.env`, `*.log` y archivos de configuración
locales.

### 13.2 Crear el repositorio remoto con GitHub CLI

Instalación de `gh`:

```bash
# macOS
brew install gh

# Debian / Ubuntu
sudo apt install gh
```

Autenticación:

```bash
gh auth login
```

Elegí: `GitHub.com` → `HTTPS` → `Login with a web browser` → copiar el
código de un solo uso.

Crear y subir en un solo paso:

```bash
gh repo create stack-tools-ia-runbook \
  --public \
  --source=. \
  --remote=origin \
  --push \
  --description "Stack de herramientas para integrar la IA en el flujo de desarrollos de software: OpenCode, Caveman, RTK, TokenSave, Headroom y OpenSpec"
```

Abrir el repositorio:

```bash
gh repo view --web
```

### 13.3 Alternativa sin GitHub CLI

1. Entrá a <https://github.com/new>.
2. Nombre: `stack-tools-ia-runbook`. Visibilidad: **Public**.
3. No marques "Add a README" (ya existe localmente).
4. Copiá los comandos que muestra GitHub:

```bash
git remote add origin https://github.com/dariomarquez-cpu/stack-tools-ia-runbook.git
git push -u origin main
```

### 13.4 Completar la ficha del repositorio

En la web del repo: **About** (engranaje) y agregá:

- Description: `Stack de herramientas para integrar la IA en el flujo de desarrollos de software`.
- Topics: `opencode`, `tokens`, `caveman`, `rtk`, `mcp`, `openspec`,
  `ai-agents`, `runbook`.

Topics ayudan a que otras personas encuentren el material.

### 13.5 Verificar la publicación

```bash
gh repo view --json name,visibility,url
```

Resultado esperado: `"visibility": "PUBLIC"` y la URL del repo.

---

## 14. Créditos y enlaces

- **Charla:** "La IA Genera, el Desarrollador Responde" — 2026.
- **OpenCode:** <https://opencode.ai> · <https://github.com/sst/opencode>
- **Caveman:** <https://github.com/JuliusBrussee/caveman>
- **RTK:** <https://github.com/rtk-ai/rtk> · <https://www.rtk-ai.app>
- **TokenSave / codebase-memory-mcp:** <https://github.com/DeusData/codebase-memory-mcp>
- **Headroom:** <https://github.com/headroomlabs-ai/headroom> · <https://pypi.org/project/headroom-ai>
- **OpenSpec:** <https://github.com/Fission-AI/OpenSpec> · <https://openspec.dev>

Si encontrás un error o una versión nueva rompe un paso, abrí un issue en
este repositorio con:

1. Sistema operativo y versión.
2. Salida de `opencode --version`, `rtk --version`, `headroom --version`,
   `codebase-memory-mcp --version`, `openspec --version`.
3. El comando exacto que falló y el mensaje completo.
