FROM php:8.1-apache

# Install necessary packages
RUN apt-get update && apt-get install -y \
    netcat-traditional \
    vim \
    cron \
    net-tools \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod rewrite headers

# Copy web application
COPY app/ /var/www/html/

# Set permissions
RUN chown -R www-data:www-data /var/www/html/ \
    && chmod -R 755 /var/www/html/

# Create upload directory
RUN mkdir -p /var/www/html/uploads && \
    chmod 777 /var/www/html/uploads

# Copy configuration files
COPY config/apache-config.conf /etc/apache2/sites-available/000-default.conf

# Expose port
EXPOSE 80

# Start Apache
CMD ["apache2-foreground"]

