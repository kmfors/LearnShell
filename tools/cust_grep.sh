#!/bin/bash

# grep 命令选择
grep_cmd_func() {
    local search_text="$1"
    local grep_cmd="grep"

    if [[ "${search_text}" =~ [][^$.*+?|(){}] ]]; then
        grep_cmd="egrep"
    elif [[ "${search_text}" =~ ^[a-zA-Z0-9[:space:]]+$ ]]; then
        grep_cmd="fgrep"
    fi
    echo "${grep_cmd}"
}

# 文件内容基础查找
fg_base_func() {
    local grep_cmd="$1"
    local cust_file="$2"
    local cust_text="$3"
    
    [[ -z "${grep_cmd}" ]] && grep_cmd="grep" # 如果变量为空，使用默认
    echo "find . -type f -name ${cust_file} -readable -exec ${grep_cmd} -asn --color=always -- ${cust_text} {} + 2>/dev/null"
    find . -type f -name "${cust_file}" -readable \
        -exec ${grep_cmd} -asn --color=always -- "${cust_text}" {} + \
        2>/dev/null
}
#========================================================

# 匹配文件的文件内容查找
fg_all_func() {
    if [ $# -ne 2 ]; then
        echo "用法: fga <匹配文件> <搜索文本>"
        return 1
    fi
    local cust_file="$1"
    local cust_text="$2"
    local grep_cmd=$(grep_cmd_func "${cust_text}")

    fg_base_func "${grep_cmd}" "*${cust_file}*" "${cust_text}"
}

# 默认log后缀的文件内容查找
fg_log_func() {
    if [ $# -ne 1 ]; then
        echo "用法: fgl <搜索文本>"
        return 1
    fi
    local cust_text="$1"
    local grep_cmd=$(grep_cmd_func "${cust_text}")

    fg_base_func "${grep_cmd}" "*.log" "${cust_text}"
}

# 指定文件后缀的文件内容查找
fg_type_func() {
    if [ $# -ne 2 ]; then
        echo "用法: fgt <单个文件后缀名> <搜索文本>"
        return 1
    fi
    local file_ext="$1"
    local cust_text="$2"
    local grep_cmd=$(grep_cmd_func "${cust_text}")

    fg_base_func "${grep_cmd}" "*.${file_ext}" "${cust_text}"
}

# 当天默认log后缀的文件内容查找
fg_today_log_func() {
    if [ $# -ne 1 ]; then
        echo "用法: fgtl <搜索文本>"
        return 1
    fi
    local cust_text="$1"
    local grep_cmd=$(grep_cmd_func "${cust_text}")
    local today_formats=(
        "$(date +%Y-%m-%d)"    # 2024-01-15
        "$(date +%Y%m%d)"      # 20240115
        #"$(date +%Y_%m_%d)"    # 2024_01_15
    )
      
    # 遍历所有日期格式进行搜索
    for today in "${today_formats[@]}"; do
        fg_base_func "${grep_cmd}" "*${today}*.log" "${cust_text}"
    done
}
#=============================================================

alias fga='fg_all_func' # 匹配文件的文件内容查找
alias fgl='fg_log_func' # 默认log后缀的文件内容查找
alias fgt='fg_type_func' # 指定文件后缀的文件内容查找
alias fgtl='fg_today_log_func' # 当天默认log后缀的文件内容查找
