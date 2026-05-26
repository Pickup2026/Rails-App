# Kathy

## Configuration

### Active Storage (Cloudflare R2)

Production uses Cloudflare R2 via the S3-compatible API. Credentials are stored in Rails encrypted credentials under the `cloudflare.r2.*` key.

Required credential keys:

```yaml
cloudflare:
  r2:
    endpoint: "https://<account-id>.r2.cloudflarestorage.com"
    access_key_id: "..."
    secret_access_key: "..."
    bucket: "pickup-uploads"
```

Edit credentials with `EDITOR="code --wait" bin/rails credentials:edit`.

The AWS S3 SDK is configured in `config/initializers/aws.rb` to disable checksum validation, which R2 does not support.

### Environments

| Environment | Active Storage Service | Notes |
|-------------|----------------------|-------|
| Development | `:local` | Files stored on disk |
| Production  | `:cloudflare_r2` | Files stored on Cloudflare R2 |

### Smoke Test

Upload a file from the Rails console in production:

```ruby
blob = ActiveStorage::Blob.create_and_upload!(
  io: File.open("path/to/image.jpg"),
  filename: "test.jpg",
  content_type: "image/jpeg"
)
puts blob.service_url
# => https://<bucket>.<account-id>.r2.cloudflarestorage.com/...
```
