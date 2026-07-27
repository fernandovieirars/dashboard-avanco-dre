@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================================================
REM SINCRONIZAR SETUP COM ONEDRIVE - Rio Sul
REM Baixa automaticamente os arquivos do GitHub e salva no OneDrive
REM ============================================================================

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║     SINCRONIZAR SETUP COM ONEDRIVE - Rio Sul              ║
echo ║     (Baixa automaticamente do GitHub)                      ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM Detectar pasta do OneDrive automaticamente
set ONEDRIVE_PATH=
if exist "%USERPROFILE%\OneDrive - Rio Sul" (
    set "ONEDRIVE_PATH=%USERPROFILE%\OneDrive - Rio Sul"
) else if exist "%USERPROFILE%\OneDrive" (
    set "ONEDRIVE_PATH=%USERPROFILE%\OneDrive"
) else (
    echo ✗ ERRO: Pasta do OneDrive não encontrada!
    echo.
    echo Procuradas em:
    echo   • %USERPROFILE%\OneDrive - Rio Sul
    echo   • %USERPROFILE%\OneDrive
    echo.
    echo Verifique se o OneDrive está sincronizado ou insira o caminho manualmente.
    pause
    exit /b 1
)

echo ✓ OneDrive encontrado: !ONEDRIVE_PATH!
echo.

REM Definir pasta de destino
set "DEST_PATH=!ONEDRIVE_PATH!\Área de Trabalho\migracao-projetos"

REM Criar pasta se não existir
if not exist "!DEST_PATH!" (
    echo Criando pasta: !DEST_PATH!
    mkdir "!DEST_PATH!" || (
        echo ✗ ERRO: Não foi possível criar a pasta.
        pause
        exit /b 1
    )
    echo ✓ Pasta criada
) else (
    echo ✓ Pasta já existe: !DEST_PATH!
)

echo.
echo ═════════════════════════════════════════════════════════════
echo Baixando arquivos do GitHub...
echo ═════════════════════════════════════════════════════════════
echo.

REM URLs dos arquivos no GitHub
set "GITHUB_URL=https://raw.githubusercontent.com/fernandovieirars/dashboard-avanco-dre/claude/setup-maquina-nova-2x6l62"
set "FILES[0]=setup-maquina-nova.ps1"
set "FILES[1]=setup-maquina-nova-launcher.bat"
set "FILES[2]=SETUP.md"

REM Contador de sucesso/erro
set SUCCESS=0
set FAILED=0

REM Baixar cada arquivo
for /L %%i in (0,1,2) do (
    set FILE=!FILES[%%i]!
    set "FILE_URL=!GITHUB_URL!/!FILE!"
    set "FILE_PATH=!DEST_PATH!\!FILE!"

    echo Baixando: !FILE!

    REM Usar PowerShell para baixar (mais confiável)
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "try { ^
            Invoke-WebRequest -Uri '!FILE_URL!' -OutFile '!FILE_PATH!' -ErrorAction Stop; ^
            Write-Host '  ✓ Arquivo salvo' -ForegroundColor Green ^
        } catch { ^
            Write-Host '  ✗ Erro ao baixar' -ForegroundColor Red; ^
            Write-Host ('  ' + $_.Exception.Message) -ForegroundColor Red; ^
            exit 1 ^
        }"

    if errorlevel 1 (
        set /a FAILED=!FAILED!+1
        echo.
    ) else (
        set /a SUCCESS=!SUCCESS!+1
        echo.
    )
)

echo ═════════════════════════════════════════════════════════════
echo.
echo ✓ Arquivos baixados: !SUCCESS! / 3
if !FAILED! gtr 0 (
    echo ✗ Erros: !FAILED!
)
echo.
echo Local: !DEST_PATH!
echo.

if !FAILED! equ 0 (
    echo ╔════════════════════════════════════════════════════════════╗
    echo ║           SINCRONIZAÇÃO CONCLUÍDA COM SUCESSO!             ║
    echo ╚════════════════════════════════════════════════════════════╝
    echo.
    echo Seus arquivos estão salvos no OneDrive:
    echo   • setup-maquina-nova.ps1
    echo   • setup-maquina-nova-launcher.bat ← duplo clique para usar
    echo   • SETUP.md
    echo.
    echo Próximo passo: Execute setup-maquina-nova-launcher.bat
    echo.
) else (
    echo ╔════════════════════════════════════════════════════════════╗
    echo ║         SINCRONIZAÇÃO COM ERROS - VERIFIQUE ACIMA          ║
    echo ╚════════════════════════════════════════════════════════════╝
    echo.
    echo Possíveis soluções:
    echo   • Verifique sua conexão com internet
    echo   • Verifique se o OneDrive está sincronizado
    echo   • Tente novamente em alguns minutos
    echo.
)

pause
