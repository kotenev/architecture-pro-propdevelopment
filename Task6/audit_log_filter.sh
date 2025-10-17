#!/bin/bash

LOG_FILE="audit.log"

echo "### Поиск доступа к секретам ###"
jq 'select(.objectRef.resource=="secrets" and .verb=="get")' $LOG_FILE

echo "### Поиск использования kubectl exec ###"
jq 'select(.verb=="create" and .objectRef.subresource=="exec")' $LOG_FILE

echo "### Поиск создания привилегированных подов ###"
jq 'select(.objectRef.resource=="pods" and .requestObject.spec.containers[].securityContext.privileged==true)' $LOG_FILE

echo "### Поиск удаления или изменения audit policy ###"
grep -i 'audit-policy' $LOG_FILE
