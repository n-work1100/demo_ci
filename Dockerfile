FROM httpd:latest

COPY . /usr/local/apache2/htdocs/dimension

EXPOSE 80
