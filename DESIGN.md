# 구조와 확장

main.gd가 입력과 방 전환, pilot.gd가 충돌 이동과 광선, room.gd가 공간과 가구를 담당합니다. panel.gd는 공통 UI, classroom.gd는 교사 도구, missions.gd는 조사 및 장치, save.gd는 로컬 저장과 채점, cases.gd는 시드별 기록을 관리합니다.

각 방은 단서 3개, 첫 장치, 두 번째 장치, 출구의 순서로 진행합니다. 일반 방에서 열쇠를 얻은 뒤 출구에서 사용합니다. 마지막 방에서는 앞서 수집한 기록과 열쇠를 모두 사용합니다. 같은 CASE는 같은 결과를 만듭니다. 세 시나리오를 고정해 운영합니다.

새 시나리오를 추가할 때는 cases.gd의 후보, 정답, 암호, 경로, 음원과 순서를 함께 추가합니다. 세 개로 제한된 순환 연산과 메뉴, archive 선택지, verify.gd 반복 범위도 바꾸세요. 각 조건의 교집합이 정확히 한 행인지, 회전 후 한 칸을 가는지 확인합니다.

## 내보내기

Godot 4.5.1과 같은 버전의 공식 export templates를 설치하세요. Web은 스레드를 해제하고 Compatibility를 유지하세요. 빈 build/web 폴더를 만든 뒤 Godot 명령줄에서 --headless --export-release Web build/web/index.html을 사용합니다. Windows는 --headless --export-release "Windows Desktop" build/Room12.exe로 내보냅니다.

웹 파일은 모두 같은 경로에 두고 HTTP로 제공하세요. 서버에서 .wasm은 application/wasm, .pck는 application/octet-stream을 사용합니다. 로컬 테스트는 압축 해제한 폴더에서 py -m http.server 8000 실행 후 http://localhost:8000 으로 접속합니다. Sites용 별도 패키지는 WASM을 gzip 압축하고 브라우저 DecompressionStream을 통해 복원합니다.

## 공간 및 음향

locations.gd에서 수사실, 야간 교실, 승강장, 산악 관측소와 금고실을 각기 구성합니다. room.gd는 표면 재질과 법선 맵, 공통 출구, 접촉 그림자, 고정 메시 배치를 처리합니다. 움직이는 서랍과 문, 시계 바늘, 지구본, 녹음기 릴은 고정 메시 묶음에서 제외합니다.

실제 이동 거리 1.34m마다 표면에 맞는 구둣소리 네 가지를 순환합니다. 첫 발은 이동과 동시에 재생합니다. 효과음 채널 여섯 개와 전용 발소리 채널로 동시 재생하고, 듣기 대화는 독립 채널로 출력합니다.

## 연속 이동과 전시물

main.gd의 ORIGINS에 건물의 월드 좌표가 있습니다. 열쇠를 수령할 때 다음 구역을 미리 만들고 복도에서 물리 이동이 끝나면 진행 상태만 갱신합니다. 출입구 셔터가 내려간 구역은 렌더링과 처리를 중지합니다. 다시 불러올 때는 현재 구역에서 시작합니다. exterior.gd는 창밖의 도시와 설산, 강수 효과를 담당합니다. fixtures.gd의 loft는 단면의 반지름, 높이, 휨과 홈에서 표면을 생성합니다. clues.jpg는 방 순서대로 5행, 각 조사 지점 순서대로 5열인 게임 내 촬영본입니다.
