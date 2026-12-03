#!/bin/bash
# =============================================================
# WEB (Apache) user_data 템플릿 - Ubuntu 24.04
# Terraform templatefile() 로 렌더링됨
#   - ${backend_host} : 내부 ALB DNS 이름
#   - ${backend_port} : 내부 ALB 리스너 포트
#   - ${web_repo_url} : 정적 파일 Git 저장소
# bash 변수는 Terraform 보간과 구분하기 위해 $${...} 로 작성
# 실행 로그: /var/log/cloud-init-output.log
# =============================================================
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

WEB_ROOT=/var/www/html
SRC_DIR=/tmp/aws2-web

# 0. 패키지 설치 (부팅 직후 NAT 경로가 늦게 잡힐 수 있어 재시도)
for i in 1 2 3 4 5; do
  apt-get update -y && break
  echo "apt-get update 실패, 재시도 $${i}/5"
  sleep 10
done
apt-get install -y apache2 git

# 1. 모듈 활성화 (proxy.conf, zz-hardening.conf 에서 사용)
a2enmod proxy proxy_http headers

# 2. 정적 파일 배포 (필요 파일만)
rm -rf "$${SRC_DIR}"
git clone --depth 1 "${web_repo_url}" "$${SRC_DIR}"
cp "$${SRC_DIR}"/{index.html,app.js,api.js,desk.js,vet.js,style.css} "$${WEB_ROOT}/"
chmod -R o+rX "$${WEB_ROOT}"

# 3. 프록시 설정 (/api/ → 내부 ALB)
cat > /etc/apache2/conf-available/proxy.conf <<'EOF'
ProxyPreserveHost On
ProxyTimeout 30
ProxyPass        /api/docs !
ProxyPass        /api/redoc !
ProxyPass        /api/openapi.json !
ProxyPass        /api/ http://${backend_host}:${backend_port}/ disablereuse=On
ProxyPassReverse /api/ http://${backend_host}:${backend_port}/
EOF

# 4. 보안 설정 (버전 숨김, 디렉터리 목록 차단, 보안 헤더)
cat > /etc/apache2/conf-available/zz-hardening.conf <<'EOF'
ServerTokens Prod
ServerSignature Off

<Directory "/var/www/html">
    Options -Indexes
</Directory>

Header always set X-Content-Type-Options "nosniff"
Header always set X-Frame-Options "DENY"
EOF

a2enconf proxy zz-hardening

# 5. 문법 확인 후 적용 (실패 시 set -e 로 중단 → cloud-init 로그에 원인 남음)
apachectl configtest
systemctl enable apache2
systemctl restart apache2

# 6. 동작 확인 (로그용)
curl -s -o /dev/null -w "index.html -> %%{http_code}\n" http://localhost/
curl -s -o /dev/null -w "app.js     -> %%{http_code}\n" http://localhost/app.js

echo "user_data 완료: $${SECONDS}초 소요"
