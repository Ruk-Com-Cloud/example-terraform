# OpenStack Kubernetes Cluster Setup Notes

## Prerequisites

- Ensure you have the OpenStack CLI installed and configured.
- Install `jq` for JSON processing: <https://stedolan.github.io/jq/download/>

## Environment Setup

```bash
OS_AUTH_URL="https://cslox.rhi.ruk-com.cloud:5000/v3"
OS_USERNAME=""
OS_PASSWORD=""
OS_USER_DOMAIN_NAME="ruk-com"
OS_PROJECT_NAME="terraform-demo"
OS_PROJECT_DOMAIN_NAME="ruk-com"
```

## List Available Kubernetes-Compatible Images

```bash
openstack image list --long -f json | jq -r '.[] | select(.Name | test("coreos|atomic|fedora|kubernetes|k8s"; "i")) | {Name, ID, Status}'
{
  "Name": "fedora-coreos-x64-k8saas",
  "ID": "4480a505-eb84-4667-8f7d-47499d69fa2f",
  "Status": "active"
}
{
  "Name": "fedora-coreos-x64-k8saas-secondary",
  "ID": "701f99ec-78ae-415f-bfe8-b489feeaa594",
  "Status": "active"
}
```

## Create Kubernetes Cluster Template

```bash
openstack coe cluster template create kubernetes-v1.31.2 --master-lb-enabled\     
    --image fedora-coreos-x64-k8saas \
    --external-network internet121 \
    --master-flavor medium \
    --flavor medium \
    --network-driver calico \
    --volume-driver cinder \
    --docker-volume-size 20 \
    --docker-storage-driver overlay2 \
    --coe kubernetes \
    --labels  kube_tag=v1.31.2,calico_ipv4pool=192.168.0.0/16,master_lb_floating_ip_enabled=true,cinder_csi_enabled=true,boot_volume_type=cinder,boot_volume_size=20,containers_volume_storage_policy=default
```
