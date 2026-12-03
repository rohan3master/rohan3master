@rem CP949 + CRLF. 단독 배포 파일 - PowerShell 5.1 기본 기능 사용.
@chcp 949 >nul
@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "RH3_SETUP_SELF=%~f0"
set "RH3_SETUP_MODE=%~1"
set "RH3_TOOL_ENTRY="
if /I "%~1"=="/tools" goto :rh3_optional_tools
if /I "%~1"=="/toolcheck" goto :rh3_optional_tools
if /I "%~1"=="/imagetest" goto :rh3_optional_tools
if /I "%~1"=="/policy" goto :rh3_optional_tools
if /I "%~1"=="/skill" goto :rh3_optional_tools
if /I "%~1"=="/docs" goto :rh3_optional_tools
if not "%~2"=="" (
    echo [오류] 공통 마스터 설정에는 하나의 실행 옵션만 사용하세요.
    exit /b 1
)
title 로한3 공통 마스터 설정 v7.2
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $s=[IO.File]::ReadAllText($env:RH3_SETUP_SELF,[Text.Encoding]::GetEncoding(949)); $m=[regex]::Match($s,'(?ms)^ROHAN3-MASTER-SETUP-BEGIN\r?\n(.*?)^ROHAN3-MASTER-SETUP-END\s*$'); if(-not $m.Success){throw '설정 본문 누락'}; & ([scriptblock]::Create($m.Groups[1].Value)) } catch { Write-Host $_.Exception.Message; exit 1 }"
set "RH3_SETUP_EXIT=%ERRORLEVEL%"
if "%RH3_SETUP_EXIT%"=="20" goto :rh3_optional_tools
if not defined RH3_SETUP_MODE if not "%RH3_SETUP_EXIT%"=="0" pause
if not defined RH3_SETUP_MODE if "%RH3_SETUP_EXIT%"=="0" echo 이 창은 30초 후 자동으로 닫힙니다.
if not defined RH3_SETUP_MODE if "%RH3_SETUP_EXIT%"=="0" timeout /t 30 >nul 2>nul
exit /b %RH3_SETUP_EXIT%

:rh3_optional_tools
set "RH3_TOOL_ENTRY=1"
rem 아래는 기존 이미지·문서 제작 도구의 선택 실행 경로다.
rem 마스터 연결은 /master, 파일 점검은 /check로 별도 실행한다.
set "SCRIPT_VERSION=7.2"
set "SELF_PATH=%~f0"
set "PROJECT_DIR=%~dp0"
if "%PROJECT_DIR:~-1%"=="\" set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
set "SAFE_ROOT=%LOCALAPPDATA%\Rohan3CodexSetup"
set "SAFE_WORK=%SAFE_ROOT%\work"
set "CODEX_PREFIX=%LOCALAPPDATA%\Programs\OpenAI-Codex-CLI"
set "SNAPSHOT_BEFORE=%SAFE_WORK%\project-before.sha256"
set "SNAPSHOT_AFTER=%SAFE_WORK%\project-after.sha256"

set "CODEX_APP_DIR=%LOCALAPPDATA%\OpenAI\Codex\bin"
set "CHATGPT_APPX=OpenAI.Codex"
set "CHATGPT_STORE_ID=9PLM9XGG6VKS"

if defined CODEX_HOME (set "CODEX_STATE=%CODEX_HOME%") else (set "CODEX_STATE=%USERPROFILE%\.codex")
set "IMAGEGEN_SKILL=%CODEX_STATE%\skills\.system\imagegen\SKILL.md"

set "POLICY_CODEX=%CODEX_STATE%\AGENTS.md"
set "POLICY_CLAUDE=%USERPROFILE%\.claude\CLAUDE.md"
set "POLICY_GEMINI=%USERPROFILE%\.gemini\GEMINI.md"

set "SKILL_NAME=rohan3-image-policy"
set "CLAUDE_SKILL_FILE=%USERPROFILE%\.claude\skills\rohan3-image-policy\SKILL.md"
set "CODEX_SKILL_FILE=%CODEX_STATE%\skills\rohan3-image-policy\SKILL.md"
set "SKILL_STAGE=%SAFE_ROOT%\cowork-skill"
set "SKILL_ZIP=%SAFE_ROOT%\cowork-skill\rohan3-image-policy.zip"

set "DOCTEST_PY=%SAFE_WORK%\doctest.py"
set "DOCTEST_PPTX=%SAFE_WORK%\doctest.pptx"
set "DOCTEST_PNG=%SAFE_WORK%\doctest.png"
set "PROGRAMFILES_DIR=%ProgramFiles%"
set "PROGRAMFILES_X86=%ProgramFiles(x86)%"

set "CHECK_ONLY="
set "SELF_TEST="
set "IMAGE_TEST="
set "POLICY_ONLY="
set "NO_SNAPSHOT="
set "SKILL_ONLY="
set "DOCS_ONLY="
set "NO_DOCS="
set "INVALID_ARGUMENT="
set "ARGS_SEEN="

call :parse_args %*
if defined INVALID_ARGUMENT goto :argument_error

set "FULL_SETUP_AUTO="
if not defined ARGS_SEEN set "FULL_SETUP_AUTO=1"
if /I "%~1"=="/tools" set "FULL_SETUP_AUTO=1"
if defined SELF_TEST if /I "%ROHAN3_SELFTEST_AUTO_YES%"=="1" set "FULL_SETUP_AUTO=1"

rem  더블클릭으로 실행되면 CMDCMDLINE 에 /c 가 들어간다.
set "DBLCLICK="
echo("%CMDCMDLINE%" | find /i "/c" >nul 2>&1
if not errorlevel 1 set "DBLCLICK=1"
rem  옵션을 직접 넘겼다면 스크립트에서 부른 것이므로 창을 붙잡지 않는다.
if defined ARGS_SEEN set "DBLCLICK="
set "MENU_EXIT="

set "DOC_MISSING=0"
set "SAC_STATE=none"
set "SAC_RETRY=0"
set "CODEX_CMD="
set "CODEX_VERSION="
set "CODEX_APP="
set "CODEX_APP_VERSION="
set "CODEX_BIN="
set "NPM_CMD="
set "NPM_VERSION="
set "SNAPSHOT_READY="
set "SNAPSHOT_SKIPPED="
set "IMAGEGEN_OK="
set "APPX_OK="
set "IMAGE_ENGINE_OK="
set "LOGIN_OK="
set "LOGIN_NEEDED="
set "LOGIN_RETRY_COUNT=0"
set "SMOKE_OK="
set "NODE_OK="
set "CLAUDE_CLI="
set "CLAUDE_CLI_VERSION="
set "SKILL_OK="
set "PY_CMD="
set "PY_VERSION="
set "PYLIB_OK="
set "SOFFICE="
set "FONT_LIST="
set "DOCTOOLS_OK="
set "DOC_RENDER_OK="
set "FINAL_EXIT=0"

call :show_header
if not defined RH3_TOOL_ENTRY if defined DBLCLICK if not defined ARGS_SEEN call :mode_menu
if defined MENU_EXIT goto :menu_bye
call :show_intro

echo.
echo [1/12] 프로젝트 폴더와 참고 지침을 읽기 전용으로 확인합니다.
echo        프로젝트: "%PROJECT_DIR%"
call :check_required_file "AGENTS.md" "AI 공통 진입 지침"
rem 일반 팀 배포에는 관리자 작성규범을 요구하지 않는다.
call :check_required_file "로한3_프로젝트_마스터_지침.md" "프로젝트 마스터 지침 L2"
call :check_required_file "기획서 비주얼 작업 지침.md" "기획서 비주얼 작업 지침"
if "%DOC_MISSING%"=="0" (
    echo [완료] 참고 지침 파일을 확인했습니다. 공통 마스터 연결 점검은 /check 입니다.
) else (
    echo [안내] 참고 지침 파일 %DOC_MISSING%개가 이 폴더에 없습니다.
    echo        설치와 이미지 설정에는 영향이 없으므로 그대로 진행합니다.
)

echo.
echo [2/12] 설치·작업 경로가 프로젝트 폴더와 겹치지 않는지 검사합니다.
call :guard_safe_paths
if errorlevel 1 goto :fatal_end
echo [완료] 안전 작업 경로: "%SAFE_WORK%"
call :prepare_safe_workspace
if errorlevel 1 goto :fatal_end

echo.
echo [3/12] 스마트 앱 컨트롤 상태를 확인합니다.
call :check_smart_app_control
if errorlevel 1 goto :user_cancel

echo.
echo [4/12] 프로젝트 폴더 보호 기준값을 만듭니다.
if defined POLICY_ONLY set "NO_SNAPSHOT=1"
if defined IMAGE_TEST set "NO_SNAPSHOT=1"
if defined SKILL_ONLY set "NO_SNAPSHOT=1"
if defined DOCS_ONLY set "NO_SNAPSHOT=1"
if defined CHECK_ONLY set "NO_SNAPSHOT=1"
call :capture_project_snapshot

echo.
echo [5/12] 현재 PC의 Codex 실행 파일과 Node.js 를 확인합니다.
call :refresh_path
call :find_codex
call :find_codex_app
call :find_npm
call :find_claude_cli
call :detect_appx
call :report_codex_binaries
call :check_imagegen

if defined POLICY_ONLY goto :policy_only_entry
if defined SKILL_ONLY goto :skill_only_entry
if defined DOCS_ONLY goto :docs_only_entry
if defined IMAGE_TEST goto :image_test_entry
if defined CHECK_ONLY goto :check_report

call :ensure_node

echo.
echo [6/12] 이미지 생성 엔진(gpt-image-2)을 확보합니다.
call :ensure_image_engine
if errorlevel 1 (
    echo.
    echo [실패] 이미지 생성 엔진을 준비하지 못했습니다. 위 안내를 먼저 처리하세요.
    goto :fatal_end
)

echo.
echo [7/12] 터미널용 Codex CLI 와 Claude Code CLI 를 확인합니다. 선택 항목입니다.
call :ensure_terminal_cli
call :ensure_claude_cli

echo.
echo [8/12] ChatGPT 로그인 상태를 확인합니다.
call :login_status_safely >nul 2>&1
if not errorlevel 1 (
    echo [완료] 이미 로그인되어 있습니다.
    set "LOGIN_OK=1"
    goto :policy_step
)
echo 아직 Codex 로그인이 필요합니다.
echo 로그인 정보는 사용자의 Codex 저장소에만 보관되고 프로젝트에 저장되지 않습니다.
call :login_menu
if errorlevel 2 goto :auth_skipped
if errorlevel 1 goto :fatal_end
set "LOGIN_OK=1"

:policy_step
echo.
echo [9/12] AI 도구의 기본 이미지 생성 정책을 적용합니다.
echo        대상 파일
echo          Codex       : "%POLICY_CODEX%"
echo          Claude Code : "%POLICY_CLAUDE%"
echo          Gemini CLI  : "%POLICY_GEMINI%"
echo        기존 내용은 지우지 않고 정책 블록만 갱신하며 백업본을 남깁니다.
if defined FULL_SETUP_AUTO (
    echo [자동 승인] 이미지 생성 기본 모델을 gpt-image-2 로 고정합니다.
) else (
    choice /C YN /N /M "이미지 생성 기본 모델을 gpt-image-2 로 고정할까요? [Y=적용 / N=건너뛰기]: "
    if errorlevel 2 goto :policy_skipped
)
call :apply_default_policy
if errorlevel 1 goto :fatal_end
goto :skill_step

:policy_skipped
echo [건너뜀] 이미지 정책 파일을 변경하지 않았습니다.
echo          나중에 /policy 옵션으로 언제든 적용할 수 있습니다.

:skill_step
echo.
echo [10/12] Claude 가 읽는 스킬로 같은 규칙을 한 번 더 심습니다.
echo        지침 파일만으로는 Claude 채팅과 Cowork 에 적용되지 않습니다.
call :install_skill_files

:doc_step
echo.
echo [11/12] 문서 작성 도구를 확인합니다. Word / PowerPoint / Excel 산출물용입니다.
if defined NO_DOCS (
    echo        [건너뜀] /nodocs 가 켜져 있어 문서 도구를 건드리지 않습니다.
) else (
    call :ensure_doc_toolchain
)

:final_smoke
echo.
echo [12/12] 실제로 이미지를 한 장 생성해 최종 확인합니다.
call :run_smoke_test
if not defined NO_DOCS call :run_doc_smoke_test
goto :setup_complete

:setup_complete
echo.
echo ============================================================================
if defined SMOKE_OK (
    echo   설정 완료. gpt-image-2 이미지 생성까지 실제로 확인했습니다.
) else (
    echo   설정은 진행했지만 이미지 생성 확인에 실패했습니다.
)
echo ============================================================================
call :final_summary
echo.
echo - 프로젝트 지침 파일은 변경하지 않았습니다.
echo - Codex 설치·상태 폴더는 프로젝트 밖에 있습니다.
echo - Claude Code 나 Cowork 가 실행 중이었다면 완전히 종료한 뒤 다시 실행하세요.
echo - 터미널에서 쓰려면 명령 프롬프트를 열고 다음을 입력하세요.
echo.
echo   cd /d "%PROJECT_DIR%"
echo   codex
echo.
if exist "%SKILL_ZIP%" (
    echo - Claude 채팅과 Cowork 에도 같은 규칙을 적용하려면 아래 zip 을
    echo   claude.ai - Customize - Skills 에 올리세요.
    echo.
    echo   "%SKILL_ZIP%"
    echo.
)
call :print_image_policy
if not defined SMOKE_OK set "FINAL_EXIT=1"
goto :normal_end

:user_cancel
echo.
echo 사용자가 진행을 취소했습니다. 프로젝트 파일은 바뀌지 않았습니다.
set "FINAL_EXIT=1"
goto :normal_end

:auth_skipped
echo.
echo [주의] 로그인을 건너뛰었습니다. 설치는 유지되지만 로그인 전에는 쓸 수 없습니다.
set "FINAL_EXIT=1"
goto :normal_end

:argument_error
call :show_header
echo.
echo [오류] 지원하지 않는 실행 옵션입니다.
echo        기본 실행, /check, /imagetest, /policy, /skill, /docs,
echo        /nodocs, /nosnap, /selftest 만 쓸 수 있습니다.
set "FINAL_EXIT=1"
if defined DBLCLICK goto :hold_window
exit /b 1

:check_report
echo.
echo [점검 결과]
if not defined CODEX_BIN set "FINAL_EXIT=1"
if not defined IMAGEGEN_OK set "FINAL_EXIT=1"
if defined CODEX_BIN (
    call :login_status_safely >nul 2>&1
    if errorlevel 1 (
        echo [필요] ChatGPT 로그인이 필요합니다.
        set "FINAL_EXIT=1"
        set "LOGIN_NEEDED=1"
    ) else (
        echo [정상] ChatGPT 로그인 상태를 확인했습니다.
    )
)
call :report_policy_state
call :check_skill_state
call :check_doc_state
echo.
if "%FINAL_EXIT%"=="0" (
    echo 최종 결과: 이미지 생성 gpt-image-2 를 쓸 수 있는 상태입니다.
    echo            실제 생성까지 확인하려면 /imagetest 로 실행하세요.
) else (
    echo 최종 결과: 아래 항목을 더 확인해야 합니다.
    call :missing_hint
)
goto :end_no_pause

:missing_hint
if not defined APPX_OK echo   - ChatGPT 데스크톱 앱 설치 필요 (Microsoft Store)
if defined APPX_OK if not defined CODEX_APP echo   - ChatGPT 앱을 한 번 실행해야 codex 실행 파일이 풀립니다
if not defined IMAGEGEN_OK echo   - imagegen 스킬 없음. ChatGPT 앱 실행 후 다시 확인하세요
if not defined CODEX_BIN echo   - 실행 가능한 codex 를 찾지 못했습니다
if defined LOGIN_NEEDED echo   - ChatGPT 로그인이 필요합니다. 메뉴 [1] 전체 설정 실행 으로 로그인하세요
rem 보안 설정은 변경하거나 해제하지 않는다.
if not exist "%CLAUDE_SKILL_FILE%" echo   - Claude 스킬 미설치. /skill 또는 메뉴 [5] 로 설치하세요
exit /b 0

rem ============================================================================
rem  /policy 전용 진입점
rem ============================================================================
:policy_only_entry
echo.
echo [정책] AI 도구의 기본 이미지 생성 정책만 적용합니다.
call :apply_default_policy
if errorlevel 1 goto :fatal_end
goto :normal_end

rem ============================================================================
rem  /skill 전용 진입점
rem ============================================================================
:skill_only_entry
echo.
echo [스킬] Claude 가 읽는 스킬 파일만 설치합니다.
call :install_skill_files
if errorlevel 1 goto :fatal_end
if exist "%SKILL_ZIP%" start "" "%SKILL_STAGE%"
goto :normal_end

rem ============================================================================
rem  /docs 전용 진입점
rem ============================================================================
:docs_only_entry
echo.
echo [문서] 문서 작성 도구만 확인하고 설치합니다.
call :ensure_node
call :ensure_doc_toolchain
call :run_doc_smoke_test
goto :normal_end

rem ============================================================================
rem  /imagetest 전용 진입점
rem ============================================================================
:image_test_entry
echo.
echo [실연기] Codex 의 gpt-image-2 이미지 생성을 실제로 시험합니다.
if not defined CODEX_BIN (
    echo [실패] 실행 가능한 Codex 가 없습니다. 먼저 기본 실행으로 설치하세요.
    goto :fatal_end
)
call :login_status_safely >nul 2>&1
if errorlevel 1 (
    echo [실패] ChatGPT 로그인이 필요합니다. 먼저 기본 실행으로 로그인하세요.
    goto :fatal_end
)
call :run_smoke_test
if not defined SMOKE_OK goto :fatal_end
goto :normal_end

rem ============================================================================
rem  이미지 생성 엔진 확보 - v5.0 신규
rem  내장 image_gen 을 가진 codex.exe 는 Microsoft Store 의 ChatGPT 앱
rem  (MSIX 패키지 이름 OpenAI.Codex)이 설치되고 한 번 실행될 때 풀린다.
rem ============================================================================
:ensure_image_engine
call :detect_appx
if defined CODEX_APP if defined IMAGEGEN_OK (
    echo [완료] 이미지 엔진이 이미 준비되어 있습니다.
    set "IMAGE_ENGINE_OK=1"
    exit /b 0
)
if not defined APPX_OK (
    echo [필요] ChatGPT 데스크톱 앱이 설치되어 있지 않습니다.
    echo        내장 이미지 생성 도구를 가진 codex 실행 파일은 이 앱이 제공합니다.
    if defined FULL_SETUP_AUTO (
        echo [자동 승인] Microsoft Store 에서 ChatGPT 앱 설치를 시도합니다.
    ) else (
        choice /C YN /N /M "ChatGPT 데스크톱 앱을 설치할까요? [Y=설치 / N=중단]: "
        if errorlevel 2 exit /b 1
    )
    call :install_chatgpt_app
    call :detect_appx
)
if not defined APPX_OK (
    echo.
    echo [수동 조치 필요] Microsoft Store 에서 ChatGPT 앱을 직접 설치해 주세요.
    echo        스토어 페이지를 엽니다. 설치가 끝나면 이 도우미를 다시 실행하세요.
    start "" "ms-windows-store://pdp/?ProductId=%CHATGPT_STORE_ID%"
    exit /b 1
)
echo [정상] ChatGPT 데스크톱 앱이 설치되어 있습니다.
call :find_codex_app
if not defined CODEX_APP (
    echo [안내] 앱은 있지만 codex 실행 파일이 아직 풀리지 않았습니다.
    echo        앱을 한 번 실행하면 풀립니다. 지금 실행합니다.
    call :launch_chatgpt_app
    call :wait_for_codex_app
    call :find_codex_app
)
if not defined CODEX_APP (
    echo.
    echo [수동 조치 필요] ChatGPT 앱을 직접 한 번 실행한 뒤 로그인하고,
    echo        이 도우미를 다시 실행해 주세요.
    echo        기대 경로: "%CODEX_APP_DIR%\<하위폴더>\codex.exe"
    exit /b 1
)
echo [완료] 이미지용 codex 실행 파일: "%CODEX_APP%"
call :check_imagegen
if not defined IMAGEGEN_OK (
    echo [안내] imagegen 스킬이 아직 없습니다. codex 를 한 번 구동해 설치를 유도합니다.
    call :warm_up_codex
    call :check_imagegen
)
if not defined IMAGEGEN_OK (
    echo [주의] imagegen 스킬을 확인하지 못했습니다. 생성 시험에서 다시 판단합니다.
)
set "IMAGE_ENGINE_OK=1"
exit /b 0

:detect_appx
set "APPX_OK="
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $p=Get-AppxPackage -Name $env:CHATGPT_APPX; if($p){exit 0}else{exit 1}" >nul 2>&1
if not errorlevel 1 set "APPX_OK=1"
exit /b 0

:install_chatgpt_app
where.exe winget.exe >nul 2>&1
if errorlevel 1 (
    echo [안내] winget 을 찾지 못했습니다. 스토어 페이지를 엽니다.
    start "" "ms-windows-store://pdp/?ProductId=%CHATGPT_STORE_ID%"
    exit /b 0
)
echo        winget 으로 설치합니다. 몇 분 걸릴 수 있습니다.
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 0
winget.exe install --id %CHATGPT_STORE_ID% --source msstore --accept-package-agreements --accept-source-agreements
popd >nul 2>&1
exit /b 0

:launch_chatgpt_app
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $p=Get-AppxPackage -Name $env:CHATGPT_APPX; if(-not $p){exit 1}; $m=Get-AppxPackageManifest $p; $a=@($m.Package.Applications.Application); if(-not $a){exit 1}; Start-Process ('shell:AppsFolder\' + $p.PackageFamilyName + '!' + $a[0].Id); exit 0" >nul 2>&1
exit /b 0

:wait_for_codex_app
echo        앱이 준비될 때까지 최대 3분 기다립니다.
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $d=$env:CODEX_APP_DIR; for($i=0;$i -lt 90;$i++){ if(Test-Path -LiteralPath $d){ $f=@(Get-ChildItem -LiteralPath $d -Recurse -Filter 'codex.exe' -ErrorAction SilentlyContinue); if($f.Count -gt 0){ Write-Host '        준비됨'; exit 0 } }; Start-Sleep -Seconds 2 }; exit 1"
exit /b 0

:warm_up_codex
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 0
call "%CODEX_BIN%" --version >nul 2>&1
call "%CODEX_BIN%" exec --help >nul 2>&1
popd >nul 2>&1
call :reset_console_cp
exit /b 0

rem ============================================================================
rem  터미널용 npm 판 Codex CLI - 선택 항목. 실패해도 전체를 막지 않는다.
rem ============================================================================
:ensure_terminal_cli
if defined CODEX_CMD (
    echo [정상] 터미널용 Codex CLI 가 이미 있습니다: %CODEX_VERSION%
    exit /b 0
)
if not defined NPM_CMD (
    echo [건너뜀] Node.js/npm 이 없어 터미널용 CLI 설치를 생략합니다.
    echo          이미지 생성에는 필요하지 않습니다.
    echo          터미널에서 codex 명령을 쓰고 싶으면 Node.js LTS 를 설치한 뒤
    echo          이 도우미를 다시 실행하세요. https://nodejs.org/en/download
    exit /b 0
)
if defined FULL_SETUP_AUTO (
    echo [자동 승인] 터미널용 Codex CLI 를 설치합니다.
) else (
    choice /C YN /N /M "터미널용 Codex CLI 를 설치할까요? [Y=설치 / N=건너뛰기]: "
    if errorlevel 2 exit /b 0
)
call :install_codex_safely
if errorlevel 1 (
    echo [건너뜀] 터미널용 CLI 설치에 실패했지만 이미지 생성에는 영향이 없습니다.
    exit /b 0
)
call :refresh_path
call :find_codex
call :find_codex_app
if defined CODEX_CMD echo [완료] 터미널용 Codex CLI: %CODEX_VERSION%
exit /b 0

rem ============================================================================
rem  실제 이미지 한 장 생성
rem ============================================================================
:run_smoke_test
set "SMOKE_OK="
if not defined CODEX_BIN (
    echo [실패] 실행 가능한 Codex 가 없습니다.
    exit /b 1
)
call :prepare_safe_workspace
if errorlevel 1 exit /b 1
if exist "%SAFE_WORK%\smoke.png" del "%SAFE_WORK%\smoke.png" >nul 2>&1
set "EXEC_FLAGS="
call "%CODEX_BIN%" exec --help >"%SAFE_WORK%\exechelp.txt" 2>&1
findstr /C:"--sandbox" "%SAFE_WORK%\exechelp.txt" >nul 2>&1
if not errorlevel 1 set "EXEC_FLAGS=--sandbox workspace-write"
if not defined EXEC_FLAGS (
    findstr /C:"--full-auto" "%SAFE_WORK%\exechelp.txt" >nul 2>&1
    if not errorlevel 1 set "EXEC_FLAGS=--full-auto"
)
findstr /C:"--skip-git-repo-check" "%SAFE_WORK%\exechelp.txt" >nul 2>&1
if not errorlevel 1 set "EXEC_FLAGS=%EXEC_FLAGS% --skip-git-repo-check"
echo        사용 실행 파일: "%CODEX_BIN%"
echo        사용 exec 플래그: %EXEC_FLAGS%
echo        생성에 1~3분 걸릴 수 있습니다. 창을 닫지 말고 기다려 주세요.
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
call "%CODEX_BIN%" exec %EXEC_FLAGS% "$imagegen Create exactly one simple flat blue circle icon centered on a plain solid white background using the built-in image generation tool. Do not resize or re-encode the generated file, because resizing removes the C2PA provenance signature. Copy the original generated file into the current working directory as smoke.png and print FINAL_IMAGE= followed by its absolute path on the last line."
set "IMAGE_RESULT=%ERRORLEVEL%"
popd >nul 2>&1
call :reset_console_cp
if not exist "%SAFE_WORK%\smoke.png" (
    echo.
    echo [실패] 이미지가 생성되지 않았습니다. 종료 코드 %IMAGE_RESULT%
    echo        확인 순서
    echo          1. ChatGPT 데스크톱 앱을 한 번 실행하고 로그인했는지
    echo          2. 사용 실행 파일이 "%CODEX_APP_DIR%" 아래인지
    echo          3. ChatGPT 구독 상태와 네트워크
    exit /b 1
)
echo.
echo [완료] 이미지 생성 성공: "%SAFE_WORK%\smoke.png"
set "C2PA_TARGET=%SAFE_WORK%\smoke.png"
call :verify_c2pa_model
if errorlevel 1 (
    echo [주의] C2PA 서명에서 모델을 확인하지 못했습니다. 파일은 생성됐습니다.
)
set "SMOKE_OK=1"
exit /b 0

:verify_c2pa_model
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $b=[IO.File]::ReadAllBytes($env:C2PA_TARGET); $n=[Math]::Min($b.Length,300000); $a=[Text.Encoding]::ASCII.GetString($b,0,$n); $m=[regex]::Match($a,'dname(.)gpt-image.{0,2}version.(\d\.\d)'); if($m.Success){$v=$m.Groups[2].Value; Write-Output ('[검증] 이미지 모델 = gpt-image-' + $v.Split('.')[0]); Write-Output ('       C2PA softwareAgent  name=gpt-image  version=' + $v); exit 0}; if($a -match 'gpt-image'){Write-Output '[검증] C2PA 매니페스트에 gpt-image 가 있습니다'; exit 0}; exit 1" 2>nul
exit /b %ERRORLEVEL%

:final_summary
echo.
echo [상태 요약]
if defined APPX_OK (echo   ChatGPT 데스크톱 앱   : 설치됨) else (echo   ChatGPT 데스크톱 앱   : 없음)
if defined CODEX_APP (echo   이미지용 codex 실행  : 있음) else (echo   이미지용 codex 실행  : 없음)
if defined IMAGEGEN_OK (echo   imagegen 스킬        : 있음) else (echo   imagegen 스킬        : 없음)
if defined CODEX_CMD (echo   터미널용 Codex CLI   : 있음) else (echo   터미널용 Codex CLI   : 없음 - 선택 항목)
if defined LOGIN_OK (echo   ChatGPT 로그인       : 완료) else (echo   ChatGPT 로그인       : 미확인)
if "%SAC_STATE%"=="1" (echo   스마트 앱 컨트롤     : 켬 - 차단 위험) else (echo   스마트 앱 컨트롤     : 문제 없음)
if defined SMOKE_OK (echo   실제 이미지 생성     : 성공) else (echo   실제 이미지 생성     : 실패)
if defined CLAUDE_CLI (echo   Claude Code CLI      : 있음) else (echo   Claude Code CLI      : 없음 - 선택 항목)
if defined SKILL_OK (echo   Claude 스킬          : 설치됨) else (echo   Claude 스킬          : 미설치)
if defined SOFFICE (echo   LibreOffice          : 있음) else (echo   LibreOffice          : 없음)
if defined PYLIB_OK (echo   문서 라이브러리      : 있음) else (echo   문서 라이브러리      : 없음)
if defined DOC_RENDER_OK (echo   문서 렌더 확인       : 성공) else (echo   문서 렌더 확인       : 미확인)
if not defined SMOKE_OK call :missing_hint
exit /b 0

rem ============================================================================
rem  기본 이미지 생성 정책을 3개 AI 도구의 홈 지침 파일에 심는다.
rem  기존 내용 보존 + 마커 블록만 갱신 + 백업 생성.
rem  정책 본문은 이 파일 맨 아래 POLICY 구간에서 읽는다.
rem ============================================================================
:apply_default_policy
findstr /B /C:"ROHAN3-POLICY-BEGIN" "%SELF_PATH%" >nul 2>&1
if errorlevel 1 (
    echo [실패] 이 파일 안에서 정책 본문 구간을 찾지 못했습니다.
    echo        파일이 손상됐을 수 있습니다. 원본을 다시 받으세요.
    exit /b 1
)
set "POLICY_APPLY_FAILED="
call :write_policy_file "%POLICY_CODEX%" "Codex"
if errorlevel 1 set "POLICY_APPLY_FAILED=1"
call :write_policy_file "%POLICY_CLAUDE%" "Claude Code"
if errorlevel 1 set "POLICY_APPLY_FAILED=1"
call :write_policy_file "%POLICY_GEMINI%" "Gemini CLI"
if errorlevel 1 set "POLICY_APPLY_FAILED=1"
if defined POLICY_APPLY_FAILED (
    echo.
    echo [실패] 정책 파일 일부를 적용하지 못했습니다. 위 경로와 권한을 확인하세요.
    exit /b 1
)
echo.
echo [안내] Claude 의 채팅과 Cowork 는 서버측 계정 설정이라 이 파일들로 바뀌지 않습니다.
echo        그쪽은 계정 스킬 rohan3-image-policy 를 저장해야 적용됩니다.
echo [안내] 정책 문구를 바꾸려면 이 파일 맨 아래 POLICY 구간을 고친 뒤
echo        /policy 옵션으로 다시 실행하세요.
exit /b 0

:write_policy_file
set "POLICY_TARGET=%~1"
set "POLICY_LABEL=%~2"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try{$enc=[Text.Encoding]::GetEncoding(949)}catch{$enc=[Text.Encoding]::Default}; $all=[IO.File]::ReadAllLines($env:SELF_PATH,$enc); $b=-1; $e=-1; for($i=0;$i -lt $all.Count;$i++){ $ln=$all[$i].Trim(); if($ln -eq 'ROHAN3-POLICY-BEGIN'){$b=$i+1} elseif($ln -eq 'ROHAN3-POLICY-END'){$e=$i-1} }; if($b -lt 0 -or $e -lt $b){exit 2}; $nl=[Environment]::NewLine; $body=(($all[$b..$e]) -join $nl).Trim(); $bm='## BEGIN ROHAN3-IMAGE-POLICY'; $em='## END ROHAN3-IMAGE-POLICY'; $block=$bm+$nl+$body+$nl+$em; $t=$env:POLICY_TARGET; $dir=Split-Path -Parent $t; if(-not (Test-Path -LiteralPath $dir)){ New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if(Test-Path -LiteralPath $t){ $cur=Get-Content -LiteralPath $t -Raw -Encoding UTF8; if($null -eq $cur){$cur=''}; Copy-Item -LiteralPath $t -Destination ($t+'.bak-'+(Get-Date -Format 'yyyyMMdd-HHmmss')) -Force; $i1=$cur.IndexOf($bm); $i2=$cur.IndexOf($em); if($i1 -ge 0 -and $i2 -gt $i1){ $new=$cur.Substring(0,$i1)+$block+$cur.Substring($i2+$em.Length) } else { $new=$cur.TrimEnd()+$nl+$nl+$block+$nl } } else { $new=$block+$nl }; Set-Content -LiteralPath $t -Value $new -Encoding UTF8; exit 0" >nul 2>&1
if errorlevel 1 (
    echo [실패] %POLICY_LABEL% 정책 파일을 갱신하지 못했습니다.
    echo        "%POLICY_TARGET%"
    exit /b 1
)
echo [완료] %POLICY_LABEL% 정책 적용: "%POLICY_TARGET%"
exit /b 0

:report_policy_state
call :check_one_policy "%POLICY_CODEX%" "Codex"
call :check_one_policy "%POLICY_CLAUDE%" "Claude Code"
call :check_one_policy "%POLICY_GEMINI%" "Gemini CLI"
exit /b 0

:check_one_policy
if not exist "%~1" (
    echo [미적용] %~2 정책 파일 없음: "%~1"
    exit /b 0
)
findstr /C:"BEGIN ROHAN3-IMAGE-POLICY" "%~1" >nul 2>&1
if errorlevel 1 (
    echo [미적용] %~2 정책 블록 없음: "%~1"
) else (
    echo [적용됨] %~2 이미지 정책: "%~1"
)
exit /b 0

:print_image_policy
echo ----------------------------------------------------------------------------
echo [로한3 이미지 생성 정책]
echo   모든 이미지 생성은 gpt-image-2 로만 수행합니다.
echo   Codex 는 내장 imagegen 스킬을 쓰고, 다른 도구는 사전 점검 후 codex exec 를 호출합니다.
echo   Claude 내장 이미지 도구나 OPENAI_API_KEY 방식은 쓰지 않습니다.
echo   근거: Codex 내장 image_gen 산출물의 C2PA 서명이 gpt-image 2.0 으로 확인됨.
echo   주의: 생성물을 리사이즈하면 C2PA 서명이 제거되므로 원본을 함께 보존하세요.
echo   점검: 이 파일을 /imagetest 로 실행하면 실제 생성까지 확인합니다.
echo ----------------------------------------------------------------------------
exit /b 0

rem ============================================================================
rem  Node.js 확보 - v6.0 신규
rem  이미지 생성에는 필요 없지만 Claude Code CLI 와 문서 라이브러리가 쓴다.
rem ============================================================================
:ensure_node
if defined NPM_CMD (
    set "NODE_OK=1"
    exit /b 0
)
echo.
echo [없음] Node.js / npm 이 없습니다.
echo        이미지 생성에는 필요 없지만 Claude Code CLI 와 문서 생성용
echo        라이브러리(pptxgenjs, docx)가 Node.js 를 씁니다.
where.exe winget.exe >nul 2>&1
if errorlevel 1 (
    echo [수동] winget 이 없어 자동 설치할 수 없습니다.
    echo        https://nodejs.org/en/download 에서 LTS 를 설치한 뒤 다시 실행하세요.
    exit /b 1
)
if defined FULL_SETUP_AUTO (
    echo [자동 승인] winget 으로 Node.js LTS 를 설치합니다. 몇 분 걸릴 수 있습니다.
) else (
    choice /C YN /N /M "Node.js LTS 를 지금 설치할까요? [Y=설치 / N=건너뛰기]: "
    if errorlevel 2 exit /b 1
)
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
winget.exe install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
popd >nul 2>&1
call :refresh_path
call :find_npm
if not defined NPM_CMD (
    echo [안내] 설치는 됐지만 이 창에서는 아직 보이지 않습니다.
    echo        이 창을 닫고 파일을 다시 실행하면 잡힙니다.
    exit /b 1
)
set "NODE_OK=1"
echo [완료] npm: %NPM_VERSION%
exit /b 0

rem ============================================================================
rem  Claude Code CLI - v6.0 신규. 선택 항목. 실패해도 전체를 막지 않는다.
rem ============================================================================
:find_claude_cli
set "CLAUDE_CLI="
set "CLAUDE_CLI_VERSION="
if exist "%APPDATA%\npm\claude.cmd" set "CLAUDE_CLI=%APPDATA%\npm\claude.cmd"
if not defined CLAUDE_CLI for /f "delims=" %%I in ('where.exe claude.cmd 2^>nul') do if not defined CLAUDE_CLI set "CLAUDE_CLI=%%I"
if not defined CLAUDE_CLI for /f "delims=" %%I in ('where.exe claude.exe 2^>nul') do if not defined CLAUDE_CLI set "CLAUDE_CLI=%%I"
if not defined CLAUDE_CLI exit /b 0
for /f "usebackq delims=" %%V in (`call "%CLAUDE_CLI%" --version 2^>nul`) do if not defined CLAUDE_CLI_VERSION set "CLAUDE_CLI_VERSION=%%V"
exit /b 0

:ensure_claude_cli
if defined CLAUDE_CLI (
    echo [정상] Claude Code CLI: %CLAUDE_CLI_VERSION%
    exit /b 0
)
if not defined NPM_CMD (
    echo [건너뜀] Node.js/npm 이 없어 Claude Code CLI 설치를 생략합니다.
    exit /b 0
)
if defined FULL_SETUP_AUTO (
    echo [자동 승인] Claude Code CLI 를 설치합니다.
) else (
    choice /C YN /N /M "Claude Code CLI 를 설치할까요? [Y=설치 / N=건너뛰기]: "
    if errorlevel 2 exit /b 0
)
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 0
call "%NPM_CMD%" install --global @anthropic-ai/claude-code
popd >nul 2>&1
call :refresh_path
call :find_claude_cli
if defined CLAUDE_CLI (
    echo [완료] Claude Code CLI: %CLAUDE_CLI_VERSION%
) else (
    echo [안내] 설치 후에도 claude 명령이 보이지 않습니다. 새 창에서 확인하세요.
)
exit /b 0

rem ============================================================================
rem  Claude 스킬 설치 - v6.0 신규
rem  홈 지침 파일(CLAUDE.md)은 Claude Code 만 읽는다. Claude 채팅과 Cowork 는
rem  계정에 저장된 스킬을 읽으므로 업로드용 zip 까지 만들어 둔다.
rem  스킬 본문은 이 파일 맨 아래 SKILL 구간에서 읽는다.
rem ============================================================================
:install_skill_files
set "SKILL_OK="
findstr /B /C:"ROHAN3-SKILL-BEGIN" "%SELF_PATH%" >nul 2>&1
if errorlevel 1 (
    echo [실패] 이 파일 안에서 스킬 본문 구간을 찾지 못했습니다.
    echo        파일이 손상됐을 수 있습니다. 원본을 다시 받으세요.
    exit /b 1
)
call :backup_if_exists "%CLAUDE_SKILL_FILE%"
call :extract_block_to_file "ROHAN3-SKILL-BEGIN" "ROHAN3-SKILL-END" "%CLAUDE_SKILL_FILE%"
if errorlevel 1 (
    echo [실패] Claude Code 스킬을 쓰지 못했습니다.
    echo        "%CLAUDE_SKILL_FILE%"
    exit /b 1
)
echo [완료] Claude Code 스킬: "%CLAUDE_SKILL_FILE%"
call :backup_if_exists "%CODEX_SKILL_FILE%"
call :extract_block_to_file "ROHAN3-SKILL-BEGIN" "ROHAN3-SKILL-END" "%CODEX_SKILL_FILE%"
if errorlevel 1 (
    echo [주의] Codex 스킬 폴더에 쓰지 못했습니다. 이미지 생성에는 영향이 없습니다.
) else (
    echo [완료] Codex 스킬: "%CODEX_SKILL_FILE%"
)
call :build_cowork_skill_zip
set "SKILL_OK=1"
echo [안내] 스킬 문구를 바꾸려면 이 파일 맨 아래 SKILL 구간을 고친 뒤
echo        /skill 옵션으로 다시 실행하세요.
exit /b 0

rem  Compress-Archive 는 PowerShell 5.1 에서 zip 항목 이름에 역슬래시를 넣는다.
rem  ZIP 규격은 슬래시를 쓰므로 업로드 검증에서 폴더로 읽히지 않을 수 있다.
rem  항목을 직접 만들어 이름을 rohan3-image-policy/SKILL.md 로 고정한다.
:build_cowork_skill_zip
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; Add-Type -AssemblyName System.IO.Compression; Add-Type -AssemblyName System.IO.Compression.FileSystem; $stage=Join-Path $env:SKILL_STAGE $env:SKILL_NAME; if(-not (Test-Path -LiteralPath $stage)){ New-Item -ItemType Directory -Path $stage -Force | Out-Null }; $utf8=New-Object Text.UTF8Encoding($false); $body=[IO.File]::ReadAllText($env:CLAUDE_SKILL_FILE,$utf8); [IO.File]::WriteAllText((Join-Path $stage 'SKILL.md'),$body,$utf8); if(Test-Path -LiteralPath $env:SKILL_ZIP){ Remove-Item -LiteralPath $env:SKILL_ZIP -Force }; $zip=[IO.Compression.ZipFile]::Open($env:SKILL_ZIP,'Create'); try{ $entry=$zip.CreateEntry($env:SKILL_NAME + '/SKILL.md'); $sw=New-Object IO.StreamWriter($entry.Open(),$utf8); $sw.Write($body); $sw.Flush(); $sw.Dispose() } finally { $zip.Dispose() }; exit 0" >nul 2>&1
if errorlevel 1 (
    echo [주의] Cowork 업로드용 zip 을 만들지 못했습니다.
    exit /b 0
)
echo [완료] Cowork 업로드용 스킬: "%SKILL_ZIP%"
echo        claude.ai - Customize - Skills 에 이 zip 을 올리면
echo        Claude 채팅과 Cowork 에도 같은 규칙이 적용됩니다.
exit /b 0

:backup_if_exists
if not exist "%~1" exit /b 0
set "BAK_SRC=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $t=$env:BAK_SRC; Copy-Item -LiteralPath $t -Destination ($t+'.bak-'+(Get-Date -Format 'yyyyMMdd-HHmmss')) -Force" >nul 2>&1
exit /b 0

rem  이 파일의 마커 구간을 그대로 꺼내 UTF-8(BOM 없음)로 새 파일에 쓴다.
rem  %1=시작 마커  %2=끝 마커  %3=출력 파일
:extract_block_to_file
set "BLK_BEGIN=%~1"
set "BLK_END=%~2"
set "BLK_OUT=%~3"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try{$enc=[Text.Encoding]::GetEncoding(949)}catch{$enc=[Text.Encoding]::Default}; $all=[IO.File]::ReadAllLines($env:SELF_PATH,$enc); $b=-1; $e=-1; for($i=0;$i -lt $all.Count;$i++){ $ln=$all[$i].Trim(); if($ln -eq $env:BLK_BEGIN){$b=$i+1} elseif($ln -eq $env:BLK_END){$e=$i-1} }; if($b -lt 0 -or $e -lt $b){exit 2}; $nl=[Environment]::NewLine; $body=(($all[$b..$e]) -join $nl).Trim(); $dir=Split-Path -Parent $env:BLK_OUT; if(-not (Test-Path -LiteralPath $dir)){ New-Item -ItemType Directory -Path $dir -Force | Out-Null }; [IO.File]::WriteAllText($env:BLK_OUT,$body+$nl,(New-Object Text.UTF8Encoding($false))); exit 0" >nul 2>&1
exit /b %ERRORLEVEL%

:check_skill_state
if exist "%CLAUDE_SKILL_FILE%" (
    echo [적용됨] Claude Code 스킬: "%CLAUDE_SKILL_FILE%"
) else (
    echo [미적용] Claude Code 스킬 없음. /skill 로 설치합니다.
)
if exist "%SKILL_ZIP%" (
    echo [준비됨] Cowork 업로드용 zip: "%SKILL_ZIP%"
) else (
    echo [미생성] Cowork 업로드용 zip 없음. /skill 로 만듭니다.
)
exit /b 0

rem ============================================================================
rem  문서 작성 도구 체인 - v6.0 신규
rem  docx / pptx / xlsx 스킬은 만든 문서를 이미지로 렌더해 스스로 검토한다.
rem  그 렌더에 LibreOffice 가 필요하고, 스킬의 처리 스크립트는 Python 을 쓴다.
rem  전부 프로젝트 밖(기본 프로그램 경로)에 설치되며 프로젝트를 건드리지 않는다.
rem ============================================================================
:ensure_doc_toolchain
set "DOCTOOLS_OK="
call :find_soffice
if defined SOFFICE (
    echo [정상] LibreOffice: "%SOFFICE%"
    goto :doc_python
)
echo [없음] LibreOffice 가 없습니다.
echo        문서를 이미지로 렌더해 눈으로 검토하는 단계가 빠집니다.
where.exe winget.exe >nul 2>&1
if errorlevel 1 (
    echo [수동] winget 이 없습니다. https://ko.libreoffice.org 에서 설치하세요.
    goto :doc_python
)
if defined FULL_SETUP_AUTO (
    echo [자동 승인] LibreOffice 를 설치합니다. 약 350MB, 몇 분 걸립니다.
) else (
    choice /C YN /N /M "LibreOffice 를 설치할까요? 약 350MB [Y=설치 / N=건너뛰기]: "
    if errorlevel 2 goto :doc_python
)
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 goto :doc_python
winget.exe install --id TheDocumentFoundation.LibreOffice -e --accept-package-agreements --accept-source-agreements
popd >nul 2>&1
call :find_soffice
if defined SOFFICE (
    echo [완료] LibreOffice: "%SOFFICE%"
) else (
    echo [주의] LibreOffice 설치를 확인하지 못했습니다.
)

:doc_python
call :find_python
if defined PY_CMD goto :doc_pylibs
echo [없음] Python 이 없습니다. 문서 스킬의 처리 스크립트가 Python 을 씁니다.
echo        Windows 스토어 스텁(WindowsApps\python.exe)은 실제 Python 이 아니므로
echo        설치된 것으로 세지 않습니다.
where.exe winget.exe >nul 2>&1
if errorlevel 1 (
    echo [수동] winget 이 없습니다. https://www.python.org/downloads 에서 설치하세요.
    goto :doc_nodelibs
)
if defined FULL_SETUP_AUTO (
    echo [자동 승인] Python 3.12 를 설치합니다.
) else (
    choice /C YN /N /M "Python 3.12 를 설치할까요? [Y=설치 / N=건너뛰기]: "
    if errorlevel 2 goto :doc_nodelibs
)
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 goto :doc_nodelibs
winget.exe install --id Python.Python.3.12 -e --accept-package-agreements --accept-source-agreements
popd >nul 2>&1
call :refresh_path
call :find_python
if not defined PY_CMD (
    echo [안내] 설치는 됐지만 이 창에서는 아직 보이지 않습니다.
    echo        이 창을 닫고 파일을 다시 실행하면 잡힙니다.
    goto :doc_nodelibs
)

:doc_pylibs
if not defined PY_CMD goto :doc_nodelibs
echo [정상] Python: %PY_VERSION%
echo        문서 라이브러리를 확인합니다. 처음이면 1~3분 걸립니다.
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 goto :doc_nodelibs
call "%PY_CMD%" -m pip install --quiet --upgrade --disable-pip-version-check python-docx python-pptx openpyxl Pillow defusedxml lxml
popd >nul 2>&1
call :check_pylibs
if defined PYLIB_OK (
    echo [완료] python-docx / python-pptx / openpyxl / Pillow / defusedxml / lxml
) else (
    echo [주의] 문서 라이브러리 설치를 확인하지 못했습니다.
)

:doc_nodelibs
if not defined NPM_CMD (
    echo [건너뜀] npm 이 없어 문서 생성용 Node 라이브러리를 생략합니다.
    goto :doc_fonts
)
echo        문서 생성용 Node 라이브러리를 확인합니다.
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 goto :doc_fonts
call "%NPM_CMD%" install --global --silent pptxgenjs docx
popd >nul 2>&1
echo [완료] pptxgenjs / docx

:doc_fonts
call :check_korean_font
if defined FONT_LIST (
    echo [정상] 한글 폰트: %FONT_LIST%
) else (
    echo [주의] 한글 폰트를 찾지 못했습니다. 문서에서 한글이 깨질 수 있습니다.
)
if defined SOFFICE if defined PYLIB_OK set "DOCTOOLS_OK=1"
exit /b 0

:find_soffice
set "SOFFICE="
if exist "%PROGRAMFILES_DIR%\LibreOffice\program\soffice.exe" set "SOFFICE=%PROGRAMFILES_DIR%\LibreOffice\program\soffice.exe"
if defined SOFFICE exit /b 0
if exist "%PROGRAMFILES_X86%\LibreOffice\program\soffice.exe" set "SOFFICE=%PROGRAMFILES_X86%\LibreOffice\program\soffice.exe"
exit /b 0

rem  스토어 스텁 python.exe 는 실행하면 스토어만 열고 끝난다.
rem  WindowsApps 경로를 빼고 --version 출력이 실제 Python 인지 확인한다.
:find_python
set "PY_CMD="
set "PY_VERSION="
call :prepare_safe_workspace
if errorlevel 1 exit /b 0
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $cand=New-Object System.Collections.Generic.List[string]; foreach($c in @(Get-Command python.exe,python3.exe -All -ErrorAction SilentlyContinue)){ $cand.Add([string]$c.Source) }; foreach($r in @((Join-Path $env:LOCALAPPDATA 'Programs\Python'), (Join-Path $env:ProgramFiles 'Python312'), (Join-Path $env:ProgramFiles 'Python313'))){ if(Test-Path -LiteralPath $r){ foreach($f in @(Get-ChildItem -LiteralPath $r -Recurse -Depth 1 -Filter 'python.exe' -ErrorAction SilentlyContinue)){ $cand.Add([string]$f.FullName) } } }; foreach($p in $cand){ if([string]::IsNullOrWhiteSpace($p)){continue}; if($p -like '*\WindowsApps\*'){continue}; if(-not (Test-Path -LiteralPath $p)){continue}; $v=((& $p --version) | Out-String).Trim(); if($v -match 'Python 3'){ Write-Output $p; Write-Output $v; break } }" >"%SAFE_WORK%\python.txt" 2>nul
for /f "usebackq delims=" %%P in ("%SAFE_WORK%\python.txt") do call :take_python_line "%%P"
exit /b 0

:take_python_line
if not defined PY_CMD (
    set "PY_CMD=%~1"
    exit /b 0
)
if not defined PY_VERSION set "PY_VERSION=%~1"
exit /b 0

:check_pylibs
set "PYLIB_OK="
if not defined PY_CMD exit /b 0
call "%PY_CMD%" -c "import docx,pptx,openpyxl,PIL,defusedxml,lxml" >nul 2>&1
if not errorlevel 1 set "PYLIB_OK=1"
exit /b 0

rem  한국어 Windows 의 InstalledFontCollection 은 패밀리명을 현재 문화권 이름으로
rem  돌려준다. 맑은 고딕은 'Malgun Gothic' 이 아니라 '맑은 고딕' 으로 잡힌다.
rem  이름 비교만 하면 있는 폰트를 없다고 보고하므로 폰트 파일 존재로 먼저 판정한다.
:check_korean_font
set "FONT_LIST="
call :prepare_safe_workspace
if errorlevel 1 exit /b 0
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $hit=New-Object System.Collections.Generic.List[string]; $dirs=@((Join-Path $env:WINDIR 'Fonts'), (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts')); $map=[ordered]@{ 'malgun.ttf'='Malgun Gothic'; 'gulim.ttc'='Gulim'; 'batang.ttc'='Batang'; 'NanumGothic.ttf'='Nanum Gothic'; 'NotoSansKR-Regular.otf'='Noto Sans KR' }; foreach($d in $dirs){ if(-not (Test-Path -LiteralPath $d)){continue}; foreach($k in $map.Keys){ if(Test-Path -LiteralPath (Join-Path $d $k)){ $hit.Add($map[$k]) } } }; Add-Type -AssemblyName System.Drawing; $f=(New-Object System.Drawing.Text.InstalledFontCollection).Families.Name; foreach($n in @('Malgun Gothic','Noto Sans KR','Nanum Gothic','Pretendard','Spoqa Han Sans Neo')){ if($f -contains $n){ $hit.Add($n) } }; Write-Output ((($hit | Select-Object -Unique)) -join ', ')" >"%SAFE_WORK%\font.txt" 2>nul
for /f "usebackq delims=" %%F in ("%SAFE_WORK%\font.txt") do if not defined FONT_LIST set "FONT_LIST=%%F"
exit /b 0

rem ============================================================================
rem  문서 한 장을 실제로 만들고 렌더해 한글이 깨지지 않는지 확인한다.
rem  만드는 것보다 렌더가 되는지가 중요하다. 렌더가 돼야 문서 스킬이
rem  자기 결과를 눈으로 검토할 수 있고 그게 품질을 만든다.
rem ============================================================================
:run_doc_smoke_test
set "DOC_RENDER_OK="
if not defined PY_CMD (
    echo        [건너뜀] Python 이 없어 문서 렌더 확인을 생략합니다.
    exit /b 0
)
if not defined SOFFICE (
    echo        [건너뜀] LibreOffice 가 없어 문서 렌더 확인을 생략합니다.
    exit /b 0
)
call :prepare_safe_workspace
if errorlevel 1 exit /b 0
call :extract_block_to_file "ROHAN3-DOCTEST-BEGIN" "ROHAN3-DOCTEST-END" "%DOCTEST_PY%"
if errorlevel 1 (
    echo        [건너뜀] 문서 시험 스크립트를 꺼내지 못했습니다.
    exit /b 0
)
if exist "%DOCTEST_PPTX%" del "%DOCTEST_PPTX%" >nul 2>&1
if exist "%DOCTEST_PNG%" del "%DOCTEST_PNG%" >nul 2>&1
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 0
call "%PY_CMD%" "%DOCTEST_PY%" "%DOCTEST_PPTX%" >nul 2>&1
popd >nul 2>&1
if not exist "%DOCTEST_PPTX%" (
    echo [주의] 시험용 pptx 를 만들지 못했습니다. 문서 라이브러리를 확인하세요.
    exit /b 0
)
echo        LibreOffice 로 렌더합니다. 첫 실행은 30초 이상 걸릴 수 있습니다.
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 0
call "%SOFFICE%" --headless --convert-to png --outdir "%SAFE_WORK%" "%DOCTEST_PPTX%" >nul 2>&1
popd >nul 2>&1
call :reset_console_cp
if not exist "%DOCTEST_PNG%" (
    echo [주의] 문서 렌더 결과가 나오지 않았습니다. LibreOffice 설치를 확인하세요.
    exit /b 0
)
set "DOC_RENDER_OK=1"
echo [완료] 문서 렌더 확인: "%DOCTEST_PNG%"
echo        열어서 한글이 네모(두부)로 깨지지 않았는지 한 번 보세요.
exit /b 0

:check_doc_state
call :find_soffice
if defined SOFFICE (
    echo [정상] LibreOffice: "%SOFFICE%"
) else (
    echo [없음] LibreOffice 없음. 문서 렌더 자기 검토 불가
)
call :find_python
call :check_pylibs
if defined PY_CMD (
    echo [정상] Python: %PY_VERSION%
) else (
    echo [없음] Python 없음. 문서 스킬 처리 스크립트 실행 불가
)
if defined PY_CMD if defined PYLIB_OK echo [정상] 문서 라이브러리 확인: python-docx / python-pptx / openpyxl / Pillow
if defined PY_CMD if not defined PYLIB_OK echo [없음] 문서 라이브러리 미설치. /docs 로 설치합니다.
if defined CLAUDE_CLI (
    echo [정상] Claude Code CLI: %CLAUDE_CLI_VERSION%
) else (
    echo [없음] Claude Code CLI 없음 - 선택 항목
)
call :check_korean_font
if defined FONT_LIST (
    echo [정상] 한글 폰트: %FONT_LIST%
) else (
    echo [주의] 한글 폰트 없음. 문서에서 한글이 깨질 수 있습니다.
)
exit /b 0

rem ============================================================================
rem  공통 루틴
rem ============================================================================
:parse_args
if "%~1"=="" exit /b 0
set "ARGS_SEEN=1"
set "ARG_OK="
if /I "%~1"=="/tools" (
    set "ARG_OK=1"
)
if /I "%~1"=="/toolcheck" (
    set "CHECK_ONLY=1"
    set "ARG_OK=1"
)
if /I "%~1"=="--check" (
    set "CHECK_ONLY=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/toolselftest" (
    set "SELF_TEST=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/imagetest" (
    set "IMAGE_TEST=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/policy" (
    set "POLICY_ONLY=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/nosnap" (
    set "NO_SNAPSHOT=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/skill" (
    set "SKILL_ONLY=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/docs" (
    set "DOCS_ONLY=1"
    set "ARG_OK=1"
)
if /I "%~1"=="/nodocs" (
    set "NO_DOCS=1"
    set "ARG_OK=1"
)
if not defined ARG_OK set "INVALID_ARGUMENT=1"
shift
goto :parse_args

:check_smart_app_control
rem Windows 보안 설정 변경은 이 도우미의 작업 범위가 아니다.
rem 설치가 차단되면 오류와 조직 관리자 안내를 따른다.
exit /b 0


:reset_console_cp
rem  codex 가 실행 중 콘솔 코드페이지를 UTF-8 로 바꾸는 경우가 있어
rem  이후 한글 출력이 깨진다. 호출 뒤 949 로 되돌린다.
chcp 949 >nul 2>&1
exit /b 0

:show_header
cls
echo ============================================================================
echo              로한3 이미지·문서 제작 도구 설정 v%SCRIPT_VERSION%
echo ============================================================================
exit /b 0

:mode_menu
set "FULL_SETUP_AUTO="
echo.
echo 무엇을 할까요?
echo   [1] 전체 설정 실행     - 설치·로그인·정책·스킬·문서도구·생성확인까지 자동
echo   [2] 점검만             - 아무것도 바꾸지 않고 상태만 확인
echo   [3] 이미지 생성 시험   - gpt-image-2 로 실제 한 장 생성
echo   [4] 이미지 정책만 적용 - 3개 AI 도구 지침 파일 갱신
echo   [5] Claude 스킬만 설치 - 스킬 파일과 Cowork 업로드용 zip
echo   [6] 문서 도구만 설치   - LibreOffice·Python·문서 라이브러리
echo   [7] 종료
choice /C 1234567 /N /M "번호 선택 [1/2/3/4/5/6/7]: "
rem  주의: if 조건 뒤에 & 로 명령을 잇는 형태는 & 뒷명령이 조건과 무관하게
rem        항상 실행된다. 반드시 괄호로 묶어야 한다.
if errorlevel 7 (
    set "MENU_EXIT=1"
    exit /b 0
)
if errorlevel 6 (
    set "DOCS_ONLY=1"
    exit /b 0
)
if errorlevel 5 (
    set "SKILL_ONLY=1"
    exit /b 0
)
if errorlevel 4 (
    set "POLICY_ONLY=1"
    exit /b 0
)
if errorlevel 3 (
    set "IMAGE_TEST=1"
    exit /b 0
)
if errorlevel 2 (
    set "CHECK_ONLY=1"
    exit /b 0
)
set "FULL_SETUP_AUTO=1"
exit /b 0

:menu_bye
echo.
echo 종료합니다.
exit /b 0

:show_intro
echo.
echo 이 도우미는 다음 순서로 진행합니다.
echo   1. 프로젝트 지침 읽기 전용 확인
echo   2. 설치 경로와 프로젝트 폴더의 겹침 차단
echo   3. 스마트 앱 컨트롤 상태 확인
echo   4. 프로젝트 보호 기준값 생성
echo   5. 현재 Codex 실행 파일과 Node.js 확인
echo   6. 이미지 생성 엔진 확보 - ChatGPT 데스크톱 앱
echo   7. 터미널용 Codex CLI 와 Claude Code CLI - 선택 항목
echo   8. ChatGPT 로그인
echo   9. AI 도구 3종의 이미지 생성 정책 적용
echo   10. Claude 스킬 설치와 Cowork 업로드용 zip 생성
echo   11. 문서 작성 도구 - LibreOffice, Python, 문서 라이브러리
echo   12. 실제 이미지 한 장 생성과 문서 렌더로 최종 확인
if defined CHECK_ONLY echo 현재는 /check 모드이며 설치·로그인·정책 변경을 하지 않습니다.
if defined IMAGE_TEST echo 현재는 /imagetest 모드이며 실제 이미지 생성까지 시험합니다.
if defined POLICY_ONLY echo 현재는 /policy 모드이며 이미지 정책 파일만 갱신합니다.
if defined SELF_TEST echo 현재는 격리 검증용 /selftest 모드이며 실제 사용자 PATH는 바꾸지 않습니다.
if defined SKILL_ONLY echo 현재는 /skill 모드이며 Claude 스킬 파일만 설치합니다.
if defined DOCS_ONLY echo 현재는 /docs 모드이며 문서 작성 도구만 확인·설치합니다.
if defined NO_DOCS echo 현재는 /nodocs 가 켜져 있어 문서 도구를 건드리지 않습니다.
if defined NO_SNAPSHOT echo 현재는 /nosnap 이 켜져 있어 프로젝트 스냅샷을 만들지 않습니다.
if defined FULL_SETUP_AUTO echo 현재는 전체 설정 모드이며 설치·정책의 Y/N 확인을 자동 승인합니다.
exit /b 0

:check_required_file
set "REQUIRED_FILE=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $p=Join-Path $env:PROJECT_DIR $env:REQUIRED_FILE; if(-not (Test-Path -LiteralPath $p -PathType Leaf)){exit 1}; exit 0" >nul 2>&1
if not errorlevel 1 (
    echo [있음] %~2: %~1
) else (
    echo [없음] %~2: %~1
    set /a DOC_MISSING+=1
)
exit /b 0

rem  v5.0: 프로젝트 폴더의 상위 폴더 검사를 제거했다.
rem  상위까지 보면 바탕화면·다운로드·문서 등 사용자 프로필 아래 모든 위치가
rem  설치 경로(LOCALAPPDATA)와 겹친다고 판정되어 항상 차단됐다.
:guard_safe_paths
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; function N([string]$x){ if([string]::IsNullOrWhiteSpace($x)){throw 'empty path'}; return [IO.Path]::GetFullPath($x).TrimEnd([char]92) }; if([string]::IsNullOrWhiteSpace($env:LOCALAPPDATA)){exit 19}; $p=N $env:PROJECT_DIR; $s=N $env:SAFE_ROOT; $w=N $env:SAFE_WORK; $c=N $env:CODEX_PREFIX; if(-not [IO.Path]::IsPathRooted($p)){exit 20}; if($p -eq (N ([IO.Path]::GetPathRoot($p)))){exit 21}; foreach($x in @($s,$w,$c)){ if($p -eq $x -or $p.StartsWith($x+[char]92,[StringComparison]::OrdinalIgnoreCase) -or $x.StartsWith($p+[char]92,[StringComparison]::OrdinalIgnoreCase)){exit 22} }; if(-not $w.StartsWith($s+[char]92,[StringComparison]::OrdinalIgnoreCase)){exit 23}; exit 0" >nul 2>&1
if errorlevel 1 (
    echo [차단] 이 파일이 있는 폴더가 설치 경로와 겹치거나 드라이브 최상위입니다.
    echo        프로젝트: "%PROJECT_DIR%"
    echo        설치 대상: "%CODEX_PREFIX%"
    echo        이 파일을 일반 폴더로 옮긴 뒤 다시 실행해 주세요.
    exit /b 1
)
exit /b 0

:prepare_safe_workspace
if not exist "%SAFE_ROOT%" mkdir "%SAFE_ROOT%" >nul 2>&1
if not exist "%SAFE_ROOT%" (
    echo [실패] 안전 설정 폴더를 만들 수 없습니다: "%SAFE_ROOT%"
    exit /b 1
)
if not exist "%SAFE_WORK%" mkdir "%SAFE_WORK%" >nul 2>&1
if not exist "%SAFE_WORK%" (
    echo [실패] 안전 작업 폴더를 만들 수 없습니다: "%SAFE_WORK%"
    exit /b 1
)
exit /b 0

rem  v5.0: 파일 단위 예외 처리 + 규모 상한. 실패해도 전체를 중단하지 않는다.
:capture_project_snapshot
set "SNAPSHOT_READY="
set "SNAPSHOT_SKIPPED="
if defined NO_SNAPSHOT (
    echo        [건너뜀] 이 모드에서는 프로젝트 파일을 건드리지 않으므로 생략합니다.
    set "SNAPSHOT_SKIPPED=1"
    exit /b 0
)
call :snapshot_write "%SNAPSHOT_BEFORE%"
if errorlevel 2 (
    set "SNAPSHOT_SKIPPED=1"
    exit /b 0
)
if errorlevel 1 (
    echo        [주의] 보호 기준값을 만들지 못했습니다. 전후 비교는 생략하고 계속합니다.
    set "SNAPSHOT_SKIPPED=1"
    exit /b 0
)
set "SNAPSHOT_READY=1"
echo [완료] 프로젝트 보호 기준값을 프로젝트 밖에 기록했습니다.
exit /b 0

:snapshot_write
set "SNAP_OUT=%~1"
powershell.exe -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; $r=[IO.Path]::GetFullPath($env:PROJECT_DIR).TrimEnd([char]92); $items=@(Get-ChildItem -LiteralPath $r -Force -Recurse -ErrorAction SilentlyContinue | Sort-Object FullName); $files=@($items | Where-Object { -not $_.PSIsContainer }); $sum=($files | Measure-Object Length -Sum).Sum; if($null -eq $sum){$sum=0}; $mb=[Math]::Round($sum/1MB,1); Write-Host ('        보호 대상: 파일 ' + $files.Count + '개, 약 ' + $mb + ' MB'); if($files.Count -gt 1500 -or $sum -gt 314572800){ Write-Host '        [건너뜀] 파일이 많아 SHA-256 스냅샷을 생략합니다.'; exit 2 }; $out=New-Object System.Collections.Generic.List[string]; $bad=0; foreach($i in $items){ $rel=$i.FullName.Substring($r.Length).TrimStart([char]92); if($i.PSIsContainer){ $out.Add('D' + [char]9 + $rel) } else { try{ $h=(Get-FileHash -LiteralPath $i.FullName -Algorithm SHA256 -ErrorAction Stop).Hash; $out.Add('F' + [char]9 + $rel + [char]9 + $i.Length + [char]9 + $h) } catch { $bad=$bad+1; $out.Add('E' + [char]9 + $rel) } } }; try{ [IO.File]::WriteAllLines($env:SNAP_OUT, $out) } catch { exit 1 }; if($bad -gt 0){ Write-Host ('        [주의] 읽지 못한 파일 ' + $bad + '개는 비교에서 제외합니다.') }; exit 0"
exit /b %ERRORLEVEL%

:verify_project_unchanged
if not defined SNAPSHOT_READY exit /b 0
call :snapshot_write "%SNAPSHOT_AFTER%" >nul 2>&1
if errorlevel 1 exit /b 0
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $a=(Get-FileHash -LiteralPath $env:SNAPSHOT_BEFORE -Algorithm SHA256).Hash; $b=(Get-FileHash -LiteralPath $env:SNAPSHOT_AFTER -Algorithm SHA256).Hash; if($a -ne $b){exit 1}; exit 0" >nul 2>&1
if errorlevel 1 exit /b 1
exit /b 0

:refresh_path
if defined SELF_TEST goto :refresh_path_known_locations
for /f "usebackq delims=" %%P in (`powershell.exe -NoProfile -Command "$m=[Environment]::GetEnvironmentVariable('Path','Machine'); $u=[Environment]::GetEnvironmentVariable('Path','User'); Write-Output ($m+';'+$u)" 2^>nul`) do set "PATH=%%P"
:refresh_path_known_locations
set "PATH=%CODEX_PREFIX%;%APPDATA%\npm;%LOCALAPPDATA%\Microsoft\WinGet\Links;%ProgramFiles%\nodejs;%LOCALAPPDATA%\Programs\nodejs;%PATH%"
exit /b 0

:find_codex
set "CODEX_CMD="
set "CODEX_VERSION="
call :try_codex "%CODEX_PREFIX%\codex.cmd"
call :try_codex "%APPDATA%\npm\codex.cmd"
call :try_codex "%LOCALAPPDATA%\Microsoft\WinGet\Links\codex.exe"
for /f "delims=" %%I in ('where.exe codex.cmd 2^>nul') do call :try_codex "%%I"
for /f "delims=" %%I in ('where.exe codex.exe 2^>nul') do call :try_codex "%%I"
exit /b 0

rem --- PATH 에 없는 데스크톱 앱 Codex 실행 파일 탐색 ------------------------
:find_codex_app
set "CODEX_APP="
set "CODEX_APP_VERSION="
if not exist "%CODEX_APP_DIR%" goto :find_codex_app_done
for /f "delims=" %%I in ('dir /b /s "%CODEX_APP_DIR%\codex.exe" 2^>nul') do call :try_codex_app "%%I"
:find_codex_app_done
rem 이미지 생성에는 앱 실행 파일을 우선 사용한다.
if defined CODEX_APP (set "CODEX_BIN=%CODEX_APP%") else (set "CODEX_BIN=%CODEX_CMD%")
exit /b 0

:try_codex_app
if defined CODEX_APP exit /b 0
if not exist "%~1" exit /b 0
call :candidate_outside_project "%~1"
if errorlevel 1 exit /b 0
call "%~1" --version >nul 2>&1
if errorlevel 1 exit /b 0
set "CODEX_APP=%~1"
call :capture_version "%~1" APP
exit /b 0

:try_codex
if defined CODEX_CMD exit /b 0
if not exist "%~1" exit /b 0
call :candidate_outside_project "%~1"
if errorlevel 1 exit /b 0
call "%~1" --version >nul 2>&1
if errorlevel 1 exit /b 0
set "CODEX_CMD=%~1"
call :capture_version "%~1" CLI
exit /b 0

rem --- stderr 배너 오염 방지. stdout 우선, 비면 병합 폴백 -------------------
:capture_version
set "VER_TMP="
for /f "usebackq delims=" %%V in (`call "%~1" --version 2^>nul`) do if not defined VER_TMP set "VER_TMP=%%V"
if not defined VER_TMP for /f "usebackq delims=" %%V in (`call "%~1" --version 2^>^&1`) do if not defined VER_TMP set "VER_TMP=%%V"
if "%~2"=="APP" set "CODEX_APP_VERSION=%VER_TMP%"
if "%~2"=="CLI" set "CODEX_VERSION=%VER_TMP%"
exit /b 0

:report_codex_binaries
if defined CODEX_APP (
    echo [정상] 이미지용 Codex 실행 파일: %CODEX_APP_VERSION%
    echo        "%CODEX_APP%"
) else (
    echo [없음] 이미지용 Codex 실행 파일을 찾지 못했습니다.
    echo        ChatGPT 데스크톱 앱이 제공합니다. 다음 단계에서 처리합니다.
)
if defined CODEX_CMD (
    echo [정상] 터미널용 Codex CLI: %CODEX_VERSION%
    echo        "%CODEX_CMD%"
) else (
    echo [없음] PATH 에서 터미널용 Codex CLI 를 찾지 못했습니다. 선택 항목입니다.
)
if defined NPM_CMD (
    echo [정상] npm: %NPM_VERSION%
) else (
    echo [없음] npm 을 찾지 못했습니다. 이미지 생성에는 필요하지 않습니다.
)
if defined APPX_OK (
    echo [정상] ChatGPT 데스크톱 앱: 설치됨
) else (
    echo [없음] ChatGPT 데스크톱 앱이 설치되어 있지 않습니다.
)
if defined CODEX_BIN echo [선택] 이번 실행에 쓸 Codex: "%CODEX_BIN%"
exit /b 0

:check_imagegen
set "IMAGEGEN_OK="
if exist "%IMAGEGEN_SKILL%" (
    set "IMAGEGEN_OK=1"
    echo [정상] imagegen 스킬 확인: "%IMAGEGEN_SKILL%"
) else (
    echo [없음] imagegen 스킬: "%IMAGEGEN_SKILL%"
    echo        ChatGPT 데스크톱 앱을 한 번 실행하면 설치됩니다.
)
exit /b 0

:find_npm
set "NPM_CMD="
set "NPM_VERSION="
call :try_npm "%APPDATA%\npm\npm.cmd"
call :try_npm "%ProgramFiles%\nodejs\npm.cmd"
call :try_npm "%LOCALAPPDATA%\Programs\nodejs\npm.cmd"
for /f "usebackq delims=" %%I in (`powershell.exe -NoProfile -Command "$b=Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'; if(Test-Path -LiteralPath $b){ foreach($d in @(Get-ChildItem -LiteralPath $b -Directory -Filter 'OpenJS.NodeJS*' -ErrorAction SilentlyContinue)){ foreach($x in @(Get-ChildItem -LiteralPath $d.FullName -Directory -Filter 'node-v*' -ErrorAction SilentlyContinue)){ $p=Join-Path $x.FullName 'npm.cmd'; if(Test-Path -LiteralPath $p){ Write-Output $p } } } }" 2^>nul`) do call :try_npm "%%I"
for /f "delims=" %%I in ('where.exe npm.cmd 2^>nul') do call :try_npm "%%I"
exit /b 0

:try_npm
if defined NPM_CMD exit /b 0
if not exist "%~1" exit /b 0
call :candidate_outside_project "%~1"
if errorlevel 1 exit /b 0
call "%~1" --version >nul 2>&1
if errorlevel 1 exit /b 0
set "NPM_CMD=%~1"
for /f "usebackq delims=" %%V in (`call "%~1" --version 2^>nul`) do if not defined NPM_VERSION set "NPM_VERSION=%%V"
exit /b 0

:candidate_outside_project
set "CANDIDATE_PATH=%~1"
powershell.exe -NoProfile -Command "$p=[IO.Path]::GetFullPath($env:CANDIDATE_PATH).TrimEnd([char]92); $r=[IO.Path]::GetFullPath($env:PROJECT_DIR).TrimEnd([char]92); if($p -eq $r -or $p.StartsWith($r+[char]92,[StringComparison]::OrdinalIgnoreCase)){exit 1}else{exit 0}" >nul 2>&1
exit /b %ERRORLEVEL%

:install_codex_safely
if not defined NPM_CMD exit /b 1
call :prepare_safe_workspace
if errorlevel 1 exit /b 1
if not exist "%CODEX_PREFIX%" mkdir "%CODEX_PREFIX%" >nul 2>&1
if not exist "%CODEX_PREFIX%" (
    echo [실패] Codex 설치 폴더를 만들 수 없습니다.
    exit /b 1
)
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
call "%NPM_CMD%" install --global --prefix "%CODEX_PREFIX%" @openai/codex
set "INSTALL_RESULT=%ERRORLEVEL%"
popd >nul 2>&1
if not "%INSTALL_RESULT%"=="0" exit /b 1
call :add_user_path "%CODEX_PREFIX%"
set "PATH=%CODEX_PREFIX%;%PATH%"
exit /b 0

:add_user_path
if defined SELF_TEST exit /b 0
set "PATH_TO_ADD=%~1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p=[IO.Path]::GetFullPath($env:PATH_TO_ADD).TrimEnd([char]92); $u=[Environment]::GetEnvironmentVariable('Path','User'); if($null -eq $u){$u=''}; $parts=@($u -split ';' | Where-Object { $_ }); if(-not ($parts -contains $p)){[Environment]::SetEnvironmentVariable('Path',(($parts+$p)-join ';'),'User')}" >nul 2>&1
exit /b 0

:login_status_safely
if not defined CODEX_BIN exit /b 1
call :prepare_safe_workspace
if errorlevel 1 exit /b 1
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
call "%CODEX_BIN%" login status
set "STATUS_RESULT=%ERRORLEVEL%"
popd >nul 2>&1
chcp 949 >nul 2>&1
exit /b %STATUS_RESULT%

:login_menu
echo.
echo 로그인 방법을 선택하세요.
echo   [1] 브라우저에서 ChatGPT 로그인
echo   [2] 기기 코드 로그인
echo   [3] OpenAI 공식 인증 도움말 열기
echo   [4] 지금은 로그인하지 않기
choice /C 1234 /N /M "번호 선택 [1/2/3/4]: "
if errorlevel 4 exit /b 2
if errorlevel 3 (
    start "" "https://developers.openai.com/codex/auth"
    goto :login_menu
)
if errorlevel 2 goto :device_login_prepare

:browser_login_prepare
call :prepare_safe_workspace
if errorlevel 1 exit /b 1
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
call "%CODEX_BIN%" login
set "LOGIN_RESULT=%ERRORLEVEL%"
goto :verify_login

:device_login_prepare
call :prepare_safe_workspace
if errorlevel 1 exit /b 1
pushd "%SAFE_WORK%" >nul 2>&1
if errorlevel 1 exit /b 1
call "%CODEX_BIN%" login --device-auth
set "LOGIN_RESULT=%ERRORLEVEL%"

:verify_login
if not "%LOGIN_RESULT%"=="0" (
    popd >nul 2>&1
    echo [주의] 로그인 명령이 정상 종료되지 않았습니다.
    goto :login_failed_branch
)
call "%CODEX_BIN%" login status >nul 2>&1
set "STATUS_RESULT=%ERRORLEVEL%"
popd >nul 2>&1
call :reset_console_cp
if not "%STATUS_RESULT%"=="0" (
    echo [주의] 로그인 완료 상태를 확인하지 못했습니다.
    exit /b 1
)
echo [완료] ChatGPT 로그인 상태를 확인했습니다.
exit /b 0

:login_failed_branch
if defined FULL_SETUP_AUTO goto :auto_login_retry
choice /C YN /N /M "로그인 방법을 다시 선택할까요? [Y=다시 / N=종료]: "
if errorlevel 2 exit /b 1
goto :login_menu

:auto_login_retry
if "%LOGIN_RETRY_COUNT%"=="0" (
    set "LOGIN_RETRY_COUNT=1"
    echo [자동 승인] 로그인 방법 선택을 한 번 다시 진행합니다.
    goto :login_menu
)
echo [실패] 로그인 자동 재시도 후에도 완료되지 않았습니다.
echo        네트워크와 브라우저 로그인 상태를 확인한 뒤 다시 실행하세요.
exit /b 1

:fatal_end
set "FINAL_EXIT=1"
echo.
echo ============================================================================
echo 설정을 마치지 못했습니다. 위의 차단 또는 실패 내용을 확인해 주세요.
echo ============================================================================
if defined SELF_TEST goto :end_no_pause
goto :end_pause

:normal_end
if defined SELF_TEST goto :end_no_pause

:end_pause
call :final_project_integrity
echo.
if defined DBLCLICK goto :hold_window
if defined ARGS_SEEN exit /b %FINAL_EXIT%
pause
exit /b %FINAL_EXIT%

:end_no_pause
call :final_project_integrity
if defined DBLCLICK goto :hold_window
exit /b %FINAL_EXIT%

:hold_window
echo.
echo ============================================================================
echo   종료 코드 %FINAL_EXIT%   0 이면 정상, 1 이면 확인이 필요한 항목이 있습니다.
echo   이 창은 자동으로 닫히지 않습니다. 아무 키나 누르면 종료합니다.
echo ============================================================================
pause >nul
exit /b %FINAL_EXIT%

:final_project_integrity
if not defined SNAPSHOT_READY exit /b 0
call :verify_project_unchanged
if errorlevel 1 (
    set "FINAL_EXIT=1"
    echo.
    echo [긴급] 실행 전후 프로젝트 파일 목록·크기·SHA-256이 일치하지 않습니다.
    echo        설치 작업을 다시 실행하지 말고 담당자에게 즉시 알려 주세요.
    echo        비교 기준: "%SNAPSHOT_BEFORE%"
    echo        종료 상태: "%SNAPSHOT_AFTER%"
    exit /b 1
)
echo.
echo [보호 확인] 실행 전후 프로젝트 전체 파일의 목록·크기·SHA-256이 일치합니다.
exit /b 0

goto :eof

rem ============================================================================
rem  아래는 정책 본문 구간입니다.
rem  cmd 는 위의 goto :eof 로 끝나므로 이 아래를 실행하지 않습니다.
rem  write_policy_file 의 PowerShell 이 이 파일을 코드페이지 949 로 직접 읽어
rem  ROHAN3-POLICY-BEGIN 과 ROHAN3-POLICY-END 사이를 각 AI 지침 파일에
rem  UTF-8 로 기록합니다.
rem
rem  정책 문구를 바꾸려면 아래 본문만 수정한 뒤 /policy 로 다시 적용하세요.
rem  이 파일을 저장할 때는 반드시 CP949 를 유지해야 합니다.
rem ============================================================================
ROHAN3-POLICY-BEGIN

### 이미지 생성 기본 모델

이미지, 아이콘, 일러스트, 텍스처, 스프라이트, 목업 등 래스터 이미지를 **새로 생성**할 때는
항상 **gpt-image-2** 로 생성한다. 다른 이미지 생성 모델이나 내장 이미지 기능을 대신 쓰지 않는다.

**금지**

- `OPENAI_API_KEY` 를 요구하는 경로 금지. Images API 직접 호출, `scripts/image_gen.py` CLI 폴백 모두 해당.
- 사용자에게 API 키 발급을 먼저 제안하지 않는다.
- 확인 없이 `gpt-image-1.5` 등 다른 모델로 내려가지 않는다. 필요하면 먼저 사용자에게 묻는다.

**근거**

Codex 내장 `image_gen` 산출물의 C2PA 매니페스트에서 모델이 확정 검증되었다.
`softwareAgent: { name: gpt-image, version: 2.0 }`, 서명자 `OpenAI Media Service API`.
C2PA 는 이름과 버전을 별도 필드로 기록하므로 `gpt-image` + `2.0` 은 API 모델 ID
`gpt-image-2` 와 같은 것을 가리킨다. 표기 계층만 다르다.
따라서 Codex 내장 생성에는 API 키가 필요 없고 일반 Codex 사용 한도에 포함된다.
별도 Images API를 호출하지 않는 한 Images API 종량제 과금은 적용되지 않는다.

### 도구별 실행 방법

**Codex 에서 작업 중일 때**

프롬프트에 `$imagegen`을 명시해 내장 이미지 생성 도구를 쓴다. 이것이 이미 gpt-image-2 이다.
CLI 폴백인 `scripts/image_gen.py` 로 전환하지 않는다.

**Codex 가 아닌 도구에서 작업 중일 때 - Claude Code, Cowork, Gemini CLI 등**

자체 이미지 생성 기능을 쓰지 말고 셸에서 Codex 를 호출한다.

    codex exec -s workspace-write --skip-git-repo-check -C <작업폴더> "<프롬프트>"

플래그는 버전마다 다르므로 반드시 `codex exec --help` 를 먼저 읽고 지원되는 것만 쓴다.
2026-08-18 이 프로젝트 PC 의 codex 에서 확인한 플래그는 아래와 같다.

| 플래그 | 용도 |
|---|---|
| `-s`, `--sandbox` | `read-only` / `workspace-write` / `danger-full-access` |
| `-C`, `--cd` | 작업 루트 지정. 생성물을 여기로 모은다 |
| `-i`, `--image` | 참고 이미지 첨부. 여러 번 반복한다 |
| `--add-dir` | 추가로 쓰기 허용할 폴더 |
| `--skip-git-repo-check` | Git 저장소 밖에서 실행 허용 |
| `-o`, `--output-last-message` | 마지막 메시지를 파일로 받아 생성 경로를 회수한다 |
| `--json` | 이벤트를 JSONL 로 출력 |

`--full-auto` 는 폐기 예정이며 이 버전에 없다. `--help` 로 확인되지 않은 플래그를 쓰지 않는다.

실행 파일은 데스크톱 앱 바이너리를 우선 사용한다. 이쪽이 내장 이미지 도구를 가지고 있다.

1. `%LOCALAPPDATA%\OpenAI\Codex\bin\<hash>\codex.exe` - PATH 에 없으므로 직접 탐색
2. PATH 의 `codex` - npm 판. 내장 이미지 도구가 없을 수 있음

### Claude -> Codex 이미지 브리지 필수 점검

- Claude 세션의 Native 이미지 도구 부재만으로 이미지 생성 불가를 선언하지 않는다.
- 셸이 있으면 데스크톱 앱 실행 파일 탐색 -> `codex exec --help` -> 기존 로그인 상태 ->
  imagegen 스킬 -> 실제 생성 결과 파일 순으로 확인한다.
- 생성 프롬프트는 `$imagegen`으로 시작한다. 로컬 참고 파일이 있으면 도움말이 지원하는
  `-i` 또는 `--image`로 전달한다.
- 채팅 첨부가 파일 경로로 노출되지 않아도 사용자가 유사 아트 재생성을 허용했다면
  원본 부재를 중단 사유로 사용하지 않고 대체 자산을 생성한다.
- 셸 부재, 호스트 실행 파일 접근 불가, 기존 인증 사용 불가, `$imagegen` 호출 실패,
  생성 결과 회수 불가 중 하나가 실제 확인된 경우에만 Fallback한다.
- Fallback 시 점검 경로·명령·실패 단계·오류를 기록하고 사용자가 직접 실행할 수 있는
  완성된 명령과 프롬프트를 제공한다.
- Claude 채팅과 Cowork는 로컬 Claude Code 지침을 자동 적용하지 않는다. 계정 스킬
  `rohan3-image-policy`를 저장해야 적용된다. 설정 도우미가 만들어 두는
  `%LOCALAPPDATA%\Rohan3CodexSetup\cowork-skill\rohan3-image-policy.zip`을
  claude.ai - Customize - Skills 에 올린다. 지침이 호스트 접근 권한을 새로
  만든다고 가정하지 않는다.

### Cowork 에서의 실행 경로

Cowork 세션 자체는 클라우드 샌드박스에서 돌고 그 안에서는 OpenAI 인증 도메인에 나가지
못한다. 샌드박스 안에 codex 를 새로 설치해 로그인하는 경로를 시도하지 않는다.

| 순서 | 경로 | 조건 |
|---|---|---|
| 1 | 데스크톱 브리지의 로컬 셸 도구로 사용자 PC 의 codex 를 호출 | 데스크톱 앱 연결 + 로컬 셸 사용 가능 |
| 2 | 사용자가 Claude Code 에서 직접 생성 | 1번 통로가 없을 때 |

1번이 되는지는 추측하지 않고 위 점검 순서를 실제로 돌려 확인한다.
2026-08-18 이 프로젝트 PC 에서 1번 경로 동작을 확인했다.
생성물은 사용자 PC 에 남으므로 문서에 넣으려면 회수 절차까지 마쳐야 한다.
회수 수단이 없으면 생성 경로와 파일명을 알려 주고 사용자가 첨부하게 한다.

### 프롬프트 작성

프롬프트 첫 토큰에 `$imagegen`을 넣고 구조화 스펙을 따른다.

    Use case: logo-brand | stylized-concept | product-mockup | ui-mockup | illustration-story
    Asset type: 어디에 쓰이는 에셋인지
    Primary request: 핵심 요청
    Subject: 주요 대상
    Style/medium: 화풍과 매체
    Scene/backdrop: 배경
    Composition/framing: 구도
    Color: 색 방향
    Constraints: 반드시 지킬 것
    Avoid: 금지 요소

스타일 참고 이미지가 로컬에 있으면 프롬프트 앞에 먼저 view_image 로 아래 파일들을 열어
화풍을 분석하고 그대로 따라 그려달라는 지시를 넣고 절대경로를 나열한다.
텍스트로 화풍을 기술하는 것보다 재현도가 훨씬 높다.

### 산출물 취급

**리사이즈하면 C2PA 서명이 제거된다.** 원본을 반드시 별도 보존하고 규격 사본을 따로 만든다.

- 원본: `*_original_c2pa.png` - 손대지 않는다
- 규격본: `*_WxH.png` - 리사이즈 결과

내장 `image_gen` 은 `size` 인자를 받지 않아 출력 크기를 지정할 수 없다.
요청 크기와 다르게 나오면 로컬에서 리사이즈한다. 아이콘 용도는 축소가 오히려 선명하다.

기본 출력 위치는 `$CODEX_HOME/generated_images/<session-id>/` 이다.
프로젝트에서 쓰는 에셋은 반드시 작업 폴더로 복사한다.

모델 검증은 원본 PNG 앞부분에서 다음 C2PA 패턴을 찾으면 된다.
잡히는 값은 `name=gpt-image`, `version=2.0` 이며 이는 모델 ID `gpt-image-2` 를 뜻한다.

    dname(.)gpt-image.{0,2}version.(\d\.\d)

### 여러 장을 이어서 만들 때

| 규칙 | 처리 |
|---|---|
| 한 호출 한 장 | 한 번에 여러 장을 요구하지 않는다. 실패 지점을 특정할 수 없다 |
| 진행 기록 | 항목별 상태를 파일로 남기고 중단되면 남은 것부터 이어서 한다 |
| 사용량 한도 | 한도 메시지는 실패가 아니다. 대기로 남기고 멈춘 뒤 나중에 재개한다 |
| 산출 검증 | 파일 존재만으로 성공 처리하지 않는다. 10KB 미만이면 실패로 본다 |
| 시간 상한 | 한 장에 8분을 넘기면 중단하고 다음으로 넘어간다 |
| 화풍 고정 | 공통 화풍 문장을 항목마다 반복해 넣고 기준 이미지는 `-i` 로 함께 넘긴다 |
| 기존 자산 | 사람이 올려 둔 이미지를 덮어쓰기 전에 먼저 묻는다. 신규 생성에는 해당 없다 |

한도 판정에 쓰는 표현: `rate limit`, `usage limit`, `quota`, `429`, `too many requests`,
`insufficient_quota`.

### 문서 산출물에 이미지를 넣을 때

문서는 내장 docx / pptx / xlsx 스킬을 거쳐 만든다. 라이브러리를 직접 호출해 찍어내지 않는다.
표지 삽화, 아이콘, 연출 이미지 같은 회화형 요소는 위 경로로 먼저 생성하고 그 PNG 를 넣는다.
이미지를 넣을 수 없다고 말하거나 빈 자리로 두지 않는다.

| 항목 | 기준 |
|---|---|
| 한글 폰트 | `Malgun Gothic` 처럼 그 PC 에 실제로 있는 폰트를 지정한다. 없는 폰트를 지정하면 렌더에서 글자가 네모로 깨진다 |
| 슬라이드 불릿 | 슬라이드당 5개 이하 |
| 글자 크기 | 본문 14pt 이상, 제목 24pt 이상 |
| 겹침 | 텍스트 겹침과 상자 밖 넘침을 두지 않는다 |
| 시각 요소 | 슬라이드마다 이미지, 차트, 아이콘, 도형 중 하나를 둔다 |
| 색 배분 | 지배색 하나가 60~70%. 보조색 1~2개, 강조색 1개 |
| 자기 검토 | 완성 파일을 `soffice --headless --convert-to png` 로 렌더해 눈으로 확인한다 |

색, 폰트, 로고는 프로젝트의 비주얼 작업 지침을 따른다. 문서마다 새로 고르지 않는다.
렌더가 실패하면 LibreOffice 가 없는 것이다. 설정 도우미를 `/docs` 로 실행하면 설치한다.

### PowerShell 5.1 함정

- ErrorActionPreference 가 Stop 인 상태에서 codex 가 시작 배너를 stderr 로 출력하는 순간
  실행이 중단된다. codex 호출 구간만 Continue 로 낮춘다.
- 네이티브 명령 인자에 큰따옴표를 넣으면 PowerShell 5.1 이 인자를 쪼갠다.
  프롬프트에 큰따옴표를 쓰지 않는다. cmd 에서는 해당 없음.
- `.ps1` 은 UTF-8 BOM + CRLF, 한글 `.cmd` 는 CP949 + CRLF 로 저장한다.

### 문제 진단

생성이 실패하면 Codex 세션 롤아웃 로그에 실제 도구 호출과 반환 이미지가 남아 있다.

    ~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl

### 적용하지 않는 경우

- 기존 이미지의 편집, 크롭, 리사이즈만 필요한 경우
- 도형, 다이어그램, 차트, 와이어프레임처럼 SVG 나 HTML/CSS 로 만드는 편이 정확한 경우
- 저장소에 이미 있는 SVG 벡터 아이콘 세트를 확장하는 경우

ROHAN3-POLICY-END

rem ============================================================================
rem  아래는 Claude 스킬 본문 구간입니다.
rem  install_skill_files 의 PowerShell 이 이 파일을 코드페이지 949 로 읽어
rem  ROHAN3-SKILL-BEGIN 과 ROHAN3-SKILL-END 사이를 SKILL.md 로 씁니다.
rem  Cowork 업로드용 zip 도 같은 내용으로 만들어집니다.
rem ============================================================================
ROHAN3-SKILL-BEGIN
---
name: rohan3-image-policy
description: 로한3 기획 작업에서 이미지, 아이콘, 일러스트, 텍스처, 스프라이트, 목업, 문서 표지 삽화가 필요할 때 사용한다. 사용자에게 이미지 파일을 요청하거나 이미지 생성 기능이 없다고 답하지 않고, 이 스킬의 절차로 Codex 의 gpt-image-2 를 호출해 직접 생성한다. Use whenever raster artwork is needed for Rohan3 planning documents, instead of asking the user to supply a file or leaving a placeholder.
---

# 로한3 이미지 생성 규칙

새 래스터 이미지가 필요하면 사용자에게 파일을 요청하지 않는다. Codex 의 내장 이미지
생성 도구(gpt-image-2)로 직접 만든다. OpenAI API 키를 쓰지 않고, 발급을 제안하지도 않는다.

## 적용 대상

아이콘, 일러스트, 텍스처, 스프라이트, 목업, 배너, 문서 표지 삽화, 빈 화면 그림 등
손으로 그려야 하는 모든 회화형 래스터 이미지.

## 적용하지 않는 경우

| 상황 | 처리 |
|---|---|
| 단색 도형, 그라디언트, 라운드 박스 | SVG 나 HTML/CSS 로 만든다 |
| 구조도, 흐름도, 차트, 와이어프레임 | 도식 도구나 코드로 만든다 |
| 기존 이미지의 편집, 크롭, 리사이즈만 필요 | 생성하지 않는다 |
| 기존 SVG 아이콘 세트 확장 | 벡터로 이어 그린다 |

## 실행 전 점검

셸을 쓸 수 있는지 먼저 확인한다. 현재 세션에 Native 이미지 도구가 없다는 이유만으로
생성 불가를 선언하지 않는다.

| 순서 | 확인 | 기준 |
|---|---|---|
| 1 | codex 실행 파일 | 데스크톱 앱 바이너리를 우선한다. `%LOCALAPPDATA%\OpenAI\Codex\bin\<hash>\codex.exe`. 없으면 PATH 의 `codex`. npm 판에는 내장 이미지 도구가 없을 수 있다 |
| 2 | `codex exec --help` | 이 버전이 지원하는 플래그만 쓴다 |
| 3 | `codex login status` | 로그인이 없으면 멈추고 `codex login` 을 안내한다. API 키를 요구하지 않는다 |
| 4 | imagegen 스킬 | `%USERPROFILE%\.codex\skills\.system\imagegen\SKILL.md` |

## 실행

    codex exec -s workspace-write --skip-git-repo-check -C <출력폴더> "<프롬프트>"

| 플래그 | 용도 |
|---|---|
| `-s`, `--sandbox` | `read-only` / `workspace-write` / `danger-full-access` |
| `-C`, `--cd` | 작업 루트 지정. 생성물을 여기로 모은다 |
| `-i`, `--image` | 참고 이미지 첨부. 여러 번 반복한다 |
| `--skip-git-repo-check` | Git 저장소 밖에서 실행 허용 |
| `-o`, `--output-last-message` | 마지막 메시지를 파일로 받아 생성 경로를 회수한다 |

`--full-auto` 는 폐기 예정이며 최신 버전에 없다. `--help` 로 확인되지 않은 플래그를 쓰지 않는다.
프롬프트 안에 큰따옴표를 넣지 않는다. PowerShell 5.1 이 인자를 쪼갠다.

## 프롬프트 서식

프롬프트 첫 토큰은 `$imagegen` 이다.

    $imagegen
    Use case: logo-brand | stylized-concept | product-mockup | ui-mockup | illustration-story
    Asset type: 어디에 쓰이는 에셋인지
    Primary request: 핵심 요청
    Subject: 주요 대상
    Style/medium: 화풍과 매체
    Scene/backdrop: 배경
    Composition/framing: 구도
    Color: 색 방향
    Constraints: 반드시 지킬 것
    Avoid: 금지 요소

이미지 안에 글자를 넣게 하지 않는다. 라벨은 문서나 코드로 나중에 얹는다.
화풍 기준 이미지가 로컬에 있으면 글로 설명하지 말고 `-i` 로 첨부한다. 재현도가 훨씬 높다.

## 여러 장을 만들 때

| 규칙 | 처리 |
|---|---|
| 한 호출 한 장 | 한 번에 여러 장을 요구하지 않는다. 실패 지점을 특정할 수 없다 |
| 진행 기록 | 항목별 상태를 파일로 남기고 중단되면 남은 것부터 이어서 한다 |
| 사용량 한도 | 한도 메시지는 실패가 아니다. 대기로 남기고 멈춘 뒤 나중에 재개한다 |
| 산출 검증 | 파일 존재만으로 성공 처리하지 않는다. 10KB 미만이면 실패로 본다 |
| 시간 상한 | 한 장에 8분을 넘기면 중단하고 다음으로 넘어간다 |
| 화풍 고정 | 공통 화풍 문장을 항목마다 반복해 넣는다 |
| 기존 자산 | 사람이 올려 둔 이미지를 덮어쓰기 전에 먼저 묻는다. 신규 생성에는 해당 없다 |

한도 판정에 쓰는 표현: `rate limit`, `usage limit`, `quota`, `429`, `too many requests`,
`insufficient_quota`.

## 산출물 취급

| 규칙 | 이유 |
|---|---|
| 원본을 `*_original_c2pa.png` 로 보존한다 | 리사이즈하면 C2PA 서명이 지워진다 |
| 규격본은 `*_WxH.png` 로 따로 만든다 | 원본과 용도를 구분한다 |
| 기본 출력 위치에서 작업 폴더로 복사한다 | 기본 위치는 `$CODEX_HOME/generated_images/<session-id>/` |
| 모델 확인은 원본 PNG 앞부분에서 한다 | `name=gpt-image`, `version=2.0` 이면 모델 ID `gpt-image-2` |

내장 이미지 도구는 출력 크기 인자를 받지 않는다. 요청 크기와 다르면 로컬에서 리사이즈한다.
아이콘 용도는 축소가 오히려 선명하다.

## 문서에 넣을 때

문서는 docx / pptx / xlsx 스킬을 거쳐 만들고, 삽화는 위 경로로 먼저 생성해 PNG 로 넣는다.
이미지를 넣을 수 없다고 말하거나 빈 자리로 두지 않는다.

| 항목 | 기준 |
|---|---|
| 한글 폰트 | `Malgun Gothic` 처럼 그 PC 에 실제로 있는 폰트를 지정한다 |
| 슬라이드 불릿 | 슬라이드당 5개 이하 |
| 글자 크기 | 본문 14pt 이상, 제목 24pt 이상 |
| 겹침 | 텍스트 겹침과 상자 밖 넘침을 두지 않는다 |
| 시각 요소 | 슬라이드마다 이미지, 차트, 아이콘, 도형 중 하나를 둔다 |
| 색 배분 | 지배색 하나가 60~70%. 보조색 1~2개, 강조색 1개 |
| 자기 검토 | 완성 파일을 `soffice --headless --convert-to png` 로 렌더해 눈으로 확인한다 |

렌더가 실패하면 LibreOffice 가 없는 것이다. 설정 도우미를 `/docs` 로 실행하면 설치한다.

## Cowork 에서

Cowork 세션 자체는 클라우드 샌드박스에서 돌고 그 안에서는 OpenAI 인증 도메인에 나가지
못한다. 샌드박스 안에 codex 를 설치해 로그인하는 경로를 시도하지 않는다.

| 순서 | 경로 | 조건 |
|---|---|---|
| 1 | 데스크톱 브리지의 로컬 셸 도구로 사용자 PC 의 codex 호출 | 데스크톱 앱 연결 + 로컬 셸 사용 가능 |
| 2 | 사용자가 Claude Code 에서 직접 생성 | 1번 통로가 없을 때 |

1번이 되는지는 추측하지 않고 위 실행 전 점검을 실제로 돌려 확인한다.
생성물은 사용자 PC 에 남으므로 문서에 넣으려면 회수 절차까지 마쳐야 한다.

## Fallback 조건

셸 부재, 실행 파일 접근 불가, 기존 인증 사용 불가, `$imagegen` 호출 실패, 결과 회수 불가
중 하나가 실제로 확인된 경우에만 생성을 포기한다. 이때 점검한 경로와 명령, 실패한 단계와
오류를 기록하고, 사용자가 그대로 실행할 수 있는 완성된 명령과 프롬프트를 함께 준다.
ROHAN3-SKILL-END

rem ============================================================================
rem  아래는 문서 렌더 확인용 파이썬 구간입니다.
rem  run_doc_smoke_test 가 이 구간을 꺼내 UTF-8 로 저장하고 실행합니다.
rem ============================================================================
ROHAN3-DOCTEST-BEGIN
import sys

from pptx import Presentation
from pptx.util import Pt

path = sys.argv[1]
prs = Presentation()
slide = prs.slides.add_slide(prs.slide_layouts[0])
slide.shapes.title.text = "한글 렌더 확인"
slide.placeholders[1].text = "Malgun Gothic / 0123456789 / ABC / 로한3 기획"

for shape in slide.shapes:
    if not shape.has_text_frame:
        continue
    for para in shape.text_frame.paragraphs:
        for run in para.runs:
            run.font.name = "Malgun Gothic"
            run.font.size = Pt(28)

prs.save(path)
print("saved")
ROHAN3-DOCTEST-END

ROHAN3-MASTER-SETUP-BEGIN
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
$Utf8 = New-Object Text.UTF8Encoding($false, $true)
$SetupVersion = '7.2'
$script:RuntimeOnly = $false
$script:AutomaticMode = $false
$script:LastChangeCount = 0
$DefaultRepository = 'rohan3master/rohan3master'
$RootNames = @('AGENTS.md','CLAUDE.md','GEMINI.md','로한3_프로젝트_마스터_지침.md','기획서 비주얼 작업 지침.md')
$Begin = '## BEGIN ROHAN3-MASTER-ROUTER'
$End = '## END ROHAN3-MASTER-ROUTER'
$Writes = New-Object Collections.Generic.List[object]
$BackupRows = New-Object Collections.Generic.List[object]

function Read-Text([string]$Path) { [IO.File]::ReadAllText($Path, $Utf8) }
function Hash-Bytes([byte[]]$Bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-','').ToLowerInvariant() } finally { $sha.Dispose() }
}
function Hash-File([string]$Path) { Hash-Bytes ([IO.File]::ReadAllBytes($Path)) }
function Full-Path([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path -notmatch '^(?:[A-Za-z]:\\|\\\\[^\\]+\\[^\\]+\\)') { throw "완전한 경로가 필요합니다: $Path" }
    [IO.Path]::GetFullPath($Path).TrimEnd('\')
}
function Inside([string]$Path, [string]$Parent) {
    ($Path -ieq $Parent) -or $Path.StartsWith($Parent + '\',[StringComparison]::OrdinalIgnoreCase)
}
function No-Reparse([string]$Path) {
    $cursor = $Path
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "연결 경로는 직접 실제 폴더로 바꿔 실행하세요: $cursor" }
        }
        $next = Split-Path -Parent $cursor
        if ($next -eq $cursor) { break }
        $cursor = $next
    }
}
function Check-Target([string]$Path, [string]$Source) {
    $p = Full-Path $Path
    if ((Inside $p $Source) -or (Inside $Source $p)) { throw "기준 폴더와 설정 경로가 겹칩니다: $p" }
    if ($p -ieq ([IO.Path]::GetPathRoot($p).TrimEnd('\'))) { throw '드라이브 최상위 경로 금지' }
    No-Reparse $p
    $p
}
function Bundle([string]$Source) {
    $sourceRoot = Full-Path $Source
    No-Reparse $sourceRoot
    $paths = New-Object Collections.Generic.List[string]
    foreach ($name in $RootNames) {
        $p = Join-Path $sourceRoot $name
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw "배포 파일 누락: $name" }
        $paths.Add($name)
    }
    $kb = Join-Path $sourceRoot 'RH3_MASTER'
    foreach ($name in @('RH3-MG-000_INDEX.md','RH3-MG-001_CORE.md','RH3-MG-002_SECTION_MAP.md','RH3-MG-003_MANIFEST.md','RH3-MG-900_GLOSSARY.md')) {
        if (-not (Test-Path -LiteralPath (Join-Path $kb $name) -PathType Leaf)) { throw "L2 파일 누락: $name" }
    }
    $entry = Read-Text (Join-Path $sourceRoot '로한3_프로젝트_마스터_지침.md')
    $vm = [regex]::Match($entry,'(?m)^version:\s*"?(\d+\.\d+)"?\s*$')
    if (-not $vm.Success -or $entry -notmatch 'compatibility-entry') { throw '현재 모듈형 호환 진입점과 버전을 확인할 수 없습니다.' }
    $version = $vm.Groups[1].Value
    $kbFiles = @(Get-ChildItem -LiteralPath $kb -File -Recurse -Force)
    $active = @()
    foreach ($f in $kbFiles) {
        No-Reparse $f.FullName
        $rel = $f.FullName.Substring($kb.Length+1).Replace('\','/')
        if ($rel -match '(^|/)(history|backup|백업)/|_백업|\.bak|\.zip$') { continue }
        if ($rel -notmatch '^(RH3-MG-[^/]+\.md|modules/RH3-MG-[^/]+\.md|support/(data|abuse|metrics|release|qa)/RH3-MG-[^/]+\.md)$') {
            throw "현재 L2의 지원되지 않는 배치입니다. 관리자 확인 필요: $rel"
        }
        $text = Read-Text $f.FullName
        if ($text.Length -eq 0) { throw "빈 L2 파일: $rel" }
        $m = [regex]::Match($text,'L2 Set(?: Version)?\s*(?:\|\s*|:\s*)?(\d+\.\d+)')
        if (-not $m.Success -or $m.Groups[1].Value -ne $version) { throw "L2 버전 혼합 또는 누락: $rel" }
        $active += $rel
        $paths.Add('RH3_MASTER/' + $rel)
    }
    $manifest = Read-Text (Join-Path $kb 'RH3-MG-003_MANIFEST.md')
    $mapped = @([regex]::Matches($manifest,'(?m)^\| \[[^\]]+\]\(([^)]+\.md)\)') | ForEach-Object { $_.Groups[1].Value })
    $expected = @($active | Where-Object { $_ -ne 'RH3-MG-003_MANIFEST.md' })
    if ($mapped.Count -ne (@($mapped | Select-Object -Unique)).Count -or @(Compare-Object $mapped $expected).Count) { throw 'MANIFEST와 실제 L2 파일 목록이 다릅니다.' }
    if (-not @($active | Where-Object { $_ -like 'modules/*' }).Count) { throw '시스템 모듈이 없습니다.' }
    foreach ($rel in $paths) {
        $f = Join-Path $sourceRoot $rel
        No-Reparse $f
        $t = Read-Text $f
        if ($rel -eq '기획서 비주얼 작업 지침.md') { continue } # Contains illustrative output filenames, not KB dependencies.
        $t=[regex]::Replace($t,'(?ms)^```.*?^```[^\r\n]*','')
        foreach ($link in [regex]::Matches($t,'\[[^\]\r\n]*\]\(([^)\r\n]+)\)')) {
            $dest = $link.Groups[1].Value.Trim('<','>')
            if ($dest -match '^(https?:|mailto:|#)') { continue }
            $part = [Uri]::UnescapeDataString(($dest -split '#',2)[0])
            if (-not $part) { continue }
            $target = [IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $f) $part))
            if (-not (Inside $target $sourceRoot)) { throw "배포 밖으로 나가는 참조: $rel -> $dest" }
            if (-not (Test-Path -LiteralPath $target -PathType Leaf)) { throw "끊어진 파일 참조: $rel -> $dest" }
        }
    }
    [string[]]$ordered=$paths.ToArray()
    [Array]::Sort($ordered,[StringComparer]::Ordinal)
    $rows = @($ordered | ForEach-Object {
        $p = Join-Path $sourceRoot $_
        [pscustomobject]@{path=$_; bytes=(Get-Item -LiteralPath $p).Length; sha256=(Hash-File $p)}
    })
    $digest = Hash-Bytes ($Utf8.GetBytes((($rows | ForEach-Object { $_.path + "`t" + $_.sha256 }) -join "`n")))
    [pscustomobject]@{Source=$sourceRoot; Version=$version; Files=$rows; Digest=$digest; ModuleCount=@($active | Where-Object { $_ -like 'modules/*' }).Count; SupportCount=@($active | Where-Object { $_ -like 'support/*' }).Count}
}
function Layout([string]$Source,[string]$Profile,[string]$Local,[string]$Codex,[string]$Claude,[string]$Gemini) {
    $u = Full-Path $Profile
    $l = Full-Path $Local
    if (-not $Codex) { $Codex = Join-Path $u '.codex' }
    if (-not $Claude) { $Claude = Join-Path $u '.claude' }
    if (-not $Gemini) { $Gemini = Join-Path $u '.gemini' }
    $base = Check-Target (Join-Path $l 'Rohan3MasterSetup') $Source
    $c = Check-Target $Codex $Source
    $a = Check-Target $Claude $Source
    $g = Check-Target $Gemini $Source
    foreach ($x in @($base,$c,$a,$g)) {
        if ($x -ieq $u -or $x -ieq $l) { throw '사용자 또는 AppData 최상위는 설정 폴더로 사용할 수 없습니다.' }
    }
    $codexFile = Join-Path $c 'AGENTS.md'
    $override = Join-Path $c 'AGENTS.override.md'
    if ((Test-Path -LiteralPath $override -PathType Leaf) -and (Read-Text $override).Trim()) { $codexFile = $override }
    $geminiFile = Join-Path $g 'GEMINI.md'
    $settings = Join-Path $g 'settings.json'
    if (Test-Path -LiteralPath $settings -PathType Leaf) {
        $st = Read-Text $settings
        if ($st -match '"fileName"\s*:') {
            try { $j = $st | ConvertFrom-Json } catch { throw 'Gemini context.fileName 설정을 해석하지 못했습니다. 설정 파일은 변경하지 않았습니다.' }
            if ($j.PSObject.Properties['context'] -and $j.context.PSObject.Properties['fileName']) {
                $names = @($j.context.fileName)
                if ($names -notcontains 'GEMINI.md') {
                    $name = [string]$names[0]
                    if ($name -notmatch '^[A-Za-z0-9_.-]+\.md$') { throw 'Gemini 사용자 지정 context 파일명을 확인해 주세요.' }
                    $geminiFile = Join-Path $g $name
                }
            }
        }
    }
    [pscustomobject]@{Base=$base; Codex=$c; Targets=@(
        [pscustomobject]@{Name='Codex / ChatGPT Work local'; Path=$codexFile},
        [pscustomobject]@{Name='Claude Code'; Path=(Join-Path $a 'CLAUDE.md')},
        [pscustomobject]@{Name='Gemini CLI'; Path=$geminiFile}
    )}
}
function Router([object]$B) {
    $runner=Join-Path $env:LOCALAPPDATA 'Rohan3MasterSetup\runtime\rohan3-master-sync.cmd'
@"
$Begin
로한3(Rohan3/RH3)의 개발·기획·검토 요청에만 적용한다.
공통 기준 폴더: $($B.Source)
이 폴더의 AGENTS.md를 파일 읽기 도구로 먼저 열고 해당 규칙을 따른다.
각 새 로한3 일반 요청에서 정책을 읽기 전에 호스트의 설치된 실행기 "$runner" /agentcheck로 최신 기준을 확인한다. 자세한 기준은 AGENTS 0.2를 따른다. 같은 요청의 성공 결과를 다시 확인하지 않는다. 종료 코드 0과 latestVerified=true를 확인하고 결과의 agentsPath를 다시 읽는다. 관리자 편집 원본은 자동 교체하지 않는다.
기준은 RH3_MASTER/RH3-MG-000_INDEX.md -> RH3-MG-001_CORE.md -> 요청에 직접 관련된 모듈 순으로 읽는다. 게임 정책 전문을 전역 지침이나 메모리에 복제하지 않는다.
이 안내는 일반 작업용이다. 현재 작업 폴더가 마스터 원본 저장소의 Git 작업트리이고 마스터 정책 개정을 요청받았다면 그 작업트리의 AGENTS.md와 RH3_MASTER를 기준이자 편집 원본으로 삼고 위 기준 폴더를 편집 대상으로 쓰지 않는다.
AGENTS.md가 작업 모드와 추가 문서 로딩을 결정한다. 일반 작업은 관리자 작성규범을 요구하지 않는다. 정책 개정 요청에서만 작성규범의 존재를 확인하고 전체를 읽는다.
이 안내의 파일 경로는 위 기준 폴더에 연결한다. 산출물은 현재 과업의 작업 폴더에 저장한다.
버전은 현재 INDEX에서 확인한다. 이전 대화·자동 메모리·백업·이력·업로드 사본을 현재 정책으로 쓰지 않는다. 다른 폴더의 기준과 버전이 다르면 혼합하지 말고 차이를 알린다.
폴더에 접근할 수 없으면 해당 폴더 연결이나 접근 허용이 필요하다고 알리고, 읽지 않은 정책을 확정하지 않는다. 경로를 적은 것만으로 접근 권한이 생기지 않는다.
$End
"@
}
function Plan-Write([string]$Path,[byte[]]$Bytes,[string]$Source) {
    $p = Check-Target $Path $Source
    $exists = Test-Path -LiteralPath $p
    $old = $null
    if ($exists) {
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw "파일 대신 폴더가 있습니다: $p" }
        if ((Get-Item -LiteralPath $p -Force).IsReadOnly) { throw "읽기 전용 설정 파일: $p" }
        $old = [IO.File]::ReadAllBytes($p)
        if ((Hash-Bytes $old) -eq (Hash-Bytes $Bytes)) { return }
    }
    $Writes.Add([pscustomobject]@{Path=$p; New=$Bytes; Old=$old; Existed=$exists})
}
function Plan-Text([string]$Path,[string]$Text,[string]$Source) {
    Plan-Write $Path ($Utf8.GetBytes($Text.Replace("`r`n","`n").Replace("`n","`r`n"))) $Source
}
function Plan-Router([object]$B,[object]$L) {
    $block = (Router $B).TrimEnd()
    foreach ($target in $L.Targets) {
        $cur = ''
        $bom = $false
        if (Test-Path -LiteralPath $target.Path -PathType Leaf) {
            $raw = [IO.File]::ReadAllBytes($target.Path)
            $bom = $raw.Length -ge 3 -and $raw[0] -eq 239 -and $raw[1] -eq 187 -and $raw[2] -eq 191
            $cur = Read-Text $target.Path
        }
        $bs = [regex]::Matches($cur,[regex]::Escape($Begin))
        $es = [regex]::Matches($cur,[regex]::Escape($End))
        if ($bs.Count -ne $es.Count -or $bs.Count -gt 1 -or ($bs.Count -eq 1 -and $bs[0].Index -ge $es[0].Index)) { throw "설정 표시 경계가 손상됐습니다: $($target.Path)" }
        if ($bs.Count -eq 1) {
            $new = $cur.Substring(0,$bs[0].Index) + $block + $cur.Substring($es[0].Index + $End.Length)
        } else { $new = $block + "`r`n`r`n" + $cur }
        # Keep all pre-existing bytes outside the managed block, including newlines and BOM.
        $bytes = $Utf8.GetBytes($new)
        if ($bom) { $bytes = [byte[]](@(239,187,191) + $bytes) }
        Plan-Write $target.Path $bytes $B.Source
    }
}
function Plan-CodexLimit([object]$B,[object]$L) {
    $p = Join-Path $L.Codex 'config.toml'
    $t = ''
    if (Test-Path -LiteralPath $p) { $t = Read-Text $p }
    $i = [regex]::Match($t,'(?m)^\s*\[')
    $head = $t
    $tail = ''
    if ($i.Success) { $head=$t.Substring(0,$i.Index); $tail=$t.Substring($i.Index) }
    $m = [regex]::Match($head,'(?m)^project_doc_max_bytes\s*=\s*(\d+)\s*(?:#[^\r\n]*)?$')
    if ($head -match '(?m)^\s*project_doc_max_bytes\s*=' -and -not $m.Success) { throw 'Codex 문서 크기 설정을 안전하게 해석할 수 없습니다.' }
    $globalSize = 0
    $planned = @($Writes | Where-Object { $_.Path -ieq $L.Targets[0].Path })
    if ($planned.Count) { $globalSize = $planned[0].New.Length } elseif (Test-Path -LiteralPath $L.Targets[0].Path) { $globalSize=(Get-Item -LiteralPath $L.Targets[0].Path).Length }
    $required = [int]([Math]::Ceiling(($globalSize + (Get-Item -LiteralPath (Join-Path $B.Source 'AGENTS.md')).Length + 8192)/32768)*32768)
    $limit = 32768
    if ($m.Success) { $limit=[long]$m.Groups[1].Value }
    if ($limit -ge $required) { return }
    if ($m.Success) {
        $value = $m.Groups[1]
        $head = $head.Substring(0,$value.Index)+$required+$head.Substring($value.Index+$value.Length)
    } else { $head = 'project_doc_max_bytes = '+$required+"`r`n"+$head }
    Plan-Write $p ($Utf8.GetBytes($head+$tail)) $B.Source
}
function Commit-Writes([object]$B,[object]$L) {
    # All content/path/marker checks finish before the first configuration change.
    foreach ($w in $Writes) {
        if ($w.Existed) {
            if (-not (Test-Path -LiteralPath $w.Path) -or (Hash-File $w.Path) -ne (Hash-Bytes $w.Old)) { throw "다른 프로그램이 설정을 바꿨습니다. 다시 실행하세요: $($w.Path)" }
        } elseif (Test-Path -LiteralPath $w.Path) { throw "새 설정 경로가 이미 사용 중입니다: $($w.Path)" }
    }
    $backupDir = Join-Path $L.Base ('backups/'+(Get-Date -Format 'yyyyMMdd-HHmmss-ffff')+'-'+[Guid]::NewGuid().ToString('N'))
    foreach ($w in $Writes) {
        if ($w.Existed) {
            [void][IO.Directory]::CreateDirectory($backupDir)
            $dest=Join-Path $backupDir (($BackupRows.Count.ToString('D3'))+'-'+[IO.Path]::GetFileName($w.Path))
            [IO.File]::WriteAllBytes($dest,$w.Old)
            if ((Hash-File $dest) -ne (Hash-Bytes $w.Old)) { throw "백업 검증 실패: $dest" }
            $BackupRows.Add([pscustomobject]@{Original=$w.Path; Backup=$dest; SHA256=(Hash-File $dest)})
        }
    }
    if ($BackupRows.Count) { [IO.File]::WriteAllText((Join-Path $backupDir 'restore-map.json'),($BackupRows | ConvertTo-Json -Depth 4),$Utf8) }
    $done = New-Object Collections.Generic.List[object]
    try {
        foreach ($w in $Writes) {
            $done.Add($w)
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $w.Path))
            [IO.File]::WriteAllBytes($w.Path,$w.New)
            if ((Hash-File $w.Path) -ne (Hash-Bytes $w.New)) { throw "저장 검증 실패: $($w.Path)" }
        }
        if ($B.Files.Count) {
            $after=Bundle $B.Source
            if ($after.Digest -ne $B.Digest) { throw '설정 도중 기준 파일이 변경됐습니다.' }
        }
    } catch {
        $failure=$_.Exception.Message
        foreach ($w in $done) {
            try {
                if ($w.Existed) { [IO.File]::WriteAllBytes($w.Path,$w.Old) }
                elseif ((Test-Path -LiteralPath $w.Path -PathType Leaf) -and (Hash-File $w.Path) -eq (Hash-Bytes $w.New)) { [IO.File]::Delete($w.Path) }
            } catch { Write-Host "[복구 확인 필요] $($w.Path): $($_.Exception.Message)" }
        }
        throw "설정 실패, 변경 파일 복구 처리: $failure"
    }
}
function Project-Instructions {
@'
이 프로젝트는 로한3의 공동 개발·기획 기준을 사용한다.
연결된 기준 폴더 또는 제공된 현재 파일의 AGENTS.md를 먼저 읽는다.
로컬 호스트 명령을 실행할 수 있으면 AGENTS 0.2의 설치된 동기화 명령을 새 로한3 요청마다 한 번 실행한다. 성공 결과의 agentsPath를 다시 읽고 반환된 기준 위치를 사용한다. 같은 요청에서 다시 읽는 AGENTS는 반복 동기화하지 않는다. 호스트 접근이나 명령 실행이 없으면 최신 확인을 했다고 보고하지 않는다.
AGENTS.md -> RH3_MASTER/RH3-MG-000_INDEX.md -> RH3-MG-001_CORE.md -> 요청에 직접 관련된 모듈 순으로 확인한다.
파일 업로드 환경에서 폴더 경로가 없어졌다면 파일명으로 찾는다. 관련 모듈이 제공되지 않았으면 해당 파일이 필요하다고 알리고 내용을 추정하지 않는다.
Support·기존 항목 번호 맵·용어집·비주얼 지침은 AGENTS.md가 정한 경우에만 추가로 읽는다. 모든 자료를 기본으로 읽지 않는다.
현재 정책은 현재 모듈에서만 확인한다. 이전 대화·메모리·과거 버전·백업·변경 이유를 현재 정책으로 사용하지 않는다. 버전이 섞이면 차이를 알리고 합치지 않는다.
일반 개발·기획은 TEAM/NORMAL이다. 사용자가 마스터 정책의 변경을 명시한 경우에만 MASTER GOVERNANCE로 전환하고 로한3_마스터지침_작성규범.md를 전체 읽는다.
파일명만 알고 있거나 경로를 적었다는 이유로 읽었다고 보고하지 않는다. 실제 적용한 버전과 관련 문서를 완료 보고에 기록한다.
'@
}
function Plan-Guide([object]$B,[object]$L) {
    $dir=Join-Path $L.Base ('handoff/'+$B.Digest.Substring(0,16))
    $instructions=(Project-Instructions)+"`r`nWindows 호스트 실행 명령: `"$(Join-Path $L.Base 'runtime/rohan3-master-sync.cmd')`" /agentcheck`r`n위 명령은 연결된 Windows 호스트에서 실행한다. 클라우드 내부에서 같은 경로가 있다고 가정하지 않는다."
    Plan-Text (Join-Path $dir '프로젝트_지침.txt') $instructions $B.Source
    $guide=@"
# 로한3 공통 마스터 연결 안내

설정 도우미 v$SetupVersion / 기준 L2 Set $($B.Version)
기준 폴더: $($B.Source)
배포 검증값: $($B.Digest)

## 팀 배포와 갱신

GitHub 방식: 팀원에게 설정 CMD를 한 번 전달한다. 파일을 실행하면 메뉴 선택 없이 기본 저장소 $($DefaultRepository)의 최신 정식 Release를 비교·다운로드·검증하고 모든 AI 연결을 갱신한 뒤 자동 점검한다.
공개 저장소는 GitHub CLI 설치나 로그인 없이 최신 정식 Release를 확인한다. 공개 확인이 되지 않는 비공개 저장소만 GitHub CLI와 읽기 권한이 있는 개인 계정 로그인이 필요하다.
v7.2 최초 설정 이후에는 로컬 명령을 실행할 수 있는 AI가 새 로한3 요청에서 AGENTS 0.2를 따라 자동으로 버전을 확인한다. 원래 다운로드한 CMD는 보관하지 않아도 된다. 실행기는 $($L.Base)\runtime\rohan3-master-sync.cmd에 설치한다.
자동 확인은 메뉴·추가 설치·로그인을 시작하지 않는다. 인증 만료나 실행기 최소 버전 오류가 실제로 있을 때만 설정 CMD를 다시 실행한다. 웹 업로드만 가능한 환경에는 이 자동 확인이 적용되지 않는다.
기준 위치는 사용자 LocalAppData의 Rohan3MasterSetup/library/current로 고정한다. Cowork와 로컬 ChatGPT Work에서 이 폴더를 처음 한 번 연결한다.
현재 파일과 이전 기준 백업은 별도 폴더에 있다. 이전 기준은 일반 정책 검색에 포함하지 않는다.
네트워크·인증·버전·SHA 검증 실패는 기존 기준을 유지하고 실패로 표시한다. 최신이라고 표시하지 않는다.
관리자는 원본 정책을 개정한 뒤 /release로 배포 파일을 만들고 새 버전의 GitHub Release로 게시한다. CMD 자체 업데이트가 필요하면 minimumSetupVersion 검사에서 알린다. 관리 메뉴는 /menu로만 연다.

오프라인 방식: AGENTS.md, CLAUDE.md, GEMINI.md, 로한3_프로젝트_마스터_지침.md, 기획서 비주얼 작업 지침.md, RH3_MASTER 폴더 전체, 설정 CMD를 한 폴더에 복사한 뒤 /local을 실행한다.
관리자가 정책을 직접 개정할 때만 로한3_마스터지침_작성규범.md를 추가한다.
오프라인 기준 폴더를 옮겼으면 /local을 다시 실행한다. GitHub 방식은 기준 경로가 고정되어 있다.
설치 중 기준 파일은 변경하지 않는다. 각 AI에 정책을 따로 복제하지 않고 위 폴더를 함께 참조한다.
팀원과 버전 및 배포 검증값이 같아야 같은 파일 세트다. 오프라인 복사는 자동 동기화되지 않는다.

## Claude Code / Codex / Gemini CLI

기본 실행 또는 /local 설정은 각 도구의 사용자 지침에 공통 기준 위치를 등록한다. 기존 지침·모델·로그인·권한은 유지한다.
실행 중이던 도구는 새 세션을 열어 적용한다. 아래 확인 요청으로 실제 읽은 파일을 확인한다.
다른 작업 폴더에서 파일 접근이 제한되면 앱의 추가 폴더 연결로 위 기준 폴더를 허용한다.
Claude Code는 /memory 또는 /context, Gemini CLI는 /memory show로 적용된 지침을 확인할 수 있다.
Codex는 AGENTS.override.md가 있으면 실제 우선 파일에 연결하며, 필요한 경우 문서 읽기 크기 제한만 늘린다.
사용자 지정 프로필·서버·WSL·별도 컨테이너는 각 환경의 설정이므로 이 Windows 설정과 구분한다.
AI 실행 프로그램이 없다면 해당 공식 앱/CLI 설치와 개인 계정 로그인이 필요하다. 마스터 연결 자체에는 API 키가 필요 없다.

## Claude 채팅 / Cowork

Claude 채팅과 Cowork는 이 PC의 지침 파일을 읽지 않고 claude.ai 계정의 스킬을 사용한다. 설정 CMD를 /claudeskill 옵션으로 실행하면 rohan3-master.zip 스킬을 만든다.
조직(Team / Enterprise) 계정은 소유자가 조직 설정의 플러그인 및 Skills에 이 zip을 한 번 올린다. 올리면 모든 구성원에게 기본 설치되므로, 여러 팀이 함께 쓰는 조직은 설치 방식을 설치 가능으로 바꾸고 스킬 화면의 링크를 대상 팀원에게만 전달한다. 구성원은 그 링크나 사용자 지정 > Skills > 탐색에서 한 번 추가한다. 개인 계정은 사용자 지정 > Skills의 추가 > Skill 업로드로 각자 한 번 올린다.
스킬은 요청마다 저장소의 최신 정식 Release를 직접 확인하므로 기준이 바뀌어도 다시 올리지 않는다. 계정 설정에서 코드 실행 및 파일 생성이 켜져 있어야 한다.
스킬 없이 Cowork 프로젝트에 직접 연결하려면 프로젝트의 컨텍스트에서 위 로컬 기준 폴더를 추가하고, 프로젝트 지침에 이 폴더의 프로젝트_지침.txt 내용을 넣는다.
과업의 작업 폴더가 다르면 기준 폴더와 작업 폴더를 모두 연결한다. 정책 파일 경로만 적어서는 파일 접근이 생기지 않는다.
이 설정기는 Cowork 계정의 프로젝트·메모리를 직접 바꾸지 않는다. 로컬 Claude Code 지침 설치와 프로젝트 연결은 별도다.

## ChatGPT / ChatGPT Work

로컬 프로젝트를 사용하는 Work 환경에서는 기준 폴더를 프로젝트에 연결한다. 다른 작업 폴더에서 작업하면 두 폴더를 함께 연결한다.
웹 ChatGPT 프로젝트는 로컬 폴더 경로만으로 파일을 읽지 못한다. 프로젝트 지침과 현재 필요한 파일을 프로젝트 Sources에 추가한다.
일반 웹 채팅과 로컬 Work의 연결 상태는 서로 다르다. 파일 업로드 사본은 갱신 시 이전 버전을 제거하고 새 파일로 교체한다.

## Gemini 웹

Gem을 만들거나 편집하고 프로젝트_지침.txt 내용을 Instructions에 넣는다. Knowledge에는 현재 필요한 파일을 추가한다.
Gemini CLI의 GEMINI.md 설치가 웹 Gem의 계정 설정을 바꾸지는 않는다. 파일 업로드 또는 사용자가 연결한 Drive 파일이 필요하다.

## 파일 업로드 환경

추가 기능 /pack에서 주제를 지정하면 정책을 요약하지 않은 업로드 자료를 만든다. 기본 실행에는 주제 선택이 필요하지 않다.
전체 기준을 한 파일로 합치지 않는다. AGENTS·INDEX·CORE와 선택한 모듈만 포함하며 필요한 Support 항목과 비주얼 지침을 선택할 수 있다.
생성된 files 폴더의 개별 파일을 업로드한다. GitHub Release ZIP 전체를 웹 프로젝트에 업로드하지 않는다.
제품·요금제별 파일 한도를 넘으면 관련 주제만 골라 묶음을 다시 만들거나 로컬 폴더를 연결하는 환경을 쓴다.
이전 백업·작업기록·기존 설치 압축본은 업로드하지 않는다. 최신 정책과 다른 과거 프로젝트 기억도 현재 기준으로 쓰지 않도록 확인한다.

## 실제 연결 확인 요청

현재 로한3 기준을 읽고 L2 Set Version과 읽은 파일명을 알려줘. 강화 파손 구조를 확인하되 관련 없는 시스템이나 백업은 읽지 마.

정상 경로: AGENTS -> INDEX -> CORE -> 강화 모듈. 모듈은 INDEX에서 선택한다.
설정 파일 저장 성공과 실제 AI의 읽기 성공을 구분한다. 로그인·클라우드 연결·응답 품질은 위 요청으로 해당 앱에서 확인한다.

## 공식 근거

- Codex: https://learn.chatgpt.com/docs/agent-configuration/agents-md
- ChatGPT 프로젝트: https://learn.chatgpt.com/docs/projects
- Claude Code: https://code.claude.com/docs/en/memory
- Cowork: https://support.claude.com/en/articles/14116274-organize-your-tasks-with-projects-in-claude-cowork
- Gemini CLI: https://geminicli.com/docs/cli/gemini-md/
- Gemini Gem: https://support.google.com/gemini/answer/15146780
"@
    Plan-Text (Join-Path $dir '설정_안내.md') $guide $B.Source
    $dir
}
function Setup([object]$B,[object]$L) {
    if ($RuntimeOnly) { Runtime-State $B $L; return }
    if ($AutomaticMode) { Write-Host '[2/3] AI 연결 지침과 앱별 안내를 적용합니다.' }
    $Writes.Clear(); $BackupRows.Clear()
    Plan-Router $B $L
    Plan-Runtime $B $L
    Plan-CodexLimit $B $L
    $guide=Plan-Guide $B $L
    $syncMode='offline'
    if ($B.Source -ieq (Join-Path $L.Base 'library/current')) { $syncMode='github' }
    $state=[ordered]@{SetupVersion=$SetupVersion; Source=$B.Source; L2SetVersion=$B.Version; Digest=$B.Digest; Files=$B.Files; Targets=$L.Targets; Guide=$guide; SyncMode=$syncMode;RuntimeSHA256=(Hash-File $env:RH3_SETUP_SELF);CloudStatus='프로젝트 연결 또는 파일 업로드 필요'}
    Plan-Text (Join-Path $L.Base 'current.json') ($state | ConvertTo-Json -Depth 8) $B.Source
    Commit-Writes $B $L
    $script:LastChangeCount=$Writes.Count
    if ($AutomaticMode) { return }
    foreach ($target in $L.Targets) { Write-Host "[저장 확인] $($target.Name): $($target.Path)" }
    Write-Host "[기준] L2 Set $($B.Version) / 모듈 $($B.ModuleCount) / Support $($B.SupportCount)"
    Write-Host "[SHA-256] $($B.Digest)"
    Write-Host "[변경 파일] $($Writes.Count) / 기존 파일 백업 $($BackupRows.Count)"
    Write-Host "[앱 연결 필요] Cowork / ChatGPT 프로젝트 / Gemini 웹"
    Write-Host "[안내] $(Join-Path $guide '설정_안내.md')"
    Write-Host 'AI 프로그램 설치·로그인·프로젝트 연결과 실제 읽기 성공은 별도로 확인하세요.'
}
function Check([object]$B,[object]$L,[switch]$Quiet) {
    $ok=$true
    $block=(Router $B).TrimEnd()
    foreach ($target in $L.Targets) {
        $currentText=''
        if (Test-Path -LiteralPath $target.Path -PathType Leaf) { $currentText=Read-Text $target.Path }
        if ($currentText.Contains($block) -and [regex]::Matches($currentText,[regex]::Escape($Begin)).Count -eq 1 -and [regex]::Matches($currentText,[regex]::Escape($End)).Count -eq 1) {
            if (-not $Quiet) { Write-Host "[연결 지침 일치] $($target.Name)" }
        } else { Write-Host "[갱신 필요] $($target.Name)"; $ok=$false }
    }
    $state=Join-Path $L.Base 'current.json'
    if (Test-Path -LiteralPath $state) {
        $saved=Read-Text $state | ConvertFrom-Json
        if ($saved.Source -ine $B.Source -or $saved.Digest -ne $B.Digest) { Write-Host '[갱신 필요] 기준 위치 또는 파일 검증값이 설치 기록과 다릅니다.'; $ok=$false }
        $runner=Join-Path $L.Base 'runtime/rohan3-master-sync.cmd'
        if (-not $saved.PSObject.Properties['RuntimeSHA256'] -or -not (Test-Path -LiteralPath $runner -PathType Leaf)) { Write-Host '[갱신 필요] 자동 확인 실행기'; $ok=$false }
        elseif ((Hash-File $runner) -ne $saved.RuntimeSHA256) { Write-Host '[갱신 필요] 자동 확인 실행기 검증값'; $ok=$false }
    } else { Write-Host '[미설정] 설치 기록 없음'; $ok=$false }
    $Writes.Clear()
    Plan-CodexLimit $B $L
    if ($Writes.Count) { Write-Host '[갱신 필요] Codex 문서 읽기 크기 제한'; $ok=$false }
    $Writes.Clear()
    if (-not $Quiet) {
        Write-Host "[현재 기준] $($B.Version) / $($B.Files.Count)개 / $($B.Digest)"
        Write-Host '[별도 확인] 실행 중인 앱의 새 세션, 로그인, 폴더 접근 및 웹 프로젝트 연결'
    }
    $ok
}
function Pack([object]$B,[object]$L) {
    $index=Read-Text (Join-Path $B.Source 'RH3_MASTER/RH3-MG-000_INDEX.md')
    $mods=@([regex]::Matches($index,'(?m)^\| (\d+) \| \[([^\]]+)\]\((modules/[^)]+)\)') | ForEach-Object { [pscustomobject]@{Code=$_.Groups[1].Value; Title=$_.Groups[2].Value; Path=$_.Groups[3].Value} })
    foreach ($m in $mods) { Write-Host "$($m.Code) : $($m.Title)" }
    $answer=Read-Host '필요한 주제 번호를 쉼표로 입력 (예: 220,600 / 빈 입력은 취소)'
    if (-not $answer.Trim()) { return }
    $codes=@($answer -split '[,;\s]+' | Where-Object { $_ } | Select-Object -Unique)
    $selected=@()
    foreach ($code in $codes) {
        $hit=@($mods | Where-Object { $_.Code -eq $code })
        if ($hit.Count -ne 1) { throw "주제 번호를 확인해 주세요: $code" }
        $selected += $hit[0]
    }
    $supportAnswer=Read-Host '필요한 지원 내용 (data,abuse,metrics,release,qa / 필요 없으면 Enter)'
    $types=@($supportAnswer -split '[,;\s]+' | Where-Object { $_ } | Select-Object -Unique)
    foreach ($type in $types) { if ($type -notin @('data','abuse','metrics','release','qa')) { throw "지원 내용 이름 오류: $type" } }
    $visual=Read-Host '문서·PPT·이미지 제작용 비주얼 지침도 포함할까요? (Y / Enter는 생략)'
    $base=Join-Path $L.Base ('exports/'+$B.Digest.Substring(0,16)+'/'+[Guid]::NewGuid().ToString('N'))
    $files=Join-Path $base 'files'
    $Writes.Clear(); $BackupRows.Clear()
    $relPaths=@('AGENTS.md','RH3_MASTER/RH3-MG-000_INDEX.md','RH3_MASTER/RH3-MG-001_CORE.md')
    $backlogRel='RH3_MASTER/RH3-MG-004_BACKLOG.md'
    if (Test-Path -LiteralPath (Join-Path $B.Source $backlogRel) -PathType Leaf) { $relPaths+=$backlogRel }
    $relPaths+=@($selected | ForEach-Object { 'RH3_MASTER/'+$_.Path })
    if ($visual -ieq 'Y') { $relPaths+='기획서 비주얼 작업 지침.md' }
    foreach ($rel in $relPaths) { Plan-Write (Join-Path $files ([IO.Path]::GetFileName($rel))) ([IO.File]::ReadAllBytes((Join-Path $B.Source $rel))) $B.Source }
    foreach ($m in $selected) {
        $text=Read-Text (Join-Path $B.Source ('RH3_MASTER/'+$m.Path))
        foreach ($type in $types) {
            $pattern='\]\(\.\./(support/'+$type+'/[^)#]+)#(system-[^)]+)\)'
            $matches=[regex]::Matches($text,$pattern)
            if (-not $matches.Count) { Write-Host "[해당 지원 링크 없음] $($m.Title) / $type"; continue }
            foreach ($match in $matches) {
                $rel=$match.Groups[1].Value; $anchor=$match.Groups[2].Value
                $support=Read-Text (Join-Path $B.Source ('RH3_MASTER/'+$rel))
                $start=[regex]::Match($support,'(?m)^<a id="'+[regex]::Escape($anchor)+'"></a>')
                if (-not $start.Success) { throw "지원 항목을 찾을 수 없습니다: $rel#$anchor" }
                $rest=$support.Substring($start.Index)
                $next=[regex]::Match($rest.Substring($start.Length),'(?m)^<a id="system-[^"]+"></a>')
                if ($next.Success) { $rest=$rest.Substring(0,$start.Length+$next.Index) }
                $excerpt="# $($m.Title) - $type`r`n`r`n"+"L2 Set Version: $($B.Version)`r`n"+"원본: RH3_MASTER/$rel#$anchor`r`n`r`n"+$rest
                Plan-Text (Join-Path $files ("SUPPORT-$($m.Code)-$type.md")) $excerpt $B.Source
            }
        }
    }
    Plan-Text (Join-Path $base '프로젝트_지침.txt') (Project-Instructions) $B.Source
    $listing=@($Writes | Where-Object { Inside $_.Path $files } | ForEach-Object { [pscustomobject]@{File=[IO.Path]::GetFileName($_.Path); SHA256=(Hash-Bytes $_.New)} })
    Plan-Text (Join-Path $base 'PACKAGE.json') (@{L2SetVersion=$B.Version; SourceDigest=$B.Digest; Topics=$codes; Files=$listing} | ConvertTo-Json -Depth 6) $B.Source
    Commit-Writes $B $L
    Write-Host "[업로드 자료] $files"
    Write-Host "[파일 수] $($listing.Count)개. 현재 제품의 업로드 한도를 확인하세요."
    Write-Host 'files 안의 개별 파일을 업로드하고 프로젝트_지침.txt를 지침에 넣으세요. 이전 사본은 교체하세요.'
    Write-Host 'INDEX·CORE와 같이 TODO·작업 항목 목록도 항상 포함됩니다. 선택한 주제 밖의 항목은 반영 위치만 가리킵니다.'
}
# Optional transport adapter. The shared knowledge files remain product-neutral.
function Ensure-GitHub([object]$L) {
    $gh=Get-Command gh.exe -ErrorAction SilentlyContinue
    if (-not $gh) {
        $winget=Get-Command winget.exe -ErrorAction SilentlyContinue
        if (-not $winget) { throw 'GitHub CLI가 없습니다. https://cli.github.com 에서 설치한 후 다시 실행하세요. 기존 기준은 유지합니다.' }
        Write-Host '[준비] GitHub CLI를 설치합니다. 최초 실행에만 필요합니다.'
        $work=Join-Path $L.Base 'work'
        [void][IO.Directory]::CreateDirectory($work)
        Push-Location -LiteralPath $work
        try { & $winget.Source install --id GitHub.cli --exact --source winget --accept-package-agreements --accept-source-agreements | Out-Host } finally { Pop-Location }
        $gh=Get-Command gh.exe -ErrorAction SilentlyContinue
        if (-not $gh) {
            $installed=Join-Path $env:ProgramFiles 'GitHub CLI/gh.exe'
            if (Test-Path -LiteralPath $installed) {
                $env:PATH=(Split-Path -Parent $installed)+';'+$env:PATH
                $gh=Get-Command gh.exe -ErrorAction SilentlyContinue
            }
        }
        if (-not $gh) { throw 'GitHub CLI 설치를 확인하지 못했습니다. 새 창에서 다시 실행하세요.' }
    }
    $previous=$ErrorActionPreference
    $ErrorActionPreference='Continue'
    try {
        & $gh.Source auth status --hostname github.com 1>$null 2>$null
        $status=$LASTEXITCODE
    } finally { $ErrorActionPreference=$previous }
    if ($status -ne 0) {
        Write-Host '[로그인] 비공개 저장소를 읽을 GitHub 개인 계정으로 로그인하세요.'
        $ErrorActionPreference='Continue'
        try { & $gh.Source auth login --hostname github.com --git-protocol https --web; $status=$LASTEXITCODE } finally { $ErrorActionPreference=$previous }
        if ($status -ne 0) { throw 'GitHub 로그인을 완료하지 못했습니다. 기존 기준은 유지합니다.' }
    }
}
function GitHub-Command([string[]]$Arguments) {
    $gh=Get-Command gh.exe -ErrorAction SilentlyContinue
    if (-not $gh) { throw '공개 확인이 안 되는 저장소는 GitHub CLI가 필요합니다. https://cli.github.com 에서 설치 후 gh auth login으로 로그인하세요. 기존 기준은 유지합니다.' }
    $si=New-Object Diagnostics.ProcessStartInfo
    $si.FileName=$gh.Source
    $quoted=@($Arguments | ForEach-Object {
        if ($_ -match '["\r\n]') { throw 'GitHub 명령 인자 오류' }
        '"' + $_.TrimEnd('\') + '"'
    })
    $si.Arguments=$quoted -join ' '
    $si.UseShellExecute=$false; $si.CreateNoWindow=$true
    $si.RedirectStandardOutput=$true; $si.RedirectStandardError=$true
    $process=New-Object Diagnostics.Process
    $process.StartInfo=$si
    try {
        [void]$process.Start()
        $out=$process.StandardOutput.ReadToEndAsync()
        $err=$process.StandardError.ReadToEndAsync()
        $timeout=60000
        if ($RuntimeOnly) { $timeout=15000 }
        if (-not $process.WaitForExit($timeout)) { $process.Kill(); throw 'GitHub 응답 시간 초과. 기존 기준은 유지합니다.' }
        $text=$out.GetAwaiter().GetResult()
        [void]$err.GetAwaiter().GetResult()
        if ($process.ExitCode -ne 0) { throw "GitHub 요청 실패 (종료 $($process.ExitCode)). 저장소 주소, 읽기 권한, gh auth status, 네트워크를 확인하세요. 기존 기준은 유지합니다." }
        $text
    } finally { $process.Dispose() }
}
function Repo-Name([string]$Text) {
    $r=$Text.Trim().TrimEnd('/')
    $r=$r -replace '^https://github\.com/',''
    $r=$r -replace '\.git$',''
    if ($r -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9_][A-Za-z0-9_.-]*$') { throw 'GitHub 저장소는 owner/repo 또는 https://github.com/owner/repo 형태로 입력하세요.' }
    $r
}
function Save-GitHub([string]$Source,[object]$L) {
    $answer=Read-Host '팀의 GitHub 저장소 주소 (빈 입력은 취소)'
    if (-not $answer.Trim()) { return }
    $repo=Repo-Name $answer
    $Writes.Clear(); $BackupRows.Clear()
    $dummy=[pscustomobject]@{Source=$Source; Files=@()}
    Plan-Text (Join-Path $L.Base 'github.json') (@{schema=1; repository=$repo; channel='release'; assets=@('rohan3-master.zip','release.json')} | ConvertTo-Json) $Source
    Commit-Writes $dummy $L
    Write-Host "[저장소 등록] $repo"
    Write-Host '이제 설정 파일을 다시 실행하면 선택 없이 최신 정식 Release와 비교합니다.'
    Write-Host '공개 저장소는 로그인 없이 확인합니다. 비공개 저장소는 읽기 권한을 받고 gh auth login으로 개인 계정 로그인하세요. 토큰을 이 설정 파일에 넣지 않습니다.'
}
function Release-Package([object]$B,[object]$L) {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $dir=Check-Target (Join-Path $L.Base ('publish/v'+$B.Version+'-'+[Guid]::NewGuid().ToString('N'))) $B.Source
    [void][IO.Directory]::CreateDirectory($dir)
    $zipPath=Join-Path $dir 'rohan3-master.zip'
    $zip=[IO.Compression.ZipFile]::Open($zipPath,'Create')
    try {
        foreach ($row in $B.Files) { [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,(Join-Path $B.Source $row.path),$row.path,[IO.Compression.CompressionLevel]::Optimal) }
    } finally { $zip.Dispose() }
    if ((Bundle $B.Source).Digest -ne $B.Digest) { throw '묶음을 만드는 동안 원본이 변경됐습니다. 게시하지 말고 다시 만드세요.' }
    $manifest=[ordered]@{schema=1; version=$B.Version; minimumSetupVersion=$SetupVersion; digest=$B.Digest; archive='rohan3-master.zip'; archiveSHA256=(Hash-File $zipPath); files=$B.Files}
    [IO.File]::WriteAllText((Join-Path $dir 'release.json'),($manifest | ConvertTo-Json -Depth 8),$Utf8)
    $note=@"
# 로한3 정식 기준 배포 v$($B.Version)

현재 공동 개발·기획 기준은 L2 Set v$($B.Version)이다.
설정 도우미를 실행하면 메뉴 선택 없이 최신 정식 기준 확인, 다운로드·검증, AI 연결, 연결 점검을 진행한다.
설정 도우미와 팀원 사용 안내는 저장소 README에서 확인한다.

원본 관리: 팀 원본 저장소에 현재 Runtime 다섯 파일과 RH3_MASTER를 같은 커밋으로 관리한다.
배포 묶음에는 과거 백업, 작업기록, 계정 정보, 다른 산출물, 실행 파일을 넣지 않는다.
관리자 작성규범은 관리자 작업 사본에서 별도로 관리한다. 이 팀 배포본은 일반 개발·기획용이다.

팀원: 설정 CMD 실행 -> 자동 연결·갱신·점검. 공개 저장소는 GitHub 로그인이 필요 없다.
Cowork·로컬 Work의 첫 폴더 연결과 웹 업로드 사본 교체는 각 앱에서 진행한다.
이후 같은 CMD를 다시 실행하면 최신 정식 기준과 비교한다. 이미 최신이면 큰 ZIP은 다시 받지 않는다.
CMD 자체 업데이트가 필요한 배포는 minimumSetupVersion 검사로 안내한다.
같은 버전의 정책 파일은 다른 내용으로 다시 게시하지 않는다. 작업 중인 초안은 자동 배포하지 않는다.

L2 Set Version: $($B.Version)
배포 파일 검증값: $($B.Digest)
"@
    [IO.File]::WriteAllText((Join-Path $dir '배포_안내.md'),$note,$Utf8)
    Write-Host "[게시용 파일 생성] $dir"
    Write-Host 'GitHub에 아직 업로드하지 않았습니다.'
    $dir
}
# Builds the archive handed directly to teammates: the verified policy set plus
# this setup file. Administrator-only documents are never included.
# Claude chat and Cowork load account skills, not this PC's instruction files. The skill below is packaged on request.
$ClaudeSkillName = 'rohan3-master'
$ClaudeSkillsUrl = 'https://claude.ai/customize/skills'
$SkillDocument = @'
---
name: rohan3-master
description: 로한3(Rohan3, RH3) 게임의 개발·기획·검토·문서 작업 요청에 사용한다. 답하기 전에 로한3 공통 마스터 지침의 현재 기준을 준비해 적용한다. Use for any Rohan3 (RH3) game design, planning or review request.
---

# 로한3 공통 마스터 지침 적용

로한3 요청을 받으면 답하기 전에 아래 순서로 현재 기준을 준비하고 그 기준의 AGENTS.md를 따른다. 일반 지식으로 로한3 규칙을 추정하지 않고 이 절차로 확인한 현재 기준만 사용한다.

## 1. 이 스킬을 쓰지 않는 환경

사용자 지침에 `ROHAN3-MASTER-ROUTER` 블록이 있고 Windows 호스트 명령을 실행할 수 있으면(Claude Code 등) 그 블록의 동기화 절차와 기준 폴더를 사용한다. 이 스킬의 2번을 실행하지 않는다. 두 기준을 섞지 않는다.

## 2. 현재 기준 준비

새 로한3 요청마다 한 번, 이 스킬 폴더에서 실행한다. 같은 요청 안에서는 다시 실행하지 않는다.

    python3 scripts/sync.py

python3가 없으면 python으로 실행한다. 출력 마지막 줄의 JSON을 읽는다.

| 값 | 의미 | 처리 |
|---|---|---|
| latestVerified true | 최신 정식 기준을 확인했다 | version과 agentsPath를 사용한다 |
| latestVerified false | 최신 확인에 실패해 스킬에 든 기준을 쓴다 | 그 기준으로 작업하고 완료 보고에 최신 여부 미확인과 version을 적는다. 최신 확인이 필요한 판정은 보류한다 |
| status error | 기준을 준비하지 못했다 | message를 알리고 로한3 규칙을 추정해 확정하지 않는다 |

코드를 실행할 수 없는 환경이면 기준을 읽을 수 없다고 알리고 내용을 추정하지 않는다.

## 3. 기준 적용

1. agentsPath의 AGENTS.md 전체를 읽고 그 규칙을 따른다.
2. AGENTS.md가 정한 순서(INDEX -> CORE -> 요청에 직접 관련된 모듈)로 source 폴더의 파일을 읽는다. 전체 폴더를 한꺼번에 읽지 않는다.
3. AGENTS.md 0.2의 Windows 동기화 명령은 이 환경에서 실행하지 않는다. 2번의 결과가 그 역할을 한다.
4. 현재 정책은 source 폴더의 파일에서만 확인한다. 이전 대화·메모리·과거 버전을 현재 정책으로 쓰지 않는다.
5. 완료 보고에 적용한 L2 Set Version(version)과 읽은 문서를 적는다.

## 4. 이 환경의 경계

- 일반 개발·기획 작업(TEAM/NORMAL)만 수행한다. 마스터 지침 자체의 개정은 관리자의 Git 작업 환경에서 한다. 개정이 필요해 보이면 마스터 개정 후보로 보고한다.
- source 폴더의 파일을 고치지 않는다.
- 연결된 작업 폴더가 없으면 산출물은 이 환경의 파일 전달 방식으로 제공한다. AGENTS.md의 저장 폴더 규칙은 작업 폴더가 연결된 경우에 적용한다.
'@
$SkillSyncScript = @'
#!/usr/bin/env python3
# Prepares the current Rohan3 master guideline set for this session.
# Order: latest formal Release (verified) -> git tag -> the set bundled with this skill.
# Prints one JSON line at the end. Standard library only.
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
import zipfile

REPO = "__ROHAN3_REPOSITORY__"
UA = "rohan3-master-skill/1"
TIMEOUT = 30
HERE = os.path.dirname(os.path.abspath(__file__))
BUNDLE_DIR = os.path.join(os.path.dirname(HERE), "baseline")
WORK = os.path.join(tempfile.gettempdir(), "rohan3-master")
ROOT_NAMES = [
    "AGENTS.md",
    "CLAUDE.md",
    "GEMINI.md",
    "로한3_프로젝트_마스터_지침.md",
    "기획서 비주얼 작업 지침.md",
]
ENTRY_NAME = ROOT_NAMES[3]
ALLOWED = re.compile(
    r"^RH3_MASTER/(RH3-MG-[A-Za-z0-9_-]+\.md|modules/RH3-MG-[A-Za-z0-9_-]+\.md|"
    r"support/(data|abuse|metrics|release|qa)/RH3-MG-[A-Za-z0-9_-]+\.md)$"
)
MAX_FILE = 10 * 1024 * 1024
MAX_TOTAL = 50 * 1024 * 1024
MAX_ZIP = 64 * 1024 * 1024
MARKER = ".rohan3-ready"
STORE_NAME = re.compile(r"^[A-Za-z0-9_./-]+$")


class Skip(Exception):
    pass


def version_key(text):
    return tuple(int(part) for part in text.split("."))


def sha256_file(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for block in iter(lambda: handle.read(65536), b""):
            digest.update(block)
    return digest.hexdigest()


def run(args, timeout):
    return subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout)


def allowed_path(path):
    return path in ROOT_NAMES or bool(ALLOWED.match(path))


def inside(path, parent):
    path = os.path.realpath(path)
    parent = os.path.realpath(parent)
    return path == parent or path.startswith(parent + os.sep)


def reset_dir(path):
    if not inside(path, WORK) or os.path.realpath(path) == os.path.realpath(WORK):
        raise Skip("unexpected work path")
    if os.path.isdir(path):
        shutil.rmtree(path)
    os.makedirs(path)


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def latest_tag():
    url = "https://github.com/%s/releases/latest" % REPO
    pattern = re.compile(r"^https://github\.com/%s/releases/tag/(v\d+\.\d+)$" % re.escape(REPO), re.I)
    reasons = []
    try:
        opener = urllib.request.build_opener(NoRedirect)
        request = urllib.request.Request(url, method="HEAD", headers={"User-Agent": UA})
        try:
            response = opener.open(request, timeout=TIMEOUT)
            location = response.headers.get("Location", "")
            response.close()
        except urllib.error.HTTPError as error:
            location = error.headers.get("Location", "") if error.headers else ""
            if not location:
                raise Skip("HTTP %s" % error.code)
        match = pattern.match(location.strip())
        if match:
            return match.group(1)
        reasons.append("no release redirect")
    except Exception as error:
        reasons.append("https: %s" % error)
    try:
        done = run(["curl", "-sS", "-I", "--max-time", str(TIMEOUT), "-A", UA, url], TIMEOUT + 10)
        for line in done.stdout.decode("utf-8", "replace").splitlines():
            if line.lower().startswith("location:"):
                match = pattern.match(line.split(":", 1)[1].strip())
                if match:
                    return match.group(1)
        reasons.append("curl: no release redirect")
    except Exception as error:
        reasons.append("curl: %s" % error)
    try:
        done = run(["git", "ls-remote", "--tags", "--refs", "https://github.com/%s.git" % REPO, "v*"], 60)
        if done.returncode != 0:
            raise Skip(done.stderr.decode("utf-8", "replace").strip()[:200])
        tags = re.findall(r"refs/tags/(v\d+\.\d+)\s*$", done.stdout.decode("utf-8", "replace"), re.M)
        if tags:
            return max(tags, key=lambda tag: version_key(tag[1:]))
        reasons.append("git: no version tag")
    except Exception as error:
        reasons.append("git: %s" % error)
    raise Skip("; ".join(reasons))


def download(url, dest, limit):
    try:
        request = urllib.request.Request(url, headers={"User-Agent": UA})
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response, open(dest, "wb") as out:
            total = 0
            while True:
                block = response.read(65536)
                if not block:
                    break
                total += len(block)
                if total > limit:
                    raise Skip("download too large")
                out.write(block)
        return
    except Exception as first:
        if os.path.exists(dest):
            os.remove(dest)
        try:
            done = run(["curl", "-fsSL", "--max-time", "120", "--max-filesize", str(limit), "-A", UA, "-o", dest, url], 140)
            if done.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) <= limit:
                return
            detail = done.stderr.decode("utf-8", "replace").strip()[:200]
        except Exception as second:
            detail = str(second)
        if os.path.exists(dest):
            os.remove(dest)
        raise Skip("https: %s / curl: %s" % (first, detail))


def read_manifest(path):
    with open(path, "r", encoding="utf-8-sig") as handle:
        manifest = json.load(handle)
    if manifest.get("schema") != 1 or not re.match(r"^\d+\.\d+$", str(manifest.get("version", ""))):
        raise Skip("manifest format")
    if not re.match(r"^[a-fA-F0-9]{64}$", str(manifest.get("digest", ""))):
        raise Skip("manifest digest format")
    rows = manifest.get("files")
    if not isinstance(rows, list) or not rows or len(rows) > 500:
        raise Skip("manifest file list")
    seen = set()
    for row in rows:
        path_name = row.get("path", "")
        if not allowed_path(path_name) or path_name in seen:
            raise Skip("manifest path not allowed: %s" % path_name)
        if not re.match(r"^[a-fA-F0-9]{64}$", str(row.get("sha256", ""))):
            raise Skip("manifest hash format: %s" % path_name)
        if not 0 < int(row.get("bytes", 0)) <= MAX_FILE:
            raise Skip("manifest size: %s" % path_name)
        seen.add(path_name)
    return manifest


def set_digest(rows):
    text = "\n".join("%s\t%s" % (row["path"], row["sha256"].lower()) for row in rows)
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def verify_tree(dest, manifest):
    for row in manifest["files"]:
        target = os.path.join(dest, *row["path"].split("/"))
        if not os.path.isfile(target):
            raise Skip("missing file: %s" % row["path"])
        if os.path.getsize(target) != int(row["bytes"]) or sha256_file(target) != row["sha256"].lower():
            raise Skip("file hash mismatch: %s" % row["path"])
    if set_digest(manifest["files"]) != manifest["digest"].lower():
        raise Skip("set digest mismatch")


def extract_verified(zip_path, manifest, dest):
    if os.path.getsize(zip_path) > MAX_ZIP:
        raise Skip("archive too large")
    expected = str(manifest.get("archiveSHA256", "")).lower()
    if expected and sha256_file(zip_path) != expected:
        raise Skip("archive hash mismatch")
    declared = dict((row["path"], row) for row in manifest["files"])
    reset_dir(dest)
    with zipfile.ZipFile(zip_path) as archive:
        names = [info.filename for info in archive.infolist()]
        if sorted(names) != sorted(declared):
            raise Skip("archive file list mismatch")
        total = 0
        for info in archive.infolist():
            if info.file_size != int(declared[info.filename]["bytes"]):
                raise Skip("archive size mismatch: %s" % info.filename)
            total += info.file_size
            if total > MAX_TOTAL:
                raise Skip("archive total too large")
            target = os.path.join(dest, *info.filename.split("/"))
            if not inside(target, dest):
                raise Skip("archive path escape")
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with archive.open(info) as source, open(target, "wb") as out:
                shutil.copyfileobj(source, out)
    verify_tree(dest, manifest)


def from_release(tag, dest, scratch):
    base = "https://github.com/%s/releases/download/%s/" % (REPO, tag)
    manifest_path = os.path.join(scratch, "release.json")
    download(base + "release.json", manifest_path, 1024 * 1024)
    manifest = read_manifest(manifest_path)
    if manifest["version"] != tag[1:]:
        raise Skip("release tag and version differ")
    zip_path = os.path.join(scratch, "rohan3-master.zip")
    download(base + "rohan3-master.zip", zip_path, MAX_ZIP)
    extract_verified(zip_path, manifest, dest)
    return manifest


def from_git(tag, dest, scratch):
    clone = os.path.join(scratch, "clone")
    done = run(["git", "-c", "core.autocrlf=false", "clone", "--quiet", "--depth", "1", "--branch", tag,
                "https://github.com/%s.git" % REPO, clone], 180)
    if done.returncode != 0:
        raise Skip("git clone: %s" % done.stderr.decode("utf-8", "replace").strip()[:200])
    paths = []
    for name in ROOT_NAMES:
        if not os.path.isfile(os.path.join(clone, name)):
            raise Skip("git checkout misses %s" % name)
        paths.append(name)
    master = os.path.join(clone, "RH3_MASTER")
    for folder, _dirs, files in os.walk(master):
        for name in files:
            relative = os.path.relpath(os.path.join(folder, name), clone).replace(os.sep, "/")
            if ALLOWED.match(relative):
                paths.append(relative)
    with open(os.path.join(clone, ENTRY_NAME), "r", encoding="utf-8-sig") as handle:
        found = re.search(r'(?m)^version:\s*"?(\d+\.\d+)"?\s*$', handle.read())
    if not found or found.group(1) != tag[1:]:
        raise Skip("git tag and version differ")
    reset_dir(dest)
    rows = []
    for relative in sorted(paths):
        source = os.path.join(clone, *relative.split("/"))
        target = os.path.join(dest, *relative.split("/"))
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copyfile(source, target)
        rows.append({"path": relative, "sha256": sha256_file(target), "bytes": os.path.getsize(target)})
    if not any(row["path"].startswith("RH3_MASTER/modules/") for row in rows):
        raise Skip("git checkout has no modules")
    return {"version": tag[1:], "digest": set_digest(rows), "files": rows}


def bundled_manifest():
    return read_manifest(os.path.join(BUNDLE_DIR, "baseline.json"))


def from_bundle(manifest, dest):
    # The bundled set is stored as plain files. Names that are not ASCII are stored under the name in "store".
    files_dir = os.path.join(BUNDLE_DIR, "files")
    reset_dir(dest)
    for row in manifest["files"]:
        store = row.get("store") or row["path"]
        parts = store.split("/")
        if not STORE_NAME.match(store) or ".." in parts or "" in parts:
            raise Skip("bundled file name: %s" % row["path"])
        source = os.path.join(files_dir, *parts)
        if not inside(source, files_dir) or not os.path.isfile(source):
            raise Skip("bundled file missing: %s" % row["path"])
        target = os.path.join(dest, *row["path"].split("/"))
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copyfile(source, target)
    verify_tree(dest, manifest)
    return manifest


def ready(dest, manifest=None):
    marker = os.path.join(dest, MARKER)
    if not os.path.isfile(marker) or not os.path.isfile(os.path.join(dest, "AGENTS.md")):
        return None
    with open(marker, "r", encoding="utf-8") as handle:
        digest = handle.read().strip()
    if manifest is not None and digest != manifest["digest"].lower():
        return None
    return digest


def mark(dest, manifest):
    with open(os.path.join(dest, MARKER), "w", encoding="utf-8") as handle:
        handle.write(manifest["digest"].lower())


def result(status, verified, version, dest, method, message):
    return {
        "status": status,
        "latestVerified": verified,
        "version": version,
        "source": dest,
        "agentsPath": os.path.join(dest, "AGENTS.md") if dest else "",
        "method": method,
        "message": message,
    }


def prepare():
    os.makedirs(WORK, exist_ok=True)
    scratch = tempfile.mkdtemp(prefix="_get-", dir=WORK)
    notes = []
    try:
        try:
            bundled = bundled_manifest()
        except Exception as error:
            bundled = None
            notes.append("bundled set unreadable: %s" % error)
        tag = None
        try:
            tag = latest_tag()
        except Exception as error:
            notes.append("latest release check failed: %s" % error)
        if tag:
            version = tag[1:]
            dest = os.path.join(WORK, "v" + version)
            if ready(dest):
                return result("current", True, version, dest, "cached", "")
            if bundled and bundled["version"] == version:
                try:
                    from_bundle(bundled, dest)
                    mark(dest, bundled)
                    return result("current", True, version, dest, "bundled", "")
                except Exception as error:
                    notes.append("bundled set failed: %s" % error)
            try:
                manifest = from_release(tag, dest, scratch)
                mark(dest, manifest)
                return result("updated", True, version, dest, "release", "")
            except Exception as error:
                notes.append("release download failed: %s" % error)
            try:
                manifest = from_git(tag, dest, scratch)
                mark(dest, manifest)
                return result("updated", True, version, dest, "git", "")
            except Exception as error:
                notes.append("git download failed: %s" % error)
        if bundled:
            dest = os.path.join(WORK, "bundled-v" + bundled["version"])
            if not ready(dest, bundled):
                from_bundle(bundled, dest)
                mark(dest, bundled)
            return result("offline", False, bundled["version"], dest, "bundled",
                          "latest release not confirmed; using the set bundled with this skill. " + " | ".join(notes))
        return result("error", False, "", "", "none", " | ".join(notes))
    finally:
        shutil.rmtree(scratch, ignore_errors=True)


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    try:
        outcome = prepare()
    except Exception as error:
        outcome = result("error", False, "", "", "none", str(error))
    print(json.dumps(outcome, ensure_ascii=False))
    return 0 if outcome["status"] != "error" else 2


if __name__ == "__main__":
    sys.exit(main())
'@
function Zip-Deterministic([object[]]$Entries) {
    Add-Type -AssemblyName System.IO.Compression
    $stamp=New-Object DateTimeOffset -ArgumentList 2020,1,1,0,0,0,([TimeSpan]::Zero)
    $ms=New-Object IO.MemoryStream
    $zip=New-Object IO.Compression.ZipArchive -ArgumentList $ms,([IO.Compression.ZipArchiveMode]::Create),$true
    try {
        foreach ($e in $Entries) {
            $entry=$zip.CreateEntry($e.Name,[IO.Compression.CompressionLevel]::Optimal)
            $entry.LastWriteTime=$stamp
            $stream=$entry.Open()
            try { $stream.Write($e.Bytes,0,$e.Bytes.Length) } finally { $stream.Dispose() }
        }
    } finally { $zip.Dispose() }
    ,$ms.ToArray()
}
function Skill-Package([object]$B,[object]$L) {
    $repo=$DefaultRepository
    $cfgPath=Join-Path $L.Base 'github.json'
    if (Test-Path -LiteralPath $cfgPath) { $repo=Repo-Name ((Read-Text $cfgPath | ConvertFrom-Json).repository) }
    $prefix=$ClaudeSkillName+'/'
    # claude.ai rejects a zip inside the skill zip, so the bundled set is stored as plain files with ASCII names.
    $rows=New-Object Collections.Generic.List[object]
    $files=New-Object Collections.Generic.List[object]
    $used=@{}
    foreach ($row in $B.Files) {
        $store=[string]$row.path
        if ($store -notmatch '^[A-Za-z0-9_./-]+$') { $store='nonascii/'+$row.sha256.Substring(0,16)+'.md' }
        if ($used.ContainsKey($store) -or $store -match '(^|/)SKILL\.md$') { throw "스킬에 넣을 파일 이름이 겹칩니다: $($row.path)" }
        $used[$store]=$true
        $rows.Add([pscustomobject]@{path=$row.path; bytes=$row.bytes; sha256=$row.sha256; store=$store})
        $files.Add([pscustomobject]@{Name=$prefix+'baseline/files/'+$store; Bytes=[IO.File]::ReadAllBytes((Join-Path $B.Source $row.path))})
    }
    $manifest=[ordered]@{schema=1; version=$B.Version; digest=$B.Digest; files=$rows.ToArray()}
    $manifestText=($manifest | ConvertTo-Json -Depth 8).Replace("`r`n","`n")+"`n"
    $doc=$SkillDocument.Replace("`r`n","`n")+"`n"
    $sync=$SkillSyncScript.Replace("`r`n","`n").Replace('__ROHAN3_REPOSITORY__',$repo)+"`n"
    $entries=New-Object Collections.Generic.List[object]
    $entries.Add([pscustomobject]@{Name=$prefix+'SKILL.md'; Bytes=$Utf8.GetBytes($doc)})
    $entries.Add([pscustomobject]@{Name=$prefix+'scripts/sync.py'; Bytes=$Utf8.GetBytes($sync)})
    $entries.Add([pscustomobject]@{Name=$prefix+'baseline/baseline.json'; Bytes=$Utf8.GetBytes($manifestText)})
    foreach ($file in $files) { $entries.Add($file) }
    [byte[]]$zipBytes=Zip-Deterministic $entries.ToArray()
    $path=Join-Path $L.Base ('claude-skill/'+$ClaudeSkillName+'.zip')
    $Writes.Clear(); $BackupRows.Clear()
    Plan-Write $path $zipBytes $B.Source
    $changed=$Writes.Count
    Commit-Writes $B $L
    [pscustomobject]@{Path=(Full-Path $path); Changed=$changed; Version=$B.Version; Repository=$repo}
}function Skill-Offer([object]$S) {
    Write-Host ''
    Write-Host "[Claude 채팅 / Cowork 스킬] $($S.Path)"
    Write-Host "기준 L2 Set $($S.Version) 포함. 이후 최신 기준은 스킬이 $($S.Repository) 에서 직접 확인하므로 다시 올리지 않아도 됩니다."
    Write-Host ''
    Write-Host '조직(Team / Enterprise) 계정'
    Write-Host '  소유자: 조직 설정 > 플러그인 및 Skills > 추가에서 이 zip을 한 번 올립니다. 올리면 모든 구성원에게 기본 설치됩니다.'
    Write-Host '          여러 팀이 함께 쓰는 조직이면 스킬의 설치 방식을 설치 가능으로 바꾸고, 스킬 화면의 링크를 대상 팀원에게만 보냅니다.'
    Write-Host '  구성원: 올리지 않습니다. 받은 링크를 열어 추가를 누르거나, 사용자 지정 > Skills > 탐색에서 rohan3-master를 찾아 추가합니다.'
    Write-Host '개인 계정'
    Write-Host '  1. 열린 Claude 화면에서 로그인한 뒤 사용자 지정(Customize) > Skills로 갑니다.'
    Write-Host '  2. 오른쪽 위 추가를 누르고 Skill 업로드를 고릅니다.'
    Write-Host '  3. 열린 폴더에서 선택되어 있는 rohan3-master.zip 을 끌어다 놓습니다. 한 번만 하면 됩니다.'
    Write-Host ''
    Write-Host '계정 설정에서 코드 실행 및 파일 생성(Code execution and file creation)이 켜져 있어야 스킬이 동작합니다.'
    if ($env:RH3_SETUP_NO_UI -eq '1' -or -not [Environment]::UserInteractive) { return }
    try { Start-Process -FilePath 'explorer.exe' -ArgumentList ('/select,"'+$S.Path+'"') } catch { }
    try { Start-Process -FilePath $ClaudeSkillsUrl } catch { }
}function Team-Package([object]$B,[object]$L) {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $dir=Check-Target (Join-Path $L.Base ('publish/team-v'+$B.Version+'-'+[Guid]::NewGuid().ToString('N'))) $B.Source
    [void][IO.Directory]::CreateDirectory($dir)
    $note=Join-Path $dir '먼저 읽어보세요.txt'
    $lines=@(
        '로한3 공통 마스터 기준 - 팀원 설치 안내',
        '',
        '1. 이 압축 파일을 폴더 하나에 통째로 풉니다. 어느 위치든 상관없습니다.',
        '2. 푼 폴더에서 로한3_마스터지침_설정.cmd 를 실행합니다.',
        '3. 화면이 끝날 때까지 두면 Claude / Codex / Gemini 연결까지 끝납니다.',
        '',
        '그 다음부터는 평소처럼 AI에게 한국어로 요청하면 됩니다.',
        '예: 로한3 파티 던전 보상 구조 기획해줘.',
        '',
        '인터넷에 연결되어 있으면 GitHub 로그인 없이 최신 기준을 자동으로 확인합니다.',
        '확인이 안 되면 함께 받은 이 파일로 연결할지 물어봅니다. 그때는 최신 확인이 꺼집니다.',
        '',
        'Claude 채팅 / Cowork에서도 쓰려면',
        '- 조직(Team / Enterprise) 계정: 관리자에게 받은 링크를 열어 추가를 한 번 누릅니다. 링크가 없으면 사용자 지정 > Skills > 탐색에서 rohan3-master를 찾아 추가합니다.',
        '- 개인 계정: Claude_채팅_Cowork_연결.cmd 를 실행하고 화면 안내대로 한 번 올립니다.',
        '',
        ('기준 L2 Set '+$B.Version+' / 파일 '+$B.Files.Count+'개'),
        ('배포 검증값 '+$B.Digest)
    )
    [IO.File]::WriteAllText($note,($lines -join "`r`n"),(New-Object Text.UTF8Encoding($true)))
    $launcher=Join-Path $dir 'Claude_채팅_Cowork_연결.cmd'
    $launcherLines=@(
        '@chcp 949 >nul',
        '@echo off',
        'rem 개인 계정용. Claude 채팅 / Cowork 스킬 zip을 만들고 올릴 화면을 연다.',
        'call "%~dp0로한3_마스터지침_설정.cmd" /claudeskill',
        'echo.',
        'pause'
    )
    [IO.File]::WriteAllText($launcher,(($launcherLines -join "`r`n")+"`r`n"),[Text.Encoding]::GetEncoding(949))
    $zipPath=Join-Path $dir 'RH3_MASTER_배포.zip'
    $zip=[IO.Compression.ZipFile]::Open($zipPath,'Create')
    try {
        foreach ($row in $B.Files) { [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,(Join-Path $B.Source $row.path),$row.path,[IO.Compression.CompressionLevel]::Optimal) }
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$env:RH3_SETUP_SELF,'로한3_마스터지침_설정.cmd',[IO.Compression.CompressionLevel]::Optimal)
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$launcher,'Claude_채팅_Cowork_연결.cmd',[IO.Compression.CompressionLevel]::Optimal)
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$note,'먼저 읽어보세요.txt',[IO.Compression.CompressionLevel]::Optimal)
    } finally { $zip.Dispose() }
    if ((Bundle $B.Source).Digest -ne $B.Digest) { throw '묶음을 만드는 동안 원본이 변경됐습니다. 보내지 말고 다시 만드세요.' }
    $entries=@()
    $check=[IO.Compression.ZipFile]::OpenRead($zipPath)
    try { $entries=@($check.Entries | ForEach-Object { $_.FullName }) } finally { $check.Dispose() }
    foreach ($name in @('로한3_마스터지침_작성규범.md','CONTRIBUTING.md')) {
        if ($entries -contains $name) { throw "관리자 전용 파일이 팀 배포에 들어갔습니다: $name" }
    }
    if ($entries.Count -ne ($B.Files.Count + 3)) { throw '팀 배포 파일 수가 예상과 다릅니다.' }
    Write-Host "[팀 배포 압축 생성] $zipPath"
    Write-Host "[내용] 기준 파일 $($B.Files.Count)개 + 설정 CMD + Claude 연결 CMD + 안내문 = $($entries.Count)개"
    Write-Host "[기준] L2 Set $($B.Version) / $($B.Digest)"
    Write-Host '관리자 전용 문서는 들어가지 않았습니다. 이 파일을 팀원에게 그대로 보내세요.'
    $dir
}
function Read-Release([string]$Folder) {
    $manifest=Read-Text (Join-Path $Folder 'release.json') | ConvertFrom-Json
    if ($manifest.schema -ne 1 -or $manifest.version -notmatch '^\d+\.\d+$' -or $manifest.minimumSetupVersion -notmatch '^\d+\.\d+$') { throw '배포 명세 형식 오류' }
    if ([version]$manifest.minimumSetupVersion -gt [version]$SetupVersion) { throw "새 설정 도우미 v$($manifest.minimumSetupVersion) 이상이 필요합니다. 기존 기준은 유지합니다." }
    if ($manifest.archive -ne 'rohan3-master.zip' -or $manifest.archiveSHA256 -notmatch '^[a-fA-F0-9]{64}$' -or $manifest.digest -notmatch '^[a-fA-F0-9]{64}$') { throw '배포 검증값 형식 오류' }
    $manifest
}
function Expand-Release([string]$Folder,[object]$Manifest) {
    $zipPath=Join-Path $Folder 'rohan3-master.zip'
    if ((Hash-File $zipPath) -ne $Manifest.archiveSHA256) { throw '다운로드 ZIP SHA-256 불일치. 기존 기준은 유지합니다.' }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $dest=Join-Path $Folder 'validated'
    if (Test-Path -LiteralPath $dest) { throw '검증 폴더가 이미 존재합니다.' }
    $declared=@{}
    foreach ($row in $Manifest.files) {
        $p=[string]$row.path
        if ($p -notin $RootNames -and $p -notmatch '^RH3_MASTER/(RH3-MG-[A-Za-z0-9_-]+\.md|modules/RH3-MG-[A-Za-z0-9_-]+\.md|support/(data|abuse|metrics|release|qa)/RH3-MG-[A-Za-z0-9_-]+\.md)$') { throw "배포 허용 목록 밖의 파일: $p" }
        if ($declared.ContainsKey($p) -or $row.sha256 -notmatch '^[a-fA-F0-9]{64}$' -or [long]$row.bytes -le 0 -or [long]$row.bytes -gt 10485760) { throw "파일 명세 오류: $p" }
        $declared[$p]=$row
    }
    if ($declared.Count -gt 500) { throw '배포 파일 수 제한 초과' }
    $zip=[IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $seen=@{}; $total=0L
        foreach ($entry in $zip.Entries) {
            $n=$entry.FullName
            if (-not $declared.ContainsKey($n) -or $seen.ContainsKey($n)) { throw "압축 파일 목록 불일치: $n" }
            if ($entry.Length -ne [long]$declared[$n].bytes) { throw "압축 파일 크기 불일치: $n" }
            $total+=$entry.Length
            if ($total -gt 52428800) { throw '배포 전체 크기 제한 초과' }
            $seen[$n]=$true
        }
        if ($seen.Count -ne $declared.Count) { throw '압축 파일에 누락된 자료가 있습니다.' }
        [void][IO.Directory]::CreateDirectory($dest)
        foreach ($entry in $zip.Entries) {
            $target=[IO.Path]::GetFullPath((Join-Path $dest $entry.FullName))
            if (-not (Inside $target $dest)) { throw '압축 경로 이탈 차단' }
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$target,$false)
            if ((Hash-File $target) -ne $declared[$entry.FullName].sha256) { throw "파일 SHA-256 불일치: $($entry.FullName)" }
        }
    } finally { $zip.Dispose() }
    $b=Bundle $dest
    if ($b.Version -ne $Manifest.version -or $b.Digest -ne $Manifest.digest) { throw '배포 내부 버전 또는 파일 세트 검증값 불일치' }
    $b
}
function Copy-Tree([string]$Source,[string]$Target) {
    $src=Full-Path $Source
    $dst=Full-Path $Target
    No-Reparse $src
    [void][IO.Directory]::CreateDirectory($dst)
    foreach ($dir in [IO.Directory]::GetDirectories($src,'*',[IO.SearchOption]::AllDirectories)) {
        [void][IO.Directory]::CreateDirectory((Join-Path $dst $dir.Substring($src.Length).TrimStart('\')))
    }
    foreach ($file in [IO.Directory]::GetFiles($src,'*',[IO.SearchOption]::AllDirectories)) {
        $to=Join-Path $dst $file.Substring($src.Length).TrimStart('\')
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $to))
        [IO.File]::Copy($file,$to,$true)
    }
}
function Prune-Tree([string]$Source,[string]$Target) {
    $src=Full-Path $Source
    $dst=Full-Path $Target
    foreach ($file in [IO.Directory]::GetFiles($dst,'*',[IO.SearchOption]::AllDirectories)) {
        if (-not [IO.File]::Exists((Join-Path $src $file.Substring($dst.Length).TrimStart('\')))) { [IO.File]::Delete($file) }
    }
    foreach ($dir in ([IO.Directory]::GetDirectories($dst,'*',[IO.SearchOption]::AllDirectories) | Sort-Object -Property Length -Descending)) {
        if (-not [IO.Directory]::Exists((Join-Path $src $dir.Substring($dst.Length).TrimStart('\')))) { [IO.Directory]::Delete($dir,$true) }
    }
}
function Swap-Tree([string]$Source,[string]$Target) {
    Copy-Tree $Source $Target
    Prune-Tree $Source $Target
}
function Activate-Release([object]$B,[object]$L,[string]$InstallerRoot) {
    $current=Full-Path (Join-Path $L.Base 'library/current')
    $candidate=Full-Path $B.Source
    $downloadRoot=Full-Path (Join-Path $L.Base 'downloads')
    if (-not (Inside $candidate $downloadRoot) -or $candidate -ieq $downloadRoot) { throw '검증된 다운로드 폴더만 전환할 수 있습니다.' }
    [void](Check-Target $current $InstallerRoot)
    No-Reparse $candidate
    $old=$null
    if (Test-Path -LiteralPath $current) {
        $old=Bundle $current
        if ([version]$B.Version -lt [version]$old.Version) { throw '이전 버전 자동 설치는 허용하지 않습니다.' }
        if ($B.Version -eq $old.Version) {
            if ($B.Digest -ne $old.Digest) { throw '동일 버전에 서로 다른 내용이 있습니다. 관리자가 새 버전으로 배포해야 합니다.' }
            Setup $old $L; Write-Host '[최신] 현재 기준을 유지했습니다.'; return
        }
    }
    $archived=Full-Path (Join-Path $L.Base ('backups/sets/'+[Guid]::NewGuid().ToString('N')))
    [void](Check-Target $archived $InstallerRoot)
    $retired=$false; $installed=$false; $inPlace=$false
    try {
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $current))
        if ($old) {
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $archived))
            try { [IO.Directory]::Move($current,$archived) } catch { $inPlace=$true; Copy-Tree $current $archived }
            $retired=$true
            if ((Bundle $archived).Digest -ne $old.Digest) { throw '이전 기준 백업 검증 실패' }
        }
        if ($inPlace) { Swap-Tree $candidate $current } else { [IO.Directory]::Move($candidate,$current) }
        $installed=$true
        $active=Bundle $current
        if ($active.Digest -ne $B.Digest) { throw '전환 후 기준 검증 실패' }
        Setup $active $L
    } catch {
        $errorText=$_.Exception.Message
        if ($inPlace) {
            if ($retired) { try { Swap-Tree $archived $current } catch { $errorText="$errorText / 제자리 복구도 실패했습니다" } }
        }
        else {
            if ($installed) {
                $rejected=Full-Path (Join-Path $L.Base ('downloads/rejected-'+[Guid]::NewGuid().ToString('N')))
                [void](Check-Target $rejected $InstallerRoot)
                [IO.Directory]::Move($current,$rejected)
            }
            if ($retired) { [IO.Directory]::Move($archived,$current) }
        }
        throw "기준 전환 실패, 이전 기준 복구: $errorText"
    }
    if ($inPlace) {
        try { [IO.Directory]::Delete($candidate,$true) } catch { }
        Write-Host '[알림] 실행 중인 AI 도구가 기준 폴더를 열고 있어 폴더 교체 대신 내용 교체로 갱신했습니다.'
    }
    if ($AutomaticMode) { Write-Host "[갱신] L2 $($B.Version) 기준을 적용했습니다." }
    else {
        Write-Host "[갱신] L2 $($B.Version) / 고정 기준 폴더: $current"
        Write-Host '새 AI 세션에서 사용하세요. Cowork·로컬 Work는 이 고정 폴더를 연결합니다. 웹 업로드 사본은 별도 교체가 필요합니다.'
    }
}
# Plain HTTPS reads of a public repository's latest formal Release. These are web URLs, not the REST API, so no token is needed.
function Public-Request([string]$Url,[bool]$Follow) {
    try { [Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $req=[Net.HttpWebRequest]::Create($Url)
    $req.UserAgent='rohan3-master-setup/'+$SetupVersion
    $req.AllowAutoRedirect=$Follow
    $limit=60000
    if ($RuntimeOnly) { $limit=15000 }
    $req.Timeout=$limit
    $req.ReadWriteTimeout=$limit
    if ($req.Proxy) { $req.Proxy.Credentials=[Net.CredentialCache]::DefaultNetworkCredentials }
    $req
}
function Public-Response([object]$Request,[bool]$AllowError) {
    try { return $Request.GetResponse() }
    catch {
        $ex=$_.Exception
        while ($ex -and -not ($ex -is [Net.WebException])) { $ex=$ex.InnerException }
        if ($AllowError -and $ex -and $ex.Response) { return $ex.Response }
        throw "GitHub 연결 실패: $($_.Exception.Message)"
    }
}
function Public-LatestTag([string]$Repo) {
    $req=Public-Request ('https://github.com/'+$Repo+'/releases/latest') $false
    $req.Method='HEAD'
    $res=Public-Response $req $true
    try { $code=[int]$res.StatusCode; $location=[string]$res.Headers['Location'] } finally { $res.Close() }
    $m=[regex]::Match($location,'^https://github\.com/'+[regex]::Escape($Repo)+'/releases/tag/(v\d+\.\d+)$','IgnoreCase')
    if ($code -lt 300 -or $code -ge 400 -or -not $m.Success) { throw "공개 정식 Release를 찾지 못했습니다 (HTTP $code)." }
    $m.Groups[1].Value
}
function Public-Download([string]$Repo,[string]$Tag,[string]$Name,[string]$Dir,[long]$Limit) {
    $req=Public-Request ('https://github.com/'+$Repo+'/releases/download/'+$Tag+'/'+$Name) $true
    $res=Public-Response $req $false
    try {
        if ($res.ContentLength -gt $Limit) { throw "공개 Release 파일 크기 제한 초과: $Name" }
        $in=$res.GetResponseStream()
        $out=[IO.File]::Open((Join-Path $Dir $Name),[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try {
            $buffer=New-Object byte[] 65536
            $total=0L
            while (($read=$in.Read($buffer,0,$buffer.Length)) -gt 0) {
                $total+=$read
                if ($total -gt $Limit) { throw "공개 Release 파일 크기 제한 초과: $Name" }
                $out.Write($buffer,0,$read)
            }
        } finally { $out.Dispose(); $in.Dispose() }
    } finally { $res.Close() }
}
function Update-GitHub([object]$L,[string]$InstallerRoot) {
    $cfgPath=Join-Path $L.Base 'github.json'
    $cfg=[pscustomobject]@{schema=1;repository=$DefaultRepository;channel='release'}
    if (Test-Path -LiteralPath $cfgPath) { $cfg=Read-Text $cfgPath | ConvertFrom-Json }
    if ($cfg.schema -ne 1 -or $cfg.channel -ne 'release') { throw 'GitHub 설정 형식 오류' }
    $repo=Repo-Name $cfg.repository
    Write-Host "[조회] $repo 최신 정식 Release"
    $dir=Check-Target (Join-Path $L.Base ('downloads/'+[Guid]::NewGuid().ToString('N'))) $InstallerRoot
    [void][IO.Directory]::CreateDirectory($dir)
    # A public repository needs no GitHub CLI or login. gh stays as the fallback for private repositories.
    $public=$true
    $tag=''
    try {
        $tag=Public-LatestTag $repo
        Public-Download $repo $tag 'release.json' $dir 1048576
    } catch {
        $public=$false
        $reason=$_.Exception.Message
        $partial=Join-Path $dir 'release.json'
        if (Test-Path -LiteralPath $partial) { Remove-Item -LiteralPath $partial -Force }
        Write-Host "[안내] 로그인 없는 공개 확인 실패: $reason GitHub CLI로 다시 확인합니다."
        try {
            if (-not $RuntimeOnly) { Ensure-GitHub $L }
            $meta=GitHub-Command @('release','view','--repo',$repo,'--json','tagName,isDraft,isPrerelease,assets') | ConvertFrom-Json
            if ($meta.isDraft -or $meta.isPrerelease -or [string]$meta.tagName -notmatch '^v\d+\.\d+$') { throw 'v숫자.숫자 형식의 정식 Release만 적용할 수 있습니다.' }
            $names=@($meta.assets | ForEach-Object { $_.name })
            foreach ($name in @('release.json','rohan3-master.zip')) {
                if (@($names | Where-Object { $_ -ceq $name }).Count -ne 1) { throw "Release 첨부 파일 누락 또는 중복: $name" }
            }
            $tag=[string]$meta.tagName
            [void](GitHub-Command @('release','download',$tag,'--repo',$repo,'--pattern','release.json','--dir',$dir))
        } catch { throw "로그인 없는 공개 확인 실패: $reason / GitHub CLI 확인 실패: $($_.Exception.Message)" }
    }
    if ($tag -notmatch '^v(\d+\.\d+)$') { throw 'v숫자.숫자 형식의 정식 Release만 적용할 수 있습니다.' }
    $remoteVersion=$Matches[1]
    $manifest=Read-Release $dir
    if ($manifest.version -ne $remoteVersion) { throw 'Release 태그와 내부 버전이 다릅니다.' }
    $current=Join-Path $L.Base 'library/current'
    if (Test-Path -LiteralPath $current) {
        $old=Bundle $current
        if ([version]$manifest.version -lt [version]$old.Version) { throw 'GitHub 최신 표시가 현재 설치 버전보다 낮습니다. 이전 버전으로 전환하지 않았습니다.' }
        if ($manifest.version -eq $old.Version) {
            if ($manifest.digest -ne $old.Digest) { throw '동일 버전의 내용이 변경됐습니다. 관리자가 새 버전으로 배포해야 합니다.' }
            Setup $old $L; Write-Host '[최신] 큰 압축 파일을 다시 받지 않았습니다.'; return
        }
    }
    if ($public) { Public-Download $repo $tag 'rohan3-master.zip' $dir 67108864 }
    else { [void](GitHub-Command @('release','download',$tag,'--repo',$repo,'--pattern','rohan3-master.zip','--dir',$dir)) }
    $b=Expand-Release $dir $manifest
    Activate-Release $b $L $InstallerRoot
}
# Installed transport: current policy data only, no account configuration or login prompts.
function Enter-SyncLock([object]$L,[string]$Source) {
    $path=Check-Target (Join-Path $L.Base 'sync.lock') $Source
    [void][IO.Directory]::CreateDirectory($L.Base)
    $until=[DateTime]::UtcNow.AddSeconds(20)
    do {
        try { return [IO.File]::Open($path,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None) }
        catch [IO.IOException] {
            if ([DateTime]::UtcNow -ge $until) { throw '다른 작업이 기준을 갱신 중입니다. 잠시 후 다시 확인하세요.' }
            Start-Sleep -Milliseconds 200
        }
    } while ($true)
}
function Plan-Runtime([object]$B,[object]$L) {
    $path=Join-Path $L.Base 'runtime/rohan3-master-sync.cmd'
    Plan-Write $path ([IO.File]::ReadAllBytes($env:RH3_SETUP_SELF)) $B.Source
}
function Runtime-State([object]$B,[object]$L) {
    $statePath=Join-Path $L.Base 'current.json'
    $state=Read-Text $statePath | ConvertFrom-Json
    if ($state.Source -ine $B.Source) { throw '설치 기록과 현재 기준 위치가 다릅니다.' }
    $Writes.Clear(); $BackupRows.Clear()
    $guide=Plan-Guide $B $L
    $state.L2SetVersion=$B.Version; $state.Digest=$B.Digest; $state.Files=$B.Files; $state.Guide=$guide
    Plan-Text $statePath ($state | ConvertTo-Json -Depth 8) $B.Source
    Commit-Writes $B $L
}
function Agent-Check {
    $script:RuntimeOnly=$true
    $script:AutomaticMode=$false
    $base=Full-Path (Join-Path $env:LOCALAPPDATA 'Rohan3MasterSetup')
    $runtime=Join-Path $base 'runtime'
    $expected=Full-Path (Join-Path $runtime 'rohan3-master-sync.cmd')
    if ((Full-Path $env:RH3_SETUP_SELF) -ine $expected) { throw '최초 설정 후 설치된 runtime/rohan3-master-sync.cmd를 호출하세요.' }
    No-Reparse $base
    $l=[pscustomobject]@{Base=$base}
    $lease=Enter-SyncLock $l $runtime
    try {
        $statePath=Join-Path $base 'current.json'
        if (-not (Test-Path -LiteralPath $statePath -PathType Leaf)) { throw '설치 기록이 없습니다. 설정 CMD를 한 번 실행하세요.' }
        $state=Read-Text $statePath | ConvertFrom-Json
        if (-not $state.PSObject.Properties['RuntimeSHA256'] -or (Hash-File $expected) -ne $state.RuntimeSHA256) { throw '설치된 갱신 실행기의 검증값이 다릅니다. 설정 CMD를 다시 실행하세요.' }
        if (-not $state.PSObject.Properties['SyncMode']) { throw '자동 확인을 지원하는 설정 CMD를 한 번 실행하세요.' }
        if ($state.SyncMode -eq 'offline') {
            $b=Bundle $state.Source
            if ($b.Digest -ne $state.Digest) { throw '오프라인 기준이 설치 기록과 다릅니다.' }
            $result=[ordered]@{status='offline';latestVerified=$false;version=$b.Version;source=$b.Source;agentsPath=(Join-Path $b.Source 'AGENTS.md');digest=$b.Digest;message='사용자가 선택한 오프라인 기준. 최신 여부는 확인하지 않았습니다.'}
        } else {
            $current=Full-Path (Join-Path $base 'library/current')
            if ($state.SyncMode -ne 'github' -or (Full-Path $state.Source) -ine $current) { throw '설치 기록의 동기화 경로가 올바르지 않습니다.' }
            $before=Bundle $current
            if ($before.Digest -ne $state.Digest) { throw '현재 기준이 설치 기록과 다릅니다. 로컬 변경을 자동 덮어쓰지 않았습니다.' }
            # Public HTTPS first; gh is only a fallback. Never install tools or start login here.
            & { Update-GitHub $l $runtime } 6>$null
            $b=Bundle $current
            $saved=Read-Text $statePath | ConvertFrom-Json
            if ($saved.Digest -ne $b.Digest -or $saved.L2SetVersion -ne $b.Version) { throw '갱신 후 설치 기록 검증 실패' }
            $status='current'
            if ($before.Version -ne $b.Version) { $status='updated' }
            $result=[ordered]@{status=$status;latestVerified=$true;previousVersion=$before.Version;version=$b.Version;source=$b.Source;agentsPath=(Join-Path $b.Source 'AGENTS.md');digest=$b.Digest;reloadRequired=($status -eq 'updated')}
        }
        $result['checkedAtUtc']=[DateTime]::UtcNow.ToString('o')
        $json=$result | ConvertTo-Json -Depth 5 -Compress
        $receipt=Check-Target (Join-Path $base 'agent-status.json') $runtime
        [IO.File]::WriteAllText($receipt,$json,$Utf8)
        Write-Output $json
        return 0
    } finally { $lease.Dispose() }
}

# Read-only maintainer probe. Runs external tools without changing files, policy or Git state.
function Probe([string]$Name,[string[]]$Arguments,[string]$WorkingDirectory) {
    $cmd=Get-Command $Name -ErrorAction SilentlyContinue
    if (-not $cmd) { return [pscustomobject]@{Found=$false;Code=-1;Text=''} }
    $si=New-Object Diagnostics.ProcessStartInfo
    $si.FileName=$cmd.Source
    $si.Arguments=(@($Arguments | ForEach-Object { if ($_ -match '["\r\n]') { throw '점검 명령 인자 오류' }; '"'+$_+'"' }) -join ' ')
    $si.WorkingDirectory=$WorkingDirectory
    $si.UseShellExecute=$false; $si.CreateNoWindow=$true
    $si.RedirectStandardOutput=$true; $si.RedirectStandardError=$true
    $si.StandardOutputEncoding=(New-Object Text.UTF8Encoding($false))
    $si.StandardErrorEncoding=(New-Object Text.UTF8Encoding($false))
    $process=New-Object Diagnostics.Process
    $process.StartInfo=$si
    try {
        [void]$process.Start()
        $out=$process.StandardOutput.ReadToEndAsync()
        $err=$process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(30000)) { $process.Kill(); return [pscustomobject]@{Found=$true;Code=-2;Text=''} }
        $text=$out.GetAwaiter().GetResult()
        [void]$err.GetAwaiter().GetResult()
        [pscustomobject]@{Found=$true;Code=$process.ExitCode;Text=$text.Trim()}
    } finally { $process.Dispose() }
}
# /local pins the team reference runtime to one folder. A maintainer working tree
# must not silently become that reference and turn off release checking.
# A teammate may receive the ZIP without read access to the repository. The policy
# set shipped beside this file is a valid fallback, but never silently latest.
function Try-BundledFallback([object]$L,[string]$Source,[string]$Reason) {
    if (Test-Path -LiteralPath (Join-Path $L.Base 'library/current')) { return $null }
    $b=$null
    try { $b=Bundle $Source } catch { return $null }
    Write-Host ''
    Write-Host "[최신 확인 실패] $Reason"
    Write-Host '아직 설치된 기준이 없습니다. 이 설정 파일과 함께 받은 기준 파일을 그대로 쓸 수 있습니다.'
    Write-Host "  위치: $($b.Source)"
    Write-Host "  L2 Set $($b.Version) / 파일 $($b.Files.Count)개 / 모듈 $($b.ModuleCount)"
    Write-Host '지금 연결하면 AI 작업을 시작할 수 있습니다. 최신 여부 자동 확인은 꺼지며, 저장소 접근이 가능해진 뒤 이 설정 파일을 다시 실행하면 켜집니다.'
    $answer=Read-Host '함께 받은 파일로 연결할까요? (Y / 그 외는 취소)'
    if ($answer -ine 'Y') { return $null }
    Setup $b $L
    return $b
}
function Guard-LocalSource([string]$Source) {
    $top=Probe 'git.exe' @('rev-parse','--show-toplevel') $Source
    if (-not $top.Found -or $top.Code -ne 0 -or -not $top.Text) { return $true }
    $root=''
    try { $root=Full-Path ($top.Text.Replace('/','\')) } catch { return $true }
    if (-not (Inside $Source $root)) { return $true }
    Write-Host ''
    Write-Host '[확인] 이 폴더는 Git 작업트리입니다. 마스터 원본을 편집하는 관리자 폴더일 수 있습니다.'
    Write-Host "  $root"
    Write-Host '오프라인 연결을 하면 편집 중인 작업트리가 AI의 기준 폴더가 되고 최신 정식 Release 자동 확인이 꺼집니다.'
    Write-Host '관리자 작업은 이 연결 없이도 이 폴더의 AGENTS.md로 진행됩니다. 검증된 팀 기준이 필요하면 기본 실행이나 /master를 사용하세요.'
    $answer=Read-Host '그래도 이 작업트리를 기준 폴더로 연결할까요? (Y / 그 외는 취소)'
    if ($answer -ine 'Y') { return $false }
    Write-Host '[경고] 편집 가능한 작업트리를 기준 폴더로 연결합니다. 최신 확인은 꺼집니다.'
    return $true
}
function Maintainer-Row([object]$Rows,[string]$Name,[string]$State,[string]$Detail) {
    $Rows.Add([pscustomobject]@{item=$Name;state=$State;detail=$Detail})
    Write-Host ("  {0,-14} {1,-8} {2}" -f $Name,$State,$Detail)
}
function Maintainer-Check([string]$Source) {
    $rows=New-Object Collections.Generic.List[object]
    $ready=$true
    $root=''; $remote=''; $branch=''; $defaultBranch=''; $dirty=-1; $authOk=$false; $version=''; $digest=''
    Write-Host "`n로한3 마스터 관리자 환경 점검 - 읽기 전용"
    Write-Host "  대상 폴더: $Source"
    Write-Host ''
    $installRoot=Full-Path (Join-Path $env:LOCALAPPDATA 'Rohan3MasterSetup')
    if (Inside $Source $installRoot) {
        Maintainer-Row $rows '편집 원본' '중단' '설치된 배포 Runtime 폴더입니다. 여기서 마스터를 편집하지 않습니다.'
        Write-Host ''
        Write-Host '마스터 편집은 원본 저장소를 Clone한 폴더에서만 합니다. 배포 Runtime은 읽기 전용 참조입니다.'
        return 2
    }
    Maintainer-Row $rows '편집 원본' '준비' '배포 Runtime 폴더와 겹치지 않음'
    $git=Probe 'git.exe' @('--version') $Source
    if (-not $git.Found) { Maintainer-Row $rows 'Git 설치' '확인 필요' 'git을 설치한 뒤 다시 실행하세요.'; $ready=$false }
    else {
        Maintainer-Row $rows 'Git 설치' '준비' $git.Text
        $top=Probe 'git.exe' @('rev-parse','--show-toplevel') $Source
        if ($top.Code -eq 0 -and $top.Text) {
            try { $root=Full-Path ($top.Text.Replace('/','\')) } catch { $root='' }
            if ($root -and (Inside $Source $root)) { Maintainer-Row $rows '작업트리' '준비' $root }
            elseif ($root) { Maintainer-Row $rows '작업트리' '확인 필요' "저장소 루트 밖입니다: $root"; $ready=$false }
            else { Maintainer-Row $rows '작업트리' '확인 필요' '저장소 루트 경로를 해석하지 못했습니다.'; $ready=$false }
        } else { Maintainer-Row $rows '작업트리' '확인 필요' 'Git 작업트리가 아닙니다. 마스터 원본 저장소를 Clone한 폴더에서 실행하세요.'; $ready=$false }
    }
    if ($root) {
        $originProbe=Probe 'git.exe' @('remote','get-url','origin') $Source
        if ($originProbe.Code -eq 0 -and $originProbe.Text) { $remote=$originProbe.Text; Maintainer-Row $rows '원격 origin' '준비' $remote }
        else { Maintainer-Row $rows '원격 origin' '확인 필요' 'origin 원격이 없습니다. GitHub 반영 단계를 수행할 수 없습니다.'; $ready=$false }
        $headProbe=Probe 'git.exe' @('rev-parse','--abbrev-ref','HEAD') $Source
        if ($headProbe.Code -eq 0) { $branch=$headProbe.Text }
        $defProbe=Probe 'git.exe' @('symbolic-ref','--short','refs/remotes/origin/HEAD') $Source
        if ($defProbe.Code -eq 0 -and $defProbe.Text) { $defaultBranch=($defProbe.Text -replace '^origin/','') } else { $defaultBranch='main' }
        if ($branch -and $branch -eq $defaultBranch) { Maintainer-Row $rows '현재 Branch' '안내' "$branch - 수정 전에 작업 Branch를 만듭니다." }
        elseif ($branch) { Maintainer-Row $rows '현재 Branch' '준비' "$branch - 기본 Branch: $defaultBranch" }
        else { Maintainer-Row $rows '현재 Branch' '확인 필요' '현재 Branch를 확인하지 못했습니다.'; $ready=$false }
        $statusProbe=Probe 'git.exe' @('status','--porcelain') $Source
        if ($statusProbe.Code -eq 0) {
            $dirty=@($statusProbe.Text -split "`n" | Where-Object { $_.Trim() }).Count
            if ($dirty -eq 0) { Maintainer-Row $rows '작업 상태' '준비' '미Commit 변경 없음' }
            else { Maintainer-Row $rows '작업 상태' '안내' "미Commit 변경 $($dirty)건 - 지우지 말고 이번 작업과 구분합니다." }
        }
        $countProbe=Probe 'git.exe' @('rev-list','--left-right','--count',"HEAD...origin/$defaultBranch") $Source
        if ($countProbe.Code -eq 0 -and $countProbe.Text -match '^(\d+)\s+(\d+)$') {
            Maintainer-Row $rows '원격 대비' '안내' "앞선 Commit $($Matches[1]) / 뒤처진 Commit $($Matches[2]) - 로컬 기록 기준이며 최신 확인은 fetch 후 판단합니다."
        } else { Maintainer-Row $rows '원격 대비' '안내' "origin/$defaultBranch 로컬 기록이 없습니다. fetch 후 다시 확인하세요." }
    }
    $gh=Probe 'gh.exe' @('--version') $Source
    if (-not $gh.Found) { Maintainer-Row $rows 'GitHub CLI' '안내' 'gh가 없습니다. Pull Request 생성 단계에 필요합니다.' }
    else {
        Maintainer-Row $rows 'GitHub CLI' '준비' (@($gh.Text -split "`n")[0].Trim())
        $auth=Probe 'gh.exe' @('auth','status','--hostname','github.com') $Source
        $authOk=($auth.Code -eq 0)
        if ($authOk) { Maintainer-Row $rows 'GitHub 인증' '준비' 'github.com 로그인 확인' }
        else { Maintainer-Row $rows 'GitHub 인증' '안내' 'gh auth login으로 로그인하면 Push와 Pull Request를 수행할 수 있습니다.' }
    }
    if ($root -and $branch) { Show-OpenPullRequests $Source $branch $defaultBranch $rows }
    if (Test-Path -LiteralPath (Join-Path $Source '로한3_마스터지침_작성규범.md') -PathType Leaf) { Maintainer-Row $rows '관리자 규범' '준비' '로한3_마스터지침_작성규범.md' }
    else { Maintainer-Row $rows '관리자 규범' '확인 필요' '관리자 규범 파일이 없습니다. 마스터 개정을 시작하지 않습니다.'; $ready=$false }
    try {
        $b=Bundle $Source
        $version=$b.Version; $digest=$b.Digest
        Maintainer-Row $rows '배포 원본 검사' '준비' "L2 $($b.Version) / $($b.Files.Count)개 / 모듈 $($b.ModuleCount) / $($b.Digest.Substring(0,16))"
    } catch { Maintainer-Row $rows '배포 원본 검사' '확인 필요' $_.Exception.Message; $ready=$false }
    Write-Host ''
    if ($ready) { Write-Host '관리자 공동편집 환경이 준비되었습니다.' } else { Write-Host '위의 확인 필요 항목을 해결한 뒤 마스터 개정을 시작하세요.' }
    Write-Host '이 점검은 파일과 Git 상태를 바꾸지 않습니다. 마스터 정책 수정은 Claude Code / Codex의 MASTER GOVERNANCE 흐름에서 수행합니다.'
    Write-Host '기본 Branch 직접 수정과 직접 Push는 하지 않습니다. 작업 Branch -> Commit -> Push -> Pull Request -> 다른 관리자 검토 -> Merge -> 정식 Release 순서로 진행합니다.'
    Write-Host '정식 Release가 게시된 뒤에야 일반 팀원의 자동 확인으로 새 기준이 적용됩니다.'
    $summary=[ordered]@{mode='maintainer';ready=$ready;source=$Source;repositoryRoot=$root;remote=$remote;branch=$branch;defaultBranch=$defaultBranch;uncommittedChanges=$dirty;githubAuthenticated=$authOk;l2SetVersion=$version;digest=$digest;checks=$rows;checkedAtUtc=[DateTime]::UtcNow.ToString('o')}
    Write-Host ('[JSON] '+($summary | ConvertTo-Json -Depth 5 -Compress))
    if ($ready) { return 0 }
    return 2
}

# Policy files are edited only from the administrator source repository.
function Deny-InstalledRuntime([string]$Source) {
    $installRoot=Full-Path (Join-Path $env:LOCALAPPDATA 'Rohan3MasterSetup')
    if (Inside $Source $installRoot) { throw '설치된 배포 Runtime 폴더에서는 실행할 수 없습니다. 관리자 원본 저장소에서 실행하세요.' }
}
function Version-Files([string]$Source) {
    $list=New-Object Collections.Generic.List[string]
    $entry=Join-Path $Source '로한3_프로젝트_마스터_지침.md'
    if (-not (Test-Path -LiteralPath $entry -PathType Leaf)) { throw '호환 진입점 파일을 찾을 수 없습니다.' }
    $list.Add($entry)
    foreach ($f in @(Get-ChildItem -LiteralPath (Join-Path $Source 'RH3_MASTER') -File -Recurse -Force)) {
        if ($f.Extension -ieq '.md') { $list.Add($f.FullName) }
    }
    $list
}
# 줄수 and bytes are derived values. On a merge conflict they are regenerated, never merged by hand.
function Refresh-Manifest([string]$Source,[string]$SetVersion) {
    $kb=Join-Path $Source 'RH3_MASTER'
    $path=Join-Path $kb 'RH3-MG-003_MANIFEST.md'
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw 'MANIFEST 파일을 찾을 수 없습니다.' }
    $text=Read-Text $path
    $eol="`n"
    if ($text.Contains("`r`n")) { $eol="`r`n" }
    $lines=@($text -split "`r`n|`n")
    $rows=0; $changed=0; $details=New-Object Collections.Generic.List[string]
    for ($i=0; $i -lt $lines.Count; $i++) {
        $m=[regex]::Match($lines[$i],'^\| \[[^\]]+\]\(([^)]+\.md)\) \|')
        if (-not $m.Success) { continue }
        $cells=$lines[$i].Split('|')
        if ($cells.Count -ne 10) { throw "MANIFEST 행의 칸 수가 예상과 다릅니다: $($lines[$i])" }
        $rel=$m.Groups[1].Value
        $file=Join-Path $kb ($rel.Replace('/','\'))
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "MANIFEST에 있는 파일이 없습니다: $rel" }
        $body=Read-Text $file
        $newLines=$body.Length - ($body.Replace("`n",'')).Length
        $newBytes=(Get-Item -LiteralPath $file).Length
        $rows++
        $oldLines=$cells[7].Trim(); $oldBytes=$cells[8].Trim()
        $rowChanged=$false
        if ($oldLines -ne [string]$newLines -or $oldBytes -ne [string]$newBytes) { $rowChanged=$true }
        if ($SetVersion -and $cells[4].Trim() -ne $SetVersion) { $cells[4]=' '+$SetVersion+' '; $rowChanged=$true }
        if ($rowChanged) {
            $cells[7]=' '+$newLines+' '
            $cells[8]=' '+$newBytes+' '
            $lines[$i]=($cells -join '|')
            $changed++
            if ($details.Count -lt 8) { $details.Add(("  $rel : $oldLines/$oldBytes -> $newLines/$newBytes")) }
        }
    }
    if (-not $rows) { throw 'MANIFEST에서 파일 행을 찾지 못했습니다.' }
    if ($changed) { [IO.File]::WriteAllText($path,($lines -join $eol),$Utf8) }
    [pscustomobject]@{Rows=$rows; Changed=$changed; Details=$details}
}
function Manifest-Only([string]$Source) {
    Deny-InstalledRuntime $Source
    $result=Refresh-Manifest $Source ''
    Write-Host ''
    Write-Host "[MANIFEST 실측 재생성] 행 $($result.Rows)개 확인 / 갱신 $($result.Changed)개"
    foreach ($d in $result.Details) { Write-Host $d }
    if ($result.Changed -gt 8) { Write-Host '  ...' }
    if (-not $result.Changed) { Write-Host '  실측값이 이미 실제 파일과 일치합니다.' }
    Write-Host '병합 충돌이 났던 MANIFEST는 양쪽을 손으로 맞추지 말고 이 명령으로 다시 만드세요.'
    $b=Bundle $Source
    Write-Host "[배포 원본 검사] L2 $($b.Version) / $($b.Files.Count)개 / $($b.Digest.Substring(0,16))"
    return 0
}
# One release-time stamp instead of a version bump inside every policy branch.
function Stamp-Version([string]$Source) {
    Deny-InstalledRuntime $Source
    $before=Bundle $Source
    $old=$before.Version
    $parts=$old.Split('.')
    $suggest=$parts[0]+'.'+([int]$parts[1]+1)
    Write-Host ''
    Write-Host "[현재 기준] L2 Set $old / 파일 $($before.Files.Count)개"
    Write-Host '릴리스 준비 단계에서 현행 파일 전체의 Set 표기를 한 번에 맞춥니다.'
    Write-Host '정책 작업 Branch에서는 버전을 올리지 않습니다. 그래야 관리자끼리 버전이 엇갈리지 않습니다.'
    $answer=Read-Host "새 L2 Set Version (Enter = $suggest / 그 외는 직접 입력, 취소는 c)"
    $new=$answer.Trim()
    if ($new -ieq 'c') { Write-Host '취소했습니다. 파일을 변경하지 않았습니다.'; return 0 }
    if (-not $new) { $new=$suggest }
    if ($new -notmatch '^\d+\.\d+$') { throw '버전은 1.63 같은 숫자.숫자 형식으로 입력하세요.' }
    if ([version]$new -le [version]$old) { throw "새 버전은 현재 $old 보다 높아야 합니다." }
    $e=[regex]::Escape($old)
    # Nested arrays flatten in a PowerShell array literal, so each rule is an object.
    $rules=@(
        [pscustomobject]@{From='(?m)^version: "'+$e+'"\s*$'; To='version: "'+$new+'"'},
        [pscustomobject]@{From='L2 Set v'+$e+'(?![\d.])'; To='L2 Set v'+$new},
        [pscustomobject]@{From='L2 Set '+$e+'(?![\d.])'; To='L2 Set '+$new},
        [pscustomobject]@{From='\| L2 Set Version \| '+$e+' \|'; To='| L2 Set Version | '+$new+' |'},
        [pscustomobject]@{From='L2 Set Version: '+$e+'(?![\d.])'; To='L2 Set Version: '+$new},
        [pscustomobject]@{From='(?m)^(\| \[[^\]]+\]\([^)]+\) \|[^|]*\|[^|]*\| )'+$e+'( \|)'; To='${1}'+$new+'${2}'}
    )
    $files=Version-Files $Source
    $originals=@{}
    $replaced=0
    foreach ($p in $files) { $originals[$p]=Read-Text $p }
    $expected=0
    foreach ($p in $files) { $expected += @([regex]::Matches($originals[$p],'(?<![\d.])'+$e+'(?![\d])')).Count }
    try {
        foreach ($p in $files) {
            $t=$originals[$p]
            foreach ($rule in $rules) {
                $t=[regex]::Replace($t,$rule.From,$rule.To)
            }
            $remaining=@([regex]::Matches($t,'(?<![\d.])'+$e+'(?![\d])')).Count
            if ($remaining) { throw "알려진 표기 밖에서 이전 버전이 발견됐습니다. 직접 확인하세요: $p" }
            if ($t -ne $originals[$p]) {
                $replaced += @([regex]::Matches($originals[$p],'(?<![\d.])'+$e+'(?![\d])')).Count
                [IO.File]::WriteAllText($p,$t,$Utf8)
            }
        }
        if ($replaced -ne $expected) { throw "버전 표기 수가 맞지 않습니다. 예상 $expected / 처리 $replaced" }
        $result=Refresh-Manifest $Source $new
        $after=Bundle $Source
        if ($after.Version -ne $new) { throw '검증에서 새 버전을 확인하지 못했습니다.' }
    } catch {
        $failure=$_.Exception.Message
        foreach ($p in $files) {
            try { if ((Read-Text $p) -ne $originals[$p]) { [IO.File]::WriteAllText($p,$originals[$p],$Utf8) } }
            catch { Write-Host "[복구 확인 필요] $p" }
        }
        throw "버전 스탬프 실패, 원래 내용으로 되돌렸습니다: $failure"
    }
    Write-Host ''
    Write-Host "[버전 스탬프] L2 Set $old -> $new / 표기 $($replaced)곳 / 파일 $($files.Count)개"
    Write-Host "[MANIFEST] 행 $($result.Rows)개 확인 / 갱신 $($result.Changed)개"
    Write-Host "[배포 원본 검사] L2 $($after.Version) / $($after.Files.Count)개 / $($after.Digest.Substring(0,16))"
    Write-Host '변경 내용을 확인하고 커밋하세요. 태그와 정식 Release는 기본 Branch에 반영된 뒤에 만듭니다.'
    return 0
}
# Two maintainers must not discover an overlap only at merge time.
function Show-OpenPullRequests([string]$Source,[string]$Branch,[string]$DefaultBranch,[object]$Rows) {
    $listed=Probe 'gh.exe' @('pr','list','--state','open','--limit','30','--json','number,headRefName,files') $Source
    if (-not $listed.Found -or $listed.Code -ne 0 -or -not $listed.Text) {
        Maintainer-Row $Rows '열린 PR' '안내' '확인하지 못했습니다. gh 인증과 저장소 접근을 확인하세요.'
        return
    }
    $prs=@()
    try { $parsed=$listed.Text | ConvertFrom-Json; $prs=@($parsed | Where-Object { $null -ne $_ }) } catch { Maintainer-Row $Rows '열린 PR' '안내' 'PR 목록을 해석하지 못했습니다.'; return }
    $others=@($prs | Where-Object { $_.headRefName -ne $Branch })
    if (-not $others.Count) { Maintainer-Row $Rows '열린 PR' '준비' '다른 관리자의 열린 PR 없음'; return }
    $mine=New-Object Collections.Generic.List[string]
    $status=Probe 'git.exe' @('-c','core.quotepath=false','status','--porcelain') $Source
    if ($status.Code -eq 0) {
        foreach ($line in ($status.Text -split "`n")) {
            $trimmed=$line.Trim()
            if ($trimmed.Length -gt 3) { $mine.Add($trimmed.Substring(2).Trim().Trim('"')) }
        }
    }
    $range=Probe 'git.exe' @('-c','core.quotepath=false','diff','--name-only',"origin/$DefaultBranch...HEAD") $Source
    if ($range.Code -eq 0) {
        foreach ($line in ($range.Text -split "`n")) { if ($line.Trim()) { $mine.Add($line.Trim().Trim('"')) } }
    }
    $mineSet=@{}
    foreach ($f in $mine) { if ($f) { $mineSet[$f.Replace('\','/')]=$true } }
    $overlap=New-Object Collections.Generic.List[string]
    foreach ($pr in $others) {
        $names=@($pr.files | ForEach-Object { [string]$_.path })
        Maintainer-Row $Rows '열린 PR' '안내' ("#$($pr.number) $($pr.headRefName) - 파일 $($names.Count)개")
        foreach ($n in $names) {
            if ($mineSet.ContainsKey($n)) { $overlap.Add("#$($pr.number) $n") }
        }
    }
    if ($overlap.Count) {
        Maintainer-Row $Rows '파일 겹침' '주의' "$($overlap.Count)건 - 같은 파일을 다른 PR도 고치는 중입니다."
        foreach ($o in $overlap) { Write-Host "      $o" }
        Write-Host '      먼저 순서를 정하거나 한 Pull Request로 합치세요. 자동 병합에 맡기지 마세요.'
    } else {
        Maintainer-Row $Rows '파일 겹침' '준비' '다른 열린 PR과 겹치는 파일 없음'
    }
}

function Main {
    $mode=$env:RH3_SETUP_MODE
    if ($mode -eq '/agentcheck') { return (Agent-Check) }
    if (-not $mode) { $mode='/master' }
    if ($mode -eq '/menu') {
        Write-Host "`n로한3 공통 마스터 설정 v$SetupVersion"
        Write-Host '[1] GitHub 최신 기준 확인 + 모든 AI에 연결 / 갱신 (권장)'
        Write-Host '[2] 연결 상태 점검 - 변경 없음'
        Write-Host '[3] Cowork / ChatGPT / Gemini 연결 안내 만들기'
        Write-Host '[4] 웹 업로드용 주제 자료 만들기'
        Write-Host '[5] 이미지·문서 제작 도구 추가 설정'
        Write-Host '[C] Claude 채팅 / Cowork 스킬 zip 만들기'
        Write-Host '[6] GitHub 저장소 주소 변경'
        Write-Host '[7] 이 폴더의 기준으로 연결 (오프라인)'
        Write-Host '[8] 관리자: GitHub 게시용 배포 파일 만들기'
        Write-Host '[9] 관리자: 마스터 공동편집 환경 점검 - 변경 없음'
        Write-Host '[T] 관리자: 팀원에게 보낼 압축 파일 만들기'
        Write-Host '[M] 관리자: MANIFEST 실측 재생성 - 병합 충돌 해결용'
        Write-Host '[V] 관리자: 릴리스 준비 L2 Set Version 일괄 스탬프'
        Write-Host '[0] 종료'
        $choice=Read-Host '번호'
        $menu=@{'1'='/master';'2'='/check';'3'='/guide';'4'='/pack';'5'='/tools';'C'='/claudeskill';'6'='/github';'7'='/local';'8'='/release';'9'='/maintainer';'T'='/teampack';'M'='/manifest';'V'='/stamp';'0'='/cancel'}
        if (-not $menu.ContainsKey($choice)) { throw '메뉴 번호를 확인해 주세요.' }
        $mode=$menu[$choice]
    }
    if ($mode -eq '/cancel') { Write-Host '취소했습니다. 파일을 변경하지 않았습니다.'; return 0 }
    if ($mode -eq '/tools') { return 20 }
    if ($mode -in @('/help','--help','/?')) { Write-Host '기본 실행: 최신 기준 확인 -> 자동 갱신 -> AI 연결 -> 자동 점검'; Write-Host '추가 기능: /menu /master /update /github /local /release /check /sourcecheck /maintainer /teampack /manifest /stamp /guide /pack /claudeskill /selftest /tools /toolcheck /imagetest /policy /skill /docs'; return 0 }
    if ($mode -notin @('/master','/update','/github','/local','/release','/check','--check','/sourcecheck','/maintainer','/teampack','/manifest','/stamp','/guide','/pack','/claudeskill','/selftest')) { throw "지원하지 않는 옵션: $mode" }
    $source=Full-Path (Split-Path -Parent $env:RH3_SETUP_SELF)
    if ($mode -eq '/sourcecheck') { $b=Bundle $source; Write-Host "[배포 확인] L2 $($b.Version) / $($b.Files.Count)개 / $($b.Digest)"; return 0 }
    if ($mode -eq '/maintainer') { return (Maintainer-Check $source) }
    if ($mode -eq '/manifest') { return (Manifest-Only $source) }
    if ($mode -eq '/stamp') { return (Stamp-Version $source) }
    $geminiRoot=''
    if ($env:GEMINI_CLI_HOME) { $geminiRoot=Join-Path $env:GEMINI_CLI_HOME '.gemini' }
    $layout=Layout $source $env:USERPROFILE $env:LOCALAPPDATA $env:CODEX_HOME $env:CLAUDE_CONFIG_DIR $geminiRoot
    if ($mode -eq '/github') { Save-GitHub $source $layout; return 0 }
    if ($mode -in @('/master','/update')) {
        $script:AutomaticMode=$true
        Write-Host "`n로한3 공통 마스터 설정 v$SetupVersion"
        Write-Host '[1/3] 최신 기준을 확인하고 필요한 갱신을 진행합니다.'
        $fallback=$null
        $lease=Enter-SyncLock $layout $source
        try {
        try { Update-GitHub $layout $source }
        catch { $fallback=Try-BundledFallback $layout $source $_.Exception.Message; if (-not $fallback) { throw } }
        if ($fallback) { $active=$fallback } else { $active=Bundle (Join-Path $layout.Base 'library/current') }
        Write-Host '[3/3] AI 연결 상태를 자동으로 점검합니다.'
        if (-not (Check $active $layout -Quiet)) { throw '연결 상태 점검에 실패했습니다. 위 항목을 확인한 뒤 다시 실행하세요.' }
        } finally { $lease.Dispose() }
        Write-Host "`n로한3 마스터 지침 설정 완료"
        if ($fallback) { Write-Host "적용 기준: v$($active.Version) / 버전 상태: 최신 확인 안 됨 - 함께 받은 파일로 연결" }
        else { Write-Host "적용 기준: v$($active.Version) / 버전 상태: 최신" }
        Write-Host 'Claude Code: 연결 지침 적용'
        Write-Host 'Codex: 연결 지침 적용'
        Write-Host 'Gemini CLI: 연결 지침 적용'
        if ($fallback) { Write-Host '최신 확인은 꺼져 있습니다. 저장소 읽기 권한과 네트워크가 준비되면 이 설정 파일을 다시 실행하세요.' }
        else { Write-Host '다음 로한3 작업부터 AGENTS 진입 시 최신 기준을 자동 확인합니다. 로컬 명령 실행이 가능한 AI에 적용됩니다.' }
        Write-Host "[변경 파일] $LastChangeCount"
        Write-Host "`nCowork / 로컬 ChatGPT Work를 처음 사용하면 아래 기준 폴더를 프로젝트에 연결하세요."
        Write-Host $active.Source
        Write-Host '웹 ChatGPT / Gemini의 업로드 사본은 직접 교체해야 합니다.'
        Write-Host 'Claude 채팅 / Cowork: 조직 계정은 관리자에게 받은 링크나 사용자 지정 > Skills > 탐색에서 rohan3-master를 한 번 추가합니다. 개인 계정은 Claude_채팅_Cowork_연결.cmd 또는 /claudeskill 옵션으로 스킬 zip을 만들어 한 번 올립니다.'
        Write-Host "앱별 안내: $(Join-Path $layout.Base ('handoff/'+$active.Digest.Substring(0,16)+'/설정_안내.md'))"
        Write-Host '새 AI 세션에서 작업을 시작하세요. 이 창은 닫아도 됩니다.'
        return 0
    }
    $selectedSource=$source
    $statePath=Join-Path $layout.Base 'current.json'
    if ($mode -in @('/check','--check','/guide','/pack','/claudeskill') -and (Test-Path -LiteralPath $statePath)) {
        $saved=Read-Text $statePath | ConvertFrom-Json
        $cloudCurrent=Full-Path (Join-Path $layout.Base 'library/current')
        if ($saved.Source -ieq $cloudCurrent) { $selectedSource=$cloudCurrent }
    }
    if ($mode -eq '/claudeskill') {
        try { $b=Bundle $selectedSource } catch { throw "스킬에 넣을 기준 파일을 찾지 못했습니다. 설정 파일을 옵션 없이 한 번 실행한 뒤 다시 실행하세요. ($($_.Exception.Message))" }
        $lease=Enter-SyncLock $layout $source
        try { $skill=Skill-Package $b $layout } finally { $lease.Dispose() }
        Skill-Offer $skill
        return 0
    }
    $b=Bundle $selectedSource
    if ($mode -in @('/check','--check')) { if (Check $b $layout) { return 0 }; return 2 }
    if ($mode -eq '/selftest') {
        $test=Join-Path $layout.Base ('selftests/'+[Guid]::NewGuid().ToString('N'))
        $fake=Layout $b.Source (Join-Path $test 'user') (Join-Path $test 'local') '' '' ''
        Setup $b $fake
        if (-not (Check $b $fake)) { throw '격리 연결 확인 실패' }
        Setup $b $fake
        if ($Writes.Count -ne 0) { throw '재실행 시 중복 변경 발생' }
        Write-Host "[격리 시험 통과] $test"; return 0
    }
    if ($mode -eq '/local') {
        if (-not (Guard-LocalSource $source)) { Write-Host '취소했습니다. 파일을 변경하지 않았습니다.'; return 0 }
        $lease=Enter-SyncLock $layout $source; try { Setup $b $layout } finally { $lease.Dispose() }; return 0
    }
    if ($mode -eq '/release') { [void](Release-Package $b $layout); return 0 }
    if ($mode -eq '/teampack') { [void](Team-Package $b $layout); return 0 }
    if ($mode -eq '/pack') { Pack $b $layout; return 0 }
    $Writes.Clear(); $BackupRows.Clear()
    $guide=Plan-Guide $b $layout
    Commit-Writes $b $layout
    Write-Host "[안내 준비] $guide"; return 0
}
try {
    $result=Main
    if ($env:RH3_SETUP_MODE -eq '/agentcheck') { $rows=@($result); if ($rows.Count -gt 1) { $rows[0..($rows.Count-2)] | Write-Output }; exit ([int]$rows[-1]) }
    exit ([int]$result)
} catch {
    if ($env:RH3_SETUP_MODE -eq '/agentcheck') { [ordered]@{status='error';latestVerified=$false;message=$_.Exception.Message;checkedAtUtc=[DateTime]::UtcNow.ToString('o')} | ConvertTo-Json -Compress | Write-Output; exit 2 }
    Write-Host "[중단] $($_.Exception.Message)"; exit 1
}

ROHAN3-MASTER-SETUP-END
