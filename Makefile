IMAGE=jrvosse/cliopatria
TAG=latest
CONTAINER=cliopatria
BOPTS= #--no-cache # avoid building errors due to caching, not sure if this is needed...
PORT=3020
PUBLISH=--publish=${PORT}:3020
VOLUME=$(shell pwd)
MOUNT=-v ${VOLUME}:/opt/project # mount host volume to /opt/project so RDF-store and other settings are persistent
# RUN_AS_ME=-v /etc/group:/etc/group:ro -v /etc/passwd:/etc/passwd:ro -u $(shell id -u ${USER} ):$(shell id -g ${USER} )

DOPTS=${PUBLISH} ${MOUNT} ${RUN_AS_ME} --name=${CONTAINER}

all:
	@echo "Targets"
	@echo
	@echo "image            Build the ${IMAGE} image"
	@echo "daemon           Run the image (detached)"
	@echo "run              Run the image interactively"
	@echo "hub         Build and push a multiarch manifest for ${IMAGE}"

image::
	docker build ${BOPTS} -t ${IMAGE}:${TAG} .

daemon:
	docker run --detach ${DOPTS} ${IMAGE}:${TAG}

run:
	docker run -it ${DOPTS} ${IMAGE}:${TAG} run
	
push:
	docker push ${IMAGE}:${TAG}

stop:
	docker stop -t2 ${CONTAINER}
	docker rm       ${CONTAINER}

hub:	# build multiplatform images and push to hub.docker.com
	docker buildx build --platform linux/amd64,linux/arm64 -t ${IMAGE}:${TAG} --push .

