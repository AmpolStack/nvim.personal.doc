# Terminal en Windows: Alacritty + PowerShell 7 + oh-my-posh

Guía para reproducir desde cero la terminal de este repositorio en Windows 10/11:
instalación de herramientas, fuente, prompt, iconos, historial y los archivos de
configuración completos.

Al terminar tendrás:

- Alacritty abriendo `pwsh` (PowerShell 7).
- Prompt de oh-my-posh con el tema `posh-theme.json`.
- FiraCode Nerd Font (glifos del prompt y de los iconos).
- `ls` / `Get-ChildItem` con iconos por tipo de archivo (Terminal-Icons).
- Historial de comandos persistente entre sesiones.
- Autocompletado con Tab y predicciones configurables.

> Esta configuración está pensada para Windows. En Linux/macOS solo cambian las
> rutas y el método de instalación de las fuentes.

---

## 1. Stack y versiones de referencia

| Componente | Versión probada | Para qué |
| --- | --- | --- |
| Windows | 10/11 x64 | Sistema operativo |
| PowerShell (`pwsh`) | 7.7.0 | Shell |
| Alacritty | 0.16.1 | Emulador de terminal |
| oh-my-posh | 29.9.2 | Prompt |
| Terminal-Icons | 0.11.0 | Iconos en listados |
| FiraCode Nerd Font | v3.x | Fuente con glifos Nerd Font |
| fnm | 1.38+ | Versiones de Node (opcional) |
| Chocolatey | — | Gestor de paquetes (opcional) |

---

## 2. Requisitos previos

- Windows 10 1809+ o Windows 11.
- `winget` disponible (App Installer).
- Permisos de usuario normal: la fuente, los módulos de PowerShell y la
  configuración se instalan por usuario, sin necesidad de administrador.
- Conexión a internet.

Comprobar `winget`:

```powershell
winget --version
```

---

## 3. Instalar PowerShell 7

```powershell
winget install --id Microsoft.PowerShell --source winget -e
```

Comprobar (abre una terminal nueva):

```powershell
pwsh --version
# 7.7.0
```

Notas:

- Si lo instalas desde la Microsoft Store, el ejecutable es un alias en
  `%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe` y **no** existe
  `C:\Program Files\PowerShell\7\pwsh.exe`. Por eso Alacritty usa
  `program = "pwsh"` en lugar de una ruta absoluta.
- El perfil de PowerShell 7 es distinto del de Windows PowerShell 5.1:

  | Shell | Perfil |
  | --- | --- |
  | PowerShell 7 | `%USERPROFILE%\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` |
  | Windows PowerShell 5.1 | `%USERPROFILE%\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` |

  Esta guía usa el primero (`$PROFILE` dentro de `pwsh`).

---

## 4. Instalar Alacritty

```powershell
winget install --id Alacritty.Alacritty -e
```

Comprobar:

```powershell
alacritty --version
# alacritty 0.16.1
```

Alacritty lee su configuración de `%APPDATA%\alacritty\alacritty.toml`. Si la
carpeta no existe:

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\alacritty" | Out-Null
```

Copia [`alacritty/alacritty.toml`](../alacritty/alacritty.toml) del repo a esa
ruta, o crea el archivo con este contenido:

```toml
[general]
# Ajusta la ruta a tu usuario (o elimina la línea para iniciar en el home)
working_directory = "C:\\Users\\htrsa"

# Kanagawa Dragon inspired Alacritty configuration
[window]
padding = { x = 20, y = 20}
option_as_alt = "Both"
dynamic_title = false
opacity = 1.0
startup_mode = "Maximized"  # Hace que la terminal siempre se abra maximizada

[colors.primary]
# background = "#1f1f28"  # Fondo oscuro (sumiInk2)
background = "#262624"
foreground = "#DCD7BA"  # Texto principal (oldWhite)

[colors.cursor]
#cursor = "#f87070"      # Un rojo vibrante (rubyRed)
cursor = "#3a3a40"   # Un amarillo mas calido, tirando a transparente
text = "#DCD7BA"        # Texto del cursor (oldWhite)

[colors.selection]
background = "#3a3a40"  # Un gris oscuro para selección
text = "#DCD7BA"        # Texto seleccionado

[colors.normal]
black   = "#16161D"     # sumiInk1: muy oscuro
red     = "#f87070"     # rubyRed: para errores o acentos
green   = "#A3BE8C"     # springGreen: para éxitos
yellow  = "#E6B99D"     # Beige suave: para advertencias
blue    = "#7FB4CA"     # dragonBlue: información
magenta = "#d18fa4"     # dragonPink: para destacados
cyan    = "#9CCFD8"     # crystalBlue: enlaces o resaltes
white   = "#DCD7BA"     # oldWhite: texto principal

[colors.bright]
black   = "#363646"     # sumiInk4: gris medio
red     = "#f87070"
green   = "#A3BE8C"
yellow  = "#E6B99D"
blue    = "#7FB4CA"
magenta = "#d18fa4"
cyan    = "#9CCFD8"
white   = "#DCD7BA"

[[colors.indexed_colors]]
index = 16
color = "#F5A191"       # Color adicional (por ejemplo, un toque de melocotón)

[[colors.indexed_colors]]
index = 17
color = "#E29ECA"       # Color adicional (un rosa suave)

[font]
size = 14

[font.normal]
# Debe ser una Nerd Font; si no, los glifos del prompt salen como cuadros
family = "FiraCode Nerd Font Mono"

[env]
TERM = "xterm-256color"

[terminal.shell]
# `pwsh` funciona tanto con la instalación MSI como con la de Store/MSIX.
# No uses "C:\Program Files\PowerShell\7\pwsh.exe" con la versión de Store.
program = "pwsh"
args = ["-NoLogo"]

[terminal]
osc52 = "CopyPaste"

[keyboard]
bindings = [
{ key = "C", mods = "Control|Shift", action = "Copy" },
{ key = "V", mods = "Control", action = "Paste" },
]
```

Puntos importantes del archivo:

| Clave | Valor | Por qué |
| --- | --- | --- |
| `[font.normal].family` | `FiraCode Nerd Font Mono` | Debe ser la Nerd Font; si no, los iconos salen como cuadros |
| `[terminal.shell].program` | `pwsh` | Funciona con MSI y con Store; evita rutas absolutas |
| `[general].working_directory` | `C:\Users\htrsa` | Ajusta tu usuario o elimina la línea |
| `[terminal].osc52` | `CopyPaste` | Copiar/pegar por OSC 52 (útil por SSH) |

---

## 5. Instalar la FiraCode Nerd Font

### Opción A: con oh-my-posh (recomendada)

Instala primero oh-my-posh (sección 6) y luego:

```powershell
oh-my-posh font install FiraCode
```

Se instala por usuario en `%LOCALAPPDATA%\Microsoft\Windows\Fonts`.

### Opción B: manual

1. Descarga `FiraCode.zip` desde <https://www.nerdfonts.com/fonts>.
2. Descomprime y selecciona los archivos `FiraCodeNerdFontMono-*.ttf`
   (`Regular`, `Bold`, `Medium`, `Light`, `Retina`, `SemiBold`).
3. Clic derecho → **Instalar para todos los usuarios** o **Instalar**.

Verificar que Windows registró las familias:

```powershell
(Get-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts").PSObject.Properties |
  Where-Object Name -like 'FiraCode*' |
  Select-Object Name, Value
```

Deben aparecer `FiraCode Nerd Font`, `FiraCode Nerd Font Mono` y
`FiraCode Nerd Font Propo`. Alacritty usa la variante **Mono**.

> No confundir con la Fira Code normal (sin parchear): no trae los glifos
> privados que usa el prompt.

---

## 6. Instalar oh-my-posh

```powershell
winget install --id JanDeDobbeleer.OhMyPosh --source winget -e
```

Comprobar:

```powershell
oh-my-posh --version
# 29.9.2
```

Crear la carpeta del tema y copiar el archivo del repo:

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\Powershell" | Out-Null
Copy-Item .\alacritty\posh-theme.json "$env:APPDATA\Powershell\posh-theme.json"
```

Validar que el tema renderiza (no debe lanzar errores):

```powershell
oh-my-posh print primary --config "$env:APPDATA\Powershell\posh-theme.json"
```

### El tema

[`alacritty/posh-theme.json`](../alacritty/posh-theme.json):

```json
{
  "$schema": "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json",
  "blocks": [
    {
      "alignment": "left",
      "segments": [
        {
          "foreground": "#F2E2B1",
          "style": "plain",
          "template":"\ue795 @{{ .UserName }} <#FFEEFF>\ue349</> ",
          "type": "session"
        },
        {
          "foreground": "#DA498D",
          "properties": {
            "folder_separator_icon": "/",
            "style": "full"
          },
          "style": "plain",
          "template": "\uf07b {{ .Path }}",
          "type": "path"
        },
        {
          "foreground": "#96CEB4",
          "properties": {
            "branch_icon" : "",
            "fetch_stash_count": true,
            "fetch_upstream_icon": true
          },
          "style": "plain",
          "template": " <#FFEEFF>\ue349</> <#F2E2B1>git</>(\ue725 : {{ .HEAD }})",
          "type": "git"
        },
        {
          "type" : "docker",
          "foreground" : "#5B99C2",
          "template" : " on \udb80\udda7 {{ .Context }}"
        }
      ],
      "type": "prompt"
    },
    {
      "alignment": "left",
      "newline": true,
      "segments": [
        {
          "foreground": "#000000",
          "style": "plain",
          "template": "\ue3bf ",
          "type": "root"
        },
        {
          "foreground": "#CD4277",
          "style": "plain",
          "template": "# ",
          "type": "text"
        }
      ],
      "type": "prompt"
    }
  ],
  "version": 3
}
```

Segmentos: usuario/sesión, ruta, git (rama + stash/upstream), contexto de Docker y
una segunda línea con el carácter de prompt.

---

## 7. Instalar Terminal-Icons

```powershell
Install-Module -Name Terminal-Icons -Repository PSGallery -Scope CurrentUser -Force
```

Si es la primera vez y PSGallery no es de confianza:

```powershell
Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
```

Comprobar:

```powershell
Get-Module -ListAvailable Terminal-Icons | Select-Object Name, Version
```

> Terminal-Icons no viene con la fuente: es un módulo aparte que colorea y pone
> iconos en la salida de `Get-ChildItem`. La fuente solo aporta los glifos.

---

## 8. Crear el perfil de PowerShell 7

Ruta (PowerShell 7):

```powershell
$PROFILE
# C:\Users\<usuario>\Documents\PowerShell\Microsoft.PowerShell_profile.ps1
```

Crear la carpeta y copiar el perfil del repo (ejecuta el bloque desde `pwsh` y
desde la raíz del repo):

```powershell
New-Item -ItemType Directory -Force (Split-Path $PROFILE) | Out-Null
Copy-Item .\powershell\Microsoft.PowerShell_profile.ps1 $PROFILE
```

Contenido
([`powershell/Microsoft.PowerShell_profile.ps1`](../powershell/Microsoft.PowerShell_profile.ps1)):

```powershell
# Prompt: oh-my-posh + tema personalizado
oh-my-posh init pwsh --config "$env:APPDATA\Powershell\posh-theme.json" | Invoke-Expression

# Iconos por tipo de archivo en Get-ChildItem / ls
Import-Module Terminal-Icons

# Estilo de las predicciones de PSReadLine (requiere -PredictionSource, ver docs)
Set-PSReadLineOption -PredictionViewStyle ListView

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}

# fnm (gestor de versiones de Node)
fnm env --use-on-cd | Out-String | Invoke-Expression
```

Qué hace cada bloque:

| Bloque | Efecto |
| --- | --- |
| `oh-my-posh init ...` | Carga el tema en cada sesión |
| `Import-Module Terminal-Icons` | Activa los iconos de `ls` |
| `Set-PSReadLineOption -PredictionViewStyle ListView` | Define el estilo de las predicciones (solo tiene efecto si hay `-PredictionSource`) |
| Chocolatey | Habilita el autocompletado de `choco` |
| `fnm env --use-on-cd` | Cambia de versión de Node al entrar en una carpeta |

Guardar el archivo en **UTF-8**. PowerShell 7 lo lee bien sin BOM; si algún día
editas el perfil de Windows PowerShell 5.1, guárdalo con BOM para los acentos.

---

## 9. Extras (opcionales)

### 9.1 Chocolatey

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

El perfil ya detecta `$env:ChocolateyInstall\helpers\chocolateyProfile.psm1`, así
que no hay que tocar nada más.

### 9.2 fnm

```powershell
winget install --id Schniz.fnm -e
```

La línea del perfil hace que `node`/`npm` cambien según `.nvmrc` o
`.node-version` al entrar en una carpeta.

Instala una versión de Node:

```powershell
fnm install --lts
fnm default lts-latest
```

---

## 10. Puesta en marcha y verificación

1. Cierra todas las terminales.
2. Abre Alacritty.
3. Debe aparecer el prompt de oh-my-posh (usuario, ruta, git, etc.) y la shell
   debe ser `pwsh`.

Checklist:

```powershell
pwsh --version
oh-my-posh --version
Get-Module -ListAvailable Terminal-Icons | Select-Object Name, Version
Get-PSReadLineOption | Select-Object PredictionSource, PredictionViewStyle, HistorySavePath
Test-Path "$env:APPDATA\Powershell\posh-theme.json"
Test-Path $PROFILE
```

Prueba de iconos (debe mostrar un icono junto a cada archivo):

```powershell
Get-ChildItem
```

Prueba de historial: las flechas ↑/↓ y `Ctrl+R` deben buscar en comandos previos.

---

## 11. Opcional: activar predicciones y atajos

El perfil actual solo define el **estilo** de las predicciones; para que
PSReadLine sugiera comandos del historial hay que definir una fuente. Añade al
final del perfil:

```powershell
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
```

Atajos recomendados:

```powershell
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
```

Para predicciones también basadas en plugins (por ejemplo `CompletionPredictor`):

```powershell
Install-Module CompletionPredictor -Repository PSGallery -Scope CurrentUser
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
```

---

## 12. Otros terminales (opcional)

### VS Code

La terminal integrada no hereda la fuente de Alacritty. Añade en
`settings.json`:

```json
"terminal.integrated.fontFamily": "FiraCode Nerd Font Mono"
```

### Windows Terminal

Si usas Windows Terminal, configura la fuente por defecto y asegúrate de que el
perfil por defecto sea el de PowerShell 7 (no "Windows PowerShell"):

```json
"profiles": {
  "defaults": {
    "font": { "face": "FiraCode Nerd Font Mono" }
  }
}
```

---

## 13. Problemas comunes

| Síntoma | Causa / solución |
| --- | --- |
| Iconos como cuadros `□` | La terminal no usa la Nerd Font. Revisa `font.normal.family` en Alacritty y que la familia instalada sea `FiraCode Nerd Font Mono`. Reinicia Alacritty. |
| `oh-my-posh` no se reconoce | Terminal abierta antes de instalar. Ciérrala y ábrela. Verifica con `where.exe oh-my-posh`. |
| Alacritty no abre | `program` apunta a una ruta inexistente (`C:\Program Files\PowerShell\7\pwsh.exe` con instalación de Store). Usa `pwsh`. |
| El prompt no aparece | El perfil no se carga: `Test-Path $PROFILE` y `$PROFILE` deben apuntar a `Documents\PowerShell\...` (no `WindowsPowerShell`). |
| `Set-PSReadLineOption` falla con "Controlador no válido" | Ocurre al ejecutar `pwsh -Command` desde un host sin consola interactiva; no pasa en Alacritty. |
| `Install-Module` falla | Falta NuGet o el repositorio no es de confianza: `Install-PackageProvider NuGet -Force` y `Set-PSRepository PSGallery -InstallationPolicy Trusted`. |
| `choco` sin autocompletado | Chocolatey no está instalado o `$env:ChocolateyInstall` no existe; el perfil lo ignora si no está. |
| Acentos raros | Guarda el `.ps1` en UTF-8 (con BOM solo para Windows PowerShell 5.1). |

---

## 14. Actualizar

```powershell
winget upgrade --id Microsoft.PowerShell -e
winget upgrade --id Alacritty.Alacritty -e
winget upgrade --id JanDeDobbeleer.OhMyPosh -e
Update-Module Terminal-Icons
oh-my-posh upgrade
```

---

## 15. Archivos de este repositorio

| Archivo | Destino en Windows |
| --- | --- |
| [`alacritty/alacritty.toml`](../alacritty/alacritty.toml) | `%APPDATA%\alacritty\alacritty.toml` |
| [`alacritty/posh-theme.json`](../alacritty/posh-theme.json) | `%APPDATA%\Powershell\posh-theme.json` |
| [`powershell/Microsoft.PowerShell_profile.ps1`](../powershell/Microsoft.PowerShell_profile.ps1) | `%USERPROFILE%\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` |

---

## 16. Instalación rápida (TL;DR)

Ejecuta desde `pwsh`, en la raíz del repo:

```powershell
# Herramientas
winget install --id Microsoft.PowerShell --source winget -e
winget install --id Alacritty.Alacritty -e
winget install --id JanDeDobbeleer.OhMyPosh --source winget -e
winget install --id Schniz.fnm -e

# Módulo de iconos
Install-Module Terminal-Icons -Repository PSGallery -Scope CurrentUser -Force

# Carpetas de configuración
New-Item -ItemType Directory -Force "$env:APPDATA\alacritty" | Out-Null
New-Item -ItemType Directory -Force "$env:APPDATA\Powershell" | Out-Null
New-Item -ItemType Directory -Force "$env:USERPROFILE\Documents\PowerShell" | Out-Null

# Archivos
Copy-Item .\alacritty\alacritty.toml "$env:APPDATA\alacritty\alacritty.toml"
Copy-Item .\alacritty\posh-theme.json "$env:APPDATA\Powershell\posh-theme.json"
Copy-Item .\powershell\Microsoft.PowerShell_profile.ps1 `
  "$env:USERPROFILE\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"

# Fuente
oh-my-posh font install FiraCode
```

Después: cierra todas las terminales y abre Alacritty.
