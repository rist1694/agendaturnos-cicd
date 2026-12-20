# Imagen base ligera de Nginx para servir contenido estático
FROM nginx:1.27-alpine
# Copia el sitio estático al directorio público de Nginx
COPY src/ /usr/share/nginx/html/
EXPOSE 80
