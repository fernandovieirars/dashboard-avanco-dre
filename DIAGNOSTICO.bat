@echo off
chcp 65001 >nul
setlocal

REM ============================================================================
REM DIAGNOSTICO - descobre por que o setup nao funciona nesta maquina
REM Gera o arquivo diagnostico-riosul.txt no Desktop para voce enviar
REM ============================================================================

set "LOG=%USERPROFILE%\Desktop\diagnostico-riosul.txt"

echo.
echo ============================================================
echo   DIAGNOSTICO - Setup Rio Sul
echo   Coletando informacoes... aguarde
echo ============================================================
echo.

> "%LOG%" (
    echo === DIAGNOSTICO SETUP RIO SUL ===
    echo Data: %DATE% %TIME%
    echo Usuario: %USERNAME%
    echo Maquina: %COMPUTERNAME%
    echo.

    echo --- GIT ---
    git --version 2>&1
    echo.
    echo Configuracao do git:
    git config --global --list 2>&1
    echo.

    echo --- POWERSHELL ---
    powershell -NoProfile -Command "$PSVersionTable.PSVersion" 2>&1
    echo.
    echo Politica de execucao por escopo:
    powershell -NoProfile -Command "Get-ExecutionPolicy -List | Out-String" 2>&1
    echo.

    echo --- PASTAS ---
    echo USERPROFILE = %USERPROFILE%
    if exist "%USERPROFILE%\Desktop" (echo Desktop: EXISTE) else (echo Desktop: NAO EXISTE)
    if exist "%USERPROFILE%\OneDrive - Rio Sul" (echo OneDrive - Rio Sul: EXISTE) else (echo OneDrive - Rio Sul: NAO EXISTE)
    if exist "%USERPROFILE%\OneDrive" (echo OneDrive: EXISTE) else (echo OneDrive: NAO EXISTE)
    if exist "C:\projetos" (echo C:\projetos: EXISTE) else (echo C:\projetos: NAO EXISTE)
    echo.
    echo Conteudo do OneDrive:
    dir "%USERPROFILE%\OneDrive - Rio Sul" /b 2>&1
    echo.

    echo --- PERMISSAO DE ESCRITA EM C: ---
    mkdir "C:\__teste_riosul__" 2>&1 && (echo C: GRAVAVEL & rmdir "C:\__teste_riosul__") || echo C: SEM PERMISSAO
    echo.

    echo --- REDE / PROXY ---
    echo Variaveis de proxy:
    echo HTTP_PROXY=%HTTP_PROXY%
    echo HTTPS_PROXY=%HTTPS_PROXY%
    echo.
    echo Proxy do git:
    git config --global --get http.proxy 2>&1
    echo.
    echo Teste de conexao com github.com:
    powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'https://github.com' -UseBasicParsing -TimeoutSec 15; 'HTTP ' + $r.StatusCode + ' - CONEXAO OK' } catch { 'FALHOU: ' + $_.Exception.Message }" 2>&1
    echo.

    echo --- TESTE DE ACESSO AOS REPOSITORIOS ---
    echo.
    echo [1] dashboard-avanco-dre:
    git ls-remote https://github.com/fernandovieirars/dashboard-avanco-dre.git HEAD 2>&1
    echo.
    echo [2] rsc-planejamento-obras:
    git ls-remote https://github.com/Rio-Sul-Construcoes/rsc-planejamento-obras.git HEAD 2>&1
    echo.
    echo [3] riosul-report:
    git ls-remote https://github.com/fernandovieirars/riosul-report.git HEAD 2>&1
    echo.

    echo === FIM ===
)

echo.
echo ============================================================
echo   PRONTO
echo ============================================================
echo.
echo Arquivo gerado em:
echo   %LOG%
echo.
echo Abra esse arquivo, copie o conteudo e cole na conversa.
echo.

start "" notepad "%LOG%"

pause
