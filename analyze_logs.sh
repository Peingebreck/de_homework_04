#!/bin/bash

LOG_FILE="access.log"
REPORT_FILE="report.txt"

if [ ! -f "$LOG_FILE" ]; then
    echo "Ошибка: Файл $LOG_FILE не найден!"
    exit 1
fi

{
    echo "Отчет о логе веб-сервера"
    echo "========================"
    
    TOTAL_REQUESTS=$(wc -l < "$LOG_FILE")
    echo "Общее количество запросов:       $TOTAL_REQUESTS"
	
	UNIQUE_IPS=$(awk '{print $1}' "$LOG_FILE" | sort | uniq | wc -l)
    echo "Количество уникальных IP-адресов:       $UNIQUE_IPS"
    echo ""
	
    echo "Количество запросов по методам:"
    awk '{
        split($6, parts, "\"");
        if (length(parts) > 1) {
            split(parts[2], method_parts, " ");
            if (length(method_parts) > 0) {
                methods[method_parts[1]]++;
            }
        }
    }
    END {
        for (m in methods) {
            printf "   %d %s\n", methods[m], m;
        }
    }' "$LOG_FILE" | sort -rn
    echo ""
    
    MOST_POPULAR_URL=$(awk '{
        if (match($0, /"[A-Z]+ ([^ ]+)/, arr)) {
            url = arr[1];
            urls[url]++;
        }
    }
    END {
        max_count = 0;
        max_url = "";
        for (u in urls) {
            if (urls[u] > max_count) {
                max_count = urls[u];
                max_url = u;
            }
        }
        if (max_url != "") {
            printf "%d %s\n", max_count, max_url;
        }
    }' "$LOG_FILE")
	
	echo "Самый популярный URL:   $MOST_POPULAR_URL"
    
} > "$REPORT_FILE"

echo "Отчет сохранен в файл $REPORT_FILE"