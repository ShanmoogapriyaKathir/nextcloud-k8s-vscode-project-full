        # StorageClass note

This example assumes your cluster has a default StorageClass (dynamic provisioning). If not, create a StorageClass suited to your environment (hostPath for local testing, cloud provider block storage for production).

PVCs in the manifests use `storageClassName: ""` (cluster default). Adjust if needed.
