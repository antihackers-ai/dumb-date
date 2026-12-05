output "photo_base_url" {
  value = "https://${aws_s3_bucket.profile_photos.bucket_regional_domain_name}"
}
