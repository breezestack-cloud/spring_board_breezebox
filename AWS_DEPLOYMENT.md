# AWS EC2 + RDS MySQL 배포 가이드

## 1. AWS RDS MySQL 인스턴스 생성

### RDS 인스턴스 생성 단계:
1. AWS 콘솔 → RDS → 데이터베이스 생성
2. 엔진 선택: **MySQL** (버전 8.0 이상 권장)
3. 템플릿: 프로덕션 사용 시 "프로덕션" 선택
4. 설정:
   - DB 인스턴스 식별자: `board-db` (원하는 이름)
   - 마스터 사용자 이름: `admin` (또는 원하는 이름)
   - 마스터 암호: 강력한 비밀번호 설정
5. 인스턴스 구성: `db.t3.micro` (무료 티어) 또는 더 큰 인스턴스
6. 스토리지: 기본값 사용 (20GB)
7. 연결: 
   - 퍼블릭 액세스: **예** (또는 VPC 설정에 따라)
   - VPC 보안 그룹: 새로 생성 또는 기존 사용
8. 데이터베이스 이름: `boarddb`
9. 백업: 자동 백업 활성화 권장
10. 생성 완료 후 엔드포인트 주소 확인

## 2. RDS 보안 그룹 설정

### 인바운드 규칙 추가:
- 유형: MySQL/Aurora
- 프로토콜: TCP
- 포트: 3306
- 소스: EC2 인스턴스의 보안 그룹 또는 특정 IP

## 3. EC2 인스턴스 설정

### 3.1 Java 및 애플리케이션 설치
```bash
# Java 17 설치 확인
java -version

# 애플리케이션 디렉토리 생성
sudo mkdir -p /opt/board-app
sudo chown ec2-user:ec2-user /opt/board-app
```

### 3.2 애플리케이션 빌드 및 배포
```bash
# 로컬에서 빌드
./gradlew clean build

# JAR 파일을 EC2로 전송
scp build/libs/basic-0.0.1-SNAPSHOT.jar ec2-user@your-ec2-ip:/opt/board-app/
```

### 3.3 환경 변수 설정
EC2 인스턴스에서 환경 변수 파일 생성:

```bash
# 환경 변수 파일 생성
sudo nano /opt/board-app/.env
```

다음 내용 추가 (RDS 엔드포인트와 정보를 실제 값으로 변경):
```bash
SPRING_PROFILES_ACTIVE=prod
SPRING_DATASOURCE_URL=jdbc:mysql://your-rds-endpoint.region.rds.amazonaws.com:3306/boarddb?useSSL=true&serverTimezone=Asia/Seoul&characterEncoding=UTF-8
SPRING_DATASOURCE_USERNAME=admin
SPRING_DATASOURCE_PASSWORD=your-password
```

### 3.4 Systemd 서비스 설정 (선택사항)
```bash
sudo nano /etc/systemd/system/board-app.service
```

다음 내용 추가:
```ini
[Unit]
Description=Board Application
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/board-app
EnvironmentFile=/opt/board-app/.env
ExecStart=/usr/bin/java -jar /opt/board-app/basic-0.0.1-SNAPSHOT.jar
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

서비스 시작:
```bash
sudo systemctl daemon-reload
sudo systemctl enable board-app
sudo systemctl start board-app
sudo systemctl status board-app
```

## 4. 수동 실행 방법

환경 변수를 직접 설정하여 실행:
```bash
cd /opt/board-app
export SPRING_PROFILES_ACTIVE=prod
export SPRING_DATASOURCE_URL=jdbc:mysql://your-rds-endpoint.region.rds.amazonaws.com:3306/boarddb?useSSL=true&serverTimezone=Asia/Seoul&characterEncoding=UTF-8
export SPRING_DATASOURCE_USERNAME=admin
export SPRING_DATASOURCE_PASSWORD=your-password

java -jar basic-0.0.1-SNAPSHOT.jar
```

또는 환경 변수 파일 사용:
```bash
source /opt/board-app/.env
java -jar basic-0.0.1-SNAPSHOT.jar
```

## 5. 연결 테스트

### RDS 연결 확인:
```bash
# MySQL 클라이언트 설치 (선택사항)
sudo yum install mysql -y

# RDS 연결 테스트
mysql -h your-rds-endpoint.region.rds.amazonaws.com -u admin -p
```

애플리케이션 로그 확인:
```bash
# Systemd 사용 시
sudo journalctl -u board-app -f

# 수동 실행 시
tail -f /opt/board-app/application.log
```

## 6. 데이터베이스 초기화

첫 실행 시 `spring.jpa.hibernate.ddl-auto=update`로 인해 테이블이 자동 생성됩니다.
이후에는 `validate`로 변경하여 안전하게 운영할 수 있습니다.

## 7. 백업 및 복구

### RDS 자동 백업:
- RDS 콘솔에서 자동 백업 기간 설정
- 수동 스냅샷 생성 가능

### 수동 백업:
```bash
mysqldump -h your-rds-endpoint -u admin -p boarddb > backup.sql
```

## 8. 트러블슈팅

### 연결 오류 시 확인사항:
1. RDS 엔드포인트 주소 확인
2. 보안 그룹 인바운드 규칙 확인
3. 데이터베이스 이름 확인 (`boarddb`)
4. 사용자 이름/비밀번호 확인
5. 애플리케이션 로그 확인

### 로그 확인:
```bash
# 애플리케이션 로그
sudo journalctl -u board-app -n 100

# 시스템 로그
dmesg | tail
```

## 9. 보안 권장사항

1. **환경 변수 파일 권한 설정**:
```bash
chmod 600 /opt/board-app/.env
```

2. **RDS 보안 그룹**: EC2 인스턴스의 보안 그룹만 허용
3. **SSL 연결**: RDS에서 SSL 인증서 다운로드하여 사용 (선택사항)
4. **비밀번호**: 강력한 비밀번호 사용 및 정기적 변경

## 10. 모니터링

- CloudWatch에서 RDS 메트릭 모니터링
- 애플리케이션 로그를 CloudWatch Logs로 전송 (선택사항)
