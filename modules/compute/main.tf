
# Find Latest Ubuntu 24.04 LTS AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# IAM Assume Role Policy

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role

resource "aws_iam_role" "ec2_role" {
  name               = "${var.project_name}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Environment = var.environment
  }
}

# Instance Profile

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-instance-profile"
  role = aws_iam_role.ec2_role.name
}

# EC2 Instance - Ubuntu

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  user_data = <<-EOF
#!/bin/bash

apt-get update -y
apt-get install -y nginx

systemctl enable nginx
systemctl start nginx

cat > /var/www/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CloudForge | AWS Infrastructure Automation</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: #08111f;
            color: #ffffff;
            line-height: 1.6;
        }

        header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 22px 8%;
            background: #0d1b2d;
            border-bottom: 1px solid #24364d;
        }

        .logo {
            font-size: 24px;
            font-weight: bold;
            color: #38bdf8;
        }

        nav a {
            color: #cbd5e1;
            text-decoration: none;
            margin-left: 25px;
            font-size: 14px;
        }

        nav a:hover {
            color: #38bdf8;
        }

        .hero {
            min-height: 85vh;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 70px 8%;
            gap: 40px;
            background:
                radial-gradient(circle at 80% 40%, #123b5b 0%, transparent 35%),
                #08111f;
        }

        .hero-content {
            max-width: 650px;
        }

        .tag {
            display: inline-block;
            padding: 8px 15px;
            border: 1px solid #2563eb;
            border-radius: 30px;
            color: #7dd3fc;
            font-size: 13px;
            margin-bottom: 25px;
        }

        .hero h1 {
            font-size: clamp(38px, 5vw, 65px);
            line-height: 1.15;
            margin-bottom: 25px;
        }

        .hero h1 span {
            color: #38bdf8;
        }

        .hero p {
            color: #a9b8ca;
            font-size: 17px;
            margin-bottom: 30px;
            max-width: 570px;
        }

        .button {
            display: inline-block;
            background: #0284c7;
            color: white;
            padding: 14px 25px;
            border-radius: 7px;
            text-decoration: none;
            font-weight: bold;
            transition: 0.3s;
        }

        .button:hover {
            background: #0369a1;
            transform: translateY(-3px);
        }

        .hero-card {
            width: 320px;
            padding: 30px;
            background: #11243a;
            border: 1px solid #24445f;
            border-radius: 18px;
            box-shadow: 0 15px 50px #00000055;
        }

        .hero-card h3 {
            color: #38bdf8;
            margin-bottom: 20px;
        }

        .status {
            display: flex;
            justify-content: space-between;
            padding: 13px 0;
            border-bottom: 1px solid #29415a;
            color: #cbd5e1;
            font-size: 14px;
        }

        .active {
            color: #4ade80;
        }

        section {
            padding: 80px 8%;
        }

        .section-heading {
            text-align: center;
            margin-bottom: 45px;
        }

        .section-heading h2 {
            font-size: 34px;
            margin-bottom: 12px;
        }

        .section-heading p {
            color: #94a3b8;
        }

        .services {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 22px;
        }

        .service-card {
            background: #11243a;
            padding: 28px;
            border: 1px solid #243b53;
            border-radius: 12px;
            transition: 0.3s;
        }

        .service-card:hover {
            transform: translateY(-7px);
            border-color: #38bdf8;
        }

        .service-icon {
            font-size: 32px;
            margin-bottom: 15px;
        }

        .service-card h3 {
            color: #7dd3fc;
            margin-bottom: 12px;
        }

        .service-card p {
            color: #a9b8ca;
            font-size: 14px;
        }

        .workflow {
            background: #0d1b2d;
        }

        .steps {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 20px;
        }

        .step {
            text-align: center;
            padding: 25px 15px;
        }

        .step-number {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            margin: 0 auto 18px;
            background: #0369a1;
            border-radius: 50%;
            font-weight: bold;
            font-size: 20px;
        }

        .step h3 {
            margin-bottom: 10px;
        }

        .step p {
            color: #94a3b8;
            font-size: 14px;
        }

        .about {
            text-align: center;
        }

        .about p {
            max-width: 800px;
            margin: auto;
            color: #a9b8ca;
        }

        footer {
            text-align: center;
            padding: 25px;
            background: #050b14;
            color: #94a3b8;
            font-size: 14px;
            border-top: 1px solid #1e293b;
        }

        footer span {
            color: #38bdf8;
        }

        @media (max-width: 768px) {
            header {
                flex-direction: column;
                gap: 15px;
            }

            nav a {
                margin: 0 8px;
            }

            .hero {
                flex-direction: column;
                text-align: center;
                padding-top: 60px;
            }

            .hero p {
                margin-left: auto;
                margin-right: auto;
            }

            .hero-card {
                width: 100%;
                max-width: 350px;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">☁ CloudForge</div>

    <nav>
        <a href="#home">Home</a>
        <a href="#services">Services</a>
        <a href="#workflow">Workflow</a>
        <a href="#about">About</a>
    </nav>
</header>

<main>
    <section class="hero" id="home">
        <div class="hero-content">
            <div class="tag">AWS Infrastructure Automation Using Terraform & GitHub Actions</div>

            <h1>
                Automating the Cloud with
                <span>Terraform</span>
            </h1>

            <p>
                Building scalable, secure, and reliable AWS infrastructure
                through Infrastructure as Code. Automated deployment powered
                by Terraform and GitHub Actions.
            </p>

            <a href="#services" class="button">Explore Infrastructure →</a>
        </div>

        <div class="hero-card">
            <h3>Infrastructure Overview</h3>

            <div class="status">
                <span>AWS Cloud</span>
                <span class="active">● Configured</span>
            </div>

            <div class="status">
                <span>Terraform</span>
                <span class="active">● Automated</span>
            </div>

            <div class="status">
                <span>EC2 Instance</span>
                <span class="active">● Deployed</span>
            </div>

            <div class="status">
                <span>Nginx Server</span>
                <span class="active">● Configured</span>
            </div>

            <div class="status">
                <span>CI/CD Pipeline</span>
                <span class="active">● Integrated</span>
            </div>
        </div>
    </section>

    <section id="services">
        <div class="section-heading">
            <h2>AWS Infrastructure</h2>
            <p>Core services powering this automated cloud environment.</p>
        </div>

        <div class="services">

            <div class="service-card">
                <div class="service-icon">🌐</div>
                <h3>Amazon VPC</h3>
                <p>
                    A secure virtual network with public subnets,
                    internet gateway, and route tables.
                </p>
            </div>

            <div class="service-card">
                <div class="service-icon">🖥️</div>
                <h3>Amazon EC2</h3>
                <p>
                    Ubuntu-based virtual server hosting the Nginx
                    web application.
                </p>
            </div>

            <div class="service-card">
                <div class="service-icon">📦</div>
                <h3>Amazon S3</h3>
                <p>
                    Reliable object storage with versioning,
                    encryption, and access protection.
                </p>
            </div>

            <div class="service-card">
                <div class="service-icon">🔐</div>
                <h3>AWS IAM</h3>
                <p>
                    Identity and access management using roles
                    and least-privilege permissions.
                </p>
            </div>

            <div class="service-card">
                <div class="service-icon">⚙️</div>
                <h3>Terraform</h3>
                <p>
                    Infrastructure as Code to provision and
                    manage AWS resources consistently.
                </p>
            </div>

            <div class="service-card">
                <div class="service-icon">🚀</div>
                <h3>GitHub Actions</h3>
                <p>
                    Automated CI/CD workflow for Terraform
                    formatting, validation, planning, and deployment.
                </p>
            </div>

        </div>
    </section>

    <section class="workflow" id="workflow">
        <div class="section-heading">
            <h2>Deployment Workflow</h2>
            <p>From source code to a running cloud infrastructure.</p>
        </div>

        <div class="steps">
            <div class="step">
                <div class="step-number">1</div>
                <h3>Code</h3>
                <p>Write reusable Terraform configuration files.</p>
            </div>

            <div class="step">
                <div class="step-number">2</div>
                <h3>Push</h3>
                <p>Upload infrastructure code to GitHub.</p>
            </div>

            <div class="step">
                <div class="step-number">3</div>
                <h3>Validate</h3>
                <p>GitHub Actions checks and plans the infrastructure.</p>
            </div>

            <div class="step">
                <div class="step-number">4</div>
                <h3>Deploy</h3>
                <p>Terraform provisions the AWS resources.</p>
            </div>

            <div class="step">
                <div class="step-number">5</div>
                <h3>Access</h3>
                <p>Visit the hosted website through the EC2 Elastic IP.</p>
            </div>
        </div>
    </section>

    <section class="about" id="about">
        <div class="section-heading">
            <h2>About This Project</h2>
        </div>

        <p>
            This project demonstrates modern DevOps practices by combining
            Terraform, AWS, and GitHub Actions. It focuses on infrastructure
            automation, reusable modules, secure cloud architecture,
            remote Terraform state management, and continuous integration
            and deployment.
        </p>
    </section>
</main>

<footer>
    <p>Built with <span>Terraform</span> | Powered by <span>AWS</span></p>
    <p>AWS Infrastructure Automation Using Terraform & GitHub Actions</p>
</footer>

</body>
</html>
HTML
EOF

  user_data_replace_on_change = true

  tags = {
    Name        = "${var.project_name}-ubuntu-web-server"
    Environment = var.environment
  }
}

# Elastic IP

resource "aws_eip" "web" {
  domain   = "vpc"
  instance = aws_instance.web.id

  tags = {
    Name = "${var.project_name}-eip"
  }
}
