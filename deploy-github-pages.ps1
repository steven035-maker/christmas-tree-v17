<#
一键把当前目录的 index.html 部署到 GitHub Pages
用法：
  .\deploy-github-pages.ps1 -Token "ghp_xxx" -RepoName "christmas-tree-v17"
  .\deploy-github-pages.ps1 -Token "ghp_xxx" -RepoName "christmas-tree-v17" -Private
#>
param(
    [Parameter(Mandatory = $true)][string]$Token,
    [string]$RepoName = "christmas-tree-v17",
    [switch]$Private
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$api = "https://api.github.com"
$headers = @{
    Authorization          = "Bearer $Token"
    "User-Agent"           = "doubao-deploy"
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
}

Write-Host "[1/5] 校验 Token..." -ForegroundColor Cyan
try {
    $me = Invoke-RestMethod -Uri "$api/user" -Headers $headers -TimeoutSec 30
} catch {
    throw "Token 无效或无权限：$($_.Exception.Message)"
}
$login = $me.login
Write-Host "      已登录：$login" -ForegroundColor Green

Write-Host "[2/5] 创建仓库 $login/$RepoName ..." -ForegroundColor Cyan
$body = @{
    name        = $RepoName
    private     = [bool]$Private
    auto_init   = $false
    description = "Christmas tree v17.6 - single-file HTML particle christmas tree"
} | ConvertTo-Json
try {
    $repo = Invoke-RestMethod -Method Post -Uri "$api/user/repos" -Headers $headers `
        -ContentType "application/json; charset=utf-8" -Body $body -TimeoutSec 30
    Write-Host "      仓库已创建" -ForegroundColor Green
} catch {
    $msg = $_.Exception.Message
    if ($msg -match "already exists" -or $msg -match "422") {
        Write-Host "      仓库已存在，直接复用" -ForegroundColor Yellow
        $repo = Invoke-RestMethod -Uri "$api/repos/$login/$RepoName" -Headers $headers -TimeoutSec 30
    } else {
        throw "创建仓库失败：$msg"
    }
}

Write-Host "[3/5] 提交代码..." -ForegroundColor Cyan
Push-Location $root
try {
    if (-not (Test-Path ".git")) { git init -b main | Out-Null }
    if (-not (Test-Path ".gitignore")) {
        ".gitignore`npreview.png`n*.psd" | Out-File -FilePath ".gitignore" -Encoding utf8
    }
    if (-not (Test-Path ".nojekyll")) { New-Item -ItemType File -Name ".nojekyll" | Out-Null }
    git add -A
    git -c user.name="$login" -c user.email="$login@users.noreply.github.com" `
        commit -m "feat: christmas tree v17.6 single-file page" | Out-Null
    git branch -M main 2>$null

    Write-Host "[4/5] 推送 main ..." -ForegroundColor Cyan
    git remote remove origin 2>$null
    git remote add origin "https://x-access-token:$Token@github.com/$login/$RepoName.git"
    git push -u origin main
} finally {
    Pop-Location
}

Write-Host "[5/5] 开启 GitHub Pages ..." -ForegroundColor Cyan
$pagesBody = @{ source = @{ branch = "main"; path = "/" } } | ConvertTo-Json
try {
    Invoke-RestMethod -Method Post -Uri "$api/repos/$login/$RepoName/pages" -Headers $headers `
        -ContentType "application/json; charset=utf-8" -Body $pagesBody -TimeoutSec 30 | Out-Null
    Write-Host "      Pages 已开启" -ForegroundColor Green
} catch {
    try {
        Invoke-RestMethod -Method Put -Uri "$api/repos/$login/$RepoName/pages" -Headers $headers `
            -ContentType "application/json; charset=utf-8" -Body $pagesBody -TimeoutSec 30 | Out-Null
        Write-Host "      Pages 已更新" -ForegroundColor Green
    } catch {
        Write-Host "      Pages 自动开通失败，请到仓库 Settings > Pages 选 main / root" -ForegroundColor Yellow
    }
}

$url = "https://$login.github.io/$RepoName/"
Write-Host ""
Write-Host "完成！访问地址（首次生效约 1-2 分钟）：" -ForegroundColor Green
Write-Host "  $url" -ForegroundColor White
Write-Host "仓库地址：$($repo.html_url)"
