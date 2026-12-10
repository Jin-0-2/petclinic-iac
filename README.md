# petclinic-iac

중간 프로젝트에서 AWS 콘솔로 구축한 Petclinic(동물병원 접수 시스템) 인프라를 Terraform 코드로 전환한 저장소입니다.

- WEB(Apache, 정적 파일) → WAS(FastAPI) → DB(RDS MySQL) 3-Tier 구조
- network · platform · workload 3계층 모듈, 의존 방향은 network → platform → workload 단방향
- 코드 1벌로 dev / prod 환경 분리 (State key 분리)

## 디렉터리 구조

| 폴더 | 내용 | 과제 단계 |
| --- | --- | --- |
| [`as02/`](as02) | 3계층 모듈 + ALB · ASG · RDS, 단일 환경 | ① ~ ③ |
| [`as03/`](as03) | as02 기반 dev/prod 환경 분리, 코드 품질 검증 (**최종본**) | ④ ~ ⑤ |

```text
as03/
├── providers.tf            # S3 backend (key는 비워 두고 init 시 주입), default_tags
├── variables.tf            # env, DB 비밀번호, 인스턴스 유형 · ASG 크기 등 env factor
├── locals.tf               # namespace = petclinic-<env>, 공통 태그
├── main.tf                 # network → platform → workload 모듈 연결
├── output.tf               # lb_url, global_tags, module
├── terraform.tfvars        # 공통 값 (배포 버전) - 자동 로드
├── env.dev.tfvars          # dev 값
├── env.prod.tfvars         # prod 값
├── env.dev.backend.hcl     # key = dev/petclinic/terraform.tfstate
├── env.prod.backend.hcl    # key = prod/petclinic/terraform.tfstate
└── modules/
    ├── network/            # VPC, 서브넷(public · private-web · was · db × AZ a · b), IGW, NAT, 라우팅
    ├── platform/           # ALB · 리스너 규칙 · 대상 그룹, RDS · DB SG · db_access SG
    └── workload/           # WEB · WAS Launch Template + ASG, 인스턴스 SG, IAM(SSM), user_data 템플릿
```

## 아키텍처

```mermaid
flowchart LR
    user([사용자]) -->|HTTP 80| alb[ALB]

    subgraph vpc[VPC]
        alb -->|"/"| web[WEB ASG<br/>Apache]
        alb -->|"/api/*"| was[WAS ASG<br/>FastAPI :8080]
        was -->|3306| rds[(RDS MySQL)]
        web & was -.->|outbound| nat[NAT GW]
    end
```

- ALB 하나가 경로로 분기합니다. `/api/*`는 `/api`를 떼고 WAS로 전달합니다 (콘솔 구성의 내부 ALB 대체).
- 인스턴스 접속은 SSM Session Manager만 사용합니다 (키 페어 · SSH 없음).
- 애플리케이션은 `user_data`(templatefile)로 설치되고, 배포 버전 태그를 바꾸면 ASG `instance_refresh`로 롤링 교체됩니다.

### 모듈 의존 방향

```mermaid
flowchart LR
    network -->|vpc_id, subnet ids| platform
    network -->|vpc_id, subnet ids| workload
    platform -->|TG ARN, ALB SG, DB 주소, db_access SG| workload
```

DB 보안 그룹은 WAS SG를 직접 참조하지 않습니다. platform이 규칙 없는 `db_access` SG를 만들어 DB SG에서 3306을 허용하고, workload가 이 SG를 WAS Launch Template에 붙여 단방향 의존을 유지합니다.

## 환경 분리

단일 코드에 backend key와 변수 파일만 바꿔 환경을 나눕니다.

| 항목 | dev | prod |
| --- | --- | --- |
| 리소스 이름 | `petclinic-dev-*` | `petclinic-prod-*` |
| 인스턴스 유형 (WEB · WAS) | `t3.small` | `t3.medium` |
| ASG 크기 (min / max / desired) | 1 / 2 / 1 | 2 / 4 / 2 |
| DB 인스턴스 클래스 | `db.t4g.micro` | `db.t4g.small` |
| State key | `dev/petclinic/terraform.tfstate` | `prod/petclinic/terraform.tfstate` |

## 사용 방법

### 사전 조건

- Terraform `>= 1.17.0`, AWS CLI, AWS 자격 증명
- State 버킷 `tf-core-tfstate-jindoring` (ap-northeast-2)이 미리 있어야 합니다
- DB 비밀번호는 파일에 쓰지 않고 환경 변수로 전달합니다

```bash
cd as03
export TF_VAR_infra_db_password='8자 이상 비밀번호'
```

### dev

```bash
terraform init  -backend-config="env.dev.backend.hcl" -reconfigure
terraform plan  -var-file="env.dev.tfvars"
terraform apply -var-file="env.dev.tfvars"
```

### prod

```bash
terraform init  -backend-config="env.prod.backend.hcl" -reconfigure
terraform plan  -var-file="env.prod.tfvars"
terraform apply -var-file="env.prod.tfvars"
```

> 환경을 바꿀 때는 항상 `-reconfigure`로 backend를 다시 지정하고, init한 환경과 `-var-file`의 환경이 같은지 확인한 뒤 apply 합니다.

### 접속 확인

```bash
terraform output lb_url
```

- `http://<ALB 주소>/` → WEB 화면
- `http://<ALB 주소>/api/health` → WAS 헬스 체크
- 대상 그룹의 대상이 healthy가 된 뒤 접속합니다 (user_data 설치 시간 필요)

### 정리

```bash
terraform init    -backend-config="env.dev.backend.hcl" -reconfigure
terraform destroy -var-file="env.dev.tfvars"
```

prod도 같은 방식으로 backend를 바꿔 destroy 합니다. State 버킷은 삭제 대상이 아닙니다.

## 코드 품질 검증

```bash
terraform fmt -check -recursive
terraform validate
tflint --recursive
```

각 모듈에 `terraform.tf`(required_version, required_providers)를 두어 tflint 경고 없이 통과합니다.

## 주의 사항

- `sensitive = true`는 화면 출력만 가립니다. DB 비밀번호는 **State에 평문으로 저장**되므로 State 버킷(암호화 · 접근 제한)으로 보호합니다.
- DB 비밀번호는 apply마다 같은 값을 써야 합니다. 다른 값으로 apply하면 RDS 비밀번호만 바뀌고 실행 중인 WAS는 이전 값을 갖고 있어 DB 접속에 실패합니다.
- ASG가 띄운 EC2 · EBS에는 provider `default_tags`가 적용되지 않습니다.

## 전환하지 않은 리소스

키 페어 · Bastion · SSH 규칙(SSM으로 대체), 내부 ALB(리스너 규칙으로 대체), Route 53 · ACM(HTTPS), CloudWatch · SNS, Parameter Store, NACL, ASG 스케일링 정책
