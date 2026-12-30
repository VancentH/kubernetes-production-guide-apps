# kubernetes-production-guide-apps

Application workloads for the [Kubernetes Production Guide](https://github.com/VancentH/kubernetes-production-guide-infra) lab,
deployed by Argo CD.

| Path | What it is |
|---|---|
| `otel-demo/` | The [OpenTelemetry Demo](https://opentelemetry.io/docs/demo/) online shop, wrapped in a chart that pins the upstream version and adds its HTTPRoute |

## How it is deployed

The platform (infra repo) owns the cluster, the namespaces and the Argo CD
`Application` objects. This repo owns what runs inside the namespace:

- Argo CD project `apps` may only read this repo and deploy into `otel-demo`
- No cluster-scoped resources (ClusterRoles, CRDs, Namespaces) are allowed
- The `otel-demo` namespace has Istio sidecar injection enabled by the platform

## Local checks

```bash
helm dependency update otel-demo
helm template otel-demo otel-demo --namespace otel-demo > /tmp/otel-demo.yaml
# No cluster-scoped kinds should appear
grep -E '^kind: (ClusterRole|ClusterRoleBinding|CustomResourceDefinition|Namespace)' /tmp/otel-demo.yaml
```
