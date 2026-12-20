@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ============================================================================
REM Build Minimal Stripped 2D-Only Godot Android Release Template (arm64 + x86_64)
REM
REM Usage:
REM   build_minimal_godot_android.bat [GODOT_VERSION] [--keep-src]
REM
REM Examples:
REM   build_minimal_godot_android.bat
REM   build_minimal_godot_android.bat 4.8-stable
REM   build_minimal_godot_android.bat 4.9-stable --keep-src
REM
REM Output:
REM   custom_templates\android_release.apk
REM ============================================================================

set "GODOT_VERSION=4.8-stable"
set "ARCHS=arm64 x86_64"
set "KEEP_SRC=0"

for %%A in (%*) do (
    if /I "%%~A"=="--keep-src" (
        set "KEEP_SRC=1"
    ) else (
        set "GODOT_VERSION=%%~A"
    )
)

set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"

set "PROFILE_FILE=%REPO_ROOT%\build_scripts\godot_android_minimal.py"
set "OUT_DIR=%REPO_ROOT%\custom_templates"
set "DL_DIR=%REPO_ROOT%\tools\_downloads"
set "SRC_PARENT=%REPO_ROOT%\tools\godot_src"
set "SRC_DIR=%SRC_PARENT%\godot-%GODOT_VERSION%"
set "TARBALL=%DL_DIR%\godot-%GODOT_VERSION%.tar.xz"
set "DOWNLOAD_URL=https://github.com/godotengine/godot/releases/download/%GODOT_VERSION%/godot-%GODOT_VERSION%.tar.xz"
set "VENV_DIR=%REPO_ROOT%\.venv"
set "SCONS_EXE=%VENV_DIR%\Scripts\scons.exe"

if not exist "%PROFILE_FILE%" (
    echo [ERROR] Build profile not found: "%PROFILE_FILE%"
    exit /b 1
)

REM --- Resolve ANDROID_HOME ---
if not defined ANDROID_HOME (
    if exist "%LOCALAPPDATA%\Android\Sdk" (
        set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
    )
)
if not defined ANDROID_HOME (
    echo [ERROR] ANDROID_HOME is not set and "%LOCALAPPDATA%\Android\Sdk" was not found.
    exit /b 1
)
set "ANDROID_SDK_ROOT=%ANDROID_HOME%"

REM --- Resolve JAVA_HOME (JDK 17+ required by Godot 4.x Android Gradle build) ---
if not defined JAVA_HOME (
    if exist "C:\Program Files\Java\jdk-17" (
        set "JAVA_HOME=C:\Program Files\Java\jdk-17"
    ) else if exist "C:\Program Files\Java\jdk-21" (
        set "JAVA_HOME=C:\Program Files\Java\jdk-21"
    )
)
if not defined JAVA_HOME (
    echo [ERROR] JAVA_HOME is not set and JDK 17/21 was not found under "C:\Program Files\Java".
    exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%VENV_DIR%\Scripts;%PATH%"

REM --- Check required system utilities ---
for %%T in (curl.exe tar.exe) do (
    where %%T >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Required utility "%%T" not found in PATH.
        exit /b 1
    )
)
if not exist "%VENV_DIR%\Scripts\python.exe" (
    where python >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Python 3 not found in PATH ^(required to create local .venv for SCons^).
        exit /b 1
    )
)

echo ============================================================================
echo Godot Version : %GODOT_VERSION%
echo Architectures : %ARCHS%
echo Profile       : %PROFILE_FILE%
echo Output        : %OUT_DIR%\android_release.apk
echo ANDROID_HOME  : %ANDROID_HOME%
echo JAVA_HOME     : %JAVA_HOME%
echo ============================================================================

REM --- Step 1: Ensure workspace-local .venv has scons and zstandard ---
if not exist "%VENV_DIR%\Scripts\python.exe" (
    echo [1/6] Creating local Python virtual environment in "%VENV_DIR%"...
    python -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo [ERROR] Failed to create Python venv. Ensure Python 3 is installed.
        exit /b 1
    )
)
"%VENV_DIR%\Scripts\python.exe" -c "import SCons, zstandard" >nul 2>&1
if errorlevel 1 (
    echo [1/6] Installing SCons and zstandard into local .venv...
    "%VENV_DIR%\Scripts\pip.exe" install scons zstandard
    if errorlevel 1 (
        echo [ERROR] Failed to install SCons / zstandard in .venv.
        exit /b 1
    )
) else (
    echo [1/6] Using SCons from "%SCONS_EXE%"
)

REM --- Step 2: Download Godot source tarball (cached in tools\_downloads) ---
if not exist "%DL_DIR%" mkdir "%DL_DIR%"
if not exist "%TARBALL%" (
    echo [2/6] Downloading %DOWNLOAD_URL% ...
    curl.exe -fL --retry 3 -o "%TARBALL%" "%DOWNLOAD_URL%"
    if errorlevel 1 (
        if exist "%TARBALL%" del /f /q "%TARBALL%"
        echo [ERROR] Failed to download Godot source tarball for version "%GODOT_VERSION%".
        exit /b 1
    )
) else (
    echo [2/6] Using cached source tarball: "%TARBALL%"
)

REM --- Step 3: Extract Godot source ---
if not exist "%SRC_PARENT%" mkdir "%SRC_PARENT%"
if not exist "%SRC_DIR%\SConstruct" (
    echo [3/6] Extracting "%TARBALL%" into "%SRC_PARENT%"...
    tar.exe -xf "%TARBALL%" -C "%SRC_PARENT%"
    if errorlevel 1 (
        echo [ERROR] Failed to extract "%TARBALL%".
        exit /b 1
    )
) else (
    echo [3/6] Using existing extracted source: "%SRC_DIR%"
)

if not exist "%SRC_DIR%\SConstruct" (
    echo [ERROR] Expected SConstruct not found in "%SRC_DIR%".
    exit /b 1
)

REM --- Step 4: Apply minimal build profile and compile selected ABIs ---
echo [4/6] Copying minimal build profile to "%SRC_DIR%\custom.py"...
copy /y "%PROFILE_FILE%" "%SRC_DIR%\custom.py" >nul
if errorlevel 1 exit /b 1

if exist "%SRC_DIR%\platform\android\java\lib\libs\release" (
    rmdir /s /q "%SRC_DIR%\platform\android\java\lib\libs\release"
)

pushd "%SRC_DIR%"
if not exist "thirdparty\swappy-frame-pacing\arm64-v8a\libswappy_static.a" (
    echo [4/6] Installing Swappy Frame Pacing library for smooth Android rendering...
    "%VENV_DIR%\Scripts\python.exe" misc\scripts\install_swappy_android.py
    if errorlevel 1 (
        popd
        echo [ERROR] Failed to install Swappy Frame Pacing.
        exit /b 1
    )
)
for %%A in (%ARCHS%) do (
    echo.
    echo [4/6] Building Godot %GODOT_VERSION% Android template_release for arch=%%A ...
    "%SCONS_EXE%" platform=android target=template_release arch=%%A -j%NUMBER_OF_PROCESSORS%
    if errorlevel 1 (
        popd
        echo [ERROR] SCons build failed for arch=%%A
        exit /b 1
    )
)

REM --- Step 5: Package android_release.apk via Gradle ---
echo.
echo [5/6] Packaging android_release.apk via Gradle...
pushd "%SRC_DIR%\platform\android\java"
call gradlew.bat generateGodotTemplates --no-daemon
set "GRADLE_ERR=!ERRORLEVEL!"
popd
popd

if not "%GRADLE_ERR%"=="0" (
    echo [ERROR] Gradle template packaging failed with exit code %GRADLE_ERR%.
    exit /b %GRADLE_ERR%
)

set "BUILT_APK=%SRC_DIR%\bin\android_release.apk"
if not exist "%BUILT_APK%" (
    echo [ERROR] Expected output template not found: "%BUILT_APK%"
    exit /b 1
)

REM --- Step 6: Copy finished template into repo and clean up temporary source ---
echo.
echo [6/6] Copying finished template to "%OUT_DIR%\android_release.apk"...
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
copy /y "%BUILT_APK%" "%OUT_DIR%\android_release.apk" >nul
if errorlevel 1 exit /b 1

for %%F in ("%OUT_DIR%\android_release.apk") do set "APK_BYTES=%%~zF"
(
    echo Godot Version: %GODOT_VERSION%
    echo Architectures: %ARCHS%
    echo Profile: build_scripts/godot_android_minimal.py
    echo Template Size: %APK_BYTES% bytes
) > "%OUT_DIR%\BUILD_INFO.txt"

echo Built: "%OUT_DIR%\android_release.apk" (%APK_BYTES% bytes)

if "%KEEP_SRC%"=="0" (
    echo Cleaning up temporary source directory "%SRC_DIR%"...
    rmdir /s /q "%SRC_DIR%"
) else (
    echo Keeping source directory "%SRC_DIR%" [--keep-src specified].
)

echo.
echo [DONE] Custom stripped Godot %GODOT_VERSION% Android release template is ready!
exit /b 0
