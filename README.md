# AWS High-Availability Web Architecture with Application Load Balancer (Multi-AZ)

## Architecture Diagram
![Multi-AZ ALB Architecture Diagram](0-alb-architecture-diagram.png)

## Overview
Single-server deployments create a single point of failure. This project implements a fault-tolerant, Multi-AZ web application in `us-west-2` (Oregon) using an internet-facing **Application Load Balancer (ALB)** distributing HTTP traffic across isolated backend **Amazon EC2** web servers in private subnets.

## Multi-AZ VPC Resource Map
![Multi-AZ VPC Resource Map](1-multi-az-vpc-map.png)

## Architecture & Security Highlights
* **Network Segmentation:** Deployed across two Availability Zones (`us-west-2a` and `us-west-2b`). The ALB resides in public subnets, while EC2 web servers are isolated in private subnets with outbound-only patching access via a NAT Gateway.
* **Security Group Chaining:**
  * `alb-public-sg`: Accepts inbound HTTP (TCP Port 80) from `0.0.0.0/0`.
  * `web-server-private-sg`: Restricts inbound HTTP (TCP Port 80) strictly to traffic originating from `alb-public-sg`, blocking direct internet access to backend servers.
* **Automated Bootstrapping (EC2 User Data):** Provisioned Amazon Linux 2023 instances with a Bash User Data script that installs and enables Apache (`httpd`) at first boot and dynamically renders each server's internal VPC hostname.

## Load Balancing & Automated Health Checks
Verified round-robin traffic distribution across `us-west-2a` (`ip-10-0-128-154`) and `us-west-2b` (`ip-10-0-156-34`) with `200 OK` HTTP health checks on Port 80:

![Healthy ALB Targets](2-alb-healthy-targets.png)
![Browser Load Balancing Proof](3-alb-browser-round-robin.png)

## Fault Tolerance & Failover Testing
Simulated an Availability Zone / instance outage by stopping `web-server-az1` (`us-west-2a`). Verified that the ALB Target Group detected the state change (`Unused` / stopped), stopped routing requests to the offline node, and maintained 100% application uptime via `web-server-az2` (`us-west-2b`):

![Failover Health Check Detection](4-failover-health-check.png)
