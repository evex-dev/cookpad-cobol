/*
 * http_bridge.c
 *
 * COBOL から CALL "HTTP-GET" で呼び出す libcurl ラッパー。
 *
 * GnuCOBOL (-fstatic-call) は CALL "HTTP-GET" を
 * HTTP__GET（大文字、ハイフン→二重アンダースコア）に変換する。
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <curl/curl.h>

static void cobol_to_c_str(const char *cobol_str, size_t len,
                            char *out, size_t out_size)
{
    size_t i = (len < out_size - 1) ? len : out_size - 2;
    memcpy(out, cobol_str, i);
    out[i] = '\0';
    while (i > 0 && out[i - 1] == ' ')
        out[--i] = '\0';
}

typedef struct {
    char  *data;
    size_t size;
    size_t cap;
} resp_buf_t;

static size_t write_cb(char *ptr, size_t size, size_t nmemb, void *userdata)
{
    size_t bytes = size * nmemb;
    resp_buf_t *buf = (resp_buf_t *)userdata;

    if (buf->size + bytes + 1 > buf->cap) {
        size_t new_cap = (buf->cap == 0) ? 65536 : buf->cap * 2;
        while (new_cap < buf->size + bytes + 1) new_cap *= 2;
        char *p = realloc(buf->data, new_cap);
        if (!p) return 0;
        buf->data = p;
        buf->cap  = new_cap;
    }
    memcpy(buf->data + buf->size, ptr, bytes);
    buf->size += bytes;
    buf->data[buf->size] = '\0';
    return bytes;
}

/*
 * URL__ENCODE -- クエリ値を percent-encoding する。
 * CALL "URL-ENCODE" USING WS-IN(PIC X(256)) WS-OUT(PIC X(768))
 */
void URL__ENCODE(char *in_cobol, char *out_cobol)
{
    char in[256] = {0};
    cobol_to_c_str(in_cobol, 256, in, sizeof(in));
    memset(out_cobol, ' ', 768);

    CURL *curl = curl_easy_init();
    if (!curl) return;
    char *encoded = curl_easy_escape(curl, in, 0);
    if (encoded) {
        size_t len = strlen(encoded);
        if (len > 767) len = 767;
        memcpy(out_cobol, encoded, len);
        curl_free(encoded);
    }
    curl_easy_cleanup(curl);
}

/* CALL "HTTP-GET" → HTTP__GET */
void HTTP__GET(
    char    *url_cobol,
    char    *headers_cobol,
    char    *resp_body,
    int     *status_code
)
{
    char url[1024]     = {0};
    char headers[4096] = {0};

    cobol_to_c_str(url_cobol,     1024, url,     sizeof(url));
    cobol_to_c_str(headers_cobol, 4096, headers, sizeof(headers));

    memset(resp_body, ' ', 65536);
    *status_code = 0;

    resp_buf_t buf = {NULL, 0, 0};

    curl_global_init(CURL_GLOBAL_DEFAULT);
    CURL *curl = curl_easy_init();
    if (!curl) {
        curl_global_cleanup();
        return;
    }

    struct curl_slist *hlist = NULL;
    char *hcopy = strdup(headers);
    char *line  = strtok(hcopy, "\n");
    while (line) {
        if (strlen(line) > 2)
            hlist = curl_slist_append(hlist, line);
        line = strtok(NULL, "\n");
    }
    free(hcopy);

    curl_easy_setopt(curl, CURLOPT_URL,            url);
    curl_easy_setopt(curl, CURLOPT_HTTPHEADER,     hlist);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION,  write_cb);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA,      &buf);
    curl_easy_setopt(curl, CURLOPT_ACCEPT_ENCODING,"gzip");
    curl_easy_setopt(curl, CURLOPT_FOLLOWLOCATION, 1L);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT,        30L);

    CURLcode res = curl_easy_perform(curl);
    if (res == CURLE_OK) {
        long sc = 0;
        curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &sc);
        *status_code = (int)sc;

        if (buf.data) {
            size_t copy_len = buf.size < 65535 ? buf.size : 65535;
            memcpy(resp_body, buf.data, copy_len);
        }
    }

    curl_slist_free_all(hlist);
    curl_easy_cleanup(curl);
    curl_global_cleanup();
    free(buf.data);
}
