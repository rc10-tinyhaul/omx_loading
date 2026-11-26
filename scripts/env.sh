# 모든 명령이 함께 쓰는 값입니다. 기록할 때와 추론할 때 이 값이 같아야 합니다.
# 사용: source scripts/env.sh

# 포트: scripts/find_ports.sh 로 찾아 적습니다. udev 규칙을 만들었으면 /dev/omx_follower, /dev/omx_leader
export OMX_FOLLOWER_PORT="${OMX_FOLLOWER_PORT:-/dev/ttyACM0}"
export OMX_LEADER_PORT="${OMX_LEADER_PORT:-/dev/ttyACM1}"
export OMX_FOLLOWER_ID="omx_follower_arm"
export OMX_LEADER_ID="omx_leader_arm"

# 카메라: lerobot-find-cameras opencv 로 찾아 적습니다. 이름(top, wrist)은 바꾸지 않습니다.
export OMX_CAM_TOP="${OMX_CAM_TOP:-0}"
export OMX_CAM_WRIST="${OMX_CAM_WRIST:-2}"
export OMX_CAMERAS="{ top: {type: opencv, index_or_path: ${OMX_CAM_TOP}, width: 640, height: 480, fps: 30}, wrist: {type: opencv, index_or_path: ${OMX_CAM_WRIST}, width: 640, height: 480, fps: 30}}"

# 시연 하나의 최대 길이와 자리 되돌리는 시간 [초]. → 키로 일찍 넘길 수 있습니다.
export OMX_EPISODE_S="${OMX_EPISODE_S:-30}"
export OMX_RESET_S="${OMX_RESET_S:-15}"

# 작업 문장: 데이터셋과 추론에서 같아야 합니다.
export OMX_TASK="Pick the cube and place it in the tray"

# 데이터셋과 가중치를 두는 곳 (저장소 밖이어도 됩니다)
export OMX_DATA_ROOT="${OMX_DATA_ROOT:-$PWD/data}"
export OMX_OUTPUT_ROOT="${OMX_OUTPUT_ROOT:-$PWD/outputs}"
