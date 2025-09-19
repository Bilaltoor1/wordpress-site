#!/bin/bash

# WordPress Docker Maintenance Script
set -e

case "$1" in
    start)
        echo "🚀 Starting WordPress services..."
        docker-compose up -d
        echo "✅ Services started"
        ;;
    stop)
        echo "🛑 Stopping WordPress services..."
        docker-compose down
        echo "✅ Services stopped"
        ;;
    restart)
        echo "🔄 Restarting WordPress services..."
        docker-compose restart
        echo "✅ Services restarted"
        ;;
    logs)
        echo "📋 Showing logs..."
        docker-compose logs -f
        ;;
    backup)
        echo "💾 Creating backup..."
        BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
        mkdir -p $BACKUP_DIR
        
        # Backup database
        docker-compose exec db mysqldump -u root -p$(grep DB_ROOT_PASSWORD .env | cut -d '=' -f2) wordpress > $BACKUP_DIR/database.sql
        
        # Backup WordPress files
        docker cp wordpress_app:/var/www/html $BACKUP_DIR/wordpress
        
        echo "✅ Backup created in $BACKUP_DIR"
        ;;
    update)
        echo "🔄 Updating WordPress and services..."
        docker-compose pull
        docker-compose up -d
        echo "✅ Services updated"
        ;;
    ssl-renew)
        echo "🔒 Renewing SSL certificate..."
        docker-compose run --rm certbot renew
        docker-compose restart nginx
        echo "✅ SSL certificate renewed"
        ;;
    status)
        echo "📊 Service status:"
        docker-compose ps
        ;;
    *)
        echo "WordPress Docker Management Script"
        echo ""
        echo "Usage: $0 {start|stop|restart|logs|backup|update|ssl-renew|status}"
        echo ""
        echo "Commands:"
        echo "  start      - Start all services"
        echo "  stop       - Stop all services"
        echo "  restart    - Restart all services"
        echo "  logs       - Show service logs"
        echo "  backup     - Create backup of database and files"
        echo "  update     - Update Docker images and restart"
        echo "  ssl-renew  - Manually renew SSL certificate"
        echo "  status     - Show status of all services"
        exit 1
        ;;
esac