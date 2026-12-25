# AWS Infrastructure with Terraform

A modular Terraform project that runs a web application on AWS across two Availability Zones: a public Application Load Balancer, an Auto Scaling Group in private subnets, and a private PostgreSQL database.

## Architecture

```mermaid
flowchart TB
    user([Internet]) -->|HTTP 80| alb
    subgraph vpc[VPC 10.0.0.0/16]
        subgraph public[Public subnets, 2 AZs]
            alb[Application Load Balancer]
            nat[NAT Gateway]
        end
        subgraph private[Private subnets, 2 AZs]
            asg[Auto Scaling Group<br/>2 to 4 EC2 instances, port 8002]
            rds[(RDS PostgreSQL 16)]
        end
    end
    alb -->|app_port 8002| asg
    asg -->|5432| rds
    asg -->|outbound only| nat --> user
```

## Modules

| Path | Creates |
| --- | --- |
| `bootstrap/` | S3 bucket for the remote state (run once) |
| `modules/vpc` | VPC, public and private subnets, Internet Gateway, route tables |
| `modules/nat-gateway` | NAT Gateway, Elastic IP, private default route |
| `modules/AlbSg`, `AppSg`, `DbSg` | One security group for each tier |
| `modules/alb` | Load balancer, target group with health check, HTTP listener |
| `modules/compute` | Launch template and Auto Scaling Group |
| `modules/rds` | PostgreSQL instance and its subnet group |

## Design decisions

- **Chained security groups.** The internet reaches only the ALB, only the ALB reaches the instances, and only the instances reach the database.
- **One `app_port` variable.** The app, its security group and the target group read the same value, and the health check uses `traffic-port`, so the ports cannot drift apart.
- **ALB health checks drive the Auto Scaling Group.** `health_check_type = "ELB"` replaces an instance whose app has stopped responding, even if the EC2 instance itself is still running.
- **Remote state in S3** with versioning, encryption and native locking (`use_lockfile`).

## Deploy

Requires Terraform 1.10 or newer and AWS credentials. These resources cost money while they run, mainly the NAT Gateway, ALB and RDS.

1. Create the state bucket. Bucket names are globally unique, so choose your own and put the same name in `backend.tf`.

   ```bash
   cd bootstrap
   terraform init
   terraform apply -var="state_bucket_name=<your-bucket-name>"
   cd ..
   ```

2. Deploy the infrastructure.

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   export TF_VAR_db_password='<a strong password>'
   terraform init
   terraform plan
   terraform apply
   ```

3. Test it. Targets take a minute or two to become healthy.

   ```bash
   curl "http://$(terraform output -raw alb_dns_name)"
   ```

4. Remove everything except the state bucket.

   ```bash
   terraform destroy
   ```

`terraform init` writes `.terraform.lock.hcl`. Commit it, so that every run uses the same provider version.

## Known limitations

- One NAT Gateway keeps the cost down, but outbound traffic from both AZs depends on the AZ it runs in.
- RDS runs in a single AZ (`multi_az` is off) and takes no final snapshot on destroy.
- The ALB serves HTTP only. HTTPS needs a domain and an ACM certificate.
- The Auto Scaling Group keeps 2 healthy instances but has no scaling policy, so it does not grow with load by itself.
- The database password is stored in the Terraform state. AWS Secrets Manager would be the next step.
- The app is a static demo page and does not use the database.
