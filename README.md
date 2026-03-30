# Wellness Demo 1 Terraform Deployment

โปรเจคนี้ใช้ Terraform สำหรับ provision infrastructure บน Google Cloud และ deploy web application อัตโนมัติไปยัง Compute Engine VM โดยใช้ Nginx เป็น reverse proxy

---

## สิ่งที่โปรเจคนี้ทำ
- สร้าง Static Public IP
- สร้าง Firewall สำหรับเปิดพอร์ต 80
- สร้าง Compute Engine VM
- ติดตั้ง Node.js และ Nginx อัตโนมัติ
- Clone โปรเจคเว็บจาก GitHub
- ติดตั้ง dependencies และตั้งค่า environment
- Build และรัน web application อัตโนมัติหลัง `terraform apply`

---

## สิ่งที่ต้องติดตั้งก่อน
- [Terraform](https://developer.hashicorp.com/terraform/downloads)
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
- Git

---

## การเตรียมก่อนรัน

### 1) Login เข้า Google Cloud
```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project project-devops-491614

2) สร้างไฟล์ terraform.tfvars
cp terraform.tfvars.example terraform.tfvars
จากนั้นแก้ค่าในไฟล์:
nano terraform.tfvars

วิธีรัน Terraform
1) init
terraform init
2) plan
terraform plan
3) apply
terraform apply
พิมพ์ yes เพื่อยืนยัน

วิธีเข้าใช้งานเว็บ
หลังจาก apply สำเร็จ ให้รัน:
terraform output
จะได้ค่า:
app_URL = "http://xxx.xxx.xxx.xxx"

