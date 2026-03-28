      *> ============================================================
      *> COOKPAD-CONSTANTS.cbl
      *>
      *> Python の constants.py に対応する定数定義。
      *> COPY 句で各プログラムの WORKING-STORAGE SECTION に取り込む。
      *>
      *> 使い方:
      *>   WORKING-STORAGE SECTION.
      *>   COPY "COOKPAD-CONSTANTS.cbl".
      *> ============================================================

      *> API エンドポイント
       01 WS-BASE-URL          PIC X(64)
           VALUE "https://global-api.cookpad.com/v32".
       01 WS-API-HOST          PIC X(32)
           VALUE "global-api.cookpad.com".

      *> デフォルト認証トークン（匿名ユーザー用）
       01 WS-DEFAULT-TOKEN     PIC X(64)
           VALUE "54ccbf3be26f7d3d3c1e068d53032e98e3ff992d49979f8e120b323910f0b942".

      *> デフォルト User-Agent
       01 WS-DEFAULT-UA        PIC X(64)
           VALUE "com.cookpad/2026.7.0; iOS/26.2.1; iPhone17,3; ; ja_JP;".

      *> ロケール設定
       01 WS-DEFAULT-COUNTRY   PIC X(4)   VALUE "JP".
       01 WS-DEFAULT-LANGUAGE  PIC X(4)   VALUE "ja".
       01 WS-DEFAULT-TZ-ID     PIC X(16)  VALUE "Asia/Tokyo".
       01 WS-DEFAULT-TZ-OFFSET PIC X(8)   VALUE "+09:00".
       01 WS-DEFAULT-PROV-ID   PIC X(4)   VALUE "8".

      *> エラーコード（Python の exceptions.py に対応）
       01 WS-ERROR-CODE        PIC 9(3)   VALUE 0.
          88 COOKPAD-OK            VALUE 0.
          88 COOKPAD-AUTH-ERROR    VALUE 401.
          88 COOKPAD-NOT-FOUND     VALUE 404.
          88 COOKPAD-RATE-LIMIT    VALUE 429.
          88 COOKPAD-API-ERROR     VALUE 400.
          88 COOKPAD-NET-ERROR     VALUE 999.
          88 COOKPAD-PARSE-ERROR   VALUE 998.
