      *> ============================================================
      *> COOKPAD-PARSE.cbl
      *>
      *> JSON レスポンスを COBOL データ構造に変換するサブプログラム群。
      *> Python の types.py (parse_* 関数) に対応。
      *>
      *> json_bridge.c の JSON-PARSE / JSON-GET-STRING / JSON-GET-NUMBER
      *> を CALL で呼んで各フィールドを取り出す。
      *> ============================================================

      *> ------------------------------------------------------------
      *> COOKPAD-PARSE-RECIPE
      *> レシピ 1 件分の JSON（カレントルート）を WS-RECIPE に取り込む。
      *> Python: parse_recipe() に対応
      *> ------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-PARSE-RECIPE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-KEY   PIC X(256) VALUE SPACES.
       01 WS-SVAL  PIC X(512) VALUE SPACES.
       01 WS-NVAL  PIC S9(9) COMP-5 VALUE 0.

       LINKAGE SECTION.
      *> WS-RECIPE の全フィールドを受け取る（COOKPAD-TYPES.cbl と同じ構造）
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

       PROCEDURE DIVISION USING LK-RECIPE.

           INITIALIZE LK-RECIPE

      *> id
           MOVE "id" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-ID

      *> title
           MOVE "title" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-TITLE

      *> story
           MOVE "story" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-STORY

      *> serving
           MOVE "serving" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-SERVING

      *> cooking_time
           MOVE "cooking_time" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-COOK-TIME

      *> published_at
           MOVE "published_at" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-PUBLISHED

      *> image.url （Python: img.get("url")）
           MOVE "image.url" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-IMAGE-URL

      *> hall_of_fame
           MOVE "hall_of_fame" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-HALL-FAME

      *> cooksnaps_count
           MOVE "cooksnaps_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-COOKSNAPS

      *> advice
           MOVE "advice" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-ADVICE

      *> bookmarks_count
           MOVE "bookmarks_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-BOOKMARKS

      *> view_count
           MOVE "view_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-VIEWS

      *> comments_count
           MOVE "comments_count" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-COMMENTS

      *> href
           MOVE "href" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-HREF

      *> country
           MOVE "country" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-COUNTRY

      *> language
           MOVE "language" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-LANGUAGE

      *> premium
           MOVE "premium" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-PREMIUM

      *> user.id / user.name
           MOVE "user.id" TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-RCP-USER-ID
           MOVE "user.name" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-RCP-USER-NAME

           EXIT PROGRAM.

       END PROGRAM COOKPAD-PARSE-RECIPE.

      *> ------------------------------------------------------------
      *> COOKPAD-PARSE-USER
      *> ユーザー 1 件分の JSON（カレントルート）を LK-USER に取り込む。
      *> Python: parse_user() に対応
      *> ------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-PARSE-USER.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-KEY   PIC X(256) VALUE SPACES.
       01 WS-SVAL  PIC X(512) VALUE SPACES.
       01 WS-NVAL  PIC S9(9) COMP-5 VALUE 0.

       LINKAGE SECTION.
       01 LK-USER.
          05 LK-USR-ID           PIC 9(10).
          05 LK-USR-NAME         PIC X(128).
          05 LK-USR-PROFILE      PIC X(256).
          05 LK-USR-IMAGE-URL    PIC X(512).
          05 LK-USR-RECIPE-CNT   PIC 9(7).
          05 LK-USR-FOLLOWER     PIC 9(7).
          05 LK-USR-FOLLOWEE     PIC 9(7).
          05 LK-USR-COOKPAD-ID   PIC X(64).
          05 LK-USR-HREF         PIC X(512).

       PROCEDURE DIVISION USING LK-USER.

           INITIALIZE LK-USER

           MOVE "id"              TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-USR-ID

           MOVE "name"            TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-NAME

           MOVE "profile_message" TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-PROFILE

           MOVE "image.url"       TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-IMAGE-URL

           MOVE "recipe_count"    TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-USR-RECIPE-CNT

           MOVE "follower_count"  TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-USR-FOLLOWER

           MOVE "followee_count"  TO WS-KEY
           CALL "JSON-GET-NUMBER" USING WS-KEY WS-NVAL
           MOVE WS-NVAL TO LK-USR-FOLLOWEE

           MOVE "cookpad_id"      TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-COOKPAD-ID

           MOVE "href"            TO WS-KEY
           CALL "JSON-GET-STRING" USING WS-KEY WS-SVAL
           MOVE FUNCTION TRIM(WS-SVAL TRAILING) TO LK-USR-HREF

           EXIT PROGRAM.

       END PROGRAM COOKPAD-PARSE-USER.
