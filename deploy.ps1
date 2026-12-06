
param(
    [Parameter(Mandatory = $true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"

# Project directories
$RepoDir = $PSScriptRoot
$AppDir = Join-Path $RepoDir "myapp"
$ChartDir = Join-Path $AppDir "my-app"
$ValuesFile = Join-Path $ChartDir "values.yaml"

Write-Host "`n===== 1. Building Gradle application =====" -ForegroundColor Cyan

Set-Location $AppDir

if (!(Test-Path ".\gradlew.bat")) {
    throw "Gradle wrapper not found: $AppDir\gradlew.bat"
}

.\gradlew.bat clean bootJar

if ($LASTEXITCODE -ne 0) {
    throw "Gradle build failed"
}

# Find executable Spring Boot JAR, excluding plain JAR
$Jar = Get-ChildItem ".\build\libs\*.jar" |
    Where-Object { $_.Name -notlike "*-plain.jar" } |
    Select-Object -First 1

if (!$Jar) {
    throw "Spring Boot JAR not found"
}

Copy-Item $Jar.FullName ".\build\app.jar" -Force

Write-Host "JAR created: $($Jar.Name)" -ForegroundColor Green

Write-Host "`n===== 2. Building Docker image =====" -ForegroundColor Cyan

$Image = "my-app:$Version"

docker build -t $Image .

if ($LASTEXITCODE -ne 0) {
    throw "Docker build failed"
}

Write-Host "`n===== 3. Loading image into Minikube =====" -ForegroundColor Cyan

minikube image load $Image

if ($LASTEXITCODE -ne 0) {
    throw "Minikube image load failed"
}

Write-Host "`n===== 4. Updating Helm values =====" -ForegroundColor Cyan

if (!(Test-Path $ValuesFile)) {
    throw "Helm values.yaml not found"
}

$Content = Get-Content $ValuesFile -Raw

$Pattern = '(?m)^(\s*tag:\s*)["'']?[^"''\r\n]+["'']?\s*$'

if ($Content -notmatch $Pattern) {
    throw "Could not find image.tag in values.yaml"
}

$Content = [regex]::Replace(
    $Content,
    $Pattern,
    "`${1}`"$Version`"",
    1
)

Set-Content $ValuesFile $Content

Write-Host "Updated image tag to $Version" -ForegroundColor Green

Write-Host "`n===== 5. Committing and pushing to GitHub =====" -ForegroundColor Cyan

Set-Location $RepoDir

git add .
if ($LASTEXITCODE -ne 0) { throw "Git add failed" }

git commit -m "Deploy my-app version $Version"
if ($LASTEXITCODE -ne 0) { throw "Git commit failed" }

git push
if ($LASTEXITCODE -ne 0) { throw "Git push failed" }

Write-Host "`n===== Deployment configuration pushed =====" -ForegroundColor Green

Write-Host "Open Argo CD and sync sample-argo-deployment if auto-sync is disabled."
Write-Host "New image: $Image" -ForegroundColor Green
