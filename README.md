# Godot 카드 짝맞추기

고도의 얼굴색을 기억할까요, 금속 타일에 새겨진 숫자를 기억할까요? Godot 4.6으로 만든 두 메모리 게임입니다. 마우스로 카드 두 장을 뒤집어 제한 시간 안에 모든 짝을 찾으세요.

| [고도 이미지 매치](godot-image-match/) | [기억의 방 · Memory Chamber](memory-chamber/) |
| --- | --- |
| ![4×4 보드에서 파란 고도와 분홍 고도를 뒤집은 모습](docs/screenshots/godot-image-match.png) | ![5×5 챌린지에서 중앙 힌트를 사용해 숫자 24장이 드러난 모습](docs/screenshots/memory-chamber-hint.png) |
| 맞힌 카드는 사라집니다. 빈칸은 이미 찾은 두 쌍의 자리입니다. | 가운데 힌트를 누른 순간입니다. 숫자가 보이는 시간은 단 1초입니다. |

## 고도 이미지 매치

게임을 켜면 **4×4 보드와 60초 타이머**가 바로 시작됩니다. 아래 여덟 가지 색이 각각 두 장씩 숨어 있습니다. 같은 색 두 장을 고르면 효과음과 함께 보드에서 사라지고, 색이 다르면 잠시 후 다시 덮입니다. 여덟 쌍을 모두 찾으면 성공입니다. 결과 화면에서 **RETRY**를 누르면 새 배치로 다시 시작합니다.

| 공통 뒷면 | 파랑 | 초록 | 회색 | 주황 |
| :---: | :---: | :---: | :---: | :---: |
| ![카드를 든 고도 뒷면](godot-image-match/cards/godot_card.png) | ![파란 고도](godot-image-match/cards/godot_blue.png) | ![초록 고도](godot-image-match/cards/godot_green.png) | ![회색 고도](godot-image-match/cards/godot_grey.png) | ![주황 고도](godot-image-match/cards/godot_orange.png) |

| 분홍 | 보라 | 빨강 | 노랑 |
| :---: | :---: | :---: | :---: |
| ![분홍 고도](godot-image-match/cards/godot_pink.png) | ![보라 고도](godot-image-match/cards/godot_purple.png) | ![빨간 고도](godot-image-match/cards/godot_red.png) | ![노란 고도](godot-image-match/cards/godot_yellow.png) |

[카드 PNG 원본 9장 보기](godot-image-match/cards/)

## 기억의 방 · Memory Chamber

어두운 금속판에서 타일을 두 장씩 뒤집어 같은 숫자를 찾습니다. 시작 화면에서 난이도를 고르면 타이머가 시작됩니다. 두 장을 비교할 때마다 시도 횟수가 1회 올라가고, 결과 화면에서는 찾은 짝, 시도 횟수, 소요 시간을 확인할 수 있습니다.

| 난이도 | 보드 | 목표 | 제한 시간 |
| --- | --- | --- | --- |
| 클래식 | 4×4 · 숫자 타일 16장 | 01부터 08까지 8쌍 | 60초 |
| 챌린지 | 5×5 · 숫자 타일 24장과 중앙 힌트 | 01부터 12까지 12쌍 | 100초 |

**중앙 힌트는 한 판에 한 번** 쓸 수 있습니다. 예를 들어 `07` 한 장을 열어 둔 채 힌트를 누르면, 남은 타일이 1초 동안 보입니다. 시간이 지나도 먼저 고른 `07`은 열린 채로 남으니, 기억해 둔 다른 `07`을 바로 선택할 수 있습니다.

## 실행하기

1. GitHub의 **Code → Download ZIP**으로 내려받아 압축을 풀거나 저장소를 복제합니다.
2. Godot 4.6 프로젝트 목록에서 **가져오기**를 누르고 [고도 이미지 매치](godot-image-match/project.godot) 또는 [기억의 방](memory-chamber/project.godot) 폴더 안의 `project.godot`을 선택합니다.
3. 리소스 가져오기가 끝나면 **F5**를 눌러 플레이합니다. 두 폴더는 각각 독립적으로 실행됩니다.
