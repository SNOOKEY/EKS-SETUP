# Kubernetes Application Manifests

This directory contains the declarative Kubernetes manifests used to deploy an example **Nginx Web Application** to the provisioned AWS EKS cluster.

---

## 📄 Manifest Files

* [`deployment.yml`](file:///manifest/deployment.yml): Defines an Nginx deployment with `1` replica listening on container port `80`.
* [`service.yml`](file:///manifest/service.yml): Exposes the Nginx deployment externally via an AWS LoadBalancer service on port `80`.

---

## 🚀 Deployment Instructions

### Manual Deployment via `kubectl`

1. Update your `kubeconfig` to target the EKS cluster:
   ```bash
   aws eks update-kubeconfig --name my-eks-cluster --region us-east-1
   ```

2. Create the target namespace if it does not already exist:
   ```bash
   kubectl create namespace eks-nginx-app
   ```

3. Apply the Deployment and Service manifests:
   ```bash
   kubectl apply -f deployment.yml -n eks-nginx-app
   kubectl apply -f service.yml -n eks-nginx-app
   ```

---

## 🔍 Verification & Health Check

1. Check running pods in the namespace:
   ```bash
   kubectl get pods -n eks-nginx-app -o wide
   ```

2. Retrieve the LoadBalancer DNS Endpoint:
   ```bash
   kubectl get svc -n eks-nginx-app
   ```

3. Access the application in your browser using the `EXTERNAL-IP` hostname provisioned by AWS Classic/Network Load Balancer.

---

## 🧹 Application Teardown

To delete the deployed resources from the cluster:

```bash
kubectl delete -f service.yml -n eks-nginx-app
kubectl delete -f deployment.yml -n eks-nginx-app
kubectl delete namespace eks-nginx-app
```
