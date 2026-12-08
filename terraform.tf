provider "aws" {
region = "us-east-1"
}
resource "aws_vpc" "vijish" {
cidr_block = "10.0.0.0/16"
 
tags = {
Name = "vijish-vpc"
}
}
resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.vijish.id
 
tags = {
Name = "vijish-igw"
}
}
resource "aws_subnet" "public1" {
vpc_id = aws_vpc.vijish.id
cidr_block = "10.0.1.0/24"
availability_zone = "us-east-1a"
map_public_ip_on_launch = true
 
tags = {
Name = "public-subnet-1"
}
}
resource "aws_subnet" "public2" {
vpc_id = aws_vpc.vijish.id
cidr_block = "10.0.2.0/24"
availability_zone = "us-east-1b"
map_public_ip_on_launch = true
 
tags = {
Name = "public-subnet-2"
}
}
resource "aws_route_table" "vijish-rt" {
vpc_id = aws_vpc.vijish.id
 
route {
cidr_block = "0.0.0.0/0"
gateway_id = aws_internet_gateway.igw.id
}
}
resource "aws_route_table_association" "a1" {
subnet_id = aws_subnet.public1.id
route_table_id = aws_route_table.vijish-rt.id
}
resource "aws_route_table_association" "a2" {
subnet_id = aws_subnet.public2.id
route_table_id = aws_route_table.vijish-rt.id
}
resource "aws_security_group" "vijish-sg" {
name = "vijish-sg"
vpc_id = aws_vpc.vijish.id
 
ingress {
description = "allow all"
from_port = 0
to_port = 65535
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}
egress {
from_port = 0
to_port = 0
protocol = "-1"
cidr_blocks = ["0.0.0.0/0"]
}
tags = {
Name = "vijish-sg"
}
}
 
resource "aws_instance" "master" {
ami = "ami-0b6d9d3d33ba97d99"
instance_type = "c7i-flex.large"
subnet_id = aws_subnet.public1.id
vpc_security_group_ids = [aws_security_group.vijish-sg.id]
key_name = "vijish-key-pair"
 
root_block_device {
volume_size = 25
volume_type = "gp3"
}
 
tags = {
Name = "vijish-master"
}
}
resource "aws_instance" "worker-1" {
ami = "ami-0b6d9d3d33ba97d99"
instance_type = "c7i-flex.large"
subnet_id = aws_subnet.public1.id
vpc_security_group_ids = [aws_security_group.vijish-sg.id]
key_name = "vijish-key-pair"
 
root_block_device {
volume_size = 25
volume_type = "gp3"
}
 
tags = {
Name = "vijish-worker-1"
}
}
resource "aws_instance" "worker-2" {
ami = "ami-0b6d9d3d33ba97d99"
instance_type = "c7i-flex.large"
subnet_id = aws_subnet.public1.id
vpc_security_group_ids = [aws_security_group.vijish-sg.id]
key_name = "vijish-key-pair"
 
root_block_device {
volume_size = 25
volume_type = "gp3"
}
 
tags = {
Name = "vijish-worker-2"
}
}
 
resource "aws_s3_bucket" "b" {
bucket = "vijish-s3-bucket"
}
 
data "aws_iam_policy_document" "origin_bucket_policy" {
statement {
sid = "AllowCloudFrontAccess"
effect = "Allow"
 
principals {
type = "Service"
identifiers = ["cloudfront.amazonaws.com"]
}
 
actions = [
"s3:GetObject",
"s3:PutObject",
]
 
resources = [
"${aws_s3_bucket.b.arn}/*",
]
 
condition {
test = "StringEquals"
variable = "AWS:SourceArn"
values = [aws_cloudfront_distribution.s3_distribution.arn]
}
}
}
 
resource "aws_s3_bucket_policy" "b" {
bucket = aws_s3_bucket.b.bucket
policy = data.aws_iam_policy_document.origin_bucket_policy.json
}
 
resource "aws_cloudfront_origin_access_control" "vijish" {
name = "vijish-oac"
origin_access_control_origin_type = "s3"
signing_behavior = "always"
signing_protocol = "sigv4"
}
 
resource "aws_cloudfront_distribution" "s3_distribution" {
origin {
domain_name = aws_s3_bucket.b.bucket_regional_domain_name
origin_access_control_id = aws_cloudfront_origin_access_control.vijish.id
origin_id = "s3origin"
}
 
enabled = true
default_root_object = "index.html"
 
default_cache_behavior {
allowed_methods = ["GET", "HEAD"]
cached_methods = ["GET", "HEAD"]
target_origin_id = "s3origin"
viewer_protocol_policy = "redirect-to-https"
 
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


output "aws_s3_bucket" {
  value = aws_s3_bucket.b.bucket
}
output "aws_cloudfront_id" {
value = aws_cloudfront_distribution.s3_distribution.id
}
output "aws_cloudfront_domain" {
value = aws_cloudfront_distribution.s3_distribution.domain_name 
}