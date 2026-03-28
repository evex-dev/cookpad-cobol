      *> ============================================================
      *> COOKPAD-API.cbl
      *>
      *> Cookpad 公開 API サブプログラム群。
      *> Python の client.py の各メソッドに対応する。
      *>
      *> 各サブプログラムは COOKPAD-HTTP を CALL して HTTP GET を行い、
      *> COOKPAD-PARSE-* を CALL して結果を COBOL 構造体に変換する。
      *> ============================================================

      *> ------------------------------------------------------------
      *> COOKPAD-SEARCH
      *> レシピ検索
      *> Python: Cookpad.search_recipes() に対応
      *>
      *> CALL "COOKPAD-SEARCH" USING
      *>     LK-QUERY      (PIC X(256))   -- 検索キーワード
      *>     LK-PAGE       (PIC 9(5))     -- ページ番号
      *>     LK-PER-PAGE   (PIC 9(3))     -- 1ページの件数
      *>     LK-RESP       (SearchResponse 相当)
      *>     LK-ERR        (PIC 9(3))     -- エラーコード
      *> ------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-SEARCH.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PATH      PIC X(256)   VALUE SPACES.
       01 WS-PARAMS    PIC X(1024)  VALUE SPACES.
       01 WS-BODY      PIC X(65536) VALUE SPACES.
       01 WS-STATUS    PIC S9(9) COMP-5 VALUE 0.
       01 WS-KEY       PIC X(256)   VALUE SPACES.
       01 WS-SVAL      PIC X(512)   VALUE SPACES.
       01 WS-NVAL      PIC S9(9) COMP-5 VALUE 0.
       01 WS-ARR-SZ    PIC S9(9) COMP-5 VALUE 0.
       01 WS-IDX       PIC 9(5)     VALUE 0.
       01 WS-ITYPE     PIC X(16)    VALUE SPACES.
       01 WS-COUNT     PIC 9(3)     VALUE 0.
       01 WS-ENC-QUERY PIC X(768)   VALUE SPACES.

       LINKAGE SECTION.
       01 LK-QUERY   PIC X(256).
       01 LK-PAGE    PIC 9(5).
       01 LK-PER-PAGE PIC 9(3).
       01 LK-RESP.
          05 LK-TOTAL-COUNT  PIC 9(10).
          05 LK-NEXT-PAGE    PIC 9(5).
          05 LK-COUNT        PIC 9(3).
          05 LK-LIST         OCCURS 30 TIMES.
             10 LK-RCP-ID    PIC 9(10).
             10 LK-RCP-TITLE PIC X(256).
             10 LK-RCP-IMG   PIC X(512).
             10 LK-RCP-USER  PIC X(128).
             10 LK-RCP-SNAPS PIC 9(7).
             10 LK-RCP-INGS  PIC 9(3).
       01 LK-ERR     PIC 9(3).

       PROCEDURE DIVISION USING LK-QUERY LK-PAGE LK-PER-PAGE
                                LK-RESP LK-ERR.

           MOVE 0 TO LK-ERR
           INITIALIZE LK-RESP

           MOVE "/search_results" TO WS-PATH
           CALL "URL-ENCODE" USING LK-QUERY WS-ENC-QUERY
           STRING
               "query="
                   DELIMITED SIZE
               FUNCTION TRIM(WS-ENC-QUERY TRAILING)
                   DELIMITED SIZE
               "&page="       DELIMITED SIZE
               LK-PAGE        DELIMITED SIZE
               "&per_page="   DELIMITED SIZE
               LK-PER-PAGE    DELIMITED SIZE
               "&order=recent&must_have_cooksnaps=false"
                   DELIMITED SIZE
               "&minimum_number_of_cooksnaps=0"
                   DELIMITED SIZE
               "&must_have_photo_in_steps=false"
                   DELIMITED SIZE
               "&from_delicious_ways=false"
                   DELIMITED SIZE
               "&search_source=recipe.search.typed_query"
                   DELIMITED SIZE
               "&supported_types=search_results/recipe"
                   DELIMITED SIZE
               INTO WS-PARAMS
           END-STRING

           CALL "COOKPAD-HTTP" USING WS-PATH WS-PARAMS WS-BODY WS-STATUS

      *> ステータスコードでエラー判定（Python: _request() のステータス分岐）
           EVALUATE WS-STATUS
               WHEN 401 MOVE 401 TO LK-ERR  EXIT PROGRAM
               WHEN 404 MOVE 404 TO LK-ERR  EXIT PROGRAM
               WHEN 429 MOVE 429 TO LK-ERR  EXIT PROGRAM
               WHEN OTHER
                   IF WS-STATUS >= 400
                       MOVE 400 TO LK-ERR
                       EXIT PROGRAM
                   END-IF
           END-EVALUATE

      *> JSON パース
           CALL "JSON-PARSE" USING WS-BODY

      *> extra.total_count
           MOVE "extra.total_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-TOTAL-COUNT

      *> extra.links.next.page
           MOVE "extra.links.next.page" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-NEXT-PAGE

      *> result 配列の件数を取得
           MOVE "result" TO WS-KEY
           CALL "JSON-GET-ARRAY-SIZE" USING WS-KEY WS-ARR-SZ

           MOVE 0 TO WS-COUNT
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > WS-ARR-SZ OR WS-IDX > 30
      *>       配列 result[WS-IDX-1] を選択
               COMPUTE WS-NVAL = WS-IDX - 1
               CALL "JSON-SELECT-ARRAY-ITEM" USING WS-KEY WS-NVAL

      *>       type チェック: "search_results/recipe" のみ取り込む
               MOVE "type" TO WS-ITYPE
               CALL "JSON-GET-STRING" USING WS-ITYPE WS-SVAL
               IF FUNCTION TRIM(WS-SVAL TRAILING) =
                   "search_results/recipe"
                   ADD 1 TO WS-COUNT
                   MOVE "id" TO WS-KEY
                   CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
                   MOVE WS-NVAL TO LK-RCP-ID(WS-COUNT)
                   MOVE "title" TO WS-KEY
                   CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
                   MOVE FUNCTION TRIM(WS-SVAL TRAILING)
                       TO LK-RCP-TITLE(WS-COUNT)
                   MOVE "image.url" TO WS-KEY
                   CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
                   MOVE FUNCTION TRIM(WS-SVAL TRAILING)
                       TO LK-RCP-IMG(WS-COUNT)
                   MOVE "user.name" TO WS-KEY
                   CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
                   MOVE FUNCTION TRIM(WS-SVAL TRAILING)
                       TO LK-RCP-USER(WS-COUNT)
                   MOVE "cooksnaps_count" TO WS-KEY
                   CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
                   MOVE WS-NVAL TO LK-RCP-SNAPS(WS-COUNT)
               END-IF
      *>       ルートを戻す
               MOVE "result" TO WS-KEY
               CALL "JSON-RESTORE-ROOT" USING WS-BODY
           END-PERFORM

           MOVE WS-COUNT TO LK-COUNT
           CALL "JSON-FREE"
           EXIT PROGRAM.

       END PROGRAM COOKPAD-SEARCH.

      *> ------------------------------------------------------------
      *> COOKPAD-GET-RECIPE
      *> レシピ詳細取得
      *> Python: Cookpad.get_recipe() に対応
      *>
      *> CALL "COOKPAD-GET-RECIPE" USING
      *>     LK-RECIPE-ID  (PIC 9(10))
      *>     LK-RECIPE     (WS-RECIPE 相当)
      *>     LK-ERR        (PIC 9(3))
      *> ------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-GET-RECIPE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PATH    PIC X(256)   VALUE SPACES.
       01 WS-PARAMS  PIC X(1024)  VALUE SPACES.
       01 WS-BODY    PIC X(65536) VALUE SPACES.
       01 WS-STATUS  PIC S9(9) COMP-5 VALUE 0.
       01 WS-ID-EDIT PIC Z(9)9    VALUE 0.
       01 WS-KEY     PIC X(256)   VALUE SPACES.

       LINKAGE SECTION.
       01 LK-RECIPE-ID  PIC 9(10).
       01 LK-RECIPE.
          05 LK-RCP-ID           PIC 9(10).
          05 LK-RCP-TITLE        PIC X(256).
          05 LK-RCP-STORY        PIC X(1024).
          05 LK-RCP-SERVING      PIC X(64).
          05 LK-RCP-COOK-TIME    PIC X(64).
          05 LK-RCP-PUBLISHED    PIC X(32).
          05 LK-RCP-HALL-FAME    PIC 9(1).
          05 LK-RCP-COOKSNAPS    PIC 9(7).
          05 LK-RCP-IMAGE-URL    PIC X(512).
          05 LK-RCP-ADVICE       PIC X(512).
          05 LK-RCP-BOOKMARKS    PIC 9(7).
          05 LK-RCP-VIEWS        PIC 9(10).
          05 LK-RCP-COMMENTS     PIC 9(7).
          05 LK-RCP-HREF         PIC X(512).
          05 LK-RCP-COUNTRY      PIC X(4).
          05 LK-RCP-LANGUAGE     PIC X(4).
          05 LK-RCP-PREMIUM      PIC 9(1).
          05 LK-RCP-USER-ID      PIC 9(10).
          05 LK-RCP-USER-NAME    PIC X(128).
       01 LK-ERR     PIC 9(3).

       PROCEDURE DIVISION USING LK-RECIPE-ID LK-RECIPE LK-ERR.

           MOVE 0 TO LK-ERR
           INITIALIZE LK-RECIPE

           MOVE LK-RECIPE-ID TO WS-ID-EDIT
           STRING "/recipes/" DELIMITED SIZE
                  FUNCTION TRIM(WS-ID-EDIT LEADING) DELIMITED SIZE
               INTO WS-PATH
           END-STRING
           MOVE SPACES TO WS-PARAMS

           CALL "COOKPAD-HTTP" USING WS-PATH WS-PARAMS WS-BODY WS-STATUS

           EVALUATE WS-STATUS
               WHEN 401 MOVE 401 TO LK-ERR  EXIT PROGRAM
               WHEN 404 MOVE 404 TO LK-ERR  EXIT PROGRAM
               WHEN 429 MOVE 429 TO LK-ERR  EXIT PROGRAM
               WHEN OTHER
                   IF WS-STATUS >= 400
                       MOVE 400 TO LK-ERR
                       EXIT PROGRAM
                   END-IF
           END-EVALUATE

      *> Python: parse_recipe(data["result"]) に対応
      *> JSON パース後に "result" キーへ移動してから PARSE を呼ぶ
           CALL "JSON-PARSE" USING WS-BODY
           MOVE "result" TO WS-KEY
           CALL "JSON-SELECT-KEY" USING WS-KEY
           CALL "COOKPAD-PARSE-RECIPE" USING LK-RECIPE
           CALL "JSON-FREE"
           EXIT PROGRAM.

       END PROGRAM COOKPAD-GET-RECIPE.

      *> ------------------------------------------------------------
      *> COOKPAD-SEARCH-USERS
      *> ユーザー検索
      *> Python: Cookpad.search_users() に対応
      *>
      *> CALL "COOKPAD-SEARCH-USERS" USING
      *>     LK-QUERY     (PIC X(256))
      *>     LK-PAGE      (PIC 9(5))
      *>     LK-PER-PAGE  (PIC 9(3))
      *>     LK-RESP      (UsersResponse 相当)
      *>     LK-ERR       (PIC 9(3))
      *> ------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-SEARCH-USERS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PATH      PIC X(256)   VALUE SPACES.
       01 WS-PARAMS    PIC X(1024)  VALUE SPACES.
       01 WS-BODY      PIC X(65536) VALUE SPACES.
       01 WS-STATUS    PIC S9(9) COMP-5 VALUE 0.
       01 WS-KEY       PIC X(256)   VALUE SPACES.
       01 WS-SVAL      PIC X(512)   VALUE SPACES.
       01 WS-NVAL      PIC S9(9) COMP-5 VALUE 0.
       01 WS-ARR-SZ    PIC S9(9) COMP-5 VALUE 0.
       01 WS-IDX       PIC 9(5)     VALUE 0.
       01 WS-ENC-QUERY PIC X(768)   VALUE SPACES.

       LINKAGE SECTION.
       01 LK-QUERY   PIC X(256).
       01 LK-PAGE    PIC 9(5).
       01 LK-PER-PAGE PIC 9(3).
       01 LK-RESP.
          05 LK-TOTAL-COUNT  PIC 9(10).
          05 LK-NEXT-PAGE    PIC 9(5).
          05 LK-COUNT        PIC 9(3).
          05 LK-LIST         OCCURS 20 TIMES.
             10 LK-USR-ID    PIC 9(10).
             10 LK-USR-NAME  PIC X(128).
             10 LK-USR-RCNT  PIC 9(7).
             10 LK-USR-FLWR  PIC 9(7).
       01 LK-ERR     PIC 9(3).

       PROCEDURE DIVISION USING LK-QUERY LK-PAGE LK-PER-PAGE
                                LK-RESP LK-ERR.

           MOVE 0 TO LK-ERR
           INITIALIZE LK-RESP

           MOVE "/users" TO WS-PATH
           CALL "URL-ENCODE" USING LK-QUERY WS-ENC-QUERY
           STRING
               "query="     DELIMITED SIZE
               FUNCTION TRIM(WS-ENC-QUERY TRAILING) DELIMITED SIZE
               "&page="     DELIMITED SIZE
               LK-PAGE      DELIMITED SIZE
               "&per_page=" DELIMITED SIZE
               LK-PER-PAGE  DELIMITED SIZE
               INTO WS-PARAMS
           END-STRING

           CALL "COOKPAD-HTTP" USING WS-PATH WS-PARAMS WS-BODY WS-STATUS

           EVALUATE WS-STATUS
               WHEN 401 MOVE 401 TO LK-ERR  EXIT PROGRAM
               WHEN 404 MOVE 404 TO LK-ERR  EXIT PROGRAM
               WHEN 429 MOVE 429 TO LK-ERR  EXIT PROGRAM
               WHEN OTHER
                   IF WS-STATUS >= 400
                       MOVE 400 TO LK-ERR
                       EXIT PROGRAM
                   END-IF
           END-EVALUATE

           CALL "JSON-PARSE" USING WS-BODY

           MOVE "extra.total_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-TOTAL-COUNT

           MOVE "result" TO WS-KEY
           CALL "JSON-GET-ARRAY-SIZE" USING WS-KEY WS-ARR-SZ
           IF WS-ARR-SZ > 20
               MOVE 20 TO WS-ARR-SZ
           END-IF

           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > WS-ARR-SZ
               COMPUTE WS-NVAL = WS-IDX - 1
               CALL "JSON-SELECT-ARRAY-ITEM" USING WS-KEY WS-NVAL
               MOVE "id"             TO WS-KEY
               CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
               MOVE WS-NVAL TO LK-USR-ID(WS-IDX)
               MOVE "name"           TO WS-KEY
               CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
               MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-NAME(WS-IDX)
               MOVE "recipe_count"   TO WS-KEY
               CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
               MOVE WS-NVAL TO LK-USR-RCNT(WS-IDX)
               MOVE "follower_count" TO WS-KEY
               CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
               MOVE WS-NVAL TO LK-USR-FLWR(WS-IDX)
               MOVE "result" TO WS-KEY
               CALL "JSON-RESTORE-ROOT" USING WS-BODY
           END-PERFORM

           MOVE WS-ARR-SZ TO LK-COUNT
           CALL "JSON-FREE"
           EXIT PROGRAM.

       END PROGRAM COOKPAD-SEARCH-USERS.
