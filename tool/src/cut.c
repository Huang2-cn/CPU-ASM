/*  Program.c  */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>     /* 提供 ftruncate  */

int main(int argc, char *argv[]) {
	/* -------- 参数检查 -------- */
	if (argc != 2) {
		fprintf(stderr, "Usage: %s <Filename>\n", argv[0]);
		return 1;
	}

	/* -------- 打开文件 -------- */
	FILE *fp = fopen(argv[1], "rb+");
	if (!fp) {
		perror("fopen");
		return 2;
	}

	long    endc_pos = -1;          /* 记录最后一个 "ENDC" 的起始位置 */
	long    size;
	uint8_t *data;

	/* -------- 读入整个文件，从末尾倒序扫描 -------- */
	fseek(fp, 0, SEEK_END);
	size = ftell(fp);
	if (size >= 4) {
		data = (uint8_t *)malloc((size_t)size);
		if (!data) {
			perror("malloc");
			fclose(fp);
			return 2;
		}
		fseek(fp, 0, SEEK_SET);
		if (fread(data, 1, (size_t)size, fp) != (size_t)size) {
			perror("fread");
			free(data);
			fclose(fp);
			return 2;
		}
		for (long pos = size - 4; pos >= 0; pos--) {
			if (memcmp(data + pos, "ENDC", 4) == 0) {
				endc_pos = pos;
				break;
			}
		}
		free(data);
	}

	/* -------- 未找到 ENDC -------- */
	if (endc_pos == -1) {
		fprintf(stderr, "ENDC marker not found\n");
		fclose(fp);
		return 3;
	}

	/* -------- 检查 ENDC 之后是否全为 0 -------- */
	fseek(fp, endc_pos + 4, SEEK_SET);
	int ch;
	int all_zero = 1;
	while ((ch = fgetc(fp)) != EOF) {
		if (ch != 0) {
			all_zero = 0;
			break;
		}
	}

	if (!all_zero) {
		fprintf(stderr, "Bytes after ENDC are not all zero\n");
		fclose(fp);
		return 4;
	}

	/* -------- 截断文件 -------- */
	if (ftruncate(fileno(fp), endc_pos + 4) != 0) {
		perror("ftruncate");
		fclose(fp);
		return 5;
	}

	fclose(fp);
	return 0;   /* 成功 */
}