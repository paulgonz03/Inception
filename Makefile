all: up

up:
	@mkdir -p /home/paula/data
	@mkdir -p /home/paula/data/mariadb
	@mkdir -p /home/paula/data/wordpress
	@sudo docker-compose -f srcs/docker-compose.yml up

down:
	@sudo docker-compose -f srcs/docker-compose.yml down
