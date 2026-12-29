# DATA_ECONOMY

| 항목 | 값 |
|---|---|
| 문서 코드 | RH3-MG-717 |
| L2 Set Version | 1.100 |
| 주제 | DATA_ECONOMY |
| Legacy Source Sections | 10.39 |
| 상태 | 현행 기준 / 개별 정책의 미정·보류·미개발 상태는 본문 유지 |
| 의존 Module | [경제·BM](../../modules/RH3-MG-600_BM.md) |


<a id="system-600"></a>

## 경제·BM — data

<a id="s-10-39"></a>

# 10.39 비즈니스 모델 정책 설정

상품 역할 계층별 상품군 구성, 상품군별 개입 대상 성장 단계, 유료 공급을 허용하는 성장 재료 목록과 재료별 플레이 획득 경로 대응, 실행 비용 재화의 유료 공급 허용 범위, 패스의 회차 구성과 기본 보상·추가 보상 구분, 패키지 구분과 목적별 구성 항목, 코스튬·용병 확률형 상품의 확률·보장·확정 교환(해당 ID 전용 뽑기권 지급) 기준값, 결제 구간 구분 기준, 유료 성능 총예산의 상품군별 점유 상한, 유료 기원 승계 기록 항목, 상품 구매 전 공개 항목의 목록, 상품별 게이트 통과 기록 항목을 정의한다. 완성 장비·최상위 장비·장비 능력치·1차 스탯·2차 스탯의 판매, 강화 보조 아이템(강화 촉매제·하락·손상·파괴 보호석)을 제외한 성공률 상승·손실 방지·재료 보존 상품, 재시도권·복구권·실패 포인트 충전·보장 진척 충전·분해 되돌리기권·조건 완화권 상품, 콘텐츠 획득 경로 없이 유료로만 공급하는 강화석·강화 보조 아이템, 코스튬·용병 외 성장 시스템의 확률형 상품은 정의하지 않는다. 확정 전까지 확률값·천장 횟수·가격·판매 회차·상점 구성·매출 목표는 `[미정 수치]`로 둔다.

| NPC 상점 설정 | 기준 |
|---|---|
| NPC 연결 | NPC.FunctionType Shop, NPC.FunctionId = ShopSalesList.GroupId, 창 제목 NPC.FunctionTitleStringKey. 기능 없는 NPC는 FunctionType 비움·FunctionId 0 |
| ShopSalesList | GroupId, SaleItemId, CostCurrencyType, CostCount, ShopLimitType, ShopLimitCount, ShopLimitScope, SortOrder |
| 재화·가격 | CostCurrencyType Cron. CostCount는 1개 가격이며 0 미만이면 테이블 로드 서버 에러 |
| 구매 제한 | ShopLimitCount 1 이상이면 제한. ShopLimitScope Character·Account(같은 서버 같은 계정 합산)·None. ShopLimitType은 TimeReset.ResetType 이름(예: Shop_Daily·Shop_Weekly) |
| 제한 없음 | ShopLimitCount 0·ShopLimitType None·ShopLimitScope None을 함께 입력. 일부만 제한 없음 값이면 테이블 로드 서버 에러 |
| 표시 순서 | SortOrder 오름차순, 같으면 입력 순서 |
| 기록 | 일시·계정·캐릭터·상점 NPC·GroupId·SaleItemId·구매 개수·차감 재화 종류와 수량·구매 전후 보유 재화·남은 구매 가능 개수 |

- 루비 상점·캐시 상점, 플레이어의 NPC 매각은 NPC 상점 데이터로 정의하지 않는다.
- 코스튬 재련석은 마일리지 상점 판매 아이템(거래 가능)으로 두며 상점 세부는 `[미정]`으로 둔다.


