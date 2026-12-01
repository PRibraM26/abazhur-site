# Публикация сайта «Абажур событий» на GitHub Pages.
# Требует: gh auth login (аккаунт PRibraM26). Запуск: pwsh -File publish.ps1
$ErrorActionPreference = 'Stop'
$gh = 'C:\Program Files\GitHub CLI\gh.exe'
$repo = 'abazhur-site'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here

$status = & $gh auth status 2>&1 | Out-String
if ($status -match 'not logged') { throw 'gh не авторизован: выполните gh auth login --web' }

# 1. Репозиторий (если его нет)
$exists = & $gh api "repos/PRibraM26/$repo" 2>$null
if ($LASTEXITCODE -ne 0) {
    & $gh repo create "PRibraM26/$repo" --public `
        --description 'Сайт приложения «Абажур событий»: сведения, политика конфиденциальности, условия' | Out-Null
}

# 2. Коммит и push
if (-not (Test-Path .git)) { git init -b main | Out-Null }
git add -A
$env:GIT_AUTHOR_NAME = 'PRibraM26'; $env:GIT_AUTHOR_EMAIL = 'PRibraM26@users.noreply.github.com'
$env:GIT_COMMITTER_NAME = 'PRibraM26'; $env:GIT_COMMITTER_EMAIL = 'PRibraM26@users.noreply.github.com'
git commit -m 'Сайт приложения: главная, политика конфиденциальности, условия' 2>$null | Out-Null
git remote remove origin 2>$null
git remote add origin "https://github.com/PRibraM26/$repo.git"
git -c credential.helper="!gh auth git-credential" push -u origin main --force

# 3. Pages
& $gh api --method POST "repos/PRibraM26/$repo/pages" -f 'source[branch]=main' -f 'source[path]=/' 2>$null | Out-Null
Start-Sleep -Seconds 20
$latest = & $gh api "repos/PRibraM26/$repo/pages/builds/latest" | ConvertFrom-Json
"status: $($latest.status)"
"URL: https://prbram26.github.io/$repo/"
