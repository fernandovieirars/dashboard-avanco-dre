@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================================================
REM TUDO AUTOMATICO - Rio Sul
REM Um clique: baixa tudo do GitHub e configura a maquina nova
REM Usa git clone (funciona com repositorios privados)
REM ============================================================================

title Setup Automatico - Rio Sul

echo.
echo ============================================================
echo         SETUP AUTOMATICO COMPLETO - RIO SUL
echo         Um clique e tudo pronto
echo ============================================================
echo.

REM ---------------------------------------------------------------
REM 1. Verificar Git
REM ---------------------------------------------------------------
where git >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Git nao encontrado no sistema.
    echo.
    echo Instale o Git primeiro: https://git-scm.com/download/win
    echo Depois execute este arquivo novamente.
    echo.
    pause
    exit /b 1
)
echo [OK] Git instalado
echo.

REM ---------------------------------------------------------------
REM 2. Detectar OneDrive
REM ---------------------------------------------------------------
set "ONEDRIVE_PATH="
if exist "%USERPROFILE%\OneDrive - Rio Sul" set "ONEDRIVE_PATH=%USERPROFILE%\OneDrive - Rio Sul"
if not defined ONEDRIVE_PATH if exist "%USERPROFILE%\OneDrive" set "ONEDRIVE_PATH=%USERPROFILE%\OneDrive"

if defined ONEDRIVE_PATH (
    echo [OK] OneDrive: !ONEDRIVE_PATH!
) else (
    echo [AVISO] OneDrive nao encontrado - usando Desktop
    set "ONEDRIVE_PATH=%USERPROFILE%"
)
echo.

REM ---------------------------------------------------------------
REM 3. Criar pasta de projetos
REM ---------------------------------------------------------------
set "PROJETOS=C:\projetos"
if not exist "%PROJETOS%" (
    mkdir "%PROJETOS%" 2>nul
    if errorlevel 1 (
        echo [AVISO] Sem permissao em C:\ - usando pasta do usuario
        set "PROJETOS=%USERPROFILE%\projetos"
        mkdir "!PROJETOS!" 2>nul
    )
)
echo [OK] Pasta de projetos: %PROJETOS%
echo.

echo ============================================================
echo   CLONANDO REPOSITORIOS
echo ============================================================
echo.

set OK=0
set ERRO=0

REM ---------------------------------------------------------------
REM 4. Clonar cada repositorio
REM ---------------------------------------------------------------

call :CloneRepo "dashboard-avanco-dre" "https://github.com/fernandovieirars/dashboard-avanco-dre.git"
call :CloneRepo "rsc-planejamento-obras" "https://github.com/Rio-Sul-Construcoes/rsc-planejamento-obras.git"
call :CloneRepo "riosul-report" "https://github.com/fernandovieirars/riosul-report.git"

echo.
echo ============================================================
echo   COPIANDO DASHBOARD
echo ============================================================
echo.

REM ---------------------------------------------------------------
REM 5. Copiar Dashboard para o Desktop
REM ---------------------------------------------------------------
set "DASH_ORIGEM="
for %%D in (
    "!ONEDRIVE_PATH!\Area de Trabalho\migracao-projetos\Pacote_Dashboard_Avanco_DRE_v2"
    "!ONEDRIVE_PATH!\Desktop\migracao-projetos\Pacote_Dashboard_Avanco_DRE_v2"
    "%USERPROFILE%\Desktop\Pacote_Dashboard_Avanco_DRE_v2"
) do (
    if not defined DASH_ORIGEM if exist %%D set "DASH_ORIGEM=%%~D"
)

set "DASH_DESTINO=%USERPROFILE%\Desktop\Pacote_Dashboard_Avanco_DRE_v2"

if defined DASH_ORIGEM (
    if exist "!DASH_DESTINO!" (
        echo [OK] Dashboard ja esta no Desktop
    ) else (
        echo Copiando Dashboard...
        xcopy "!DASH_ORIGEM!" "!DASH_DESTINO!\" /E /I /Q /Y >nul
        if errorlevel 1 (
            echo [ERRO] Falha ao copiar Dashboard
            set /a ERRO+=1
        ) else (
            echo [OK] Dashboard copiado para o Desktop
            echo Desbloqueando arquivos do Windows...
            powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '!DASH_DESTINO!' -Recurse | Unblock-File" 2>nul
            echo [OK] Arquivos desbloqueados
            set /a OK+=1
        )
    )
) else (
    echo [AVISO] Pasta do Dashboard nao encontrada nesta maquina.
    echo         Copie manualmente a pasta Pacote_Dashboard_Avanco_DRE_v2
    echo         para o Desktop quando tiver acesso a ela.
)

REM ---------------------------------------------------------------
REM 6. Resumo
REM ---------------------------------------------------------------
echo.
echo ============================================================
echo   RESUMO
echo ============================================================
echo.
echo   Sucesso: %OK%
echo   Erros:   %ERRO%
echo.
echo   Projetos em: %PROJETOS%
echo   Dashboard em: %USERPROFILE%\Desktop
echo.

if %ERRO% equ 0 (
    echo   ***  TUDO PRONTO!  ***
    echo.
    echo   Abra %PROJETOS% para ver seus projetos.
) else (
    echo   Alguns itens falharam. Verifique acima.
    echo.
    echo   Dicas:
    echo   - Repositorios privados precisam de login no GitHub
    echo   - Execute: git config --global credential.helper manager
    echo   - Na primeira vez o Windows vai pedir seu login do GitHub
    echo   - Pode rodar este arquivo de novo sem problema
)

echo.
pause
exit /b 0

REM ============================================================================
REM FUNCAO: Clonar ou atualizar repositorio
REM ============================================================================
:CloneRepo
set "NOME=%~1"
set "URL=%~2"
set "DESTINO=%PROJETOS%\%NOME%"

echo   %NOME%

if exist "%DESTINO%\.git" (
    echo     Ja existe - atualizando...
    pushd "%DESTINO%"
    git pull >nul 2>&1
    if errorlevel 1 (
        echo     [AVISO] Nao foi possivel atualizar ^(ha alteracoes locais?^)
    ) else (
        echo     [OK] Atualizado
    )
    popd
    set /a OK+=1
) else (
    echo     Clonando...
    git clone "%URL%" "%DESTINO%" >nul 2>&1
    if errorlevel 1 (
        echo     [ERRO] Falha ao clonar - verifique acesso ao repositorio
        set /a ERRO+=1
    ) else (
        echo     [OK] Clonado
        set /a OK+=1
    )
)
echo.
exit /b 0
