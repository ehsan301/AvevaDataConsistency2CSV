@echo off
setlocal enabledelayedexpansion

:: Set file paths

set "input_file=%~1"
set "output_file=%~dpn1.csv"
set "active=0"
set "descValue="

:: Check if input file exists
if not exist "%input_file%" (
    echo Error: Input file not found: %input_file%
    exit /b 1
)

:: Initialize variables
set "site="
set "zone="
set "pipe="
set "bran="
set "comp="
set "errorVal="

:: Create CSV header
echo SITE,ZONE,PIPE,BRAN,COMP,ERROR > "%output_file%"

:: Read and process the file line by line
for /f "usebackq delims=" %%a in ("%input_file%") do (
    set "line=%%a"
    
    :: Strip leading/trailing spaces from the line (simulate strip())
    for /f "tokens=* delims= " %%b in ("!line!") do set "stripped=%%b"
    for /f "tokens=* delims= " %%c in ("!stripped!") do set "stripped=%%c"
    
    :: Get first 4 characters of stripped line
    set "first4=!stripped:~0,4!"

    :: Check line type based on first 4 characters
    if "!first4!"=="SITE" (
        :: Extract site value (remove "SITE " and strip)
        set "site=!stripped:SITE =!"
        for /f "tokens=* delims= " %%d in ("!site!") do set "site=%%d"
        set "zone="
        set "pipe="
        set "bran="
        set "comp="
        set "errorVal="
    ) else if "!first4!"=="ZONE" (
        set "zone=!stripped:ZONE =!"
        for /f "tokens=* delims= " %%d in ("!zone!") do set "zone=%%d"
        set "pipe="
        set "bran="
        set "comp="
        set "errorVal="
    ) else if "!first4!"=="PIPE" (
        set "pipe=!stripped:PIPE =!"
        for /f "tokens=* delims= " %%d in ("!pipe!") do set "pipe=%%d"
        set "bran="
        set "comp="
        set "errorVal="
    ) else if "!first4!"=="BRAN" (
        set "bran=!stripped:BRAN =!"
        for /f "tokens=* delims= " %%d in ("!bran!") do set "bran=%%d"
        set "comp="
        set "errorVal="
    ) else (
        :: Check if first 8 characters of original line are empty after stripping
        set "first8=!line:~0,8!"
        
        :: Strip spaces from first8 for comparison
        set "first8_stripped=!first8!"
        for /f "tokens=* delims= " %%e in ("!first8_stripped!") do set "first8_stripped=%%e"
        for /f "tokens=* delims= " %%f in ("!first8_stripped!") do set "first8_stripped=%%f"
        
        if "!first8_stripped!"=="" (
            :: This is an error line
            set "errorVal=!stripped!"
        ) else (
            :: This is a comp line
            set "comp=!stripped!"
            set "errorVal="
        )
    )
    
    :: Check if we should write to CSV (when first 8 chars are empty after stripping)
    set "first8=!line:~0,8!"
    set "first8_stripped=!first8!"
    for /f "tokens=* delims= " %%g in ("!first8_stripped!") do set "first8_stripped=%%g"
    for /f "tokens=* delims= " %%h in ("!first8_stripped!") do set "first8_stripped=%%h"
    
    if "!first8_stripped!"=="" (
        :: Handle null/empty variables by ensuring they have at least an empty string
        if "!site!"=="" set "site="
        if "!zone!"=="" set "zone="
        if "!pipe!"=="" set "pipe="
        if "!bran!"=="" set "bran="
        if "!comp!"=="" set "comp="
        if "!errorVal!"=="" set "errorVal="
        
        :: Write to CSV file
        echo !site!,!zone!,!pipe!,!bran!,!comp!,!errorVal! >> "%output_file%"
    )
)

echo Conversion complete. Output saved to %output_file%
endlocal