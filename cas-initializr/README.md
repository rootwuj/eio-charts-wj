# CAS Initializr

Get CAS Initializr and initialize k8s secret.

Make sure `kubectl` and `java 11` (required by CAS Initializr 6.5.6) are installed.

## Usage

```sh
export KUBECONFIG=${HOME}/.kube/config
./getcas.sh
```

Run `kubectl get secrets` to make sure the secrets generated successfully:

```console
$ kubectl get secrets
NAME                     TYPE                DATA   AGE
cas-server-ingress-tls   kubernetes.io/tls   2      9s
cas-server-keystore      Opaque              1      9s
```
