**English** | [Русский](README.ru.md) | [简体中文](README.zh-CN.md)

# Blueprint: net-mesh

The private network of mess.systems on NetBird: how people, servers, site devices and products are connected. Reachability comes from groups in the identity provider and policies in the mesh, never from a network location or a name. This blueprint fixes the topology, request paths, names and DNS, groups and policies, enrolment, host firewall, product publishing, organization boundaries, deployment, known issues and open questions.

**Status:** draft, evolving. Created 2026-10-31. All configurations are examples with fictional names under `mess.systems`, not a running system.

**Capability codes.** The mesh coordinator is `mesh` in the domain `net` of the [naming standard](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md#43-capability-codes-unique-across-all-domains), service name `mesh.net.shared`. Egress gateways are `egress` (domain `net`), internal DNS is `dns` (domain `net`), the identity provider is `sso` (domain `iam`) and the secrets vault is `secrets` (domain `iam`).

## 1. Scope

| In scope | Out of scope |
|---|---|
| The mesh coordinator: management, signal, relay, its names, deployment and backup | Endpoint agents and device baselines: see the [`endpoint`](../endpoint/) blueprint |
| Connection of people's devices, servers and site devices without an agent | The identity provider itself: capability `sso` |
| Groups, policies, posture checks and split DNS of the mesh | Internal DNS zones and records: capability `dns` |
| Host firewall rules that coexist with the mesh client | Edge and ingress for public product traffic other than the mesh proxy: capability `ingress` |
| Publishing product instances through the mesh reverse proxy | Agent access to tools over MCP: see the [`obs-mcp-readonly`](../obs-mcp-readonly/) blueprint |

## 2. Composition

| Part | Role | Product | Radar |
|---|---|---|---|
| Mesh | Coordinator (management, signal, relay), client on every peer, policies, reverse proxy | NetBird | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md) |
| Tunnel | Encrypted peer-to-peer transport | WireGuard (inside NetBird) | |
| Identity provider | Sign-in of people, groups claim for the mesh | Keycloak | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/keycloak.md) |
| Secrets | Access token of the mesh service user, state encryption key | OpenBao | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/openbao.md) |
| Front proxy | TLS in front of the coordinator, TLS passthrough to the mesh proxy | Traefik | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/traefik.md) |
| Certificates | Public certificates for the coordinator and published products | ACME (Let's Encrypt) | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/acme.md) |
| Mesh as code | Groups, policies, networks, DNS, account settings | OpenTofu with the `netbirdio/netbird` provider | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentofu.md) |
| Host configuration | Client install, server enrolment, host firewall | Ansible | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/ansible.md) |
| Host firewall | Rules outside the mesh | nftables | |
| Monitoring | Metrics of the coordinator and the proxy | Prometheus, Grafana | [Prometheus](https://github.com/mess-systems/tech-radar/blob/main/technologies/prometheus.md), [Grafana](https://github.com/mess-systems/tech-radar/blob/main/technologies/grafana.md): Adopt |
| Site routers | Underlay at sites, devices without an agent behind a routing peer | MikroTik, Keenetic | [MikroTik](https://github.com/mess-systems/tech-radar/blob/main/technologies/mikrotik.md), [Keenetic](https://github.com/mess-systems/tech-radar/blob/main/technologies/keenetic.md): Adopt |
| Public DNS | Wildcard record for published products | Organization’s public DNS |  |
| Audit | Local log sources | Wazuh | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/wazuh.md) |

### 2.1 Roles of the components

An employee opens an internal service. The client contacts Management for the list of allowed peers. Signal coordinates connection setup, then traffic runs directly between peers when possible or through Relay. A routing peer reaches devices that cannot run a client.

### 2.2 Stages and transition criteria

1. Start with one corporate installation and protected backups. Split installations only if a product requires separate administration, isolation or recovery.
2. An administrator tests allow and deny paths before expanding the rollout and restores a clean backup in isolation.
3. If recovery misses the target, adjust the recovery procedure.

<a name="3-topology"></a>

## 3. Request path

```mermaid
flowchart TB
  subgraph CP["Coordinator, plane shared"]
    TR[Traefik<br/>TLS, passthrough] --> NB[NetBird server<br/>management, signal, relay]
    TR --> PX[NetBird proxy<br/>products under x.mess.systems]
  end
  KC[Keycloak<br/>sso.iam.shared] -.->|"OIDC, groups claim"| NB
  subgraph People
    STD[std and eng devices]
    PAW[paw devices]
  end
  subgraph Servers["Server peers by plane"]
    ZS[zone-shared<br/>OpenBao, Grafana, Prometheus, DNS]
    ZC[zone-corp]
    ZE[zone-eng]
  end
  subgraph Site["Site dc1"]
    RP[Routing peers<br/>router-dc1]
    DEV[Devices without an agent<br/>router admin, resolver]
    RP --- DEV
  end
  STD & PAW & ZS & ZC & ZE & RP -.->|"control: management and signal"| NB
  STD <==>|"WireGuard, direct or relayed"| ZS
  PX ==>|"mesh tunnel"| ZC
  V[Visitor on the internet] -->|"HTTPS"| PX
```

- Every peer keeps a control connection to the coordinator. Data goes peer to peer, directly when NAT allows it and through the relay otherwise.
- The coordinator distributes only what policies allow. A peer that matches no policy sees no other peer.
- Public DNS can name the coordinator, the SSO endpoint and published product frontends, while backend servers and site devices stay private.

<a name="4-request-paths"></a>

```mermaid
flowchart LR
  P[Person on a std device] -->|"SSO login, groups"| M[mesh.net.shared]
  P ==>|"policy app-dashboards-user -> svc-shared-obs-grafana"| G[svc-shared-obs-grafana<br/>dashboards.obs.shared]
  A[Admin on a paw device] ==>|"policy tier-t1-platform-ops -> zone-shared,<br/>posture-client-current"| Z[zone-shared]
  S[Server in zone-corp] ==>|"policy zone-corp -> svc-shared-iam-openbao"| O[svc-shared-iam-openbao<br/>secrets.iam.shared]
  A ==>|"network site-dc1"| R[router-dc1] --> D[Device without an agent]
  V[Visitor] -->|"HTTPS"| X[arch.x.mess.systems<br/>mesh proxy] ==> I[Product instance peer]
```

- **Person to a service.** The person signs in on the NetBird client through Keycloak. The groups claim places the peer in `role-*`, `tier-*` and `app-*` groups. A policy from the app group to the service peer group opens one port of one service, not a plane.
- **Admin to a control surface.** Admin paths start from `tier-*` groups. Only `-adm` accounts are members, and they sign in only on `paw` devices. The policy also carries a posture check.
- **Server to server.** Servers join zone and service groups through setup key auto-groups. Policies between service groups are one-way and name the port.
- **Person to a device without an agent.** A routing peer of the site forwards to single addresses published as network resources. A resource is unreachable until a policy names it.
- **Visitor to a product.** The mesh proxy terminates HTTPS for product names under `x.mess.systems` and sends the request through the mesh to the instance peer. See [publishing products](#9-publishing-products).

<a name="5-names-and-dns"></a>

## 4. Names

| Object | Name | Rule |
|---|---|---|
| Coordinator, internal | `mesh.net.shared.svc.mess.systems` | Grammar A of the naming standard |
| Coordinator, public | `netbird.mess.systems` | A recorded exception in `catalog/dns-exceptions.yaml` of the naming standard: the coordinator must be reachable before the mesh is up |
| Product coordinator, if split | `mesh.net.platform.prd.svc.mess.systems` | [Product platform and corporate services](https://github.com/mess-systems/naming-standard/blob/main/07-deployment-and-tenants.md#124-product-platform-and-corporate-services) |
| Published products | `<product>.x.mess.systems`, surfaces `<surface>.<product>.x.mess.systems` | The showcase sub-zone, [grammar B: public](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md#32-grammar-b-public) |
| Server hosts | `<site>-<plane>-<domain>-<product>-<env>-<nn>` | [Object forms](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md#5-object-forms). The host name grants nothing; groups do |
| Devices of people | `<profile>-<form>-<asset-id>` | Endpoint naming, see the `endpoint` blueprint |

- **Split DNS.** One nameserver group per site (`svc-mess-systems-dc1`, [mesh DNS](https://github.com/mess-systems/naming-standard/blob/main/04-identity-conventions.md#43-mesh-dns)) with the match domain `svc.mess.systems` sends internal names to the internal resolver (`dns.net.shared`). In managed mode by default, queries pass through the NetBird resolver. It picks the matching nameserver for a domain, otherwise the primary, or the original DNS upstream when no primary is configured. Search domains stay off, so short names do not resolve. [DNS](https://docs.netbird.io/manage/dns) · [Internal DNS Servers](https://docs.netbird.io/manage/dns/internal-dns-servers)
- **One source of records.** Service records live in the internal DNS zone, not in NetBird custom zones. A custom zone is used only for a short-lived environment that has no internal DNS. It must not overlap `svc.mess.systems` or the peer domain.
- **Peer names.** Peers keep NetBird's own peer domain. Devices of people get no records in `svc.mess.systems`.
- **Internal certificates.** Services behind the mesh use certificates from the internal CA (`pki.iam.shared`) through ACME. The mesh does not replace TLS.

<a name="10-organization-boundaries"></a>

### One installation per organization

- Define one installation per organization as the scope holding that organization's data, network and accounts, and name installations by role so the organization is never embedded in identifiers. [System names](https://github.com/mess-systems/naming-standard/blob/main/07-deployment-and-tenants.md#1-two-contours).
- Begin with a single corporate installation that showcase products reference while it serves their needs, and give a product its own installation only when separate administration, recovery or isolation is required (`mesh.net.shared`).
- When product cells need their own coordinator, a second installation takes the product name `mesh.net.platform.prd.svc.mess.systems`. Groups, policies and code are copied by stack, not shared.
- A customer organization with its own instance of a product gets its own installation on its side, named by the customer's own standard.

<a name="7-enrolment"></a>

## 5. Authentication and credentials

### 5.1 Requirements

One-use setup keys enroll machines into the network and are distinct from human login through the identity provider and from workload credentials used by services.

### 5.2 Enrolment

| Peer | How it joins | Session |
|---|---|---|
| Device of a person | NetBird client, SSO login through Keycloak | Peer login expires after 24 hours; the person signs in again |
| Server | Ansible creates a one-off setup key named after the host, the client joins, the key is deleted | Not expired: setup key peers are exempt from login expiry |
| Routing peer | Same as a server, plus membership in `router-<site-code>` | Same as a server |
| Short-lived CI or test peer | Ephemeral setup key | Removed by management after 10 minutes offline |

- Setup keys are one-off and are created on demand. Reusable keys are not kept.
- Revoking a setup key does not disconnect peers that already joined. Removal of a server is a peer deletion, recorded in the change log.
- Auto-groups apply only to peers that join after the key was created. Moving a server to another zone is a group change in OpenTofu.
- A setup key takes the host name it is issued for, such as `dc1-shared-data-postgres-prd-01`. An ephemeral key for a group of short-lived peers is `<application>-<env>-ephemeral` ([mesh networks, resources and keys](https://github.com/mess-systems/naming-standard/blob/main/04-identity-conventions.md#42-mesh-networks-resources-and-keys)).
- The personal access token used by OpenTofu and Ansible belongs to the NetBird service user `svc-shared-net-iac`, named after the infrastructure-as-code repository of the mesh. It lives in OpenBao and reaches the run as an environment variable.
- Servers that authenticate to OpenBao by source address must reach it directly as peers. A routing peer with masquerade hides the real source: OpenBao then sees the router's address.

### 5.3 What stays off devices and out of configuration

Never place secrets, keys or tokens in device images, shared templates, policy files or logs. Never reuse an enrollment key across machines or leave private keys readable by unrelated workloads.

<a name="6-groups-and-policies"></a>

## 6. Permissions

Group forms follow [mesh VPN groups](https://github.com/mess-systems/naming-standard/blob/main/04-identity-conventions.md#4-mesh-vpn-groups) of the naming standard; policy, rule and posture check names follow [mesh policies, rules and posture checks](https://github.com/mess-systems/naming-standard/blob/main/04-identity-conventions.md#41-mesh-policies-rules-and-posture-checks).

| Group | Contains | Comes from |
|---|---|---|
| `tier-*`, `role-*`, `app-<capability>-<access>`, `app-<product>-<access>` | Peers of people | Keycloak groups claim (JWT group sync) |
| `zone-<plane>` | Server peers and network resources of a plane | Setup key auto-groups, resource groups |
| `svc-<application>` | Peers of one service | Setup key auto-groups |
| `site-<code>` | Peers at one location | Setup key auto-groups |
| `egress-<plane>` | Exit nodes of a plane | Set in OpenTofu |
| `router-<site-code>` | Routing peers of a site | Set in OpenTofu |

Policy rules:

- A policy is named `<subject-group> -> <target-group>`, one policy per pair of groups, for example `tier-t1-platform-ops -> zone-shared`. When a pair needs two protocols, the name ends in ` (udp)` or ` (tcp)`: `role-developers -> svc-shared-net-dns (udp)`. A policy names protocol and ports; `all` is not used outside the coordinator plane.
- A rule is named by the IANA service names of its ports (`ssh-https`, `domain`), or `<protocol>-<port>` when the port has no such name (`tcp-8200`). A posture check is named `posture-<what>-<condition>`: `posture-client-current`.
- The account's Default policy (All to All) keeps its product name and is switched off. The group All is never a source or a destination.
- People reach services through app groups and the service peer group. Planes (`zone-*`) are destinations only for `tier-*` admin groups.
- Policies are one-way. A two-way rule is allowed only when both sides start connections.
- Admin policies carry posture checks: client version at least, OS version where it matters.
- A label is never an authorization input. A device name, host name or tag does not open a path.

## 7. Network

<a name="8-host-firewall"></a>

### Host firewall

- The NetBird client keeps its own nftables table `netbird`. It inserts accept rules for its interface into other base chains with input and forward hooks and restores them when tables change.
- The organization's host rules live in a separate table delivered by Ansible. The file never runs `flush ruleset`.
- Mesh traffic is filtered by mesh policies. The host table covers the LAN, the direct WireGuard port (UDP 51820), break-glass SSH from the site management LAN and the site collectors that scrape metrics over the LAN.
- Example: [`examples/nftables-hostfw.example.nft`](examples/nftables-hostfw.example.nft).

<a name="9-publishing-products"></a>

### Publishing products

Product instances are published by the mesh reverse proxy of the same installation. NetBird Cloud is not used.

| Instance | Access | How |
|---|---|---|
| `arch.x.mess.systems` | Public demo, read only | Proxy service without authentication; service paths blocked |
| `app.arch.x.mess.systems` | Staff only | NetBird-only access by the [product access group](https://github.com/mess-systems/naming-standard/blob/main/04-identity-conventions.md#34-product-access-groups) `app-arch-user`, or SSO through Keycloak by the same group |

`arch` stands for a product of the showcase, the set of products published in the sub-zone `x.mess.systems`.

- DNS: a wildcard `*.arch.x.mess.systems` per product, and one per non-production env, CNAME to the proxy, DNS only (no CDN proxying); the product apex `arch.x.mess.systems` is its own record. A wildcard covers one label only ([DNS records](https://github.com/mess-systems/naming-standard/blob/main/08-operations-objects.md#6-dns-records)). The showcase site `x.mess.systems` is published separately.
- Certificates: ACME with `tls-alpn-01`, `http-01` as fallback. A CDN in front of the proxy may strip `acme-tls/1`.
- Every instance is a separate proxy service that targets one peer or one network resource. The instance host has no public address and no inbound ports. Only the proxy listens on 443 and 80.
- NetBird-only access needs a proxy cluster with the private capability and excludes SSO, password, PIN and header authentication on the same service. The backend receives `X-NetBird-User` and `X-NetBird-Groups`.
- SSO on the proxy signs in through Keycloak at `sso.mess.systems`, a recorded exception in `catalog/dns-exceptions.yaml` of the naming standard; its canonical name stays `sso.iam.shared.svc.mess.systems`.
- Optional restrictions on a service: address ranges, countries.

## 8. TLS and encryption

WireGuard encrypts peer traffic inside the overlay and service TLS protects the Management and Signal APIs, but an encrypted overlay alone does not implement automatic workload mTLS, so applications that need mutual authentication must provide it themselves. [Service traffic protection](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-002.md)

## 9. Audit

An administrator investigates a failed sign-in or a configuration change. In Community Edition, collect the available sign-in events from the identity provider, NetBird activity records for added peers or changed policies, and host or front-proxy logs in Wazuh. Correlate events by actor and time. Native event streaming and traffic-flow logs are not features of Community Edition. [Wazuh](https://github.com/mess-systems/tech-radar/blob/main/technologies/wazuh.md) · [NetBird audit](https://docs.netbird.io/manage/activity) · [0.84.1 · Activity](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/activity/codes.go#L16-L39) · [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise)

| Evidence | Signal | Retention |
| --- | --- | --- |
| Local log sources | Person and policy change traced by actor and time | Wazuh with restricted access |
| Configuration review records | Link the deployment and reviewer to the policy diff | Store in private change history |

<a name="11-deployment"></a>

## 10. Deployment

- **Installation.** One Linux VM in the shared plane with the combined NetBird server container behind Traefik. Public ports: TCP 80 and 443, UDP 3478. Keycloak is the identity provider; local users are kept only for break-glass accounts (`breakglass-mesh-01`).
- **As code.** Groups, policies, posture checks, networks, nameserver groups and account settings live in an OpenTofu stack. State and plans are encrypted with an OpenBao transit key. Resource labels are snake_case, as [infrastructure as code and runners](https://github.com/mess-systems/naming-standard/blob/main/07-deployment-and-tenants.md#127-infrastructure-as-code-and-runners) requires. The transit key takes the application name, `shared-net-netbird`. Changes go through review; the dashboard is read only for daily work.
- **Hosts.** Ansible installs the client from the package repository, enrols servers and delivers the host firewall.
- Keep a protected, consistent daily backup of the database, configuration and keys. Rehearse recovery on a clean, isolated virtual machine. [Backup](https://docs.netbird.io/selfhosted/maintenance/backup)
- **Upgrade.** One release at a time, after reading the release notes, with a backup first. Clients are updated by Ansible and by the device management of the `endpoint` blueprint.
- The site Prometheus scrapes node exporters, the server on port 9090 and the proxy on port 8080 over the site LAN, independent of the mesh. The proxy listens only on loopback by default. Before LAN collection, set `NB_PROXY_HEALTH_ADDRESS` to the private monitoring interface and port. Use the host firewall to restrict unauthenticated metrics to the collector. Keep the Grafana dashboards. [Observability](https://docs.netbird.io/selfhosted/observability) · [0.84.1 · Proxy](https://github.com/netbirdio/netbird/blob/v0.84.1/proxy/cmd/proxy/cmd/root.go#L115)
- Community Edition covers networking, policies, routing and basic posture checks, while Enterprise adds peer approval, SCIM provisioning, EDR and MDM posture integrations, traffic logs, event streaming and active-active Management and Signal, as detailed in section 14. [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise)

### 10.1 Change sequence

| Number | Change | Place | Rollback |
| --- | --- | --- | --- |
| 1 | Compare allowance and denial cases | Isolated test environment with a reviewed plan | Reject a bad plan |
| 2 | Pilot rollout on two peers | Two compatible employee endpoints | Revert policy on unexpected access |
| 3 | Broaden rollout only after tests pass | Remaining eligible endpoints | Restore the saved configuration if needed |

### 10.2 Verification matrix

| Source | Target | Action | Expected | Evidence |
| --- | --- | --- | --- | --- |
| Approved peer | Expressly allowed service port | Reach the intended service | Connection succeeds | Preserve the positive test result [Segmentation and default deny](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Peer outside the allowed group | Same service and port | Attempt access | Denied | Denial recorded [Segmentation and default deny](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Test workload | Unlisted external destination | Exercise the egress control | Denied by the egress firewall | Firewall event [Segmentation and default deny](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Protected backup | Isolated restore environment | Restore, then check login and denials and measure RTO and RPO | Measured times match approved targets | Record drill issues and measured intervals [Recovery targets](https://github.com/mess-systems/requirements/blob/main/catalog/infra/T-INFRA-005.md) · [Recovery drills](https://github.com/mess-systems/requirements/blob/main/catalog/infra/T-INFRA-007.md) |

### 10.3 Measurements and drills

No measured results exist yet. Define RTO as the longest acceptable time to bring the coordinator back and RPO as the longest acceptable interval of lost data, both in business terms, before the trial. After each test, log the elapsed restoration time and the actual lost interval, then update the runbook.

<a name="12-known-issues"></a>

## 11. Known issues

**Routing peer and the services on it.** A network resource policy covers traffic forwarded through the routing peer. A service that runs on the routing peer itself needs a peer-to-peer policy; userspace clients also need local forwarding enabled.

**Failover, not load balancing.** Two routing peers in one group give failover. With masquerade on, a switch resets TCP connections. Masquerade can be turned off only on Linux and needs a return route to the mesh range on the LAN.

**Split DNS support.** Match domains work natively on macOS, Windows 10 and later, and Linux with systemd-resolved. Other systems use the NetBird forwarder.

**JWT allow groups.** A wrong claim name or allow list locks everyone out, including admins. Check the groups claim on a test account first; keep a break-glass local user.

**Posture by public address.** A check on the peer's public address works only when the front proxy passes the client address and the coordinator trusts that proxy.

**Signal and relay restart together.** In the combined server container a signal restart also restarts the relay. Direct connections survive; relayed ones drop.

**Reverse proxy is beta.** Behaviour and configuration of the proxy may change between releases.

New connections can fail during an outage of Management or Signal. Existing direct connections may keep working.

## 12. Alternatives considered

| Alternative | Radar | Why reject it |
| --- | --- | --- |
| Copying live state between installations | [OpenTofu](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentofu.md) | Group IDs may refer to the wrong resources |
| Using routing peer failover to protect Management | [NetBird](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md) | The coordinator remains a single point of failure |

## 13. Examples

| File | Shows |
|---|---|
| [`examples/opentofu-providers.example.tf`](examples/opentofu-providers.example.tf) | Provider pin, management URL, state and plan encryption with an OpenBao transit key |
| [`examples/opentofu-groups-policies.example.tf`](examples/opentofu-groups-policies.example.tf) | IdP groups read by name, zone, site, service and router groups, posture check, Default policy off, admin, user and service policies |
| [`examples/opentofu-networks-dns.example.tf`](examples/opentofu-networks-dns.example.tf) | Site network with a routing peer group, narrow resources, resolver policies per group, split DNS for `svc.mess.systems`, account settings |
| [`examples/ansible-netbird-server-peer.example.yml`](examples/ansible-netbird-server-peer.example.yml) | Client install and server enrolment with a one-off setup key that is deleted after use |
| [`examples/nftables-hostfw.example.nft`](examples/nftables-hostfw.example.nft) | Host firewall table next to the NetBird table, site collectors over the LAN, no `flush ruleset` |

All five examples are templates. Offline checks passed with OpenTofu and provider 0.0.11, Ansible and nftables. No changes were applied.

<a name="14-open-questions"></a>

## 14. Four setup choices for NetBird 0.84.1

The table separates implementation details from design choices. Check the current feature matrix for licensing. [NetBird 0.84.1](https://github.com/netbirdio/netbird/releases/tag/v0.84.1)

| Question | Recommendation | Evidence | Limit |
| --- | --- | --- | --- |
| Which edition is needed? | Start with Community Edition for routing, policies and basic posture checks. Choose Enterprise if peer approval, EDR/MDM integration or traffic-flow logging is required. | The feature matrix limits these three capabilities to Enterprise. [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise) · [0.84.1 · Posture](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/posture/checks.go#L12-L67) | Confirm licensing before relying on any extra feature. |
| Should lazy connections run on workstations, servers and routing peers? | NetBird enables lazy connections by default for accounts created on v0.74.0 or later. To use persistent connections as the baseline for the mixed fleet, explicitly switch off lazy connections in Management. Pilot lazy mode only on an isolated pair of compatible workstations with rare traffic. | In 0.84.1 the local `NB_LAZY_CONN` overrides the Management setting. [0.84.1 · PeerLazyDefault](https://github.com/netbirdio/netbird/blob/v0.84.1/client/internal/conn_mgr.go#L111-L130) · [NB_LAZY_CONN](https://github.com/netbirdio/netbird/blob/v0.84.1/client/internal/lazyconn/env.go#L24-L51) · [Lazy connections](https://docs.netbird.io/manage/peers/lazy-connection) | A mixed pair may repeatedly close and reopen the connection, and traffic from the non-lazy side can be lost for a few seconds after each close. |
| When should coordinators be split, and how are policies kept aligned? | A dedicated NetBird installation for a product is justified only by a need for separate administration, recovery or isolation. | The OpenTofu provider configures separate Management API targets and offers no cross-instance policy sync. [0.84.1 · GetAccountPolicies](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/store/sql_store_policy.go#L47-L58) · [0.0.11 · management_url](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/index.md#schema) · [0.0.11 · netbird_policy](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/policy.md#schema) | The split threshold is a design choice, and effective allows and denies must be compared across installations because alignment is not automatic. |
| How is the coordinator kept available with Community Edition? | Protect a consistent backup of the database, configuration and encryption keys, rehearse restore in isolation, and compare results with agreed RTO and RPO targets. | Active-active Management and Signal require Enterprise, and routing peer redundancy does not make the coordinator highly available. [0.84.1 · SQL](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/store/sql_store.go) · [HA](https://docs.netbird.io/selfhosted/maintenance/scaling/high-availability) · [Backup](https://docs.netbird.io/selfhosted/maintenance/backup) | Record restore time and data loss during a recovery drill. Revisit the design if either exceeds the agreed limit. |

The device must be enrolled in Fleet and have checked in recently. NetBird needs access to the Fleet API with read permission on Hosts and Policies. Select the target groups and policy. Verify that an unmanaged device is denied access. [Fleet](https://docs.netbird.io/manage/access-control/endpoint-detection-and-response/fleetdm-edr) · [EDR / MDM](https://docs.netbird.io/manage/access-control/endpoint-detection-and-response)

The certificate posture check requires Management and the client to be at least version 0.81.0, an issuing certificate authority, and a valid device certificate with a usable private key. NetBird release 0.84.1 supports the check, but the netbirdio/netbird OpenTofu provider version 0.0.11 models only client version, operating system, geographic location, address range and process checks. Manage the certificate check separately in the dashboard and include it in drift review so provider plans do not silently drop it. Use a dedicated root or intermediate CA for device certificates, and because iOS and Android cannot prove device certificate possession, assign them a separate policy with supported checks. [CA](https://docs.netbird.io/manage/access-control/posture-checks/device-certificates) · [0.84.1 · CertificateCheck](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/posture/certificate.go#L10-L20) · [0.0.11 · netbird_posture_check](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/posture_check.md#schema)

An administrator tests two lazy workstations and a workstation talking to a non-lazy server. After idle, check the first packet, recurrence and short drops. Repeat the test while Signal is unavailable. If traffic drops, set `NB_LAZY_CONN=off` on both ends and retest. [Lazy connections](https://docs.netbird.io/manage/peers/lazy-connection)

Review one policy source. When deploying policies, map group IDs separately for each installation. Keep provider credentials, OpenTofu state and plans separate for each installation. Compare effective allowed and denied paths and halt the rollout on unexplained drift. [0.0.11 · management_url](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/index.md#schema) · [0.0.11 · netbird_policy](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/policy.md#schema)

Peer-level routing failover and active-active Management and Signal are different capabilities. [HA](https://docs.netbird.io/selfhosted/maintenance/scaling/high-availability)

## Sources

- [NetBird, self-hosting quickstart](https://docs.netbird.io/selfhosted/selfhosted-quickstart)
- [NetBird, Keycloak with self-hosted NetBird (groups claim)](https://docs.netbird.io/selfhosted/identity-providers/keycloak)
- [NetBird, backup and restore of a self-hosted installation](https://docs.netbird.io/selfhosted/maintenance/backup)
- [NetBird, external reverse proxy](https://docs.netbird.io/selfhosted/external-reverse-proxy)
- [NetBird, self-hosted enterprise license](https://docs.netbird.io/selfhosted/enterprise)
- [NetBird, networks](https://docs.netbird.io/manage/networks)
- [NetBird, access control and policies](https://docs.netbird.io/manage/access-control)
- [NetBird, posture checks](https://docs.netbird.io/manage/access-control/posture-checks)
- [Internal DNS Servers](https://docs.netbird.io/manage/dns/internal-dns-servers)
- [NetBird, setup keys](https://docs.netbird.io/manage/peers/register-machines-using-setup-keys)
- [NetBird, reverse proxy custom domains](https://docs.netbird.io/manage/reverse-proxy/custom-domains)
- [NetBird, reverse proxy authentication](https://docs.netbird.io/manage/reverse-proxy/authentication)
- [NetBird, setup keys API](https://docs.netbird.io/api/resources/setup-keys)
- [NetBird, Linux install](https://docs.netbird.io/get-started/install/linux)
- [NetBird client, nftables manager](https://github.com/netbirdio/netbird/tree/main/client/firewall/nftables)
- [NetBird provider for OpenTofu and Terraform](https://github.com/netbirdio/terraform-provider-netbird)
- [OpenTofu, state and plan encryption](https://opentofu.org/docs/language/state/encryption/)
- [mess.systems naming standard](https://github.com/mess-systems/naming-standard)
- [mess.systems tech radar, NetBird](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md)
