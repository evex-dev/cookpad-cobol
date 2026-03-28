/*
 * json_bridge.c
 *
 * COBOL から CALL "JSON-*" で呼び出す cJSON ラッパー。
 *
 * GnuCOBOL (-fstatic-call) の命名規則:
 *   CALL "JSON-GET-STRING" → JSON__GET__STRING
 *   （大文字、ハイフン → 二重アンダースコア）
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "../cjson/cJSON.h"

static cJSON *g_root = NULL;

static void cobol_str(const char *src, size_t len, char *dst, size_t dst_size)
{
    size_t n = (len < dst_size - 1) ? len : dst_size - 2;
    memcpy(dst, src, n);
    dst[n] = '\0';
    while (n > 0 && dst[n - 1] == ' ') dst[--n] = '\0';
}

static void c_to_cobol(const char *src, char *dst, size_t dst_size)
{
    memset(dst, ' ', dst_size);
    if (!src) return;
    size_t n = strlen(src);
    if (n > dst_size) n = dst_size;
    memcpy(dst, src, n);
}

/* CALL "JSON-PARSE" → JSON__PARSE */
void JSON__PARSE(char *json_cobol)
{
    char json[65536] = {0};
    cobol_str(json_cobol, 65536, json, sizeof(json));

    if (g_root) {
        cJSON_Delete(g_root);
        g_root = NULL;
    }
    g_root = cJSON_Parse(json);
}

/* CALL "JSON-FREE" → JSON__FREE */
void JSON__FREE(void)
{
    if (g_root) {
        cJSON_Delete(g_root);
        g_root = NULL;
    }
}

/* CALL "JSON-GET-STRING" → JSON__GET__STRING */
void JSON__GET__STRING(char *key_cobol, char *out_cobol)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));
    memset(out_cobol, ' ', 512);

    if (!g_root) return;

    cJSON *node = g_root;
    char key_copy[256];
    key_copy[255] = '\0';
    strncpy(key_copy, key, 255);
    char *part = strtok(key_copy, ".");
    while (part && node) {
        node = cJSON_GetObjectItemCaseSensitive(node, part);
        part = strtok(NULL, ".");
    }

    if (node && cJSON_IsString(node) && node->valuestring)
        c_to_cobol(node->valuestring, out_cobol, 512);
}

/* CALL "JSON-GET-NUMBER" → JSON__GET__NUMBER */
void JSON__GET__NUMBER(char *key_cobol, int *out_num)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));
    *out_num = 0;

    if (!g_root) return;

    cJSON *node = g_root;
    char key_copy[256];
    key_copy[255] = '\0';
    strncpy(key_copy, key, 255);
    char *part = strtok(key_copy, ".");
    while (part && node) {
        node = cJSON_GetObjectItemCaseSensitive(node, part);
        part = strtok(NULL, ".");
    }

    if (node && cJSON_IsNumber(node))
        *out_num = (int)node->valuedouble;
}

/* CALL "JSON-GET-ARRAY-SIZE" → JSON__GET__ARRAY__SIZE */
void JSON__GET__ARRAY__SIZE(char *key_cobol, int *out_size)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));
    *out_size = 0;

    if (!g_root) return;

    cJSON *node = g_root;
    if (strlen(key) > 0) {
        char key_copy[256];
        key_copy[255] = '\0';
        strncpy(key_copy, key, 255);
        char *part = strtok(key_copy, ".");
        while (part && node) {
            node = cJSON_GetObjectItemCaseSensitive(node, part);
            part = strtok(NULL, ".");
        }
    }

    if (node && cJSON_IsArray(node))
        *out_size = cJSON_GetArraySize(node);
}

/* CALL "JSON-SELECT-ARRAY-ITEM" → JSON__SELECT__ARRAY__ITEM */
void JSON__SELECT__ARRAY__ITEM(char *key_cobol, int *index)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));

    if (!g_root) return;

    cJSON *arr = g_root;
    if (strlen(key) > 0) {
        char key_copy[256];
        key_copy[255] = '\0';
        strncpy(key_copy, key, 255);
        char *part = strtok(key_copy, ".");
        while (part && arr) {
            arr = cJSON_GetObjectItemCaseSensitive(arr, part);
            part = strtok(NULL, ".");
        }
    }

    if (arr && cJSON_IsArray(arr)) {
        cJSON *item = cJSON_GetArrayItem(arr, *index);
        if (item)
            g_root = item;
    }
}

/* CALL "JSON-SELECT-KEY" → JSON__SELECT__KEY
 * 指定キーを新しいルートとして設定する。
 * CALL "JSON-SELECT-KEY" USING WS-KEY (PIC X(256))
 */
void JSON__SELECT__KEY(char *key_cobol)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));
    if (!g_root) return;
    cJSON *node = cJSON_GetObjectItemCaseSensitive(g_root, key);
    if (node) g_root = node;
}

/* CALL "JSON-RESTORE-ROOT" → JSON__RESTORE__ROOT */
void JSON__RESTORE__ROOT(char *json_cobol)
{
    JSON__PARSE(json_cobol);
}

/* CALL "JSON-GET-TYPE" → JSON__GET__TYPE */
void JSON__GET__TYPE(char *key_cobol, char *out_type)
{
    char key[256] = {0};
    cobol_str(key_cobol, 256, key, sizeof(key));
    memset(out_type, ' ', 16);

    if (!g_root) {
        c_to_cobol("null", out_type, 16);
        return;
    }

    cJSON *node = g_root;
    if (strlen(key) > 0) {
        char key_copy[256];
        key_copy[255] = '\0';
        strncpy(key_copy, key, 255);
        char *part = strtok(key_copy, ".");
        while (part && node) {
            node = cJSON_GetObjectItemCaseSensitive(node, part);
            part = strtok(NULL, ".");
        }
    }

    if (!node)                      c_to_cobol("null",   out_type, 16);
    else if (cJSON_IsString(node))  c_to_cobol("string", out_type, 16);
    else if (cJSON_IsNumber(node))  c_to_cobol("number", out_type, 16);
    else if (cJSON_IsArray(node))   c_to_cobol("array",  out_type, 16);
    else if (cJSON_IsObject(node))  c_to_cobol("object", out_type, 16);
    else                            c_to_cobol("null",   out_type, 16);
}
