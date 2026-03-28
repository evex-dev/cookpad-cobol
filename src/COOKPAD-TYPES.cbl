      *> ============================================================
      *> COOKPAD-TYPES.cbl
      *>
      *> Python の types.py (dataclass) に対応するデータ構造定義。
      *> COBOL では struct の代わりに WORKING-STORAGE の階層項目（PIC 句）を使う。
      *>
      *> 使い方:
      *>   WORKING-STORAGE SECTION.
      *>   COPY "COOKPAD-TYPES.cbl".
      *> ============================================================

      *> ------------------------------------------------------------
      *> ユーザー情報 — Python: class User
      *> ------------------------------------------------------------
       01 WS-USER.
          05 WS-USER-ID          PIC 9(10) VALUE 0.
          05 WS-USER-NAME        PIC X(128) VALUE SPACES.
          05 WS-USER-PROFILE     PIC X(256) VALUE SPACES.
          05 WS-USER-IMAGE-URL   PIC X(512) VALUE SPACES.
          05 WS-USER-RECIPE-CNT  PIC 9(7)  VALUE 0.
          05 WS-USER-FOLLOWER    PIC 9(7)  VALUE 0.
          05 WS-USER-FOLLOWEE    PIC 9(7)  VALUE 0.
          05 WS-USER-COOKPAD-ID  PIC X(64) VALUE SPACES.
          05 WS-USER-HREF        PIC X(512) VALUE SPACES.

      *> ------------------------------------------------------------
      *> 材料 — Python: class Ingredient
      *> ------------------------------------------------------------
       01 WS-INGREDIENT.
          05 WS-ING-ID           PIC 9(10) VALUE 0.
          05 WS-ING-NAME         PIC X(128) VALUE SPACES.
          05 WS-ING-QUANTITY     PIC X(64)  VALUE SPACES.
          05 WS-ING-HEADLINE     PIC 9(1)  VALUE 0.
          05 WS-ING-SANI-NAME    PIC X(128) VALUE SPACES.

      *> 材料リスト（最大 50 品目）
       01 WS-INGREDIENTS.
          05 WS-ING-COUNT        PIC 9(3)  VALUE 0.
          05 WS-ING-LIST         OCCURS 50 TIMES.
             10 WS-ING-L-ID      PIC 9(10) VALUE 0.
             10 WS-ING-L-NAME    PIC X(128) VALUE SPACES.
             10 WS-ING-L-QTY     PIC X(64)  VALUE SPACES.
             10 WS-ING-L-HEAD    PIC 9(1)  VALUE 0.

      *> ------------------------------------------------------------
      *> 手順 — Python: class Step
      *> ------------------------------------------------------------
       01 WS-STEP.
          05 WS-STEP-ID          PIC 9(10) VALUE 0.
          05 WS-STEP-DESC        PIC X(512) VALUE SPACES.
          05 WS-STEP-IMAGE-URL   PIC X(512) VALUE SPACES.

      *> 手順リスト（最大 30 ステップ）
       01 WS-STEPS.
          05 WS-STEP-COUNT       PIC 9(3)  VALUE 0.
          05 WS-STEP-LIST        OCCURS 30 TIMES.
             10 WS-STEP-L-ID     PIC 9(10) VALUE 0.
             10 WS-STEP-L-DESC   PIC X(512) VALUE SPACES.

      *> ------------------------------------------------------------
      *> レシピ — Python: class Recipe
      *> ------------------------------------------------------------
       01 WS-RECIPE.
          05 WS-RCP-ID           PIC 9(10) VALUE 0.
          05 WS-RCP-TITLE        PIC X(256) VALUE SPACES.
          05 WS-RCP-STORY        PIC X(1024) VALUE SPACES.
          05 WS-RCP-SERVING      PIC X(64)  VALUE SPACES.
          05 WS-RCP-COOK-TIME    PIC X(64)  VALUE SPACES.
          05 WS-RCP-PUBLISHED    PIC X(32)  VALUE SPACES.
          05 WS-RCP-HALL-FAME    PIC 9(1)  VALUE 0.
          05 WS-RCP-COOKSNAPS    PIC 9(7)  VALUE 0.
          05 WS-RCP-IMAGE-URL    PIC X(512) VALUE SPACES.
          05 WS-RCP-ADVICE       PIC X(512) VALUE SPACES.
          05 WS-RCP-BOOKMARKS    PIC 9(7)  VALUE 0.
          05 WS-RCP-VIEWS        PIC 9(10) VALUE 0.
          05 WS-RCP-COMMENTS     PIC 9(7)  VALUE 0.
          05 WS-RCP-HREF         PIC X(512) VALUE SPACES.
          05 WS-RCP-COUNTRY      PIC X(4)  VALUE SPACES.
          05 WS-RCP-LANGUAGE     PIC X(4)  VALUE SPACES.
          05 WS-RCP-PREMIUM      PIC 9(1)  VALUE 0.
          05 WS-RCP-USER-ID      PIC 9(10) VALUE 0.
          05 WS-RCP-USER-NAME    PIC X(128) VALUE SPACES.

      *> ------------------------------------------------------------
      *> コメント — Python: class Comment
      *> ------------------------------------------------------------
       01 WS-COMMENT.
          05 WS-CMT-ID           PIC 9(10) VALUE 0.
          05 WS-CMT-BODY         PIC X(512) VALUE SPACES.
          05 WS-CMT-CREATED-AT   PIC X(32)  VALUE SPACES.
          05 WS-CMT-LABEL        PIC X(32)  VALUE SPACES.
          05 WS-CMT-IMAGE-URL    PIC X(512) VALUE SPACES.
          05 WS-CMT-CURSOR       PIC X(128) VALUE SPACES.
          05 WS-CMT-LIKES        PIC 9(7)  VALUE 0.
          05 WS-CMT-REPLIES      PIC 9(7)  VALUE 0.
          05 WS-CMT-USER-ID      PIC 9(10) VALUE 0.
          05 WS-CMT-USER-NAME    PIC X(128) VALUE SPACES.

      *> ------------------------------------------------------------
      *> 検索レスポンス — Python: class SearchResponse
      *> ------------------------------------------------------------
       01 WS-SEARCH-RESP.
          05 WS-SR-TOTAL-COUNT   PIC 9(10) VALUE 0.
          05 WS-SR-NEXT-PAGE     PIC 9(5)  VALUE 0.
          05 WS-SR-COUNT         PIC 9(3)  VALUE 0.
      *>  レシピリスト（最大 30 件）
          05 WS-SR-LIST          OCCURS 30 TIMES.
             10 WS-SR-ID         PIC 9(10) VALUE 0.
             10 WS-SR-TITLE      PIC X(256) VALUE SPACES.
             10 WS-SR-IMAGE-URL  PIC X(512) VALUE SPACES.
             10 WS-SR-USER-NAME  PIC X(128) VALUE SPACES.
             10 WS-SR-COOKSNAPS  PIC 9(7)  VALUE 0.
             10 WS-SR-ING-COUNT  PIC 9(3)  VALUE 0.

      *> ------------------------------------------------------------
      *> コメントレスポンス — Python: class CommentsResponse
      *> ------------------------------------------------------------
       01 WS-COMMENTS-RESP.
          05 WS-CR-COUNT         PIC 9(3)  VALUE 0.
          05 WS-CR-NEXT-CURSOR   PIC X(128) VALUE SPACES.
          05 WS-CR-LIST          OCCURS 20 TIMES.
             10 WS-CR-ID         PIC 9(10) VALUE 0.
             10 WS-CR-BODY       PIC X(256) VALUE SPACES.
             10 WS-CR-USER-NAME  PIC X(128) VALUE SPACES.
             10 WS-CR-CURSOR     PIC X(128) VALUE SPACES.

      *> ------------------------------------------------------------
      *> ユーザー検索レスポンス — Python: class UsersResponse
      *> ------------------------------------------------------------
       01 WS-USERS-RESP.
          05 WS-UR-TOTAL-COUNT   PIC 9(10) VALUE 0.
          05 WS-UR-NEXT-PAGE     PIC 9(5)  VALUE 0.
          05 WS-UR-COUNT         PIC 9(3)  VALUE 0.
          05 WS-UR-LIST          OCCURS 20 TIMES.
             10 WS-UR-ID         PIC 9(10) VALUE 0.
             10 WS-UR-NAME       PIC X(128) VALUE SPACES.
             10 WS-UR-RCP-COUNT  PIC 9(7)  VALUE 0.
             10 WS-UR-FOLLOWERS  PIC 9(7)  VALUE 0.

      *> ------------------------------------------------------------
      *> HTTP 通信用共有バッファ
      *> ------------------------------------------------------------
       01 WS-HTTP-URL            PIC X(1024) VALUE SPACES.
       01 WS-HTTP-HEADERS        PIC X(4096) VALUE SPACES.
       01 WS-HTTP-RESP-BODY      PIC X(65536) VALUE SPACES.
       01 WS-HTTP-STATUS         PIC 9(4)  VALUE 0.

      *> JSON キー参照用
       01 WS-JSON-KEY            PIC X(256) VALUE SPACES.
       01 WS-JSON-STR-VAL        PIC X(512) VALUE SPACES.
       01 WS-JSON-NUM-VAL        PIC 9(10) VALUE 0.
       01 WS-JSON-ARR-SIZE       PIC 9(5)  VALUE 0.
       01 WS-JSON-INDEX          PIC 9(5)  VALUE 0.

      *> ループカウンター
       01 WS-IDX                 PIC 9(5)  VALUE 0.
       01 WS-LOOP-MAX            PIC 9(5)  VALUE 0.
