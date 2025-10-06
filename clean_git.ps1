<#
clean_git.ps1
Mueve la carpeta .git a un backup (.git_backup_<timestamp>) para "limpiar" el canal git localmente.
Uso: Abrir PowerShell en la carpeta del proyecto y ejecutar: .\clean_git.ps1
Opcional: si quieres eliminar totalmente el backup, borra la carpeta .git_backup_YYYYMMDD_HHMMSS
#>

$proj = Get-Location
$gitDir = Join-Path $proj '.git'

if (-not (Test-Path $gitDir)) {
    Write-Host "No se encontró carpeta .git en $proj. No hay nada que limpiar." -ForegroundColor Yellow
    exit 0
}

$ts = Get-Date -Format "yyyyMMdd_HHmmss"
$backup = Join-Path $proj ".git_backup_$ts"

try {
    Write-Host "Moviendo .git -> $backup ..."
    Move-Item -Path $gitDir -Destination $backup -Force
    Write-Host "Hecho. Tu repositorio git local ha sido respaldado en: $backup" -ForegroundColor Green
} catch {
    Write-Host "Error al mover .git: $_" -ForegroundColor Red
    exit 1
}

# Si git está instalado, opcionalmente eliminar remote origin de configuración global (no aplicado porque .git ya movido)
if (Get-Command git -ErrorAction SilentlyContinue) {
    Write-Host "git detectado en el sistema. Si deseas, puedes re-inicializar y añadir tu remote:" -ForegroundColor Cyan
    Write-Host "  git init; git add .; git commit -m 'Reinicializar repo'"
    Write-Host "  git remote add origin <url> ; git push -u origin main"
} else {
    Write-Host "git no está instalado en este entorno. Instala Git para re-inicializar y empujar tu repo." -ForegroundColor Yellow
}

Write-Host "Notas:"
Write-Host "- El backup .git_backup_... te permite restaurar el estado anterior si lo necesitas." -ForegroundColor Cyan
Write-Host "- Para restaurar: mueve la carpeta backup a .git (Move-Item <backup> .git)" -ForegroundColor Cyan
