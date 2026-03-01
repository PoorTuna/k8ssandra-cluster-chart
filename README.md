# k8ssandra-cluster

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square)
![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)
![AppVersion: 1.30.2](https://img.shields.io/badge/AppVersion-1.30.2-informational?style=flat-square)

A Helm chart for deploying Apache Cassandra clusters managed by the **k8ssandra-operator**. This chart creates `K8ssandraCluster` custom resources along with optional Medusa backup schedules, K8ssandraTask operational jobs, ReplicatedSecret multi-cluster configurations, and ClientConfig resources.

> **Note:** This chart does **not** install the k8ssandra-operator. The operator must already be installed in the target cluster. Use the [k8ssandra-operator chart](https://github.com/k8ssandra/k8ssandra-operator) to install the operator first.

## Prerequisites

| Requirement | Version |
|---|---|
| Kubernetes | ≥ 1.24 |
| k8ssandra-operator | ≥ 1.30.x |
| cert-manager | ≥ 1.12 |
| Helm | ≥ 3.10 |

## CRDs Managed

This chart creates instances of the following Custom Resources (the CRDs themselves are installed by the k8ssandra-operator chart):

| CRD | API Group | Description |
|---|---|---|
| `K8ssandraCluster` | `k8ssandra.io/v1alpha1` | Primary cluster definition — Cassandra DCs, Medusa, Reaper, Stargate |
| `K8ssandraTask` | `control.k8ssandra.io/v1alpha1` | Operational tasks (compaction, cleanup, repair, etc.) |
| `MedusaBackupSchedule` | `medusa.k8ssandra.io/v1alpha1` | Automated backup schedules |
| `ReplicatedSecret` | `replication.k8ssandra.io/v1alpha1` | Multi-cluster secret replication |
| `ClientConfig` | `config.k8ssandra.io/v1beta1` | Multi-cluster operator communication |

## Installation

### Basic Installation

```bash
helm install my-cassandra ./k8ssandra \
  --namespace cassandra \
  --create-namespace
```

### Production Installation

```bash
helm install production-cassandra ./k8ssandra \
  --namespace cassandra \
  --create-namespace \
  --values production-values.yaml
```

### With Medusa Backups + Reaper Repairs

```bash
helm install my-cassandra ./k8ssandra \
  --namespace cassandra \
  --set k8ssandraCluster.cassandra.serverVersion="4.1.6" \
  --set k8ssandraCluster.cassandra.datacenters[0].metadata.name=dc1 \
  --set k8ssandraCluster.cassandra.datacenters[0].size=3 \
  --set k8ssandraCluster.medusa.storageProperties.storageProvider=s3 \
  --set k8ssandraCluster.medusa.storageProperties.bucketName=my-backups \
  --set k8ssandraCluster.reaper.autoScheduling.enabled=true
```

## Upgrade

```bash
helm upgrade my-cassandra ./k8ssandra \
  --namespace cassandra \
  --values my-values.yaml
```

## Uninstallation

```bash
helm uninstall my-cassandra --namespace cassandra
```

> **Warning:** Uninstalling the chart will delete the `K8ssandraCluster` CR, which will trigger the operator to decommission all Cassandra nodes and delete their PVCs by default. Ensure you have backups before uninstalling.

## Configuration

### Top-Level Parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `nameOverride` | string | `""` | Override chart name in resource metadata |
| `fullnameOverride` | string | `""` | Override full release name in resource metadata |
| `commonLabels` | object | `{}` | Labels applied to all resources |
| `commonAnnotations` | object | `{}` | Annotations applied to all resources |

### K8ssandraCluster

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraCluster.enabled` | bool | `true` | Create the K8ssandraCluster CR |
| `k8ssandraCluster.auth` | bool | `true` | Enable CQL authentication |
| `k8ssandraCluster.secretsProvider` | string | `"internal"` | `"internal"` or `"external"` (Vault, etc.) |
| `k8ssandraCluster.externalDatacenters` | list | `[]` | External DC names for migration |

### Cassandra

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraCluster.cassandra.clusterName` | string | `""` | Override Cassandra `cluster_name` |
| `k8ssandraCluster.cassandra.serverVersion` | string | `"4.1.6"` | Cassandra version to deploy |
| `k8ssandraCluster.cassandra.softPodAntiAffinity` | bool | `false` | Use preferred instead of required anti-affinity |
| `k8ssandraCluster.cassandra.storageConfig` | object | _50Gi RWO_ | PVC spec for Cassandra data |
| `k8ssandraCluster.cassandra.config.cassandraYaml` | object | `{}` | Raw cassandra.yaml overrides |
| `k8ssandraCluster.cassandra.config.jvmOptions.gc` | string | `"G1GC"` | GC algorithm: G1GC, CMS, ZGC, Shenandoah, Graal |
| `k8ssandraCluster.cassandra.superuserSecretRef` | object | `{}` | Pre-existing superuser credentials secret |
| `k8ssandraCluster.cassandra.telemetry` | object | `{}` | Prometheus / MCAC monitoring settings |

### Datacenters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraCluster.cassandra.datacenters[].metadata.name` | string | _required_ | Datacenter name |
| `k8ssandraCluster.cassandra.datacenters[].size` | int | `3` | Number of Cassandra nodes |
| `k8ssandraCluster.cassandra.datacenters[].stopped` | bool | `false` | Stop all pods in this DC |
| `k8ssandraCluster.cassandra.datacenters[].racks` | list | `[]` | Topology-aware rack placement |
| `k8ssandraCluster.cassandra.datacenters[].resources` | object | `{}` | CPU/memory requests and limits |
| `k8ssandraCluster.cassandra.datacenters[].storageConfig` | object | `{}` | Per-DC storage overrides |
| `k8ssandraCluster.cassandra.datacenters[].nodeSelector` | object | `{}` | Node selector for this DC |
| `k8ssandraCluster.cassandra.datacenters[].tolerations` | list | `[]` | Pod tolerations for this DC |

### Medusa (Backup Sidecar)

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraCluster.medusa` | object | `{}` | Set non-empty to enable Medusa |
| `k8ssandraCluster.medusa.storageProperties.storageProvider` | string | — | `s3`, `gcs`, `azure_blobs`, `local`, etc. |
| `k8ssandraCluster.medusa.storageProperties.bucketName` | string | — | Bucket name for backups |
| `k8ssandraCluster.medusa.storageProperties.maxBackupCount` | int | `0` | Max backups to retain (0 = unlimited) |
| `k8ssandraCluster.medusa.storageCredentials` | object | `{}` | Secret reference for storage credentials |

### Reaper (Anti-Entropy Repair)

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraCluster.reaper` | object | `{}` | Set non-empty to enable Reaper |
| `k8ssandraCluster.reaper.autoScheduling.enabled` | bool | `false` | Enable automatic repair scheduling |
| `k8ssandraCluster.reaper.keyspace` | string | `"reaper_db"` | Reaper schema keyspace |
| `k8ssandraCluster.reaper.resources` | object | `{}` | CPU/memory for Reaper pods |

### Medusa Backup Schedules

| Parameter | Type | Default | Description |
|---|---|---|---|
| `medusaBackupSchedules` | list | `[]` | List of MedusaBackupSchedule CRs |
| `medusaBackupSchedules[].name` | string | _required_ | Schedule resource name |
| `medusaBackupSchedules[].cronSchedule` | string | _required_ | Cron expression |
| `medusaBackupSchedules[].backupSpec.cassandraDatacenter` | string | _required_ | Target DC name |
| `medusaBackupSchedules[].backupSpec.backupType` | string | `"differential"` | `"differential"` or `"full"` |
| `medusaBackupSchedules[].operationType` | string | `"backup"` | `"backup"` or `"purge"` |

### K8ssandra Tasks

| Parameter | Type | Default | Description |
|---|---|---|---|
| `k8ssandraTasks` | list | `[]` | List of K8ssandraTask CRs |
| `k8ssandraTasks[].name` | string | _required_ | Task resource name |
| `k8ssandraTasks[].template.jobs[].command` | string | _required_ | Command: cleanup, compact, repair, etc. |
| `k8ssandraTasks[].dcConcurrencyPolicy` | string | `"Forbid"` | Sequential or parallel DC processing |

### Multi-Cluster

| Parameter | Type | Default | Description |
|---|---|---|---|
| `replicatedSecrets` | list | `[]` | ReplicatedSecret CRs for cross-cluster secrets |
| `clientConfigs` | list | `[]` | ClientConfig CRs for remote cluster kubeconfigs |

## Examples

### Minimal Single-DC Cluster

```yaml
k8ssandraCluster:
  enabled: true
  cassandra:
    serverVersion: "4.1.6"
    datacenters:
      - metadata:
          name: dc1
        size: 1
        softPodAntiAffinity: true
    storageConfig:
      cassandraDataVolumeClaimSpec:
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 10Gi
```

### Production Multi-Rack with Medusa + Reaper

```yaml
k8ssandraCluster:
  enabled: true
  auth: true
  cassandra:
    serverVersion: "4.1.6"
    config:
      cassandraYaml:
        num_tokens: 16
        concurrent_reads: 64
        concurrent_writes: 64
      jvmOptions:
        heap_initial_size: "4G"
        heap_max_size: "4G"
        gc: G1GC
    storageConfig:
      cassandraDataVolumeClaimSpec:
        storageClassName: fast-ssd
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 500Gi
    datacenters:
      - metadata:
          name: us-east
        size: 9
        racks:
          - name: rack1
            nodeAffinityLabels:
              topology.kubernetes.io/zone: us-east-1a
          - name: rack2
            nodeAffinityLabels:
              topology.kubernetes.io/zone: us-east-1b
          - name: rack3
            nodeAffinityLabels:
              topology.kubernetes.io/zone: us-east-1c
        resources:
          requests:
            cpu: "4"
            memory: "16Gi"
          limits:
            cpu: "8"
            memory: "16Gi"
  medusa:
    storageProperties:
      storageProvider: s3
      bucketName: cassandra-backups-prod
      region: us-east-1
      maxBackupCount: 30
    storageCredentials:
      name: medusa-s3-credentials
  reaper:
    autoScheduling:
      enabled: true
    resources:
      requests:
        cpu: "500m"
        memory: "512Mi"

medusaBackupSchedules:
  - name: daily-differential
    cronSchedule: "0 2 * * *"
    backupSpec:
      cassandraDatacenter: us-east
      backupType: differential
  - name: weekly-full
    cronSchedule: "0 4 * * 0"
    backupSpec:
      cassandraDatacenter: us-east
      backupType: full
```

### Multi-Cluster Deployment

```yaml
k8ssandraCluster:
  cassandra:
    serverVersion: "4.1.6"
    datacenters:
      - metadata:
          name: dc-primary
        size: 3
      - metadata:
          name: dc-secondary
        k8sContext: remote-cluster
        size: 3

clientConfigs:
  - name: remote-cluster
    kubeConfigSecret:
      name: remote-kubeconfig

replicatedSecrets:
  - name: cluster-secrets
    replicationTargets:
      - k8sContextName: remote-cluster
```

## Chart Structure

```
k8ssandra/
├── Chart.yaml                          # Chart metadata and versioning
├── values.yaml                         # Default values with documentation
├── values.schema.json                  # JSON Schema for values validation
├── .helmignore                         # Patterns to ignore during packaging
├── README.md                           # This file
└── templates/
    ├── _helpers.tpl                    # Template helper functions
    ├── NOTES.txt                       # Post-install output
    ├── k8ssandracluster.yaml           # K8ssandraCluster CR
    ├── medusabackupschedule.yaml       # MedusaBackupSchedule CRs
    ├── k8ssandratask.yaml              # K8ssandraTask CRs
    ├── replicatedsecret.yaml           # ReplicatedSecret CRs
    └── clientconfig.yaml               # ClientConfig CRs
```

## License

Apache License 2.0

---
Chart maintained for use with [k8ssandra-operator](https://github.com/k8ssandra/k8ssandra-operator) v1.30.2.
