
#Bucket Creation
resource "aws_s3_bucket" "website" {
  bucket = var.bucket_name
}


# # Website Configuration
# resource "aws_s3_bucket_website_configuration" "website" {

#   bucket = aws_s3_bucket.website.id

#   index_document {
#     suffix = "index.html"
#   }

#   error_document {
#     key = "error.html"
#   }
# }

# Public Access Block Configuration
resource "aws_s3_bucket_public_access_block" "website" {

  bucket = aws_s3_bucket.website.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Policy to allow public read access to the bucket
resource "aws_s3_bucket_policy" "website" {
    bucket = aws_s3_bucket.website.id

    policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid = "AllowCloudFrontServicePrincipal"
            Effect = "Allow"
            Principal = {
                Service = "cloudfront.amazonaws.com"
            }     
            Action = "s3:GetObject"
            Resource = "${aws_s3_bucket.website.arn}/*"
            Condition = {
                StringEquals = {
                 "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
             }
            }
          }
        ]
    })
}


# Uploading the website files to the S3 bucket
resource "aws_s3_object" "index" {

  bucket = aws_s3_bucket.website.id

  key = "index.html"

  source = "website/index.html"

  content_type = "text/html"
}

resource "aws_s3_object" "error" {

  bucket = aws_s3_bucket.website.id

  key = "error.html"

  source = "website/error.html"

  content_type = "text/html"
}

resource "aws_s3_object" "style" {

  bucket = aws_s3_bucket.website.id

  key = "style.css"

  source = "website/style.css"

  content_type = "text/css"
}


# origin access control for cloudfront
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "s3-oac"
  description                       = "OAC for S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}


# CloudFront Distribution
resource "aws_cloudfront_distribution" "website" {

  enabled             = true
  is_ipv6_enabled     = true

  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket.website.bucket_regional_domain_name
    origin_id = "S3Origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {

    target_origin_id = "S3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods = ["GET", "HEAD"]
    cached_methods = ["GET","HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}