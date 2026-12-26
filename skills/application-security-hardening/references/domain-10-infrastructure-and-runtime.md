# Domain 10: Infrastructure and runtime

**Applies when** the repository holds deployment files (container build files, compose or orchestration manifests, infrastructure-as-code, proxy configuration, deployment scripts), or the user gives read access to an environment. With neither, mark the domain "not reviewed: no deployment configuration available" and put the checks on the human list as questions.

Stay read-only on real environments. Work from files first; a running environment is only inspected with the user's agreement, and never scanned aggressively.

## Map first

- How the application is deployed: hosts, containers, orchestration, serverless, platform service. One line per component.
- **Everything that listens:** each service's ports, which are published outside the host or cluster, and what sits in front (proxy, gateway, load balancer, CDN, firewall).
- Data stores, caches, queues, search engines and their admin interfaces: authentication, network exposure.
- The identities things run as: operating-system users, container users, cloud roles, database accounts, orchestration service accounts.
- Environments (development, test, staging, production) and what they share: credentials, data, networks, accounts.
- Configuration sources and their differences between environments.

## Checks

**Exposure**

- INFRA-1 Only the intended entry points are reachable from outside: list every published port and public address and justify each. Databases, caches, queues, search engines, admin consoles, debug ports, metrics endpoints and internal services are not exposed. In compose files, a port mapping without a bind address publishes on all interfaces.
- INFRA-2 Data stores and caches require authentication even on a private network; default and empty passwords are gone; their admin interfaces are off or restricted.
- INFRA-3 Administrative interfaces of the application and its infrastructure are restricted by network and by strong authentication.
- INFRA-4 The reverse proxy or web server does not serve sensitive files: dotfiles and `.git`, `.env`, backups and dumps, editor leftovers, source maps where unwanted, directory listings, configuration and log files, the build context.
- INFRA-5 Internal routes are not reachable through the public proxy by path tricks (path normalization differences, encoded slashes, extra prefixes), and the proxy does not forward client-supplied internal headers (identity headers, forwarding headers) that backends trust.
- INFRA-27 The proxy and the application parse requests the same way: no request smuggling through conflicting `Content-Length` and `Transfer-Encoding` handling or protocol downgrade between hops; keep both on maintained versions and reject ambiguous requests.
- INFRA-6 Network segmentation: services can reach only what they need. Egress is restricted for services that fetch user-influenced URLs (domain 5).
- INFRA-7 Stale and forgotten assets are found and removed: old environments, test subdomains, unused buckets, previous API versions, DNS records pointing at released resources (subdomain takeover).

**Hardened configuration**

- INFRA-8 Production runs in production mode: debug off, verbose errors off, development tools and sample content removed, interactive documentation and schema endpoints off or protected.
- INFRA-9 Processes run as a non-root user with only the permissions they need. Containers: non-root `USER`, read-only root filesystem where possible, capabilities dropped, no privileged mode, no host network or host path mounts without cause, no container-runtime socket mounted inside, `no-new-privileges`, resource limits set.
- INFRA-10 Images are minimal (no compilers, shells or package managers that are not needed at runtime), built in multiple stages, and rebuilt regularly to pick up base-image fixes. An ignore file keeps secrets, version-control data and local dependencies out of the build context.
- INFRA-11 Orchestration (where used): namespaces and network policies isolate workloads; service accounts have minimal roles and tokens are not mounted where unused; secrets are not plain environment values in manifests committed to the repository; pod security settings enforce the container rules above; the control plane and dashboards are not public.
- INFRA-12 Hosts are patched, expose only required services, use key-based administrative access with no shared accounts, and are configured from code where possible.
- INFRA-13 Configuration is validated at startup (domain 8) and has safe defaults: a missing value never falls back to an insecure or public one.
- INFRA-14 Startup order and health are handled: a service does not start in a degraded, unauthenticated or unseeded state because a dependency was not ready.

**Cloud identity and resources**

- INFRA-15 Cloud roles follow least privilege: no wildcard actions or resources for application roles, no long-lived access keys where roles or federation can be used, no shared administrator credentials, MFA on human accounts, the root or owner account unused and protected.
- INFRA-16 The instance metadata service is protected (the token-based version required, hop limit 1 or the minimum the workload needs), and workloads get only the role they need.
- INFRA-17 Object storage is private by default: no public buckets or containers unless that is the purpose; public access blocks on; access by short-lived signed URLs; listing disabled.
- INFRA-18 Managed databases and services are not publicly reachable, enforce TLS, have encryption at rest, backups and deletion protection.
- INFRA-19 Infrastructure-as-code matches reality, state files are stored privately and encrypted (they contain secrets), and changes go through review.
- INFRA-20 Audit logging of the cloud account and control plane is on and retained (domain 11).

**Environments**

- INFRA-21 Development, test, staging and production are separate: different credentials, different data, different accounts or networks. A leak from a test environment does not open production.
- INFRA-22 Non-production environments are not publicly reachable without authentication and do not hold production data unmasked.
- INFRA-23 Seed and bootstrap scripts cannot create known-password accounts outside local development; their environment guard does not treat private network addresses as "local".

**Availability**

- INFRA-24 Protection against volumetric and application-layer denial of service fits the exposure: a CDN or protective proxy for public applications, connection and request limits at the proxy, timeouts for slow clients, body size limits at the edge.
- INFRA-25 Single points of failure for security functions are known: what happens to logins, authorization and rate limiting when the cache, the identity provider or the key store is down. The answer must be "fail closed" for authorization and a defined behaviour for the rest.
- INFRA-26 TLS configuration and certificate renewal: domain 7. Dependency and image vulnerabilities: domain 9.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- From outside the host or network, try to connect to each data store, cache, queue and admin port.
- Request `/.git/config`, `/.env`, common backup names and a directory path from the public address.
- Request an internal route through the public proxy with encoded and doubled slashes; send internal identity headers from the client.
- Inside a container: check the user id, try to write to the root filesystem, list capabilities, look for a mounted runtime socket.
- Start a service with a required configuration value missing.
- Run the seed script with a staging-like configuration and confirm it refuses.

## Fix patterns

- Bind internal ports to the loopback interface or an internal network only; publish only the proxy.
- Add authentication and per-service accounts to data stores, with a script that creates them idempotently.
- Add a non-root user, an ignore file and a multi-stage build to each image.
- Deny rules in the proxy for dotfiles and sensitive extensions; strip inbound internal headers at the edge.
- Infrastructure-as-code changes for roles, storage policies and network rules, proposed as a reviewed change.

## Leave to a human

Everything in a provider console or on a live host: firewall and security-group changes, cloud role and storage policy changes, DNS cleanup, database password changes on running systems, host patching, protective-proxy settings. Applying a database authentication change to a running stack needs a planned window, because services lose their connections between the two steps. Give exact steps and a way to confirm each.
