@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM LAUNCHER AUTOMÁTICO - Setup Máquina Nova (Rio Sul)
REM Baixa o script PowerShell do GitHub e executa automaticamente
REM ============================================================================

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║          SETUP AUTOMÁTICO - MÁQUINA NOVA                   ║
echo ║                  Rio Sul Construções                       ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM Verificar se PowerShell está disponível
where powershell >nul 2>&1
if errorlevel 1 (
    echo ✗ ERRO: PowerShell não encontrado no sistema.
    echo   Verifique se PowerShell está instalado e tente novamente.
    pause
    exit /b 1
)

echo ✓ PowerShell encontrado
echo.

REM Definir caminho do script
set SCRIPT_URL=https://raw.githubusercontent.com/fernandovieirars/dashboard-avanco-dre/claude/setup-maquina-nova-2x6l62/setup-maquina-nova.ps1
set SCRIPT_PATH=%TEMP%\setup-maquina-nova.ps1

echo Baixando script de setup...
echo URL: %SCRIPT_URL%
echo.

REM Baixar o script usando PowerShell
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "try { ^
        Invoke-WebRequest -Uri '%SCRIPT_URL%' -OutFile '%SCRIPT_PATH%'; ^
        Write-Host 'Script baixado com sucesso!' -ForegroundColor Green ^
    } catch { ^
        Write-Host 'Erro ao baixar o script:' -ForegroundColor Red; ^
        Write-Host $_.Exception.Message -ForegroundColor Red; ^
        exit 1 ^
    }"

if errorlevel 1 (
    echo.
    echo ✗ ERRO: Não foi possível baixar o script.
    echo   Possíveis soluções:
    echo   - Verifique sua conexão com a internet
    echo   - Verifique se está logado no GitHub (repos privados requerem autenticação)
    echo.
    pause
    exit /b 1
)

echo.
echo ✓ Script baixado em: %SCRIPT_PATH%
echo.
echo Executando setup...
echo ═════════════════════════════════════════════════════════════
echo.

REM Executar o script PowerShell
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%"

if errorlevel 1 (
    echo.
    echo ╔════════════════════════════════════════════════════════════╗
    echo ║                   SETUP COM ERROS                          ║
    echo ╚════════════════════════════════════════════════════════════╝
    echo.
    echo Verifique os erros acima e tente novamente.
    pause
    exit /b 1
)

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║              SETUP CONCLUÍDO COM SUCESSO!                  ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo Arquivos baixados e configurados:
echo   • Dashboard Avanço DRE
echo   • RSC Planejamento Obras
echo   • Rio Sul Report
echo.
echo Seus projetos estão prontos em:
echo   C:\projetos\
echo.
pause
