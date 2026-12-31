# Kubernetes RBAC personas and break-glass access

A small lab to practice least-privilege access control in Kubernetes. It runs on a local kind cluster. This is a learning project, not production work.

## Scenario

One namespace (app-team) runs a sample nginx app and holds a fake secret. Three identities need different levels of access.

| Identity | Access | Reads secrets |
|----------|--------|---------------|
| viewer | Read pods, logs, services and deployments | No |
| developer | Read and change pods, services, configmaps and deployments | No |
| breakglass | None by default. Granted for a short time during an incident | Only while granted |

Kubernetes denies everything unless a Role allows it. A RoleBinding connects an identity to a Role. The viewer and developer identities have permanent bindings. The breakglass identity has no binding until an admin grants one.

## Setup

    kind create cluster --name rbac-lab
    kubectl create namespace app-team
    kubectl -n app-team create deployment web --image=nginx
    kubectl -n app-team create secret generic db-pass --from-literal=password=lab-only-value
    kubectl -n app-team create serviceaccount viewer
    kubectl -n app-team create serviceaccount developer
    kubectl -n app-team create serviceaccount breakglass
    kubectl -n app-team apply -f rbac/

The rbac folder holds the three Roles and the two permanent RoleBindings, generated with kubectl.

## Permission matrix

    ./test-matrix.sh

Expected output:

    persona      get-pods   delete-deployments   get-secrets  create-configmaps
    viewer       yes        no                   no           no
    developer    yes        yes                  no           yes
    breakglass   no         no                   no           no

The script asks the API server what each identity is allowed to do, using kubectl auth can-i with impersonation.

## Break-glass procedure

1. Run ./breakglass.sh grant. It asks for a reason, creates a RoleBinding for breakglass, creates a 15-minute token, prepares a temporary kubectl context named bg and writes the grant to audit.log.
2. Do the incident work with kubectl --context bg.
3. Run ./breakglass.sh revoke. It removes the RoleBinding and logs it.
4. Run ./breakglass.sh clean. It removes the temporary context and token from the kubeconfig.

## Results

With the temporary access, the breakglass identity read the secret (evidence/bg-allowed.png). After the revoke, the same request returned Forbidden (evidence/bg-forbidden.png). The permission matrix is identical before and after (evidence/matrix-before.txt and evidence/matrix-after.txt). audit.log records the grant and the revoke with timestamps.

## Limits

- The lab uses ServiceAccounts, not real users. In production I would use an identity provider (OIDC) with groups.
- audit.log is a manual file written by a script. It is not the Kubernetes API server audit log.
- A token stays valid until it expires, but it has no permissions once the RoleBinding is removed.
- Tested on one local kind cluster. The secret holds a fake lab value.

Tools used: kind v0.33.0, kubectl v1.38.0, Docker Desktop, WSL2 with Ubuntu.
