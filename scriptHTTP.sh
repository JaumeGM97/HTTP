#!/bin/bash

# Actualizar los repositorios e instalar Apache2
echo "Actualizando los repositorios..."
sudo apt update -y

echo "Instalando Apache2..."
sudo apt install apache2 -y

# Crear el directorio para los archivos del sitio
echo "Creando el directorio para los archivos del sitio..."
sudo mkdir -p /var/www/html/your_site

# Configurar permisos adecuados para el directorio
echo "Configurando permisos en el directorio..."
sudo chmod -R 755 /var/www/html/your_site

# Crear la página de bienvenida (index.html)
echo "Creando página de bienvenida..."
cat <<EOL | sudo tee /var/www/html/your_site/index.html > /dev/null
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bienvenido</title>
</head>
<body style="text-align: center; font-family: Arial, sans-serif; padding-top: 50px;">
    <h1>¡Bienvenido a mi servidor web personal!</h1>
    <p>Este sitio está en funcionamiento para confirmar que Apache está trabajando correctamente.</p>
</body>
</html>
EOL

# Crear un archivo de configuración para el sitio "your_site"
echo "Creando archivo de configuración de Apache para your_site..."
cat <<EOL | sudo tee /etc/apache2/sites-available/your_site.conf > /dev/null
<VirtualHost *:80>
    ServerAdmin webmaster@localhost
    DocumentRoot /var/www/html/your_site
    ServerName localhost
    ErrorDocument 404 /404.html

    Alias /images /var/www/html/your_site/images

    <Directory /var/www/html/your_site/images>
        Options Indexes FollowSymlinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
EOL

# Deshabilitar el sitio predeterminado 000-default.conf
echo "Deshabilitando el sitio 000-default.conf..."
sudo a2dissite 000-default.conf

# Habilitar el sitio "your_site" y recargar Apache para aplicar los cambios
echo "Habilitando el sitio your_site.conf y recargando Apache..."
sudo a2ensite your_site.conf
sudo systemctl reload apache2

# Opcional: actualizar /etc/hosts para configurar un dominio local (si se desea)
echo "¿Quieres añadir un dominio personalizado en /etc/hosts? (Por ejemplo, your_site.local)"
read -p "Escribe 'si' para continuar o cualquier otra cosa para omitir: " respuesta
if [ "$respuesta" == "si" ]; then
    echo "127.0.0.1 your_site.local" | sudo tee -a /etc/hosts > /dev/null
    echo "Añadido your_site.local en /etc/hosts."
fi

# Mensaje final
echo "La instalación y configuración de Apache se ha completado con éxito."
echo "El sitio predeterminado ha sido deshabilitado y ahora se está utilizando your_site."
echo "Accede a tu sitio en http://localhost/ o http://your_site.local si configuraste el dominio."
