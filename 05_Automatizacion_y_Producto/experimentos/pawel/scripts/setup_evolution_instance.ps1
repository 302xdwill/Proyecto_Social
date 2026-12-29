<#
.SYNOPSIS
    Crea la instancia de WhatsApp en Evolution API v2 y configura el Webhook hacia n8n.
.DESCRIPTION
    Lee las variables desde el archivo `.env` local (en la carpeta padre del script),
    crea la instancia si no existe, configura `MESSAGES_UPSERT` con `webhook_base64: true`
    apuntando por red interna Docker a `http://n8n:5678/webhook/cetpro-whatsapp`,
    y muestra el enlace del Manager para escanear el código QR.
#>

$ErrorActionPreference = "Stop"
$EnvFile = Join-Path (Split-Path $PSScriptRoot -Parent) ".env"

if (-not (Test-Path $EnvFile)) {
    Write-Error "No se encontró el archivo .env en $EnvFile. Copia .env.example a .env y complétalo primero."
    exit 1
}

# Cargar variables del .env
$EnvVars = @{}
Get-Content $EnvFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
        $parts = $line.Split("=", 2)
        $EnvVars[$parts[0].Trim()] = $parts[1].Trim()
    }
}

$BaseUrl      = if ($EnvVars["EVOLUTION_SERVER_URL"]) { $EnvVars["EVOLUTION_SERVER_URL"].TrimEnd("/") } else { "http://localhost:8080" }
$ApiKey       = $EnvVars["EVOLUTION_API_KEY"]
$InstanceName = if ($EnvVars["EVOLUTION_INSTANCE_NAME"]) { $EnvVars["EVOLUTION_INSTANCE_NAME"] } else { "cetpro_crear_qa" }
$WebhookUrl   = "http://n8n:5678/webhook/cetpro-whatsapp"

if (-not $ApiKey -or $ApiKey.StartsWith("REEMPLAZAR_")) {
    Write-Error "Configura un valor real para EVOLUTION_API_KEY en tu archivo .env."
    exit 1
}

$Headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "1. Verificando conexión con Evolution API en $BaseUrl ..." -ForegroundColor Cyan
try {
    $null = Invoke-RestMethod -Uri "$BaseUrl/" -Method Get -TimeoutSec 10
} catch {
    Write-Error "Evolution API no responde en $BaseUrl. Asegúrate de haber ejecutado 'docker compose up -d'."
    exit 1
}

Write-Host "2. Creando instancia '$InstanceName' (con integración WHATSAPP-BAILEYS)..." -ForegroundColor Cyan
$CreateBody = @{
    instanceName = $InstanceName
    integration  = "WHATSAPP-BAILEYS"
    qrcode       = $true
    rejectCall   = $false
    groupsIgnore = $true
    alwaysOnline = $false
    readMessages = $false
    readStatus   = $false
} | ConvertTo-Json -Depth 5

try {
    $CreateResp = Invoke-RestMethod -Uri "$BaseUrl/instance/create" -Method Post -Headers $Headers -Body $CreateBody
    Write-Host "   Instancia creada correctamente." -ForegroundColor Green
} catch {
    Write-Host "   Aviso: la instancia '$InstanceName' probablemente ya existe (continuando con el webhook)..." -ForegroundColor Yellow
}

Write-Host "3. Configurando Webhook hacia n8n ($WebhookUrl) con base64=true..." -ForegroundColor Cyan
$WebhookBody = @{
    webhook = @{
        enabled        = $true
        url            = $WebhookUrl
        byEvents       = $false
        base64         = $true
        events         = @("MESSAGES_UPSERT")
    }
} | ConvertTo-Json -Depth 5

$WhResp = Invoke-RestMethod -Uri "$BaseUrl/webhook/set/$InstanceName" -Method Post -Headers $Headers -Body $WebhookBody
Write-Host "   Webhook configurado correctamente." -ForegroundColor Green

Write-Host ""
Write-Host "=== SIGUIENTE PASO ===" -ForegroundColor Cyan
Write-Host "Abre Evolution Manager en tu navegador para escanear el QR:"
Write-Host "  $BaseUrl/manager" -ForegroundColor Yellow
Write-Host "O genera el QR vía API en:"
Write-Host "  $BaseUrl/instance/connect/$InstanceName" -ForegroundColor Yellow
