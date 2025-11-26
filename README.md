# WireMock Helm Charts

Multi-chart Helm repository for deploying WireMock to Kubernetes, managed via ArgoCD.

## Charts

| Chart | Description |
|-------|-------------|
| `wiremock-server` | WireMock mock server with embedded GUI (holomekc/wiremock-gui) |
| `wiremock-ui` | Standalone React UI for managing WireMock stubs (plouc/wiremock-ui) |

## Repository Structure

```
wiremock-helm/
├── wiremock-server/           # WireMock Server chart
│   ├── Chart.yaml
│   ├── values.yaml
│   ├── templates/
│   ├── mappings/              # Default stub mappings
│   ├── responses/             # Default response files
│   ├── values/east/           # Environment-specific values
│   └── argocd/east/           # ArgoCD Application manifests
│
└── wiremock-ui/               # WireMock UI chart
    ├── Chart.yaml
    ├── values.yaml
    ├── templates/
    ├── app/                   # React source code
    ├── Dockerfile             # Multi-stage Docker build
    ├── nginx.conf
    ├── values/east/
    └── argocd/east/
```

## Deployment

### Via ArgoCD (Recommended)

Apply the ArgoCD Application manifests:

```bash
# WireMock Server
kubectl apply -f wiremock-server/argocd/east/argocd-development-east-application.yaml -n argocd
kubectl apply -f wiremock-server/argocd/east/argocd-qa-east-application.yaml -n argocd

# WireMock UI
kubectl apply -f wiremock-ui/argocd/east/argocd-development-east-application.yaml -n argocd
kubectl apply -f wiremock-ui/argocd/east/argocd-qa-east-application.yaml -n argocd
```

### Via Helm (Local Testing)

```bash
# WireMock Server
helm install wiremock-server ./wiremock-server \
  -f wiremock-server/values/east/development-east-values.yaml \
  -n wiremock --create-namespace

# WireMock UI (requires Docker image to be built first)
helm install wiremock-ui ./wiremock-ui \
  -f wiremock-ui/values/east/development-east-values.yaml \
  -n wiremock
```

## Building WireMock UI Docker Image

```bash
cd wiremock-ui
docker build -t <your-registry>/wiremock-ui:1.0.0 .
docker push <your-registry>/wiremock-ui:1.0.0
```

## Access URLs

| Environment | WireMock Server | WireMock UI |
|-------------|-----------------|-------------|
| Development | `https://aks01-dev-eus2.bunn.com/wiremock/` | `https://aks01-dev-eus2.bunn.com/wiremock-ui/` |
| QA | `https://aks01-qa-eus2.bunn.com/wiremock/` | `https://aks01-qa-eus2.bunn.com/wiremock-ui/` |

The built-in WireMock GUI is also available at `/wiremock/__admin/webapp`.

## Configuration

### WireMock Server

- **Mappings**: Place JSON files in `wiremock-server/mappings/` or use `mappings.configMapName` to reference external ConfigMap
- **Responses**: Place files in `wiremock-server/responses/` or use `responses.configMapName`

### WireMock UI

- **Servers**: Configure via `wiremockServers` in values file
- **Config**: Injected via ConfigMap at `/etc/wiremock-ui/defaultServers.json`

## References

- [WireMock Documentation](https://wiremock.org/)
- [holomekc/wiremock](https://github.com/holomekc/wiremock) - WireMock with embedded GUI
- [plouc/wiremock-ui](https://github.com/plouc/wiremock-ui) - Standalone UI
