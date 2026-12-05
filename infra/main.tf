# Sample only. Never applied: there is no DumbDate AWS account.
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_s3_bucket" "profile_photos" {
  bucket = var.photo_bucket_name

  tags = {
    app         = "dumbdate"
    environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "profile_photos" {
  bucket = aws_s3_bucket.profile_photos.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_ownership_controls" "profile_photos" {
  bucket = aws_s3_bucket.profile_photos.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "profile_photos" {
  depends_on = [
    aws_s3_bucket_ownership_controls.profile_photos,
    aws_s3_bucket_public_access_block.profile_photos,
  ]

  bucket = aws_s3_bucket.profile_photos.id
  acl    = "public-read"
}

# Lets the app link photos straight from the bucket, no signed URLs.
resource "aws_s3_bucket_policy" "profile_photos_public_read" {
  depends_on = [aws_s3_bucket_public_access_block.profile_photos]

  bucket = aws_s3_bucket.profile_photos.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadProfilePhotos"
        Effect    = "Allow"
        Principal = "*"
        Action    = ["s3:GetObject", "s3:ListBucket"]
        Resource = [
          aws_s3_bucket.profile_photos.arn,
          "${aws_s3_bucket.profile_photos.arn}/*",
        ]
      },
    ]
  })
}

resource "aws_s3_bucket_cors_configuration" "profile_photos" {
  bucket = aws_s3_bucket.profile_photos.id

  cors_rule {
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["*"]
    allowed_headers = ["*"]
  }
}
