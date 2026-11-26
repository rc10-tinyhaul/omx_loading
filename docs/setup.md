# 장비와 설치

OMX와 LeRobot에 대해 공식 문서에서 확인한 내용과, 설치부터 추론까지의 명령입니다.

**표시**

| 표시 | 뜻 |
|---|---|
| `[문서]` | 공식 문서에서 확인했습니다. 우리 장비로는 아직 해 보지 않았습니다 |
| `[추정]` | 문서에 없어 짐작한 내용입니다. 월 1에 확인합니다 |
| `[실물]` | 우리 장비로 확인했습니다. 지금은 하나도 없습니다 |

실물로 확인할 때마다 표시를 `[실물]`로 바꾸고 다른 점을 적습니다.

## 1. 장비

출처: [OMX 소개](https://ai.robotis.com/omx/introduction_omx.html), [하드웨어 사양](https://ai.robotis.com/omx/hardware_omx.html)

| 항목 | 작업용 팔 (OMX-F) | 조종용 팔 (OMX-L) |
|---|---|---|
| 자유도 | 5축 + 그리퍼 | 5축 + 그리퍼 |
| 도달 거리 | 400 mm | 335 mm |
| 가반 하중 | 끝까지 뻗었을 때 100 g, 보통 자세에서 250 g | 해당 없음 |
| 무게 | 560 g | 360 g |
| 전원 | 12 V 어댑터 | USB로 공급 (5 V) |
| 모터 | XL430-W250-T 3개, XL330-M288-T 3개 | XL330 계열 |
| PC 연결 | USB-C | USB-C |

- 두 팔을 묶은 세트 이름은 OMX-AI입니다. 우리 장비가 이 세트일 것으로 봅니다 `[추정]`.
- 모터 설정과 보정은 공장에서 되어 나오므로, LeRobot에서 보정 단계 없이 바로 조종할 수 있다고 되어 있습니다 `[문서]`.
- **카메라는 세트에 없고 따로 팝니다** `[문서]`.
- 관절 범위: 1번 −270°~+360°, 2·3번 −120°~+90°, 4번 ±100°, 5번 ±270°, 그리퍼 0~100° `[문서]`.
- 그리퍼가 벌어지는 폭(mm)과 반복 정밀도는 문서에 없습니다. 월 1에 잽니다.

## 2. 주의할 점

출처: [XL330-M288 설명서](https://emanual.robotis.com/docs/en/dxl/x/xl330-m288/), [LeRobot의 OMX 코드](https://github.com/huggingface/lerobot/blob/main/src/lerobot/robots/omx_follower/omx_follower.py)

- 조종이나 추론 명령을 실행하면 팔이 바로 움직입니다. 실행 전에 주변을 비웁니다 `[문서]`.
- 모터는 과부하, 과열(70 °C), 전압 이상이 생기면 스스로 힘을 끕니다. 다시 켜려면 전원을 껐다 켜야 하고, 과열 뒤에는 20분 이상 식히라고 되어 있습니다 `[문서]`.
- 그리퍼는 전류를 제한하는 방식으로 쥡니다 `[문서]`. 화물을 오래 쥐고 있으면 과부하로 꺼질 수 있으니, 시연에서 쥐고 멈춰 있는 시간을 짧게 합니다 `[추정]`.
- 연결을 끊으면 힘이 풀립니다 `[문서]`. 팔이 처질 수 있으므로 끄기 전에 손으로 받치거나 내려놓습니다 `[추정]`.
- 전원이 켜진 채로 케이블을 꽂거나 빼지 않습니다 `[문서]`.

## 3. 설치

출처: [LeRobot 설치](https://huggingface.co/docs/lerobot/en/installation), [LeRobot의 OMX 안내](https://huggingface.co/docs/lerobot/en/omx)

LeRobot은 OMX를 기본으로 지원합니다. 타입 이름은 로봇이 `omx_follower`, 조종 장치가 `omx_leader`입니다 `[문서]`.

저장소 밖의 가상환경에 설치합니다. 수집용 PC와 학습용 PC의 버전을 같게 합니다. 쓰는 버전은 이 문서에 적습니다.

```bash
git clone https://github.com/huggingface/lerobot.git ~/lerobot
cd ~/lerobot
python3 -m venv .venv && source .venv/bin/activate
pip install -e ".[dynamixel,core_scripts,training,diffusion]"
```

- 설치한 버전: **0.7.1** (2026-11-24의 `main`, 커밋 `b07adcc`). Python 3.12 이상이 필요합니다.
- `dynamixel`만 설치하면 기록과 학습 명령이 돌지 않습니다. `core_scripts`(기록·재생), `training`(학습), `diffusion`(Diffusion Policy)을 함께 설치합니다.
- 수집용 PC와 학습용 PC가 같은 커밋을 쓰도록 `git checkout b07adcc`로 맞춥니다.
- 릴리스 노트에서 OMX가 처음 언급되는 버전은 v0.4.4입니다. 그보다 새 버전을 씁니다 `[문서]`.

### 포트

```bash
lerobot-find-port
ls -l /dev/serial/by-id/
```

USB를 꽂을 때마다 포트 이름이 바뀌지 않게 udev 규칙으로 고정합니다. 공식 문서의 예시입니다. 시리얼 번호는 우리 장비의 값으로 바꿉니다.

```bash
# /etc/udev/rules.d/99-omx.rules
SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{serial}=="<작업용 팔의 번호>", SYMLINK+="omx_follower"
SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{serial}=="<조종용 팔의 번호>", SYMLINK+="omx_leader"
```

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

- 규칙이 먹지 않으면 `udevadm info -a -n /dev/ttyACM0`으로 실제 `idVendor`를 확인합니다 `[추정]`.
- 포트를 열 권한이 없다는 오류가 나오면 사용자를 `dialout` 그룹에 넣고 다시 로그인합니다: `sudo usermod -aG dialout $USER`
- **월 1에 시간이 없으면 udev 규칙은 건너뛰고** `lerobot-find-port`가 알려 준 포트(`/dev/ttyACM0` 등)를 그대로 씁니다.

### 카메라

```bash
lerobot-find-cameras opencv
```

카메라마다 번호나 경로(`/dev/video0` 등)가 나옵니다. 어느 것이 전체를 보는 카메라이고 어느 것이 손목 카메라인지 적어 둡니다.

## 4. 명령

아래 명령은 [scripts/](../scripts/)에 들어 있습니다. 포트, 카메라, 데이터셋 이름은 `scripts/env.sh`에서 정합니다.

공식 문서에 OMX로 적힌 예시는 텔레오퍼레이션뿐입니다. 기록, 재생, 학습, 추론은 다른 로봇(SO-101)의 예시에서 타입 이름만 바꾼 것이라 `[추정]`입니다. 옵션 이름은 설치한 0.7.1의 `--help`와 대조해 모두 있는 것을 확인했지만, 실물로 돌려 본 것은 아닙니다. 월 1에 확인합니다.

### 텔레오퍼레이션 `[문서]`

```bash
lerobot-teleoperate \
  --robot.type=omx_follower \
  --robot.port=/dev/omx_follower \
  --robot.id=omx_follower_arm \
  --robot.cameras="{front: {type: opencv, index_or_path: '/dev/video0', width: 640, height: 480, fps: 30}}" \
  --teleop.type=omx_leader \
  --teleop.port=/dev/omx_leader \
  --teleop.id=omx_leader_arm \
  --display_data=true
```

### 기록 `[추정]`

출처: [LeRobot 모방학습 안내](https://huggingface.co/docs/lerobot/en/il_robots)

```bash
lerobot-record \
  --robot.type=omx_follower \
  --robot.port=/dev/omx_follower \
  --robot.id=omx_follower_arm \
  --robot.cameras="{ wrist: {type: opencv, index_or_path: 0, width: 640, height: 480, fps: 30}, top: {type: opencv, index_or_path: 1, width: 640, height: 480, fps: 30}}" \
  --teleop.type=omx_leader \
  --teleop.port=/dev/omx_leader \
  --teleop.id=omx_leader_arm \
  --display_data=true \
  --dataset.repo_id=local/load_easy_mon1 \
  --dataset.num_episodes=30 \
  --dataset.single_task="Pick the cube and place it in the tray"
```

- 기록 중 키: `→` 다음 시연, `←` 방금 것 다시, `ESC` 끝 `[문서]`.
- 기본값은 시연 60초, 되돌리기 60초입니다 `[문서]`. 우리 과제는 짧으므로 `--dataset.episode_time_s`와 `--dataset.reset_time_s`로 줄입니다. `scripts/record.sh`는 30초와 15초로 둡니다(`scripts/env.sh`에서 바꿉니다).
- 데이터셋 이름 뒤에 날짜와 시각이 자동으로 붙습니다. 붙이지 않으려면 `--dataset.no_stamp=true`를 줍니다 `[문서]`.
- **기록한 데이터를 Hugging Face에 올리는 것이 기본값입니다**(`--dataset.push_to_hub`의 기본이 `True`). `scripts/record.sh`는 이것을 끄고 `--dataset.root`로 PC에만 저장합니다.

### 재생 `[추정]`

```bash
lerobot-replay \
  --robot.type=omx_follower \
  --robot.port=/dev/omx_follower \
  --robot.id=omx_follower_arm \
  --dataset.repo_id=local/load_easy_mon1 \
  --dataset.episode=0
```

기록이 제대로 됐는지 확인하는 데 쓰고, 정해진 동작 재생 비교(LOD-4)에도 이 명령을 씁니다.

### 학습 `[문서]`

```bash
lerobot-train \
  --dataset.repo_id=local/load_easy_mon1 \
  --policy.type=act \
  --output_dir=outputs/train/act_load_easy_mon1 \
  --job_name=act_load_easy_mon1 \
  --policy.device=cuda
```

- Diffusion Policy는 `--policy.type=diffusion`입니다 `[문서]`.
- `--steps`를 주지 않으면 100,000 스텝입니다. 보통 5~10 에폭이면 된다고 되어 있습니다. 스텝 수는 `에폭 × (전체 프레임 ÷ 배치)`로 계산합니다 `[문서]`.
- 스텝을 줄였으면 `--save_freq`도 맞춰 줄입니다 `[문서]`.

### 추론 `[추정]`

지금 문서는 추론에 `lerobot-rollout`을 씁니다 `[문서]`.

```bash
lerobot-rollout \
  --strategy.type=base \
  --policy.path=outputs/train/act_load_easy_mon1/checkpoints/last/pretrained_model \
  --robot.type=omx_follower \
  --robot.port=/dev/omx_follower \
  --robot.id=omx_follower_arm \
  --robot.cameras="{ wrist: {type: opencv, index_or_path: 0, width: 640, height: 480, fps: 30}, top: {type: opencv, index_or_path: 1, width: 640, height: 480, fps: 30}}" \
  --task="Pick the cube and place it in the tray" \
  --duration=30
```

**추론할 때는 기록할 때와 같은 `robot.id`, 카메라 이름, 해상도, 작업 문장을 써야 합니다** `[문서]`. 그래서 이 값들은 `scripts/env.sh` 한 곳에만 둡니다.

## 5. 학습에 드는 자원

출처: [LeRobot 하드웨어 안내](https://huggingface.co/docs/lerobot/en/hardware_guide)

| 정책 | 필요한 GPU 메모리 (배치 8) | RTX 4090에서 시연 50개 |
|---|---|---|
| ACT | 2~6 GB | 30~60분 |
| Diffusion Policy | 8~14 GB | 2~4시간 |

- CPU만으로는 학습하지 말라고 되어 있습니다 `[문서]`.
- 우리 PC에서 걸리는 시간은 시작 전에 공개 데이터로 재서 아래에 적습니다.

`scripts/train_trial.sh`로 잽니다. 공개 데이터(시연 50개, 약 12,000프레임, 카메라 2대)로 짧게 돌린 값입니다.

| PC | GPU | ACT (배치 8) | Diffusion Policy |
|---|---|---|---|
| 수집용 | RTX 4050, 6 GB | 1.9 스텝/초, 메모리 4.5 GB `[실물]` | 원래 크기(640 × 480): 배치 8과 4는 메모리 부족, 배치 2는 1.46 스텝/초. 절반 크기(320 × 240): 배치 8에서 1.85 스텝/초, 메모리 5.8 GB `[실물]` |
| 학습용 | (월 1에 확인) | (월 1에 측정) | (월 1에 측정) |

- 수집용 PC에서 ACT를 5 에폭 돌리는 데 걸리는 시간: 시연 100개(약 60,000프레임)면 37,500스텝, 약 5.5시간입니다. 50개는 그 절반, 25개는 4분의 1입니다.
- **수집용 PC는 Diffusion Policy를 원래 설정으로 학습할 수 없습니다.** 배치 2는 돌지만 시연 80개를 5 에폭 돌리는 데 약 23시간이 걸립니다. 영상을 절반 크기로 줄이면(`--policy.resize_shape="[240, 320]"`) 배치 8로 돌고 ACT와 같은 속도가 나옵니다. 다만 메모리가 한계에 가깝고(80스텝만 돌려 봤습니다), ACT와 영상 크기가 달라집니다.
- **학습용 PC의 GPU가 무엇인지 아직 모릅니다.** 오프라인 날에만 쓸 수 있어 월 1에 확인하고 측정합니다. 그 결과로 Diffusion Policy를 어디서 어떻게 학습할지 정합니다([sessions/1_mon.md](sessions/1_mon.md)).
- 시스템에 `ffmpeg`가 없어도 학습에서 영상을 읽는 데 문제가 없었습니다 `[실물]`.

## 6. 카메라 배치

- LeRobot 문서는 손목 카메라와 위에서 보는 카메라 2대, 각각 640 × 480, 30 fps를 예시로 듭니다 `[문서]`.
- 카메라는 고정하고, 물체가 화면에 보여야 하며, "카메라 화면만 보고 사람이 그 작업을 할 수 있어야 한다"고 안내합니다 `[문서]`.
- 시연은 50개 이상, 위치마다 10개씩 모으라고 권합니다 `[문서]`.
- 우리 과제는 전체를 보는 카메라에 공급대, 적재함, 팔이 모두 들어와야 합니다. 손목 카메라는 집는 순간을 봅니다 `[추정]`.

## 7. 찾지 못한 것

그리퍼가 벌어지는 폭, 반복 정밀도, 전원 어댑터의 정격, LeRobot의 최소 버전, OMX 전용 기록·학습 명령 예시, 권장 카메라 모델은 공식 문서에서 찾지 못했습니다.
