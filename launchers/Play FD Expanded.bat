@echo off
rem Starts Frontier Defense Expanded from its own R2FDExpanded folder.
rem Your normal R2Northstar mods and saves are not used or changed.
setlocal
cd /d "%~dp0"
if not exist "Titanfall2.exe" (
    echo Put this file and the R2FDExpanded folder in your Titanfall 2 folder.
    echo That is the folder that has Titanfall2.exe in it.
    pause
    exit /b 1
)
if not exist "NorthstarLauncher.exe" (
    echo NorthstarLauncher.exe was not found. Install Northstar first:
    echo https://github.com/R2Northstar/Northstar/releases
    pause
    exit /b 1
)
if not exist "R2FDExpanded\Northstar.dll" (
    echo The R2FDExpanded folder is missing or incomplete.
    echo Extract the whole ZIP into your Titanfall 2 folder again.
    pause
    exit /b 1
)
start "" "NorthstarLauncher.exe" -profile=R2FDExpanded %*
