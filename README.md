# kubernetes-production-guide-apps

Application workloads for the Kubernetes Production Guide lab,
deployed by Argo CD.

| Path | What it is |
|---|---|
| `otel-demo/` | The [OpenTelemetry Demo](https://opentelemetry.io/docs/demo/) online shop, wrapped in a chart that pins the upstream version and adds its HTTPRoute |

## How it is deployed

The platform (infra repo, not public) owns the cluster, the namespaces and the Argo CD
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

## License

[MIT](LICENSE), except `otel-demo/files/frontend-proxy/envoy.tmpl.yaml`: it comes from
the OpenTelemetry Demo, was changed for this lab, and stays under the
[Apache License 2.0](otel-demo/files/frontend-proxy/LICENSE).
