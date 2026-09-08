# 로한3 공동 개발·기획 기준

Claude Cowork·Claude Code, ChatGPT·Codex, Gemini에서 같은 게임 정책과 정보를 사용하기 위한 공통 기준 저장소다.
현재 게임 기준은 RH3_MASTER 폴더에 있으며, 제품별 설정은 이를 읽는 경로만 연결한다.

## 팀원: 처음 한 번

1. 이 비공개 저장소의 읽기 권한을 받는다.
2. [최신 배포](https://github.com/leesujae17/RH3_MASTER/releases/latest)에서 **rohan3-master-setup.cmd**를 내려받아 일반 폴더에 저장한다. 로컬의 로한3_마스터지침_설정.cmd와 같은 파일이며, GitHub 첨부 파일 이름만 영문으로 제공한다.
3. 실행 후 **[1] GitHub 최신 기준 확인 + 모든 AI에 연결 / 갱신**을 선택한다.
4. 최초 실행에서 GitHub CLI가 없으면 설치한다. 안내되는 GitHub 로그인은 저장소 읽기 권한이 있는 개인 계정으로 진행한다.
5. Cowork와 로컬 ChatGPT Work는 설정 결과에 표시된 **고정 기준 폴더**를 프로젝트에 연결한다. 프로젝트 지침은 생성된 프로젝트_지침.txt를 사용한다.

그다음부터 같은 CMD의 [1]을 실행하면 최신 정식 Release와 비교하여 갱신한다.
폴더 전체를 다시 전달하거나 팀원이 직접 압축을 풀 필요가 없다.

## 어디에 적용되는가

| 환경 | 설정 파일이 준비하는 내용 | 앱에서 필요한 작업 |
|---|---|---|
| Claude Code | 사용자 CLAUDE.md에 공통 기준 연결 | 새 세션, 필요 시 기준 폴더 접근 허용 |
| Codex / 로컬 Work | 사용자 AGENTS.md 또는 유효한 AGENTS.override.md에 연결 | 새 세션, 로컬 프로젝트 폴더 연결 |
| Gemini CLI | 사용자 GEMINI.md 또는 설정된 context 파일에 연결 | 새 세션, 필요 시 폴더 접근 허용 |
| Claude Cowork | 실제 기준 폴더와 붙여넣을 프로젝트 지침 제공 | 컨텍스트 폴더 연결 및 프로젝트 지침 저장 |
| 웹 ChatGPT / Gemini Gem | 주제별 현재 파일과 프로젝트 지침 제공 | 프로젝트 Sources / Gem Knowledge에 업로드 |

계정에 업로드한 사본은 로컬 갱신만으로 바뀌지 않는다. 웹에서는 CMD의 [4]로 필요한 주제의 새 파일을 만들고 이전 사본을 교체한다.
설정 성공은 파일 연결의 성공이다. 실제 AI 작업에서 적용한 L2 Set Version과 읽은 문서를 확인한다.

## 현재 기준 읽기

AGENTS.md → RH3_MASTER/RH3-MG-000_INDEX.md → RH3-MG-001_CORE.md → 직접 관련 모듈

관련 Support·항목 번호 맵·용어집·비주얼 지침은 필요할 때만 읽는다.
일반 개발·기획에서 관리자 작성규범을 요구하지 않는다. 정책 개정은 관리자 작업 사본에서 작성규범을 따른다.
게임 정책·수치·정보 상태·기존 항목 번호는 AI 제품에 따라 바꾸지 않는다.

## 갱신과 복구

- 고정 기준 위치: %LOCALAPPDATA%\Rohan3MasterSetup\library\current
- 사용자 설정 안내·연결 기록: %LOCALAPPDATA%\Rohan3MasterSetup
- 이전 기준과 수정 전 사용자 지침: 그 아래 backups 폴더. 일반 정책 검색 대상에서 제외한다.
- 새 Release를 내려받아 ZIP SHA-256·파일별 SHA-256·파일 목록·L2 버전·참조를 검증한 뒤 현재 기준으로 전환한다.
- 네트워크 오류, 잘못된 파일, 같은 버전의 다른 내용, 하위 버전은 적용하지 않는다. 설정 쓰기가 실패하면 이전 기준과 사용자 설정을 복구한다.
- L2 Set Version과 배포 검증값이 모두 같아야 같은 파일 세트다. 업데이트 후 새 AI 세션을 연다.
- 팀원은 설치된 현재 기준을 직접 개정하지 않는다. 새 제안은 작업 산출물로 작성하고 관리자에게 전달한다.

## 관리자: 다음 버전 배포

1. 관리자 작성규범에 따라 현재 Runtime·모듈·Support를 개정하고 L2 Set Version을 일치시킨다.
2. 현재 기준을 이 저장소의 main에 반영하고 검토한다.
3. 배포할 커밋에 v1.60과 같은 **현재 L2 Set Version 태그**를 붙여 푸시한다.
4. Publish master release가 Windows 환경에서 같은 설정 CMD의 /sourcecheck와 /release를 실행한다.
5. 검증에 통과한 ZIP·release.json·설정 CMD가 정식 Release로 게시된다. 브랜치에 초안을 올린 것만으로는 팀에 배포되지 않는다.

같은 버전의 Release 첨부 파일을 다른 내용으로 바꾸지 않는다. 정책 세트 변경은 새 버전으로 배포한다.
필요한 최소 설정 도우미 버전은 release.json의 minimumSetupVersion으로 검사한다.
GitHub Actions를 사용할 수 없으면 CMD의 [8] 또는 /release로 게시할 파일을 만든 뒤 같은 태그의 정식 Release에 첨부한다.
이 저장소에 이전 전체 마스터·백업·작업기록·인증 정보는 넣지 않는다.

## 설정 메뉴

| 메뉴 | 용도 |
|---|---|
| [1] /master 또는 /update | GitHub 최신 정식 기준으로 갱신하고 AI 연결 |
| [2] /check | 현재 설치 파일과 연결 기록의 일치 검사, 변경 없음 |
| [3] /guide | 앱별 연결 안내와 프로젝트 지침 생성 |
| [4] /pack | 현재 필요한 주제와 Support만 업로드 파일로 추출 |
| [5] /tools | 기존 이미지·문서 제작 도구 추가 설정 |
| [6] /github | 배포 저장소 주소 변경 |
| [7] /local | CMD와 함께 있는 기준 파일에 오프라인 연결 |
| [8] /release | 관리자 게시용 ZIP·검증 명세 생성 |
| /sourcecheck | CMD와 함께 있는 배포 원본의 읽기 전용 검사 |
| /selftest | 별도 시험 폴더에 연결·재실행 검증 |

이미지 생성 모델·제작 절차는 공통 비주얼 지침을 따른다. 일반 정책 검색이나 마스터 갱신에 이미지 생성은 필요하지 않다.
