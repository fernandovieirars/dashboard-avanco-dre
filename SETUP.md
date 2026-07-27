# 🚀 Setup Automático - Máquina Nova

Script automático para clonar todos os projetos da Rio Sul em uma máquina nova.

## ⚡ Opção 1: Uma linha (mais rápido)

Abra **PowerShell** na máquina nova e execute:

```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process; Invoke-WebRequest -Uri "https://raw.githubusercontent.com/fernandovieirars/dashboard-avanco-dre/claude/setup-maquina-nova-2x6l62/setup-maquina-nova.ps1" -OutFile $PROFILE\..\setup.ps1; & $PROFILE\..\setup.ps1
```

## ⚡ Opção 2: Arquivo .bat (mais simples)

1. Baixe este arquivo: **`setup-maquina-nova-launcher.bat`**
2. **Duplo clique** no arquivo
3. Pronto! ✓

## 📋 Pré-requisitos

- ✅ **Git** instalado ([Download](https://git-scm.com/download/win))
- ✅ **Conexão com internet**
- ✅ **Credenciais do GitHub** configuradas (para repos privados)

## 📦 O que será instalado

| Projeto | Pasta | Branch |
|---------|-------|--------|
| Dashboard Avanço DRE | `C:\projetos\dashboard-avanco-dre` | `claude/setup-maquina-nova-2x6l62` |
| RSC Planejamento | `C:\projetos\rsc-planejamento-obras` | `main` |
| Rio Sul Report | `C:\projetos\riosul-report` | `main` |
| Dashboard GUI | `Desktop\Pacote_Dashboard_Avanco_DRE_v2\` | — |

## ❓ Perguntas Frequentes

### O script não funciona
- Verifique se Git está instalado: `git --version`
- Verifique sua conexão com internet
- Se os repos são privados, configure suas credenciais do GitHub

### Posso mudar os caminhos?
Sim! Use os parâmetros:

```powershell
.\setup-maquina-nova.ps1 -ProjectsPath "D:\Dev" -DashboardPath "$env:USERPROFILE\Documents"
```

### E se o script falhar pela metade?
Execute novamente. Ele vai:
- **Atualizar** repositórios que já existem
- **Clonar** apenas os que faltam
- **Pular** o Dashboard se já estiver lá

## 📞 Suporte

Se tiver problemas:
1. Verifique se Git está instalado
2. Teste a conexão: `ping github.com`
3. Verifique as credenciais do GitHub
4. Execute o script novamente

---

**Versão:** 1.0  
**Última atualização:** 2026-07-27  
**Repositório:** https://github.com/fernandovieirars/dashboard-avanco-dre
