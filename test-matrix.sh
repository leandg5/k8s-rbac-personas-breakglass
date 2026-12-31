#!/usr/bin/env bash
NS=app-team
printf "%-12s %-10s %-20s %-12s %-18s\n" persona get-pods delete-deployments get-secrets create-configmaps
for p in viewer developer breakglass; do
a=$(kubectl auth can-i get pods -n $NS --as=system:serviceaccount:$NS:$p)
b=$(kubectl auth can-i delete deployments -n $NS --as=system:serviceaccount:$NS:$p)
c=$(kubectl auth can-i get secrets -n $NS --as=system:serviceaccount:$NS:$p)
d=$(kubectl auth can-i create configmaps -n $NS --as=system:serviceaccount:$NS:$p)
printf "%-12s %-10s %-20s %-12s %-18s\n" $p $a $b $c $d
done
