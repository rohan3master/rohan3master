# 공통 용어·공식 표기

문서 코드: RH3-MG-900 / L2 Set Version: 1.103 / 상태: 현행 표기

| 용어 | 공식 표기·식별 | 상세 기준 |
|---|---|---|
| Wis | 정신 | [5.14.8](modules/RH3-MG-120_STATS.md#s-5-14-8) |
| 직업 변경 | 직업 변경. 사용하지 않는다. 전직과 구별한다. | [5.16.8](modules/RH3-MG-140_JOB.md#s-5-16-8) |
| 종족 | 휴먼·엘프·단·베스퍼 | [5.15](modules/RH3-MG-130_RACE.md#s-5-15) |
| 종족 직업 제한 | 종족마다 선택할 수 없는 직업. 최대 1개이며 대상은 [미정] | [5.15.4](modules/RH3-MG-130_RACE.md#s-5-15-4) |
| 아이템 등급 | 공식 표기: 일반(Common)·고급(Uncommon)·희귀(Rare)·고대(Ancient)·전설(Legendary)·신화(Mythic) 6단계 | [5.18.2](modules/RH3-MG-200_ITEM_LIFECYCLE.md#s-5-18-2) |
| 코스튬 | 공식 표기: 코스튬 | [5.17](modules/RH3-MG-280_COSTUME.md#s-5-17) |
| 미사용 | 코스튬·웨폰 아티팩트를 뽑기로 획득한 뒤 [사용]을 입력하기 전 상태. `봉인`·`밀봉`·`포장`으로 적지 않는다. | [5.17.11](modules/RH3-MG-280_COSTUME.md#s-5-17-11), [웨폰 아티팩트](modules/RH3-MG-285_WEAPON_ARTIFACT.md#h-artifact-bind-state) |
| 귀속 | 미사용 코스튬·웨폰 아티팩트에 [사용]을 입력해 그 캐릭터에 귀속된 상태. 되돌릴 수 없다. 귀속은 이 두 품목에만 있고 그 밖의 아이템에는 없다. `캐릭터 귀속`·`계정 귀속`·`귀속 아이템`으로 적지 않는다. | [5.17.11](modules/RH3-MG-280_COSTUME.md#s-5-17-11), [웨폰 아티팩트](modules/RH3-MG-285_WEAPON_ARTIFACT.md#h-artifact-bind-state) |
| 뽑기권 | 사용하면 코스튬·웨폰 아티팩트 또는 용병 소환권을 뽑는 인벤토리 아이템. 보상·이벤트·패키지로 코스튬·용병을 줄 때 지급하며 특정 ID만 나오는 뽑기권도 있다. | [5.17.3](modules/RH3-MG-280_COSTUME.md#s-5-17-3), [5.29.6](modules/RH3-MG-300_MERCENARY.md#s-5-29-6) |
| 수집 효과 | 공식 표기: 수집 효과(CollectEffect). 귀속 코스튬·웨폰 아티팩트와 소환한 용병의 보유 종류 수에 따라 적용하는 능력치 효과. 귀속 코스튬을 도감에 등록해 삭제해도 남는다. `보유 효과`·OwnEffect로 적지 않는다. | [5.17.14](modules/RH3-MG-280_COSTUME.md#s-5-17-14), [5.29](modules/RH3-MG-300_MERCENARY.md#s-5-29) |
| 덱 효과 | 소환한 용병에 적용하는 효과. 정의·수치는 `[미정]`이다. 용병 소환권에는 적용하지 않는다. | [5.29](modules/RH3-MG-300_MERCENARY.md#s-5-29) |
| 도감 | 공식 표기: 도감. Collection은 이 게임 용어의 영문 표기다. | [5.19](modules/RH3-MG-290_CODEX.md#s-5-19) |
| 즐겨찾기 | 공식 표기: 즐겨찾기 | [5.19.18](modules/RH3-MG-290_CODEX.md#s-5-19-18) |
| 용병 | 공식 표기: 용병 | [5.29](modules/RH3-MG-300_MERCENARY.md#s-5-29) |
| 용병 소환권 | 용병별 소환권이며 용병 뽑기의 결과다. 용병 데이터(Mercenary)로 용병 창 보유 목록에 보관하고 중복 획득·스택이 가능하다. [사용]을 입력하면 그 용병을 소환하며 되돌릴 수 없다. 최종 명칭은 `[미정]`이다. `영혼패`로 적지 않는다. | [5.29.6](modules/RH3-MG-300_MERCENARY.md#s-5-29-6) |
| 기본 능력치 | 장비가 태생적으로 갖는 고정 능력치 항목. `메인 능력치`와 같은 대상이다. 수치는 획득 시 Min/Max 범위에서 정하며 플레이어가 바꿀 수 없다. | [5.18.4](modules/RH3-MG-200_ITEM_LIFECYCLE.md#s-5-18-4) |
| 보조 능력치 | 장비 획득 시 랜덤으로 1종 붙는 능력치. 장비 조합으로 합산해 키운다. 장비 능력치에 `파생 능력치`로 적지 않는다. | [5.38](modules/RH3-MG-260_EQUIPMENT_COMBINATION.md#s-5-38) |
| 재련 능력치 | 재련으로 재추첨하는 능력치. 획득 시 최초 1회 붙고 프리픽스로 표시한다. `랜덤 옵션 능력치`와 같은 대상이다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 장비 개조 기능 | 강화·재련·장비 조합·소켓 생성·옵션석 장착·스킬 이전의 총칭. 장착한 장비에는 쓸 수 없다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 강화 | 공식 표기: 강화. 최대 20단계이며 결과는 성공(+1)·대성공·실패 3종이다. | [5.30](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30) |
| 대성공 | 강화 결과 중 강화 단계가 +2 또는 +3 오르는 결과. 제작의 대성공은 5.39.8이 따로 정의한다. | [5.30.3](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-3), [5.39.8](modules/RH3-MG-270_CRAFTING.md#s-5-39-8) |
| 강화 실패 패널티 | 강화 실패 시 확률로 정하는 없음·하락·손상·파괴 4종. 없음은 강화 단계 유지, 하락은 강화 단계 -1이다. | [5.30.3](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-3) |
| 손상 | 강화 실패 패널티 중 강화 단계를 유지하고 `장비 손상` 상태를 적용하는 결과. 손상 장비는 강화·장착·거래할 수 없고 크론만 소모해 복구한다. `파손`으로 적지 않는다. | [5.30.3](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-3) |
| 파괴 | 강화 실패 패널티 중 강화 대상 장비가 소멸하는 결과. 손상과 구분한다. | [5.30.3](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-3) |
| 강화 촉매제 | 강화 성공률을 고정 수치만큼 올리는 보조 아이템 | [5.30.5](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-5) |
| 하락 보호석 | 강화 실패 패널티가 하락이어도 강화 단계를 유지하게 하는 보조 아이템. 사용하면 강화 실패 확률이 오른다. | [5.30.5](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-5) |
| 손상 보호석 | 강화 실패 패널티가 손상이어도 장비 손상을 적용하지 않게 하는 보조 아이템 | [5.30.5](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-5) |
| 파괴 보호석 | 강화 실패 패널티가 파괴여도 장비가 파괴되지 않게 하는 보조 아이템 | [5.30.5](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-5) |
| 강화 보존석 | 사용하지 않는다. 하락 보호석·손상 보호석·파괴 보호석으로 적는다. | [5.30.5](modules/RH3-MG-220_ENHANCEMENT.md#s-5-30-5) |
| 재련 | 공식 표기: 재련(Refinement). `제련`으로 적지 않는다. 장비의 재련 능력치를 재추첨하는 장비 개조 기능 | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 재련석 | 재련에 필요한 등급별 재료. 장비 등급과 같은 등급의 재련석만 쓴다. 코스튬 재련은 코스튬 전용 재련석을 쓴다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 소켓 | 옵션석을 장착하는 장비의 칸. 획득 시에는 없고 소켓 생성으로 재화를 소모해 랜덤 1~3개를 한 번만 만든다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 옵션석 | 소켓에 장착하는 등급별 고정 능력치 아이템. 장착은 확률로 성공하며 실패하면 옵션석이 삭제된다. 장착한 옵션석은 뺄 때 파괴된다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 옵션석 성공 보조제 | 옵션석 장착 성공 확률을 올리는 보조 아이템 | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 스킬 이전 | 스킬 이전석을 사용해 장비 스킬을 다른 장비로 옮기는 장비 개조 기능. 기능 이름은 `[미정]`이다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 스킬 이전석 | 스킬 이전에 필요한 아이템. 이름은 `[미정]`이다. | [5.7](modules/RH3-MG-215_EQUIPMENT_GROWTH.md#s-5-7) |
| 강화 전이 | 공식 표기: 강화 전이. `[보류]` 상태이며 재개 승인 전에는 신규 기획·데이터·상품에 적용하지 않는다. | [5.35](modules/RH3-MG-230_ENHANCEMENT_TRANSFER.md#s-5-35) |
| 합성 | 공식 표기: 합성 | [5.36](modules/RH3-MG-240_SYNTHESIS.md#s-5-36) |
| 분해 | 공식 표기: 분해 | [5.37](modules/RH3-MG-250_DISMANTLE.md#s-5-37) |
| 장비 조합 | 공식 표기: 장비 조합. 재료 장비의 보조 능력치를 원본 장비에 합산하고 재료 장비를 삭제하는 장비 개조 기능 | [5.38](modules/RH3-MG-260_EQUIPMENT_COMBINATION.md#s-5-38) |
| 제작 | 공식 표기: 제작 | [5.39](modules/RH3-MG-270_CRAFTING.md#s-5-39) |
| 제작식 | 공식 표기: 제작식(Craft Recipe). 제작 대상·필요 재료·비용·확률을 정한 제작 단위이며 `레시피`·`제작 레시피`로 적지 않는다. | [5.39.4](modules/RH3-MG-270_CRAFTING.md#s-5-39-4) |
| PvP | PvP 콘텐츠·공통 전쟁 기준 | [5.22](modules/RH3-MG-410_WAR.md#s-5-22) |
| PK | 일반 PK 판정·성향·패널티 기준 | [5.32](modules/RH3-MG-430_PK.md#s-5-32) |
| 수호석 | 공식 표기: 수호석 | [5.23.8](modules/RH3-MG-420_SIEGE.md#s-5-23-8) |
| 재화 | 공식 표기: 재화. 크론·루비처럼 인벤토리 슬롯과 소지 무게를 차지하지 않는 자산이며 아이템이 아니다. 종류는 Currency Type으로 지정한다. | [5.34.2](modules/RH3-MG-210_ITEM_STRUCTURE.md#s-5-34-2) |
| 크론 | 공식 표기: 크론. 영문 표기: cron. 기본 게임머니이며 `골드`로 적지 않는다. | [5.12.1](modules/RH3-MG-600_BM.md#s-5-12-1) |
| 루비 | 공식 표기: 루비. 영문 표기: ruby. 유료 캐시 재화이며 유료 루비와 무료 루비로 구분한다. | [5.12.1](modules/RH3-MG-600_BM.md#s-5-12-1) |
| Currency Type | 공식 표기: Currency Type. 재화 종류를 지정하는 값이며 Cron, FreeRuby, PaidRuby, Ruby 4종이다. | [5.12.1](modules/RH3-MG-600_BM.md#s-5-12-1) |
| 거래소 | 공식 표기: 거래소. 사용자 간 아이템 거래 시설이며 `경매장`으로 적지 않는다. | [5.18.7](modules/RH3-MG-200_ITEM_LIFECYCLE.md#s-5-18-7) |
| 거래 가능 여부 | 거래소 등록 가능 여부와 같은 판정이며 객체 테이블(Item·CostumeClothes·CostumeArtifact·Mercenary)의 `IsTradeMarket` 값으로 정한다. 귀속 코스튬·웨폰 아티팩트와 손상 장비는 거래할 수 없다. | [거래 가능 여부 판정](modules/RH3-MG-200_ITEM_LIFECYCLE.md#h-item-trade-flag) |
| 길드 재화 | 공식 표기: 길드 재화. 길드 자금·길드 자원을 통합한 단일 길드 재화다. | [5.3.6](modules/RH3-MG-400_GUILD.md#s-5-3-6) |
| 길드 포인트 | 공성 재화·수성 재화의 총칭. 길드 재화와 별도로 관리한다. | [5.23.10](modules/RH3-MG-420_SIEGE.md#s-5-23-10) |
| 영웅 서임 | 공식 표기: 영웅 서임. 미개발이며 확정 기준으로 사용하지 않는다. | [5.41](modules/RH3-MG-460_HERO.md#s-5-41) |
| 조건부 PK 지역 | 조건부 PK·성향 감소·PK 패널티를 적용하는 지역 타입. `분쟁 지역`으로 적지 않는다. | [5.33.3](modules/RH3-MG-440_PK_ZONE.md#s-5-33-3) |
| 분쟁지역 | 공식 표기: 분쟁지역. 일일 퀘스트·사냥·PvP를 잇는 지속 방문형 경쟁 필드 콘텐츠이며 PvP 콘텐츠 지역이다. | [5.20](modules/RH3-MG-450_FACTION.md#s-5-20) |
| PK 보스 지역 | 보스를 배치하고 조건부 PK를 적용하는 지역 타입. 보스 지역과 구별한다. | [5.33.14](modules/RH3-MG-440_PK_ZONE.md#s-5-33-14) |
| 인벤토리·창고 | 보관과 이동의 공식 표기. 창고는 캐릭터 창고와 계정 창고로 구분한다. | [5.44](modules/RH3-MG-320_INVENTORY.md#s-5-44) |
| 퀘스트 | 메인·서브·분쟁·미션·업적·가이드의 상위 표기 | [5.47](modules/RH3-MG-540_QUEST.md#s-5-47) |
| 무기 외형 | 공식 병기: 무기 외형(웨폰 아티팩트) | [무기 외형](modules/RH3-MG-285_WEAPON_ARTIFACT.md) |
| 리전 | 공식 표기: 리전(Region). 여러 월드를 묶는 서버 운영 권역. 리마 등 지역 명칭에 쓰지 않는다. | [공간 계층](modules/RH3-MG-520_WORLD.md#h-world-hierarchy) |
| 월드 | 공식 표기: 월드(World). 리전에 소속되는 게임 서버 단위이며 서버와 같은 단위다. | [공간 계층](modules/RH3-MG-520_WORLD.md#h-world-hierarchy) |
| 리전 시각 | 공식 표기: 리전 시각. 그 리전 국가 서버의 표준 시간. 초기화·이벤트 일정 입력과 화면 표시에 쓰고 서버는 UTC로 변환해 판정한다. | [서버 정원·시간 기준](modules/RH3-MG-520_WORLD.md#h-world-server) |
| 콘텐츠 초기화 | 공식 표기: 콘텐츠 초기화(TimeReset). 주기 콘텐츠의 초기화 시점을 초기화 유형(ResetType)별로 정의하는 기준. | [콘텐츠 초기화](modules/RH3-MG-520_WORLD.md#h-world-time-reset) |
| 지역 | 공식 표기: 지역(Area). 월드에 소속되는 큰 공간 단위이며 필드와 같은 대상이다. PK 지역 타입(안전 지역 등)과 구별한다. | [공간 계층](modules/RH3-MG-520_WORLD.md#h-world-hierarchy) |
| 존 | 공식 표기: 존(Zone). 지역에 소속되며 Map ID로 구분하는 맵 단위. 존 유형은 멀티·인스턴스·멀티인스턴스이며 존 유형 표기는 `멀티인스턴스`로 붙여 쓴다. 멀티 인스턴스 레벨(5.47.4)은 존 유형이 아니다. | [존 유형](modules/RH3-MG-520_WORLD.md#h-world-zone-type) |
| 섹터 | 공식 표기: 섹터(Sector). 존에 소속되는 공간 단위. 섹터 유형은 마을·사냥터·거점·텔레포트. | [섹터 유형과 구역](modules/RH3-MG-520_WORLD.md#h-world-sector-type) |
| 채널 | 공식 표기: 채널(Channel). 섹터에 설정하는 인원 분산 설정이며 공간 계층 단위가 아니다. 채팅 채널(5.45)과 구별한다. | [5.28.5](modules/RH3-MG-520_WORLD.md#s-5-28-5) |
| 구역 | 공식 표기: 구역(SubArea). 섹터에 설정하는 규칙 적용 범위이며 공간 계층 단위가 아니다. 분쟁지역 하위 구역(5.20.3)과 구별한다. | [섹터 유형과 구역](modules/RH3-MG-520_WORLD.md#h-world-sector-type) |
| 채팅 채널 | 공식 표기: 월드·지역·일반·파티·귓속말·길드. 시스템은 입력 채널이 아닌 수신 분류다. 섹터의 채널(5.28.5)과 구별한다. | [5.45.2](modules/RH3-MG-470_SOCIAL.md#s-5-45-2) |
| 경계 대상 | 공식 표기: 경계 대상. 플레이어가 경계 등록한 다른 플레이어다. 안전 지역 경계 같은 공간 경계와 구별한다. | [경계·차단](modules/RH3-MG-470_SOCIAL.md#h-watch-block) |
| 차단 대상 | 공식 표기: 차단 대상. 차단 등록한 다른 플레이어이며 그 캐릭터가 보낸 채팅(귓속말 포함)·우편을 받지 않는다. 공격·이동 차단과 구별한다. | [경계·차단](modules/RH3-MG-470_SOCIAL.md#h-watch-block) |
| 즉시이동 | 공식 표기: 즉시이동. 크론을 내고 퀘스트 목적지나 공유 위치로 좌표 워프하는 기능이다. | [퀘스트 즉시이동](modules/RH3-MG-540_QUEST.md#h-quest-quick-move) |
| 보상 받기 유형 | NPC 보고형·직접 완료형 2종 | [보상 받기 유형](modules/RH3-MG-540_QUEST.md#h-quest-reward-claim) |
| AUTO | 공식 표기: AUTO. 자동 전투를 켜고 끄는 기능이며 사냥 도우미가 아니다. 퀘스트 자동 진행 상태는 QUEST로 적는다. | [자동 전투(AUTO)](modules/RH3-MG-700_COMBAT_UI.md#h-auto-combat) |
| PvP 중 | 다른 플레이어와 유효 공격을 주고받은 뒤 마지막 유효 공격부터 10초까지의 상태. PvP 콘텐츠 지역 안에서는 계속 PvP 중이다. | [자동 물약](modules/RH3-MG-700_COMBAT_UI.md#h-auto-potion) |
| 적대 대상 | 적대 길드원·분쟁지역 상대 진영·나를 선공한 플레이어를 묶은 표시 관계. PK 판정을 바꾸지 않는다. | [적대 대상과 머리 위 색](modules/RH3-MG-700_COMBAT_UI.md#h-hostile-target) |
| 몬스터 등급 | 일반·정예·네임드·보스 4단계. 아이템 등급과 구별한다. | [5.25.4](modules/RH3-MG-500_PVE.md#s-5-25-4) |
| 기여도 | 처치에 기여한 정도. 대미지 점수 + 선공 보너스 + 막타 보너스이며 내부는 만분율 정수(0~10,000), 화면은 100으로 나눈 값이다. | [기여도 산정](modules/RH3-MG-500_PVE.md#h-contribution), [PvP 처치 기여](modules/RH3-MG-410_WAR.md#h-pvp-kill-contribution) |
| 유효 공격 | 유효 대미지를 주거나, 보호막을 줄이거나, 상태 이상을 거는 행동. PK·적대·PvP 중 판정에 쓰고 기여도 계산에는 쓰지 않는다. | [PK 용어](modules/RH3-MG-430_PK.md#h-5867) |
| 복수 대상 | 나를 PK한 캐릭터. 30분 안의 1회 처치에 PK 패널티가 없다. | [5.32.3](modules/RH3-MG-430_PK.md#s-5-32-3) |
| 선공 | PK 판정의 선공은 비적대 상대에게 먼저 유효 공격을 하는 행동이다(5.32). 몬스터 처치 기여도의 선공은 비전투 상태 몬스터에 첫 유효 대미지를 준 캐릭터이며 선공 보너스를 받는다. 둘은 서로 관계없다. | [5.32.2](modules/RH3-MG-430_PK.md#s-5-32-2), [기여도 산정](modules/RH3-MG-500_PVE.md#h-contribution) |
| 막타 | 대상의 HP를 0으로 만든 타격을 가한 캐릭터. 막타 인정 비율을 넘어야 막타 보너스·막타 보상을 받는다. | [기여도 산정](modules/RH3-MG-500_PVE.md#h-contribution) |
| 처치자 | PvP 처치에서 기여도 1위 캐릭터. 막타자와 구별한다. | [PvP 처치 기여](modules/RH3-MG-410_WAR.md#h-pvp-kill-contribution) |
| 누적 랭킹·월간 랭킹 | 누적 랭킹은 현재값 비교·보상 없음, 월간 랭킹은 매월 기간 누적합·1~5위 보상이다. | [랭킹 시스템](modules/RH3-MG-410_WAR.md#h-ranking-system) |
| 악인 | 성향 단계 중 마지막 단계. `무법 상태`로 적지 않는다(무법 지역과 구별). | [5.32.8](modules/RH3-MG-430_PK.md#s-5-32-8) |
| 삭제 | 공식 표기: 삭제. 버리기를 뜻하는 UI 용어는 `삭제`만 쓰며 `버리기`, `버림`, `폐기`, `파기`로 적지 않는다. | [삭제 용어 통일](modules/RH3-MG-700_COMBAT_UI.md#h-ui-delete-term) |
| 스트링 키 | 공식 표기: 스트링 키. 모든 스트링 테이블을 통틀어 하나만 있는 문구 호출 키. 키 형식은 스트링 키 규칙을 따르며 스트링 ID는 따로 두지 않는다. | [스트링 키 규칙](modules/RH3-MG-700_COMBAT_UI.md#h-string-key) |
| 보상 그룹 | 콘텐츠 또는 상자에 연결하는 보상 리스트 묶음. 콘텐츠 보상은 그룹 확률을 두지 않고 상자 개봉은 보상 리스트마다 그룹 확률을 둔다. 분해 결과도 같은 구조를 쓰되 분해 전용 보상 리스트를 쓰고 상자와 공유하지 않는다. | [보상 그룹 구조](modules/RH3-MG-210_ITEM_STRUCTURE.md#h-5-34-12-reward) |
