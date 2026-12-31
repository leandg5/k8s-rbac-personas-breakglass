#!/usr/bin/env bash
NS=app-team
LOG=audit.log
if [ "$1" = "grant" ]; then
read -p "Reason: " reason
kubectl -n $NS create rolebinding breakglass-rb --role=breakglass-role --serviceaccount=$NS:breakglass
echo "$(date -Iseconds) GRANT reason=$reason" >> $LOG
TOKEN=$(kubectl -n $NS create token breakglass --duration=15m)
kubectl config set-credentials bg --token="$TOKEN"
kubectl config set-context bg --cluster=kind-rbac-lab --user=bg --namespace=$NS
echo "Break-glass session ready for 15 minutes. Use: kubectl --context bg"
elif [ "$1" = "revoke" ]; then
kubectl -n $NS delete rolebinding breakglass-rb
echo "$(date -Iseconds) REVOKE" >> $LOG
elif [ "$1" = "clean" ]; then
kubectl config delete-context bg
kubectl config delete-user bg
else
echo "usage: ./breakglass.sh grant or revoke or clean"
fi
