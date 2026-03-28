      *> ============================================================
      *> COOKPAD-HTTP.cbl
      *>
      *> HTTP GET リクエストを実行するサブプログラム。
      *> Python の Cookpad._headers() + Cookpad._request() に対応。
      *>
      *> 呼び出し方:
      *>   CALL "COOKPAD-HTTP" USING
      *>       LK-PATH        (PIC X(256))  -- API パス ("/search_results" 等)
      *>       LK-PARAMS      (PIC X(1024)) -- クエリ文字列 ("key=val&key2=val2")
      *>       LK-RESP-BODY   (PIC X(65536))-- レスポンスボディ（出力）
      *>       LK-STATUS      (PIC 9(4))    -- HTTP ステータスコード（出力）
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COOKPAD-HTTP.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> クライアント設定（呼び出し元が設定するか、デフォルト値を使う）
       01 WS-TOKEN         PIC X(64)
           VALUE "54ccbf3be26f7d3d3c1e068d53032e98e3ff992d49979f8e120b323910f0b942".
       01 WS-COUNTRY       PIC X(4)   VALUE "JP".
       01 WS-LANGUAGE      PIC X(4)   VALUE "ja".
       01 WS-TZ-ID         PIC X(16)  VALUE "Asia/Tokyo".
       01 WS-TZ-OFFSET     PIC X(8)   VALUE "+09:00".
       01 WS-PROVIDER-ID   PIC X(4)   VALUE "8".
       01 WS-USER-AGENT    PIC X(64)
           VALUE "com.cookpad/2026.7.0; iOS/26.2.1; iPhone17,3; ; ja_JP;".
       01 WS-BASE-URL      PIC X(64)
           VALUE "https://global-api.cookpad.com/v32".
       01 WS-API-HOST      PIC X(32)
           VALUE "global-api.cookpad.com".

      *> ヘッダー構築用バッファ
       01 WS-FULL-URL      PIC X(1024) VALUE SPACES.
       01 WS-HEADERS-BUF   PIC X(4096) VALUE SPACES.
       01 WS-HEADER-LINE   PIC X(256)  VALUE SPACES.
      *> UUID 生成（簡易版：GnuCOBOL の RANDOM 関数を使用）
       01 WS-GUID          PIC X(36)   VALUE SPACES.
       01 WS-RND1          PIC 9(5)    VALUE 0.
       01 WS-RND2          PIC 9(5)    VALUE 0.
       01 WS-GUID-PART     PIC X(8)    VALUE SPACES.

       LINKAGE SECTION.
       01 LK-PATH          PIC X(256).
       01 LK-PARAMS        PIC X(1024).
       01 LK-RESP-BODY     PIC X(65536).
       01 LK-STATUS        PIC S9(9) COMP-5.

       PROCEDURE DIVISION USING LK-PATH LK-PARAMS
                                LK-RESP-BODY LK-STATUS.

           PERFORM BUILD-URL
           PERFORM BUILD-HEADERS
           CALL "HTTP-GET" USING
               WS-FULL-URL
               WS-HEADERS-BUF
               LK-RESP-BODY
               LK-STATUS
           EXIT PROGRAM.

      *> URL を組み立てる
       BUILD-URL.
           MOVE SPACES TO WS-FULL-URL
           STRING WS-BASE-URL DELIMITED SPACE
                  FUNCTION TRIM(LK-PATH LEADING)
                      DELIMITED SIZE
               INTO WS-FULL-URL
           END-STRING

      *> クエリパラメータがあれば "?" を付けて追加
           IF LK-PARAMS NOT = SPACES
               STRING FUNCTION TRIM(WS-FULL-URL TRAILING)
                          DELIMITED SIZE
                      "?" DELIMITED SIZE
                      FUNCTION TRIM(LK-PARAMS TRAILING)
                          DELIMITED SIZE
                   INTO WS-FULL-URL
               END-STRING
           END-IF.

      *> リクエストヘッダーを組み立てる
      *> Python: Cookpad._headers() に対応
      *> 各ヘッダーは "\n" で区切る（http_bridge.c が strtok で分割する）
       BUILD-HEADERS.
           MOVE SPACES TO WS-HEADERS-BUF

           STRING
               "Host: " DELIMITED SIZE
               FUNCTION TRIM(WS-API-HOST TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "Authorization: Bearer " DELIMITED SIZE
               FUNCTION TRIM(WS-TOKEN TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "X-Cookpad-Country-Selected: " DELIMITED SIZE
               FUNCTION TRIM(WS-COUNTRY TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "X-Cookpad-Timezone-Id: " DELIMITED SIZE
               FUNCTION TRIM(WS-TZ-ID TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "X-Cookpad-Provider-Id: " DELIMITED SIZE
               FUNCTION TRIM(WS-PROVIDER-ID TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "X-Cookpad-Timezone-Offset: " DELIMITED SIZE
               FUNCTION TRIM(WS-TZ-OFFSET TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "Accept-Encoding: gzip" DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "Accept-Language: " DELIMITED SIZE
               FUNCTION TRIM(WS-LANGUAGE TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "Accept: */*" DELIMITED SIZE
               X"0A" DELIMITED SIZE
               "User-Agent: " DELIMITED SIZE
               FUNCTION TRIM(WS-USER-AGENT TRAILING) DELIMITED SIZE
               X"0A" DELIMITED SIZE
               INTO WS-HEADERS-BUF
           END-STRING.

       END PROGRAM COOKPAD-HTTP.
