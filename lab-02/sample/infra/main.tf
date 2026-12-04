# Hosts the built docs site.
resource "aws_s3_bucket" "docs" {
  bucket = "ferrylog-docs"
}
