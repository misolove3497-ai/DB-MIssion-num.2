-- =====================================================================
--  [수정본] 동네 도서관 관리 DB — 관계·외래키 문제를 고친 버전
--  문제 버전(library_quiz)과 비교할 수 있도록 library_fixed 스키마에 만듭니다.
-- =====================================================================

DROP SCHEMA IF EXISTS library_fixed CASCADE;
CREATE SCHEMA library_fixed;
SET search_path TO library_fixed;


CREATE TABLE library_fixed.회원 (
    회원번호   SERIAL      PRIMARY KEY,
    이름       VARCHAR(50) NOT NULL,
    연락처     VARCHAR(20) NOT NULL,
    탈퇴여부   BOOLEAN     NOT NULL DEFAULT FALSE   -- ✅ ④ 지우지 않고 '탈퇴' 표시만
    -- ✅ ② 대출번호목록 칸 삭제
);

CREATE TABLE library_fixed.저자 (
    저자번호   SERIAL      PRIMARY KEY,
    저자명     VARCHAR(50) NOT NULL
);

CREATE TABLE library_fixed.도서 (
    도서번호   SERIAL       PRIMARY KEY,
    제목       VARCHAR(200) NOT NULL,
    출판년도   INT
    -- ✅ ③ 저자번호 칸 삭제 (도서저자 표로 옮김)
);

-- ✅ ③ 중간 테이블: 책 1권 ↔ 저자 여러 명, 저자 1명 ↔ 책 여러 권
CREATE TABLE library_fixed.도서저자 (
    도서번호   INT NOT NULL REFERENCES library_fixed.도서(도서번호),
    저자번호   INT NOT NULL REFERENCES library_fixed.저자(저자번호),
    PRIMARY KEY (도서번호, 저자번호)
);

CREATE TABLE library_fixed.대출 (
    대출번호   SERIAL PRIMARY KEY,
    회원번호   INT    NOT NULL REFERENCES library_fixed.회원(회원번호),   -- ✅ ① 외래키 추가
    도서번호   INT    NOT NULL REFERENCES library_fixed.도서(도서번호),
    대출일     DATE   NOT NULL DEFAULT CURRENT_DATE,
    반납예정일 DATE   NOT NULL
);

CREATE TABLE library_fixed.연체료납부 (
    납부번호   SERIAL PRIMARY KEY,
    회원번호   INT    NOT NULL
               REFERENCES library_fixed.회원(회원번호) ON DELETE RESTRICT, -- ✅ ④ CASCADE → RESTRICT
    대출번호   INT    NOT NULL REFERENCES library_fixed.대출(대출번호),     -- ✅ 보너스: 외래키 추가
    금액       INT    NOT NULL,
    납부일     DATE   NOT NULL DEFAULT CURRENT_DATE
);


-- =====================================================================
--  샘플 데이터 (올바른 버전)
-- =====================================================================

INSERT INTO library_fixed.회원 (이름, 연락처) VALUES
    ('박지민', '010-1111-2222'),
    ('최수아', '010-3333-4444');

INSERT INTO library_fixed.저자 (저자명) VALUES
    ('한강'), ('김영하'), ('정세랑');

-- 공저 책도 1번만 등록
INSERT INTO library_fixed.도서 (제목, 출판년도) VALUES
    ('소년이 온다', 2014),
    ('작별인사',   2022),
    ('우리가 함께 쓴 제주 이야기', 2023);

-- 저자 연결은 중간 테이블에서 (3번 책 = 김영하 + 정세랑)
INSERT INTO library_fixed.도서저자 (도서번호, 저자번호) VALUES
    (1, 1),
    (2, 2),
    (3, 2),
    (3, 3);

INSERT INTO library_fixed.대출 (회원번호, 도서번호, 반납예정일) VALUES
    (1, 1, CURRENT_DATE + 14),
    (1, 3, CURRENT_DATE + 14),
    (2, 2, CURRENT_DATE + 14);

INSERT INTO library_fixed.연체료납부 (회원번호, 대출번호, 금액) VALUES
    (1, 1, 1000),
    (1, 2, 500),
    (2, 3, 1500);


-- =====================================================================
--  시연용: 이제는 잘못된 데이터가 막힌다 (하나씩 드래그해서 실행)
-- =====================================================================

-- ① 없는 회원 999번 대출 → 에러 (foreign key 위반)
-- INSERT INTO library_fixed.대출 (회원번호, 도서번호, 반납예정일) VALUES (999, 1, CURRENT_DATE + 14);

-- ③ 공저 책의 저자 조회
-- SELECT d.제목, j.저자명
-- FROM library_fixed.도서 d
-- JOIN library_fixed.도서저자 dj ON d.도서번호 = dj.도서번호
-- JOIN library_fixed.저자 j     ON dj.저자번호 = j.저자번호
-- ORDER BY d.도서번호;

-- ④ 대출·연체료 기록이 있는 회원 삭제 → 에러 (기록이 남아 있어서 삭제가 막힘)
-- DELETE FROM library_fixed.회원 WHERE 회원번호 = 1;

-- ④ 대신 이렇게 탈퇴 처리
-- UPDATE library_fixed.회원 SET 탈퇴여부 = TRUE WHERE 회원번호 = 1;
