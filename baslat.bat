@echo off
setlocal
title TeknoStore
cd /d "%~dp0"
set LOG=kurulum.log
set DOTNET_WATCH_RESTART_ON_RUDE_EDIT=true
set DOTNET_WATCH_SUPPRESS_LAUNCH_BROWSER=1

echo ============================================
echo    TeknoStore baslatiliyor
echo ============================================
echo.

where dotnet >nul 2>&1
if errorlevel 1 (
  echo .NET 8 SDK bulunamadi. https://dotnet.microsoft.com/download/dotnet/8.0 adresinden kurun.
  goto son
)

powershell -NoProfile -Command "$me=(Get-CimInstance Win32_Process -Filter \"ProcessId=$PID\").ParentProcessId; Get-CimInstance Win32_Process -Filter \"Name='cmd.exe'\" | Where-Object { $_.ProcessId -ne $me -and $_.CommandLine -like '*TeknoStore\baslat.bat*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; Get-CimInstance Win32_Process -Filter \"Name='dotnet.exe' or Name='TeknoStore.Web.exe' or Name='TeknoStore.API.exe'\" | Where-Object { $_.CommandLine -like '*TeknoStore.*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
timeout /t 3 /nobreak >nul
echo TeknoStore baslatiliyor > %LOG%

sc query MSSQLSERVER | find "RUNNING" >nul
if errorlevel 1 echo UYARI: SQL Server servisi calismiyor gorunuyor. Hizmetler'den "SQL Server (MSSQLSERVER)" servisini baslatin.

echo [1/4] Urun gorselleri kontrol ediliyor...
powershell -NoProfile -ExecutionPolicy Bypass -File gorsel-indir.ps1 >> %LOG% 2>&1

echo [2/4] Proje derleniyor...
if not exist TeknoStore.sln (
  dotnet new sln -n TeknoStore >> %LOG% 2>&1
  for %%p in (Core Data Service Web API) do dotnet sln TeknoStore.sln add src\TeknoStore.%%p >> %LOG% 2>&1
)
dotnet build TeknoStore.sln >> %LOG% 2>&1 || goto hata

echo [3/4] Veritabani migration kontrolu...
if not exist .config\dotnet-tools.json (
  dotnet new tool-manifest >> %LOG% 2>&1
  dotnet tool install dotnet-ef --version 8.0.* >> %LOG% 2>&1
)
dotnet tool restore >> %LOG% 2>&1
if not exist src\TeknoStore.Data\Migrations\*_StoreFeatures.cs (
  dotnet ef migrations add StoreFeatures -p src\TeknoStore.Data -s src\TeknoStore.Web >> %LOG% 2>&1 || goto hata
  dotnet build TeknoStore.sln >> %LOG% 2>&1 || goto hata
)

echo [4/4] Sunucular aciliyor...
echo.
echo    Magaza  : http://localhost:5100
echo    Swagger : http://localhost:5200/swagger
echo.
echo Hazir olunca tarayici kendiliginden acilacak.
echo Bu pencereyi kapatirsaniz magaza durur.
echo BASLATILIYOR >> %LOG%

start "TeknoStore API" /min cmd /c "dotnet run --no-build --project src\TeknoStore.API --launch-profile http"
start "TeknoStore tarayici" /min powershell -NoProfile -Command "for($i=0;$i -lt 90;$i++){try{Invoke-WebRequest http://localhost:5100 -UseBasicParsing -TimeoutSec 60|Out-Null; Invoke-WebRequest http://localhost:5200/swagger/index.html -UseBasicParsing -TimeoutSec 10|Out-Null; Start-Process http://localhost:5100; Start-Process http://localhost:5200/swagger; break}catch{Start-Sleep 2}}"
dotnet watch --non-interactive --project src\TeknoStore.Web run --launch-profile http >> %LOG% 2>&1
goto son

:hata
echo HATA >> %LOG%
echo.
echo Bir hata olustu. Ayrintilar kurulum.log dosyasinda.
:son
pause
