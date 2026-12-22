# etcd_installation_binary

Install verified etcd, etcdctl and etcdutl binaries. Also available as `etcd_installation`.

## Actions

| Action | Behaviour |
| --- | --- |
| `:create` (default) | Downloads and installs the selected release |
| `:delete` | Removes all three binaries and the selected cached archive |

## Properties

Includes the [common properties](common.md).

| Property | Type | Default |
| --- | --- | --- |
| `checksum` | `String` | `verified release checksum` |
| `source` | `String` | `official release archive URL` |
| `architecture` | `String` | `arm64 on aarch64; amd64 otherwise` |

## Example

```ruby
etcd_installation_binary 'default' do
  action :create
end
```

To run different versions side by side, set `etcd_bin_prefix` to a separate absolute directory for each version. Use the same prefix on the systemd resource, or let `etcd_service` pass it to both resources. An explicit `etcd_bin` overrides only the service executable.

```ruby
etcd_service 'example' do
  etcd_bin_prefix '/opt/etcd/3.7.1/bin'
  action [:create, :start]
end
```

Binaries are shared in `/usr/bin` by default. Uninstall affects every instance using the selected directory. The system tar package is shared and is retained. Supply `source` and `checksum` for an unlisted release or architecture.
