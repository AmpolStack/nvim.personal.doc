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
