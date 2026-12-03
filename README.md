# 로한3 공동 개발·기획 기준

Claude Cowork·Claude Code, ChatGPT·Codex·Work, Gemini에서 같은 게임 정책과 정보를 사용하기 위한 공통 기준 저장소다. 현재 정책은 RH3_MASTER에 두고, 제품별 설정은 공통 AGENTS로 연결한다.

## 사용 방식은 두 가지다

| 구분 | 회사 일반 팀원 | MASTER 관리자 |
|---|---|---|
| 받는 것 | RH3_MASTER.zip과 설정 CMD | 이 저장소의 Git Clone |
| 하는 일 | AI에게 자연어로 기획 업무 요청 | 마스터 정책 개정과 배포 |
| 기준 위치 | 설치된 고정 기준 폴더 | 자신의 Git 작업트리 |
| 기준 출처 | 최신 **정식 GitHub Release** | 검토를 마친 `main` |
| 필요한 지식 | 없음. Git을 몰라도 된다 | Git과 Pull Request |
| 자세한 안내 | 아래 A절 | 아래 B절과 [CONTRIBUTING.md](CONTRIBUTING.md) |

ZIP을 풀어 그 안의 파일을 고쳐도 GitHub 원본에는 반영되지 않는다. 마스터 정책 변경은 관리자가 Git Clone 작업트리에서만 한다.

---

# A. 회사 일반 팀원

## 처음 한 번

1. 따로 준비할 것은 없다. 이 저장소는 공개 상태라 GitHub 계정·GitHub CLI·로그인 없이 최신 기준을 받는다.
2. [현재 배포 페이지](https://github.com/rohan3master/rohan3master/releases/latest)에서 **rohan3-master-setup.cmd**를 내려받아 일반 폴더에 저장한다. 프로젝트의 로한3_마스터지침_설정.cmd와 같은 파일이다.
3. 파일을 실행한다. **메뉴 선택 없이 최신 기준 확인 → 필요한 갱신 → AI 연결 → 점검**을 진행한다.
4. 로그인 없는 공개 확인이 실패할 때만 GitHub CLI로 다시 확인한다. 이때는 GitHub CLI 설치와 개인 GitHub 계정 로그인이 필요하다.
5. 로컬 Work는 표시되는 고정 기준 폴더를 프로젝트에 연결하고, 생성된 프로젝트_지침.txt를 프로젝트 지침에 저장한다.
6. Claude 채팅·Cowork는 rohan3-master 스킬을 쓴다. 조직(Team·Enterprise) 계정은 관리자에게 받은 링크를 열어 추가를 한 번 누르거나, 사용자 지정 → Skills → 탐색에서 rohan3-master를 찾아 추가한다. 개인 계정은 압축 파일의 Claude_채팅_Cowork_연결.cmd를 실행하거나 설정 CMD를 `/claudeskill` 옵션으로 실행해 만들어진 zip을 한 번 올린다.

관리자에게 압축 파일을 직접 받았다면 푼 폴더에서 같은 CMD를 실행한다. 어느 위치에 풀어도 된다. 최신 확인이 실패하면 함께 받은 기준 파일로 연결할지 물어보고, 그때는 최신 여부 자동 확인이 꺼진다. 나중에 인터넷 연결이 되면 같은 파일을 다시 실행한다.

현재 설정 도우미는 **v7.2**, 기준 세트는 **v1.64**이다. v7.1 이하를 사용 중이면 새 설정 파일을 한 번 실행한다. 그러면 자동 확인 실행기가 사용자 전용 폴더에 설치되며 원래 다운로드한 CMD를 계속 보관할 필요가 없다. 성공 화면은 30초 뒤 닫히고 오류 화면은 유지된다.

## 이후 AI 작업

Claude나 Codex를 평소처럼 열고 자연어로 요청하면 된다. 예: "로한3 파티 던전 보상 구조 기획해줘."

**새 로한3 요청 → AGENTS → GitHub 최신 정식 Release 확인 → 새 버전이면 검증·갱신 → 현재 AGENTS 다시 읽기 → INDEX → CORE → 관련 모듈**

이 흐름은 로컬 명령을 실행할 수 있는 AI가 AGENTS의 규칙을 따라 수행한다. Markdown 파일을 여는 행위 자체가 프로그램을 실행시키는 것은 아니다. 같은 요청에서 AGENTS를 다시 읽을 때는 중복 확인하지 않는다.

- 같은 버전이면 작은 검증 명세만 확인하고 정책 ZIP은 다시 받지 않는다.
- 더 높은 버전이면 ZIP과 개별 파일 SHA-256, 정확한 파일 목록, 버전, 참조를 검증한 뒤 적용한다.
- 반환된 현재 경로의 AGENTS·INDEX를 다시 읽는다. 기존 대화에 들어간 이전 정책으로 판단하지 않는다.
- 자동 확인 중 로그인 창·설치 메뉴를 열지 않는다. 실패하면 기존 기준을 유지하고 최신 확인 실패를 알린다.
- 설정 도우미의 최소 버전 갱신이나 인증 복구가 필요한 경우에만 설정 CMD를 다시 실행한다.
- 팀원용 설치본을 직접 편집하지 않는다. 관리자 원본의 MASTER GOVERNANCE 작업은 자동 교체에서 제외한다.
- Word·PowerPoint·Excel 문서를 요청하면 AI가 저장소 `templates/`의 팀 문서 양식을 현재 기준 버전 태그에서 받아 그 위에 작성한다. 양식을 받을 수 없는 환경이면 양식 파일 첨부를 요청한다.

일반 팀원에게는 git clone, Branch, Commit, Push, Pull Request가 필요하지 않다.

## 환경별 연결

| 환경 | 처음 준비하는 연결 | 자동 확인 조건 |
|---|---|---|
| Claude Code | 사용자 CLAUDE.md에 공통 기준 연결 | 로컬 실행·기준 폴더 접근 가능 |
| Codex / 로컬 Work | 사용자 AGENTS.md 또는 유효한 AGENTS.override.md에 연결 | 로컬 실행·기준 폴더 접근 가능 |
| Gemini CLI | 사용자 GEMINI.md 또는 설정된 context 파일에 연결 | 로컬 실행·기준 폴더 접근 가능 |
| Claude 채팅 / Cowork | 계정에 rohan3-master 스킬 등록. 조직 계정은 소유자가 한 번 올리고 구성원이 한 번 추가, 개인 계정은 각자 한 번 업로드 | 스킬이 요청마다 최신 정식 Release를 직접 확인. 계정의 코드 실행 및 파일 생성이 켜져 있어야 함 |
| 웹 ChatGPT / Gemini Gem | 필요한 현재 파일·프로젝트 지침 업로드 | 업로드 문서만으로는 호스트 자동 갱신 불가 |

웹에 올린 사본은 로컬 갱신으로 바뀌지 않는다. /pack으로 필요한 주제 파일을 준비하고 이전 업로드를 교체한다. 폴더 경로를 지침에 적는 것만으로 접근 권한이 생기지 않는다. 처음 설정하거나 연결 지침을 변경한 뒤에는 새 AI 세션에서 확인한다.

## 현재 기준과 복구

- 고정 기준 폴더: `%LOCALAPPDATA%\Rohan3MasterSetup\library\current`
- 설치된 자동 확인 실행기: `%LOCALAPPDATA%\Rohan3MasterSetup\runtime\rohan3-master-sync.cmd`
- 설치 기록·최종 확인 결과·프로젝트 안내: `%LOCALAPPDATA%\Rohan3MasterSetup`
- 이전 기준과 사용자 지침 백업: 그 아래 `backups`. 일반 정책 검색에 포함하지 않는다.

고정 기준 폴더는 검증된 배포·참조 Runtime이다. 정책 편집 작업 폴더가 아니므로 이 폴더의 파일을 직접 고치지 않는다.

여러 AI의 갱신은 잠금으로 순서대로 처리한다. 네트워크·인증·파일 검증 실패, 같은 버전의 다른 내용, 낮은 원격 버전, 설치본의 임의 수정은 자동 적용하지 않는다. 전환이나 설정 기록 저장에 실패하면 이전 세트를 복구한다. 실행기는 자기 검증값도 확인하며 원격 실행 파일을 자동 실행하지 않는다.

자동 확인 성공은 종료 코드 0과 `latestVerified=true`로 판정한다. 명시적 오프라인 연결은 `latestVerified=false`이며 최신 확인으로 보고하지 않는다. 작업 중 기준 버전이 달라지면 새 INDEX를 확인하고 해당 판단을 다시 검토한다.

---

# B. MASTER 관리자

마스터 정책의 편집 원본은 이 저장소를 Clone한 Git 작업트리다. 관리자 수는 늘어날 수 있고 특정 계정을 파일에 고정하지 않는다.

## 처음 한 번

```
git clone https://github.com/rohan3master/rohan3master.git
```

Clone 폴더에서 아래를 실행해 공동편집 환경을 확인한다. 이 점검은 파일과 Git 상태를 바꾸지 않는다.

```
로한3_마스터지침_설정.cmd /maintainer
```

## 이후 작업

Clone 폴더에서 Claude Code나 Codex를 열고 자연어로 요청한다. 예: "길드 시스템 마스터 지침에 아래 정책을 추가해줘."

**MASTER GOVERNANCE 판정 → Git 선행 확인 → 작업 Branch → 관리자 규범 → 관련 모듈 분석 → 정책 수정 → 버전·정합성 갱신 → 검증 → Commit → Push → Pull Request**

Pull Request는 다른 관리자가 검토하고 사람이 Merge한다. AI는 Merge하지 않으며 기본 Branch로 직접 Push하지 않는다. 자세한 절차와 안전 규칙은 [CONTRIBUTING.md](CONTRIBUTING.md)에 있다.

## 정식 배포

1. 관리자 작성규범에 따라 관련 Runtime·모듈·Support를 개정한다. 정책 작업 Branch에서는 Set Version을 올리지 않는다.
2. 검토된 Pull Request를 main에 Merge한 뒤, 릴리스 준비 Branch에서 `/stamp`로 Set Version을 일괄 스탬프하고 이 Commit도 검토를 거쳐 Merge한다.
3. 해당 커밋에 현재 L2 Set Version과 같은 `v<L2 Set Version>` 형식의 새 태그를 붙여 푸시한다.
4. Publish master release가 Windows에서 /sourcecheck와 /release를 실행한다.
5. 통과한 ZIP·release.json·설정 CMD를 정식 Release로 게시한다. 브랜치의 초안은 자동 배포하지 않는다.

기준 파일까지 한 번에 전달하려면 압축 파일을 직접 보낸다. 손으로 묶지 말고 `/teampack`으로 만든다. 검증된 기준 파일과 설정 CMD, Claude 채팅·Cowork 연결 CMD, 안내문만 담기며 관리자 전용 문서는 빠진다.

Claude 채팅·Cowork용 스킬은 `/claudeskill`로 만든다. 사용자 전용 폴더의 claude-skill/rohan3-master.zip에 생긴다. 조직 계정은 소유자가 조직 설정의 플러그인 및 Skills에 이 zip을 한 번 올린다. 올리면 모든 구성원에게 기본 설치되므로, 여러 팀이 함께 쓰는 조직은 설치 방식을 설치 가능으로 바꾸고 스킬 화면의 링크를 대상 팀원에게만 전달한다. 개인 계정은 사용자 지정 → Skills의 추가 → Skill 업로드로 각자 한 번 올린다. 스킬이 요청마다 최신 정식 Release를 직접 확인하므로 기준이 바뀌어도 다시 올리지 않는다. 스킬 자체의 절차가 바뀐 경우에만 새 zip을 올린다.

같은 버전의 첨부 파일을 다른 내용으로 교체하지 않는다. 배포 세트가 바뀌면 새 버전을 발행한다. 실행기 최소 버전은 release.json의 minimumSetupVersion으로 검사한다. 도우미만 별도 배포할 때는 setup-v7.2 같은 별도 태그를 사용하고 게임 기준의 Latest를 바꾸지 않는다. 이전 전체 마스터·백업·작업기록·인증 정보는 저장소에 넣지 않는다.

팀 문서 양식(`templates/`)은 배포 묶음에 들어가지 않는다. 팀원 AI가 Release 태그에서 직접 받으므로 설정 CMD나 스킬을 다시 배포하지 않는다. 양식을 바꾸면 비주얼 지침 16.3의 SHA-256을 같은 Pull Request에서 고치고, 새 Release가 게시된 뒤에 팀원에게 적용된다.

main Merge와 정식 Release 게시는 다른 상태다. 정식 Release가 게시된 뒤에야 일반 팀원의 자동 확인으로 새 기준이 적용된다.

---

## 추가 기능

| 실행 방식 | 용도 | 대상 |
|---|---|---|
| 파일 실행 /master 또는 /update | 최신 기준 설치·AI 연결·점검 | 팀원 |
| 설치된 실행기 /agentcheck | AI 작업 전 비대화형 확인·갱신·JSON 반환 | 팀원 |
| /menu | 관리용 추가 메뉴 | 공통 |
| /check | 현재 설치 파일과 연결 기록 일치 검사 | 팀원 |
| /guide | 앱별 연결 안내·프로젝트 지침 생성 | 팀원 |
| /pack | 주제별 웹 업로드 자료 추출 | 팀원 |
| /claudeskill | Claude 채팅·Cowork용 rohan3-master 스킬 zip 생성 | 공통 |
| /tools | 이미지·문서 제작 도구 추가 설정 | 공통 |
| /github | 배포 저장소 변경 | 공통 |
| /local | 함께 받은 기준 파일에 명시적 오프라인 연결 | 팀원 |
| /maintainer | 공동편집 환경 읽기 전용 점검 | 관리자 |
| /teampack | 팀원에게 직접 보낼 압축 파일 생성 | 관리자 |
| /manifest | MANIFEST 실측 재생성 - 병합 충돌 해결용 | 관리자 |
| /stamp | 릴리스 준비 L2 Set Version 일괄 스탬프 | 관리자 |
| /release | 관리자 배포 파일 생성 | 관리자 |
| /sourcecheck | 배포 원본 읽기 전용 검사 | 관리자 |
| /selftest | 격리 폴더의 설치·재실행 시험 | 공통 |

게임 정책은 INDEX → CORE → 직접 관련 모듈 순서로 선택해서 읽는다. Support·항목 번호 맵·용어집·비주얼 지침은 필요한 경우에만 추가한다. 일반 기획에서 관리자 규범을 요구하지 않으며, 현재 정책을 메모리·전역 지침·과거 사본에 복제하지 않는다.
