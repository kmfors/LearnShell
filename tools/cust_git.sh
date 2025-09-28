#!/bin/bash

# 注意 if 的左右中括号都要留出一个空格
git_commit() {
    if [ $# -ne 1 ]; then  
        echo "用法：gitc <commit msg>"
        return 1
    fi

    local time=$(date +"%Y%m%d%H%M")
    git commit -m "[${time}]-$1"
}
alias gitc='git_commit'

