#!/bin/bash

# WordPress Docker Setup Script for yttmp3.com
set -e

echo "🚀 Starting WordPress Docker setup for yttmp3.com..."

# Check if domain is accessible
echo "📋 Checking domain accessibility..."
if ! ping -c 1 yttmp3.com > /dev/null 2>&1; then
    echo "❌ Warning: yttmp3.com is not accessible. Please ensure your domain is pointing to this server."
    read -p "Do you want to continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Generate secure passwords if not already set
if grep -q "your_secure_db_password_here" .env; then
    echo "🔐 Generating secure database passwords..."
    DB_PASSWORD=$(openssl rand -base64 32)
    ROOT_PASSWORD=$(openssl rand -base64 32)
    
    sed -i "s/your_secure_db_password_here/$DB_PASSWORD/g" .env
    sed -i "s/your_secure_root_password_here/$ROOT_PASSWORD/g" .env
    
    echo "✅ Database passwords updated in .env file"
fi

echo "🐳 Starting services without SSL first..."
docker-compose up -d

echo "⏳ Waiting for services to be ready..."
sleep 30

echo "🔒 Obtaining SSL certificate..."
docker-compose run --rm certbot certonly --webroot --webroot-path /var/www/certbot/ --email muhammadbilaltoor7@gmail.com --agree-tos --no-eff-email -d yttmp3.com -d www.yttmp3.com

echo "🔧 Switching to SSL configuration..."
cp nginx/ssl.conf nginx/default.conf

echo "🔄 Restarting Nginx with SSL..."
docker-compose restart nginx

echo "✅ Setup complete! Your WordPress site should now be available at:"
echo "   https://yttmp3.com"
echo "   https://www.yttmp3.com"
echo ""
echo "📝 Next steps:"
echo "   1. Visit your site and complete WordPress setup"
echo "   2. Update the email address in the SSL certificate renewal"
echo "   3. Consider setting up automated backups"