@echo off
chcp 65001 >nul
title Publicar Treinamento MDO - GitHub Pages

echo.
echo ========================================
echo   PUBLICAR TREINAMENTO MDO ONLINE
echo   GitHub Pages - Gratuito e 24/7
echo ========================================
echo.

:: Verifica se o Git está instalado
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] Git nao esta instalado.
    echo.
    echo Acesse: https://git-scm.com/download/win
    echo Baixe e instale. Depois rode este script novamente.
    echo.
    pause
    exit /b
)
echo [OK] Git instalado.

:: Define pasta do projeto
set "PASTA=C:\sistema mdo\treinamento"
set "ARQUIVO=%PASTA%\treinamento-nr.html"

:: Verifica se o arquivo HTML existe
if not exist "%ARQUIVO%" (
    echo.
    echo [ERRO] Arquivo nao encontrado em:
    echo        %ARQUIVO%
    echo.
    echo Certifique-se de que o arquivo treinamento-nr.html
    echo esta salvo em:  C:\sistema mdo\treinamento\
    echo.
    pause
    exit /b
)
echo [OK] Arquivo HTML encontrado.

:: Pede usuario do GitHub
echo.
set /p GITHUB_USER="Digite seu usuario do GitHub (ex: paulomdo): "
echo.

:: Define nome do repositorio
set "REPO_NAME=treinamento-mdo"
set "REMOTE_URL=https://github.com/%GITHUB_USER%/%REPO_NAME%.git"

:: Navega para a pasta
cd /d "%PASTA%"

:: Inicializa o repositorio se necessario
if not exist ".git" (
    echo Configurando repositorio Git...
    git init
    git checkout -b main 2>nul || git branch -M main
    git config user.email "deploy@mdo.local"
    git config user.name "MDO Deploy"
    echo [OK] Repositorio configurado.
) else (
    echo [OK] Repositorio ja existe.
)

:: Renomeia o arquivo para index.html (GitHub Pages exige este nome)
if not exist "index.html" (
    copy "%ARQUIVO%" "%PASTA%\index.html" >nul
    echo [OK] Arquivo copiado como index.html
) else (
    copy /y "%ARQUIVO%" "%PASTA%\index.html" >nul
    echo [OK] index.html atualizado.
)

:: Cria README
(
echo # Treinamento NR-01 e NR-18 - Mestre das Obras Express
echo.
echo Treinamento obrigatorio em Seguranca do Trabalho na Construcao Civil.
echo.
echo Acesse: https://%GITHUB_USER%.github.io/%REPO_NAME%
echo.
echo Base legal: Portaria MTE 1.419/2024 - NR-01 - NR-18 - NR-35 - NR-06
) > README.md

:: Adiciona e faz commit
git add .
git commit -m "Deploy MDO - Treinamento NR-01 e NR-18" 2>nul || (
    git add .
    git commit --allow-empty -m "Deploy MDO"
)
echo [OK] Arquivos preparados.

:: Conecta ao repositorio remoto
git remote remove origin 2>nul
git remote add origin %REMOTE_URL%

echo.
echo ========================================
echo   PASSO 1: CRIAR O REPOSITORIO
echo ========================================
echo.
echo Abra o link abaixo no navegador:
echo.
echo   https://github.com/new
echo.
echo Preencha assim:
echo   - Repository name: treinamento-mdo
echo   - Marque: PUBLIC
echo   - NAO marque mais nada
echo   - Clique em: Create repository
echo.
pause

echo.
echo ========================================
echo   PASSO 2: ENVIANDO PARA O GITHUB
echo ========================================
echo.
echo O GitHub vai pedir login. Use:
echo   - Usuario: seu usuario do GitHub
echo   - Senha: SEU TOKEN (nao sua senha normal)
echo.
echo Para gerar o token (se nao tiver):
echo   1. github.com - clique na foto do perfil
echo   2. Settings - Developer Settings
echo   3. Personal Access Tokens - Tokens (classic)
echo   4. Generate new token (classic)
echo   5. Marque apenas: repo
echo   6. Clique Generate - COPIE o token
echo   7. Cole aqui como senha (nao aparece na tela, normal)
echo.

git push -u origin main --force

if %errorlevel% neq 0 (
    echo.
    echo [ERRO] Falhou o envio. Verifique o usuario e o token.
    echo Tente rodar o script novamente.
    pause
    exit /b
)

echo.
echo ========================================
echo   PASSO 3: ATIVAR O GITHUB PAGES
echo ========================================
echo.
echo Abra no navegador:
echo.
echo   https://github.com/%GITHUB_USER%/%REPO_NAME%/settings/pages
echo.
echo Configure assim:
echo   - Source: Deploy from a branch
echo   - Branch: main
echo   - Pasta: / (root)
echo   - Clique em: Save
echo.
echo Aguarde 2-3 minutos e acesse:
echo.
echo   https://%GITHUB_USER%.github.io/%REPO_NAME%
echo.
echo Copie esse link e mande no WhatsApp para os funcionarios!
echo.

:: Cria script de atualizacao
(
echo @echo off
echo chcp 65001 ^>nul
echo title Atualizar Treinamento MDO
echo echo Atualizando site...
echo cd /d "C:\sistema mdo\treinamento"
echo copy /y "treinamento-nr.html" "index.html" ^>nul
echo git add .
echo git commit -m "Atualizacao %%date%% %%time%%"
echo git push origin main
echo echo.
echo echo [OK] Site atualizado!
echo echo Acesse: https://%GITHUB_USER%.github.io/%REPO_NAME%
echo pause
) > "%PASTA%\atualizar_site.bat"

echo ========================================
echo   CONCLUIDO COM SUCESSO!
echo ========================================
echo.
echo Link do treinamento:
echo   https://%GITHUB_USER%.github.io/%REPO_NAME%
echo.
echo Para atualizar o site no futuro, rode:
echo   atualizar_site.bat (na mesma pasta)
echo.
pause
