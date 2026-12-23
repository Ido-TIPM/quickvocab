# Precision in service terminology

The [lookup questions](../tests/precision-queries.json) exercise distinctions in the [service vocabulary](software-vocabulary.md). These examples use one measurement window or operation at a time.

| If you mean | Look for | Detail to include in a request |
| --- | --- | --- |
| A typical response time | Median or p50 | Say which traffic and period to measure. |
| A threshold covering roughly 95 percent of observations | p95 | The slowest five percent can still take much longer. |
| A threshold covering roughly 99 percent of observations | p99 | Include the sample count when investigating rare delays. |
| A way to represent claims | JWT | Specify the purpose, issuer and intended recipient. |
| A grant of limited access to a resource | OAuth | Name the resource and permitted operations. |
| Verifying who signed in | OpenID Connect | Identify the client receiving the ID token. |
| A build that is always ready to release | Continuous delivery | State who can approve production releases. |
| Sending every passing change to production automatically | Continuous deployment | Specify release checks and monitoring. |
| Deciding whether to send traffic | Readiness probe | The process may still be starting. |
| Detecting a stuck process that needs restarting | Liveness probe | Keep temporary downstream outages separate from local failures. |

Percentiles describe an ordered distribution. A sample can include ties, and calculation methods can give slightly different results. To combine latency across instances, use a compatible distribution such as a histogram. Averaging the instances' p95 values can be misleading. See [CloudWatch statistics](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/Statistics-definitions.html), [NIST on percentile methods](https://www.itl.nist.gov/div898/handbook/prc/section2/prc262.htm), [Prometheus on aggregation](https://prometheus.io/docs/practices/histograms/) and [Google on tail latency](https://sre.google/sre-book/monitoring-distributed-systems/).

A JWT carries claims. Its format alone cannot establish that a user has signed in. [RFC 7519](https://datatracker.ietf.org/doc/html/rfc7519) defines the representation. [OAuth 2.0](https://datatracker.ietf.org/doc/html/rfc6749) describes delegated access, and [OpenID Connect Core](https://openid.net/specs/openid-connect-core-1_0.html) specifies the role and validation of an ID token. [CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS) addresses browser access to cross-origin responses. Services still check permissions.

## Other distinctions and sources

| Topic | What to ask for |
| --- | --- |
| HTTP APIs | Describe the path and method in [OpenAPI](https://spec.openapis.org/oas/latest.html). For retries, [HTTP idempotence](https://www.rfc-editor.org/rfc/rfc9110.html) concerns the intended effect even when responses differ. |
| API design | [REST](https://www.ics.uci.edu/~fielding/pubs/dissertation/rest_arch_style.htm) includes a uniform interface and self-contained requests. [GraphQL](https://graphql.org/learn/queries/) lets callers select fields. [Express middleware](https://expressjs.com/en/guide/using-middleware.html) can apply to a route or end a request. |
| Database work | Estimate the cost of an [index](https://www.postgresql.org/docs/current/indexes-intro.html), plan [schema migrations](https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/), check [per-item queries](https://learn.microsoft.com/en-us/ef/core/performance/efficient-querying) and investigate [cycles of lock waits](https://www.postgresql.org/docs/current/explicit-locking.html). |
| Data protection | [Read replicas](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html) can lag behind the source. Changes such as deletions can propagate, so plan [backups](https://www.postgresql.org/docs/current/backup.html) separately. |
| Packaging | A [monolith](https://aws.amazon.com/compare/the-difference-between-monolithic-and-microservices-architecture/) can have internal modules. Check [Docker platform support](https://docs.docker.com/build/building/multi-platform/) and provide deployment settings through [environment variables](https://12factor.net/config). |
| Releases | Compare [continuous integration](https://docs.github.com/en/actions/get-started/continuous-integration) with [delivery and deployment](https://aws.amazon.com/devops/continuous-delivery/). Be explicit about the release decision. |
| Service health | Choose the [probe](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/) for the decision being made and use [observability signals](https://opentelemetry.io/docs/concepts/observability-primer/) to investigate failures. |
