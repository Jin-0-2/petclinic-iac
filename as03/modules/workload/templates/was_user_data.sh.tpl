#!/bin/bash
# =============================================================
# WAS (FastAPI) user_data 템플릿 - Ubuntu 24.04
# Terraform templatefile() 로 렌더링됨
#   - ${was_repo_url}   : WAS 소스 Git 저장소
#   - ${was_port}       : WAS 포트 (외부 ALB의 WAS 대상 그룹 포트와 같아야 함)
#     ALB가 /api/* 를 받아 /api 를 떼고 보내므로 WAS는 /login, /desk ... 그대로 받는다
#   - ${db_host} / ${db_port} / ${db_name} / ${db_user} / ${db_password}
#   - ${seed_password}  : 테스트 계정 비밀번호 (빈 값이면 계정 생성 안 함)
#   - ${cookie_secure}  : HTTPS 서비스면 "true"
# bash 변수는 Terraform 보간과 구분하기 위해 $${...} 로 작성
# 실행 로그: /var/log/cloud-init-output.log
# =============================================================
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
export HOME=/root
export UV_CACHE_DIR=/tmp/uv-cache

APP_USER=was
APP_DIR=/opt/was
PY_VERSION=3.14

# 0. 기본 패키지 (부팅 직후 NAT 경로가 늦게 잡힐 수 있어 재시도)
for i in 1 2 3 4 5; do
  apt-get update -y && break
  echo "apt-get update 실패, 재시도 $${i}/5"
  sleep 10
done
apt-get install -y git curl mysql-client

# 1. uv 설치 → Python 3.14 설치 (Ubuntu 24.04 apt 기본은 3.12라서 uv로 설치)
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh
export UV_PYTHON_INSTALL_DIR=/opt/uv-python
uv python install "$${PY_VERSION}"

# 2. 실행 전용 사용자 (로그인 불가)
id "$${APP_USER}" >/dev/null 2>&1 || useradd --system --home "$${APP_DIR}" --shell /usr/sbin/nologin "$${APP_USER}"

# 3. 소스 받기 + 가상환경 + 패키지 설치
rm -rf "$${APP_DIR}"
git clone --depth 1 "${was_repo_url}" "$${APP_DIR}"
uv venv --python "$${PY_VERSION}" "$${APP_DIR}/.venv"
uv pip install --python "$${APP_DIR}/.venv/bin/python" -r "$${APP_DIR}/requirements.txt"

# 3.5 DB 스키마 적용 (schema.sql은 전부 IF NOT EXISTS → 매 부팅·여러 대 동시 실행해도 안전)
#     WAS는 테이블을 만들지 않으므로, 서비스 시작 전에 여기서 만들어 둔다
SCHEMA_FILE="$${APP_DIR}/schema.sql"
[[ -f "$${SCHEMA_FILE}" ]] || { echo "schema.sql이 없다: $${SCHEMA_FILE}" >&2; exit 1; }

# 비밀번호를 커맨드라인(ps 노출)이나 셸 변수(특수문자 해석)로 넘기지 않도록 접속 정보 파일을 쓴다
DB_CNF=/root/.was-db.cnf
install -m 600 /dev/null "$${DB_CNF}"
cat > "$${DB_CNF}" <<'EOF'
[client]
host="${db_host}"
port=${db_port}
user="${db_user}"
password="${db_password}"
EOF

# RDS가 막 생성된 직후라 DNS·접속이 늦을 수 있어 재시도
for i in 1 2 3 4 5 6; do
  mysql --defaults-extra-file="$${DB_CNF}" -e "SELECT 1" >/dev/null 2>&1 && break
  [[ $${i} -eq 6 ]] && { echo "DB 접속 실패: ${db_host}:${db_port}" >&2; rm -f "$${DB_CNF}"; exit 1; }
  echo "DB 접속 대기, 재시도 $${i}/6"
  sleep 10
done

mysql --defaults-extra-file="$${DB_CNF}" < "$${SCHEMA_FILE}"
rm -f "$${DB_CNF}"
echo "DB 스키마 적용 완료"

# 4. .env 작성 (클라우드: 0.0.0.0 으로 바인딩해야 ALB가 접근 가능)
cat > "$${APP_DIR}/.env" <<'EOF'
WAS_HOST=0.0.0.0
WAS_PORT=${was_port}

DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
DB_POOL_SIZE=5

COOKIE_SECURE=${cookie_secure}
SESSION_HOURS=8

SEED_PASSWORD=${seed_password}
EOF

chown -R "$${APP_USER}:$${APP_USER}" "$${APP_DIR}"
chmod 600 "$${APP_DIR}/.env"   # 비밀번호가 들어 있으므로 소유자만 읽기

# 5. systemd 서비스 등록 (워커가 죽으면 main이 SIGTERM으로 종료 → Restart=always 필수)
cat > /etc/systemd/system/was.service <<'EOF'
[Unit]
Description=PetClinic WAS (FastAPI)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=was
WorkingDirectory=/opt/was
ExecStart=/opt/was/.venv/bin/python start.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now was.service

# 6. 헬스체크 (로그용, 최대 30초 대기)
for i in $(seq 1 15); do
  if curl -fsS "http://localhost:${was_port}/health"; then
    echo ""
    echo "WAS 기동 완료 ($${i}회차)"
    break
  fi
  sleep 2
done

echo "user_data 완료: $${SECONDS}초 소요"
