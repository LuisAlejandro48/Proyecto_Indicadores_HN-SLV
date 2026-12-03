$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV'
$dest = Join-Path $HOME 'Proyecto_Indicadores_HN-SLV'
if ($env:INDICADORES_DIR) { $dest = $env:INDICADORES_DIR }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
function Find-Docker {
    $paths = @("$env:ProgramFiles\Docker\Docker\resources\bin", "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin", "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker\resources\bin")
    $env:Path = ($paths -join ';') + ';' + $env:Path
}
function Docker-Ready {
    cmd /c 'docker info >nul 2>&1'
    return ($LASTEXITCODE -eq 0)
}
try {
    Find-Docker
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'Se requiere Windows Package Manager (winget). Instale App Installer y vuelva a ejecutar.' }
        Write-Host 'Instalando Docker Desktop...'
        winget install --exact --id Docker.DockerDesktop
        if ($LASTEXITCODE -ne 0) { throw 'No se pudo completar la instalacion de Docker Desktop.' }
        Find-Docker
    }
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Reinicie Windows o abra otra terminal y ejecute nuevamente el instalador.' }
    if (-not (Docker-Ready)) {
        $apps = @("$env:ProgramFiles\Docker\Docker\Docker Desktop.exe", "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe", "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker\Docker Desktop.exe")
        $app = $apps | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($app) { Start-Process $app }
        Write-Host 'Complete la configuracion de Docker Desktop si se solicita.'
        for ($i=0; $i -lt 90; $i++) { if (Docker-Ready) { break }; Start-Sleep -Seconds 2 }
        if (-not (Docker-Ready)) { throw 'Docker no esta listo. Revise WSL 2, acepte la licencia si corresponde y reinicie Windows si se solicita. Ejecute nuevamente el instalador.' }
    }
    docker compose version
    if ($LASTEXITCODE -ne 0) { throw 'Falta Docker Compose v2.' }
    if (-not (Test-Path $dest)) {
        Write-Host 'Descargando proyecto...'
        $zip = Join-Path $tmp 'project.zip'
        Invoke-WebRequest -Uri "$repo/archive/refs/heads/main.zip" -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $tmp
        New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
        Move-Item -Path (Join-Path $tmp 'Proyecto_Indicadores_HN-SLV-main') -Destination $dest
    }
    if (-not (Test-Path (Join-Path $dest 'docker-compose.yml'))) { throw 'La carpeta de destino existe, pero no contiene el proyecto.' }
    Push-Location $dest
    try {
        docker compose config --quiet
        if ($LASTEXITCODE -ne 0) { throw 'Configuracion invalida.' }
        docker compose pull
        if ($LASTEXITCODE -ne 0) { throw 'Error descargando Grafana.' }
        docker compose up -d
        if ($LASTEXITCODE -ne 0) { throw 'Error iniciando Grafana.' }
        for ($i=0; $i -lt 90; $i++) {
            try {
                $health = Invoke-RestMethod 'http://localhost:3000/api/health' -TimeoutSec 3
                if ($health.database -eq 'ok') {
                    Write-Host 'Instalacion completada.'
                    Write-Host 'URL: http://localhost:3000'
                    Write-Host 'Usuario inicial: admin'
                    Write-Host 'Contrasena inicial: admin'
                    return
                }
            } catch {}
            Start-Sleep -Seconds 2
        }
        docker compose logs --tail 50
        throw 'Grafana no responde.'
    } finally { Pop-Location }
} finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }

# Instalador para Windows
