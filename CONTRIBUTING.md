# MASTER 관리자 공동편집 안내

이 문서는 **마스터 지침 원본을 편집하는 관리자**를 위한 것이다. 회사 일반 팀원은 이 문서를 읽지 않아도 되고, Git을 쓰지 않는다. 일반 팀원 사용법은 [README.md](README.md) A절에 있다.

관리자 수는 늘어날 수 있다. 특정 계정 이름이나 인원수를 문서나 실행 파일에 고정하지 않는다.

## 1. 두 Runtime을 구분한다

| | 배포·소비 Runtime | 관리자 편집 Runtime |
|---|---|---|
| 위치 | `%LOCALAPPDATA%\Rohan3MasterSetup\library\current` | 이 저장소의 Git Clone 작업트리 |
| 출처 | 최신 정식 GitHub Release | 검토를 마친 `main` |
| 쓰임 | 검증된 정책을 읽는다 | 정책을 고친다 |
| 편집 | 하지 않는다 | 여기서만 한다 |

RH3_MASTER.zip을 풀어 그 안을 고쳐도 GitHub 원본에 반영되지 않는다. 마스터 정책 변경은 반드시 Git Clone 작업트리에서 한다. MASTER GOVERNANCE 작업 중에 배포 Runtime을 편집 원본으로 바꾸거나 작업트리를 배포 Runtime으로 덮어쓰지 않는다.

## 2. 처음 한 번

```
git clone https://github.com/leesujae17/RH3_MASTER.git
```

Clone 폴더에서 환경을 점검한다. 파일과 Git 상태를 바꾸지 않는 읽기 전용 점검이다.

```
로한3_마스터지침_설정.cmd /maintainer
```

점검 항목은 Git 설치, 작업트리와 저장소 루트, origin 원격, 현재 Branch, 미Commit 변경, 원격 대비 위치, GitHub CLI와 인증, 관리자 규범 파일, 배포 원본 검사, 그리고 대상 폴더가 배포 Runtime과 겹치지 않는지다. 모두 통과하면 종료 코드 0, 하나라도 미비하면 2를 반환하고 마지막 줄에 `[JSON]` 요약을 출력한다.

Pull Request를 만들려면 GitHub CLI 로그인이 필요하다.

```
gh auth login
```

## 3. 실제 작업 방법

Clone 폴더에서 Claude Code나 Codex를 열고 자연어로 요청한다.

> 길드 시스템 마스터 지침에 아래 정책을 추가해줘.

AI는 `AGENTS.md`가 MASTER GOVERNANCE로 판정한 뒤 `로한3_마스터지침_작성규범.md`를 읽고 그 절차대로 수행한다. 사람이 명령어를 외울 필요는 없다. 아래는 AI가 따르는 흐름이며 검토할 때 참고한다.

1. Git 선행 확인 — 저장소 루트, 원격, 미Commit 변경, 최신 정보 갱신
2. 작업 Branch 생성 — `maintainer/<작성자>/<yyyymmdd>-<주제>`
3. 관리자 규범과 INDEX·MANIFEST로 대상과 영향 범위 확인
4. 백업 게이트 통과 — 백업은 저장소 추적 대상에 넣지 않는다
5. 대상 Canonical Module 개정
6. 필요한 경우에만 L2 Set Version 갱신과 표기 일치
7. 실제 영향받는 INDEX·SECTION_MAP·MANIFEST·Support만 갱신
8. 검증 — 배포 원본 검사, 변경 범위, 차이 검사, 충돌 표시, 비밀 정보
9. Commit → 현재 작업 Branch만 Push → Pull Request 생성
10. 단계별 상태 보고

## 4. 검증

Commit 전에 아래를 통과해야 한다. 배포 원본 검사가 파일 목록, L2 Set 표기 일치, MANIFEST 대조, 참조 무결성을 한 번에 확인한다.

```
로한3_마스터지침_설정.cmd /sourcecheck
```

같은 검사를 Pull Request에서도 자동으로 실행한다. 실패한 PR은 Merge하지 않는다.

## 5. 안전 규칙

- 기본 Branch를 직접 고치거나 직접 Push하지 않는다. 항상 작업 Branch와 Pull Request를 사용한다.
- 다른 사람의 미Commit 변경, 다른 Branch, 열린 Pull Request 내용을 지우거나 덮어쓰지 않는다.
- 작업트리를 강제로 되돌리는 명령, 추적 외 파일을 일괄 삭제하는 명령, 원격 이력을 강제로 다시 쓰는 명령을 자동으로 쓰지 않는다.
- 충돌 표시가 남은 상태로 Commit하지 않는다. 의미가 충돌하면 한쪽을 임의로 버리지 않고 사람이 결정한다.
- 토큰·비밀번호·개인 인증 정보·개인 로컬 경로·복구 백업·작업기록·산출물을 Commit하지 않는다.
- AI는 Pull Request를 Merge하지 않는다. Merge는 다른 관리자의 검토 뒤 사람이 한다.

## 6. Pull Request 본문

값이 없으면 `없음`으로 적는다.

```
대상 시스템:
변경 목적:
L2 Set Version: <이전> -> <이후 또는 유지>
수정 파일:
핵심 정책 변경:
영향 Module:
미정:
검증: 배포 원본 검사 / 변경 범위 / 차이 검사 / 충돌 표시 / 비밀 정보
```

## 7. 동시 작업

관리자마다 자기 작업 Branch에서 일한다. 작업 시작 전과 Push 직전에 원격 기본 Branch가 바뀌었는지 확인한다. 같은 모듈을 동시에 고쳤으면 자동 병합하지 않고 두 변경의 차이를 사람에게 보여 준 뒤 결정한다.

## 8. 상태를 구분한다

아래는 모두 다른 상태다. 앞 단계의 성공이 뒤 단계의 완료를 뜻하지 않는다.

```
로컬 수정 -> Commit -> Branch Push -> Pull Request -> main Merge -> 정식 Release 게시 -> 일반 팀원 적용
```

일반 팀원에게 새 기준이 적용되는 시점은 **정식 Release 게시 이후** 그들의 자동 확인이 도는 때다. main에 Merge한 것만으로는 아직 적용되지 않았다.

## 9. 정식 Release 게시

Merge 이후 관리자가 명시적으로 게시한다. 절차는 [README.md](README.md) B절 정식 배포에 있다. 작업 Branch에서 정식 Release를 발행하지 않는다. 배포 자동화는 기본 Branch에 포함된 커밋의 `v<L2 Set Version>` 태그에서만 동작한다.

## 10. 문서 역할

| 파일 | 역할 | 배포 |
|---|---|---|
| `AGENTS.md` | 작업 모드 판정과 Git 공동편집 진입·안전 경계 | 팀원 배포 포함 |
| `로한3_마스터지침_작성규범.md` | 관리자 작업 절차와 L2 규격 상세 | 관리자 전용 |
| `CONTRIBUTING.md` | 관리자용 사람 안내 | 관리자 전용 |
| `README.md` | 사용자 유형별 빠른 시작 | 관리자 전용 |

같은 규칙을 여러 파일에 복제하지 않는다. 절차 상세는 관리자 규범에, 진입 판정과 안전 경계는 AGENTS에 둔다.
