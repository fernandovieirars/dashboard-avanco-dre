#Requires -Version 5.1
<#
.SYNOPSIS
    Setup completo para máquina nova - clona todos os repositórios e copia o Dashboard.
.DESCRIPTION
    Configura uma máquina nova clonando os repositórios Git e preparando o Dashboard.
    Requer Git instalado e credenciais do GitHub configuradas.
.PARAMETER ProjectsPath
    Caminho base onde os projetos serão clonados. Padrão: C:\projetos
.PARAMETER DashboardPath
    Caminho onde copiar o Dashboard. Padrão: Desktop do usuário
.EXAMPLE
    .\setup-maquina-nova.ps1
    .\setup-maquina-nova.ps1 -ProjectsPath "D:\Dev" -DashboardPath "$env:USERPROFILE\Documents"
#>

param(
    [string]$ProjectsPath = "C:\projetos",
    [string]$DashboardPath = "$env:USERPROFILE\Desktop"
)

# Cores para output
$colors = @{
    Success = 'Green'
    Error   = 'Red'
    Warning = 'Yellow'
    Info    = 'Cyan'
}

function Write-Status {
    param(
        [string]$Message,
        [ValidateSet('Success', 'Error', 'Warning', 'Info')]
        [string]$Type = 'Info'
    )
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] " -NoNewline
    Write-Host $Message -ForegroundColor $colors[$Type]
}

function Test-Prerequisites {
    Write-Status "Verificando pré-requisitos..." -Type Info

    # Verificar Git
    try {
        $gitVersion = git --version 2>$null
        Write-Status "✓ Git encontrado: $gitVersion" -Type Success
    }
    catch {
        Write-Status "✗ Git não encontrado. Instale Git antes de continuar." -Type Error
        Write-Status "  Download: https://git-scm.com/download/win" -Type Warning
        exit 1
    }

    # Verificar se estamos em um repositório Git
    try {
        $currentRepo = git rev-parse --show-toplevel 2>$null
        Write-Status "✓ Repositório atual: $currentRepo" -Type Success
    }
    catch {
        Write-Status "⚠ Não é um repositório Git, mas continuando..." -Type Warning
    }
}

function Ensure-Directory {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        try {
            New-Item -ItemType Directory -Path $Path -Force | Out-Null
            Write-Status "✓ Pasta criada: $Path" -Type Success
            return $true
        }
        catch {
            Write-Status "✗ Erro ao criar pasta $Path : $_" -Type Error
            return $false
        }
    }
    else {
        Write-Status "✓ Pasta já existe: $Path" -Type Info
        return $true
    }
}

function Clone-Repository {
    param(
        [string]$Repository,
        [string]$DestinationPath,
        [string]$BranchName = $null
    )

    $repoName = Split-Path $Repository -Leaf

    if (Test-Path $DestinationPath) {
        Write-Status "⚠ Repositório já existe: $repoName" -Type Warning
        Write-Host "   Atualizando repositório..." -ForegroundColor Gray
        try {
            Push-Location $DestinationPath
            git fetch origin
            if ($BranchName) {
                git checkout $BranchName 2>$null
            }
            git pull origin
            Pop-Location
            Write-Status "✓ Repositório atualizado: $repoName" -Type Success
            return $true
        }
        catch {
            Write-Status "✗ Erro ao atualizar $repoName : $_" -Type Error
            Pop-Location
            return $false
        }
    }
    else {
        Write-Status "Clonando $repoName..." -Type Info
        try {
            $cloneArgs = @("clone", $Repository, $DestinationPath)
            & git @cloneArgs

            if ($LASTEXITCODE -eq 0) {
                Write-Status "✓ Clonado com sucesso: $repoName" -Type Success

                # Checkout branch específico se informado
                if ($BranchName) {
                    Push-Location $DestinationPath
                    try {
                        git checkout $BranchName
                        Write-Status "✓ Branch $BranchName ativada" -Type Success
                    }
                    catch {
                        Write-Status "⚠ Não foi possível ativar branch $BranchName" -Type Warning
                    }
                    Pop-Location
                }

                return $true
            }
            else {
                Write-Status "✗ Erro ao clonar $repoName" -Type Error
                return $false
            }
        }
        catch {
            Write-Status "✗ Erro ao clonar $repoName : $_" -Type Error
            return $false
        }
    }
}

function Copy-Dashboard {
    param(
        [string]$DestinationPath
    )

    Write-Status "Configurando Dashboard..." -Type Info

    # Procurar Dashboard na máquina local (se existir)
    $dashboardFolders = @(
        "$env:USERPROFILE\OneDrive - Rio Sul\Área de Trabalho\migracao-projetos\Pacote_Dashboard_Avanco_DRE_v2",
        "$env:USERPROFILE\Desktop\Pacote_Dashboard_Avanco_DRE_v2",
        "$env:USERPROFILE\Documents\Pacote_Dashboard_Avanco_DRE_v2"
    )

    $sourceDashboard = $null
    foreach ($folder in $dashboardFolders) {
        if (Test-Path $folder) {
            $sourceDashboard = $folder
            break
        }
    }

    if ($sourceDashboard) {
        $destFolder = "$DestinationPath\Pacote_Dashboard_Avanco_DRE_v2"

        if (Test-Path $destFolder) {
            Write-Status "⚠ Dashboard já existe em: $destFolder" -Type Warning
            return $true
        }

        try {
            Write-Host "   Copiando de $sourceDashboard..." -ForegroundColor Gray
            Copy-Item -Path $sourceDashboard -Destination $destFolder -Recurse -Force
            Write-Status "✓ Dashboard copiado com sucesso" -Type Success

            # Executar script de desbloqueio se existir
            $unblockScript = "$destFolder\DESBLOQUEAR_WINDOWS.bat"
            if (Test-Path $unblockScript) {
                Write-Host "   Desbloqueando arquivos..." -ForegroundColor Gray
                & $unblockScript | Out-Null
                Write-Status "✓ Arquivos desbloqueados" -Type Success
            }

            return $true
        }
        catch {
            Write-Status "✗ Erro ao copiar Dashboard : $_" -Type Error
            return $false
        }
    }
    else {
        Write-Status "⚠ Pasta do Dashboard não encontrada. Você precisará copiar manualmente:" -Type Warning
        Write-Host "   De: " -ForegroundColor Gray -NoNewline
        Write-Host "Pacote_Dashboard_Avanco_DRE_v2" -ForegroundColor Yellow
        Write-Host "   Para: " -ForegroundColor Gray -NoNewline
        Write-Host "$DestinationPath" -ForegroundColor Yellow
        return $true
    }
}

# ============================================================================
# MAIN
# ============================================================================

Clear-Host
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║          SETUP - MÁQUINA NOVA (Rio Sul)                    ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# 1. Verificar pré-requisitos
Test-Prerequisites
Write-Host ""

# 2. Criar estrutura de pastas
Write-Status "Preparando estrutura de pastas..." -Type Info
if (-not (Ensure-Directory $ProjectsPath)) {
    Write-Status "Erro: Não foi possível criar $ProjectsPath. Verifique as permissões." -Type Error
    exit 1
}
Write-Host ""

# 3. Definir repositórios para clonar
$repositories = @(
    @{
        url         = "https://github.com/fernandovieirars/dashboard-avanco-dre"
        path        = "$ProjectsPath\dashboard-avanco-dre"
        branch      = "claude/setup-maquina-nova-2x6l62"
        description = "Dashboard Avanço DRE (branch principal)"
    },
    @{
        url         = "https://github.com/Rio-Sul-Construcoes/rsc-planejamento-obras"
        path        = "$ProjectsPath\rsc-planejamento-obras"
        branch      = "main"
        description = "RSC - Planejamento de Obras"
    },
    @{
        url         = "https://github.com/fernandovieirars/riosul-report"
        path        = "$ProjectsPath\riosul-report"
        branch      = "main"
        description = "Rio Sul - Report (riosul-report)"
    }
)

# 4. Clonar/atualizar repositórios
Write-Status "Clonando repositórios..." -Type Info
$successCount = 0
$failureCount = 0

foreach ($repo in $repositories) {
    Write-Host ""
    Write-Host "  📦 $($repo.description)" -ForegroundColor Yellow

    if (Clone-Repository -Repository $repo.url -DestinationPath $repo.path -BranchName $repo.branch) {
        $successCount++
    }
    else {
        $failureCount++
    }
}

Write-Host ""

# 5. Copiar Dashboard
Write-Status "Configurando Dashboard..." -Type Info
if (Copy-Dashboard -DestinationPath $DashboardPath) {
    $successCount++
}
else {
    $failureCount++
}

# 6. Resumo final
Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                    RESUMO DO SETUP                         ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Projetos clonados: " -NoNewline
Write-Host "$successCount" -ForegroundColor Green
Write-Host "  Erros: " -NoNewline
Write-Host "$failureCount" -ForegroundColor $(if ($failureCount -eq 0) { 'Green' } else { 'Red' })
Write-Host ""
Write-Host "📁 Caminho dos projetos: " -NoNewline
Write-Host "$ProjectsPath" -ForegroundColor Yellow
Write-Host "📁 Dashboard: " -NoNewline
Write-Host "$DashboardPath\Pacote_Dashboard_Avanco_DRE_v2" -ForegroundColor Yellow
Write-Host ""

if ($failureCount -eq 0) {
    Write-Status "Setup concluído com sucesso! ✓" -Type Success
    Write-Host ""
    Write-Host "Próximos passos:" -ForegroundColor Cyan
    Write-Host "  1. Abra Dashboard_Avanco_DRE.exe em $DashboardPath\Pacote_Dashboard_Avanco_DRE_v2" -ForegroundColor Gray
    Write-Host "  2. Navegue para $ProjectsPath\rsc-planejamento-obras para editar projetos" -ForegroundColor Gray
    Write-Host "  3. Abra o riosul-report em $ProjectsPath\riosul-report" -ForegroundColor Gray
}
else {
    Write-Status "Setup concluído com alguns erros. Verifique acima." -Type Warning
    Write-Host ""
    Write-Host "Possíveis soluções:" -ForegroundColor Yellow
    Write-Host "  • Verifique sua conexão com a internet" -ForegroundColor Gray
    Write-Host "  • Confirme que suas credenciais do GitHub estão configuradas" -ForegroundColor Gray
    Write-Host "  • Verifique se tem acesso aos repositórios (private repos requerem autenticação)" -ForegroundColor Gray
    Write-Host "  • Execute o script novamente para tentar clonar os repositórios que falharam" -ForegroundColor Gray
}

Write-Host ""
$null = Read-Host "Pressione Enter para fechar"
