-- =====================================================================
--  시연용 쿼리 (VS Code SQLTools에서 한 블록씩 선택 → Ctrl+E Ctrl+E)
--  먼저 정답_도서관.sql 을 전체 실행해서 테이블을 만들어 두세요.
--  각 블록 맨 위에 search_path를 넣어 둬서 따로 실행해도 library_fixed를 봅니다.
-- =====================================================================

-- [0] 테이블·데이터 확인
SET search_path TO library_fixed;
SELECT * FROM library_fixed.회원;

-- [①] 없는 회원 999번 대출 → 에러 (foreign key 위반)
SET search_path TO library_fixed;
INSERT INTO library_fixed.대출 (회원번호, 도서번호, 반납예정일) VALUES (999, 1, CURRENT_DATE + 14);

-- [③] 공저 책의 저자 조회
SET search_path TO library_fixed;
SELECT d.제목, j.저자명
FROM library_fixed.도서 d
JOIN library_fixed.도서저자 dj ON d.도서번호 = dj.도서번호
JOIN library_fixed.저자 j     ON dj.저자번호 = j.저자번호
ORDER BY d.도서번호;

-- [④] 대출·연체료 기록이 있는 회원 삭제 → 에러 (삭제가 막힘)
SET search_path TO library_fixed;
DELETE FROM library_fixed.회원 WHERE 회원번호 = 1;

-- [④] 대신 탈퇴 처리
SET search_path TO library_fixed;
UPDATE library_fixed.회원 SET 탈퇴여부 = TRUE WHERE 회원번호 = 1;
SELECT * FROM library_fixed.회원;
