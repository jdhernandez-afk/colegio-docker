$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (!(Test-Path .env)) { Copy-Item .env.example .env }
if (!(Test-Path secrets/db_password.txt)) {
  $bytes = New-Object byte[] 24
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $rng.GetBytes($bytes); $rng.Dispose()
  [IO.File]::WriteAllText((Join-Path $PWD 'secrets/db_password.txt'), [BitConverter]::ToString($bytes).Replace('-','').ToLower())
}
docker compose up -d --build --wait
if ($LASTEXITCODE -ne 0) { throw 'Docker Compose no pudo iniciar el proyecto.' }
docker compose ps
Start-Process 'http://localhost:8080'
