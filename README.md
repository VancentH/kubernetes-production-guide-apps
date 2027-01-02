# kubernetes-production-guide-apps

The online shop of the
[Kubernetes Production Guide](https://github.com/VancentH/kubernetes-production-guide-infra),
a production-like platform that you can build, break and restore yourself. **Start there**:
this repository only holds the workload, and Argo CD deploys it from here.

| Path | What it is |
|---|---|
| `otel-demo/` | The [OpenTelemetry Demo](https://opentelemetry.io/docs/demo/) shop, in a chart that pins the upstream version |
| `otel-demo/rollouts/` | Canary releases of `frontend` and `checkout`, and the checks that stop a bad one |
| `otel-demo/slos/` | SLOs for 7 services. Sloth turns them into alerts |
| `otel-demo/templates/` | Public route, and the orders database with its volume |
| `scripts/test-order.sh` | Places one order and prints its trace ID |

## Who owns what

The platform (infra repo) owns the cluster, the namespaces and the Argo CD `Application`.
This repo owns what runs inside the namespace:

- The Argo CD project `apps` may only read this repo and deploy into `otel-demo`
- Cluster-scoped resources (ClusterRoles, CRDs, Namespaces) are not allowed
- The hostname of the shop comes from the infra repo (`DNS_ZONE` in its `config.env`)

## Make your own release

Releases go through Git, so you need a fork. Set `APPS_REPO_URL` in the `config.env` of the
infra repo to it, then follow
[chapter 4 of the guide](https://github.com/VancentH/kubernetes-production-guide-infra/blob/main/docs/guide/4-break-something.md#exercise-2-a-broken-release).

## Local checks

```bash
helm dependency build otel-demo
helm template otel-demo otel-demo --namespace otel-demo > /tmp/otel-demo.yaml
# No cluster-scoped kinds should appear
grep -E '^kind: (ClusterRole|ClusterRoleBinding|CustomResourceDefinition|Namespace)' /tmp/otel-demo.yaml
```

## License

[MIT](LICENSE), except `otel-demo/files/frontend-proxy/envoy.tmpl.yaml`: it comes from
the OpenTelemetry Demo, was changed for this lab, and stays under the
[Apache License 2.0](otel-demo/files/frontend-proxy/LICENSE).
