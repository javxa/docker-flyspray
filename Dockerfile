FROM tutum/apache-php

RUN apt-get update \
	&& apt-get install -yq git postgresql ca-certificates php5-pgsql \
	&& update-ca-certificates

RUN rm /app -rf
RUN git clone https://github.com/Flyspray/flyspray.git /app

# Link configurations
RUN touch /app/flyspray.conf.php
RUN ln -s /app/flyspray.conf.php /app/cache/

WORKDIR /app

RUN composer self-update 2.2.24
RUN composer install

RUN chown www-data:www-data /app -R

VOLUME /app/attachments
VOLUME /app/cache
VOLUME /app/setup

CMD ["/run.sh"]
