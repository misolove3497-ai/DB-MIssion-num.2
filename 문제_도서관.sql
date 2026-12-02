-- =====================================================================
--  [문제] 동네 도서관 관리 DB — 관계·외래키에 문제가 숨어 있는 버전
--  library_quiz 스키마에 만듭니다. (정답은 library_fixed / 정답_도서관.sql)
--
--  📝 문제: 아래 설계에는 관계·외래키 문제가 4개(+보너스 1개) 숨어 있습니다.
--     1) 테이블 정의를 읽고 이상한 곳을 찾아보세요.
--     2) 맨 아래 '시연' 쿼리를 하나씩 실행해서 실제로 어떤 일이 생기는지 확인하세요.
--     3) 어떻게 고쳐야 할지 적어 본 뒤 해설(도서관_해설.md)과 비교하세요.
--
--  💡 힌트
--     ① 대출 기록이 '존재하지 않는 회원'을 가리킬 수 있을까?
--     ② 한 칸에 값이 여러 개 들어가 있는 곳은?
--     ③ 저자가 2명인 책은 어떻게 저장되고 있을까?
--     ④ 회원을 지우면 돈 낸 기록은 어떻게 될까?
--     보너스: ①과 같은 문제가 다른 테이블에도 있다.
-- =====================================================================

DROP SCHEMA IF EXISTS library_quiz CASCADE;
CREATE SCHEMA library_quiz;
SET search_path TO library_quiz;


CREATE TABLE library_quiz.회원 (
    회원번호     SERIAL       PRIMARY KEY,
    이름         VARCHAR(50)  NOT NULL,
    연락처       VARCHAR(20)  NOT NULL,
    대출번호목록 VARCHAR(100)          -- 예: '1,2'
);

CREATE TABLE library_quiz.저자 (
    저자번호   SERIAL      PRIMARY KEY,
    저자명     VARCHAR(50) NOT NULL
);

CREATE TABLE library_quiz.도서 (
    도서번호   SERIAL       PRIMARY KEY,
    제목       VARCHAR(200) NOT NULL,
    출판년도   INT,
    저자번호   INT          REFERENCES library_quiz.저자(저자번호)
);

CREATE TABLE library_quiz.대출 (
    대출번호   SERIAL PRIMARY KEY,
    회원번호   INT    NOT NULL,
    도서번호   INT    NOT NULL REFERENCES library_quiz.도서(도서번호),
    대출일     DATE   NOT NULL DEFAULT CURRENT_DATE,
    반납예정일 DATE   NOT NULL
);

CREATE TABLE library_quiz.연체료납부 (
    납부번호   SERIAL PRIMARY KEY,
    회원번호   INT    NOT NULL
               REFERENCES library_quiz.회원(회원번호) ON DELETE CASCADE,
    대출번호   INT    NOT NULL,
    금액       INT    NOT NULL,
    납부일     DATE   NOT NULL DEFAULT CURRENT_DATE
);


-- =====================================================================
--  샘플 데이터
-- =====================================================================

INSERT INTO library_quiz.회원 (이름, 연락처, 대출번호목록) VALUES
    ('박지민', '010-1111-2222', '1,2'),
    ('최수아', '010-3333-4444', '3');

INSERT INTO library_quiz.저자 (저자명) VALUES
    ('한강'), ('김영하'), ('정세랑');

-- 저자가 2명인 책(3번)은 저자 수만큼 따로 등록하는 수밖에 없음
INSERT INTO library_quiz.도서 (제목, 출판년도, 저자번호) VALUES
    ('소년이 온다', 2014, 1),
    ('작별인사',   2022, 2),
    ('우리가 함께 쓴 제주 이야기', 2023, 2),
    ('우리가 함께 쓴 제주 이야기', 2023, 3);

INSERT INTO library_quiz.대출 (회원번호, 도서번호, 반납예정일) VALUES
    (1, 1, CURRENT_DATE + 14),
    (1, 3, CURRENT_DATE + 14),
    (2, 2, CURRENT_DATE + 14);

INSERT INTO library_quiz.연체료납부 (회원번호, 대출번호, 금액) VALUES
    (1, 1, 1000),
    (1, 2, 500),
    (2, 3, 1500);


-- =====================================================================
--  시연: 이 설계에서는 잘못된 데이터가 그냥 들어간다 (블록 하나씩 실행)
--  각 블록에 SET search_path를 넣어 둬서 따로 실행해도 됩니다.
-- =====================================================================

-- [①] 없는 회원 999번이 책을 빌림 → 에러 없이 들어감
-- SET search_path TO library_quiz;
-- INSERT INTO library_quiz.대출 (회원번호, 도서번호, 반납예정일) VALUES (999, 1, CURRENT_DATE + 14);
-- SELECT 대출번호, 회원번호, 도서번호 FROM library_quiz.대출 WHERE 회원번호 = 999;

-- [②] "3번 대출을 한 회원은?" → 문자열 검색이라 '3'이 들어간 '13', '23'도 걸림
-- SET search_path TO library_quiz;
-- UPDATE library_quiz.회원 SET 대출번호목록 = '13' WHERE 회원번호 = 1;
-- SELECT 이름, 대출번호목록 FROM library_quiz.회원 WHERE 대출번호목록 LIKE '%3%';
--   → 박지민('13')과 최수아('3')가 둘 다 나옴

-- [③] 책 목록을 보면 같은 책이 2번 나옴 / 책 권수도 틀림
-- SET search_path TO library_quiz;
-- SELECT 도서번호, 제목, 저자번호 FROM library_quiz.도서 ORDER BY 도서번호;
-- SELECT COUNT(*) AS 책_권수 FROM library_quiz.도서;   -- 실제로는 3권인데 4가 나옴

-- [④] 회원 1번 삭제 → 연체료 기록이 같이 사라지고, 대출 기록은 주인 없이 남음
-- SET search_path TO library_quiz;
-- DELETE FROM library_quiz.회원 WHERE 회원번호 = 1;
-- SELECT * FROM library_quiz.연체료납부;   -- 박지민이 낸 1000원, 500원 기록이 없어짐
-- SELECT * FROM library_quiz.대출;         -- 회원번호 1인 대출은 그대로 남아 있음 (고아 데이터)

-- [보너스] 없는 대출 777번에 대한 연체료 납부 → 에러 없이 들어감
-- SET search_path TO library_quiz;
-- INSERT INTO library_quiz.연체료납부 (회원번호, 대출번호, 금액) VALUES (2, 777, 3000);
