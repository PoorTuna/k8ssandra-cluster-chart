# Upgrade Guide

## 0.1.0 → Future Versions

### Breaking Changes

_No breaking changes yet — this is the initial release._

### Migration Notes

- **K8ssandraCluster**: The `K8ssandraCluster` CR is the primary resource
  managed by this chart. Changes to the CR spec are reconciled by the
  k8ssandra-operator. When upgrading, review changes to `values.yaml` carefully
  as some changes may trigger rolling restarts of Cassandra nodes.

- **Datacenter Changes**: Adding or removing datacenters will trigger
  significant cluster topology changes. Always ensure you have recent backups
  before modifying datacenter configurations.

- **Medusa**: Changes to Medusa `storageProperties` (especially
  `storageProvider` or `bucketName`) may affect your ability to restore from
  existing backups. Coordinate storage changes with your backup strategy.

- **Reaper**: Changes to Reaper configuration are generally safe and do not
  affect Cassandra availability.

## General Upgrade Process

1. **Review changes**:
   ```bash
   helm diff upgrade my-cassandra ./k8ssandra -f my-values.yaml
   ```

2. **Backup** (if Medusa is enabled):
   ```bash
   kubectl apply -f - <<EOF
   apiVersion: medusa.k8ssandra.io/v1alpha1
   kind: MedusaBackupJob
   metadata:
     name: pre-upgrade-backup
     namespace: cassandra
   spec:
     cassandraDatacenter: dc1
     backupType: full
   EOF
   ```

3. **Upgrade**:
   ```bash
   helm upgrade my-cassandra ./k8ssandra \
     --namespace cassandra \
     -f my-values.yaml
   ```

4. **Verify**:
   ```bash
   kubectl get k8ssandraclusters -n cassandra
   kubectl get cassandradatacenters -n cassandra
   kubectl get pods -n cassandra
   ```

## Version Compatibility Matrix

| Chart Version | k8ssandra-operator | Cassandra | Kubernetes |
|---|---|---|---|
| 0.1.0 | ≥ 1.30.x | 3.11.x, 4.0.x, 4.1.x | ≥ 1.24 |
