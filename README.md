# omx_loading

OMX 로봇팔이 모방학습으로 트럭의 적재함에 화물을 싣는 **적재소**입니다. OMX 모방학습 과정(2주)의 프로젝트이며, 결과물은 최종 프로젝트 [tinyhaul](https://github.com/rc10-tinyhaul/tinyhaul)의 적재소로 이어집니다.

로봇을 쓸 수 있는 시간이 오프라인 네 번, 합쳐서 16시간뿐입니다. 그래서 로봇이 없어도 되는 일은 모두 미리 끝내고, 오프라인 날에는 [순서표](docs/sessions/)대로 움직입니다.

## 문서

| 문서 | 내용 |
|---|---|
| [docs/team_guide.md](docs/team_guide.md) | 팀원 안내: 무엇을 하는지, 월요일 전에 할 일, 역할 |
| [docs/prd.md](docs/prd.md) | 무엇을 왜 만드는지, 16시간으로 가능한 범위, 일정 |
| [docs/trd.md](docs/trd.md) | 요구사항과 합격 기준, 최종 프로젝트와 공유하는 값 |
| [docs/setup.md](docs/setup.md) | 장비 사양, 설치, 명령 |
| [docs/jig.md](docs/jig.md) | 제작물의 치수와 만드는 법 |
| [docs/sessions/](docs/sessions/) | 오프라인 날의 분 단위 순서표와 기록 칸 |
| [docs/report_template.md](docs/report_template.md) | 성공률 분석 보고서의 틀 |

## 오프라인 일정

| 세션 | 시간 | 목표 | 순서표 |
|---|---|---|---|
| 시작 전 | | 설치, 제작물, 확인할 것 | [0_prep.md](docs/sessions/0_prep.md) |
| 월 1 | 3시간 | 조종, 화물 규격 확정, 시연 30개 | [1_mon.md](docs/sessions/1_mon.md) |
| 토 1 | 8시간 | 시연 100개, 첫 성공률, 동작 재생 비교 | [2_sat.md](docs/sessions/2_sat.md) |
| 월 2 | 3시간 | 비교 평가, 결과 확정, 시연 영상 | [3_mon.md](docs/sessions/3_mon.md) |
| 토 2 | 2시간 | 발표 | [4_sat.md](docs/sessions/4_sat.md) |

할 일은 [이슈](https://github.com/rc10-tinyhaul/omx_loading/issues)에 있습니다. 이슈마다 어느 세션의 일인지와 로봇이 필요한지가 라벨로 붙어 있습니다. 로봇 없이 할 수 있는 일은 [`온라인`](https://github.com/rc10-tinyhaul/omx_loading/issues?q=is%3Aopen+label%3A%EC%98%A8%EB%9D%BC%EC%9D%B8), 월 1 전에 끝내야 하는 일은 [`시작 전`](https://github.com/rc10-tinyhaul/omx_loading/issues?q=is%3Aopen+label%3A%22%EC%8B%9C%EC%9E%91+%EC%A0%84%22) 라벨로 볼 수 있습니다.

## 빠른 시작

LeRobot 설치는 [docs/setup.md](docs/setup.md)를 따릅니다. 아래 명령은 LeRobot의 가상환경을 켠 셸에서 실행합니다.

```bash
python scripts/check_arms.py               # 두 팔과 쌍(A, B) 확인. 팔을 움직이지 않습니다
python scripts/register_set.py             # 처음 쓰는 쌍만. config/sets.yaml 에 등록
scripts/teleop.sh                          # 텔레오퍼레이션
scripts/record.sh load_easy_mon1 30        # 시연 30개 기록 → load_easy_mon1_A (쌍 이름이 붙음)
scripts/replay.sh load_easy_mon1 0         # 0번 시연 재생
scripts/train.sh act load_easy_mon1        # 학습 (act 또는 diffusion)
scripts/rollout.sh act_load_easy_mon1 30   # 학습한 정책을 30초 실행
```

OMX는 두 쌍이고, 어느 PC에 어느 쌍을 꽂아도 같은 명령으로 됩니다. 꽂힌 쌍은 `config/sets.yaml`에서 자동으로 찾고, 데이터는 쌍마다 나뉩니다([docs/setup.md](docs/setup.md)의 "두 쌍과 여러 PC").

텔레오퍼레이션을 뺀 명령은 공식 문서의 다른 로봇 예시에서 옮긴 것이라, 실물로 확인하기 전입니다([docs/setup.md](docs/setup.md) 4장).

**조종, 재생, 추론 명령을 실행하면 팔이 바로 움직입니다.** 실행 전에 주변을 비우고, 한 사람이 지켜봅니다.

## 이 저장소의 프로그램

LeRobot 없이 돌아갑니다. Python 3.10 이상이면 됩니다.

```bash
pip install -e ".[test]"
python3 -m pytest -q
```

### 평가 기록 (`omx-eval`)

정책을 평가할 때 시도마다 결과를 CSV로 남기고 성공률 표를 냅니다.

```bash
omx-eval positions                 # 평가 위치 5곳
omx-eval record act100             # 위치 5곳 × 5회를 차례로 묻고 results/eval.csv 에 기록
omx-eval summary                   # 정책·위치별 성공률 표 (마크다운)
```

중간에 `q`로 멈췄다가 같은 명령을 다시 실행하면 남은 시도부터 이어집니다.

### 적재소 제어기 (`omx-station`)

최종 프로젝트의 로봇팔 API(`/load`, `/state`, `/stop`)에 답합니다. 지금은 팔 없이 몇 초 뒤 성공을 돌려주는 가짜 실행만 있습니다.

```bash
omx-station --port 8091
curl -X POST localhost:8091/load -d '{"mission": "m-0001", "item": "red", "slot": 0}'
curl localhost:8091/state
curl -X POST localhost:8091/stop
```

## 데이터

데이터셋, 가중치, 영상은 용량이 커서 저장소에 넣지 않습니다(`data/`, `outputs/`는 `.gitignore`에 있습니다). 평가 기록(`results/*.csv`)과 보고서는 저장소에 둡니다.

## 기여

[CONTRIBUTING.md](CONTRIBUTING.md)를 따릅니다.

## 라이선스

[Apache-2.0](LICENSE)
