# WordPress with Docker, Nginx & SSL

A secure WordPress installation using Docker Compose with Nginx reverse proxy and automatic SSL certificates via Let's Encrypt.

## 📋 Prerequisites

- Docker and Docker Compose installed
- Domain `yttmp3.com` pointing to your server's IP address
- Server accessible on ports 80 and 443

## 🚀 Quick Start

### 1. Clone or navigate to the project directory
```bash
cd /home/muhammadbilal/Desktop/wordpress-site
```

### 2. Update your email in setup script
Edit `setup.sh` and replace `your-email@example.com` with your actual email address for SSL certificate notifications.

### 3. Run the automated setup
```bash
./setup.sh
```

This script will:
- Generate secure database passwords
- Start the services
- Obtain SSL certificates from Let's Encrypt
- Configure HTTPS redirect

## 📁 Project Structure

```
wordpress-site/
├── docker-compose.yml      # Main Docker Compose configuration
├── .env                    # Environment variables (passwords, etc.)
├── setup.sh               # Automated setup script
├── manage.sh              # Management script for common tasks
├── nginx/
│   ├── default.conf       # Initial HTTP-only Nginx config
│   └── ssl.conf          # HTTPS Nginx config with SSL
├── certbot/
│   ├── conf/             # SSL certificates storage
│   └── www/              # ACME challenge files
└── backups/              # Backup directory (created automatically)
```

## 🔧 Manual Setup Steps

If you prefer manual setup instead of using the automated script:

### 1. Generate secure passwords
```bash
# Generate random passwords and update .env file
sed -i "s/your_secure_db_password_here/$(openssl rand -base64 32)/g" .env
sed -i "s/your_secure_root_password_here/$(openssl rand -base64 32)/g" .env
```

### 2. Start services without SSL
```bash
docker-compose up -d
```

### 3. Wait for services to initialize
```bash
sleep 30
```

### 4. Obtain SSL certificate
```bash
docker-compose run --rm certbot certonly --webroot \
  --webroot-path /var/www/certbot/ \
  --email your-email@example.com \
  --agree-tos --no-eff-email \
  -d yttmp3.com -d www.yttmp3.com
```

### 5. Switch to SSL configuration
```bash
cp nginx/ssl.conf nginx/default.conf
docker-compose restart nginx
```

## 🛠️ Management Commands

Use the management script for common operations:

```bash
# Start all services
./manage.sh start

# Stop all services
./manage.sh stop

# Restart all services
./manage.sh restart

# View logs
./manage.sh logs

# Create backup
./manage.sh backup

# Update Docker images
./manage.sh update

# Renew SSL certificate
./manage.sh ssl-renew

# Check service status
./manage.sh status
```

## 🔒 Security Features

- **HTTPS Enforced**: All HTTP traffic redirected to HTTPS
- **Strong SSL Configuration**: TLS 1.2+ with secure ciphers
- **HSTS Header**: HTTP Strict Transport Security enabled
- **Automatic Certificate Renewal**: Certificates renew every 12 hours
- **Secure Database**: MySQL with strong passwords
- **Container Isolation**: Services run in isolated Docker network

## 📊 Service Details

| Service | Container Name | Purpose |
|---------|----------------|---------|
| nginx | wordpress_nginx | Reverse proxy & SSL termination |
| wordpress | wordpress_app | WordPress application |
| db | wordpress_db | MySQL database |
| certbot | wordpress_certbot | SSL certificate management |

## 🌐 Accessing Your Site

After setup completes, your WordPress site will be available at:
- https://yttmp3.com
- https://www.yttmp3.com

HTTP requests are automatically redirected to HTTPS.

## 📝 Post-Installation Steps

1. **Complete WordPress Setup**
   - Visit https://yttmp3.com
   - Follow the WordPress installation wizard
   - Create your admin account

2. **Configure WordPress Settings**
   - Set your site title and description
   - Configure permalinks
   - Install necessary plugins

3. **Set Up Regular Backups**
   - Use `./manage.sh backup` to create manual backups
   - Consider setting up automated backup cron jobs

## 🔄 SSL Certificate Management

SSL certificates are automatically renewed every 12 hours. For manual renewal:

```bash
./manage.sh ssl-renew
```

## 📦 Volume Management

Data is persisted in Docker volumes:
- `db_data`: MySQL database files
- `wordpress_data`: WordPress files and uploads

## 🐛 Troubleshooting

### Check service status
```bash
./manage.sh status
```

### View logs
```bash
./manage.sh logs
```

### Restart services
```bash
./manage.sh restart
```

### SSL certificate issues
If SSL certificates fail to generate, ensure:
1. Domain is pointing to your server
2. Ports 80 and 443 are accessible
3. No other web server is running on these ports

## 🔐 Security Best Practices

1. **Regular Updates**: Use `./manage.sh update` to keep images current
2. **Strong Passwords**: Generated automatically, stored in `.env`
3. **Firewall**: Ensure only necessary ports (22, 80, 443) are open
4. **Backups**: Regular backups using `./manage.sh backup`
5. **Monitoring**: Monitor logs regularly with `./manage.sh logs`

## 📞 Support

For WordPress-specific issues, refer to the [WordPress Codex](https://codex.wordpress.org/).
For Docker-related issues, check the [Docker Documentation](https://docs.docker.com/).