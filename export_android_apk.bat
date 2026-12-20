@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ============================================================================
REM Export Minimal Signed Android Release APK using custom_templates\android_release.apk
REM Automatically uses the repo's open release keystore in signing\keystore.env.
REM
REM Usage:
REM   export_android_apk.bat [OUTPUT_APK]
REM
REM Optional environment overrides:
REM   GODOT_EXE    Path to Godot 4.8 console binary
REM   ANDROID_HOME Path to Android SDK (auto-detects %LOCALAPPDATA%\Android\Sdk)
REM   JAVA_HOME    Path to JDK 17+ (auto-detects C:\Program Files\Java\jdk-*)
REM ============================================================================

set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"

set "OUT_APK=%~1"
if "%OUT_APK%"=="" set "OUT_APK=%REPO_ROOT%\builds\fappy_bird_godot_release.apk"

set "KEYSTORE_ENV=%REPO_ROOT%\signing\keystore.env"
set "TEMPLATE_APK=%REPO_ROOT%\custom_templates\android_release.apk"
set "MISSING=0"

REM --- 1. Check required repository files ---
if not exist "%TEMPLATE_APK%" (
    echo [ERROR] Custom template not found: "%TEMPLATE_APK%"
    echo         Run build_minimal_godot_android.bat first to build it.
    set "MISSING=1"
)
if not exist "%KEYSTORE_ENV%" (
    echo [ERROR] Keystore config not found: "%KEYSTORE_ENV%"
    set "MISSING=1"
)

REM --- 2. Resolve & check Godot executable ---
if defined GODOT_EXE (
    if not exist "%GODOT_EXE%" (
        where "%GODOT_EXE%" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] GODOT_EXE is set but not found: "%GODOT_EXE%"
            set "MISSING=1"
        )
    )
) else if exist "%REPO_ROOT%\tools\godot\Godot_v4.8-stable_win64_console.exe" (
    set "GODOT_EXE=%REPO_ROOT%\tools\godot\Godot_v4.8-stable_win64_console.exe"
) else (
    for %%G in (godot godot4) do (
        if not defined GODOT_EXE (
            where %%G >nul 2>&1
            if not errorlevel 1 set "GODOT_EXE=%%G"
        )
    )
    if not defined GODOT_EXE (
        echo [ERROR] Godot 4.8 executable not found.
        echo         Install Godot 4.8 and add it to PATH, set GODOT_EXE,
        echo         or place Godot_v4.8-stable_win64_console.exe in tools\godot\.
        set "MISSING=1"
    )
)

REM --- 3. Resolve & check Android SDK + build-tools (apksigner) ---
if not defined ANDROID_HOME if defined ANDROID_SDK_ROOT set "ANDROID_HOME=%ANDROID_SDK_ROOT%"
if not defined ANDROID_HOME if exist "%LOCALAPPDATA%\Android\Sdk" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"

set "APKSIGNER_PATH="
if not defined ANDROID_HOME (
    echo [ERROR] Android SDK not found.
    echo         Install Android SDK build-tools and set ANDROID_HOME
    echo         ^(default location: "%LOCALAPPDATA%\Android\Sdk"^).
    set "MISSING=1"
) else if not exist "%ANDROID_HOME%" (
    echo [ERROR] ANDROID_HOME directory does not exist: "%ANDROID_HOME%"
    set "MISSING=1"
) else (
    set "ANDROID_SDK_ROOT=%ANDROID_HOME%"
    if exist "%ANDROID_HOME%\build-tools" (
        for /f "delims=" %%V in ('dir /b /ad "%ANDROID_HOME%\build-tools" 2^>nul') do (
            if exist "%ANDROID_HOME%\build-tools\%%V\apksigner.bat" (
                set "APKSIGNER_PATH=%ANDROID_HOME%\build-tools\%%V\apksigner.bat"
            )
        )
    )
    if not defined APKSIGNER_PATH (
        echo [ERROR] Android SDK build-tools ^(apksigner.bat^) not found under "%ANDROID_HOME%\build-tools".
        echo         Install Android SDK Build-Tools via Android Studio or: sdkmanager "build-tools;36.0.0"
        set "MISSING=1"
    )
)

REM --- 4. Resolve & check Java JDK 17+ (keytool) ---
if not defined JAVA_HOME (
    for %%D in ("C:\Program Files\Java\jdk-17" "C:\Program Files\Java\jdk-21") do (
        if not defined JAVA_HOME if exist "%%~D\bin\keytool.exe" set "JAVA_HOME=%%~D"
    )
)
if not defined JAVA_HOME if exist "C:\Program Files\Java" (
    for /f "delims=" %%D in ('dir /b /ad "C:\Program Files\Java\jdk-*" 2^>nul') do (
        if not defined JAVA_HOME if exist "C:\Program Files\Java\%%D\bin\keytool.exe" set "JAVA_HOME=C:\Program Files\Java\%%D"
    )
)

set "KEYTOOL_OK=0"
if defined JAVA_HOME (
    if exist "%JAVA_HOME%\bin\keytool.exe" (
        set "KEYTOOL_OK=1"
        set "PATH=%JAVA_HOME%\bin;%PATH%"
    ) else (
        echo [ERROR] JAVA_HOME is set to "%JAVA_HOME%", but bin\keytool.exe was not found there.
        set "MISSING=1"
    )
) else (
    where keytool.exe >nul 2>&1
    if not errorlevel 1 (
        set "KEYTOOL_OK=1"
    ) else (
        echo [ERROR] Java JDK 17+ ^(keytool.exe^) not found.
        echo         Install JDK 17+ and set JAVA_HOME ^(or add JDK bin to PATH^).
        set "MISSING=1"
    )
)

REM --- 5. Load & validate keystore config ---
if exist "%KEYSTORE_ENV%" (
    for /f "usebackq eol=# tokens=1,* delims==" %%K in ("%KEYSTORE_ENV%") do (
        if not "%%K"=="" set "%%K=%%L"
    )
)
if defined GODOT_ANDROID_KEYSTORE_RELEASE_PATH (
    if exist "%REPO_ROOT%\%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%" (
        for %%I in ("%REPO_ROOT%\%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%") do set "GODOT_ANDROID_KEYSTORE_RELEASE_PATH=%%~fI"
    ) else if exist "%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%" (
        for %%I in ("%GODOT_ANDROID_KEYSTORE_RELEASE_PATH%") do set "GODOT_ANDROID_KEYSTORE_RELEASE_PATH=%%~fI"
    )
    if not exist "!GODOT_ANDROID_KEYSTORE_RELEASE_PATH!" (
        echo [ERROR] Keystore file not found: "!GODOT_ANDROID_KEYSTORE_RELEASE_PATH!"
        set "MISSING=1"
    )
) else if exist "%KEYSTORE_ENV%" (
    echo [ERROR] GODOT_ANDROID_KEYSTORE_RELEASE_PATH is missing in "%KEYSTORE_ENV%".
    set "MISSING=1"
)

if not "%MISSING%"=="0" (
    echo.
    echo [ABORTED] Fix the missing prerequisites above and re-run export_android_apk.bat.
    exit /b 1
)

for %%D in ("%OUT_APK%") do (
    if not exist "%%~dpD" mkdir "%%~dpD"
)

echo Exporting signed release APK...
echo   Godot        : %GODOT_EXE%
echo   Android SDK  : %ANDROID_HOME%
if defined JAVA_HOME echo   Java JDK     : %JAVA_HOME%
echo   Template     : %TEMPLATE_APK%
echo   Keystore     : %GODOT_ANDROID_KEYSTORE_RELEASE_PATH% ^(alias: %GODOT_ANDROID_KEYSTORE_RELEASE_USER%^)
echo   Output       : %OUT_APK%

"%GODOT_EXE%" --headless --path "%REPO_ROOT%\godot_project" --export-release "Android" "%OUT_APK%"
if errorlevel 1 (
    echo [ERROR] Godot Android release export failed.
    exit /b 1
)

for %%F in ("%OUT_APK%") do set "APK_BYTES=%%~zF"
echo [DONE] Exported "%OUT_APK%" ^(%APK_BYTES% bytes^)
exit /b 0
