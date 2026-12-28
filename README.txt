융합탐구부 슬라임 카페 예약 사이트

구성
- reservation/index.html : 예약자 전용 모바일 웹사이트
- admin/index.html : 관리자 전용 웹사이트
- 각 폴더의 style.css : 공통 디자인/글꼴
- 각 폴더의 config.js : Supabase 프로젝트 URL 및 Publishable(anon) Key
- schema.sql : 데이터베이스 테이블, 권한, 예약 접수 함수, Realtime 설정

최종 운영 구조
예약자 사이트와 관리자 사이트는 서로 다른 URL로 호스팅합니다.
두 사이트는 동일한 Supabase 프로젝트를 사용하므로 예약 데이터가 공유됩니다.
방문자는 앱이나 프로그램을 설치하지 않고 휴대전화 브라우저에서 예약 URL을 엽니다.
관리자는 별도 URL에서 Supabase Auth 계정으로 로그인합니다.

연결 순서
1. Supabase 프로젝트를 생성합니다.
2. SQL Editor에서 schema.sql 전체를 실행합니다.
3. Project Settings > API에서 Project URL과 Publishable key(또는 anon public key)를 확인합니다.
4. reservation/config.js와 admin/config.js의 값을 같은 Supabase 프로젝트 값으로 설정합니다.
5. Supabase Authentication에서 관리자 계정을 직접 생성합니다. 공개 회원가입은 비활성화하고 관리자 계정만 생성하세요.
6. GitHub Pages를 통해 배포합니다.

보안
- Publishable/anon key는 브라우저에 넣어도 되는 공개 키입니다. 데이터 보호는 RLS 정책으로 수행합니다.
- Secret key, service_role key, DB 비밀번호는 config.js나 HTML에 절대 넣지 마세요.
- 관리자 계정만 authenticated 역할을 가지도록 관리하세요.
- 전화번호는 DB UNIQUE 제약으로 중복 접수를 차단합니다. 보관된 예약도 중복 차단에 포함됩니다.
