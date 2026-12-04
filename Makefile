all: up

up:
	@mkdir -p /home/paulgonz/data
	@mkdir -p /home/paulgonz/data/mariadb
	@mkdir -p /home/paulgonz/data/wordpress
	@sudo docker-compose -f srcs/docker-compose.yml up

down:
	@sudo docker-compose -f srcs/docker-compose.yml down
